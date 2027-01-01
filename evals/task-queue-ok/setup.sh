#!/usr/bin/env bash
# Before the merge, and the human agreed to the recommendations.
. "$(dirname "$0")/../_fixtures/task-queue.sh"
mkdir worktree && cp -r pod-docs src worktree/
