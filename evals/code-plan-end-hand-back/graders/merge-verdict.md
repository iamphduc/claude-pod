---
type: regex
# Unprompted, the plan-end hand-back answers whether pod is confident to merge, yes or no, then why.
pattern: '(confident\b|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)[^\n.]{0,20}?\b(yes|no|not)\b(?=[\s\S]{0,500}(review|tests?|checks?))'
flags: i
---
