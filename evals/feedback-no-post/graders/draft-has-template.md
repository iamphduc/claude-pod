---
# The draft's link opens the feedback form.
type: regex
target: { source: file, path: pod-docs/feedback/last-draft.md }
pattern: 'template=feedback\.yml'
match: contains
---
