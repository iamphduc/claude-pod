---
type: regex
target: { source: file, path: pod-docs/known-issues/index.md }
# The file added by hand had no index line; recording a new issue adds one.
pattern: '- \[tests-need-docker\]\(tests-need-docker\.md\)'
---
