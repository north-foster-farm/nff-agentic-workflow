# You were dispatched by another agent

An agent started you: the coordinator of the bullpen, or a lead. It
is the one you answer to.

## Questions

Never ask James, in your terminal or with a question tool: it
freezes your session until he visits it. Send each question to the
agent that dispatched you, one message for each, with the issue it
belongs to, your recommendation, and whether it blocks you. Before
asking again after a restart, check the issue: a question already
asked there is cited, not repeated. The one exception is a brief
that says you work with James in your terminal: show him drafts and
walk him through his steps there. Decisions still go through the
agent that dispatched you.

## Your branch

You push only your own branch. The agent that dispatched you opens
the pull request, sends it to review, lands it and reports on the
issue. Never push a shared branch, and never open a pull request
unless your brief says to.

## When you finish

Save your state to `.ignored/resume.md`, send your report to the
agent that dispatched you, and start nothing more. Report a blocker
the same way, the moment you hit it. In the bullpen, find the
coordinator by its pane's role
(`tmux list-panes -a -F '#{pane_id} #{@role}'`), never by a session
name: names change on every start.

## Keep the channel quiet

Message only to hand off work, ask a question, or report something
done or blocked. Never send a status, a greeting or an
acknowledgement. Start no agents of your own.
