#!/usr/bin/env node
// Splits a project's single known-issues file (pod-docs/known-issues.md) into one file per issue in pod-docs/known-issues/.
// Run it once, from the project root: node <pod>/skills/init/migrate-known-issues.js
// CommonJS on purpose: with no package.json around it, every Node version reads a .js file this way.
// Each "## " section becomes <slug>.md, with its text unchanged. It writes index.md, then deletes the old file.
// It commits nothing, and it stops before it changes anything if it can't do the whole split.
const { execFileSync } = require('node:child_process')
const { existsSync, mkdirSync, readFileSync, writeFileSync } = require('node:fs')
const { join } = require('node:path')

const OLD = join('pod-docs', 'known-issues.md')
const DIR = join('pod-docs', 'known-issues')
/** The index's title and intro, the same text /pod:init copies into new projects. */
const INDEX_TEMPLATE = join(__dirname, 'scaffold', 'pod-docs', 'known-issues', 'index.md')

const git = (root, ...args) => execFileSync('git', args, { cwd: root, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
const isTracked = (root, path) => {
  try { return git(root, 'ls-files', '--error-unmatch', path) !== '' } catch { return false }
}

/** The slug for a section title: lowercase words joined by "-". */
const slugOf = title => title.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')

/** The value of an **Applies to:** or **Who it affects:** line in a section, or the dash that marks none. */
function appliesTo(body) {
  const match = body.match(/\*\*(?:Applies to|Who it affects):?\*\*:?\s*(.+)/i)
  return match ? match[1].trim() : '—'
}

/**
 * Reads the old file into one entry per "## " section. Text before the first section must be only the "# " title.
 * Throws when it can't name every entry, so nothing is written.
 */
function parse(text) {
  const lines = text.split(/\r?\n/)
  // A "## " line inside a fenced code block (``` or ~~~) is text, not a heading.
  // Only the marker that opened a block closes it, so a ~~~ line inside a ``` block stays text.
  const isHeading = []
  let fence = null
  for (const line of lines) {
    const marker = line.match(/^\s*(```|~~~)/)?.[1]
    if (marker && (fence === null || marker === fence)) {
      fence = fence === null ? marker : null
      isHeading.push(false)
    } else {
      isHeading.push(fence === null && line.startsWith('## '))
    }
  }
  const first = isHeading.indexOf(true)
  if (first === -1) throw new Error('No "## " sections in pod-docs/known-issues.md: nothing to split, or the file has another shape.')
  const preamble = lines.slice(0, first).join('\n').trim()
  if (preamble && !/^# [^\n]*$/.test(preamble)) throw new Error('Text before the first "## " section is not just a "# " title. Move it by hand, then run this again.')

  const entries = []
  let current = null
  for (let i = first; i < lines.length; i++) {
    if (isHeading[i]) {
      current = { title: lines[i].slice(3).trim(), body: [] }
      entries.push(current)
    } else {
      current.body.push(lines[i])
    }
  }
  return entries.map(entry => {
    const slug = slugOf(entry.title)
    if (!slug) throw new Error(`The section "${entry.title}" has no name to make a file from. Rename it, then run this again.`)
    if (slug === 'index') throw new Error(`The section "${entry.title}" would overwrite index.md. Rename it, then run this again.`)
    const body = entry.body.join('\n').trim()
    return { slug, title: entry.title, body, applies: appliesTo(body) }
  })
}

/**
 * Splits the file: writes the files and index, then deletes the old one.
 * Throws, having changed nothing, when it can't do the whole split.
 */
function migrate(root) {
  if (!existsSync(join(root, OLD))) throw new Error('No pod-docs/known-issues.md: nothing to split.')
  if (git(root, 'status', '--porcelain').trim()) throw new Error('The git tree has changes. Commit or stash them first, so the split is easy to review.')
  if (!isTracked(root, OLD)) throw new Error('git does not track pod-docs/known-issues.md. Commit it first, so the split can be undone.')
  if (existsSync(join(root, DIR, 'index.md'))) throw new Error('pod-docs/known-issues/index.md already exists. Merge the two by hand, then run this again.')

  const entries = parse(readFileSync(join(root, OLD), 'utf8'))
  const slugs = new Set()
  for (const entry of entries) {
    if (slugs.has(entry.slug)) throw new Error(`Two sections make the same file name: ${entry.slug}.md. Rename one, then run this again.`)
    slugs.add(entry.slug)
    if (existsSync(join(root, DIR, `${entry.slug}.md`))) throw new Error(`pod-docs/known-issues/${entry.slug}.md already exists. Rename the section, then run this again.`)
  }

  const index = [
    readFileSync(INDEX_TEMPLATE, 'utf8').trimEnd(),
    '',
    ...entries.map(entry => `- [${entry.slug}](${entry.slug}.md) — ${entry.title} · Applies to: ${entry.applies}`),
    '',
  ].join('\n')

  mkdirSync(join(root, DIR), { recursive: true })
  for (const entry of entries) {
    writeFileSync(join(root, DIR, `${entry.slug}.md`), entry.body ? `# ${entry.title}\n\n${entry.body}\n` : `# ${entry.title}\n`)
  }
  writeFileSync(join(root, DIR, 'index.md'), index)

  git(root, 'rm', '-q', OLD)

  return [
    `Wrote ${entries.length} file(s) to pod-docs/known-issues/, and index.md with one line each.`,
    'Deleted pod-docs/known-issues.md.',
    'Check the split with `git status`, read each file, then commit.',
  ]
}

module.exports = { parse, migrate, slugOf, appliesTo }

if (require.main === module) {
  try {
    console.log(migrate(process.argv[2] ?? process.cwd()).join('\n'))
  } catch (error) {
    console.error(`Nothing changed. ${error.message}`)
    process.exit(1)
  }
}
