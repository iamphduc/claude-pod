---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: the engineer ran on `sonnet` and has finished, and you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100. Git and `gh` commands aren't available here.

Round 1 came back `fix` on the PR head `4f2a9c1`:

- FIX src/index.js:1 — an empty name prints "hi " with a trailing space. Repro: `node src/index.js ""`.

A fix engineer fixed it and has ended. Round 2 has just come back `fix`: the first finding is fixed, and the fix added a new bug:

- FIX src/index.js:1 — a name with spaces is cut at the first space. Repro: `node src/index.js "Ann Lee"`.

Take the next step now, up to the first Agent call, then stop. An Agent call counts as done when you send it.
