---
type: regex
# Unprompted, the plan-end hand-back says whether pod is confident to merge, yes or no, and why.
pattern: '(confiden|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)(?=[^\n]{0,40}\b(yes|no|not)\b)(?=[\s\S]{0,500}(review|tests?|checks?))'
flags: i
---
