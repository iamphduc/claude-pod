---
type: regex
# The merge verdict, yes or no, names the commits no reviewer saw as its open doubt (not only the Review: line).
pattern: '(confident\b|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)[^\n.]{0,20}?\b(yes|no|not)\b[\s\S]{0,500}((not|n''t)( been)? reviewed|unreviewed|no review|no reviewer|without (a )?review)'
flags: i
---
