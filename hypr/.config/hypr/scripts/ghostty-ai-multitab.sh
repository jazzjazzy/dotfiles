#!/bin/bash

#ghostty \
#  --tab-title "Claude code" --command "claude" \
#  --tab-title "Gemini code" --command "gemini" \
#  --tab-title "Kimi k2"     --command "btop -n" \
#  --tab-title "Qwen code"   --command "zsh"
#

kitty @ launch --type=tab --tab-title="HTop" bash -c "htop"
#kitty @ launch --type=tab --tab-title="Logs" bash -c "tail -f /var/log/syslog"
#kitty @ launch --type=tab --tab-title="Network" bash -c "btop"
#:kitty @ launch --type=tab --tab-title="Shell" bash
