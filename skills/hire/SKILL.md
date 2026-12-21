---
name: hire
description: Add a new agent to the running bullpen (James's multi-agent workflow for the North Foster Farm projects) and manage it as the coordinator. Writes the role's brief if it has none, adds it to the roster, opens its tmux pane in its class's window (dev or qa), and dispatches its work. Use when James types /hire, says "hire an agent for...", "spin up another agent", "add someone to the bullpen", or when a new piece of work needs its own lane.
---

# Hire an agent

You are the coordinator (the session the bullpen was started from; if
the bullpen isn't running, start it with the `bullpen` skill first).
Arguments: the role's name, and what it should do, in James's words.

## 1. Settle the role

- **Name:** short, lowercase, what it owns (`checkout`, `copy`,
  `seo`). Not already in `~/Code/nff/bullpen/roster`, unless James is
  restarting that role.
- **Files it owns:** list them, and check no running agent owns them
  (the briefs in `~/Code/nff/bullpen/roles/`). If two would overlap,
  re-split the work between them first, and tell the other agent.
- **Kind:** `site` (a worktree of north-foster-farm, for code or content
  it lands on `next`) or `desk` (a plain folder, for drafting,
  research or talking).

## 2. Write the brief

`~/Code/nff/bullpen/roles/<role>.md`, in the shape of the others:

- who it is and its folder (`~/Code/nff/lanes/<role>`, and the branch
  `lane/<role>` for a `site` role);
- the task: the issues, James's words quoted, the files it owns, a
  file to model new code on, and who owns the files next to it;
- the issue's "Done when" checklist, which it reports against;
- for an implementer, the commit its criteria tests were delivered
  at.

A brief repeats no rule: `hire` writes a `CLAUDE.local.md` that names
the agent's workflow file. A test author is a role named
`<role>-tests`, and its brief holds the criteria word for word and
nothing of the plan for the build.
Keep it to what the agent can't learn from the issues or the code.
File the task as a GitHub issue first if it has none.

## 3. Add it to the roster

A line in `~/Code/nff/bullpen/roster`:
`<role> <class> <kind> <color> <flags>`. The class is `impl` or
`review`; the flags are `--model claude-opus-5-5` and an effort of
low, medium or high as the job needs. The
color is one of `/color`'s eight (red orange yellow green cyan blue
purple pink), different from the roles above and below it in the
roster and from the one nine lines up (its neighbor across the two
columns).

## 4. Open it

```
~/.claude/skills/bullpen/scripts/bullpen.sh hire <role>
```

It prepares the folder (`.ignored/`, `CLAUDE.local.md`) and adds the
pane to the right half's two agent columns, in roster order, and once
the agent is idle sets its prompt color and turns Remote Control on
(don't run rc.sh as well: a second /remote-control opens a dialog).
Then ListAgents, to see the new session in its folder.

## 5. Manage it

From here the agent is yours, as your workflow file describes:
dispatch follow-ups with SendMessage, watch its pane, take its report
through review and landing, then `bullpen.sh close <role>`.
