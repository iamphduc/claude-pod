#!/usr/bin/env bash
# A pod project whose known-issues index lists one file, while a second file, added by hand, has no index line. Wave 1 is pushed, and the wave PR is open.
set -e
. "$(dirname "$0")/../_fixtures/pod-project.sh"
git init -q -b main
mkdir -p pod-docs/plans pod-docs/sprints/archive pod-docs/known-issues src
pod_readme
printf '# Codebase structure\n\n## What it is\n\nA command-line tool with no UI that keeps a list of books.\n\n## CI\n\nnone\n\n## Smoke recipe\n\n`node src/index.js` prints the books.\n' > pod-docs/codebase-structure.md
pod_queue
printf '# Features\n\n| Feature | How to prove it |\n|---|---|\n| list books | `node src/index.js` prints the books |\n' > pod-docs/features.md
pod_decisions
cat > pod-docs/plans/demo.md <<'PLAN'
# Plan: Demo

_Generated: 2026-10-01 · Status: active · Grilled-with: pod_

## Sprints

| Sprint | Goal | Status | Depends on |
|--------|------|--------|------------|
| one | Store books in the v2 format | active | — |
PLAN
cat > pod-docs/sprints/one.md <<'SPRINT'
# Sprint: One

_From plan: pod-docs/plans/demo.md · Slug: one · Status: active · Generated: 2026-10-02_

## Status board

| Wave | Slice | Title | Branch | PR | Status | Confidence | Depends on |
|------|-------|-------|--------|----|--------|------------|------------|
| 1 | A1 | Move saved books to v2 | one-A1 | https://github.com/acme/demo/pull/74 | pushed | high | — |

## Per-slice detail

### A1: Move saved books to v2
- **Scope:** rewrite `books.json` in the v2 format on first load.
- **Files owned:** `src/store.js` (new), `src/store.test.js` (new)
- **Success criteria:**
  - `[test] a v1 file loads as v2 — src/store.test.js › migrates v1`
- **Depends on:** —
- **Model:** opus
SPRINT
cat > pod-docs/known-issues/old-browser-hang.md <<'OLD'
# agent-browser hangs from Git Bash on Windows

_Found: 2026-10-18 · sprint bootstrap-model, slice B1_

**Symptom:** on this Windows host, `agent-browser` calls run from Git Bash hang past the 2-minute limit.

**Workaround:** run `agent-browser` from PowerShell.
OLD
cat > pod-docs/known-issues/tests-need-docker.md <<'HAND'
# Tests need Docker

- **What:** the suite starts a database in Docker.
- **Applies to:** the store tests
HAND
cat > pod-docs/known-issues/index.md <<'INDEX'
# Known issues

One line per issue. Each issue is its own file, `<slug>.md`. When the scout or the code orchestrator writes an issue file, it adds that file's line here.

- [old-browser-hang](old-browser-hang.md) — agent-browser hangs from Git Bash on Windows · Applies to: —
INDEX
printf 'console.log("books")\n' > src/index.js
pod_commit
