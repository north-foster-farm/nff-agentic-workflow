#!/usr/bin/env bash
# Parks idle agents: types /exit into each named role's pane when it is
# idle and its input box holds only dimmed suggestion text.
lanes="$HOME/Code/nff/lanes"
for role in "$@"; do
  if [ "$role" = qa ]; then
    dir="$HOME/Code/nff/north-foster-farm/.claude/worktrees/agent-a0293a438a2479a02"
  else
    dir="$lanes/$role"
  fi
  # The pane in the folder that runs Claude; a dead shell pane left
  # in the same folder once took the /exit instead (2026-09-28).
  pane=
  for p in $(tmux list-panes -t bullpen -F '#{pane_id} #{pane_current_path}' |
    awk -v d="$dir" '$2 == d { print $1 }'); do
    pid=$(tmux display -p -t "$p" '#{pane_pid}')
    for k in "$pid" $(pgrep -P "$pid"); do
      pgrep -P "$k" -x claude >/dev/null && pane=$p
    done
  done
  [ -n "$pane" ] || { echo "$role: no live pane"; continue; }
  if tmux capture-pane -p -t "$pane" | tail -15 | grep -qE 'esc to interrupt|… \([0-9]'; then
    echo "$role: busy, left running"; continue
  fi
  line=$(tmux capture-pane -p -e -t "$pane" | grep '❯' | tail -1)
  text=$(printf '%s' "$line" | sed -E 's/\x1b\[[0-9;]*m//g; s/^❯//; s/\xc2\xa0//g; s/^[[:space:]]+//; s/[[:space:]]+$//')
  if [ -n "$text" ] && [[ "$line" != *$'\e[2m'* ]]; then
    echo "$role: has typed input, left running"; continue
  fi
  tmux send-keys -t "$pane" -l '/exit'
  # Without a pause the Enter can land before the text (2026-09-28).
  sleep 1
  tmux send-keys -t "$pane" Enter
  echo "$role: parked"
done
