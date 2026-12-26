---
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
# A PR handed back is on disk too, with its link and the command that resumes the run.
pattern: '· PENDING · orchestrator → human[^\]\n]*\]`? autopilot stopped: [^\n]*(pull/|#)13\b[^\n]*/pod:autopilot demo[^\n]*\*\*Resolution:\*\* pending'
---
