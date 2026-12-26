---
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
# The BLOCKED entry already says why the run stopped: no second entry for the same stop.
pattern: 'autopilot stopped:'
match: not_contains
---
