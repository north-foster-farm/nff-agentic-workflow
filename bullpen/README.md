# The bullpen

How the coordinator runs agents on James's Mac: the commands, the
panes and the poll. The rules agents work by are not here. They are
built from `rules/` into `dist/`, and each agent reads the one file
for its role.

## Starting it

In tmux, open `claude` in `~/Code/nff` and type `/bullpen`. That
session becomes the coordinator: it reads
`dist/local/coordinator.md`, moves into the tmux session
`northfosterfarm.com` as its `pm` window, and starts polling GitHub.
The `dev` window holds implementers and test authors, and the `qa`
window holds reviewers. Both stay open with no agents: an agent
opens only when there is work for it.

```
~/.claude/skills/bullpen/scripts/bullpen.sh start [role...]
~/.claude/skills/bullpen/scripts/bullpen.sh hire <role>
~/.claude/skills/bullpen/scripts/bullpen.sh respawn <role>
~/.claude/skills/bullpen/scripts/bullpen.sh close <role>
~/.claude/skills/bullpen/scripts/bullpen.sh recolor
```

## Where everything lives

| Thing | Place |
|---|---|
| Rules for every agent | `rules/`, built into `dist/` |
| Launcher, poll and guards | `skills/bullpen/scripts/` |
| The `/bullpen` and `/hire` skills | `skills/` |
| Roster, heavy-run queue, browser shim | `bullpen/` |
| A dispatch's brief | `bullpen/roles/<role>.md`, untracked |
| An agent's folder | `~/Code/nff/lanes/<role>/` |
| An agent's notes | `.ignored/` in its folder |
| The coordinator's notes | `~/Code/nff/.ignored/` |

On the Mac, `~/Code/nff/bullpen`, `~/.claude/skills/bullpen` and
`~/.claude/skills/hire` are symlinks into this repository, so every
older path still resolves. `bin/install.sh` makes them.

A brief holds one dispatch: the issue, the files the agent owns, a
file to model new code on, and the "Done when" list. It is a working
file, often with James's words quoted, so it is never committed.

`hire` writes a `CLAUDE.local.md` into the agent's folder that names
its workflow file and its brief. A role whose folder has
`.ignored/resume.md` starts from that, and then reads
`.ignored/answers.md`, where the coordinator writes what James
answered while the agent was closed.

## The poll

`skills/bullpen/scripts/poll.sh` prints every issue, pull request,
comment, review and code-scanning alert that is new or edited since
its last run, across the organization, and one `PANE` line for each
live agent (`DIALOG`, `IDLE`, `TYPED` or `busy`).

The poll paces itself. The gap runs up the Fibonacci minutes 5, 8,
13, 21, 34, 55, 89, 144, 233, 377, 610, 987, then once a day, and any
new work drops it back to 5. After each poll the coordinator
schedules the next as a one-shot, and a daily safety net restarts the
chain if no one-shot is scheduled. The bullpen skill holds the exact
prompts.

## Panes

Every live pane has its own color, and its one border label matches
its prompt lines. `bullpen.sh recolor` repairs a pane that drifts.
Never switch a model by typing `/model` into a pane: it opens a
dialog that blocks the agent. The bullpen skill has the color rules.

## Load

The launcher sets no cap on agents (`BULLPEN_IMPL_CAP` and
`BULLPEN_REVIEW_CAP` set one for a run). The Mac's load decides, as
the coordinator's rules say, and heavy runs take turns through
`bullpen/run-heavy.sh`.

## Force-pushes

Every force-push the bullpen makes goes through
`skills/bullpen/scripts/lease-push.sh BRANCH OLD NEW`. It pushes
only `lane/*` and `parked/*`, only when origin still holds OLD and
NEW contains `origin/next`, and refuses everything else.

## Cloud runs

A dispatch comment on an issue starts a run of Claude Code on a
GitHub runner. The project's workflow checks this repository out
beside the project as `.workflow/`, and the run reads
`.workflow/dist/cloud/<role>.md` for the role the comment names. The
run pushes `lane/cloud-<issue>` and reports in a comment.
