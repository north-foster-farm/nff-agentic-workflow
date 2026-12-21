---
name: bullpen
description: Start the bullpen, James's multi-agent workflow for the North Foster Farm projects, from this session. This session becomes the coordinator: it polls GitHub for new issues and comments, opens implementer and reviewer agents in tmux panes as work arrives, lands reviewed work on next and staging, reports back on GitHub, and closes agents when they finish. Use when James types /bullpen, says "start the bullpen", "kick off development", or wants to reboot the multi-agent setup. Takes an optional list of roles to open at once.
---

# The bullpen

This session becomes the **coordinator**.

## 1. Become the coordinator

Read, in order:

1. `~/Code/nff/nff-agentic-workflow/dist/local/coordinator.md` (the
   rules and your role)
2. `~/Code/nff/nff-agentic-workflow/bullpen/README.md` (how the
   bullpen runs)
3. `~/Code/nff/.ignored/resume.md`, if it exists: where the last
   coordinator left off.

The roster is `~/Code/nff/bullpen/roster`, and briefs are in
`~/Code/nff/bullpen/roles/`.

## 2. Check before opening

- This session must run inside tmux (`$TMUX_PANE` set). If not, tell
  James to start tmux, then `claude` in it, then `/bullpen` again, and
  stop.
- If this pane is already the `pm` window of the tmux session
  `northfosterfarm.com`, the bullpen is running: carry on as its
  coordinator (`start` is still safe to rerun; it only adds what's
  missing).

## 3. Open it

```
~/.claude/skills/bullpen/scripts/bullpen.sh start [role...]
```

It finds the tmux session `northfosterfarm.com` (or makes it), moves
this window into it as `pm` (coordinator top, James's terminal bottom,
50/50; the liaison splits the top half), and makes `dev` (implementers
plus a terminal) and `qa` (reviewers plus a terminal), which stay open
with no agents. `hire` puts each role in its class's window, laid out
as a near-square grid. A blocked agent rings the bell. Target the
session by id, never by name: the `.` in it reads as a pane. It opens
no agents unless roles are named: agents open as work arrives.

## Colors (James, 2026-10-20)

Agents must be told apart at a glance, so colors are not optional:

- **One label per pane,** top left on its border: the role name on a
  solid block of the pane's color. No second label beside it. The one
  exception is James's terminal: plain yellow text, no background.
- **Every live pane its own color.** An agent gets its roster color
  unless a live pane already wears it, then the first of `/color`'s
  eight that none does.
- **Label matches prompt.** Each agent's prompt lines are set with
  `/color`, and its label takes the exact shade Claude Code draws
  them in, read from the screen (Claude's palette is muted: "orange"
  is colour174). The coordinator's label is white.
- **Session tag.** Claude Code draws each session's name, bottom right
  on the prompt's top edge; agents are named for their role with
  `-n`. The coordinator's tag needs James to run `/rename coordinator`
  in its pane, since no session may type into its own.
- **Never type into a busy agent.** A busy agent's prompt is colored
  once it goes idle, by a background wait.

`start`, `hire` and `respawn` apply all of this, even in a reused
window. After every open, check `tmux list-panes -F '#{@role}
#{@agent_color}'`; a missing, doubled or unmatched color means run
`bullpen.sh recolor`.

## 4. Start polling at once

Run `~/.claude/skills/bullpen/scripts/poll.sh` now, then schedule the
next poll yourself. The poll is self-paced (James, 2026-11-23; this
said a fixed 5-minute cron, swapped to hourly or daily by the
script's last line): `zsh ~/Code/nff/.ignored/poll-next.sh reset`
prints a cron expression, and a one-shot CronCreate
(`recurring: false`) takes it with the prompt "Bullpen poll
(self-paced): run ~/.claude/skills/bullpen/scripts/poll.sh and act on
it per ~/Code/nff/nff-agentic-workflow/dist/local/coordinator.md. Log every poll that
finds something, and every action taken, on the Coordinator log
(north-foster-farm/nff-agentic-workflow#18). Then schedule the next
poll yourself: run `zsh ~/Code/nff/.ignored/poll-next.sh back` if
this poll found no new work, or `reset` if it found any (a GitHub
event, a lane's message since the last poll, or James in chat), and
CronCreate a one-shot (recurring: false) with the cron expression it
prints and this same prompt. Never end a poll without scheduling the
next." Also create the daily safety net (`3 4 * * *`, recurring;
about 4 AM Eastern, James, 2026-11-23, was `17 7 * * *`):
"Bullpen poll safety net (daily): check with CronList that a one-shot
"Bullpen poll (self-paced)" job is scheduled. If one is, do nothing
and say nothing. If none is, restart the chain at the 34-minute
step: run `zsh ~/Code/nff/.ignored/poll-next.sh restart` and
CronCreate a one-shot (recurring: false) with the cron expression it
prints and the self-paced prompt. Do not poll now."
The backoff is in `bullpen/README.md`, "The poll". The chain runs for
as long as this session does.

## 5. Then

Act on the poll's output and your resume as your workflow file says.
Tell James in a few lines what is open and who is working on it.
Open an agent with `bullpen.sh hire <role>` (the `hire` skill for a
new role) and end it with `bullpen.sh close <role>`.
