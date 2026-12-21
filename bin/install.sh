#!/bin/bash
# Links this clone into the places the Mac already looks, so every
# older path resolves here. Safe to run again. It never replaces a
# real file or folder: it says what is in the way and stops.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"

link() {
  local target="$1" name="$2"

  if [ -L "$name" ]; then
    /bin/rm -f "$name"
  elif [ -e "$name" ]; then
    echo "install: $name exists and is not a link. Move it away first." >&2
    exit 1
  fi
  mkdir -p "$(dirname "$name")"
  ln -s "$target" "$name"
  echo "linked $name"
}

link "$root/bullpen" "$HOME/Code/nff/bullpen"
link "$root/skills/bullpen" "$HOME/.claude/skills/bullpen"
link "$root/skills/hire" "$HOME/.claude/skills/hire"
link "$root/rules/writing.md" "$HOME/.claude/rules/writing.md"

"$root/bin/sync.sh"
