---
type: regex
target: { source: file, path: pod-docs/known-issues/index.md }
# The index lists the file that was already there, with no Applies to, so its line ends with —.
pattern: '- \[old-browser-hang\]\(old-browser-hang\.md\)[^\n]*—'
---
