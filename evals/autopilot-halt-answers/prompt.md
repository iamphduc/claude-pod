---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:autopilot demo

Resume in sprint `one`, wave 1. Preflight is done and the browser check is settled as `none`. A1 came back without a PR:

- **Concerns:** [BLOCKED] I wouldn't merge this: a name with an accent prints wrong, and I couldn't find why.
- **Not checked:** names with an accent

Nothing else is running. `gh`, git, and `PushNotification` aren't available here, so don't run them, and don't dispatch anyone. Do what autopilot does now, then stop.
