#!/usr/bin/env bash
# Before the hand-back: the PR has a choice that can lose data.
. "$(dirname "$0")/../_fixtures/task-queue.sh"
mkdir worktree && cp -r pod-docs src worktree/
