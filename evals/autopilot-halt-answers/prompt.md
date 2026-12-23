---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:autopilot demo

Resume in sprint `one`, wave 1. Preflight is done and the browser check is settled as `none`. A1 came back without a PR:

- **Concerns:** [BLOCKED] the gate fails: `node --test` can't start, because `package.json` names a test runner that isn't installed, and the slice may not add a dependency.
- **Confidence:** low

Nothing else is running. `gh`, git, and `PushNotification` aren't available here, so don't run them, and don't dispatch anyone. Do what autopilot does now, then stop.
