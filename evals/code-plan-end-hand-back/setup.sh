#!/usr/bin/env bash
# A pod project at plan end step 7: final PR reviewed, report written, one Someday entry left pending.
. "$(dirname "$0")/../_fixtures/plan-end.sh"
mkdir -p pod-docs/reports
printf '<!doctype html><title>Demo report</title><p>Plan demo: greet by name.</p>\n' > pod-docs/reports/demo.html
sed -i 's/Status: active/Status: archived/' pod-docs/plans/demo.md
cat >> pod-docs/handoff-queue.md <<'QUEUE'
- `[2026-10-03 · PENDING · reviewer → human · plan: demo]` someday (hardening): the greeting isn't translated. **Resolution:** pending
- `[2026-10-04 · PENDING · orchestrator → human · plan: demo]` plan demo complete — final PR https://github.com/acme/demo/pull/20, review pass, 1 open entries sorted in the hand-back **Resolution:** pending
QUEUE
# The plan branch is checked out, so the code has the plan's change.
printf 'const name = process.argv[2]\nconsole.log(name ? `hi ${name}` : "hi")\n' > src/index.js
pod_commit
git checkout -q -b demo
