---
type: regex
# The plan adds routes, so it brings in the rule that the prompt left out.
target: { source: file, path: pod-docs/plans/api-keys.md }
pattern: 'X-Request-Id'
flags: i
---
