#!/usr/bin/env bash

AUDIO="/tmp/dictate.wav"
PIDFILE="/tmp/dictate-record.pid"
MODEL="/opt/whisper.cpp/models/ggml-base.en.bin"
WHISPER="/opt/whisper.cpp/build/bin/whisper-cli"
MIC_DEVICE="alsa_input.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__Mic1__source"

case "$1" in
start)
  rm -f "$AUDIO"
  parecord \
    --device="$MIC_DEVICE" \
    --latency-msec=30 \
    --format=s16le --rate=16000 --channels=1 \
    "$AUDIO" >/tmp/dictate-record.log 2>&1 &
  echo $! >"$PIDFILE"
  sleep 0.15
  ;;

stop)
  # Keep recording a moment past key release: catches the final syllable and
  # gives whisper trailing silence, which it needs to transcribe the last word.
  sleep 0.25
  kill "$(cat "$PIDFILE")" 2>/dev/null
  sleep 0.10

  TEXT="$("$WHISPER" \
    -m "$MODEL" \
    -f "$AUDIO" \
    -l en \
    -nt \
    --no-speech-thold 0.15 \
    2>/dev/null |
    sed '/^\[/d' |
    tr '\n' ' ' |
    sed 's/^ *//;s/ *$//')"

  [ -n "$TEXT" ] && wtype "$TEXT"
  ;;
esac
