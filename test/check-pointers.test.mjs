// Criteria tests 12 and 13 for bin/check-pointers.mjs, from
// .ignored/build-criteria.md.

import assert from 'node:assert/strict'
import path from 'node:path'
import test from 'node:test'
import { fileURLToPath } from 'node:url'

import { makeFixture, run } from './support.mjs'

const TOOL = fileURLToPath(
  new URL('../bin/check-pointers.mjs', import.meta.url),
)

const POINTER_FILE = '\n  Rules live in AGENTS.md.\nRead it first.  \n\n'
const POINTER = 'Rules live in AGENTS.md.\nRead it first.'

test('12. The pointer check passes when every file carries the pointer',
  (t) => {
    const root = makeFixture(t, {
      'pointer.md': POINTER_FILE,
      'CLAUDE.md': `# Project\n\n${POINTER}\n\nMore notes.\n`,
      'docs/AGENTS-cloud.md': `${POINTER}`,
    })
    const files = ['CLAUDE.md', 'docs/AGENTS-cloud.md'].map((rel) =>
      path.join(root, rel),
    )

    const result = run(TOOL, ['--root', root, ...files])
    assert.equal(result.status, 0, result.stderr)
  },
)

test('13. The pointer check fails on a file without it', (t) => {
  const root = makeFixture(t, {
    'pointer.md': POINTER_FILE,
    'has-pointer.md': `# Has\n\n${POINTER}\n`,
    'lacks-pointer.md': '# Lacks\n\nRules live in AGENTS.md.\n',
  })
  const files = ['has-pointer.md', 'lacks-pointer.md', 'missing.md'].map(
    (rel) => path.join(root, rel),
  )

  const result = run(TOOL, ['--root', root, ...files])
  assert.equal(result.status, 1)
  for (const name of ['lacks-pointer.md', 'missing.md']) {
    assert.ok(
      result.stderr.includes(name),
      `stderr names ${name}: ${result.stderr}`,
    )
  }

  const bare = run(TOOL, ['--root', root])
  assert.equal(bare.status, 2)
  assert.match(bare.stdout + bare.stderr, /usage/i)
})
