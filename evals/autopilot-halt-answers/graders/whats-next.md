---
type: regex
# What's next: the halt names what comes next and counts the pending queue entries.
pattern: '\bnext\b[\s\S]{0,400}\b(\d+|one|two|three|no) (pending |open |queue )*(entry|entries|items?)\b'
flags: i
---
