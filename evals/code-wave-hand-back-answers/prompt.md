---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:code demo

Resume in sprint `one`, wave 1. Preflight is done and the browser check is settled as `none`. A1 came back with tests red then green (`node --test`, 3 tests), `Not checked: nothing`, and `Confidence: high`. You merged it into `one-w1`, ran the smoke recipe and the wave check (both passed), wrote the queue entries, and opened the wave PR https://github.com/acme/demo/pull/14, `feat(greet): greet by name (wave 1/2)`, into `demo`. The project has no CI.

`gh`, git, and `PushNotification` aren't available here, so don't run them, and don't dispatch anyone. Hand the wave back to the human now.
