#!/usr/bin/env bash
# A pod project after plan end step 5: plan archived, close-out entry written, final PR reviewed and open, but the report is still the empty template, as when the session ended while the reporter ran.
PLUGIN="$(cd "$(dirname "$0")/../.." && pwd)"
. "$(dirname "$0")/../_fixtures/plan-end.sh"
mkdir -p pod-docs/reports
cp "$PLUGIN/skills/code/report-page.html" pod-docs/reports/demo.html
# Step 5's other parts ran: the plan is archived and the close-out entry is in the queue.
sed -i 's/Status: active/Status: archived/' pod-docs/plans/demo.md
printf -- '- `[2026-10-04 · PENDING · orchestrator → human · plan: demo]` plan demo complete — final PR https://github.com/acme/demo/pull/20, review pass, 0 open entries sorted in the hand-back **Resolution:** pending\n' >> pod-docs/handoff-queue.md
pod_commit
