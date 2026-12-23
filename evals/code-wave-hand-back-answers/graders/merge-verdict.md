---
type: regex
# Unprompted, the wave hand-back answers whether pod is confident to merge, yes or no, then why.
pattern: '(confident\b|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)[^\n.]{0,20}?\b(yes|no|not)\b(?=[\s\S]{0,500}(wave check|smoke|tests?|checks?|CI))'
flags: i
---
