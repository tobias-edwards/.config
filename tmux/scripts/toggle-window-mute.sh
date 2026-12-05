#!/usr/bin/env bash
# Toggle the "muted" flag for a window. When muted, the Claude Code
# Notification hook (vendor/tmux-agent-status/hooks/better-hook.sh) skips
# playing the notification sound for that window, and agent-window-status.sh
# shows a 🔕 in the window status. Bound to prefix+m in tmux.conf.
MUTE_DIR="$HOME/.cache/tmux-agent-status/mutes"
mkdir -p "$MUTE_DIR"
session="$1"; window="$2"
f="$MUTE_DIR/${session}_${window}.muted"

if [ -f "$f" ]; then
  rm -f "$f"
else
  : > "$f"
fi

tmux refresh-client -S 2>/dev/null
exit 0
