---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:code demo

Resume at **Plan complete** step 7. Steps 1 to 6 are done: the final PR https://github.com/acme/demo/pull/20 into `main` is open, the reviewer's verdict is `pass` in round 1 (it ran `node --test`, 3 tests, and the smoke recipe), step 4 sorted the one open entry as **Someday**, the reporter wrote `pod-docs/reports/demo.html`, and no worktree is left. The project has no CI and no UI; its start command is `node src/index.js`.

`gh`, git, and `PushNotification` aren't available here, so don't run them. Write step 7's hand-back now, then stop.
