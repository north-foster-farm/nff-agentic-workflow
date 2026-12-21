# Code quality

## Limits

Defaults. A project sets its own in its `CLAUDE.md`, by the
exception steps below.

| Measure | Limit |
|---|---|
| Parameters to a function | 4 |
| Levels of nesting | 2 |
| Cognitive complexity of a function | 15 |
| Lines in a function | 25 |
| Lines in a file | 300 |

## Which code is held

- New code meets every rule.
- A modified file meets every rule, the whole file, not only the
  lines touched. In a file already over a limit, the first move is
  to extract the touched part to a new file that meets every rule,
  leaving a reference behind. The old file waits for its own split.
- Reader-facing text (copy, labels, messages) lives in a data object
  or data file and is passed in, never as a literal in template or
  rendering code, for the reason magic numbers are banned.
- A warning that is easy to fix is fixed when seen.
- Code waiting for a rewrite or a port gets no exemption.
- A fix made for a rule changes how the code is written, never what
  it does or what a test expects.
- A project has one formatter and one lint configuration for each
  language and, where the language allows, a type checker, a
  duplication check and a check for unused code. Its measured
  ceilings are recorded in the project.
- Every gate runs in the commit hook and in CI. Coverage only goes
  up: the figure on the day a gate is switched on is the floor.
- A rule that plainly has no bearing on a project is skipped, and
  the project's `CLAUDE.md` says so in one line.
- Match the surrounding code.

## Review guidelines

No linter checks these. Break one by saying why in the pull request.
The reviewer judges the reason.

- Short functions do most of the work: they make guard clauses and
  early returns safe. An early exit buried halfway down a long
  function is the thing to avoid.
- A constructor throws on bad input and never hands back a
  half-built object.
- A compound conditional becomes a named predicate, keeping the `&&`
  inside it so short-circuit evaluation still works.
- Don't over-extract. Values that change together stay together.
- State lives in as few places as it can, as high as it needs to
  go, and is passed down to components that only present it.

## Rule exceptions

A rule is broken, or a default limit overridden, only when the other
options are exhausted and a second, independent agent agrees. The
model is Sandi Metz's: break a rule when you can convince your pair.
This covers every rule here and every linter or gate a project runs,
extraction and text as data where either makes no sense in a change,
and the stall valve (holding only a file's modified lines) only
where extraction cannot be done in that change.

1. **Try to comply,** more than one way.
2. **Write the case:** the rule, the file and lines, each option
   tried and why it failed, the narrowest exception that would do (a
   line before a file, never a whole project), and what would let it
   be removed.
3. **A second agent reviews it.** It did not write the code and
   starts with fresh context. It is given the code and the case, not
   a request to approve. Its job is to find a way to comply. In a
   session with one agent, a subagent is the second agent.
4. **Accepted:** make the exception as narrow as accepted, with a
   code comment naming the rule, and log it at once where the
   project's `CLAUDE.md` says exceptions are logged: the place, the
   rule, the scope, what was tried, why it was stuck, the second
   agent's verdict, and what would remove it.
5. **Rejected:** do the work the second agent's way. A second
   refusal on the same case goes to James.

A design that names a skipped rule ahead of time puts the case in
the design, where it is reviewed once. Work that follows cites the
design and logs nothing. An exception is removed, and its log entry
marked, as soon as its reason is gone. Skipping a git hook and
routing around a permission refusal are never open to an exception.

## Refactoring a large file

1. Design the split in Markdown first: the modules, what moves
   where, what stays the public surface, and the order of the phases.
2. Split into smaller files, one phase at a time.
3. Then apply the rules to each new file, and keep refactoring.

A move is a move. A bug met on the way is its own commit, never part
of the phase. Unit tests run while working, and the end-to-end suite
after each phase. One agent carries a refactor from start to finish.
Agents in separate projects, and cloud runs that each build one
phase from the same design, are the exceptions.
