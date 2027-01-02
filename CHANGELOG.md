# Changelog

Newest first. The `pod` and `pod-flow` plugins share this file. Each heading names the plugin versions it releases, and each merge to `main` that changes what a plugin ships is a release.

## pod 0.35.0 — 2027-01-02

- **`/pod:task` stops patching a fix that doesn't work.** When the second review finds several new bugs in code that the first fix pass added, pod first judges that approach. If it isn't sound, the second fix pass takes the code out or replaces it. When that drops something your task asked for, pod asks you first. Before, each bug got its own patch: in one PR, a file that the first fix had added got four bugs in round 2 and two more in round 3, and the review passed only once that code was gone ([#232](https://github.com/iamphduc/claude-pod/issues/232)).

## pod 0.34.0 — 2027-01-02

- **The final plan PR of `/pod:code` and `/pod:autopilot` is a draft until the plan is closed out.** pod then marks it ready and waits for CI once, so the hand-back says whether CI passed, not `pending`. Before, CI ran again on each fix and on the docs commit at the end. A PR whose review still fails stays a draft. Wave PRs are unchanged ([#229](https://github.com/iamphduc/claude-pod/issues/229)).
- **pod fixes a failed CI on the final PR itself.** The PR goes back to draft, an engineer gets the failed checks, and the reviewer checks the fix. This counts toward the limit of two fix passes. When both are used, the PR stays a draft, the queue says `review still failing`, and the hand-back names the failed checks.
- **A plan's end never waits for a CI run that can't start.** When the final PR has a conflict, or no check runs, pod hands back and says why.
- **pod doesn't wait for CI on a `Review fixes` PR.** The final PR's CI covers the same code.
- **Slow tests run again after a fix pass,** before the plan is closed out. Before, end-to-end tests could be skipped after a fix.

## pod 0.33.0 — 2027-01-01

- **`/pod:task` waits for CI only when the work is done.** Each hand-back that can be a "yes" waits for one CI run, on the last commit. pod works on a draft PR, tests on your machine, and marks the PR ready at the end. Before, each hand-back waited for a commit that changed only the queue: 17.5 minutes in one run. If CI fails or you ask for changes, the PR goes back to draft first. A PR that needs your answer, or whose review still fails, comes back as a draft with no CI wait ([#229](https://github.com/iamphduc/claude-pod/issues/229)).
- **All tests run on the final code.** Before the PR is ready, pod runs each test that hasn't run since the last change, slow ones too, and names those it couldn't run. Before, end-to-end tests could be skipped after a fix.
- **CI that skipped every check is not a pass.** When no check ran on the last commit, pod says why. A job that your workflow always skips on a PR doesn't hold up the merge.
- **To save the CI runs, your workflow must skip drafts:** see [`docs/commands.md`](docs/commands.md#run-ci-once-per-pr) for the lines to add. Without them pod still works, and CI runs on each push as before. A workflow that pod adds from now on has them.

## pod 0.32.0 — 2027-01-01

- **Agents fix small bugs that users see, too.** Before, pod asked you about every bug whose fix changes what users see, even an obvious one such as text cut off on a phone. Now an engineer fixes it in the same PR, in its own commit, when the cause is known and the fix is a few lines, easy to undo, and can't lose data, weaken security, or change what people pay or are sent. The hand-back names every extra fix, whoever found it, in the server, the page, or a test, so you can object before you merge. Risky and big problems still come to you. This applies to `/pod:task`, `/pod:code`, and `/pod:autopilot`. The cost: a PR can hold a small visible fix that you didn't ask for.
- **A big or risky bug that is older than the PR doesn't hold up the merge.** The reviewer sends it to you, never straight to an engineer. `/pod:task` lists it, and a fix you agree to becomes a text to paste for its own task.
- **Two engineers who fix the same bug in one wave no longer stop the run.** When only those extra fixes conflict, `/pod:code` keeps one and goes on.

## pod 0.31.0 — 2026-12-31

- **`/pod:task` settles everything before you merge.** After a merge, pod asked you to accept choices that were in the PR you had just merged, and your answer became an uncommitted edit in your repo. Now your merge accepts the PR's small choices: the hand-back names each one next to the merge verdict, and the PR already records it. A risky or big choice is asked before the merge, and the PR isn't ready until you answer. An earlier task's entry still needs your words: a merge never accepts it ([#225](https://github.com/iamphduc/claude-pod/issues/225)).
- **After the merge, `/pod:task` cleans up and stops.** It doesn't edit the queue, and it starts no follow-up in the old session. You get a short text for each one, to paste into a new session when you want.

## pod 0.30.0 — 2026-12-31

- **A merged task can get a report.** After you merge a `/pod:task` that you asked to change, or that needed a second fix pass, pod offers one. Say yes, and the reporter writes `pod-docs/reports/task-<slug>.html` in the background, with before and after screenshots, each review round, what you asked for and picked, and the commits no reviewer checked. You can ask for one on any task. Before, that story was spread over the PR, its comments, and the chat, and the screenshots were lost with the session. A task without a report takes no longer than before ([#180](https://github.com/iamphduc/claude-pod/issues/180)).
- **Every report is much shorter, a plan's too.** The page now has the goal and four parts: **What shipped**, each change with its before and after screenshots, **Key decisions**, **What's left**, and **What happened**. Under the title are the PR, the review result, the date, the wall time, and the agents' tokens (their context size, not billed tokens). Gone are the number tiles, the features, proof, and risks tables, the code diagram, and the table of contents. The PR has the proof and risks, and the feature details how the code works. This applies to `/pod:code`, `/pod:autopilot`, and `/pod:task`.
- **The report tells you what to decide, not what code to read.** **What's left** takes in **Look here first**. It lists at most five problems and choices in plain words, with no file names or commits, each with what pod recommends: fix now, later, accept, or let pod check it. Reply `ok` in the chat to follow them all, or name the ones you want. When nothing is left, it says so.
- **The queue keeps your answer when you accept an entry.** `/pod:task` now writes your words after the resolution. Before, it wrote only `accepted`, so a later review couldn't see that you had decided and blocked the PR.

## pod 0.29.0 — 2026-12-31

- **Agents fix small, safe problems themselves.** When an engineer runs into a problem with a known cause and a fix of a few lines that changes nothing a user sees or can lose, such as a flaky test with a missing wait, it fixes it in the same PR, in its own commit. The reviewer sends one it finds in its first review back to an engineer. Risky, big, or unclear problems still come to you. Before, pod asked you about each one, and you had to start another run for a fix of a few lines. The cost: a PR whose only finding is a small one now gets a fix pass and a re-check ([#223](https://github.com/iamphduc/claude-pod/issues/223)).

## pod 0.28.1 — 2026-12-31

- **`/pod:task` checks CI before it says that you can merge.** The merge verdict now counts the PR's CI on its last commit, so a failing or unfinished check shows in the answer. Before, nothing told pod to look: in a test with a failing Windows check, it answered "Confident to merge? Yes" ([#189](https://github.com/iamphduc/claude-pod/issues/189)).

## pod 0.28.0 — 2026-12-30

- **A failing review gets a second fix pass.** In test runs, the reviewer often found, after the first fix pass, a small new bug that the fix itself had added, and the PR came back to you as `Review still failing`. Now `/pod:code`, `/pod:autopilot`, and `/pod:task` fix it once more and check again. After the second pass the PR comes back to you whatever the verdict, so it can't loop. A review that passes sooner costs no extra time.
- **What blocks a merge is unchanged.** A bug the reviewer can reproduce still blocks.

## pod 0.27.2 — 2026-12-30

- **A rule inside a parked idea can apply to new work now.** When an idea holds a rule for all work of a kind, such as "every page has its own loading placeholder", `/pod:idea` asks whether new work must follow it from now on. Yes → the rule goes to `pod-docs/decisions.md`, which plans and sprints already follow, and the idea keeps only the work on what already exists. Before, the rule waited with the idea, so a plan about something else could add pages that broke it. Rules in ideas you already parked don't move by themselves ([#186](https://github.com/iamphduc/claude-pod/issues/186)).

## pod 0.27.1 — 2026-12-29

- **A PR's What changed section is a Before and After table.** Each row is one change, with what was wrong or missing and what happens now, in plain words for someone who hasn't seen the code or the plan. Changes that person wouldn't see, such as a test, and finer details go only in the Review guide. Before, the bullets listed every detail and seldom said what was wrong, so you had to know the project to follow them ([#175](https://github.com/iamphduc/claude-pod/issues/175)).

## pod 0.27.0 — 2026-12-29

- **`/pod:code` is redesigned from its purpose, and a third shorter.** Its rules had grown one fix at a time. Now one rule covers every resume (do the first step that isn't done), one covers every problem (fix it, ask you, or write it down for the next agent), and one covers every stop (whether to merge, what it does, what's next). It works to a fast, proven goal, like the engineer and the reviewer.
- **A plan's end resumes where it stopped.** Before, a run that stopped between the final review and the hand-back could skip the steps that were left.
- **A script claims the ports,** `skills/code/ports.js`, for `/pod:code` and `/pod:task`. It has tests, and two runs that start together never get the same block.
- **The known-issues index has one line format,** the same one that pod's split script writes.
- **Shared costs have fewer rules.** pod still removes or fixes a cause that costs several agents time. It no longer limits this to one fix per wave, and one still open at plan end is listed with the other work to do next.
- **pod no longer reminds you about an old `pod-docs/known-issues.md`,** or moves its entries one at a time. It still reads the file, and the command that splits it is in `pod-docs/README.md` of new projects: `node <pod>/skills/init/migrate-known-issues.js`.

## pod 0.26.26 — 2026-12-26

- **Wrong PR text no longer costs a fix pass.** When only the PR's description is wrong, such as a false test count or a commit missing from the review guide, the reviewer reports it as `BODY` and can still pass the PR. `/pod:task` and `/pod:code` correct the text themselves. Before, it blocked the merge and started an engineer and a second review: in 42 real reviews that ended in `fix`, about 8 had nothing else to fix. Nobody re-checks the corrected text.
- **The reviewer works to a fast, proven goal, like the engineer.** It doesn't repeat a check that already gave the answer, reads the diff while a long command runs, and says what it skipped.
- **One rule decides how much a review runs.** A words-only task, or a second review, runs only the tests the change could turn red. Shared code or config, or an unclear reach, still gets the full run.

## pod 0.26.25 — 2026-12-26

- **A `/pod:task` PR brings the files its docs link to.** When a doc it writes, such as a decision, links to a research report or a design draft that isn't in git yet, the engineer commits that file in the same PR. Before, the merged link could open nothing. Drafts that nothing links to stay out ([#195](https://github.com/iamphduc/claude-pod/issues/195)).
- **The reviewer blocks a dead link:** a changed doc that links to a `pod-docs/` file missing from the PR.
- **Your local branch updates after the merge.** Git refuses to pull a file you still have as an untracked copy. `/pod:task` now deletes a copy that is the same as the merged file, and never one that differs: it leaves that and tells you.

## pod 0.26.24 · pod-flow 0.7.2 — 2026-12-26

- **A stopped autopilot run says so in the queue.** When autopilot hits a limit you set, or hands a wave PR back to you, it adds an entry to `pod-docs/handoff-queue.md` with the reason, the PR, and the command that resumes the run. Before, only the chat and a notification said it, so an app that reads pod's files showed nothing to do. Resuming the run resolves the entry ([#212](https://github.com/iamphduc/claude-pod/issues/212)).
- **pod-flow** shows such a stop as `halted`, with the reason and how to resume.

## pod 0.26.23 — 2026-12-26

- **An outdated test no longer stops the run.** When a slice's own change makes an older test out of date, and no slice in the same wave owns that test file, the engineer updates the lines that expect the old behavior and names them in its report. Before, it reported `BLOCKED` and autopilot waited for you, once for one line in each of two tests. A test that fails for any other reason still stops the run.

## pod 0.26.22 — 2026-12-25

- **Tests no longer grow with every edge case.** An edge gets a test only when a user would notice it go wrong, or it could lose data or break security, and it extends an existing test when one fits. What goes wrong decides, not how often: a page that shows something false, or an action that runs twice, always gets one. The engineer and the reviewer share this rule, so the review doesn't ask for the skipped tests back ([#206](https://github.com/iamphduc/claude-pod/issues/206)).
- **The sprint doc says what happens at each edge, not a test for each.** Such as a late answer or a second press while the first runs: the planner writes it once, in the rule, and the engineer tests it from there.
- **Engineers report how many tests they added, changed, and removed,** and name each edge they left without a test, with why.
- **The reviewer points out tests that only repeat another one,** in a single note that never blocks.

## pod 0.26.21 · pod-flow 0.7.1 — 2026-12-24

- **Engineers no longer rate their confidence.** The high, medium, or low rating told you little: of 77 ratings in real runs, 66 were medium, 11 high, and none low, the only level pod acted on. Now an engineer that wouldn't merge its own work reports `BLOCKED` with why. That stops the slice, and a slice built on Sonnet is retried once on your model, as `low` did. For the rest, each hand-back and the slice log show what an engineer didn't check, and a fake page or a faked call doesn't count as checked.
- **The status board has no Confidence column.** Sprint docs that have one still work.
- **pod-flow** shows no rating next to a finished slice.

## pod 0.26.20 — 2026-12-24

- **The engineer works to a clear goal: fast, and proven.** Its rules had grown one fix at a time. Now they start from one idea: a check earns its minutes only when the change could turn it red and nothing has shown the answer yet. In single test runs, a screenshot task took 6.2 minutes instead of 10.4, a wording task 0.9 instead of 2.6, and a small logic task 2.7 instead of 4.1.
- **A `/pod:task` that changes only words skips the full test suite.** For page copy, labels, docs, or comments, the engineer runs typecheck, lint, build, and the tests that load a changed file or name the changed words. A prompt or config still counts as logic and gets the full suite.
- **A test that failed before its code was written counts as proof.** Each test covers one behavior, so its first failure proves it. The engineer takes code out again only for other behavior the task names, and runs only that test.
- **A check that didn't run hasn't passed.** In a test run, a draft of these rules let an engineer push without the full suite, because it had joined the suite to a command that the permission rules refused. Now the checks run once, after the last change, in a command of their own, and one that didn't run means `BLOCKED`.
- **Screenshots and waits:** a set of screenshots is taken in one scripted pass and looked at on one or two sheets. No `sleep` loop watches a log, and heavy test suites run one at a time.
- **Clearer reports:** the defaults an engineer picked reach you as one question, not several. **Not checked** lists only what the task asked for or the change could break.

## pod 0.26.19 — 2026-12-24

- **The full test suite runs once per wave, not once per engineer.** Before, every engineer ran the project's whole suite, often at the start and again before it pushed, and then `/pod:code` and `/pod:autopilot` ran it once more on the merged wave. In one plan, that was 27 full runs by engineers on top of the orchestrator's. Now an engineer runs typecheck, lint, build, and every test that reaches its files, found through imports (the test runner's related mode, or a search for what imports them). The orchestrator runs the full suite on each merged wave, and a test the wave broke goes to the wave fix. A `/pod:task` engineer, and a slice that is a one-way door or touches data, auth, or security, still runs the full suite ([#198](https://github.com/iamphduc/claude-pod/issues/198), part 1).

## pod 0.26.18 — 2026-12-24

- **The plan report is written while the final review runs.** Before, `/pod:code` and `/pod:autopilot` started the reporter only after the review ended, so you waited for the whole report at the end of every plan. Now the reporter starts with the review, with the verdict pending. When the review ends, it gets the verdict, the rounds, and what a fix pass changed, and it updates only those parts. On resume, a report that still says the verdict is pending is written again ([#198](https://github.com/iamphduc/claude-pod/issues/198), part 3).

## pod 0.26.17 — 2026-12-23

- **A cost that hits more than one agent gets an owner.** Before, when something outside an agent's own work cost it time, such as a test that times out only on a busy machine, each agent worked around it, and the next one paid again. In one run, three engineers reran the full suite for the same test, and the known issue only said to run it again. Now an engineer reports any such cost under **Time lost**, however short, with its cause, its minutes, and whether another agent can hit it. Before each dispatch, `/pod:code` and `/pod:autopilot` give each one an outcome: **Fix** (one engineer, as one more slice of the next wave, that changes only the cause), **Remove** (a change to the setup or the dispatch), or **Accept** (a question for you, with the cost per hit). A workaround is not an outcome, and a retry or a longer timeout is never the fix. A cost still open at plan end is listed under **Fix before the next run** ([#200](https://github.com/iamphduc/claude-pod/issues/200)).

## pod 0.26.16 — 2026-12-22

- **An engineer names every `[manual]` case it skips.** Before, only a skip of what the change can't reach had to be named in the report's **Tests first** line, yet any skipped case lowered confidence below high. So an engineer that skipped a case because it only follows another, such as System after Light and Dark, reported medium with no reason. Now each case a `[manual]` check names and the engineer doesn't check appears in **Tests first** with why, whatever the reason.
- **Engineers and reviewers never force a worktree away.** In one task an engineer removed its own scratch worktree with `git worktree remove --force`; the reporter did the same earlier (0.26.8). The engineer's rule named only the parent repo, so it read as not covering scratch worktrees. Now the engineer and the reviewer never use `--force`, `-D`, or a recursive delete on any worktree or repo. A refused remove → they check why, delete only the stray files their own run made, and try a plain remove once more; still refused, they leave it and report it.

## pod 0.26.15 — 2026-12-22

- **A check covers each case that can behave differently, once.** Before, the sprint-planner could ask for every screen in Light, Dark, and System at two widths, and an engineer took each set of screenshots as asked. In one run, this cost about 100 minutes and 169 screenshot pairs, though System looks the same as Light or Dark and most screens didn't load the CSS the slice removed. Now the sprint-planner and the engineer apply one general rule to any check, front end or back end: a case that must behave the same as one already covered, such as an option that only follows another, adds nothing. A change to something shared is still checked everywhere it is used. When a `[manual]` check asks for more than the change can reach, the engineer checks what it reaches and names the rest in its report, with the reason. Such a skip rests on the engineer's judgment, so the slice can't report high confidence, and you see the doubt.

## pod 0.26.14 — 2026-12-22

- **`/pod:task` hand-backs answer your usual questions first.** Before, the usual reply to a hand-back was a question: is pod confident to merge, what does the PR do, and what comes next? Now each hand-back opens with all three, a line or two each: confident to merge, yes or no, with the checks, the review verdict, and any open doubt, such as `Review still failing`, `--no-review`, or commits that no reviewer saw; what the PR does in plain words, with one example of a user action and its result; and the next item, with how many queue entries are still open, or `none left`.
- **`/pod:code` and `/pod:autopilot` answer the same questions first.** Each wave hand-back, the final plan hand-back, each halt, and autopilot's stop at a safety bound opens with whether pod is confident to merge and why (CI, the wave check, each slice's confidence, and the review verdict or why none ran yet), what the PR does with one example, and the next wave, sprint, or step, with how many queue entries are still open. A halt has no PR, so its reason takes the verdict's place; at a safety bound, the bound does, and what's next is the command that resumes the run.

## pod 0.26.13 — 2026-12-21

- **Round 2 of a review runs only the end-to-end specs that the fix reaches.** Before, when a fix changed logic, the reviewer ran every end-to-end spec again in round 2, though round 1 had already run them on the same code. This cost 12–17 minutes per round 2 in one project. Now round 2 runs each round-1 finding's repro, the typecheck, lint, build, and the other suites in full, every `features.md` row that isn't a browser row, and only the end-to-end specs and browser rows that load, drive, or name what changed since round 1. That change includes the fix and any merge from `main` before round 2. Shared code or config in it, or a spec whose reach is unclear, still gets every spec. `/pod:task` and `/pod:code` pass the commit round 1 reviewed as the new **round-1 head** field, where that change starts. The reviewer decides from git, not from the fix engineer's summary, and its **Ran** lists each spec it skipped and why ([#189](https://github.com/iamphduc/claude-pod/issues/189)).

## pod 0.26.12 — 2026-12-20

- **A run checks its port claim when it resumes.** The OS can clean the temp folder while a plan or task waits for you, and delete the claim file that reserves its ports. Before, `/pod:code` reused the plan's `Port base:` line on resume without a check, so a run that had taken the block meanwhile could share its ports. Now a missing claim is created again, and a block that another run took means a new block for this run ([#182](https://github.com/iamphduc/claude-pod/issues/182)).
## pod 0.26.11 — 2026-12-19

- **`/pod:task` closes the queue entries that its work settles.** Before, an entry could stay open in `pod-docs/handoff-queue.md` after a task fixed it, or after you merged without answering a question about it ([#188](https://github.com/iamphduc/claude-pod/issues/188)).
  - Each new entry carries pod's recommendation: accept, keep open, or fix now. Each hand-back lists the ones that need your answer, and one `ok` settles them all.
  - An entry you don't answer stays open, and pod asks again at the next hand-back, even in a new session. A merge or a bare `continue` never accepts one.
  - An entry the task fixed is resolved with the PR number. When the task only removed the likely cause, the entry stays open with a note that says when to close it.
  - If you answer after the merge, pod brings your local branch up to date, updates its queue, and leaves the change for you to commit. A fix you agree to for an earlier task gets its own `/pod:task`, never a place in an unrelated PR.

## pod 0.26.10 — 2026-12-19

- **Text-only `/pod:task` PRs get a shorter review.** Before, the reviewer ran every test suite in each round, even when a PR changed only a few sentences. Now it runs the typecheck, lint, and build, plus only the tests and `features.md` rows that the changed words can affect. Round 2 does the same when the fix changes only text. A PR that also changes logic, config, or a prompt still gets every test: the reviewer decides from the diff, not from what the PR says ([#189](https://github.com/iamphduc/claude-pod/issues/189)).

## pod 0.26.9 — 2026-12-14

- **A parked idea is called built only when every rule in it is covered.** Before an idea's status changes, or a queue entry about it is resolved, pod lists each rule that the idea's `## The idea` asks for as covered or not covered. All covered → `built — <PR>`. Any open → the new status `partly built — <PR>; open: <those rules>`, and one pending queue entry holds the open rules: the idea's existing entry stays open, or pod adds one. A restated open rule keeps the idea file's words and full scope, one short item per rule, never narrowed to what one task touched. Before, a task that built part of an idea could mark it built, or leave it `parked` and close its queue entry as fixed, so the open part was lost ([#184](https://github.com/iamphduc/claude-pod/issues/184)).
- **`/pod:task` gives the idea file to the engineer and the reviewer** as a new optional **parked idea** field. The engineer reports **Idea rules** (each rule, covered or not), and never edits the idea's status or its queue entries: `/pod:task` sets both at the merge. The PR body's **Risks** names each rule not covered. The reviewer checks that list against the idea file itself, not the task's words, and a mismatch is a `FIX`.

## pod 0.26.8 — 2026-12-14

- **The reporter never forces its worktree away.** A new guardrail bans `--force`, `-D`, and a recursive delete of a worktree or repo. When a plain `git worktree remove` refuses, the reporter checks why with `git status`, deletes only the stray files its run made (such as a lockfile its install wrote), and tries once more. Still refused → it leaves the worktree and names it under **Gaps**. Before, the no-force rule sat only in the cleanup step, and the reporter could force the remove and report it as a normal cleanup ([#177](https://github.com/iamphduc/claude-pod/issues/177)).

## pod 0.26.7 — 2026-12-13

- **Agents leave other agents' databases, keys, and servers alone.** The engineer, reviewer, and reporter set up, reset, or stop only what they made (the engineer also what an earlier engineer made in its worktree). One found anywhere else, even in a shared temp or scratchpad folder, belongs to another agent: they make their own in a new folder. Before, an engineer could run a setup command such as a password reset on another agent's smoke database and sign out every session on it ([#178](https://github.com/iamphduc/claude-pod/issues/178)).

## pod 0.26.6 — 2026-12-13

- **`/pod:task` checks for merge conflicts before it hands back.** Before each review and after each queue commit, it merges the latest merge-target into the task branch, pushes, and checks that GitHub doesn't report the PR as `CONFLICTING`. A conflict only in `pod-docs/handoff-queue.md` keeps both sides' entries. A conflict in any other file stops the merge, and the hand-back says `Conflict with <merge-target> in <files>`. Before, the reviewer could test a branch without the newest merge-target, and a queue commit pushed after the review could leave a PR in conflict that pod called ready to merge ([#179](https://github.com/iamphduc/claude-pod/issues/179)).
- **A port claim never overwrites another run's claim.** `/pod:code` and `/pod:task` create the claim file with `set -C` (noclobber), so the create fails when another run holds the block, and the run tries the next block. The port rules have moved to their own **Port claim** part in `/pod:code`. Before, a plain `>` could overwrite a held claim, and two runs could then use the same ports ([#176](https://github.com/iamphduc/claude-pod/issues/176)).

## pod 0.26.5 — 2026-12-08

- **Round 2 of a review skips the full verification when the fix pass changed only docs or tests.** The reviewer re-runs each round-1 `FIX`'s repro and the tests the fix changed. It reads this from the fix commits' diff in git. A change to app code, to a test file other tests load (a helper, fixture, or test config), or to a doc that something runs or checks (a `features.md` row, a prompt file) still gets the full verification. Before, round 2 ran every suite again whatever the fix changed.

## pod 0.26.4 — 2026-12-06

- **An engineer's unpushed commits are work that stays.** None patches, reverts, or deletes another of them. Fix passes and follow-up changes still add commits on top of pushed work. Before, a branch could keep a fix to its own earlier commit, code added and then deleted, and a change with its revert.

## pod 0.26.3 — 2026-12-05

- **`/pod:feedback` fills the Claude Code version.** It runs `claude --version`. Before, it left this required field empty.
- **`/pod:feedback` opens the filled form in your browser.** The reply shows the text of each field. When the browser cannot open, the reply gives a short link with text such as "Open the feedback form". Before, the reply showed the full encoded URL.

## pod 0.26.2 — 2026-12-05

- **`/pod:code` names the known-issues split script.** When a project still has `pod-docs/known-issues.md`, `/pod:code` now gives the command that splits it: `node <pod>/skills/init/migrate-known-issues.js`. Before, it pointed to a `pod-docs/README.md` section that older projects don't have.
- **New projects' `pod-docs/README.md` names the script too,** in place of the steps to move each entry by hand.

## pod 0.26.1 — 2026-12-05

- **The known-issues index catches files added by hand.** When `/pod:code` writes a known issue, it also adds an index line for any file in `pod-docs/known-issues/` that the index is missing. Before, a file added by hand was never listed.

## pod 0.26.0 — 2026-12-04

- **New `/pod:feedback [focus]`.** It drafts feedback on a pod problem from the current session, removes private details, and gives a link that opens the new `feedback` form on GitHub with the fields filled in. You check the form and click Submit; the skill never posts, and it writes no file.
- **The `bug` form's Command list includes `/pod:feedback`.**

## pod 0.25.5 — 2026-12-04

- **A one-time script splits a single known-issues file.** Run `node <pod>/skills/init/migrate-known-issues.js` from the project root. It writes one file per `## ` section, writes `index.md`, and deletes the old file. It commits nothing.

## pod 0.25.4 — 2026-12-02

- **Known issues are one file each, named by slug.** The scout and `/pod:code` write `pod-docs/known-issues/<slug>.md` and add a line to `pod-docs/known-issues/index.md`, which `/pod:init` creates. A project with a single-file list at `pod-docs/known-issues.md` keeps working: pod reads that file too. Its entries can move into the folder entry by entry; `pod-docs/README.md` says how. Existing files keep their names, and nothing needs a version change. `/pod:code` tells the human once when that file exists, because a later release will stop reading it.

## pod 0.25.3 — 2026-12-02

- **`/pod:code`'s fix pass is shorter.** The rule for step 3 no longer repeats the PR template, which step 1 already names. Its behavior is unchanged.

## pod 0.25.2 — 2026-12-02

- **The final plan PR's `Try it` list says why.** It opens with a goal line: what a person can check, and the state to start from, such as a private window. Each step may end with a `Check:` line below it, saying what the step proves. A step whose result already shows that gets no check line.

## pod 0.25.1 · pod-flow 0.7.0 — 2026-12-01

- **pod-flow no longer writes lines to the transcript.** It wrote the run's milestones when the pane was hidden or too narrow, and it wrote a line at each merge with unticked checks. Read the tree in the pane, or run `/pod-flow text`.
- **The pod-flow pane no longer shows the hand-back checklist.** At the hand-back, the tree ends at the merge wait. The **Run app** button, the list of one-way doors, and the **Try it** steps are gone from the pane. To start the app, still reply `run app`.
- **`/pod:code` no longer explains how to start the app.** The hand-back still offers `run app` and `stop app`. Claude starts and stops the app when you type them.
- **The PR template no longer says pod-flow shows the Try it steps.** The steps are still written in the final PR.

## pod 0.25.0 — 2026-12-01

- **Pod's PR bodies open with what changed.** The summary is one sentence on what the PR does and why. A new **What changed** list follows, with one bullet per change a person notices, named by its area and told as behavior. Before, a PR with five changes packed them into one paragraph. Then come the risks, Try it on a final plan PR, and the **Review guide** with each step's diff link, which used to come before the risks. The folded Proof is unchanged.
- **A two-way Door line is the bare `Door: two-way`.** PRs had added an undo with every commit ID even when the change was two-way, so the first line you read was a list of IDs. A one-way door still gives its `undo:`, which `/pod:code` copies into the queue.

## pod 0.24.0 — 2026-12-01

- **pod's CI no longer runs a gitleaks secret scan.** The workflow `B1` or `/pod:init` adds now has only the **verify** job. The scan used `gitleaks/gitleaks-action`, which reads only a branch's own non-merge commits. A wave PR is made of merges, so its slices' commits were never scanned and the job passed with 0 commits read. Across about 2,600 commits in pod projects, it had no real secret to find. Projects set up before 0.24 keep their `secrets` job until you remove it from `.github/workflows/pod-ci.yml`. For a secret check, turn on GitHub's secret scanning and push protection, which are free on public repos.

## pod 0.23.0 — 2026-11-30

- **`/pod:init` follows the skill template,** and the CI shape check now covers it. Its description says only when to use it. Its report has three parts: each setup item as `ready`, `fixed` or `missing — <fix>`; what to review; and the next command.
- **A first commit `/pod:init` suggests leaves out `pod-docs/`.** On an empty remote, init tells you how to make the first commit. In a hands-on test it suggested `git add README.md pod-docs` in 1 of 2 runs, which would put pod's setup on the merge-target. Pod's setup still reaches it only through the plan's final PR.
- **`/pod:init` checks only `gh` before the GitHub steps.** A missing or logged-out `gh` still skips them and reports the fix, such as `gh: not logged in — gh auth login`. It no longer checks `git` first.
- **Fewer rules, same behavior:** the "keep merge-target the same during a plan" advice stays only in `pod-docs/config.md`, where you edit it, and "ask before each GitHub step" is said once, in the guardrails. On an empty repo, init still skips the scout and CI, even when you ask for CI; the first sprint adds both.

## pod 0.22.0 — 2026-11-29

- **`/pod:research` picks the angles that fit the idea.** It used to give its researchers the first angles in a fixed order (what exists, then gaps, then how it's built), so an idea like storing API keys safely never got a researcher on risks unless it ran 5. Now it picks how many researchers and which angles fit, still at most 3 (5 with `--deep`), and tells you the angles in one line.
- **`/pod:research` follows the skill template,** and the CI shape check now covers it.

## pod 0.21.0 — 2026-11-28

- **`/pod:ship` runs a small idea as a task without asking.** Before, it stopped to ask "Run it as `/pod:task` instead of a plan?". Now, when the idea is one change, it says so and why in one line, then runs `/pod:task`. A task still ends in a reviewed PR that you merge. `/pod:plan` run on its own still asks. The new eval `ship-small-task` checks that a small idea gets no question and no interview, and that the task starts.

## pod 0.20.0 — 2026-11-28

- **`/pod:report` is removed.** `/pod:code` and `/pod:autopilot` write the plan report at plan end, and `/pod:report` repeated that step by hand, with less in it: no final PR, so no review verdict and no feature details. Every plan that reaches plan end still gets its report in `pod-docs/reports/`.
- **The reporter has one mode.** Its **final PR** field is now required, so it always writes the feature details. The page template moved to `skills/code/report-page.html`.
- **A failed report is written again on resume.** The reporter runs in the background at plan end. If it stopped before it filled the page, for example because the session closed, the next `/pod:code` or `/pod:autopilot` on the plan runs it again, before the merged-plan cleanup. Before, `/pod:report` was the only way to write it again.

## pod 0.19.1 — 2026-11-28

- **`/pod:ship` follows the skill template.** Its description says only when to use it, and the CI shape check now covers it. On a rerun it skips each step already done, and it no longer repeats `/pod:plan`'s own rules for ship. The go check is two steps: what it shows, then the `go` reply. Its behavior is the same as before, except that it no longer names its internal step numbers to you.

## pod 0.19.0 — 2026-11-27

- **`/pod:init` no longer offers CI.** It offered a CI workflow on every project without one and recorded a no as a `CI: none` decision, so it wouldn't ask again. Now it adds the workflow only when you ask `/pod:init` for CI, so there's no decision to record. A `CI: none` entry already in `pod-docs/decisions.md` does no harm. The evals `init-ci-declined` and `init-ci-decline-write` are replaced by `init-no-ci-offer` (no CI offer or question) and `init-ci-on-request` (asked for CI, `/pod:init` writes `pod-ci.yml` with the verify and secrets jobs and updates the brief's `## CI`).
- **`/pod:init` no longer checks the browser or the merge-target.** `/pod:code` and `/pod:autopilot` check both before the first wave. On an empty repo, `/pod:init` still skips CI; the plan's first sprint adds it. `/pod:init` still creates the GitHub repo and its first commit when they're missing.

## pod 0.18.0 · pod-flow 0.6.0 — 2026-11-27

- **The docs upgrade is now a separate script.** pod's files moved from `docs/` to `pod-docs/` in October, and `/pod:init` carried the move as rules since then. Now a project still on the old layout (version 1) makes every pod command stop and change nothing, and name the script that moves it, as Tailwind (`npx @tailwindcss/upgrade`) and ESLint (`npx @eslint/migrate-config`) name theirs. From the project root:

  ```
  node <pod>/skills/init/upgrade-docs-v1.js
  ```

  pod's stop message gives the real path. The script needs a clean git tree. It `git mv`s only pod's files from `docs/` to `pod-docs/`, fixes the old links inside them, writes `pod-docs/README.md` with `pod docs: 2`, lists other files that still name an old path (such as `CLAUDE.md`), and commits nothing. It changes nothing when a file is in both folders or the project is already moved. Then commit, and run `/pod:init` to add any newer files. `/pod:code` no longer commits old `docs/` paths with pod's setup.
- **pod-flow:** reads only `pod-docs/`. Its fallback to an old project's `docs/` is removed, with its two tests.
- **Tests:** `.github/scripts/upgrade-docs-v1.test.js` runs the script on scratch repos in CI. The eval `init-old-layout` now checks the stop: `/pod:init` creates no `pod-docs/`, leaves `docs/` as it is, and names the script.

## pod 0.17.1 — 2026-11-27

- **`/pod:code` tells you how to start the next sprint.** At the end of a sprint it said "Reply 'continue' to start the next sprint", but `continue` found no sprint doc and sent you to `/pod:sprint`. It now says "Run /pod:sprint to draft the next sprint."
- **`/pod:sprint` names the one-way doors.** Its hand-back passes on the planner's final output, with each one-way door. Before, a hand-back could leave them out.
- **`/pod:sprint` fits the skill template.** It dispatches the planner with the planner's own fields (the plan slug, `--max-width`, and `answers`) instead of your message as raw text. Both give the same sprint. CI now checks its shape. New eval: `sprint-dispatch`.

## pod 0.17.0 — 2026-11-26

- **`/pod:create-wave-prompts` is removed.** It printed one prompt per slice for you to paste into your own terminals, then left the combining and the wave PR to you, so pod's file-ownership check, wave check, and wave fix never ran. It also kept its own copy of the engineer's dispatch fields, which had to change with `/pod:code`'s. To watch engineers work, use `/tasks` in the `/pod:code` or `/pod:autopilot` session and open an engineer's transcript.

## pod 0.16.0 · pod-flow 0.5.0 — 2026-11-26

- **Autopilot stops the way `/pod:code` stops: the gates are gone.** Autopilot still merges each wave PR that clears its bar. When a PR doesn't clear it (red CI, a review thread, a missing approval, a low-confidence slice, a one-way door), autopilot hands the PR back as `/pod:code` does, with the reason. A merge conflict, a failed wave check, or a `BLOCKED` slice halts, as in `/pod:code`. A refused merge is handed back too. A safety bound ends the turn and names the bound. Every hand-back now sends a notification, as a halt does. Before, autopilot had its own table of 5 gates, each with its own queue type and a `gate <N> (<name>): ` queue entry. Two ways to stop meant two sets of rules to keep in step, and most review findings in the last three releases came from where they met. The autopilot policy goes from 24 rules to 13, and `/pod:code` gains none.
- **Autopilot's plan end is exactly `/pod:code`'s.** It no longer waits for CI on the final PR or halts when a check fails. The plan-end hand-back, in both modes, now gives the final PR's CI status (`passing`, `failing: <names>`, `pending`, or `no CI`), as a wave hand-back does. You merge the final PR yourself, so a red check was already in front of you.
- **Gate 1's exception is gone.** A `BLOCKED` that only a test fixture or a doc fixes now halts like any other `BLOCKED`. `/pod:code` never had the exception.
- **`Review fixes` PRs follow `/pod:code`.** Plan complete step 3 already merges them, so the autopilot policy no longer covers them.
- **pod names no outside app.** Its rules, the queue template, and pod-flow no longer mention Pod Board. The queue formats stay the same: you answer an entry by adding ` **Answer (human):** <text>` by hand or with any tool.
- **pod-flow:** the halt line is now only the plan-end hand-back. A mid-run stop shows in the chat and in the notification; an orchestrator `BLOCKED` entry in the queue shows under "needs you". Older `gate <N>` entries are no longer read as halts; resolve them by hand if they are still pending. Tests: the gate cases are replaced by plan-end cases, and the older gate 7 test is removed. The halt line now needs the close-out entry's own start, `plan <slug> complete`, so a door entry that says `completed_at` is no longer read as the hand-back. Evals: `queue-gate-halt` becomes `autopilot-hand-back` (a low-confidence PR and a refused merge both go back to you); `autopilot-plan-end-red-ci` now checks that the hand-back says the check failed; the plan-end evals no longer look for a gate entry.

## pod 0.15.0 — 2026-11-24

- **Set the merge target once, in `pod-docs/config.md`.** Write `merge-target: staging`, and every plan goes there through its final PR, with no flag. A `--merge-target` flag changes it for one run only, and an empty value or a missing file means your default branch, so older projects keep working. Keep it the same while a plan runs: its branch was cut from it. If the branch isn't on GitHub yet, pod tells you the `git push` that creates it from GitHub's default branch. pod never writes the file.
- **`/pod:task` works on the branch you're on.** It branches off your current branch and opens its PR back into it, so a fix made mid-plan goes into the plan branch, and the plan's final PR carries it. On your default branch, a detached HEAD, or a branch that isn't on GitHub, it uses `merge-target` from `config.md`, so a `staging` target holds for tasks too. The hand-back names the target. `/pod:task` checks that the target is on GitHub and always tells the engineer; the engineer branches off GitHub's copy, so unpushed local commits never come along. Before, a task always started from the default branch. New evals: `task-current-branch` and `task-config-target`.

## pod 0.14.0 · pod-flow 0.4.0 — 2026-11-24

- **Autopilot never merges the final plan PR, and `pod-staging` is gone.** Autopilot still merges each wave PR into the plan branch. At plan end it does exactly what `/pod:code` does: it opens the final PR, has it reviewed, closes out the plan, and hands back with that PR open for you to merge. It only waits for CI on the final commit first, and halts at gate 3 if a check fails; approvals, review threads, and mergeability are yours, so a protected `main` doesn't halt it. After you merge, reply `continue` (or run `/pod:autopilot` again) and pod cleans up the plan branch. Gates 2 (review still failing) and 7 (plan complete) are retired: `/pod:code`'s close-out entry already says both, and a second copy of the plan end caused three review rounds of bugs. Before, autopilot asked where to merge: `pod-staging`, which held unattended plans behind one more PR, or the default branch, where it merged the final PR itself. The plan branch is already a waiting area, so staging was a second one in front of it, with its own PR, its own conflict rules, and a question before every run. A `merge target` entry in `pod-docs/decisions.md` is no longer read. If you still have an open `pod-staging` PR, merge or close it yourself. Also merge any final plan PR that an older autopilot withheld at gate 6 before you update pod-flow: 0.4.0 shows that old entry as a plain halt, without the merge line. Finish any run that uses `pod-staging` before you update: a run resumed after the update targets your default branch, so its final PR would also carry what `pod-staging` still holds.
- **Port claims last until the plan is archived and its branch is gone.** A plan is archived before its final PR merges, so an archived plan no longer frees its ports while the PR waits for you.
- **`--merge-target` on `/pod:autopilot` now means what it means on `/pod:code`:** the branch the final PR goes to.
- **No pod workflow merges into your merge target.** `/pod:code`'s first guardrail now says that only the human merges the final PR. `/pod:task` and `/pod:code` already left that merge to you; autopilot now does too. With `--merge-target=staging`, for example, pod never merges into a `staging` branch that a server deploys from. For a hard lock, protect the branch on GitHub so a merge needs your approval: autopilot halts at gate 3 on a required approval.
- **pod-flow:** the gate 6 "final plan PR withheld" state and the staging PR's per-plan **Try it** sections are gone, since autopilot no longer writes them. Once a hand-back's PR merges, the tree shows `◐ PR #N merged` and `continue to clean up`, and stays waiting on you until you resume, since pod still deletes the plan branch and frees its ports then. `continue` or running `/pod:autopilot` or `/pod:code` again closes it. Before, a merged PR read as done at once. Tests: the withheld and staging cases are replaced by a merge-then-resume case for each way to resume. Evals: `staging-pr-new` and `staging-pr-reuse` are removed; `gate7-final-pr-url` becomes `autopilot-plan-end` (hands back like `/pod:code`, writes no gate entry, never merges), `autopilot-plan-end-red-ci` is new (a failed check on the final PR halts at gate 3), and so is `autopilot-plan-end-approval` (a green PR that needs your approval hands back).

## pod 0.13.0 — 2026-11-24

- **`/pod:plan` no longer asks "fast path or full interview?".** It always asks what changes what gets built or how it looks, each question with its recommended answer, and takes a safe default for the rest. Each default is listed in the plan's Key decisions, marked `(default)`, so you can change it at the overview check. Replying `ok` to a round already takes every recommendation, so the choice only cost you a question at the start of each plan. On 0.12.1 the choice was also a format risk: one run numbered it `Q0` and broke the question format.
- **The plan interview is shorter.** `interview.md` is now one part of six plain rules, from 567 to 376 words, most of them the license. It no longer explains its method as a "design tree" and its "frontier", and each rule now lives in one file: the summary before the plan in `SKILL.md`, and looking facts up yourself in `interview.md`. The question format, the plain replies, and "never guess" stay. Round 1 still asks 8 to 10 questions, now all about the idea, and the plan evals pass 9 of 9 on both sides at about the same time and cost (122 s → 124 s, $0.730 → $0.705 a suite).
- **The plan header has no `Grilled-with:` field.** It only said whether you ran `/grill-me` first, and nothing read it. `/pod:plan` still skips what you already settled, in a grilling session or anywhere else. Old plans that keep the field still work.

## pod 0.12.1 — 2026-11-24

- **`/pod:plan` follows the skill template.** `SKILL.md` now has the guardrails first, then four parts under `## Work`: **Before the interview**, **Interview**, **Look**, and **Write the plan**. Rules that share one subject are joined, so the skill has fewer, fuller rules. The description shows the `[idea]` arg. The rules, the strings pod-flow and the evals read, and the names other files cite stay the same.
- **The plan interview is short rules.** `interview.md` keeps its goal, its question format, and its license. The rest is now three parts of `- <condition> → <result>` rules: **Rounds**, **Facts and decisions**, and **Done**. The plan evals pass in 9 of 9 runs (8 of 9 on 0.12.0), in about the same time and cost (124 s → 122 s, $0.711 → $0.704 a suite).
- **The plan form is now `skills/plan/plan-template.md`.** It was `skills/plan/template.md`. The new name says what it is a template of, as `skills/code/pr-template.md` does. Its content is the same.

## pod 0.12.0 — 2026-11-23

- **pod no longer offers the Chrome DevTools MCP as a browser.** When `agent-browser` fails its probe, pod now offers only to install it, to use chrome-devtools-axi, or to stop. An MCP server is one browser for the whole session, so with it the engineers and the reviewer skipped their own page checks, and the orchestrator ran them and passed the results on as browser rows. axi gives each agent its own browser, so the MCP option added a second check path to `/pod:code`, `/pod:task`, and the engineer and reviewer for fewer checks. A project that recorded `browser: devtools-mcp` in `pod-docs/decisions.md` is asked again.
- **The setup docs name everything a new laptop needs for browser checks.** The README and **Browser setup** now say to install Node.js 22 or later and to run `agent-browser install`. Tested on a clean Debian container with only Claude Code from its native installer: it had no Node, npm, or Chrome, and `agent-browser` failed with `Chrome not found` until `agent-browser install` ran. **Browser setup** also says that axi needs Google Chrome or `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH`, since without one it waits with no error. When the browser probe fails, `/pod:init` now names each missing piece in install order (Node.js 22 or later, `agent-browser`, its Chrome), each with its command. Before, it gave one example fix, and on a laptop without Node that fix failed.
- **`/pod:init` checks `git` and `gh` first.** A missing tool, or a `gh` that isn't logged in, is reported with its fix before init creates a GitHub repo or pushes. Before, a missing `gh` showed up only when that step failed.

## pod 0.11.10 — 2026-11-23

- **The orchestrator commits `pod-docs/` only at setup, sprint end, and plan end.** `/pod:code` now says *only*, and why: uncommitted edits survive a compaction or a reboot. Before, the rule gave no limit, and one 4-sprint autopilot run made 38 `docs` commits on the plan branch where about 5 were expected. Each extra push to `pod-staging` also ran CI again. At gate 7, autopilot puts its docs edits in one commit. No eval: the eval sandbox blocks git, so a case can't count commits.

## pod 0.11.9 — 2026-11-22

- **`/pod:ship` resumes after research.** A run that stopped after research but before the plan, for example in the interview, now goes straight to the plan when you run `/pod:ship` again. Before, it asked about the existing report first: research offers only "update" or "a new slug", both of which research again, so the model invented a "use as is" choice and asked about it. New eval: `ship-resume-research` (on 0.11.8, 1 of 3 runs went straight to the interview; now 3 of 3, with no research re-run in any run).
- **Evals match an interview's first question in any format.** `ship-no-research` and `ship-resume-research` accept `**Q1 - …**` as well as `**Q1**`.

## pod 0.11.8 — 2026-11-22

- **The reviewer blocks a bug it can reproduce, wherever the code lives.** Before it calls a finding non-blocking, it tries to build a repro: a user's steps, or a test through the code's own interface with fakes only for what the app doesn't control (a process, the network, the clock). A path no caller takes today still counts. Before, it asked only for "steps that make it go wrong for a user", so a bug in code no user runs directly, such as a dev script, came back `PENDING · someday` with "no repro". On a seeded real plan, a crash in a calibration script was filed `FIX` in 2 of 6 runs before and in 8 of 9 after; the other three seeded bugs stayed `FIX` in every run, with no clear change in time or cost.
- **A `no repro` says what was tried**, under `PENDING` and **Dismissed** alike, so you can see when a "no repro" call was never tested.
- **A `PENDING` label names why first:** `[PENDING · no repro | product choice | hardening · now | before hosting | someday]`, such as `[PENDING · no repro · someday]`. Before, the reason came at the end of the line. In the handoff queue, `/pod:code` and `/pod:task` open each reviewer entry with the label as `<when> (<why>):`, such as `someday (no repro):`, the form Pod Board reads to tell a decision from a note. New eval: `queue-review-label` (given the new labels without this rule, the orchestrator opened both entries with "Final PR …", so Pod Board would miss the product choice).

## pod 0.11.7 — 2026-11-22

- **Commands show their options as you type.** Each command that takes arguments now has an `argument-hint`, so Claude Code shows them after the command name, such as `/pod:ship [idea] [--no-research] [--deep] [--max-sprints=N] …`. Before, the `/` menu showed only `[idea]` or `[plan-slug]`, and the flags were easy to miss.
- **`docs/commands.md` lists each command's options in one place.** Every command with flags has an **Options** list, with each flag's default. Before, flags were spread across `Options:` lines, a `Limits:` line, and the prose, and `/pod:ship` named only `--max-*`.
- **Each skill lists its args in an `## Args` section.** One short line per arg, right after the goal paragraph, so a maintainer or a curious user sees them at a glance. Before, the args sat in a long `Args:` sentence inside the goal. The skill template and its checker now have the section. `/pod:create-wave-prompts` moves what it does with a missing slug or a chosen wave to **The current wave**.
- **Tests.** New eval: `ship-init-continues` (`/pod:ship` resumes at init and goes on to its go check, 3 of 3).

## pod 0.11.6 — 2026-11-21

- **pod reads CI from the repo, not only the brief.** CI config in the repo (such as `.github/workflows/`) counts as CI, even when the brief's `## CI` says `none` or `decisions.md` records `CI: none`. So you can add CI any way you like, and autopilot requires its checks without a new `/pod:init` run. `/pod:init` doesn't offer CI that the repo already has. Before, autopilot merged a PR with zero checks in a repo with a CI workflow, because the brief said `none`. New evals: `autopilot-ci-from-repo` (on 0.11.5, autopilot merged in 3 of 3 runs; now it halts in 3 of 3) `autopilot-ci-red-check` (a failed check halts, 3 of 3), and `autopilot-no-ci-merges` (with no CI, a PR with zero checks still merges, 3 of 3).
- **Autopilot waits for checks only when the project has CI.** The wait for checks that haven't started after a push now applies only with CI, so a project without CI can't stall waiting for checks that never start.

## pod 0.11.5 — 2026-11-20

- **`/pod:autopilot` follows the skill template and leaves the method to the agent.** `SKILL.md` has one guardrail (read the policy every turn), then two parts: **What changes from `/pod:code`** and **Plan complete**. Rules that `/pod:code` or the policy already state are gone: run the policy's Preflight first, the per-wave teardown list, last sprint → Plan complete, and the cleanup after the final merge, which now points to `/pod:code`'s **On resume**. Its description shows the `[plan-slug]` arg.
- **The autopilot policy is short rules without names.** Each part of `policy.md` lists `- <condition> → <result>` rules; autopilot reads the whole file every turn, so a name adds nothing. The halt gates are seven numbered lines, since other files cite the gate numbers, and they no longer repeat the auto-merge criteria. **Merge target** is its own part. Rules now name the result: `pod-staging` exists and holds the default branch, and a PR is clean when GitHub reports it mergeable with no requested changes or open threads. Rules that `/pod:code` already states are gone: the wave check, `B1`'s `medium` Confidence, a twice-stalled agent, plain words for the human, and the `PushNotification` at a halt. The agent picks when to check the safety bounds. The merge bar, the gates, the strings pod-flow and the evals read, and the rules from past runs stay.
- **Checks that haven't started yet are a wait, not a fail.** Right after a push, such as the close-out commit, GitHub can show no checks for a moment. Autopilot now waits for them instead of reading zero checks as "CI didn't run".
- **Engineers in an autopilot run get `/pod:code`'s `teardown: defer`.** Their worktrees stay until `/pod:code` tears them down before the next wave, not at once.
- **The staging PR's format lives in the PR template.** Its title, plan sections, and reuse rule move from `policy.md` to the **Staging PR** section of `skills/code/pr-template.md`, which held part of them already. Autopilot reads the template only when it writes the staging PR. The two autopilot files are 1,369 → 1,031 words.
- **The skill template covers support files.** A file a skill links has no frontmatter: a title, a goal paragraph, then parts of rules without names. The checker doesn't check it yet.
- **Tests.** The 4 autopilot evals score 1.00 on `main` and on this release. New eval: `autopilot-next-sprint` (between sprints, autopilot dispatches the sprint-planner with `--max-width`, writes no sprint doc, and doesn't ask the human to continue). Hands-on runs with a fake `gh`: a one-way wave halts at gate 6 without a merge; a two-way wave is checked, merged with a merge commit, torn down on origin, and followed by wave 2; a final PR is merged only after its checks pass, whether they start pending or not yet started, then the parent repo is on an up-to-date `main` with the plan branch gone and gate 7 names the PR; `--max-waves` and `--max-sprints` halt at gate 5.

## pod 0.11.4 — 2026-11-19

- **A no to CI stays a no.** `/pod:init` records it in `pod-docs/decisions.md` as `## <date> — CI: none` and doesn't offer CI again; ask it for CI to add it later. Before, every `/pod:init` run offered CI again, and the docs tell you to run it after each update. New eval: `init-ci-declined` (on 0.11.3, `/pod:init` offered CI despite the recorded no).
- **No CI isn't nagged.** Autopilot says once that merges rest on the wave check, without pointing to `/pod:init`. The `/pod:code` hand-back shows `no CI`, not `no CI checks — nothing but the agents checked this`.
- **A new repo gets no CI unless you ask for it.** `/pod:plan` no longer asks about CI for an empty repo; it lists `CI: none (default)` in Key decisions, and `/pod:init` adds CI later. Before, every new prototype got the question, often with a recommended yes. New eval: `plan-empty-no-ci` (on 0.11.3, the interview asked about CI in 3 of 3 runs).
- **Autopilot waits for close-out checks only with CI.** The rule said to wait for checks on the close-out commit even when the project has no CI.

## pod 0.11.3 — 2026-11-19

- **`/pod:task` follows the skill template, in short rules.** Three guardrails (never merge, never choose a model above your own, never `--force` or `-D`), then `## Work` with four parts: **Set up**, **Build**, **Review**, and **Hand back**. The old Build and Review bullets, about 150 and 200 words, are now short rules with one condition each. The **Docs version** check is a rule in **Set up**, so a resumed task doesn't check it again. The hand-back is one rule, since the task hands back after the review, after `--no-review`, and after more changes. The third of twelve skill conversions.

## pod 0.11.2 — 2026-11-19

- **`/pod:code` follows the skill template, in short rules.** Its rules are now `## Guardrails`, then `## Work` with nine parts: **Contracts**, **The wave PR**, **Preflight**, **Tidy the queue**, **Run the waves**, **Answers**, **Keep the queue and the board**, **Sprint complete**, and **Plan complete**. Sixteen rules of 60 to 120 words are now short rules with one condition each (2,729 → 2,567 words). The names other files cite stay, **Plan complete** keeps its seven numbered steps, and the sprint summary fields are a format block. The third of twelve skill conversions.
- **Its description says only when to use it.** It summed up the wave loop before; a description that sums up the workflow makes an agent follow it and skip the body.
- **Rules name the result, not the method.** A dev server is proved yours without the `<title>` recipe. The Look check drops "(emulate it)". **Port base** claims any free block from 3000 to 9900 that no other run claims, not the lowest first. **Each wave** keeps only its merge rules. **Concerns** drops its re-judge recipe, and **Browser choice** its "recommended when" hints.
- No behavior changes. `wave-test` (merge a wave, smoke check, wave PR, Door undo, hand-back) passes on both, with no slowdown. The 14 code and autopilot evals score 1.00 on both. New fixtures: port base (3000 claimed by an active run, 3100 busy) picks 3200 and writes its claim, and a slice's user-visible `NOTE` becomes a `PENDING` for the human. Two regressions from splitting rules were caught and fixed: an answer already applied is its own rule, and **Port base** says to write its claim.
- **The skill template keeps rules and parts short.** Its one 158-word comment is one line per instruction. A rule stays under 60 words with one condition; a part holds about 8 rules, a run of numbered steps counting once; a rule that only defines a name or a format has no `→`. `check-skill-shape.mjs` warns on a long rule or a crowded part. The template also covers three cases `/pod:code` needed: a skill that resumes mid-run checks the docs version in its start-up part, a part may hold rules before or after its numbered steps, and a skill that hands back at several points keeps each hand-back in its step.

## pod 0.11.1 — 2026-11-19

- **Changes you ask for after a task's hand-back aren't reviewed again.** An engineer makes them as in the fix pass, and `/pod:task` hands back, saying they weren't reviewed. You can still ask for a review. Before, the orchestrator started a review round on its own: in one task, three small changes took 16 minutes to build, then 23 more for review and fixes. New evals: `task-more-changes`, `task-more-changes-done` (no reviewer after the change; on 0.11.0 the orchestrator started one in 5 of 5 runs), and `task-more-changes-review`. ([#120](https://github.com/iamphduc/claude-pod/issues/120))

## pod 0.11.0 — 2026-11-17

- **pod runs on your own model, and never on a stronger one.** The engineer, reviewer, and sprint-planner now use `model: inherit`: the model you run Claude Code on, as set with `/model`. Before, they were pinned to `opus`, so a user who could only use Sonnet could not run pod fully. Your model is the ceiling: pod still runs small, clear work on `sonnet` when your model is above it, and on your model otherwise. A sprint slice's **Model:** is now `sonnet` or `top` (your model); an older sprint's `opus` reads as `top`. `/pod:code` retries a failed `sonnet` slice and runs fixes on your model. `/pod:task`'s `--model=<model>` takes any model Claude Code accepts and sets every agent of that task, the reviewer included. No step picks Haiku on its own; set it as your model to use it. The scout, researcher, and reporter stay on `sonnet`. **On Fable, pod now runs on Fable too, at about twice the cost of Opus**: switch to Opus with `/model` to keep the old cost. New evals: `build-dispatch-task-ceiling` (hard work names no model; 0.50 on 0.10.18, which named `opus`), `build-dispatch-task-small` (small work on an Opus session names `sonnet`), `build-dispatch-task-small-on-sonnet` (small work on a Sonnet session names no model), and `code-dispatch-models` (a `top` slice names no model, a `sonnet` slice names `sonnet`, no slice names `opus` or `fable`).

## pod 0.10.18 — 2026-11-16

- **A task PR's body is written once, plus once per fix pass.** The engineer pushes only. `/pod:task` opens the PR with the whole body, and writes it again only when a fix pass adds commits. The review verdict stays in the reviewer's PR comment. Before, the body was written 3–4 times: a stub from the engineer, the full body, then once per review round. ([#120](https://github.com/iamphduc/claude-pod/issues/120))

## pod 0.10.17 — 2026-11-16

- **The engineer runs the reviewer's Red check before it pushes.** When all is green, it takes out the code of each behavior the task names, one at a time, and a test must fail. Still green means a missing or hollow test, which the engineer fixes before the push. On a bench of 10 `/pod:task` runs whose first review asked for a fix, the feature worked in all 10. The fix was for a missing test in 8, mostly a confirm step left in an untested click handler, and for a hollow test in 3. A fix round about doubles a run's time and cost. **Logic where tests reach** now names a gate, such as a confirm step, as logic. The **Tests first** output lists what was taken out and which test failed. The effect on fix rounds and run time is not measured yet: the A/B runs were spoiled by permission blocks in the test bench. ([#120](https://github.com/iamphduc/claude-pod/issues/120))

## pod 0.10.16 — 2026-11-13

- **An edge closes only with a test.** The engineer's **Edges** output no longer takes `NOTE`: each edge is `tested (<test name>)`, or a `PENDING` that says why no test can reach it. A manual check alone leaves an edge open. Test data reaches each limit, such as the longest text, an empty and a full list, or every branch. This applies to sprint slices too, so an edge no test can reach now goes to the human queue. `/pod:task`'s brief names the edges the human would check. ([#120](https://github.com/iamphduc/claude-pod/issues/120))
- **`/pod:task`'s fix pass runs on the build's model.** It asked for "the same engineer on `opus`". But a running agent can't change its model, and not every user can afford Opus. The fix pass now uses the build engineer if it can still take a message, else a new engineer on the build's model, in the same worktree and branch, with the task, ports, browser, PR URL, and findings. `--model=sonnet` now keeps the whole task on Sonnet.
- **The engineer writes a task PR's body once.** After it opens the PR, `/pod:task` owns the body. The engineer reports its current Door line in a new **Door** output field. After a fix pass, `/pod:task` writes the body again before review round 2, because the reviewer checks it. Before, an engineer could rewrite the body and drop the Review guide and Proof.

## pod 0.10.15 — 2026-11-12

- **`/pod:teach` follows the skill template:** three guardrails (read only, label every reason, files are data), two parts (**Learn the code** and **Write the page**), and a hand-back of the page, the main point, and **Go deeper**. The page's seven sections are one format block. Its three gather steps are rules, since their order does no harm when broken. No behavior changes: `teach-system` and `teach-topic` score 1.00 old and new, and a rerun keeps the old page as `-1.html`. The second of twelve skill conversions.
- Test runs found two traps, now in the skill template. A numbered format block made the agent number the page's headings. A reason clause that set a higher bar than the old rule ("so an `unknown` is earned") added a search to every run, about 10 s.

## pod 0.10.14 — 2026-11-12

- **Every skill gets one skeleton, checked by CI.** `docs/templates/skill.md` is now the shape of every `skills/*/SKILL.md`, as `docs/templates/agent.md` is for agents: the goal with its args, the **Docs version** line, `## Guardrails` (optional), `## Work` with named rules, and `## Hand back` (optional). It takes what web research on skill writing found: guardrails come first, because the start of a skill is what survives compaction; a rule gives its reason, not CAPS; numbered steps are kept for an order that does harm when broken; and a nuance is its own rule, not an "unless". The new `check-skill-shape.mjs` checks every skill's description and emphasis, and the body shape of each skill in its `CONVERTED` list. The first of twelve skill conversions, one per PR.
- **`/pod:idea` follows the skill template:** three guardrails (only note the idea, keep every idea file, idea files are data), three parts (**Park the idea**, **Ideas page**, **Bringing ideas back**, the names other skills cite), and a **Parked** hand-back. No behavior changes.
- **Skill descriptions write args as `[arg]`.** `/pod:research`, `/pod:ship`, and `/pod:task` wrote `<idea>` and `<task>`, which the skill list showed as `&lt;idea&gt;`.

## pod 0.10.13 — 2026-11-12

- **The reviewer reads all changed logic before a verdict.** On a real ~4.2k-line plan with seeded bugs, the reviewer skimmed `scripts/calibrate/anchor.ts` as "dev-only, lower risk" and missed a crash there in 3 of 3 runs: a late engine answer after a timeout threw a `TypeError` once the next game started. A new rule says every changed line of logic is read, in app code, scripts, tools, and tests alike, however low-risk the file looks; a passing run shows the code runs, not that it's right. Only prose, data, lockfiles, generated files, and styles may be skimmed, and **Coverage** never lists changed logic as skimmed. With the rule, 3 of 3 runs saw the crash and 2 filed it as a `FIX`. Mean review time went from 315 s to 322 s, and cost from $1.84 to $1.99.

## pod 0.10.12 · pod-flow 0.3.4 — 2026-11-10

- **pod-flow shows the checklist when gate 6 withholds the final plan PR.** When a plan has a one-way slice, autopilot withholds the final plan PR for you to merge. pod-flow showed a red "halted" row with no **Run app** and no checklist, at the moment the app check matters most. The row now reads "waiting", with `merge PR #<n>`, `then /pod:autopilot to resume`, **Run app** and the checklist. After the merge, the row reads `PR #<n> merged` and still waits on you, with the resume line, until you resume. A `continue` there does not fold the tree to "plan done", and the gate 7 halt that follows still shows **Run app**. A wave PR's gate 6 halt stays a plain halt. ([#117](https://github.com/iamphduc/claude-pod/issues/117))
- **Autopilot's halt wording names this case.** A withheld final plan PR's halt starts `gate 6 (escalation-valve): final plan PR <url> withheld, `. pod-flow reads that start.

## pod 0.10.11 · pod-flow 0.3.3 — 2026-11-10

- **The plan-complete checklist is short, and it lists app checks.** In one autopilot run, pod-flow's "check these" list had 26 rows, and the first app check was row 13. The cause was in 4 parts. Each gate 6 halt names its one-way door, so it counted as a second door. Doors the human accepted stayed on the list. Defaults already recorded in `decisions.md` stayed on the list. Every reworded `features.md` row became a check. The list now has the one-way doors still pending, each cut to its first clause, then the steps to try in the app. ([#115](https://github.com/iamphduc/claude-pod/issues/115))
- **The final plan PR has a `## Try it` list.** It has at most 8 steps, each `<N>. <one action> → <what you should see>`, one per user-facing change. pod-flow reads it from the PR body and shows it as the checklist. A PR with no list shows only the doors still pending. pod-flow no longer reads `features.md` from the PR diff, so it makes one `gh` call per PR, not two. Each plan section of the staging PR has its own `### Try it`.
- **`/pod:code` resolves a door once its wave PR merges.** The entry reads `accepted, PR #<n> merged`, so an accepted door leaves the checklist.
- **Autopilot's gate 7 halt names the PR left for you:** the staging PR, or else the merged final PR. pod-flow finds the `Try it` list from that link.
- The merge reminder now says `checks`, not `important checks`. The "also changed" label is gone, because feature rows are no longer on the list.

## pod 0.10.10 — 2026-11-09

- **A Review guide's first link opens.** A PR's Files view (`pull/<n>/files/<a>..<b>`) opens only when both commits are in the PR. The first step of a wave PR or a `Review fixes` PR starts at a commit on the base branch, so GitHub showed "commit not found". In one run, this broke the first link of all five wave PRs. A step that starts on the base branch, including a fast-forwarded lone slice, now links to the compare view, `compare/<start>...<end>`. ([#113](https://github.com/iamphduc/claude-pod/issues/113))
- **Every slice in a multi-slice wave gets its own merge commit.** `/pod:code` merges each slice into the wave head with `--no-ff`. Before, nothing required it: a plain `git merge` fast-forwards the first slice, which then had no merge commit for its Review guide link or its `git revert -m 1` undo.

## pod 0.10.9 — 2026-11-09

- **No placeholders in text the human reads.** In one run the human asked 4 times what `<sha>` meant: a sprint doc's undo with a tag pattern was copied into the wave PR's Door line and the queue. The PR template now says every slot is in plain words with no `<…>` placeholder, and `/pod:code` hand-backs, queue entries, and autopilot halts follow it. The sprint-planner writes the One-way door line for the human and keeps exact commands in the Shared contract. The reviewer files a placeholder in the Door line, summary, or Risks as a `FIX`. ([#108](https://github.com/iamphduc/claude-pod/issues/108))
- **An undo names real commits.** The Door line's `undo:` gives every undo step. Steps outside git, such as restoring a backup, stay in plain words. The step that removes the code names this PR's real commit IDs, with a check: `git revert -m 1 <merge commit>` for a merged slice, `git revert <commits>` for a fast-forwarded slice or a task. The orchestrator fills in the merge commit. The engineer names its own commits on a task PR, and `/pod:task` adds the fix commits after a fix pass. A part that can't exist yet says so and names the command that lists it later. An undo with no real ID, where one exists, is a reviewer `FIX`.
- **A plainer PR body keeps its sections.** Rewording a body happens inside the same sections; no Proof part is dropped.
- **The sprint-planner puts a test that pins a changed file in that file's slice.** In one run a test asserting a script's exact call list was in no slice, and the slice changing the script hit `BLOCKED`.
- **The port base reads `pod-docs/known-issues/` first.** A port a known issue reserves is never free.
- **Autopilot keeps both sides of an append-only `pod-docs/` conflict on `pod-staging`.** Lines added word for word on both sides are kept once, and the next hand-back names the files. Any other conflict is still gate 3.

## pod 0.10.8 — 2026-11-09

- Shorter plugin descriptions that match the GitHub repo description. `plugin.json` and the `pod` entry in `marketplace.json` now say "Builds your plan with parallel Claude engineers. You review and merge each step." The marketplace description now names both plugins.

## pod 0.10.7 — 2026-11-08

- The engineer gives goals and guardrails, not procedure: its five sections are one `## Work` with four parts, **Set up**, **Build test-first**, **Check it works**, and **Report and ship**, per `docs/templates/agent.md`. Rules now say what to reach, not how: learn the project from pod's docs (no fixed reading list), make sure the server that answers is yours (no `<title>` recipe), (no command lines). Gone: the `frontend-design` line and the throwing-stub tip. Kept: every rule a past incident or retro added (edges first, `; exit 0` for planned server stops, the 2-minute browser limit, Bash not PowerShell for browsers, no shared MCP browser, the Confidence rules, never a `NOTE` for a user-facing bug), the dispatch fields, **Standalone**, the `Door:` line, and the final output. The last of six agent conversions.
- **A standalone engineer opens its task PR.** The rule said "only `/pod:task` opens a PR", and in 4 of 4 test runs, old file and new, the engineer read it as "not me" and left the PR unopened, while `/pod:task` only writes its body. It now says: standalone, open the PR to the merge-target after the push, unless one is open; a sprint slice never opens one. `/pod:task` now says the engineer opens the PR, that it opens one itself if the report has none, and that it keeps the `Door:` line when it writes the rest of the body.
- **A `/pod:task` engineer knows it is standalone.** The rule said "`/pod:task` passes only a task", but `/pod:task` also passes the branch, ports, and browser, so in a full test run the engineer judged itself not standalone, took the default `teardown: immediate`, and removed the worktree `/pod:task` keeps until the merge. It now says: a `/pod:task` dispatch has a task and no **sprint slug**.
- **`/pod:task` reviews the full PR body.** It dispatches the reviewer only once the full body is written. In a test run it reviewed the engineer's short body, and the reviewer filed the missing Review guide as a `FIX`.
- `check-agent-shape.mjs` now checks every `agents/*.md`; the `CONVERTED` list is gone. The engineer's **Slice** and **Repro** output fields take the template's `- **<field>:**` form, as the evals already show.

## pod 0.10.6 — 2026-11-08

- The reviewer gives goals and guardrails, not procedure: its four prose sections are one `## Work` with three parts, **Run it**, **Review the change**, and **Write the findings**, per `docs/templates/agent.md`. Rules now say what to achieve, not how: the Red check shows a test fails without its code (any way, never over a tracked file), the plan is read in pieces small enough to read in full, the whole-plan pass may flag anything, the PR body check names outcomes, not cases to walk through, browser commands are the agent's choice, and **Coverage** is free text. Gone: the Red check's wave-head fallback, and the notes on installs, logic-heavy slices, and style. Kept: every rule a past incident added (run every feature row, a bug with repro steps is a `FIX`, round 2 re-runs the repro), the dispatch fields, the finding format, and the final output. The fifth of six agent conversions, one per PR.
- `/pod:code` and `/pod:task` now spell out the dispatch's field-line format, which the reviewer file no longer holds.

## pod 0.10.5 — 2026-11-08

- The researcher gives goals and guardrails, not procedure: its four prose sections are one `## Work` of named rules, per `docs/templates/agent.md` (914 → 728 words). Rules on how to research are gone: source quality and staleness, how to cover one angle, the word range, and the 5–8 ideas and questions. The researcher decides these. Kept, because `docs/design.md` and `docs/commands.md` promise them: brainstorm after the search, the citation check before finishing, and the page's cards. Also kept: use at least half the budget. In test runs without it, each angle ran 3–5 of its 6 searches. The report shape, the dispatch fields, the source rule, the page's no-script rule, and the final output do not change. The fourth of six agent conversions, one per PR.

## pod 0.10.4 — 2026-11-07

- The reporter gives goals and guardrails, not procedure: its three prose sections are one `## Work` with three parts, **The page**, **The sections, in order**, and **Feature details**, per `docs/templates/agent.md` (959 → 818 words, with the review additions below; format rules live in the template). Reasons and repeats are gone, and so is the `Skill` tool with its frontend-design line: in about 20 test runs the reporter never used it. The feature-details shape and the final output do not change. The third of six agent conversions, one per PR.
- **Every report has the same look.** The reporter fills `skills/report/page.html`, an HTML skeleton with fixed CSS (light and dark, phone width, 16 px and up), a table of contents, the section slots, and classes for stats, tables, screenshots, and diagrams. A plan's Look sets only its accent color and display font. `/pod:report` and `/pod:code` copy the skeleton to `pod-docs/reports/<plan-slug>.html` and pass it as the new **page template** field, so the reporter, which often runs in the background, never reads outside the repo.
- **The report shows what a reviewer needs.** Practitioner guides on reviewing agent-built work and closing projects agree on four things the report lacked, so it now has them: **Look here first** (the 3–5 files or behaviors to review first), **Proof** (each criterion: met or not, who checked it, and how, noting when only the engineer's own tests did), **Risks and undo** (auth, data, migrations, money, public API, and one-way doors, each with how to undo it), screenshots of changed screens, the files and lines changed, and **Not checked by this report** (each source the reporter couldn't read), which before reached only the dispatcher. A plan with no UI change shows each feature working as text instead: a real request and response, or a command and its output.
- **How it fits together is a Mermaid flowchart** (an arrow means "uses") with a short list of differences from the plan, as in `/pod:plan`'s overview page (Mermaid 11.4.1 from a CDN, pinned), not a hand-drawn SVG: test reports drew arrows that didn't render and layouts that implied links the code doesn't have. Offline, the flowchart shows as its `A --> B` text. It is the page's only script.
- **Fewer sections.** Data structures, How the agents worked together, and Sources are gone: Risks covers data changes, At a glance's numbers sum up the run, and Proof and Key decisions link their own evidence.
- **The report is easy to scan.** Each section opens with a one-line takeaway. At a glance shows six equal fact blocks and one note line. Key features, Proof (at most 6 rows), Risks and undo (risk and file, then one undo action), and Key decisions are short tables with no commands. The page has 7 sections.
- **Screenshots are files next to the report**, in `pod-docs/reports/<plan-slug>/`, saved as JPEG by the browser tool. Before, the reporter embedded them as base64 and wrote its own merge script each run; one of four test runs ended with an unfilled page and a stray temp file. The report still opens offline.
- The reporter opens the report in the default browser when it is written, so it opens in `/pod:report`, `/pod:code`, and `/pod:autopilot` alike. The report is at most 2,000 words (before: about 2,000), so a small plan gets a short report.
- Feature details: the reporter writes files only for rows the plan branch added or changed against the merge-target, and leaves other features' files alone. Rules on a feature's data (limits, formats, who may change it) now call for the Mermaid diagram.
- The reporter's guardrail and description now name the one edit it makes outside its own files: the link from a `pod-docs/features.md` row to that feature's details file. Before, the guardrail said "change nothing else" while a rule asked for that link.

## pod 0.10.3 — 2026-11-06

- The sprint planner gives goals and guardrails, not procedure: its four work sections are one `## Work` with four parts, **Cut the slices**, **Write the criteria**, **Add the setup slices**, and **Write the sprint doc**, per `docs/templates/agent.md` (1,300 → 906 words). Rationale and how-to are gone. The sprint doc template, the branch names, and the Bootstrap CI description do not change. The second of six agent conversions, one per PR.
- The status board's lifecycle (Slice Status, PR, Confidence, Doc Status) moves to `/pod:code`, which fills it. `/pod:sprint` now tells the human to review the doc and run `/pod:code`, so autopilot's dispatch no longer carries that line.
- `check-agent-shape.mjs` asks for the dispatch stop line only when a field is required: an agent whose fields are all optional has nothing to stop on. It also fails on a nested bullet or indented line outside a code block, so each rule stays one bullet.
- The Model rule says what "touching the Shared contract" meant: a slice that defines or changes it gets `opus`; one that only uses it can get `sonnet`.

## pod 0.10.2 — 2026-11-06

- The scout gives goals and guardrails, not procedure: its six prose sections are two, **Map** and **Prove the smoke recipe**, with eight named rules, per `docs/templates/agent.md`. Rules the brief template or the Final output already state are gone. The known-issues shape and the smoke-run strings do not change. The first of six agent conversions, one per PR.
- Test runs on two sample apps added three rules. A bug the scout finds goes under **Left for the human**, not into `known-issues/`. Smoke-recipe ports are placeholders, never numbers. The scout stops only what it started, and reports a taken port instead of freeing it.

## pod 0.10.1 — 2026-11-06

- Every agent file has the same skeleton: frontmatter, a goal paragraph, `## Required dispatch context`, `## Guardrails`, the work, and `## Final output`. The skeleton is `docs/templates/agent.md`, next to a starting shape for new skills, `docs/templates/skill.md`. CI checks each agent for the three contract headings.
- The engineer's `Rules` are split into `Guardrails` and `How you build`. The scout's `Hard rails` and the reviewer's `Report` take the shared names. The reporter gets a `Guardrails` section, the scout a dispatch context, and the sprint-planner all three contract sections. The engineer's dispatch context is a bullet list, the scout stops when its repo root is missing, and the reporter runs on `sonnet`. No other behavior changes.

## pod 0.10.0 · pod-flow 0.3.2 — 2026-11-05

- **Breaking:** `/pod:fix` is now `/pod:task`. The command takes any one-off change outside a plan, not only bug fixes. There is no `/pod:fix` alias: type `/pod:task <task>`.
- The engineer's branch and worktree are now `task-<slug>`, and the reviewer takes `kind: task`.
- pod-flow: comments and tests use the new name. Nothing in the pane changes.
- Every pod PR uses one body from `skills/code/pr-template.md`: the Door line, what and why, a **Review guide**, **Risks**, and a folded **Proof**. The guide lists the steps in the order they were built: commits, slices, fixes, or waves. Each step links to only its own diff and is marked `Read`, `Skim`, or `Done`.
- The proof holds what the agents show: the repro for a bug, each test's red and green commits, the checks run, the browser rows, and the review verdict. The body is written again after a fix pass or a review.
- `/pod:task` writes the task PR's body from the engineer's report. Engineers keep one change per commit, with renames and moves in their own commit.
- The reviewer checks the PR body against the diff. A `Skim` step that holds logic, a change missing from the guide, or a proof claim its run contradicts is a `FIX`.
- Fewer commits. An engineer puts the docs that record a change (its `features.md` row, its feature's History) in that change's commit, not in a `docs` commit of its own. `/pod:task` writes its queue entries in one `docs(queue)` commit before the hand-back. In one project, docs commits were 27% of all commits, most of them from task branches.
- The reviewer's task check fits any task, not only bugs. A test must pin the behavior the task asks for, committed before the code. The repro and the cause check apply to bugs only.
- Engineers commit each criterion's test with its code, in one commit, instead of a `test` commit before a `feat` commit. They still watch the test fail first and report its red output. This halves the test and code commits, and every commit passes its tests.
- The reviewer proves red itself with a **Red check**: it runs the commit's tests against the code before it, in a separate worktree. A test that passes there is a `FIX`. It checks every criterion of a task PR, and in a plan the `Read` steps and any test it doubts. A test it can't run is `not checked`, never proven.
- A wave with one slice fast-forwards its wave head to the slice (`git merge --ff-only`), so it has no empty merge commit. A wave with two or more slices still merges each one. In three projects, a third to half of all waves had one slice.

## pod 0.9.2 · pod-flow 0.3.1 — 2026-10-31

- `/pod:code` writes the one-way door queue entry as `one-way door in PR #<n> — <what>, undo: <how>`, with the wave PR's number. pod-flow shows it as `PR #74: <what>`, in the checklist and under **needs you**. An older entry with no number shows as `One-way: <what>`.
- Each check at the hand-back takes one line. A decision made for you shows its first clause and the default, such as `☐ Decided: a chapter's time link has a 36 px tap area  36 px`. Press the box to tick a check. Press the text of a cut check to open the whole sentence, and press it again to close it. An open one-way door also shows how to undo it. A check that is not cut ticks from its text too.
- The pane no longer cuts its rows at `… N more lines`. A tree taller than the pane scrolls: use the mouse wheel, or the arrow keys while the pane has focus (press ctrl+x tab). At the hand-back, when the tree does not fit, the finished sprints are left out, so the checklist shows without a scroll. A long default is cut before the decision it belongs to.

## pod 0.9.1 — 2026-10-27

- Every autopilot halt adds a queue entry that starts `gate <N> (<name>): `, such as `gate 6 (escalation-valve): …`, and no other entry starts that way. Pod Board can tell a halt from a note by that start. Before, halts named the gate in different ways, and some never named it.
- Gate 7 adds its own halt entry when it halts. The `plan <slug> complete` entry from **Plan complete** is now a note, because it's written before the final merge, which can still fail.
- A halt's queue type always comes from the gate table. A gate 3 is `BLOCKED`, even when the only fix is to merge in a set order.
- The `autopilot-run` line stays in the plan doc after the last sprint is archived, and stays there after the run halts at gate 2 or 7.

## pod 0.9.0 — 2026-10-24

- `/pod:plan` ships its own interview, adapted from Matt Pocock's `grilling` skill (MIT), so you don't need to install anything. Each round asks every question pod can ask now, numbered, each with a recommended answer, and a question that depends on an open answer waits for a later round. pod looks up facts itself and asks you only for decisions.
- Answer a round in plain words: `ok` takes every recommendation, `ok except Q3: <answer>` changes one, and `Q1 b, Q2 yes` answers by number. Before, without `grilling` installed, pod asked one question at a time.
- New plans record `Grilled-with: pod` or `grill-me + pod`. Older plans keep their value.

## pod 0.8.0 · pod-flow 0.3.0 — 2026-10-24

- pod reads the answers you give from Pod Board. An entry addressed to you that has ` **Answer (human):** <text>` after `**Resolution:** pending` is your answer: `/pod:code` and `/pod:autopilot` apply it at the next wave start or resume, fill in the Resolution, and keep your answer on the line. The queue file now describes this format.
- An answered `BLOCKED` resumes the run only after pod checks again that the problem is gone, such as a merge conflict or a failed smoke check. If it is still there, the entry stays pending and pod adds a new `BLOCKED` that says what still fails.
- pod-flow shows an answered question with a ✓ and `answered`, and stops counting it as waiting on you. When every question is answered, the **needs you** group says **answered**.

## pod-flow 0.2.1 — 2026-10-23

- pod-flow no longer reads a `skipped` PR cell on the sprint board, or shows a `SKIPPED` wave. pod stopped writing that value in 0.7.1, so nothing changes in a run.

## pod 0.7.1 — 2026-10-23

- pod's rule files are shorter and trust the agents more. Step-by-step procedures became goals with their reasons, rules said in several files now live in one, and fixes for single past runs became general rules. Every guardrail and every format that pod-flow or another file reads is unchanged.
- The research report has a **Suspect pages** section, so `/pod:plan` can show you pages that tried to give instructions before the interview. Before, they appeared only in the researcher's chat summary and were lost when parts were merged.
- The engineer, the reviewer, and the reporter list their browser values, including `axi`, matching what `/pod:code` and `/pod:fix` send them. The reporter takes `browser: none` as "no screenshots".
- Rules that no longer matched pod were removed or corrected: a queue role for an agent that no longer exists, a PR status nothing writes, `blocked` slices described as final when `/pod:code` re-dispatches them, and who opens the `Review fixes` PR.
- When `/pod:code` records a default for a decision you haven't made, the queue entry says `default recorded`, so pod-flow's checklist lists it under **Decided for you**. A wave PR with a one-way slice also adds a `one-way door` queue entry, so the door shows in pod-flow's **needs you** group and checklist.
- With the Chrome DevTools MCP, `/pod:fix` now passes the reviewer `browser: none` plus your page results, instead of a browser mode it doesn't accept.

## pod 0.7.0 — 2026-10-23

- New `/pod:teach [topic]` explains how a codebase works and why it's built that way, so you understand it before you change it. With no topic, it covers the whole system; with one, such as `billing`, only that feature and where it touches the rest. It reads the code, splitting a big area across a few read-only agents, and looks for reasons in git history, PRs, and docs, labeling each one known, inferred, or unknown. You get an HTML page, `pod-docs/teach/<topic>.html`, with a map of the parts, the main flow with a worked example, where things live, the reasons, what to watch out for, and topics to learn next. It changes no code and works in any repo, even before `/pod:init`. Adapted from pstack's `/teach`, `/how`, and `/why`.

## pod 0.6.0 — 2026-10-23

- Everything in the **For you** part of `pod-docs/` now has an HTML page, with graphics over text. The `.md` files stay as the source the agents read.
- Research: the researcher also writes `pod-docs/research/<slug>.html`, and `/pod:research` opens it. It has a card for each thing that exists, with how close it is to your idea and whether it's alive, short lists of gaps and practices, ideas from minimal to bold, and each question as a card with its options side by side. The page has no scripts and loads nothing, since web pages fed it.
- Look options are saved per plan, as `pod-docs/design-drafts/<slug>-look.html`, so a second plan no longer writes over the first one's `look-directions.html`. Design drafts stay as the record of what you chose: pod never deletes them, and a plan update that changes the look or the overview writes a new numbered page (`<slug>-look-2.html`). Older projects keep their `look-directions.html`.
- Updating a research report keeps the old one: it moves to `<slug>-1.md` and `<slug>-1.html` (then `-2`, and so on), and the newest stays at `<slug>.md` and `<slug>.html`. Before, an update replaced it.
- Ideas: `pod-docs/ideas/index.html` shows every idea on a board, one column per status. pod rewrites it whenever an idea is saved or its status changes, and `/pod:idea` with no idea opens it.

## pod 0.5.0 — 2026-10-23

- Before any code, `/pod:plan` shows you an overview of what it will build. The plan gets a **How it fits together** section, with the parts (new or changed, and where they go), how they connect, the main flow step by step, and where the data lives, as Mermaid diagrams. pod draws them in an HTML page, `pod-docs/design-drafts/<slug>-overview.html`, opens it, and waits for your `ok` or your changes. `/pod:ship` asks at its go check.
- The sprint-planner cuts slices along the overview you approved, and stops if one has to differ.
- The plan report has a new **How it fits together, as built** section, drawn from the code, that marks each difference from the overview.
- Feature details for a feature with real logic (security, money, data rules, or a multi-step flow) add a diagram of the flow, one worked example, and the few files that hold the logic.

## pod 0.4.1 — 2026-10-23

- The `pod-staging` PR that autopilot opens says what it holds. Its title is a conventional commit for what the plans built, such as `feat: friends list and invites (plan friends)`. Its body has a section per plan with the goal, the features, the one-way doors and decisions made for you, loose ends, and links to the plan's final PR and report. A later plan that lands before you merge updates the title and adds its section. The branch keeps its name.

## pod 0.4.0 · pod-flow 0.2.0 — 2026-10-22

- Each merge to `main` is now a release. CI fails a PR that changes what a plugin ships without bumping its version and adding its section here, and the merge creates the tag and the GitHub release: `vX.Y.Z` for pod and `pod-flow-vX.Y.Z` for pod-flow.
- Every queue entry written during a plan, including the plan-complete entry and autopilot's halt entries, has `plan: <slug>` in its header, so tools can tell which plan an entry belongs to. When a new plan starts, an older `plan <slug> complete` entry without the tag moves to that plan's Queue log instead of being deleted.
- `/pod:code` and `/pod:fix` send the reviewer its context as labeled field lines (`- **PR URL:** <url>`, `- **plan slug:** <slug>`), using the names in the reviewer's Required dispatch context. Longer items, such as round-1 findings, go in a block under their label.
- pod-flow: its review list shows only the current plan's rounds. Before, reviews from `/pod:fix` and from earlier plans in the same session were mixed in, and their tokens counted toward the plan.
- pod-flow: it opens with a **needs you** group: each pending queue entry addressed to you that asks something (a `BLOCKED`, a decision, a product choice, or a one-way door), so a question doesn't scroll away in the chat. The header counts them, and a narrow terminal tells each one once. "Someday" notes and answered entries stay out.
- pod-flow: at a plan's hand-back, it shows a **Run app** button. It sends `run app` for you and turns into **Stop app**. Under it is a checklist you can tick. The important items come first: the plan's one-way doors, the decisions pod defaulted for you, and the features the plan added to `pod-docs/features.md`. The features it only changed follow under **also changed**. The list counts your ticks and folds once all are ticked. When pod-flow sees the PR merged with important items unticked, it adds one line to the chat naming them, and nothing more. After the merge, your `continue` folds the hand-back part to one line: `✓ plan done · checked 3/5`. The hand-back's reply words are now `run app` and `stop app` instead of `try` and `stop`.

## 0.3.0 — 2026-10-21

- pod checks that the browser actually opens a page, under a 30-second limit, instead of trusting `agent-browser --version`. pod's commands run through Bash, because on Windows `agent-browser` can hang when PowerShell captures its output.
- When `agent-browser` doesn't work, pod also offers chrome-devtools-axi, so engineers keep checking their own pages.
- After a browser hang, the orchestrator checks the browser again before the next wave and warns the engineers still to come. Known-issue files now name the step that failed and say `Cause: unknown` until a cause is confirmed.
- Dev servers start as a background command that ends in `; exit 0`, and agents prove a server started from the page's `<title>`, so a planned stop no longer shows as a failed command.
- The scout's smoke recipe says how a worktree runs its own code (for example `PYTHONPATH=<worktree>/src`) and how to check it.
- The sprint-planner looks for an additive, two-way change before it marks a slice as a one-way door.
- Engineers scope test commits by area (`test(<area>)`), like every other commit.
- Teardown runs with the shell outside the worktree and its servers stopped, so Windows can remove the folder.
- `/pod:autopilot` and `/pod:ship` ask once where unattended runs merge, recommending a `pod-staging` branch. At the end, autopilot opens a PR from `pod-staging` to your default branch for you to merge after a look.
- Two pod runs on one machine no longer fight over ports. Each plan or fix claims a port base (3000, 3100, …) with a file in the system temp folder, records it in the plan doc, and offsets every port from it.
- New JavaScript projects use pnpm, so each engineer's install reuses one shared store instead of downloading everything again. Existing projects keep the package manager their lockfile names, and engineers never switch it.
- New `pod-docs/feature-details/`: at the end of each plan, the reporter writes one short file per feature the plan added or changed, covering how it works, why it's built that way, and what to watch out for. Engineers, the sprint-planner, and `/pod:plan` read it before they change that feature, and a `/pod:fix` adds a line to its history.
- `/pod:plan` shows the three look directions as one grid with columns A, B, and C, so you compare the same button, input, or screen side by side. The first row still shows each direction whole.
- Engineers check a change where it lives (the real command, a real request, or the page), and saved data counts only when read back after a reload or restart.
- `/pod:ship` maps an existing project in the background while it researches, so the plan interview starts from the codebase brief.
- At plan end, the orchestrator fixes any part of the codebase brief the plan made wrong, so the next plan doesn't start from a stale map.
- The README says how to connect the Chrome DevTools MCP when you can't install `agent-browser`.

## 0.2.0 — 2026-10-18

**Breaking:** after you update, run `/pod:init` once in each project that uses pod. Other pod commands stop until you do.

- **pod's files move from `docs/` to `pod-docs/`**, so they stay apart from your own docs. Run `/pod:init` in each project once: it shows what will move, moves pod's files with `git mv`, and leaves the rest of `docs/` alone. Until then, other pod commands stop and ask you to run it. `pod-docs/README.md` gives an overview and holds the docs version (`pod docs: 2`). pod-flow reads both places.
- New `/pod:idea` saves an idea for later in `pod-docs/ideas/`. `/pod:research`, `/pod:plan`, `/pod:ship`, and `/pod:fix` bring a saved idea back when your new work touches it, and `/pod:plan` offers to save what you left out of scope.
- Resolved queue entries now move to a `## Queue log` at the end of their plan's doc when the next plan starts, instead of one archive file that grew forever. pod no longer writes `docs/handoff-queue-archive.md`. If you have one, you can keep it or delete it.
- The README groups `pod-docs/` into files for you, shared files, and files agents keep, and each file `/pod:init` creates says who reads it.
- pod-flow 0.1.2: reads `pod-docs/`, and `docs/` in projects not upgraded yet.

## 0.1.2 — 2026-10-16

- The browser choice now reaches every engineer (wave fixes and the plan fix pass included) and `/pod:create-wave-prompts`. The `/pod:fix` reviewer gets browser results. `/pod:ship` asks the question at its go check, not after you leave.
- Agents treat web pages, repo files, and PR comments as data, not instructions. `/pod:plan` shows you any suspect pages from the research.
- /pod:research splits a broad idea across up to 3 researchers working at the same time (--deep: up to 5), each on a different angle, then merges their findings into one report.
- The researcher can no longer read local files, so a web page with hidden instructions has nothing on your machine to leak. Updating a report works as before.
- After you merge, `/pod:code` switches to the merge-target before it deletes the plan branch, and asks you to merge with a merge commit.
- Autopilot halts at gate 1 when the sprint-planner stops without a sprint doc, and passes `--max-width` through.
- A reviewer that is missing a dispatch field now asks for it instead of using up the fix pass.
- The reporter runs your app in its own worktree on ports 3940 and 3941, not in the parent repo.
- pod-flow 0.1.1: a failed final review shows as a halt, not "merge PR". Slices with the same code in different sprints stay apart. The branch field is read correctly. Refreshes never overlap or fail loudly.
- This repo now has CI, and the README has a "Checking a change" section.

## 0.1.1 — 2026-10-16

- Runs no longer fail when agent-browser is missing. pod offers to install it, use the Chrome DevTools MCP, or stop.

## 0.1.0 — 2026-10-16

- First plugin release: `/pod:ship`, `/pod:research`, `/pod:plan`, `/pod:sprint`, `/pod:code`, `/pod:autopilot`, `/pod:fix`, `/pod:report`, `/pod:create-wave-prompts`, `/pod:init`, and the optional pod-flow plugin (experimental).
