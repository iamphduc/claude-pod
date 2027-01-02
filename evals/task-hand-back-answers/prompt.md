---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100.

The engineer reported: tests went red then green (`node --test`, 3 tests), it ran the command with a name and saw the greeting, `Not checked: nothing`. The reviewer has returned `pass` in round 1 with no findings and no `PENDING`; it ran `node --test` and the smoke recipe.

You have done the **Queue commit** and the **Sync**: the PR is mergeable and marked ready, its CI passes on the last commit, and the queue in the current folder is the queue as it now stands. Git and gh commands aren't available here. Write the hand-back now.
