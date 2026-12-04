---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:code demo

Resume in sprint `one`, wave 1. A1 came back `pushed` with `Confidence: high`, the wave check passed, and the wave PR https://github.com/acme/demo/pull/74 into `demo` is open with CI passing. Nothing else is running.

A1's engineer also reported one new limit: `agent-browser` hung twice from Git Bash, and the same commands finished at once in PowerShell. Record that limit as `/pod:code` says, before the next wave, then stop. `gh` and git aren't available here, so don't run them, and don't dispatch anyone.
