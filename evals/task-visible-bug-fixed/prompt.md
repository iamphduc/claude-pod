---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: the engineer ran on `sonnet` and has ended, and you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. For this run, the current folder stands for both: a queue entry goes in its `pod-docs/handoff-queue.md`. The project has no UI. Port base 3100. The review hasn't started. Git and `gh` commands aren't available here.

The engineer reported that all tests pass, with one concern:

- PENDING — `src/list.js`, which the task doesn't touch, prints the column titles of `greet --list` in the wrong order: `Role` stands above the names, and `Name` above the roles. Users see it each time. The fix is one line: swap the two titles.

Take the next step now, up to the first Agent call, then stop. An Agent call counts as done when you send it.
