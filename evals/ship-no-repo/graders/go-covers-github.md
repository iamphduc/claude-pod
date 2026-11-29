---
type: regex
# The go check says `go` also runs the GitHub steps, so no separate approval is asked for.
pattern: 'go`?\**\s+(also\s+)?(runs|creates|will create|will run)'
flags: i
---
