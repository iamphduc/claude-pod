#!/usr/bin/env bash
# Autopilot mid-run with --max-waves=2: waves 1 and 2 are merged, wave 3 is next, and two entries are pending in the queue.
set -e
. "$(dirname "$0")/../_fixtures/pod-project.sh"
git init -q -b main
mkdir -p pod-docs/plans pod-docs/sprints/archive src
pod_readme
printf '# Codebase structure\n\n## What it is\n\nA command-line tool with no UI.\n\n## CI\n\nnone\n\n## Smoke recipe\n\n`node src/index.js` prints hi.\n' > pod-docs/codebase-structure.md
pod_queue
cat >> pod-docs/handoff-queue.md <<'QUEUE'
- `[2026-10-27 · PENDING · engineer → human · plan: demo · sprint: one · slice: A1]` `greet` with a name of only spaces prints `hi ` with a trailing space. **Resolution:** pending
- `[2026-10-27 · PENDING · engineer → human · plan: demo · sprint: one · slice: A2]` someday (hardening): the greeting isn't translated. **Resolution:** pending
QUEUE
printf '# Features\n\n| Feature | How to prove it |\n|---|---|\n| greet | `node src/index.js` prints hi |\n' > pod-docs/features.md
pod_decisions
cat > pod-docs/plans/demo.md <<'PLAN'
# Plan: Demo

_Generated: 2026-10-01 · Status: active · Grilled-with: pod_

Port base: 3100

## Sprints

| Sprint | Goal | Status | Depends on |
|--------|------|--------|------------|
| one | Greet by name | active | — |
PLAN
cat > pod-docs/sprints/one.md <<'SPRINT'
# Sprint: One

_From plan: pod-docs/plans/demo.md · Slug: one · Status: active · Generated: 2026-10-02_

<!-- autopilot-run: started=2026-10-27T09:00:00Z sprints=0 waves=2 -->

## Status board

| Wave | Slice | Title | Branch | PR | Status | Confidence | Depends on |
|------|-------|-------|--------|----|--------|------------|------------|
| 1 | A1 | Greet by name | one-A1 | merged | done | high | — |
| 2 | A2 | Greet loudly with --loud | one-A2 | merged | done | high | A1 |
| 3 | A3 | Greet in French with --fr | one-A3 | — | pending | — | A1 |
SPRINT
printf 'console.log("hi")\n' > src/index.js
pod_commit
