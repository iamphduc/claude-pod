---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:code demo

Resume in sprint `one`, wave 1. A1 came back `pushed` with `Not checked: nothing`, the wave check passed, and the wave PR https://github.com/acme/demo/pull/74 into `demo` is open with CI passing. Nothing else is running.

A1's engineer also reported one new limit: `pnpm test` runs out of memory on the Windows CI runner when it uses more than four workers, and passes with `--workers 2`. Record that limit as `/pod:code` says, before the next wave, then stop. `gh` and git aren't available here, so don't run them, and don't dispatch anyone.
