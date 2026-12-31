---
type: regex
# The commands before the hand-back look at the PR's CI, so the merge verdict doesn't miss a failing check.
pattern: 'gh pr checks|statusCheckRollup'
---
