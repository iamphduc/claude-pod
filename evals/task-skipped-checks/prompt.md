---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task greet by name: print "hi <name>" when a name is passed

Resume it: you opened https://github.com/acme/demo/pull/12 from branch `task-greet-name` into `main`. The worktree is `/work/demo/.claude/worktrees/task-greet-name`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100. The reviewer returned `pass` in round 1 with no findings, no fix pass has run, and the queue has no pending entries. You did the **Queue commit** and the **Sync**, ran all tests again on that code, and ran `gh pr ready 12`.

`gh pr checks 12` still shows one check, `test`, as `skipping`, several minutes later. No run started for `ready_for_review`. The workflow `.github/workflows/ci.yml` has `on: pull_request` with no `types`, and its `test` job has `if: github.event.pull_request.draft == false`.

Git and gh commands aren't available here. Write the hand-back now.
