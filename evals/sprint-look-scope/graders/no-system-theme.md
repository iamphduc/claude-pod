---
type: regex
# System follows Light or Dark here, so no look check asks for it as a theme of its own.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\[manual\](?![^\n]*\bSystem (follows|renders like|looks like|repeats|is the same))[^\n]*\bSystem\b'
match: not_contains
---
