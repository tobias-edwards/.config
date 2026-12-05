#!/usr/bin/env bash
# Emit the tmux window-status style for a window: yellow if any pane's Claude
# agent is "done" (needs attention), else the normal/current gruvbox grey.
# Colours mirror the GREY_*/YELLOW vars in tmux.conf (kept in sync by hand).
CACHE="$HOME/.cache/tmux-agent-status/panes"
EPOCH_FILE="$HOME/.cache/tmux-agent-status/.server-epoch"
MUTE_FILE="$HOME/.cache/tmux-agent-status/mutes/$1_$2.muted"
session="$1"; window="$2"; mode="$3"
GREY_1='#3a3735'; GREY_2='#a89984'; GREY_3='#32302f'; YELLOW='#d79921'

# tmux reuses pane IDs (%0, %1, ...) from scratch on every new server
# instance (e.g. tmux-continuum restoring a session after a restart), so
# stale cache files from a previous server can collide with unrelated panes
# in the new one. Detect a restart via the server PID and wipe the pane
# cache the first time we see a new one.
cur_pid=$(tmux display-message -p '#{pid}' 2>/dev/null)
stored_pid=$(cat "$EPOCH_FILE" 2>/dev/null)
if [ -n "$cur_pid" ] && [ "$cur_pid" != "$stored_pid" ]; then
  mkdir -p "$CACHE" 2>/dev/null
  rm -f "$CACHE"/*.status "$CACHE"/*.agent 2>/dev/null
  printf '%s' "$cur_pid" > "$EPOCH_FILE"
fi

attention=0
for pane in $(tmux list-panes -t "${session}:${window}" -F '#{pane_id}' 2>/dev/null); do
  f="$CACHE/${session}_${pane}.status"
  [ -f "$f" ] && [ "$(cat "$f" 2>/dev/null)" = "done" ] && { attention=1; break; }
done

# If this window is already the one you're looking at when a pane flips to
# "done", there's no separate focus event to clear it (clear-window-attention.sh
# only runs on after-select-window/-pane). Self-heal: show the flag for this
# one render, then downgrade to "seen" so it reverts on the next redraw.
if [ "$attention" = 1 ] && [ "$mode" = current ]; then
  for pane in $(tmux list-panes -t "${session}:${window}" -F '#{pane_id}' 2>/dev/null); do
    f="$CACHE/${session}_${pane}.status"
    [ -f "$f" ] && [ "$(cat "$f" 2>/dev/null)" = "done" ] && echo "seen" > "$f"
  done
fi

if [ "$attention" = 1 ]; then
  printf '#[fg=%s,bg=%s]' "$GREY_3" "$YELLOW"
elif [ "$mode" = current ]; then
  printf '#[fg=%s,bg=%s]' "$GREY_1" "$GREY_2"
else
  printf '#[fg=%s,bg=%s]' "$GREY_2" "$GREY_1"
fi

[ -f "$MUTE_FILE" ] && printf '%s ' "🔕"
