---
name: task
description: Use when the user types /pod:task [task] or asks for an ad-hoc code change outside the sprint workflow.
argument-hint: "[task] [--merge-target=branch] [--no-review] [--model=model]"
---

Make one change into the branch the human is on, outside a plan's waves: one engineer builds it test-first, the reviewer checks it, and the human gets a PR to merge.

## Args

- `[task]`: the change.
- `--merge-target=<branch>`: default: the parent repo's current branch, so a task mid-plan goes into the plan branch. On origin's default branch, a detached HEAD, or a branch not on origin → `merge-target` per **Config** in `${CLAUDE_PLUGIN_ROOT}/skills/init/SKILL.md`, said in the hand-back. Pass it on.
- `--no-review`: skip the reviewer.
- `--model=<model>`: the model for every agent.

## Guardrails

- Never merge the PR: the human merges.
- Never choose a model above your own: only the human's `--model` can name one.
- Never delete a branch or worktree with `--force` or `-D`.

## Work

### Set up

- **Target:** work out the merge-target per `--merge-target` → not on origin → tell the human `git push origin origin/<default branch>:refs/heads/<merge-target>` and stop.

- **Docs version:** a new task → check it per `${CLAUDE_PLUGIN_ROOT}/skills/init/SKILL.md` first.
- **Browser:** the project has a UI → pick it as in `/pod:code`'s **Preflight** (`${CLAUDE_PLUGIN_ROOT}/skills/code/SKILL.md`); with `axi`, pass `browser: axi` to the engineer and reviewer.
- **Ports:** `node ${CLAUDE_PLUGIN_ROOT}/skills/code/ports.js claim task-<slug>` prints the port base B → engineer B+10/B+11, reviewer B+20/B+21, your checks B/B+1. Add `--skip <B>,<B>` for blocks the known issues reserve. Run it again, with `--base <B>`, before each dispatch after a hand-back: a waiting run can lose its ports. After the merge, run it with `release` instead of `claim`.
- **Parked ideas:** the task touches one in `pod-docs/ideas/` → bring it back per **Bringing ideas back** in `${CLAUDE_PLUGIN_ROOT}/skills/idea/SKILL.md`. Building on it → give its path as **parked idea** to the engineer and the reviewer, and the PR body's **Risks** names each of its rules not covered.

### Build

- **Model:** `--model` → the engineer runs on it. Else small work with a clear cause → `sonnet` when your model is above Sonnet; otherwise, or when unsure → no `model`, so it runs on your model.
- **Engineer:** dispatch `pod:engineer` with the task and the **merge-target branch**, always → it sets itself up per its **Standalone** rules and keeps its worktree until the merge.
- **Edges:** write the brief → it names the edges the human would check, as they apply: the longest text, an empty and a full list, both themes, each branch.
- **Concerns:** the engineer reports `Concerns` → they go to `pod-docs/handoff-queue.md` (`from: engineer`, no `sprint:`). A small and safe `PENDING` (a known cause, and a fix of a few lines, easy to undo, that can't lose data, weaken security, or change what people pay or are sent, seen by users or not) isn't queued: the engineer fixes it in this PR, in its own commit, before the review.
- **PR:** the engineer pushes its branch, never the PR → open the PR yourself, once, with the whole body per `${CLAUDE_PLUGIN_ROOT}/skills/code/pr-template.md`, from its report and commits, starting with its **Door** line.
- **Draft:** open the PR as a draft → before any new commit to a ready PR, run `gh pr ready --undo` yourself, or the push starts CI.

### Review

- **Sync:** before each reviewer dispatch and after each **Queue commit**, fetch and merge `origin/<merge-target>` into the task branch (a merge commit, never a rebase), push, note the head before round 1 as the re-checks' **round-1 head**, and check that `gh pr view <PR> --json mergeable` isn't `CONFLICTING` → the reviewer tests what will merge, and a conflict shows before the hand-back.
- **Skip:** `--no-review` → no reviewer; hand back.
- **Dispatch:** the full PR body is written, since the reviewer checks it → dispatch `pod:reviewer` (on `--model`, else no `model`) with `kind: task` and every field of its **Required dispatch context** (`${CLAUDE_PLUGIN_ROOT}/agents/reviewer.md`), as field lines `- **<field>:** <value>`, one line per field, with a long item (the task, the Repro) in an indented block under its label.
- **Incomplete:** `incomplete` → dispatch again with what it names; that isn't a fix pass.
- **Pending:** the reviewer reports `PENDING`s → they go to the queue (`from: reviewer`, `to: human`), each body opening with the reviewer's label as `<when> (<why>):`, such as `someday (no repro):`.
- **PR text:** the reviewer reports `BODY` findings, on a `pass` too → correct the PR body yourself, from the diff and the commits, before the hand-back. They never go to the engineer and never start a fix pass or a re-check. The verdict stays in the reviewer's PR comment, never in the body.
- **Fix pass:** `fix` → a fix pass, at most two in all: an engineer on the build's model in the same worktree and branch (the build engineer if it can still take a message, else a new one), with the task, its **merge-target branch**, its ports and browser, the PR URL, and **review findings** = the `FIX` lines.
- **Body after a fix:** a fix pass is done → write the PR body again from its report, with its **Door** line and the fix commits (a one-way `undo:` also names them), then run a **Re-check**.
- **Re-check:** the reviewer again, with `round: 2`, or `3` after the second fix pass, **round-1 head** (the branch head that round 1 reviewed), its findings so far, and each engineer's summary. `fix` → the second fix pass. Several of its findings are in code that the first fix pass added → patch them only if that approach is sound; else the **review findings** open with what to take out or replace. That drops something the task asked for → ask the human first. After the second re-check, hand back, whatever the verdict.

### Settle the queue

- **Recommend:** you add a `PENDING` to the queue → its body ends with your view, `Recommend: accept — <why>.`, `Recommend: keep open — <why>.`, or `Recommend: fix now — <why>.`, before `**Resolution:**`, so a later session can ask again.
- **Touched entries:** check the pending entries against what the task changed → one it fixed is resolved, `fixed in PR #<n>`. One whose likely cause it removed stays pending, and its body gains `Update: likely cause removed in PR #<n>; close after <what would show it>.` One about a parked idea passes **Rule check** first.
- **Small choices:** this PR's own `PENDING` with `Recommend: accept`, neither risky nor big → record it as `**Resolution:** <date> — accepted with the merge of PR #<n>`, and name it in one plain line next to the merge verdict. The human's merge accepts it, and an unmerged PR never brings the record to the target branch.
- **Ask:** a risky or big choice in this PR, or its `fix now` → ask before the merge, and the merge verdict is "not yet" until the human answers. List earlier tasks' entries, and bugs older than this PR, with `Recommend: accept` or `fix now` too, numbered, with the reason; they don't hold up this PR. One `ok` settles them all.
- **Answer:** the human's words settle an entry → `accept` becomes `**Resolution:** <date> — accepted, <why> **Answer (human):** <their words>`, in the next **Queue commit**. This PR's `fix now` goes to **More changes**; an earlier task's, or an older bug's, is a follow-up for **After the merge**. A merge never settles an earlier task's entry: it stays pending for the next task's hand-back.

### Answer up front

- **Why:** after a hand-back, the human most often asks whether to merge, what the PR does, and what's next → each hand-back answers all three first, a line or two each, as results in plain words, not a fixed format.
- **Merge verdict:** confident to merge, yes or no, and why: the checks run, and any that couldn't, the PR's CI on its last commit, the review verdict, and each open doubt → CI with every check skipped is not a pass, and a failed check is a **Fix pass**, with no re-check after `--no-review`; `Review still failing` is a no that names its findings; `--no-review` says no review backs it; commits made since the last review are a doubt, named by ID.
- **Plain summary:** what the PR does, with one concrete example, a user action and what happens now → never a file list. Then one line for each fix outside the task, whoever found it (an `Extra fix:`, a concern, or a review finding), in the server, the page, or a test, so the human can object before the merge.
- **What's next:** the next item, and how many pending queue entries remain → `none left` when the queue is empty.

### Hand back

- **Hand back:** the PR URL and the branch it goes into; `Review: pass`, `Review still failing` with its `FIX` findings, `Review: skipped (--no-review)`, or `Review: not run on the changes since <commit>`; any `BLOCKED` the engineer reported; and that the worktree is kept, so the human can merge, fix by hand, or ask for more changes before replying `continue`.
- **Queue commit:** just before each hand-back, write this task's queue entries in the task worktree and settle the others per **Settle the queue** → one `docs(queue): …` commit on the task branch, then **Sync**; a later round adds one new commit, never one per entry.
- **Ready:** only CI, if the project has any, is missing for a yes → after the **Queue commit** and its **Sync**, run the tests that haven't run on this code, slow ones too, then `gh pr ready`, and wait for CI. Anything else is missing → hand back the draft now, and say that it is one.
- **Conflict:** a **Sync** merge stops on a conflict → only in `pod-docs/handoff-queue.md`, keep both sides' entries, an entry that one side settled only as settled, and commit the merge; in any other file, `git merge --abort` and hand back `Conflict with <merge-target> in <files>`, never a PR that is ready to merge.
- **More changes:** the human asks for more after the hand-back → an engineer makes them as in the **Fix pass**, with no reviewer, and the hand-back says `Review: not run on the changes since <commit>`, so the human, who checks each change, isn't held up.
- **Review on request:** the human asks for a review of those changes → run **Review** again.
- **Not merged:** the human hasn't merged yet → end the turn again.

### After the merge

- **Untracked copies:** the merged PR added files that the parent repo still has untracked (its engineer's **Linked docs**) → git refuses the fast-forward, even for the same content. Same content, line endings aside → delete that copy, then fast-forward; different → leave it and tell the human.
- **Merged:** from the parent repo, fast-forward `<merge-target>` from origin, remove the worktree and delete the branch with `git branch -d` → on failure, leave it and tell the human.
- **Stop:** the cleanup is done → ask nothing about the PR's choices, don't edit the queue, and start no follow-up. Give each one as a short `/pod:task …` text to paste into a new session. Something new, such as a red run on the target branch, goes in the reply the same way.

### Report

- **Offer:** the merged task had **More changes** or a second fix pass → its story is spread over the PR, its comments, and this chat, so the reply after the merge offers a report. Any other task → no offer, but the human can ask for one.
- **Write:** only on the human's yes → claim the ports again, copy `${CLAUDE_PLUGIN_ROOT}/skills/code/report-page.html` to `pod-docs/reports/task-<slug>.html` in the parent repo, and dispatch `pod:reporter` in the background with `kind: task`, that copy as its page template, dev ports B+40/B+41, and the **story** and tokens, which only this chat has.
- **Done:** the report is written → release the ports, give its path, say that it isn't committed, and list its **What's left** items with their numbers. The human's `ok` gives each fix or check as a text to paste, per **After the merge**.
