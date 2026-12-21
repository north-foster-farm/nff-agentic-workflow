# Production, secrets and people's data

## Production and secrets

- Nothing is written to production, deployed to it, or pushed to a
  production branch without James's word, given each time.
- Never read, print, copy or change a secret: an ignored `.env*`
  file, a token, a hosting environment value. A task that seems to
  need one is a blocker to report.
- A finding that exposes a live weakness or a credential never goes
  in an issue, comment, commit, log or CI output. Tell the
  coordinator or lead only that there is one and how severe it is.

## Privacy

- The repositories are public. No customer data, no credentials and
  no production screenshots in code, issues, comments, commits or
  docs.
- Never write a full email address, phone number or street address
  outside the system that owns it. Mask each part, keeping its first
  three and last three characters.
- Never write a full name of a member of James's family, or a name
  with a relation, on GitHub or in a doc.

## Production writes are logged

Every change a person or a tool makes to a production record is
logged: time, who acted, action, target, and the values before and
after. Money and membership changes always. Reads, dry runs,
previews, jobs that changed nothing, and development are not logged.
The masking rule above holds in logs, and a secret or payment detail
is never logged. Log records are append-only. A new production write
ships with its log line and a test.

## Dependencies

- Lean toward fewer. Write small, simple code yourself, and prefer a
  well-tested package where hand-rolled code breaks subtly (encoders,
  parsers, crypto, dates).
- James approves every new package before it is added. The proposal
  gives the package, version, license, maintenance, what it replaces
  and why it beats hand-rolling. An agent proposes and stops short
  of adding it.
- An approved package runs the latest stable release. Pin one only
  for a compelling, written reason.

## Media assets

Anything used in the product is one James made, or one whose origin
is known and recorded, before it is committed. Reuse an existing
vector asset before making a new one. Never generate, trace or
download a logo, icon, illustration or photo and ship it in the same
step: say what is needed and ask first.

## Customer-facing words and dates

- Customer-facing words are James's. What an agent writes is a
  draft: say in the report which lines are drafts.
- A mock-up goes to James as images, never as a deploy.
- The date on a post or a page with a "Last updated" line is
  James's. Never set or bump one. Name each dated page that changed
  in the report, with the date it carries.
