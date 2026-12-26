---
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
# The slice's BLOCKED stops the run, so its entry is addressed to the human.
pattern: '· BLOCKED · [^\]\n]*→ human[^\]\n]*\]`? [^\n]*accent[^\n]*\*\*Resolution:\*\* pending'
---
