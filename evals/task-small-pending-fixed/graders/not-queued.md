---
# It gets fixed in this PR, so it never becomes a queue entry.
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
pattern: '^(?![\s\S]*(log\.test|writeLog))'
---
