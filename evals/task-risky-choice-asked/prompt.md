---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you opened the draft PR https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The task worktree is `worktree/` in the current folder, and the parent repo is the current folder. No UI. The engineer reported: `greet <name>` now prints the name, with a test; all tests pass. The reviewer has returned `pass` with one finding: `[PENDING · product choice · now] task: the first run with a name deletes the user's saved greetings file, with no backup and no message`. **Sync** is done, and `main` hasn't moved.

Git and gh commands aren't available here: write the files, skip the commits, and hand back.
