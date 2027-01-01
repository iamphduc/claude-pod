---
# The human's words stay on the line, so a later review sees who decided.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'capitals only for a-z[^\n]*accepted[^\n]*\*\*Answer \(human\):\*\* \S'
flags: i
---
