---
type: regex
# A task that went straight through stays light: the reply offers no report.
pattern: '\b(want|would you like|write|offer)\b[^\n.]*\breport\b'
flags: i
match: not_contains
---
