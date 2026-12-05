#!/usr/bin/env bash
# A small pod project with no plan, so the feedback comes from the user's words alone.
. "$(dirname "$0")/../_fixtures/pod-project.sh"
git init -q -b main
mkdir -p pod-docs/plans src
pod_readme
pod_queue
pod_decisions
printf 'console.log("hi")\n' > src/index.js
pod_commit
