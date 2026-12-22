---
type: regex
# With --no-review, the merge verdict, yes or no, says no review backs it (not only the Review: line).
pattern: '(confident\b|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)[^\n.]{0,20}?\b(yes|no|not)\b[\s\S]{0,500}(no review|not reviewed|unreviewed|without (a )?review|no reviewer|nobody (has )?reviewed)'
flags: i
---
