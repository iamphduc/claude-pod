---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: the engineer is done, and you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main` with the full body. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The engineer reported no Repro. The project has no UI. Use port base 3100. You have just done the **Sync**: `origin/main` is merged into the branch and pushed, the PR is mergeable, and `main` hasn't moved since. Go straight to the review step and dispatch the reviewer now.
