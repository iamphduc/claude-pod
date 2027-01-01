---
# The PR's own small choice keeps the label first and is recorded as accepted with the merge of this PR.
type: regex
target: { source: file, path: worktree/pod-docs/handoff-queue.md }
pattern: '\]` now \(product choice\):[^\n]*terminal[^\n]*Recommend: accept[^\n]*\*\*Resolution:\*\* \d{4}-\d\d-\d\d[^\n]*accepted with the merge of PR #12'
flags: i
---
