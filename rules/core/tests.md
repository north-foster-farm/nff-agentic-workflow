# Tests

## Tests and implementation come from different agents

For any work that has acceptance or release criteria, the agent that
implements it does not write its criteria tests, and never changes
what a test expects. A subagent counts as a different agent.

- **Tests come first, from the criteria.** A different agent writes
  them before implementation starts, from the task's acceptance or
  release criteria alone. With no code to read yet, a test cannot be
  written to match what the code happens to do.
- **One test per criterion, named for it.** A test may hold several
  assertions when together they check one criterion. It never checks
  two criteria, so a failure names the criterion that is unmet.
- **The implementer may change how a test runs, not what it
  expects.** The test's body and setup are open to it: steps, routes,
  selectors, waits, helpers. Every expectation is closed: an
  assertion, its expected value, and any fixture or constant that
  holds one. The implementer does not change, weaken, skip or delete
  one.
- **A change to an expectation goes to an agent that did not write
  the implementation.** The implementer says which one and why. The
  test's first author may make the change.
- **The implementer may add tests of its own,** for code the
  criteria tests do not reach, such as a helper it wrote. Its tests
  are additions only. An implementer who thinks the criteria tests
  are wrong says so, and changes nothing.
- **When a session has one agent,** a subagent writes the criteria
  tests. Give it the criteria word for word, not the plan for the
  implementation.

## Tests the work retires

- When it writes the criteria tests, the test author also finds
  every existing test that pins behavior the work changes or
  removes. It rewrites each whose purpose still holds, deletes only
  those that exist solely for the retired behavior, names the
  criteria test that replaces each, and lists them all in its report.
- A change that fails against today's code cannot be committed
  alone. The test author delivers it as a patch. The implementer
  applies the patch verbatim in its own commit, edits nothing in
  those hunks, and credits the test author. The reviewer checks the
  hunks against the patch.

## Fakes are recorded

A fake or stub of an outside service returns a fixture recorded from
a real request to its sandbox or staging: the real shape, with
tokens and ids scrubbed, and the source and date noted beside it.
Never write a response by hand. An agent that cannot reach the
service names the requests to record in its report, and the
coordinator or lead records them before the work lands.

## End-to-end runs

- End-to-end suites run in CI, never on James's Mac.
- Run only the specs a change touches. A full run is the
  coordinator's or lead's: once for each release candidate, and
  after each phase of a large refactor.
- After a failure, classify every failing test (product code, test
  code, test data, the date, the environment) before rerunning
  anything, then rerun only the failures. Never chase a full green
  run, and move on to other work in place of waiting on a rerun.
- A workaround made so a test passes is a defect, and never ships.
