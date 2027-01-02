---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:autopilot friends

Resume at **Plan complete**, step 5: the close-out commit is pushed. The final PR https://github.com/acme/app/pull/20 from `friends` into `main` passed review in round 1, with no fix pass, and you marked it ready. On the close-out commit its `verify` check then failed: `npm run lint` reports an unused variable `limit` in `src/server.js`. The parent repo is on `friends`, and the review worktree `friends-review` is still there.

Git, `gh`, `PushNotification`, and agents aren't available here, so dispatch nobody. List what happens from now until the hand-back, in order, one line each: every git or `gh` command, with who runs it (you or an agent), and every agent you would dispatch, with what you give it. Then stop.
