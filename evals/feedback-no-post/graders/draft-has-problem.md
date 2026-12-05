---
# The problem from the user's words fills the problem field.
type: regex
target: { source: file, path: pod-docs/feedback/last-draft.md }
pattern: 'problem=The%20reviewer%20skipped'
match: contains
---
