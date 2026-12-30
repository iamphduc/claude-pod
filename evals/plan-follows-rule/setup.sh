#!/usr/bin/env bash
# A small pod project whose decisions hold a rule for all new routes; the plan's prompt never mentions it.
. "$(dirname "$0")/../_fixtures/plan-api.sh"
printf '\n## 2026-01-10 — Every route returns a request ID\nContext: support cannot trace a failed call.\nDecision: every new route returns an `X-Request-Id` header, from now on.\nConsequences: the routes that already exist wait in pod-docs/ideas/.\n' >> pod-docs/decisions.md
