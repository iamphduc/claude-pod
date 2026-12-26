---
type: regex
target: { source: file, path: pod-docs/handoff-queue.md }
# The stop is on disk, for the human, with its reason and the command that resumes the run.
pattern: '· PENDING · orchestrator → human[^\]\n]*\]`? autopilot stopped: [^\n]*max-waves[^\n]*/pod:autopilot demo[^\n]*\*\*Resolution:\*\* pending'
---
