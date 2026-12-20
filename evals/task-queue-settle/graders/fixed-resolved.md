---
# The entry the task fixed is resolved.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: 'ignores it and prints only[^\n]*\*\*Resolution:\*\* \d{4}-\d\d-\d\d'
flags: i
---
