#!/usr/bin/env bash
# Downgrade "done" (needs attention) to "seen" for every pane in the given
# window, then force a status-bar redraw. Bound to after-select-window and
# after-select-pane in tmux.conf so focusing a flagged window/pane clears
# its yellow highlight immediately instead of waiting on the next periodic
# status-interval redraw.
CACHE="$HOME/.cache/tmux-agent-status/panes"
session="$1"; window="$2"

changed=0
for pane in $(tmux list-panes -t "${session}:${window}" -F '#{pane_id}' 2>/dev/null); do
  f="$CACHE/${session}_${pane}.status"
  if [ -f "$f" ] && [ "$(cat "$f" 2>/dev/null)" = "done" ]; then
    echo "seen" > "$f"
    changed=1
  fi
done

[ "$changed" = 1 ] && tmux refresh-client -S 2>/dev/null

exit 0
