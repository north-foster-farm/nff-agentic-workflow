#!/usr/bin/env bash
# lease-push.sh BRANCH OLD NEW
#
# The bullpen's one route for a force-push (James, 2026-11-21). It
# moves a lane or parked branch on origin from OLD to NEW, and only
# when that is safe:
#
#   - BRANCH is lane/<name> or parked/<name>; next, staging, main and
#     every other ref are refused (those move only by fast-forward, or
#     inside a window James approves);
#   - origin still holds OLD for BRANCH (checked after a fetch, and
#     again by --force-with-lease at the push);
#   - NEW contains origin/next, so the branch is rebased onto next.
#
# Run it from any checkout of the site repository (the coordinator's
# is ~/Code/nff/lanes/release-check). It prints what it pushed, or why
# it refused, and exits non-zero on a refusal.

set -euo pipefail

die() { echo "lease-push: $*" >&2; exit 1; }

[ $# -eq 3 ] || die "usage: lease-push.sh BRANCH OLD NEW"
branch="$1" old="$2" new="$3"

[[ "$branch" =~ ^(lane|parked)/[A-Za-z0-9._-]+$ ]] ||
  die "refused: $branch is not lane/* or parked/*"

git rev-parse --git-dir > /dev/null 2>&1 || die "not in a git checkout"
url=$(git remote get-url origin)
[[ "$url" == *north-foster-farm/north-foster-farm* ]] ||
  die "refused: origin is $url, not the site repository"

git fetch -q origin

old_full=$(git rev-parse --verify -q "$old^{commit}") ||
  die "OLD $old is not a commit here"
new_full=$(git rev-parse --verify -q "$new^{commit}") ||
  die "NEW $new is not a commit here"
remote=$(git rev-parse --verify -q "refs/remotes/origin/$branch") ||
  die "origin has no $branch"

[ "$remote" = "$old_full" ] ||
  die "refused: origin/$branch is ${remote:0:8}, not ${old_full:0:8}"
[ "$new_full" != "$old_full" ] || die "nothing to push: NEW is OLD"
git merge-base --is-ancestor origin/next "$new_full" ||
  die "refused: ${new_full:0:8} does not contain origin/next"

git push -q --force-with-lease="refs/heads/$branch:$old_full" origin \
  "$new_full:refs/heads/$branch"
echo "lease-push: $branch ${old_full:0:8} -> ${new_full:0:8}"
