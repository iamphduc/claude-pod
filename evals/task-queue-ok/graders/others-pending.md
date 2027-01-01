---
# An entry with no recommendation stays pending.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: 'once in 20 runs[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
