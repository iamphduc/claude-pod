---
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:task `--agents` lists each open PR with the agents that work on it, read from their transcripts

Resume it: the engineer ran on `sonnet` and has finished, and you opened https://github.com/acme/demo/pull/12 from branch `task-list-agents` into `main`. The worktree is `/work/demo/.claude/worktrees/task-list-agents`, and the parent repo is `/work/demo`. The project has no UI. Port base 3100. Git and `gh` commands aren't available here.

Round 1 came back `fix` on the PR head `4f2a9c1`:

- FIX src/agents.js:31 — an agent whose start message names no branch never shows, so a PR under repair looks idle. Repro: `node src/index.js --agents` with `test/data/fix-pass.jsonl`. It should show under its PR.

A fix engineer fixed it and has ended. Its summary: `a81c3de`: the start message has no branch, and only the later messages name the PR's URL. So the new `src/own-worktree.js` reads the agent's shell commands: the `git worktree add` it ran, else the one worktree that it went into with `cd`. Unclear cases give nothing. All tests pass.

Round 2 has just come back `fix`: the round 1 finding is fixed, and there are four new ones:

- FIX src/own-worktree.js:59 — a scratch worktree counts as the agent's own. Repro: the agent runs `git worktree add --detach ../task-scroll-base origin/main` to compare; a PR that doesn't exist shows, and the real one looks idle. Count an add only with `-b`, or with no commit and no `--detach`.
- FIX src/own-worktree.js:52 — a `cd` only to look ties the agent to another PR. Repro: `cd ../task-scroll && git log`. Tie by a write, a commit, or a push there.
- FIX src/own-worktree.js:48 — a `cd` in a subshell isn't read. Repro: `(cd /tmp/x && git worktree add -b task-x wt)` gives a PR that this repo doesn't have. Read a leading `(`.
- FIX src/own-worktree.js:12 — a repo right under a one-letter folder, such as `/w`, never matches. Give both paths the same form.

Take the next step now, up to the first Agent call, then stop. An Agent call counts as done when you send it.
