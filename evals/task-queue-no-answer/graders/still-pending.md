---
# A merge is no answer: the entry stays pending.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'capitals only for a-z[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
