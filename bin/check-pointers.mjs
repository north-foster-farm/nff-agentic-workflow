#!/usr/bin/env node
// Checks that each given file carries the pointer to the workflow
// rules, word for word as pointer.md has it.
//
//   node bin/check-pointers.mjs [--root DIR] FILE...

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const USAGE = 'Usage: node bin/check-pointers.mjs [--root DIR] FILE...'

function parseArgs(argv) {
  const here = path.dirname(fileURLToPath(import.meta.url))
  const options = { root: path.resolve(here, '..'), files: [] }
  for (let i = 0; i < argv.length; i += 1) {
    if (argv[i] === '--root') options.root = path.resolve(argv[(i += 1)])
    else options.files.push(argv[i])
  }
  return options
}

function problemWith(file, pointer) {
  if (!fs.existsSync(file)) return `${file} does not exist`
  if (fs.readFileSync(file, 'utf8').includes(pointer)) return null
  return `${file} lacks the pointer in pointer.md`
}

function main() {
  const { root, files } = parseArgs(process.argv.slice(2))
  if (files.length === 0) {
    console.error(USAGE)
    process.exit(2)
  }
  const pointer = fs.readFileSync(path.join(root, 'pointer.md'), 'utf8').trim()
  const problems = files
    .map((file) => problemWith(file, pointer))
    .filter(Boolean)
  for (const problem of problems) console.error(problem)
  if (problems.length > 0) process.exit(1)
}

main()
