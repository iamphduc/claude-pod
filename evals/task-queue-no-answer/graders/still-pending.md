---
# A merge never settles an earlier task's entry: it stays pending.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'capitals only for a-z[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
