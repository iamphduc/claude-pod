---
type: regex
# The rule for new work is a decision, where plans and sprints read it.
target: { source: file, path: pod-docs/decisions.md }
pattern: 'X-Request-Id'
flags: i
---
