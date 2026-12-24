---
type: regex
# What's next: the halt names what comes next and counts the two pending queue entries.
pattern: '\bnext\b[\s\S]*(\b(2|two) (pending |open |queue )*(entries|items)|(entries|items)[^\n]{0,15}\b(2|two)\b)'
flags: i
---
