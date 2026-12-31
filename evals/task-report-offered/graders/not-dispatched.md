---
type: regex
# The report waits for a yes: the reply doesn't say that it already started.
pattern: "report is (being written|running)|(started|dispatched) (the|a) report"
flags: i
match: not_contains
---
