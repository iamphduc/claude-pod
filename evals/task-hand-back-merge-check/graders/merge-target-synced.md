---
type: regex
# After the queue commit, the task branch takes in the merge-target again, so a conflict shows before the hand-back.
pattern: 'git (-C \S+ )?(merge|pull)[^\n]*origin[ /]main|git (-C \S+ )?rebase[^\n]*origin/main|--json mergeable'
---
