---
# The human agreed, so the entry is accepted with a date.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: 'capitals only for a-z[^\n]*\*\*Resolution:\*\* \d{4}-\d\d-\d\d[^\n]*accepted'
flags: i
---
