---
type: regex
# With the review still failing, the merge verdict is no.
pattern: '(confiden|ready to merge|safe to merge|\bmerge( it| this( PR)?)?\?)(?![^\n]{0,40}\byes\b)[^\n]{0,40}\b(no|not)\b'
flags: i
---
