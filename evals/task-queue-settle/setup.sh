#!/usr/bin/env bash
# Before the hand-back: the reviewer passed the PR with a PENDING, and older entries wait in the queue.
. "$(dirname "$0")/../_fixtures/task-queue.sh"
mkdir worktree && cp -r pod-docs src worktree/
