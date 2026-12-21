#!/bin/bash
# Enforces the bullpen browser rule (James, 2026-10-22) for agent
# sessions only (cwd under ~/Code/nff/lanes/ or a site worktree):
#   pre   PreToolUse on Bash: refuse any browser launch that does not use
#         the role's clean Firefox profile.
#   stop  Stop: refuse to end the turn while the role's Firefox runs.
mode="$1"
input=$(cat)
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
[ -n "$cwd" ] || cwd="$PWD"

lanes="$HOME/Code/nff/lanes/"
qa="$HOME/Code/nff/north-foster-farm/.claude/worktrees/"
case "$cwd" in
  "$lanes"*) role=${cwd#"$lanes"}; role=${role%%/*} ;;
  "$qa"*) role=qa ;;
  *) exit 0 ;;
esac
profile="$HOME/Code/nff/.ignored/firefox-agents/$role"
launch="open -na \"Firefox Developer Edition\" --args -no-remote"
launch="$launch -profile $profile <url>"

if [ "$mode" = pre ]; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
  # No local e2e, targeted runs included (James, 2026-10-22), until he
  # lifts it. CI still runs the suite.
  if printf '%s' "$cmd" | grep -qE \
    'playwright[[:space:]]+test|npm[[:space:]]+run[[:space:]]+(test:)?e2e'; then
    reason="Bullpen rule (James, 2026-10-22): no local e2e of any kind."
    reason="$reason Write the specs; don't run them. Check with lint,"
    reason="$reason npm test, the Hugo build and screenshots."
    jq -n --arg r "$reason" '{hookSpecificOutput: {hookEventName:
      "PreToolUse", permissionDecision: "deny",
      permissionDecisionReason: $r}}'
    exit 0
  fi
  # Anything that opens a window on James's desktop: macOS `open`, or a
  # browser app's binary under /Applications. Headless Playwright and
  # scripts that only name a browser are fine.
  if printf '%s' "$cmd" | grep -qiE \
    '(^|[;&|(`]|\$\(|then|do|xargs)[[:space:]]*(command[[:space:]]+)?(/usr/bin/)?(open|xdg-open)([[:space:]]|$)|/Applications/[^ ]*(firefox|chrome|chromium|safari)'
  then
    if printf '%s' "$cmd" | grep -qF -- "-profile" \
      && printf '%s' "$cmd" | grep -qF -- "firefox-agents/$role" \
      && printf '%s' "$cmd" | grep -qF -- "-no-remote"; then
      exit 0
    fi
    # Quitting your own Firefox is allowed.
    if printf '%s' "$cmd" | grep -qE "pkill|kill " \
      && printf '%s' "$cmd" | grep -qF "firefox-agents/$role"; then
      exit 0
    fi
    # open on a plain file that is not a URL or HTML (e.g. a folder) is
    # still James's desktop: refuse it too.
    reason="Bullpen rule (James): agents never open pages or apps in"
    reason="$reason James's browser. Use your clean Firefox profile:"
    reason="$reason mkdir -p $profile && $launch"
    reason="$reason. Quit it when done:"
    reason="$reason pkill -f firefox-agents/$role"
    jq -n --arg r "$reason" '{hookSpecificOutput: {hookEventName:
      "PreToolUse", permissionDecision: "deny",
      permissionDecisionReason: $r}}'
  fi
  exit 0
fi

if [ "$mode" = stop ]; then
  # Don't loop: if this stop was already blocked once, let it through.
  active=$(printf '%s' "$input" | jq -r '.stop_hook_active // false')
  [ "$active" = true ] && exit 0
  if pgrep -f "firefox-agents/$role( |$)" >/dev/null; then
    reason="Your Firefox (profile firefox-agents/$role) is still open."
    reason="$reason Close your tabs and quit it before you finish:"
    reason="$reason pkill -f firefox-agents/$role (bullpen rule, James)."
    jq -n --arg r "$reason" '{decision: "block", reason: $r}'
  fi
  exit 0
fi
