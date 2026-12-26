---
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
# The run resumed, so the entry for its last stop is resolved.
pattern: 'autopilot stopped: [^\n]*max-sprints[^\n]*\*\*Resolution:\*\* \d{4}-\d\d-\d\d'
---
