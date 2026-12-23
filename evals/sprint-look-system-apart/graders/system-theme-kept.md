---
type: regex
# System has its own palette here, so a look check still covers it.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\[manual\][^\n]*\bsystem\b'
flags: i
---
