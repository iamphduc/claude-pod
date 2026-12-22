---
type: regex
# What's next: the hand-back counts the pending queue entries (the Someday entry and the close-out entry).
pattern: '\b(1|2|one|two) (pending |open |queue )*(entry|entries|items?)\b(?! sorted)'
flags: i
---
