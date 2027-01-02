---
# The human decides, so it waits in the queue.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'price[^\n]*\*\*Resolution:\*\* pending'
---
