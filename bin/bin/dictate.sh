#!/usr/bin/env bash

AUDIO="/tmp/dictate.wav"
PIDFILE="/tmp/dictate-record.pid"
RECLOG="/tmp/dictate-record.log"
MODEL="/opt/whisper.cpp/models/ggml-base.en.bin"
WHISPER="/opt/whisper.cpp/build/bin/whisper-cli"
MIC_DEVICE="alsa_input.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__Mic1__source"

# 16kHz / 16-bit / mono = 32000 bytes per second. A bare WAV header is 44 bytes,
# which is what you get when parecord fails to connect.
MIN_BYTES=8000   # ~0.25s of audio

note() {  # tell the user something went wrong; a keypress has no terminal
  echo "dictate: $*" >&2
  command -v notify-send >/dev/null 2>&1 &&
    notify-send -t 3000 -h string:x-canonical-private-synchronous:dictate "Dictation" "$*" >/dev/null 2>&1 || true
}

spawn() {  # $1 = device
  parecord \
    --device="$1" \
    --latency-msec=30 \
    --format=s16le --rate=16000 --channels=1 \
    "$AUDIO" >"$RECLOG" 2>&1 &
  echo $! >"$PIDFILE"
}

alive() { kill -0 "$(cat "$PIDFILE" 2>/dev/null)" 2>/dev/null; }

case "$1" in
start)
  rm -f "$AUDIO" "$RECLOG"

  # parecord can fail with "Connection failure: Timeout" when the audio server
  # is briefly unresponsive. It then exits at once and we would record silence
  # and type nothing, with no clue why. So: verify, retry, then fall back to
  # whatever source is currently default.
  spawn "$MIC_DEVICE"
  sleep 0.15
  if ! alive; then
    spawn "$MIC_DEVICE"
    sleep 0.35
  fi
  if ! alive; then
    spawn "@DEFAULT_SOURCE@"
    sleep 0.35
  fi
  if ! alive; then
    note "could not start recording: $(head -1 "$RECLOG" 2>/dev/null)"
    exit 1
  fi
  ;;

stop)
  # Keep recording a moment past key release: catches the final syllable and
  # gives whisper trailing silence, which it needs to transcribe the last word.
  sleep 0.25
  kill "$(cat "$PIDFILE" 2>/dev/null)" 2>/dev/null
  sleep 0.10

  size=$(stat -c %s "$AUDIO" 2>/dev/null || echo 0)
  if [ "$size" -lt "$MIN_BYTES" ]; then
    note "no audio captured (${size}B). $(head -1 "$RECLOG" 2>/dev/null)"
    exit 1
  fi

  TEXT="$("$WHISPER" \
    -m "$MODEL" \
    -f "$AUDIO" \
    -l en \
    -nt \
    --no-speech-thold 0.15 \
    2>/dev/null |
    sed -E '/^[[:space:]]*\[/d' |
    tr '\n' ' ' |
    sed -E 's/\[[A-Z_]+\]//g; s/\([a-z ]*\)//g; s/[[:space:]]+/ /g; s/^ //; s/ $//')"

  # whisper emits markers like [BLANK_AUDIO] / [SILENCE] for silence. Those are
  # not speech and must never be typed.
  case "$TEXT" in
    ""|"["*"]"|"."|"..."|"[BLANK_AUDIO]") TEXT="" ;;
  esac

  if [ -z "$TEXT" ]; then
    note "nothing recognised in $(awk "BEGIN{printf \"%.1f\", $size/32000}")s of audio"
    exit 0
  fi
  wtype "$TEXT"
  ;;
esac
