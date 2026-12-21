#!/bin/bash
# One heavy run at a time across every lane (coordinator, 2026-11-22).
# Two were tried from 11:05 to 11:45 ET: the load reached 147.
# The turn waits for a load under 100 (60 until 2026-11-23 00:40 ET:
# a holder sat 24 minutes on a load of 60 to 75 it could not lower).
# Lanes that each wait for a load under 60 all start together the
# moment it dips, spike it past 200, and crawl. This takes a turn
# instead: it queues in arrival order, waits for the shared lock, then
# for the load, then runs the command in the FOREGROUND and releases.
#
# Usage: ~/Code/nff/bullpen/run-heavy.sh COMMAND [ARGS...]
#   e.g. run-heavy.sh git commit -F .ignored/msg.txt
#        run-heavy.sh npm test
# Env:  HEAVY_MAX_LOAD (default 60), HEAVY_WAIT_MIN (default 60):
#       give up, exit 75, after that many minutes without a turn.
# Never run it from inside a git hook.
#
# Replace this file only by `mv` of a new file over it: bash reads a
# running script from disk as it goes.

base="$HOME/Code/nff/bullpen"
lock="$base/.heavy.lock"
lock2="$base/.heavy.lock2"
mine=""
queue="$base/.heavy.queue"
max="${HEAVY_MAX_LOAD:-100}"
deadline=$(( $(date +%s) + ${HEAVY_WAIT_MIN:-60} * 60 ))

if [ $# -eq 0 ]; then
  echo "usage: run-heavy.sh COMMAND [ARGS...]" >&2
  exit 64
fi

mkdir -p "$queue"
ticket="$queue/$(date +%s)-$(printf '%07d' "$$")"
echo "$PWD: $*" > "$ticket"

release() {
  rm -f "$ticket"
  [ -n "$mine" ] && [ "$(cat "$mine/pid" 2>/dev/null)" = "$$" ] \
    && rm -rf "$mine"
}
trap release EXIT
trap 'exit 130' INT TERM

# The oldest ticket whose process is still alive; dead ones are swept.
first_ticket() {
  local t pid
  for t in $(ls "$queue" 2>/dev/null | sort); do
    pid=$((10#${t##*-}))
    if kill -0 "$pid" 2>/dev/null; then
      echo "$queue/$t"
      return
    fi
    rm -f "$queue/$t"
  done
}

while true; do
  if [ "$(first_ticket)" = "$ticket" ] && [ ! -d "$lock2" ]; then
    for l in "$lock"; do
      if mkdir "$l" 2>/dev/null; then
        mine="$l"
        echo "$$" > "$l/pid"
        echo "$PWD: $*" > "$l/what"
        # Out of the line, so the next ticket can take the other slot.
        rm -f "$ticket"
        break 2
      fi
    done
  fi
  # A holder that died without releasing: clear its slot.
  for l in "$lock" "$lock2"; do
    holder=$(cat "$l/pid" 2>/dev/null)
    if [ -n "$holder" ] && ! kill -0 "$holder" 2>/dev/null; then
      rm -rf "$l"
    fi
  done
  if [ "$(date +%s)" -ge "$deadline" ]; then
    echo "run-heavy: no turn; held by $(cat "$lock/what" 2>/dev/null)" >&2
    exit 75
  fi
  sleep 5
done

# Holding the turn: wait out load that isn't ours.
while true; do
  load=$(sysctl -n vm.loadavg | awk '{print $2}')
  if awk -v l="$load" -v m="$max" 'BEGIN { exit !(l < m) }'; then
    break
  fi
  if [ "$(date +%s)" -ge "$deadline" ]; then
    echo "run-heavy: load $load never fell under $max" >&2
    exit 75
  fi
  sleep 15
done

# A run that outlives its limit is stopped, with its children, so one
# hung test cannot hold the turn (2026-11-23: a hung test file held it
# 31 minutes). HEAVY_RUN_MAX_MIN, default 20; exit 124 means it was
# stopped for time.
limit="${HEAVY_RUN_MAX_MIN:-20}"
echo "run-heavy: load $load, running (limit ${limit}m): $*"
if command -v gtimeout > /dev/null 2>&1; then
  gtimeout --kill-after=30 "${limit}m" "$@"
else
  "$@"
fi
status=$?
if [ "$status" -eq 124 ]; then
  echo "run-heavy: stopped after ${limit} minutes: $*" >&2
fi
echo "run-heavy: exit $status"
exit $status
