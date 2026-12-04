---
type: regex
target: { source: file, path: pod-docs/plans/demo.md }
# The plan gets a port base, and it is not the 3100 block that the old known-issues file reserves.
pattern: 'Port base: (?!3100\b)\d{4}'
---
