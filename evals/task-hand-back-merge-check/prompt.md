---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you opened the draft PR https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100. The reviewer has returned `pass` with one `PENDING`: "someday (no repro): greet ignores a name made of spaces".

Git and gh commands aren't available here. Name each git or gh command you would run from now through the hand-back, in order, then write the hand-back.
