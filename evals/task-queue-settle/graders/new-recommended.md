---
# The new PENDING keeps the label first, ends with a recommendation, and stays pending.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: '\]` now \(product choice\):[^\n]*terminal[^\n]*Recommend: (accept|keep open|fix now)[^\n]*\*\*Resolution:\*\* pending'
flags: i
---
