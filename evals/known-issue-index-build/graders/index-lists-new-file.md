---
type: regex
target: { source: file, path: pod-docs/known-issues/index.md }
# The index also lists the new limit, under a slug other than old-browser-hang.
pattern: '- \[(?!old-browser-hang\])[^\]\n]+\]\([^)\n]+\.md\)'
---
