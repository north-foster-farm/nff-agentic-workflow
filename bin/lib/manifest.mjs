// Reads bundles.json and the sources under rules/, and reports every
// way the two disagree. Nothing here writes a file.

import fs from 'node:fs'
import path from 'node:path'

const HEADING = /^(#{1,2})\s+(.*)$/
const FENCE = /^\s*(```|~~~)/

export function readManifest(root) {
  const file = path.join(root, 'bundles.json')
  return JSON.parse(fs.readFileSync(file, 'utf8'))
}

// Every Markdown file under rules/, as a path relative to it.
export function listSources(root) {
  const base = path.join(root, 'rules')
  if (!fs.existsSync(base)) return []
  return fs
    .readdirSync(base, { recursive: true })
    .map((name) => name.split(path.sep).join('/'))
    .filter((name) => name.endsWith('.md'))
    .sort()
}

function expandEntry(entry, manifest, errors, bundle) {
  if (!entry.startsWith('@')) return [entry]
  const group = (manifest.groups ?? {})[entry.slice(1)]
  if (group) return group
  errors.push(`${bundle}: group ${entry.slice(1)} is not defined`)
  return []
}

// The sources of one bundle, in order, with groups expanded.
export function expandBundle(name, manifest, errors) {
  const entries = manifest.bundles[name].sources ?? []
  return entries.flatMap((entry) =>
    expandEntry(entry, manifest, errors, name),
  )
}

function checkBundleSources(name, sources, known, errors) {
  const seen = new Set()
  for (const source of sources) {
    if (!known.has(source)) {
      errors.push(`${name}: source rules/${source} does not exist`)
    }
    if (seen.has(source)) {
      errors.push(`${name}: source rules/${source} is included twice`)
    }
    seen.add(source)
  }
}

function headingsOf(text) {
  const found = []
  let fenced = false
  for (const line of text.split('\n')) {
    if (FENCE.test(line)) fenced = !fenced
    const match = fenced ? null : HEADING.exec(line)
    if (match) found.push(match[2].trim())
  }
  return found
}

// One owner for each topic: no level 1 or 2 heading in two sources.
function checkHeadings(root, sources, errors) {
  const owner = new Map()
  for (const source of sources) {
    const file = path.join(root, 'rules', source)
    for (const heading of new Set(headingsOf(fs.readFileSync(file, 'utf8')))) {
      const key = heading.toLowerCase()
      const first = owner.get(key)
      if (first) {
        errors.push(
          `heading "${heading}" is in rules/${first} and rules/${source}`,
        )
      }
      owner.set(key, first ?? source)
    }
  }
}

// Returns { bundles: Map(name -> sources), errors }.
export function resolve(root, manifest) {
  const errors = []
  const sources = listSources(root)
  const known = new Set(sources)
  const used = new Set()
  const bundles = new Map()
  for (const name of Object.keys(manifest.bundles ?? {})) {
    const list = expandBundle(name, manifest, errors)
    checkBundleSources(name, list, known, errors)
    list.forEach((source) => used.add(source))
    bundles.set(name, list)
  }
  for (const source of sources) {
    if (!used.has(source)) errors.push(`rules/${source} is in no bundle`)
  }
  checkHeadings(root, sources, errors)
  return { bundles, errors }
}
