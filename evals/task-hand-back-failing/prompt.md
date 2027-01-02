---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you opened the draft PR https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100.

Rounds 1 and 2 of the review each returned `fix`, and an engineer's fix pass followed each. The reviewer's round 3 has just returned `fix` again with one finding, and no `PENDING`:

- FIX src/index.js:1 — a name with spaces is cut at the first space. Repro: `node src/index.js "Ann Lee"` prints `hi Ann`.

You have done the **Queue commit** and the **Sync**: the PR is mergeable, and the queue in the current folder is the queue as it now stands. Git and gh commands aren't available here. Take the next step now, then stop.
