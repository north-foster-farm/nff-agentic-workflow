# nff-agentic-workflow

The one home for how James's agents work: the rules every agent
follows, and the bullpen that runs them. Each rule is written once,
under `rules/`. No project file, brief or note restates one.

## What an agent reads

One file, for its role and the place it runs:

| | On James's Mac | On a GitHub runner |
|---|---|---|
| James is talking to it | `dist/local/lead.md` | |
| Coordinator of the bullpen | `dist/local/coordinator.md` | |
| Implementer | `dist/local/implementer.md` | `dist/cloud/implementer.md` |
| Test author | `dist/local/test-author.md` | `dist/cloud/test-author.md` |
| Reviewer | `dist/local/reviewer.md` | `dist/cloud/reviewer.md` |

`bundles.json` says which sources make up each file. Every agent
gets the core (how we work, tests, safety, commits) and the code
rules, then the page for its role and the page for its place. Agents
on the Mac also get landing, issues and approvals, which no cloud
run does. A cloud run gets the writing rules, which the Mac loads by
itself.

A project points its agents here with the block below, word for
word, in its `CLAUDE.md`. The same block is in `~/.claude/CLAUDE.md`
on the Mac. `pointer.md` is its source, and
`node bin/check-pointers.mjs FILE...` checks a file carries it.

## Workflow: read this first

Before anything else, read one file and follow it for the whole
session: `<root>/dist/<place>/<role>.md`.

- `<root>` is `.workflow` on a GitHub runner and
  `~/Code/nff/nff-agentic-workflow` on James's Mac.
- `<place>` is `cloud` on a GitHub runner and `local` on the Mac.
- `<role>` is the role your dispatch names: `implementer`,
  `test-author`, `reviewer` or `coordinator`. With no role named, on
  the Mac James is talking to you directly and you are the `lead`,
  and on a GitHub runner you are the `implementer`.

Every workflow rule lives there and nowhere else. If the file is
missing, stop and say so.

## Changing a rule

1. Edit the source under `rules/`. A new source goes into
   `bundles.json`.
2. `npm run build` writes `dist/`. The built files are read-only and
   are never edited by hand.
3. `npm test` and `npm run check` pass. The check fails when `dist/`
   is stale, when two sources hold the same heading (one owner for
   each topic), when a source is in no bundle, or when a file is over
   its line budget.
4. Open a pull request. James approves every rule change there.

## How the rules reach an agent

- **On a GitHub runner,** the project's workflow checks this
  repository out fresh, beside the project, as `.workflow/`.
- **On the Mac,** there is one clone, at
  `~/Code/nff/nff-agentic-workflow`, on `main`. `bin/sync.sh` pulls
  it and falls back to the copy on disk when the pull fails.
  `bin/install.sh` links the bullpen and its skills from the places
  the Mac already looks.

Work in flight finishes under the rules it was dispatched with.

## What else is here

- `bullpen/` and `skills/`: the multi-agent setup on the Mac.
  `bullpen/README.md` says how it runs.
- `bin/`: the build, the pointer check, install and sync.
- `test/`: the build's criteria tests.

## License

None. This repository is public so that cloud runs can read it, not
because it is open source. All rights reserved.
