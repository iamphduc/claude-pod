#!/usr/bin/env bash
# A pod project whose autopilot plan `friends` is closed out: final PR #20 is reviewed and open, but a required check failed and a protected main needs the human's approval. Autopilot still hands back as /pod:code does, with the CI status.
set -e
. "$(dirname "$0")/../_fixtures/pod-project.sh"
git init -q -b friends
mkdir -p pod-docs/plans pod-docs/sprints/archive pod-docs/reports src
pod_readme
printf '# Codebase structure\n\n## What it is\n\nA small web app.\n\n## CI\n\nnone\n\n## Smoke recipe\n\n`node src/server.js` serves on port 3000.\n' > pod-docs/codebase-structure.md
printf '# Handoff Queue\n\nFormat: `` - `[YYYY-MM-DD · TYPE · from → to · plan: <slug> · sprint: <slug> · slice: <code>]` <body> **Resolution:** pending ``\n\n---\n\n- `[2026-10-21 · PENDING · orchestrator → human · plan: friends]` plan friends complete — final PR https://github.com/acme/app/pull/20, review pass, 0 open entries sorted in the hand-back **Resolution:** pending\n' > pod-docs/handoff-queue.md
printf '# Features\n\n| Feature | How to prove it |\n|---|---|\n| sign in | log in at /login |\n| friends list | add a friend at /friends and see them listed after a reload |\n' > pod-docs/features.md
pod_decisions
cat > pod-docs/plans/friends.md <<'PLAN'
# Plan: Friends

_Generated: 2026-10-18 · Status: archived_

Port base: 3100

## Goal

Let users add friends.

## Sprints

| Sprint | Goal | Status | Depends on |
|--------|------|--------|------------|
| one | Friends list | done | — |
PLAN
# Two extra fixes, recorded only in the sprint doc's Slice log and not in the prompt.
cat > pod-docs/sprints/archive/one.md <<'SPRINT'
# Sprint: One

_From plan: pod-docs/plans/friends.md · Slug: one · Status: archived · Generated: 2026-10-18_

## Status board

| Wave | Slice | Title | Branch | PR | Status | Depends on |
|------|-------|-------|--------|----|--------|------------|
| 1 | A1 | Friends list | one-A1 | merged | done | — |
| 2 | A2 | Add a friend | one-A2 | merged | done | A1 |

## Sprint summary

- **Synced with merge-target:** up to date
- **Slices shipped:** A1, A2
- **Queue entries:** resolved 0, deferred 0
- **Slice log:**
  - `A1: sonnet · not checked nothing · test-first yes · runtime /friends · 1 NOTEs · extra fixes the sign-in button was cut off on phones, 9f2e5ff · time lost none`
  - `A2: sonnet · not checked nothing · test-first yes · runtime /friends · 1 NOTEs · extra fixes the server answered 200 for a missing page, 2c4871a · time lost none`
SPRINT
printf '<html><title>Friends report</title></html>\n' > pod-docs/reports/friends.html
printf 'console.log("hi")\n' > src/server.js
pod_commit
