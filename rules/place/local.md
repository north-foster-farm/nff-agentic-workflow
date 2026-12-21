# Where you run: James's Mac

## The shell

The Bash tool hangs forever on a `<` it reads as a redirect. The
command never runs and shows no output.

- No heredocs (`<<`), no `< file` input redirects, and no
  double-quoted string that holds a `<`. Single-quote a pattern with
  `<` in it, or write `[<]`.
- Write scripts and commit messages to files with the Write tool and
  run or pass them by absolute path (`git commit -F file`).
- Never `cd`. It is James's zsh function, which lists the folder and
  can sleep forever. Use absolute paths, `git -C DIR` and
  `npm --prefix DIR`.
- `cp` and `mv` ask before they overwrite and wait forever. Write
  `/bin/cp -f` and `/bin/mv -f`.
- Never put backticks inside a double-quoted string: zsh runs them.
- Always `git --no-pager` for a command that may print a lot.
- A command with no progress and no output has hung. Stop it and
  run it again without the `<`.

## Where things are

- Stay inside the project's workspace and the temporary folders your
  session gives you. Never read, list or search anywhere else in
  James's home folder unless he names the exact path.
- Something James says he provided is in the `.ignored/` folder at
  the project root. Screen recordings are in `.ignored/audits/raw/`.
- Your own untracked files (resume file, drafts, screenshots,
  scripts you will run twice) go in `.ignored/` at your own root.
  Git ignores it. Never commit it.
- Node comes from mise, pinned by the project. If npm refuses the
  Node version, put the pinned one first on `PATH`. Never install
  another Node or edit the pin to get past it.

## The browser

Never open a page in James's own browser. A shim refuses any browser
launch but the agents' separate Firefox profile, and a hook keeps a
turn from ending while that Firefox is open. A tool that wants a
browser login is a blocker to report.

## The load

Several agents share this Mac.

- Before a commit whose hook runs the suite, or any local test run,
  check `uptime` and wait while the 1-minute load is over 60.
- Every heavy run (such a commit, a test suite, a build, a lint of
  the whole repository) takes its turn through
  `bullpen/run-heavy.sh COMMAND ARGS` in the workflow repository,
  in the foreground. Exit 75 means no turn came: report it.
- Run one test file while you work and the full suite only before a
  commit. Close a headless browser as soon as you are done with it.
- Every agent shares one GitHub rate limit. Watch a run with one
  watcher, no more often than every 3 minutes, and stop it when the
  run ends.

## What the status line reads

James's status line reads recorded results, never an agent's report.
Run builds and tests through npm scripts (`npm run build`,
`npm test`, `npm run e2e`), which are recorded. For a command with
no npm script, use `report_run test -- COMMAND` (or `build`, or
`e2e`). A failure resets the other results, so after fixing a
failing run, run the others again.
