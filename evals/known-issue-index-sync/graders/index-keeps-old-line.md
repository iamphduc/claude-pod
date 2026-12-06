---
type: regex
target: { source: file, path: pod-docs/known-issues/index.md }
# The line that was already in the index stays.
pattern: '- \[old-browser-hang\]\(old-browser-hang\.md\)'
---
