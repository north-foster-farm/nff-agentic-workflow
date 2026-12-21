// Shared fixture helpers for the criteria tests.

import { spawnSync } from 'node:child_process'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'

// Creates a fresh temporary root holding the given files and removes it
// when the test ends. Values that are not strings are written as JSON.
export function makeFixture(t, files) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'workflow-criteria-'))
  t.after(() => removeFixture(root))
  writeFiles(root, files)
  return root
}

export function writeFiles(root, files) {
  for (const [rel, content] of Object.entries(files)) {
    const file = path.join(root, rel)
    fs.mkdirSync(path.dirname(file), { recursive: true })
    if (fs.existsSync(file)) fs.chmodSync(file, 0o644)
    const text = typeof content === 'string'
      ? content
      : JSON.stringify(content, null, 2) + '\n'
    fs.writeFileSync(file, text)
  }
}

// Makes every file and folder writable again, then deletes the root.
export function removeFixture(root) {
  if (!fs.existsSync(root)) return
  const restore = (dir) => {
    fs.chmodSync(dir, 0o755)
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name)
      if (entry.isDirectory()) restore(full)
      else fs.chmodSync(full, 0o644)
    }
  }
  restore(root)
  fs.rmSync(root, { recursive: true, force: true })
}

// Lists every file under dir, as sorted paths relative to dir.
export function listFiles(dir) {
  if (!fs.existsSync(dir)) return []
  const found = []
  const walk = (sub) => {
    for (const entry of fs.readdirSync(path.join(dir, sub), {
      withFileTypes: true,
    })) {
      const rel = sub ? `${sub}/${entry.name}` : entry.name
      if (entry.isDirectory()) walk(rel)
      else found.push(rel)
    }
  }
  walk('')
  return found.sort()
}

// Records the bytes, modification time and mode of every file under root.
export function snapshot(root) {
  const state = {}
  for (const rel of listFiles(root)) {
    const file = path.join(root, rel)
    const stat = fs.statSync(file)
    state[rel] = {
      bytes: fs.readFileSync(file),
      mtimeMs: stat.mtimeMs,
      mode: stat.mode,
    }
  }
  return state
}

// Runs a tool with the current Node, from a folder outside the fixture.
export function run(script, args) {
  const result = spawnSync(process.execPath, [script, ...args], {
    cwd: os.tmpdir(),
    encoding: 'utf8',
  })
  return {
    status: result.status,
    stdout: result.stdout,
    stderr: result.stderr,
  }
}
