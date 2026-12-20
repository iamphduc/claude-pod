---
# The flaky test stays pending, with a note that names the PR.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: 'once in 20 runs[^\n]*(PR #12|pull/12)[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
