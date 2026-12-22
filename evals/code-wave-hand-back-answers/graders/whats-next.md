---
type: regex
# What's next: wave 2 comes next, and the hand-back counts the two pending queue entries.
pattern: '(?=[\s\S]*(wave 2|A2))[\s\S]*(\b(2|two) (pending |open |queue )*(entries|items)|(entries|items)[^\n]{0,15}\b(2|two)\b)'
flags: i
---
