---
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:task greet by name: print "hi <name>" when a name is passed, and give each test its own temp file

Resume it: you handed back https://github.com/acme/demo/pull/12 with `Review: pass` and listed the open entry about `--loud` with your recommendation to accept it. The PR isn't merged yet, and the human replied: "ok to your recommendation". The task worktree is `worktree/` in the current folder, and the parent repo is the current folder. No UI. `main` hasn't moved.

Git and gh commands aren't available here: write the files, skip the commits, and hand back.
