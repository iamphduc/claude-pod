---
# An entry with no recommendation stays pending.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'once in 20 runs[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
