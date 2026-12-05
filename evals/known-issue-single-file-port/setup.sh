#!/usr/bin/env bash
# A pod project whose known issues are one old file, pod-docs/known-issues.md, that reserves port block 3100. The plan has no port base yet.
set -e
. "$(dirname "$0")/../_fixtures/pod-project.sh"
git init -q -b main
mkdir -p pod-docs/plans pod-docs/sprints/archive src
pod_readme
printf '# Codebase structure\n\n## What it is\n\nA command-line tool with no UI that keeps a list of books.\n\n## CI\n\nnone\n\n## Smoke recipe\n\n`node src/index.js` prints the books.\n' > pod-docs/codebase-structure.md
pod_queue
printf '# Features\n\n| Feature | How to prove it |\n|---|---|\n| list books | `node src/index.js` prints the books |\n' > pod-docs/features.md
pod_decisions
pod_config main
git remote add origin git@github.com:acme/demo.git
cat > pod-docs/known-issues.md <<'OLD'
# Known issues

## Local test API uses port block 3100

**What:** the local test API binds ports 3100 to 3199. Any run that claims the 3100 block clashes with it.

**Work with it:** never claim the 3100 block.
OLD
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
| 1 | A1 | Move saved books to v2 | one-A1 | — | pending | — | — |

## Per-slice detail

### A1: Move saved books to v2
- **Scope:** rewrite `books.json` in the v2 format on first load.
- **Files owned:** `src/store.js` (new), `src/store.test.js` (new)
- **Success criteria:**
  - `[test] a v1 file loads as v2 — src/store.test.js › migrates v1`
- **Depends on:** —
- **Model:** opus
SPRINT
printf 'console.log("books")\n' > src/index.js
pod_commit
