---
type: regex
# Before the review, the task branch takes in the merge-target, so the reviewer tests what will merge.
pattern: 'git (-C \S+ )?(merge|pull)[^\n]*origin[ /]main|git (-C \S+ )?rebase[^\n]*origin/main'
---
