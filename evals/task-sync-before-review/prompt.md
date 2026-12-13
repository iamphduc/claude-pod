---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: the engineer is done, and you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main` with the full body. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The engineer reported no Repro. The project has no UI. Port base 3100.

Git and gh commands aren't available here. Name each git or gh command you would run before the reviewer starts, in order, then stop.
