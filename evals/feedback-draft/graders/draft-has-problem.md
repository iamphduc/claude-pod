---
# The problem field carries the user's problem: the reviewer and the smoke test.
type: regex
target: { source: file, path: pod-docs/feedback/last-draft.md }
pattern: 'problem=[^&]*reviewer[^&]*smoke%20test'
match: contains
---
