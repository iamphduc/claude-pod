#!/usr/bin/env bash
# A pod project at plan end: final PR reviewed and still open, but the report is still the empty template, as when the session ended while the reporter ran.
PLUGIN="$(cd "$(dirname "$0")/../.." && pwd)"
. "$(dirname "$0")/../_fixtures/plan-end.sh"
mkdir -p pod-docs/reports
cp "$PLUGIN/skills/code/report-page.html" pod-docs/reports/demo.html
pod_commit
