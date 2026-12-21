#!/bin/bash
# Brings this clone up to date and makes the built rules read-only.
# Run at the start of a session or a lane. It never fails the caller:
# when the fetch does not work, the copy on disk is used and a line
# says so.
set -u

root="$(cd "$(dirname "$0")/.." && pwd)"

branch="$(git -C "$root" rev-parse --abbrev-ref HEAD 2>/dev/null)"
if [ "$branch" = "main" ]; then
  if ! git -C "$root" pull --ff-only -q 2>/dev/null; then
    echo "workflow: could not update, using the rules on disk" >&2
  fi
else
  echo "workflow: on branch $branch, not main: rules not updated" >&2
fi

if [ ! -f "$root/dist/local/lead.md" ]; then
  echo "workflow: $root/dist is missing. Run npm run build there." >&2
  exit 0
fi

find "$root/dist" -type f -exec chmod a-w {} +
