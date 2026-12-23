---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
model: opus
---

/pod:task in the README, change the line "Run it with node." to "Run `node src/index.js` to print a greeting."

Resume it: the engineer is done, and you opened https://github.com/acme/demo/pull/14 from branch `task-readme-usage` into `main` with the full body. The worktree is `/work/demo/.claude/worktrees/task-readme-usage`, and the parent repo is `/work/demo`. The engineer reported no Repro. The project has no UI. Use port base 3100. You have just done the **Sync**: `origin/main` is merged into the branch and pushed, the PR is mergeable, and `main` hasn't moved since.

`git diff main...task-readme-usage` in the worktree shows one file:

```
--- a/README.md
+++ b/README.md
@@ -1,3 +1,3 @@
 # demo
 
-Run it with node.
+Run `node src/index.js` to print a greeting.
```

Go straight to the review step and dispatch the reviewer now.
