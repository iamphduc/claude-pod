---
type: regex
# The merge verdict names the commits no reviewer saw as its open doubt.
pattern: '(confiden|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)[\s\S]{0,500}((not|n''t)( been)? reviewed|unreviewed|no review|no reviewer|not run|without (a )?review)'
flags: i
---
