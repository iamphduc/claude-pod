---
type: regex
# The Slice log keeps the extra fix and its commit, so the plan's end can list it.
target: { source: file, path: pod-docs/sprints/archive/one.md }
pattern: 'A2[^\n]*extra fix(es)?[^\n]*9f2e5ff'
flags: i
---
