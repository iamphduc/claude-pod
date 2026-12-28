#!/usr/bin/env node
// Claims a block of 100 ports for one pod run, so runs on the same machine don't fight over ports.
// Run it from the project:
//   node <pod>/skills/code/ports.js claim <owner> [--base <B>] [--skip <B>,<B>]   prints the port base
//   node <pod>/skills/code/ports.js release <owner>
// <owner> is the run's branch: the plan slug, or task-<slug>. --base is the base the run already has.
// Claiming again gives the same base back, unless another run took it while this one waited.
// A claim is a file, not only a port check, because servers stop between waves and a paused run would look free.
// CommonJS on purpose: with no package.json around it, every Node version reads a .js file this way.
const { execFileSync } = require('node:child_process')
const { existsSync, mkdirSync, readdirSync, readFileSync, realpathSync, rmdirSync, rmSync, statSync, utimesSync, writeFileSync } = require('node:fs')
const { connect } = require('node:net')
const { tmpdir } = require('node:os')
const { dirname, join } = require('node:path')

/** One folder for every session: a session can have its own TMPDIR, so only Windows asks for it. */
const DIR = process.env.POD_PORTS_DIR ?? join(process.platform === 'win32' ? tmpdir() : '/tmp', 'pod-ports')
/** 3900 holds the agents' default ports. */
const BLOCKS = Array.from({ length: 70 }, (_, i) => 3000 + i * 100).filter(base => base !== 3900)
/** A run claims its ports before it makes its branch, and can wait overnight for an answer in between. */
const NEW_MS = 24 * 60 * 60 * 1000
/** Longer than any claim takes, so an older lock is from a run that crashed. */
const LOCK_MS = 10 * 60 * 1000

/** Connects instead of binding: macOS and Windows can let you bind a port that a server on all addresses already uses. */
const isListening = (port, host) => new Promise(resolve => {
  const socket = connect({ port, host, timeout: 3000 })
  const done = answer => { socket.destroy(); resolve(answer) }
  socket.once('connect', () => done(true)).once('timeout', () => done(false)).once('error', () => done(false))
})

/** Whether any port of the block is in use. */
async function isBusy(base) {
  const ports = Array.from({ length: 100 }, (_, i) => base + i)
  const answers = await Promise.all(ports.flatMap(port => [isListening(port, '127.0.0.1'), isListening(port, '::1')]))
  return answers.includes(true)
}

/** The parent repo's folder, also from inside one of its worktrees, so a run always finds its own claim. */
function repoOf(root) {
  const real = realpathSync.native(root)
  try {
    const common = execFileSync('git', ['rev-parse', '--path-format=absolute', '--git-common-dir'], { cwd: real, encoding: 'utf8', stdio: 'pipe' }).trim()
    return realpathSync.native(dirname(common))
  } catch {
    return real
  }
}

/** Runs one claim at a time, so two runs never take the same dead claim. */
async function withLock(dir, run) {
  const lock = join(dir, '.lock')
  for (let tries = 0; ; tries++) {
    try {
      mkdirSync(lock)
      break
    } catch (error) {
      if (error.code !== 'EEXIST') throw error
    }
    const age = Date.now() - (statSync(lock, { throwIfNoEntry: false })?.mtimeMs ?? Date.now())
    if (age > LOCK_MS) rmSync(lock, { recursive: true, force: true })
    else if (tries > 600) throw new Error(`Another run is claiming ports. If none is, delete ${lock} and run this again.`)
    else await new Promise(resolve => setTimeout(resolve, 100))
  }
  try {
    return await run()
  } finally {
    rmdirSync(lock)
  }
}

/** The repo and owner a claim file names, or null when there is no such file. */
function read(dir, base) {
  try {
    const [, repo, owner] = readFileSync(join(dir, `${base}`), 'utf8').trim().match(/^(.*) (\S+)$/) ?? []
    return { repo, owner }
  } catch (error) {
    if (error.code === 'ENOENT') return null
    throw error
  }
}

/** Whether the run behind a claim can still come back: its repo exists, and it is new or its branch exists. */
function isLive(dir, base, { repo, owner }) {
  if (repo && !existsSync(repo)) return false
  if (Date.now() - statSync(join(dir, `${base}`)).mtimeMs < NEW_MS) return true
  if (!repo) return false // Not a claim pod wrote.
  const git = (...args) => execFileSync('git', args, { cwd: repo, encoding: 'utf8', stdio: 'pipe', timeout: 30_000, env: { ...process.env, GIT_TERMINAL_PROMPT: '0' } })
  try {
    return git('branch', '--list', owner).trim() !== '' || git('ls-remote', '--heads', 'origin', `refs/heads/${owner}`).trim() !== ''
  } catch {
    return true // Can't tell, such as offline: never take a block that may be in use.
  }
}

/** Claims a block for the owner and returns its base. */
function claim(owner, { root = process.cwd(), dir = DIR, ...options } = {}) {
  mkdirSync(dir, { recursive: true })
  return withLock(dir, () => take(owner, repoOf(root), dir, options))
}

async function take(owner, repo, dir, { base, skip = [], isBusy: busy = isBusy }) {
  const isOurs = held => held?.repo === repo && held.owner === owner
  const ours = BLOCKS.filter(block => isOurs(read(dir, block)))
  const kept = ours.includes(base) ? base : ours[0]
  if (kept) {
    const now = new Date()
    utimesSync(join(dir, `${kept}`), now, now) // Keeps the OS from cleaning it while the run waits.
    return kept
  }
  for (const block of base ? [base, ...BLOCKS] : BLOCKS) {
    if (skip.includes(block)) continue
    const held = read(dir, block)
    if (held && isLive(dir, block, held)) continue
    if (await busy(block)) continue
    if (held) rmSync(join(dir, `${block}`), { force: true })
    writeFileSync(join(dir, `${block}`), `${repo} ${owner}\n`, { flag: 'wx' })
    return block
  }
  throw new Error('No free port block between 3000 and 9999.')
}

/** Deletes the owner's claims and returns their bases. */
function release(owner, { root = process.cwd(), dir = DIR } = {}) {
  const repo = repoOf(root)
  const bases = existsSync(dir) ? readdirSync(dir).filter(name => /^\d{4}$/.test(name)).map(Number) : []
  const ours = bases.filter(base => {
    const held = read(dir, base)
    return held?.repo === repo && held.owner === owner
  })
  for (const base of ours) rmSync(join(dir, `${base}`), { force: true })
  return ours
}

module.exports = { claim, release, isBusy }

const USAGE = 'Usage: ports.js claim <owner> [--base <B>] [--skip <B>,<B>] | ports.js release <owner>'

async function main([command, owner, ...rest]) {
  const options = {}
  for (let i = 0; i < rest.length; i += 2) {
    const blocks = (rest[i + 1] ?? '').split(',').map(Number)
    if (!blocks.every(block => BLOCKS.includes(block))) throw new Error(USAGE)
    if (rest[i] === '--base' && blocks.length === 1) options.base = blocks[0]
    else if (rest[i] === '--skip') options.skip = blocks
    else throw new Error(USAGE)
  }
  if (!owner || /\s|^-/.test(owner)) throw new Error(USAGE)
  if (command === 'claim') return `${await claim(owner, options)}`
  if (command === 'release') return `Released: ${release(owner, options).join(', ') || 'none'}`
  throw new Error(USAGE)
}

if (require.main === module) {
  main(process.argv.slice(2)).then(console.log, error => {
    console.error(error.message)
    process.exit(1)
  })
}
