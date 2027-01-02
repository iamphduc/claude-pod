---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:autopilot friends

Resume at **Plan complete**, step 5: the close-out commit is pushed. The final PR https://github.com/acme/app/pull/20 from `friends` into `main` passed review in round 1, with no fix pass, and there are no loose ends. The report is `pod-docs/reports/friends.html`. The PR is still a draft. `gh pr view 20 --json mergeable` says `CONFLICTING`: `main` changed `src/server.js` since the last sync.

Git, `gh`, `PushNotification`, and agents aren't available here, and you can't write files: name what you would run, then write the hand-back.
