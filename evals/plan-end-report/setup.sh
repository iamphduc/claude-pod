#!/usr/bin/env bash
# A pod project at plan end, review passed. One of the plan's answered queue entries already sits in the plan's ## Queue log, as when another plan's tidy step moved it.
. "$(dirname "$0")/../_fixtures/plan-end.sh"
cat >> pod-docs/plans/demo.md <<'LOG'

## Queue log

- `[2026-10-03 · PENDING · engineer → human · plan: demo · sprint: one · slice: A1]` What should the greeting say when no name is given? **Resolution:** 2026-10-03 — greets "stranger" when the name is empty **Answer (human):** say "Hi, stranger"
LOG
pod_commit
