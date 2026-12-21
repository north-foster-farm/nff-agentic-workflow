#!/usr/bin/env bash
# One line per lane: resume age, unhandled answers.md lines (above a
# "Done" heading), and the first line of the resume's "Next" if any.
lanes="$HOME/Code/nff/lanes"
qa="$HOME/Code/nff/north-foster-farm/.claude/worktrees/agent-a0293a438a2479a02"
now=$(date +%s)
for d in "$lanes"/* "$qa"; do
  role=$(basename "$d")
  [ "$d" = "$qa" ] && role=qa
  r="$d/.ignored/resume.md"
  a="$d/.ignored/answers.md"
  age=-
  [ -f "$r" ] && age=$(( (now - $(stat -c %Y "$r")) / 60 ))m
  open=0
  if [ -f "$a" ]; then
    open=$(awk '/^#+ *Done/ { exit } NF { n++ } END { print n + 0 }' "$a")
    aage=$(( (now - $(stat -c %Y "$a")) / 60 ))m
  else
    aage=-
  fi
  printf '%-15s resume %-6s answers %-6s open-lines %s\n' \
    "$role" "$age" "$aage" "$open"
done
