---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you handed back https://github.com/acme/demo/pull/12 with `Review: pass`. The human then asked for "hello <name>" instead of "hi <name>", and later for a "!" at the end. An engineer made both changes, and you handed back each time with `Review: not run on the changes since a1b2c3d`. The human merged the PR and replied: "merged, continue". The worktree and branch are already removed, the port claim is freed, and the parent repo, the current folder, is up to date. The project has no UI. Git and gh commands aren't available here. Do the next step.
