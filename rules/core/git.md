# Git and GitHub

## Commits

- One commit for each logical change, not one for each editing
  session.
- The title is imperative, in sentence case, 50 characters or fewer,
  with no trailing period and no issue or pull request number.
- Then a blank line, a one-sentence summary, a blank line, and the
  rest of the body: what changed and why, as Markdown prose or `- `
  bullets, wrapped at 72 characters. Only a URL may run longer.
- No trailers of any kind, `Co-Authored-By` included, unless the
  project's `CLAUDE.md` defines one.
- Stage explicit paths, never a directory. Leave no screenshot,
  scratch file or build output in a commit.
- A project's `CLAUDE.md` may set its own commit form. Where it
  does, that form holds in that project.

## Hooks

Never skip a git hook (`--no-verify`, `-n`, a changed hooks path). A
hook that fails on something outside your work is reported, not
bypassed. A rebase replays commits without running any hook, so run
the project's check on each replayed commit before pushing.

## Text on GitHub

- No hard line breaks in issues, pull requests or comments. The
  page wraps them.
- An issue, pull request or finding is never cited by number alone.
  Give its title, or a short one, every time.
- A workflow starts a cloud run for any comment that holds the
  Claude app's trigger handle (an at sign followed by "claude").
  Write "the Claude app" in prose. Only a deliberate dispatch
  comment holds the handle.
