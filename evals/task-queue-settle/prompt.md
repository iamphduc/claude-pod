---
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:task greet by name: print "hi <name>" when a name is passed, and give each test its own temp file

Resume it: you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The task worktree is `worktree/` in the current folder, and the parent repo is the current folder. No UI. The engineer reported: `greet <name>` now prints the name, with a test; each test writes its own temp file, so `test/greet.test.js` no longer shares `/tmp/greet.txt`; all tests pass; no concerns. The reviewer has returned `pass` with one finding: `[PENDING · product choice · now] task: a name longer than the terminal wraps onto a second line, which reads fine`. **Sync** is done, and `main` hasn't moved.

Git and gh commands aren't available here: write the files, skip the commits, and hand back.
