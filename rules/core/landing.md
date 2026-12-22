# Landing, issues and approvals

## Branches and landing

- History is curated and linear. No merge commits on a shared
  branch, and a force-push to one only inside a window James
  approves.
- Work happens on a branch of its own. Before it lands it is
  squashed to as few atomic commits as it needs and rebased onto the
  branch it lands on, so the landing is a fast-forward.
- Every change lands through a pull request. Nothing goes onto a
  shared branch straight from a working branch.
- Where the project names no other way to land: force-push the
  squashed, rebased branch first, then fast-forward the shared
  branch to it, so GitHub marks the pull request merged. Then delete
  the working branch, local and remote.
- A release pull request lists, as `#N`, the pull requests it
  ships, and is opened when the release is planned.
- In a conflict, keep both sides' intent and never drop someone
  else's change. Where the two cannot both stand, the newer change
  to those lines wins, and every line that ends up different is
  explained. A conflict in a release pull request is fixed the day
  it appears.
- The project's `CLAUDE.md` names its branches, who moves each, and
  its release process. Only the agent it names moves a shared
  branch.

## What lands without asking

- Finished work, reviewed and with its checks green on a branch
  rebased onto its target, lands at once on the branch that takes
  reviewed work, without asking James for each one (James,
  2026-12-21). A question for him or an approval of his still open
  does not hold it: those are settled before or after. Say what
  landed afterward.
- The staging site follows. It may hold work James has not reviewed,
  since it is where he reviews, a screen or wording above all. The
  project's release document says when staging moves, and this rule
  sets no hold on it.
- Nothing with an open question or an unapproved item reaches
  production.
- A change to CI, secrets or permissions waits for James before it
  lands.

## Issues

- Every to-do, bug and follow-up is an issue in the repository it
  belongs to, filed when it surfaces, in a milestone. Never a line
  in a notes doc or a catch-all issue. An agent that may not file
  (a cloud run) puts the find in its report.
- Search open and closed issues before filing. Build on an existing
  spec, and never write it again.
- An issue's body is its current truth: the spec, the status and a
  "Done when" list, ticked as each box is met. The comments are the
  narrative. When a comment or James in chat settles a decision or
  changes scope, edit the body in the same turn.
- Milestones are the roadmap. A milestone is edited or closed the
  moment its scope changes.
- Close what is done or superseded as soon as you notice it.

## Approvals and questions for James

- James approves only in a pull request. Request his review, and
  post a comment that tags him and says exactly what he is
  approving.
- When confirming means doing something (a phone check, a staging
  page, a command), the comment gives a short numbered list, each
  step with its pass condition.
- A question for James is asked on the pull request it concerns or
  in chat, never in an issue, a log or a doc. It comes with a
  recommendation.
- Anything that needs his attention links to the exact comment.
