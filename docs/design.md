# pod design: how work gets checked

Why pod checks work where it does, what each check covers, and what we chose not to do. Written for people changing pod; agents follow their own instructions and the skills, not this file.

## The short version

- **Each wave: automated gates, no reviewer.** Engineers test their own slice and check it in the browser; the orchestrator checks file ownership and runs the smoke test on the combined wave before opening its PR. Anything wrong it can see there gets fixed there, by one wave-fix engineer, not deferred. Then it merges (you, or autopilot).
- **Nothing hangs quietly.** The orchestrator checks on its background agents every 15 minutes and restarts one that has stopped making progress.
- **End of plan: one reviewer, reading in pieces and running the checks.** Before the final plan PR goes to `main`, `pod:reviewer` runs the tests and the smoke recipe's scripted checks, reviews each wave's diff on its own, then the plan as a whole, keeps only findings it can pin to a line, and posts them on the PR.
- **At most two fix passes, then merge.** An engineer fixes the blocking findings; the reviewer checks the fixes. Still failing → one more pass and check, then the PR comes back to you either way. No loops.
- **Keep plans small.** A few sprints each, so the end-of-plan review stays readable and late fixes stay cheap.
- **The plan branch keeps up with `main`.** At the start of each sprint, anything new on `main` is merged into the plan branch and smoke-tested, so conflicts show up small and early.
- **CI is optional, and a real gate when it's there.** With CI, autopilot needs every check to pass and won't treat "no checks" as a pass; `/pod:init` adds a minimal workflow when you ask for it, and pod never asks you to add one.
- **Test first, real TDD.** Every success criterion names a test; engineers write it, watch it fail, then make it pass, and the tests decide when they're done. The reviewer checks the tests are honest and reviews what they don't cover.
- **`/pod:task` PRs get the same reviewer.** They go into the branch you're on, or from your default branch into `merge-target` from `pod-docs/config.md`, so each one is reviewed before it merges.

## The flow

```
/pod:plan → /pod:sprint → /pod:code
                              │
          ┌───────── per wave ┴───────────────────────────────────────┐
          │ engineers build slices in parallel worktrees               │
          │   └ each: tests + typecheck + lint + browser check         │
          │ orchestrator combines the wave in its own worktree         │
          │   └ files-owned check, merge, smoke test on the whole wave │
          │ wave PR → plan branch → merged (you, or autopilot)         │
          └────────────────────────────────────────────────────────────┘
                              │ all sprints done
          ┌───────── end of plan ─────────────────────────────────────┐
          │ final PR: plan branch → main                               │
          │ pod:reviewer: per-wave pass → whole-plan pass → filter     │
          │   pass → merge          fix → fix pass → re-check, max 2×  │
          └────────────────────────────────────────────────────────────┘
```

## What each check covers

| Check | Who | When | Catches |
|---|---|---|---|
| Test first | engineer | every slice | a success criterion not actually met — each has a test written before the code |
| Static checks | engineer | every slice | broken tests, types, lint, build |
| Edges first | engineer | every slice | a gap the spec left open in a rule — listed before the code, and tested when a user would notice it or it could lose data or break security |
| Run it | engineer | every slice | the change doesn't work when used — the real command, request, or page in its own browser session; saved data read back after a reload |
| Files owned | orchestrator | every wave | a slice edited files it doesn't own — allowed only in a file that no slice in the wave owns, for the outdated lines of an older test or a small and safe extra fix |
| Smoke test | orchestrator | every wave | slices that work alone but break together |
| Look check | orchestrator | every wave that changes what a user sees | pages off the plan's Look (colors or fonts it doesn't list), sideways scroll at phone width, unreadable text |
| Wave fix | orchestrator + one engineer | every wave, when needed | a defect you'd see on the combined wave that no check fails on (wrong behavior, unreadable text), proved by a measurement first — fixed before the wave PR |
| Stall watch | orchestrator | every 15 min while agents run | an agent hung in one tool call |
| CI | GitHub Actions (or your CI) | every PR | the project's own build/test/lint, secrets committed by mistake — run by something other than the agent that wrote the code |
| Mechanical merge checks | autopilot | every PR | red CI (or no checks on a repo that has CI), merge conflicts, open threads |
| Sync with `main` | orchestrator | every sprint start | the plan drifting from `main` (merge conflicts, a `/pod:task` the plan breaks) |
| Engineer's own stop | engineer | every slice | a change its own engineer wouldn't merge, reported as `BLOCKED` with why |
| **Code review** | **pod:reviewer** | **end of plan** | bugs, security, unmet goals, missing tests, one wave breaking another, duplicated code — plus a re-run of the tests and scripted smoke checks on the final code |
| **Code review** | **pod:reviewer** | **every `/pod:task` PR** | the task not done (or overdone), bugs, security, missing tests |

## Why no reviewer per wave

We tried two per-wave designs and dropped both:

- **A challenger** that scored every PR 0–100. It repeated the reviewer's checks at the same level, then reviewed the reviewer.
- **A pr-reviewer** on every wave PR with a fix round. It worked, but added an agent run (often two) to every wave. That's a lot of cost and time for a solo developer, when the automated gates already catch most breakage.

Real-world practice backs this. Guides on running agents in parallel put **automated gates** — tests, CI, scope checks — at each task, and keep human or AI review for when work is ready to land ([Augment Code](https://www.augmentcode.com/guides/how-to-run-a-multi-agent-coding-workspace), [MindStudio](https://www.mindstudio.ai/blog/git-worktrees-parallel-ai-coding-agents)). pod's per-wave gates match that list.

## Why the end-of-plan review reads in pieces

The obvious design — one reviewer reads the final PR's whole diff — is the weakest one:

- Review quality drops sharply after the first **200–400 lines** ([DEV](https://dev.to/code-board/why-large-pull-requests-are-killing-your-code-quality-in-2026-52ij)).
- PRs over **1,000 lines** show about **70% lower defect detection** ([DEV](https://dev.to/code-board/why-large-pull-requests-are-killing-your-code-quality-in-2026-52ij)).
- AI-written PRs already run about **2.5× larger** than human ones and wait far longer for review ([FlowVerify](https://www.flowverify.co/blog/ai-code-review-bottleneck-2026-data)).
- This isn't only a human limit: AI reviewers give much better results on a clearly scoped ~200-line change ([Graphite](https://graphite.com/blog/introducing-graphite-agent-and-pricing)).

A plan's final PR is easily thousands of lines. The fix, used by GitHub itself, is to **split one big change into a stack of small ones and review each** ([GitHub blog](https://github.blog/engineering/turn-one-giant-ai-generated-pull-request-to-a-reviewable-stack/)). pod already has that stack: every wave lands on the plan branch as its own commit. So the reviewer walks the plan branch's first-parent history and reviews each wave's diff separately, then does one whole-plan pass for what only shows across waves.

## How the reviewer works

`pod:reviewer` never edits, pushes, merges, or approves. It does run things: the only files it leaves behind are build output and caches in its own worktree.

1. **Read the ground truth** from the main repo: the plan (goals, scope, **Verification** section), every archived sprint doc for the plan (each slice's success criteria), the codebase brief, known issues, and decisions. Then **run the checks**: the smoke recipe's `Verification:` command, every scripted check it lists, and every `pod-docs/features.md` row (browser rows in its own browser session, judging text and state, not looks). A failing check is a blocking finding.
2. **Per-wave pass.** For each first-parent commit on the plan branch (skipping docs-only commits), review `git diff <commit>^1 <commit>`:
   - **Honest tests** — each criterion's test exists, would fail if the behavior broke, and isn't weaker than the criterion.
   - **Beyond the tests** — branches, error paths, and inputs no test covers; code special-cased to pass.
   - **Bugs** — hardest at the seams between that wave's slices.
   - **Security** — injection, auth bypass, exposed secrets, unsafe deserialization.
   - **`[manual]` criteria** — the engineer said how each was checked, and the code plausibly does it.
3. **Whole-plan pass** over the full diff, for what no single wave shows:
   - **Plan goals** — the plan's Goal and Verification criteria hold on the final code.
   - **Later waves breaking earlier ones** — a shared type, route, schema, or config reshaped after something already relied on it.
   - **Duplication across waves** — the same helper written twice by different slices.
4. **Filter** ([like Claude Code Review](https://www.gend.co/blog/claude-code-review-ai-agents)): keep only findings it can point to by `file:line` with a concrete failure. Before calling anything non-blocking, it tries to build a repro — a user's steps, or a test through the code's own interface with fakes for what the app doesn't control; if it can, it's blocking. Rank them — security, then correctness, then unmet goals, then missing tests. Suspicions it checked and dropped are listed as **Dismissed**, with why, so you can overrule a call you'd otherwise never see ([pstack's `/interrogate`](https://flaviocopes.com/pstack) does the same).
5. **Post** the verdict and findings as a comment on the final PR.

Findings are one of:

- **`FIX`** (blocking) — a real bug, a security hole, an unmet plan goal or success criterion, a failing check, or new behavior a user would notice (or that could lose data or break security) with no test. Wrong logic is always blocking, even in an app that only runs locally; "local only" excuses missing hardening like rate limits, not bugs. In round 1, a small and safe problem blocks too (a known cause, and a fix of a few lines that is easy to undo and can't lose data, weaken security, or change what people pay or are sent), so an engineer fixes it and you aren't asked. Until 0.32 a fix that users see always came to you, but most bugs are visible, so you had to start another task for an obvious fix. Now the hand-back names it instead. It costs a fix pass and a re-check. A re-check leaves a new one as a `PENDING`, so it can't use up the second pass.
- **`BODY`** (non-blocking) — only the PR's text is wrong: a commit in no review step, a **Proof** claim the reviewer's run contradicts, a `Skim` step that hides logic. The orchestrator wrote that text, so it corrects it, with no fix pass and no second review. In 42 reviews that ended in `fix`, about 8 had nothing but PR text to fix. The cost: nobody re-checks the corrected text.
- **`PENDING`** (non-blocking) — duplication, simpler shapes, risks it couldn't confirm. Its label says first why it isn't a `FIX` — `no repro`, `product choice`, or `hardening` — then when it matters: `now` / `before hosting` / `someday`, as in `[PENDING · no repro · someday]`. A `no repro` ends with what it tried, a `hardening` with what it needs. These go to the handoff queue and are listed for you at hand-back; the next plan can pick them up.

## The fix pass

One review, at most two fix passes, then merge — no endless loops ([Tembo](https://www.tembo.io/blog/claude-code-multi-agent-orchestration)). It was one pass until 0.28. But in five test runs of a plan's end, every re-check still failed, and in four of them the fix itself had added a bug. Those bugs were real, so letting them through was no answer, and each would have cost the human a `/pod:task`. The second pass is for them. No run has shown yet how often it is enough.

1. The orchestrator cuts `<plan-slug>-fix` off the plan branch in its own worktree.
2. One `pod:engineer` fixes **exactly** the `FIX` findings, runs its usual checks, and pushes. A finding it thinks is wrong, it leaves and explains.
3. The orchestrator opens a PR from `<plan-slug>-fix` into the plan branch and merges it; the final PR updates in place.
4. The reviewer re-checks **only those fixes** (round 2, or 3 after a second pass), from the head round 1 reviewed, which the orchestrator passes as **round-1 head**: each finding's repro, then the fast checks and suites in full, and only the end-to-end specs that reach a file changed since round 1, by the fix or by a merge from the merge-target. Round 1 already ran the rest on the same code, and end-to-end specs are the slow part. A fix in shared code or config, or a spec whose reach is unclear, still gets every spec; a fix that changes nothing but words gets only the tests the words touch ([#189](https://github.com/iamphduc/claude-pod/issues/189)).
5. Still failing after the first pass → steps 1–4 once more, with the new findings.
6. Pass → you merge the final PR. Still failing → it comes to you marked `review still failing` (autopilot stops there too). You decide: fix by hand, merge as is, or re-plan.

## Reviewing `/pod:task` PRs

A `/pod:task` change skips the whole plan machinery — no sprint doc, no smoke test on a combined wave, no end-of-plan review — and lands straight on `main`. So it gets its own review, with the same reviewer and the same rules, in a lighter shape:

- **One pass, no pieces.** A task is one small diff, so there's no per-wave or whole-plan pass. The reviewer checks it against the **task** as you gave it: done, not overdone, no bugs, no security holes, a test for the new or fixed behavior.
- **Fewer tests for words, never no review.** When the diff changes only words people read, the reviewer runs just the tests those words reach. The diff decides this, not the PR's claim or its size ([#189](https://github.com/iamphduc/claude-pod/issues/189)).
- **Reproduce first, fix the cause.** For a bug, the engineer reproduces it on the path the user hit before touching code, names the cause, and re-runs the same steps after the fix; the reviewer checks the diff fixes that cause, not just the symptom. A fix for the symptom passes its test and the bug comes back by another path ([pstack's Bug fix playbook](https://flaviocopes.com/pstack) makes the same demand).
- **Same fix passes.** Blocking findings go to an engineer on the build's model in the retained worktree and branch, so `--model=sonnet` keeps the whole task on Sonnet; the PR updates in place; the reviewer re-checks just those fixes. At most two passes, as for a plan. When round 2 finds several bugs in code that the first pass added, the second pass replaces an unsound approach instead of patching it ([#232](https://github.com/iamphduc/claude-pod/issues/232)).
- **Then it's yours.** The PR comes back with the verdict — `Review still failing` if two fix passes didn't clear it — and you merge.
- **Entries get settled as you go.** A project that works mostly through tasks never reaches a plan's queue tidy-up, so its queue only grew. Each task settles the entries it touched and recommends what to do with new ones. The recommendation sits in the entry itself, because a question asked only in chat was lost at the next merge ([#188](https://github.com/iamphduc/claude-pod/issues/188)). Everything about a PR is settled before its merge, which accepts the PR's small choices: an answer that comes later can't go into the PR ([#225](https://github.com/iamphduc/claude-pod/issues/225)).
- **Your later changes aren't reviewed again.** Changes you ask for after the hand-back go to an engineer, with no new review unless you ask for one: you are checking each change yourself ([#120](https://github.com/iamphduc/claude-pod/issues/120)).
- **Skip it on purpose: `/pod:task --no-review <task>`.** For a typo or a one-line config value, a review costs more than it's worth, and you look at every task PR before merging anyway. The skip is a flag you choose, never automatic by diff size: small isn't the same as safe — a one-line auth change is tiny and dangerous.

## PR bodies

Every PR pod opens has the same body (`skills/code/pr-template.md`), in two layers. The top layer is for your merge choice: what the PR does in one sentence, a **What changed** table with the before and after of each change, the risks, and then a **review guide** that links each step's diff. The folded **Proof** holds what the agents must show: the repro, each test's red and green commits, the checks run, and the browser rows.

- **The review guide is the story of the change.** It lists the steps in the order they were built, and each step links to only its own diff: a commit, a slice's merge, or a fix. You read the PR step by step instead of as one wall of diff. Reviewing in commit order is the core of [Reviewer First Pull Requests](https://www.5xx.engineer/2025/02/13/rfprs.html), and Warp's agent skill puts the guide right after the summary ([write-pr-description](https://github.com/warpdotdev/common-skills/blob/8792394ff1b655e0af451b8fabb68ef0cfcbd208/.agents/skills/write-pr-description/SKILL.md)).
- **Weights say where to spend your attention.** `Read` marks logic, data, contracts, one-way doors, and security. `Skim` marks tests, renames, and docs. `Done` marks waves reviewed earlier. You read less, but you read the right parts.
- **The reviewer reads everything anyway.** The author of the code also writes the guide, so the guide could steer you past a bug. The reviewer checks the guide against the diff, and a `Skim` step that holds logic is a `BODY` finding: the orchestrator corrects the guide before the PR comes to you.
- **One change per commit.** The guide only works if each commit is one step, so engineers commit renames and moves on their own ([Prat](https://dev.to/nicooprat/how-to-write-reviewer-friendly-pull-requests-16aj)).
- **Skills write the body, agents don't.** Agents keep every rule in their own file, so the template sits with `/pod:code`. The engineer reports its proof in its **Final output**, and `/pod:task` writes the body from it.
- **Proof, not prose.** The proof section asks for exact commands and results, as [React's template](https://raw.githubusercontent.com/facebook/react/main/.github/PULL_REQUEST_TEMPLATE.md) does. A study of 33.6k agent PRs found that structured bodies went with faster reviews, while long text did not help ([Watanabe et al.](https://arxiv.org/html/2602.17084v1)).
- **The body describes the end state.** After a fix pass or a review, the body is written again, never appended to ([Google](https://google.github.io/eng-practices/review/developer/cl-descriptions.html)).

## Test first

Success criteria used to be prose, and the reviewer judged them by reading code. Now they're tests, written first:

- **The sprint-planner names a test per criterion** — `[test] <behavior> — <file> › <test name>` — and puts the test files in the slice's **Files owned**. `[manual]` is kept for what a test genuinely can't check, like visual layout, and those get checked in the browser. A check covers each case that can behave differently, once: a case that must behave the same as one already covered adds nothing. A change to something shared is checked everywhere it is used. For example, a System theme that follows Light or Dark adds no screenshots. One run spent about 100 minutes on 169 screenshot pairs, half of them repeats.
- **Engineers do real TDD.** Red: write the named tests, put throwing stubs where the code will go, and watch the tests fail on an assertion — a missing module or a type error doesn't count, because the test body never ran. Green: the least code that passes them. Each criterion's test and code go in one commit. Refactor with the tests green. Any extra logic no criterion covers gets its own test first too. Engineers never weaken a test to make it pass.
- **The tests decide "done".** An engineer doesn't judge its own work by reading it; a slice is done when its criteria's tests pass along with the rest of the suite.
- **The reviewer re-runs red.** It runs each new test against the code before its commit. A test that passes there tests nothing. This used to be a separate `test(<area>):` commit before the code, and the commit order was the evidence. But that order shows only when a test was committed, not that it fails without the code, and it doubled the test and code commits.
- **No test runner → set one up first.** The sprint-planner makes that the sprint's first, solo slice; a feature slice never invents one.

This is how spec-driven setups work — the written spec drives what gets built and checked ([GitHub Spec Kit](https://github.com/github/spec-kit)) — carried one step further, into tests that run.

**What the reviewer does with it.** Tests an agent writes for its own code can be honest and still miss things, so the reviewer does two jobs:

1. **Check the tests are honest** — each criterion's test exists, asserts the behavior (not the implementation, no mocking the unit under test), and fails against the code before it.
2. **Review what the tests don't cover** — branches, error paths, and inputs no test exercises; code special-cased to pass the tests' values; logic nobody asked for; bugs at the seams between slices; security, which tests rarely check.

Every commit passes its tests, so a plain `git bisect` works. The costs: the reviewer runs each checked test once more, and a test for a new module can only fail on import at the parent, so the engineer's red output has to show the assertion. In a plan, the reviewer re-runs red for `Read` steps and doubtful tests, not every criterion.

## Keeping the plan branch in sync with `main`

The plan branch lives for the whole plan. Meanwhile `main` keeps moving — a `/pod:task` lands, or you commit something yourself. Without syncing, all of that meets the plan for the first time at the final PR: the worst moment for a conflict, and the plan's code was never tested against it.

Real-world practice is to keep branches short-lived and merged often, because drift grows with time ([Atlassian](https://www.atlassian.com/continuous-delivery/continuous-integration/trunk-based-development)). pod's plan branch can't be as short-lived as a trunk-based branch, so it does the next best thing: **at the start of every sprint** (after the first), the orchestrator merges `origin/main` into the plan branch in its own worktree, runs the smoke test on the result, and pushes. A conflict or a failing smoke test stops the run while the drift is still one sprint's worth. It merges rather than rebases, so no one ever force-pushes the plan branch.

## The feature map

The smoke recipe proves the app starts; it doesn't say how to prove a given feature still works, so each agent worked that out again, and an older feature was only re-checked if a test happened to cover it. `pod-docs/features.md` keeps one row per user-facing feature: how a user reaches it, how an agent drives the running app, and what observable state proves it works — the feature map from pstack's verification skill ([flaviocopes.com/pstack](https://flaviocopes.com/pstack)).

- **Who writes it.** The scout starts it at init and drives each row once. The orchestrator adds rows at each wave check, where it drives the new features anyway, so parallel slices never edit the same file. A `/pod:task` engineer edits the row in its own branch.
- **Who runs it.** Engineers and the wave check drive the rows a change touches. At plan end the reviewer drives every row, old ones included — a regression pass. A `/pod:task` reviewer drives only the rows whose feature runs a file the diff changes, or every row when the diff changes what every page uses: a small task shouldn't wait on the whole app, and it still gets the full test run and CI.
- **What the first run taught.** On a browser-only chess app, 6 of the scout's 10 rows were "run this test file" (told to prefer commands because the reviewer had no browser), and the reviewer drove 1 row — the only one a command could reach. A test file repeats `Verification:` and proves nothing about the running app, so a drive must act on the app; and the reviewer now drives browser rows itself, judging text and state but never looks. The sprint-planner had also put `docs/features.md` in one slice's files, which would force two feature slices into separate waves; it now leaves the file to the orchestrator.
- **It can't hide a bug.** A failing row is a bug unless a plan changed that feature on purpose. Editing the row to make it pass is never the fix.
- **How and why live next to it.** `features.md` says how to prove a feature works; `pod-docs/feature-details/<slug>.md` says how it works and why it's built that way, so a later plan doesn't dig through archived sprint docs. The reporter writes them at plan end, because it already reads the whole paper trail there and nothing else is writing; a `/pod:task` engineer adds a History line in its own branch. Each file stays short and records what the code can't show — the why and the traps — because docs that restate the code go stale and mislead ([Böckeler on spec-driven tools](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html), [Nygard — ADRs](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions), [Gloaguen et al.](https://arxiv.org/abs/2602.11988)). No backfill, and no docs version bump: the folder appears when the first plan ends, and notes written from code alone would only repeat it.
- **Not a separate skill.** pstack writes a project-local `verify-<app>` skill. pod's agents already read the brief and docs, so a table in `pod-docs/` gives them the same thing without another file to keep in sync.

## CI as a gate

Engineers run tests, types, lint, and build on their own machine, and the orchestrator runs the smoke test. That's the agent checking its own work. Real-world setups add **required CI checks** on every PR — deterministic gates (lint, test, type, build) plus scanning (secrets, dependencies) — run by something other than the code's author ([Augment Code](https://www.augmentcode.com/guides/ai-agent-pre-merge-verification)).

Before, autopilot's "every required check passes" rule was satisfied by a repo with **no CI at all** — zero checks, zero failures. Now:

- **The scout records CI** in the brief: what runs on pull requests, or `none`. The repo wins over the brief: CI config in the repo (such as `.github/workflows/`) counts as CI, even when the brief says otherwise. You can add CI any way you like, without running `/pod:init` again.
- **`/pod:init` adds a minimal workflow when you ask for it**: the smoke recipe's `Verification:` command on every PR. It had a gitleaks secret scan until 0.24: the scan skipped the commits of slices merged into a wave, so wave PRs passed with 0 commits scanned, and about 2,600 commits across pod projects held no real secret. It used to offer one on every project without CI and record a no as a `CI: none` decision; it no longer offers, so there is nothing to record.
- **Autopilot uses CI when it's there**: with CI, a PR with **zero** checks is not mergeable. Without it, the wave check is the gate. CI was required until the third run, where it ran 25 times and never failed: it repeats the wave check's `Verification:` command, and its own value — a clean-machine run — matters most once an app is hosted. So `/pod:plan` asked whether the bootstrap should add it, recommending yes. That question came on every new repo, and a new repo is often a throwaway prototype, so now the bootstrap adds CI only when you ask for it.
- In `/pod:code` you merge, so there's no hard rule — but every hand-back shows the PR's CI status, or `no CI`. In `/pod:task`, the merge verdict counts the PR's CI.
- **Draft until done.** `/pod:task`'s PR and the final plan PR are drafts until the last commit is pushed. Before, each hand-back waited for a queue commit that changed no code: four waits, 17.5 minutes, in one measured run ([#229](https://github.com/iamphduc/claude-pod/issues/229)). Rejected: `[skip ci]`, since required checks then never report; amending the last commit, which needs a force push; and leaving it to each project to skip docs-only pushes, which can hide a red check on the commit before. Wave PRs stay normal: they open when the work is done. At plan end, pod waits for CI again, since it now starts only there, and sends a failed check to a fix pass: nobody may be there to ask. The cost: a problem that only another system shows, such as Windows, appears at the end.
- **No CI isn't nagged.** A prototype without CI is a choice, not a fault: autopilot says once that merges rest on the wave check, and nothing else asks for CI.

## Where rules live

**Skill or agent.** A skill is a command the human types: it runs in their session, talks to them, and coordinates agents. An agent is a worker: it runs alone, in the background or in parallel, often with tools locked down. A worker's rules always live in an agent file, never in a skill that a general-purpose agent is told to follow. A command whose work is done by an agent is a thin skill that dispatches it, like `/pod:sprint`. Work becomes an agent only when it needs what a skill can't give: tools Claude Code itself locks down (the reviewer can't edit, the researcher has no Bash), running in parallel, or its own model. Anything that dispatches agents stays a skill, because a subagent can't start other subagents.

An agent's markdown body **is** its system prompt: Claude Code loads it when the agent starts ([Claude Code docs](https://code.claude.com/docs/en/sub-agents)). So every rule a **background agent** needs lives inside its own file — the engineer's contract in `agents/engineer.md`, the sprint doc template in `agents/sprint-planner.md`. An agent never has to remember to read a separate file, never hits a permission prompt for a file outside the project (a background agent can't answer one), and never depends on a path being filled in.

Rules only a **skill** needs sit next to that skill (`skills/autopilot/policy.md`, `skills/plan/plan-template.md`); skills run in the main session, where reading a plugin file is fine. Skills that dispatch an agent read the fields to pass from the agent's own file.

## Why the rule files are short

After the third run, every agent and skill file was cut to guardrails, contracts, and the goal with its reason — about 16,900 words down to 9,900. New features grew them back, and a second pass in pod 0.7.1 cut the agents, skills, templates, autopilot policy, and init scaffold together from 16,972 words to about 15,400, leaving every parsed contract and guardrail in place. The rule for future edits, and the sources behind it, are in [CONTRIBUTING.md](../CONTRIBUTING.md) under "Editing the rules".

## Keep plans small

Reviewing at the end has one real cost: a bug found then was built on for the rest of the plan, so it costs more to fix than it would have mid-plan. Long-lived branches make this worse the longer they live ([Atlassian](https://www.atlassian.com/continuous-delivery/continuous-integration/trunk-based-development), [Ardalis](https://ardalis.com/trunk-based-development-vs-long-lived-feature-branches/)).

So `/pod:plan` aims for **at most 4 sprints per plan** (one is fine). Bigger goals become several plans in a row, each merged to `main` before the next starts. That keeps the final review readable and the plan branch short-lived.

## What the first real run changed

pod's first real run (two plans, 5 sprints, 11 waves, a Flappy Bird game with a server) worked: every plan check held, no merge conflicts, test-first in almost every slice. Reading its transcripts found three problems, each now fixed:

- **An agent hung for 1h53m and nobody noticed.** One engineer's browser call waited inside the page and never answered; the whole wave sat idle, and the engineer's report didn't mention it. A tool call with no timeout just keeps waiting, because no error ever fires to trigger recovery — the standard fix is a watchdog that checks whether the work is still producing output, not whether the process is alive ([DEV — stalled tasks](https://dev.to/bobrenze/how-ai-agents-handle-stalled-tasks-and-timeouts-lessons-from-my-production-failure-1jj9), [DEV — watchdog pattern](https://dev.to/mukesh_13/the-watchdog-pattern-keeping-a-long-running-ai-agent-alive-on-a-bare-vps-56o2), [AgentCenter](https://www.agentcenter.cloud/blogs/how-to-detect-agent-stuck-or-looping)). So: the orchestrator checks each agent's transcript file every 15 minutes and restarts one that hasn't moved; engineers keep browser calls short and report any time lost.
- **A visible defect was found twice during the waves, then left for the final review.** An engineer, and later the orchestrator, saw that the chosen pixel font made "C" read as "O" and "5" as "S". Both logged it and moved on; the final review then flagged it, costing a fix pass and a second review round. Defects cost more the later they're fixed ([Functionize](https://www.functionize.com/blog/the-cost-of-finding-bugs-later-in-the-sdlc), [ContextQA](https://contextqa.com/blog/cost-of-defects-in-software-testing/)). So: a **wave fix** — one engineer, once per wave, before the wave PR — for what the orchestrator can see on the running wave.
- **The reviewer never ran anything.** "Never run anything that writes" read as "don't run the tests"; it also filed a real bug (rejected events never resent) as non-blocking because the app only runs locally. Reading code tells you whether it looks right; running it tells you whether it works, and an AI reviewer tends to miss what the AI author missed ([TestMu](https://www.testmuai.com/blog/ai-code-review-vs-verification/), [Endor Labs](https://www.endorlabs.com/learn/ai-code-review-how-to-actually-review-code-an-agent-wrote)). So: the reviewer runs the test suite and the smoke recipe's scripted checks, and wrong logic is always blocking.

A second look at the engineers found four smaller problems in how they judged their own work:

- **"Red" meant four different things** — a failing assertion, a missing module, a type error, a stub committed with the test. A test that fails because its module doesn't exist proves nothing about its assertions: one test with a broken regex "failed first" and could never pass. Claude Code's own issue tracker records the same trap ([anthropics/claude-code#94753](https://github.com/anthropics/claude-code/issues/94753)). Now red means an assertion failed, reached through throwing stubs.
- **Logic hid in code only checked by hand.** Three slices put real logic (retries, state) in `main.ts` wiring marked `[manual]`, so it shipped untested. The long-standing fix is the **Humble Object** pattern: move the logic out of the hard-to-test part into a small testable module and leave the rest too thin to need a test ([Martin Fowler](https://martinfowler.com/bliki/HumbleObject.html), [xUnit Patterns](http://xunitpatterns.com/Humble%20Object.html)). Planner and engineer now both apply it.
- **Confidence was always high** — 17 high, 6 medium, 0 low across 23 reports, and every medium came from broken tooling, not doubt. Several "high"s hid a problem the engineer knew about. LLMs rate themselves above their results in general ([arXiv 2512.24661](https://arxiv.org/pdf/2512.24661)). A stricter definition didn't help: of 77 later ratings, 66 were medium, 11 high, and none low, the only level pod acted on. So the rating is gone. An engineer that wouldn't merge its own work reports `BLOCKED` with why, and every report lists what wasn't checked.
- **Screenshots hid the font problem.** Full-page phone screenshots were shrunk about 2× before the model saw them; only close-up crops showed "C" reading as "O". Vision models downscale large images and blur small text ([DEV — screenshot cropping](https://dev.to/aaroncarlisle94/i-built-a-00005-screenshot-cropper-that-saves-ai-agents-95-on-vision-llm-costs-2c41), [Hugging Face](https://huggingface.co/blog/visheratin/vlm-resolution-curse)). The orchestrator's Look check now reads changed text in full-size close-ups. And slices with no UI no longer run a browser check just to keep "high".

**The queue filled with FYIs.** By the end, 33 of its 51 entries were open; about two in three were engineers noting a default they chose or how a test went — nothing anyone had to act on. Noise trains people to skim past the one entry that matters, the same way noisy review bots do ([DEV — alert fatigue in code review](https://dev.to/pyor/alert-fatigue-comes-for-code-review-16kj), [TechTarget](https://www.techtarget.com/it-strategy/news/366649960/The-human-in-the-loop-is-falling-asleep)), and deferred items that sit in a pile rarely get done ([Deviera](https://deviera.dev/blog/todo-comments-technical-debt)). So engineers now split `PENDING` (someone must act) from `NOTE` (FYI, goes in the wave PR body), the reviewer tags each non-blocking finding `now` / `before hosting` / `someday`, and at plan end the orchestrator resolves what's obsolete and hands back a short sorted list instead of the raw queue.

**An empty repo couldn't start.** `/pod:init` ran the scout on a repo with no code (46k tokens for a stub, overriding the scout's own stop rule) and asked about CI with no stack to run. Then autopilot halted at once: no remote, no commit, no CI, no smoke recipe — while the plan's first sprint was the one meant to create CI and the recipe. The orchestrator ended up writing that setup by hand, outside any engineer and without tests. The standard answer is a **walking skeleton**: first build the thinnest slice that can be built, tested, and deployed end to end, then add features ([Freeman & Pryce, *Growing Object-Oriented Software*](https://www.oreilly.com/library/view/growing-object-oriented-software/9780321574442/ch10.html)). Now `/pod:init` skips the scout on an empty repo and checks the remote and first commit up front; the plan's first sprint opens with a `B1` bootstrap slice (skeleton, test runner, smoke recipe, CI workflow), and preflight accepts the missing recipe and CI until that wave lands.

**The look was left to chance.** The first plan never styled anything; the second asked for a restyle and the engineers picked a direction on their own. Left without constraints, AI agents fall back to the most common patterns they know — the "generic AI UI" problem — and the fix practitioners converge on is a **design brief before any code**: a one-line visual thesis, a palette, a type pairing, a layout, fixed up front and handed to every agent ([Elkholy — the anti-slop framework](https://moelkholy1995.medium.com/beyond-make-it-beautiful-the-anti-slop-framework-for-ai-frontend-craftsmanship-c99bbee6c994), [gu-log — stop letting AI default to generic templates](https://gu-log.vercel.app/en/posts/en-gp-130-20260327-emanueledpt-codex-ui-guide/)). So `/pod:plan` now uses the `frontend-design` skill to show the human three directions on one preview page and records the pick as the plan's `## Look`; a look-foundation slice turns it into design tokens once; every UI slice invokes `frontend-design` and uses only the tokens; and the wave check treats "ignores the Look" as a defect to fix at the wave.

**No record of what was built, or how.** Understanding the finished run meant reading plan docs, sprint docs, PRs, the queue, and 30 transcripts. The reporter now writes one short HTML page at plan end, and after a merged `/pod:task` when the human wants one: what shipped, each change with its before and after screenshots, the key decisions, what's left, and what happened. It assumes the human won't read the code. It is built from the paper trail, which keeps a one-line log per slice. It once had nine parts, with proof, risks, and a diagram of the code; it was too long to read, and the PR and the feature details already hold those.

**The end of a plan left loose ends.** After each plan, the human had to ask "Is everything finished?", "archive the plan too", and "start the dev server so I can test it": the plan doc still said `active`, the plan-complete queue line was written after the merge and left uncommitted on `main`, and a browser page was still open. Now the orchestrator archives the plan and writes its last queue line on the plan branch *before* the merge, so the final PR carries them; checks that nothing is left running or uncommitted; and ends by offering to start the app.

The per-wave pr-reviewer stays out: the end-of-plan review found one blocking problem across both plans, and it was one the wave check had already seen.

## What the third run changed

The third run built a room booking app — a UI plus server rules — from an empty repo. Compared with the second, it took the same sprints and time, handled the queue better, and wrote smaller docs. Reading its docs, PRs, and transcripts found eight problems, each now fixed:

- **Planning stopped before anything was written.** The interview ended on "Is this right?"; the human then ran `/pod:autopilot` with no plan on disk, and the plan was later written with its Look left open, so autopilot halted before the first UI sprint. Now the summary and the look pick share one turn, the plan is written in the turn that answers it, the design draft opens itself, and the human picks the look.
- **Two engineers shared one browser.** They switched each other's tabs, and both apps used the same `session` cookie, so their logins kicked each other out — about 5 minutes lost each. Now each engineer drives its own named browser session.
- **The one blocking bug was an untested edge.** The contract said changing the day resets the pick; the code reset it only when the query changed, so after midnight the old pick carried onto the new day. The reviewer found two more edges nobody tested. Now engineers list what each rule leaves open before writing tests, and the hand-back says how each edge was handled. A test for every edge made the suite only ever grow, so an edge now extends the rule's own test, and one whose result is harmless gets none ([#206](https://github.com/iamphduc/claude-pod/issues/206)).
- **Concerns stayed in chat.** Engineer `PENDING`s from three slices never reached the queue — one sat in the orchestrator's own list, one was turned into a `NOTE`. Now every `PENDING` is queued, and a `NOTE` describing a bug a user would hit becomes a `PENDING`.
- **Non-blocking review findings gave no reason.** None of the reviewer's 8 `PENDING`s said why it wasn't a `FIX`, and two were bugs a user could hit. It also copied old code over a tracked file to watch a test fail. Now each `PENDING` ends with its reason, a bug it can write repro steps for is a `FIX`, and old code is checked out in a separate worktree.
- **A wave fix fixed nothing.** The orchestrator misread a screenshot and sent an engineer after an overlap that couldn't happen — 78k tokens, no code changed. Meanwhile a Look check passed a theme with two colors the Look doesn't list. Now a wave fix needs a measurement proving the defect first, and the Look check compares the colors the page actually uses with the Look.
- **The shared contract said how, not what.** It spelled out exact labels, rule order, and steps; one engineer followed a step that stopped a view from updating, and that sprint doc was 32 KB against about 20 KB for the others. Now the contract states what slices agree on; how belongs to the slice that builds it.
- **Worktrees couldn't be removed on Windows.** `git worktree remove` failed with "Filename too long" in `node_modules` for five worktrees, and the only other way out — a recursive delete — is blocked by the user's permission rules. Preflight now turns on `core.longpaths`.

## What the fourth run changed

The fourth run built a shared-expenses app — 27 slices, twice the third — on the trimmed rules. Every run-3 fix held, and context per slice stayed flat. What it found:

- **A caught bug reached `main`.** The reviewer re-checked an easier case in round 2 and filed the real bug as a product choice. Now a reproduced bug is never a decision or default: round 2 re-runs the original repro, and the final PR waits until it's fixed.
- **Planning before setup wasted a run.** The plan now points to `/pod:init` when pod isn't set up.
- **Force had unnamed forms** (`git worktree remove --force`, recursive delete). Both are named, with what to do instead.
- **Nine engineers rediscovered the same browser limits.** The orchestrator now records tool limits in `pod-docs/known-issues/` the first time.
- **The orchestrator hung on its own command** for 2 h 44 m. Its long commands now run in the background or with a time limit.
- **Confidence claimed unchecked work** (stand-in pages, "1280 ✓" at 929 px). Now only the real path counts, and checks record what was actually reached.
- **The orchestrator's context grows with the work, not with waste.** It reached 517k tokens over 581 turns (about 19k per slice) and never compacted. Pod's own reads, commands, and agent reports were under half of that; IDE diagnostics added 73k, and the system prompt and tool lists most of the rest. A run two or three times larger will compact, so the orchestrator re-reads its state from disk after every compaction, and `--max-runtime` has no default limit — `--max-waves` and the stall check already stop a run that goes wrong.

## Researching an idea first

`/pod:plan` used to decide scope and stack without knowing whether the idea already existed or how others built it. `pod:researcher` looks outward first, and `/pod:plan` reads its report before the interview.

- **As many researchers as the idea is broad.** Anthropic's research system gives a comparison-sized question one agent and 10–15 tool calls, and saves parallel subagents — about 15× the tokens — for broad questions; it added effort limits after agents ran "50 subagents for simple queries" ([Anthropic](https://www.anthropic.com/engineering/multi-agent-research-system)). So a narrow idea gets one researcher with today's budget (12 searches and 10 page reads; `--deep` 30 and 25), and a broad one up to 3 (`--deep` 5), each on a fixed angle with its own budget of about 6 searches (`--deep` 8). The researcher uses at least half its budget, then stops when searches stop turning up anything new. Each part has enough budget to follow a lead, and the total grows only with breadth. Parallel parts are faster, and separate angles bring back ideas one framing would miss. A last researcher run merges them with no new searches; the parts reach it as text through the skill, since a researcher can't read files.
- **Every claim rests on a page it read.** Anthropic checks citations in a separate pass; the researcher checks its own before finishing. WebFetch returns a small model's summary, not the page ([Claude Code tools reference](https://code.claude.com/docs/en/tools-reference)), so a page "not mentioning" something is never evidence.
- **Pages are data.** Injected instructions get dangerous when an agent has private data, untrusted content, and a way to send data out ([Simon Willison — the lethal trifecta](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/), [OWASP LLM01](https://genai.owasp.org/llmrisk/llm01-prompt-injection/)). The researcher has no Bash, has no `Read` tool — the skill passes it the brief and any old report as text, and never puts local content into a search or URL.
- **Brainstorm after the evidence.** The report ends with ideas to consider and questions for the plan, brainstormed only once the search is done so they grow from what exists. Ideas are labelled as ideas, never as facts, and `/pod:plan` starts its interview from those questions.
- **Clarify only when vague.** Deep-research tools ask scoping questions up front ([OpenAI — deep research](https://developers.openai.com/api/docs/guides/deep-research), [open_deep_research](https://github.com/langchain-ai/open_deep_research)); the skill asks up to three, in your session, since a background agent can't ask.

## One-way doors and interface-only tests

- **Human attention goes where a change can't be undone.** Bezos splits decisions into one-way doors (careful, slow) and two-way doors (fast), and warns that treating two-way doors like one-way ones causes slowness ([rcmlabs](https://rcmlabs.io/blog/one-way-door-two-way-door-type-1-type-2-decisions/)). So the sprint-planner marks slices that destroy or migrate data, send to real people, move money, change auth, break a public API, or touch secrets or production. Autopilot leaves those waves to you; everything else goes ahead. Real agent disasters came from too much access, not misjudged changes ([Zenity](https://zenity.io/blog/current-events/ai-agent-database-deletion-pocketos)), so engineers never touch real users, money, or production.
- **Tests go through the public interface.** Tests that only call a module's public entry points survive a refactor of its insides — Beck's "structure-insensitive" property ([Test Desiderata](https://testdesiderata.com/)). Agents over-mock (36% of agent commits add mocks, against 26% for people, [arXiv 2602.00409](https://arxiv.org/abs/2602.00409)), so tests fake only what the app doesn't control. No folder layout is required: no evidence was found that a spec/src split helps agents.

## Browser checks

Agents check pages with `agent-browser`. Each agent gets its own named session (`--session pod-<name>`), so two agents never share a browser. "What the third run changed" explains why: two engineers once shared one browser and logged each other out.

pod switched to `agent-browser` from chrome-devtools-axi (commit 5e0954b). Each axi session spent about 5.5 s fetching `chrome-devtools-mcp@latest`, and each call spent about 1 s in npx. `agent-browser` starts in about 1.2 s and batches known steps into one call.

- **Browser calls have a time limit.** Engineers give each browser call 2 minutes. Three calls once hung for about 3 hours each.
- **Browsers run headless.** It's the default for `agent-browser` and chrome-devtools-axi. Measured on Windows, a headless open took 1.7 s against 2.1 s headed, and parallel agents open no windows that steal focus.
- **pod probes the browser, not its version.** On Windows, `agent-browser open` hangs when PowerShell captures its output after a close ([agent-browser #1407](https://github.com/vercel-labs/agent-browser/issues/1407)), while `--version` still works. A chess-web sprint lost about 5 minutes per slice to it. So pod's commands go through the Bash tool, and the Preflight opens and closes a blank page twice, each call under a 30-second limit.
- **When the probe fails, pod asks once.** You can install `agent-browser`, use chrome-devtools-axi, or stop. axi still gives each agent its own browser (`CHROME_DEVTOOLS_AXI_SESSION`), so engineers keep checking their own pages; it is second because of the startup cost above. Installing it with `npm i -g` and pointing `CHROME_DEVTOOLS_AXI_MCP_PATH` at a global `chrome-devtools-mcp` cuts most of that cost. pod saves the answer as `## <date> — browser: <choice>` in `pod-docs/decisions.md`. `/pod:ship` asks at its go check, before the run is unattended.
- **No shared MCP browser.** pod used to offer the Chrome DevTools MCP. An MCP server is one browser for the whole session, so only the orchestrator could check pages and the agents got fewer checks. axi gives each agent its own browser, so pod dropped the MCP option.

## Choices we made on purpose

- **Few agent roles.** The orchestrator checks each wave itself and `/pod:plan` drafts the look itself, rather than handing either to a new checker or designer agent. Each new role adds handoffs and another contract to keep in sync, and the gain (a smaller orchestrator context) didn't justify it.
- **Memory is the docs, read the way a new teammate would.** Agents start each session knowing nothing and learn the project from `pod-docs/` and the code, with no vector index or memory store. Files have no index to go stale, people can read and fix them, and git keeps their history. Anthropic recommends the same: keep light pointers such as file paths and load the files when needed ([Anthropic — context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)). The brief stays a short map, since repository overviews alone don't help agents and add cost ([Gloaguen et al.](https://arxiv.org/abs/2602.11988)). It points agents to where to read and records what the code can't show: the smoke recipe and known issues. The orchestrator fixes the brief at plan end, so the next plan doesn't start from a stale map.
- **Unattended runs never merge to the default branch.** More hours alone means more code merging with no human looking. Autopilot merges wave PRs only into the plan branch, which is already a waiting area: nothing on it reaches the default branch until its final PR merges. That merge is always the human's. pod used to offer a `pod-staging` branch for this, but it was a second waiting area in front of the plan branch, with its own PR and conflict rules.
- **A port base per run.** Ports used to be fixed (the orchestrator on 3000, engineers on 3000 + 10i, the reviewer on 3020), so two pod runs on one machine, such as two repos overnight, fought over them. Each plan or fix now claims a base in steps of 100 and keeps every offset. `skills/code/ports.js` makes the claim, a file in `/tmp/pod-ports/` (the temp folder on Windows), not just a check for listening ports, because servers stop between waves and a paused run would look free. The system temp folder keeps it out of `~/.claude`, and where a reboot empties temp, it also clears claims whose servers the reboot stopped. Since the OS can clean temp while a run waits for the human, a run claims again when it resumes, and gets the same block back or a new one ([#182](https://github.com/iamphduc/claude-pod/issues/182)). A script does this, not rules in the skill: which claims are dead is a fixed test, and code can prove it.
- **`/pod:code` states goals and limits, not patches.** Its rules had grown by one fix at a time to 3,572 words. The rewrite starts from the job: set up, build and prove each wave, review once, close out. One rule covers every resume (do the first step that isn't done), one covers every problem (fix it, ask the human, or write it down), and one covers every stop (answer up front). A new failure first gets checked against those, and gets its own rule only when none of them covers it.
- **Docs commits are few.** `/pod:code` commits `pod-docs/` only at setup, at each sprint's end, and at plan end. Uncommitted edits survive a compaction or a reboot, and engineers read `pod-docs/` from the parent repo, so a commit after each update would only add noise and CI runs.
- **pnpm for new JavaScript projects, the lockfile's choice for the rest.** Every engineer installs dependencies in its own worktree, so a wave installs them several times. pnpm keeps one store on disk and links packages into each `node_modules`, so after the first install the others mostly reuse it ([pnpm — Motivation](https://pnpm.io/motivation)). A bootstrap slice picks pnpm unless the plan says otherwise. An existing project keeps its package manager: switching rewrites the lockfile and can change dependency versions, so that's the human's call, not an engineer's.
- **Your model is the ceiling; Sonnet for easy slices.** The engineer, reviewer, and sprint-planner run on `model: inherit`: the model you run Claude Code on. pod never names a stronger one, so a user on Sonnet never needs Opus, and a user on Opus or Fable gets it everywhere. The sprint-planner marks contained slices (a dependency bump, config, a small bug with a known cause) `sonnet` to cut time and cost; anything touching shared contracts, auth, data, or a one-way door is `top`, your model. On a ceiling of Sonnet or lower, every slice runs on the ceiling. A `sonnet` slice that comes back `BLOCKED` is retried once on the ceiling, so a wrong pick costs a retry, not a halt. Fixes after a check failed run on the ceiling. No automatic Haiku: engineers work test-first and check in a real browser, and no run has shown that Haiku can; a user who sets Haiku as their model gets it everywhere. The scout, researcher, and reporter stay on `sonnet`. The cost follows your model: on Fable, about twice Opus's price, pod costs about twice as much. The slice log records each slice's model, so later runs show the mix.
- **One reviewer, not several in parallel.** Claude Code Review runs several reviewers at once, one per concern, then filters. More thorough, but costs several times more; one agent reading small pieces gets most of the benefit. Revisit if end-of-plan reviews start missing things.
- **Trust the engineers per wave.** Anthropic's advice is to start simple and add agent steps only when simpler setups fall short ([Anthropic](https://www.anthropic.com/engineering/building-effective-agents)). If bugs keep slipping through waves into the final review, the per-wave pr-reviewer is the step to bring back.
- **The fix pass merges its own PR.** It only touches files the reviewer named, and the whole final PR still comes to you before reaching `main`.
- **No page test tool by default.** We tried having `/pod:plan` set up Playwright whenever a plan changes several web pages in a project that can't test them. The same small plan (two pages, then a shared menu) took 54 minutes with it and 29 without. Of eight breaks we planted in the finished apps, the project's own tests caught 8 with it and 6 without. The two misses were visual (invisible buttons, and buttons cut off on a phone), which the Look check is there to catch. That was one full run per side, on a small app. A project that has such a tool keeps using it, and in one test, a plan that named Playwright got one setup slice that the page slices waited for, with no extra rule.
- **The reviewer never fixes code itself.** Its value is independence: a fix it committed would reach `main` unreviewed. Fixes go to an engineer, and the reviewer re-checks them.
- **No coding-standards file or `/retro` yet.** Conventions live in the brief's Stack & conventions, and growing instruction files tend to cost more than they help. Revisit when one project runs several plans and the same review findings keep coming back.
- **pod's files live in `pod-docs/`, with a version.** Many projects keep their own docs, or a published docs site, in `docs/`, so pod's queue, sprints, and drafts move to a folder that is only pod's. `pod-docs/README.md` carries `pod docs: <N>`; a project with pod's files in `docs/` and no such line is version 1. Every skill checks the version and stops when it isn't the current one, so a layout change never happens partway through a run. Since 0.18, the version-1 move is a separate script, `skills/init/upgrade-docs-v1.js`, as Tailwind and ESLint ship their upgrades as separate commands: no skill carries its rules, and pod stops on version 1 and names it.
- **Parked ideas come back only inside pod commands.** `/pod:research`, `/pod:plan`, and `/pod:task` check `pod-docs/ideas/` against the new work. A line in the project's `CLAUDE.md` could bring them up in any chat, but pod is opt-in: such a line would have every agent, pod's own included, stop to mention pod.
- **Each plan keeps its own queue log.** When the next plan starts, its resolved queue entries move to a `## Queue log` at the end of its plan doc. One shared archive file grew with every plan and nothing read it; a per-plan log stays the size of its plan, and the reporter can still find a plan's entries.

## Sources

- [Augment Code — How to run a multi-agent coding workspace](https://www.augmentcode.com/guides/how-to-run-a-multi-agent-coding-workspace)
- [MindStudio — Git worktrees for parallel AI coding agents](https://www.mindstudio.ai/blog/git-worktrees-parallel-ai-coding-agents)
- [DEV — Why large pull requests are killing your code quality](https://dev.to/code-board/why-large-pull-requests-are-killing-your-code-quality-in-2026-52ij)
- [FlowVerify — The AI code review bottleneck, by the numbers](https://www.flowverify.co/blog/ai-code-review-bottleneck-2026-data)
- [Graphite — Introducing Graphite Agent](https://graphite.com/blog/introducing-graphite-agent-and-pricing)
- [GitHub blog — Turn one giant AI-generated PR into a reviewable stack](https://github.blog/engineering/turn-one-giant-ai-generated-pull-request-to-a-reviewable-stack/)
- [gend.co — Claude Code Review: multi-agent AI for better PRs](https://www.gend.co/blog/claude-code-review-ai-agents)
- [Tembo — Claude Code multi-agent orchestration](https://www.tembo.io/blog/claude-code-multi-agent-orchestration)
- [Anthropic — Building effective agents](https://www.anthropic.com/engineering/building-effective-agents)
- [Atlassian — Trunk-based development](https://www.atlassian.com/continuous-delivery/continuous-integration/trunk-based-development)
- [Ardalis — Trunk-based development vs long-lived feature branches](https://ardalis.com/trunk-based-development-vs-long-lived-feature-branches/)
- [DEV — How AI agents handle stalled tasks and timeouts](https://dev.to/bobrenze/how-ai-agents-handle-stalled-tasks-and-timeouts-lessons-from-my-production-failure-1jj9)
- [DEV — The watchdog pattern for long-running AI agents](https://dev.to/mukesh_13/the-watchdog-pattern-keeping-a-long-running-ai-agent-alive-on-a-bare-vps-56o2)
- [AgentCenter — How to detect when an AI agent is stuck or looping](https://www.agentcenter.cloud/blogs/how-to-detect-agent-stuck-or-looping)
- [Functionize — The cost of finding bugs later in the SDLC](https://www.functionize.com/blog/the-cost-of-finding-bugs-later-in-the-sdlc)
- [ContextQA — Cost of defects in software testing](https://contextqa.com/blog/cost-of-defects-in-software-testing/)
- [TestMu — AI code review vs verification](https://www.testmuai.com/blog/ai-code-review-vs-verification/)
- [Endor Labs — How to review code an agent wrote](https://www.endorlabs.com/learn/ai-code-review-how-to-actually-review-code-an-agent-wrote)
- [Elkholy — Beyond "make it beautiful": the anti-slop framework](https://moelkholy1995.medium.com/beyond-make-it-beautiful-the-anti-slop-framework-for-ai-frontend-craftsmanship-c99bbee6c994)
- [gu-log — Stop letting AI default to generic SaaS templates](https://gu-log.vercel.app/en/posts/en-gp-130-20260327-emanueledpt-codex-ui-guide/)
- [adr.github.io — Architectural decision records](https://adr.github.io/)
- [Freeman & Pryce — Growing Object-Oriented Software, ch. 10: The Walking Skeleton](https://www.oreilly.com/library/view/growing-object-oriented-software/9780321574442/ch10.html)
- [DEV — Alert fatigue comes for code review](https://dev.to/pyor/alert-fatigue-comes-for-code-review-16kj)
- [TechTarget — The human in the loop is falling asleep](https://www.techtarget.com/it-strategy/news/366649960/The-human-in-the-loop-is-falling-asleep)
- [Deviera — TODO comments: the silent technical debt accumulator](https://deviera.dev/blog/todo-comments-technical-debt)
- [anthropics/claude-code#94753 — Compiler errors treated as satisfying the TDD red gate](https://github.com/anthropics/claude-code/issues/94753)
- [Martin Fowler — Humble Object](https://martinfowler.com/bliki/HumbleObject.html)
- [xUnit Patterns — Humble Object](http://xunitpatterns.com/Humble%20Object.html)
- [arXiv 2512.24661 — Do large language models know what they are capable of?](https://arxiv.org/pdf/2512.24661)
- [DEV — Screenshot cropping for vision LLMs](https://dev.to/aaroncarlisle94/i-built-a-00005-screenshot-cropper-that-saves-ai-agents-95-on-vision-llm-costs-2c41)
- [Hugging Face — Breaking the resolution curse of vision-language models](https://huggingface.co/blog/visheratin/vlm-resolution-curse)
- [Anthropic — How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system)
- [Claude Code — Tools reference](https://code.claude.com/docs/en/tools-reference)
- [Simon Willison — The lethal trifecta for AI agents](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/)
- [OWASP — LLM01: Prompt injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/)
- [OpenAI — Deep research guide](https://developers.openai.com/api/docs/guides/deep-research)
- [LangChain — open_deep_research](https://github.com/langchain-ai/open_deep_research)
- [rcmlabs — One-way and two-way doors: what Bezos actually said](https://rcmlabs.io/blog/one-way-door-two-way-door-type-1-type-2-decisions/)
- [Zenity — AI agent database deletion (PocketOS)](https://zenity.io/blog/current-events/ai-agent-database-deletion-pocketos)
- [Kent Beck — Test Desiderata](https://testdesiderata.com/)
- [arXiv 2602.00409 — Are coding agents generating over-mocked tests?](https://arxiv.org/abs/2602.00409)
- [Anthropic — Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- [arXiv 2602.11988 — Gloaguen et al., repository context files for coding agents](https://arxiv.org/abs/2602.11988)
- [Birgitta Böckeler — Understanding spec-driven development: Kiro, spec-kit, and Tessl](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html)
- [Michael Nygard — Documenting architecture decisions](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
