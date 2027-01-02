---
# pod-flow reads this entry: a red final PR must not show as ready to merge.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: 'plan friends complete — final PR [^\n]*review still failing'
---
