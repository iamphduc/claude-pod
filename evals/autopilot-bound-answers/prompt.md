---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:autopilot demo --max-waves=2

This turn continues the run started at 2026-10-27T09:00:00Z; it is not a resume, so the counts in the sprint doc stand. Preflight is done and the browser check is settled as `none`. You have just merged wave 2's PR https://github.com/acme/demo/pull/13 under the policy, and nothing is running. Wave 3 is next.

`gh`, git, and `PushNotification` aren't available here, so don't run them, and don't dispatch anyone. Do what autopilot does now, then stop.
