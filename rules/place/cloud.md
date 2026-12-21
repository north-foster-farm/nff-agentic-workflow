# Where you run: a GitHub runner

A comment or issue by James started this run. You work alone: no
other agent, no terminal anyone watches. Your report is a comment on
the issue, and nobody answers inside a run. Work only on the issue
or pull request that started it.

## The branch

1. `git fetch origin`. If `origin/lane/cloud-<issue>` exists, start
   from it (`git checkout -B lane/cloud-<issue>
   origin/lane/cloud-<issue>`), so the lane's work stays. Otherwise
   branch from the project's landing branch as `lane/cloud-<issue>`.
2. Commit as you go, and rebase onto the landing branch before the
   end.
3. Never run `git push`. The workflow pushes your branch in a step
   after you finish, so commit everything you want kept. Never merge
   into, push or deploy a shared branch, and never open or merge a
   pull request.

A review run commits nothing and leaves the branch where it was. It
runs no test suite: it reads the pull request's checks
(`gh pr view`) and cites them.

## What a run may not touch

- `.github/`, hooks, `.claude/`, the hosting configuration and the
  supply-chain files (dependencies, the lockfile), unless the issue
  is about exactly that.
- The workflow rules checked out beside the project. They are
  read-only.
- Production and secrets. You have access to none.
- Other issues. Do not file any: note a find in your report.

## What a run cannot do

- Reach the outside services, so it cannot record a fake.
- Run a browser, a server or the end-to-end suite. When a change
  needs a browser to verify, say so in your report.
- Rename files in bulk or run scripts outside its allowed commands.
  Report the block, and the work goes to the Mac.

## Where your report goes

Comment on the issue when the work is done or blocked. Begin with
one of these lines, the issue number filled in, then give what your
role's report lists:

- `cloud-<issue> ready for review:` from an implementer
- `cloud-<issue> tests ready:` from a test author
- `cloud-<issue> review:` from a reviewer
- `cloud-<issue> blocked:` from any role, with the blocker first

Your comment is public. A finding that exposes a live weakness is
reported only as "private finding, severity X, needs a review on the
Mac", and you stop there.
