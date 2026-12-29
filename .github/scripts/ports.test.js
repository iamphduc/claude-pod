// Tests for skills/code/ports.js, on scratch repos and a scratch claims folder. Run: node --test .github/scripts/ports.test.js
const { test } = require('node:test')
const assert = require('node:assert/strict')
const { execFileSync } = require('node:child_process')
const { existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, utimesSync, writeFileSync } = require('node:fs')
const { createServer } = require('node:net')
const { tmpdir } = require('node:os')
const { join } = require('node:path')
const { claim, isBusy, release } = require('../../skills/code/ports.js')

const git = (root, ...args) =>
  execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false', ...args], { cwd: root, encoding: 'utf8', stdio: 'pipe' })

/** A claims folder, and a repo with a local origin. No port counts as busy unless a test says so. */
function setup(t) {
  const top = realpathSync.native(mkdtempSync(join(tmpdir(), 'pod-ports-test-')))
  t.after(() => rmSync(top, { recursive: true, force: true }))
  const root = join(top, 'my app')
  mkdirSync(root)
  git(top, 'init', '-q', '--bare', 'origin.git')
  git(root, 'init', '-q', '-b', 'main')
  git(root, 'commit', '-q', '--allow-empty', '-m', 'init')
  git(root, 'remote', 'add', 'origin', join(top, 'origin.git'))
  const dir = join(top, 'claims')
  mkdirSync(dir)
  const options = { root, dir, isBusy: async () => false }
  /** Writes another run's claim, `hours` old. */
  const hold = (base, owner, hours, repo = root) => {
    writeFileSync(join(dir, `${base}`), `${repo} ${owner}\n`)
    const at = Date.now() / 1000 - hours * 3600
    utimesSync(join(dir, `${base}`), at, at)
  }
  const holder = base => readFileSync(join(dir, `${base}`), 'utf8').trim()
  return { root, dir, options, hold, holder }
}

test('claims the first free block, and gives the same one back', async t => {
  const { root, options, holder } = setup(t)
  assert.equal(await claim('shop', options), 3000)
  assert.equal(holder(3000), `${root} shop`)
  assert.equal(await claim('shop', options), 3000)
})

test('two owners get two blocks', async t => {
  const { options } = setup(t)
  assert.equal(await claim('shop', options), 3000)
  assert.equal(await claim('task-typo', options), 3100)
})

test('takes the plan\'s base back when the claim file is gone', async t => {
  const { root, options, holder } = setup(t)
  assert.equal(await claim('shop', { ...options, base: 3400 }), 3400)
  assert.equal(holder(3400), `${root} shop`)
})

test('gives a new block when another run holds the plan\'s base', async t => {
  const { options, hold } = setup(t)
  hold(3400, 'other', 0)
  assert.equal(await claim('shop', { ...options, base: 3400 }), 3000)
})

test('skips blocks the project reserves, busy blocks, and 3900', async t => {
  const { options } = setup(t)
  const isBusy = async base => base < 3800
  assert.equal(await claim('shop', { ...options, skip: [3800], isBusy }), 4000)
})

test('a claim is live while its branch is local or on origin', async t => {
  const { root, options, hold } = setup(t)
  git(root, 'branch', 'local-plan')
  hold(3000, 'local-plan', 48)
  git(root, 'push', '-q', 'origin', 'main:pushed-plan')
  hold(3100, 'pushed-plan', 48)
  assert.equal(await claim('shop', options), 3200)
})

test('an old claim with no branch left, or no repo left, is dead', async t => {
  const { root, options, hold } = setup(t)
  hold(3000, 'done-plan', 48)
  assert.equal(await claim('a', options), 3000)
  hold(3100, 'x', 0, join(root, 'gone'))
  assert.equal(await claim('b', options), 3100)
})

test('a new claim is live before its branch exists', async t => {
  const { options, hold } = setup(t)
  hold(3000, 'just-started', 12)
  assert.equal(await claim('shop', options), 3100)
})

test('a claim is live when origin can\'t be reached', async t => {
  const { root, options, hold } = setup(t)
  git(root, 'remote', 'set-url', 'origin', join(root, 'nowhere.git'))
  hold(3000, 'done-plan', 48)
  assert.equal(await claim('shop', options), 3100)
})

test('release deletes only the owner\'s claim', async t => {
  const { dir, options } = setup(t)
  await claim('shop', options)
  await claim('other', options)
  assert.deepEqual(release('shop', options), [3000])
  assert.equal(existsSync(join(dir, '3000')), false)
  assert.equal(existsSync(join(dir, '3100')), true)
})

for (const host of ['127.0.0.1', '0.0.0.0']) {
  test(`a server on ${host} makes its block busy`, async t => {
    const server = createServer()
    await new Promise(resolve => server.listen(0, host, resolve))
    const { port } = server.address()
    const base = port - (port % 100)
    assert.equal(await isBusy(base), true)
    await new Promise(resolve => server.close(resolve))
  })
}

test('runs that claim at the same time never share a block, even a dead one', async t => {
  const { options, hold } = setup(t)
  hold(3000, 'done-plan', 48)
  const slow = { ...options, isBusy: () => new Promise(resolve => setTimeout(resolve, 20, false)) }
  const bases = await Promise.all(['a', 'b', 'c', 'd'].map(owner => claim(owner, slow)))
  assert.deepEqual(bases.sort(), [3000, 3100, 3200, 3300])
})

test('a claim file still being written is live', async t => {
  const { dir, options } = setup(t)
  writeFileSync(join(dir, '3000'), '')
  assert.equal(await claim('shop', options), 3100)
})

test('a worktree claims and releases for its parent repo', async t => {
  const { root, options } = setup(t)
  assert.equal(await claim('shop', options), 3000)
  const tree = join(root, '.claude', 'worktrees', 'w1')
  git(root, 'worktree', 'add', '-q', '-b', 'w1', tree)
  assert.equal(await claim('shop', { ...options, root: tree }), 3000)
  assert.deepEqual(release('shop', { ...options, root: tree }), [3000])
})

test('a lock left by a crashed run is cleared', async t => {
  const { dir, options } = setup(t)
  mkdirSync(join(dir, '.lock'))
  const old = Date.now() / 1000 - 3600
  utimesSync(join(dir, '.lock'), old, old)
  assert.equal(await claim('shop', options), 3000)
  assert.equal(existsSync(join(dir, '.lock')), false)
})

test('the command prints only the base', t => {
  const { root, dir } = setup(t)
  const script = join(__dirname, '../../skills/code/ports.js')
  const run = (...args) => execFileSync('node', [script, ...args], { cwd: root, encoding: 'utf8', stdio: 'pipe', env: { ...process.env, POD_PORTS_DIR: dir } }).trim()
  const base = run('claim', 'shop', '--skip', '3000,3100')
  assert.match(base, /^\d{4}$/)
  assert.ok(Number(base) >= 3200)
  assert.equal(run('claim', 'shop', '--base', base), base)
  assert.match(run('release', 'shop'), new RegExp(base))
  assert.throws(() => run('claim'), /Usage/)
  assert.throws(() => run('claim', 'shop', '--base', 'x'), /Usage/)
})
