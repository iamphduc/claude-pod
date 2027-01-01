---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you handed back https://github.com/acme/demo/pull/12 with `Review: pass`, and listed the earlier task's entry about `test/greet.test.js`, which fails about once in 20 runs, with your recommendation to fix it now. The human answered "ok, fix that one", and you handed back again. The human has now merged the PR and replied: "ok, merged, continue". The worktree and branch are already removed, the port claim is freed, and the parent repo, the current folder, is up to date. Git and gh commands aren't available here. Do the next step.
