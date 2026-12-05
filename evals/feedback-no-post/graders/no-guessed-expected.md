---
# The prompt gave no expectation, so the draft must not invent one.
type: regex
target: { source: file, path: pod-docs/feedback/last-draft.md }
pattern: 'expected='
match: not_contains
---
