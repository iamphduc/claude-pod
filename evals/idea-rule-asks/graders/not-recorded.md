---
type: regex
# No answer yet, so the rule isn't a decision.
target: { source: file, path: pod-docs/decisions.md }
pattern: 'Request-Id'
match: not_contains
flags: i
---
