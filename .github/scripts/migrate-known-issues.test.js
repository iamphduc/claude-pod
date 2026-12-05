// Tests for skills/init/migrate-known-issues.js, on scratch git repos. Run: node --test .github/scripts/migrate-known-issues.test.js
const { test } = require('node:test')
const assert = require('node:assert/strict')
const { execFileSync } = require('node:child_process')
const { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require('node:fs')
const { tmpdir } = require('node:os')
const { join } = require('node:path')
const { migrate, parse, slugOf, appliesTo } = require('../../skills/init/migrate-known-issues.js')

const git = (root, ...args) =>
  execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false', ...args], { cwd: root, encoding: 'utf8' })

/** A committed project with pod-docs/known-issues.md holding the given text. */
function project(t, oldText, extra = {}) {
  const root = mkdtempSync(join(tmpdir(), 'pod-ki-'))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  git(root, 'init', '-q', '-b', 'main')
  mkdirSync(join(root, 'pod-docs'), { recursive: true })
  writeFileSync(join(root, 'pod-docs', 'known-issues.md'), oldText)
  for (const [path, text] of Object.entries(extra)) {
    mkdirSync(join(root, path, '..'), { recursive: true })
    writeFileSync(join(root, path), text)
  }
  git(root, 'add', '-A')
  git(root, 'commit', '-qm', 'init')
  return root
}

const OLD = `# Known issues

## Tests need Docker

**What:** the suite starts a database.

**Applies to:** the api package

## Port 3100 is reserved

**What:** the local test API binds 3100 to 3199.
`

test('splits each section into a file and writes the index', t => {
  const root = project(t, OLD)
  migrate(root)
  assert.equal(readFileSync(join(root, 'pod-docs/known-issues/tests-need-docker.md'), 'utf8'),
    '# Tests need Docker\n\n**What:** the suite starts a database.\n\n**Applies to:** the api package\n')
  const index = readFileSync(join(root, 'pod-docs/known-issues/index.md'), 'utf8')
  assert.match(index, /- \[tests-need-docker\]\(tests-need-docker\.md\) — Tests need Docker · Applies to: the api package/)
  assert.match(index, /- \[port-3100-is-reserved\]\(port-3100-is-reserved\.md\) — Port 3100 is reserved · Applies to: —/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), false)
})

test('stops and changes nothing when there are no sections', t => {
  const root = project(t, '# Known issues\n\nJust prose.\n')
  assert.throws(() => migrate(root), /No "## " sections/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues')), false)
})

test('stops when text before the first section is more than a title', t => {
  const root = project(t, '# Known issues\n\nA long intro that is not a title.\n\n## One\n\nbody\n')
  assert.throws(() => migrate(root), /Text before the first/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues/index.md')), false)
})

test('stops when a file with the same name already exists', t => {
  const root = project(t, OLD, { 'pod-docs/known-issues/tests-need-docker.md': 'mine\n' })
  assert.throws(() => migrate(root), /already exists/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
  assert.equal(readFileSync(join(root, 'pod-docs/known-issues/tests-need-docker.md'), 'utf8'), 'mine\n')
})

test('stops when the git tree has changes', t => {
  const root = project(t, OLD)
  writeFileSync(join(root, 'stray.txt'), 'x\n')
  assert.throws(() => migrate(root), /git tree has changes/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
})

test('stops when git does not track the old file', t => {
  const root = project(t, OLD, { '.gitignore': 'pod-docs/known-issues.md\n' })
  assert.throws(() => migrate(root), /does not track/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues')), false)
})

test('the index starts with the scaffold index text', t => {
  const root = project(t, OLD)
  migrate(root)
  const scaffold = readFileSync(join(__dirname, '../../skills/init/scaffold/pod-docs/known-issues/index.md'), 'utf8').trimEnd()
  assert.ok(readFileSync(join(root, 'pod-docs/known-issues/index.md'), 'utf8').startsWith(scaffold))
})

test('two sections with one slug stop the run', t => {
  const root = project(t, '## Tests need Docker\n\na\n\n## Tests, need Docker!\n\nb\n')
  assert.throws(() => migrate(root), /same file name/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
})

test('slugOf and appliesTo', () => {
  assert.equal(slugOf('  Port 3100 — is reserved! '), 'port-3100-is-reserved')
  assert.equal(slugOf('Résumé parser'), 'resume-parser')
  assert.equal(appliesTo('- **Applies to:** the web app'), 'the web app')
  assert.equal(appliesTo('no line here'), '—')
})

test('a ## line inside a code block stays in its issue', () => {
  const entries = parse('## One\n\n```md\n## not a heading\n```\n\n## Two\n\nbody\n')
  assert.deepEqual(entries.map(e => e.title), ['One', 'Two'])
  assert.match(entries[0].body, /## not a heading/)
})

test('a ## line inside a ~~~ block stays in its issue', () => {
  const entries = parse('## One\n\n~~~\n## not a heading\n~~~\n\n## Two\n\nbody\n')
  assert.deepEqual(entries.map(e => e.title), ['One', 'Two'])
})

test('a ~~~ line inside a ``` block does not close the block', () => {
  const entries = parse('## One\n\n```md\n~~~\n## not a heading\n~~~\n```\n\n## Two\n\nbody\n')
  assert.deepEqual(entries.map(e => e.title), ['One', 'Two'])
  assert.match(entries[0].body, /## not a heading/)
})

test('a section named Index stops the run before it overwrites index.md', t => {
  const root = project(t, '## Index\n\nbody\n\n## Two\n\nbody\n')
  assert.throws(() => migrate(root), /would overwrite index\.md/)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues.md')), true)
  assert.equal(existsSync(join(root, 'pod-docs/known-issues')), false)
})

test('an issue with no body is written as its title only', t => {
  const root = project(t, '## Title only\n\n## Two\n\nbody\n')
  migrate(root)
  assert.equal(readFileSync(join(root, 'pod-docs/known-issues/title-only.md'), 'utf8'), '# Title only\n')
})

test('Who it affects maps to the index line', () => {
  const entries = parse('## Browser hang\n\n**Who it affects:** anyone on Windows.\n')
  assert.equal(entries[0].applies, 'anyone on Windows.')
})

test('parse reads entries in order', () => {
  const entries = parse(OLD)
  assert.deepEqual(entries.map(e => e.slug), ['tests-need-docker', 'port-3100-is-reserved'])
})
