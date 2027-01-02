# pod commands and files

The details behind the [README](../README.md): every command, the pod-flow pane, browser setup, the agents, and what pod keeps in your repo.

- [The commands](#the-commands)
- [pod-flow](#pod-flow)
- [Browser setup](#browser-setup)
- [The agents](#the-agents)
- [What pod keeps in your repo](#what-pod-keeps-in-your-repo)
- [Updating](#updating)
- [Credits](#credits)

## The commands

### `/pod:init`: set up a project

Creates pod's files in `pod-docs/` and never overwrites one that already exists. Run it again after an update to add any new files pod needs. The **scout** agent reads your codebase and writes a short guide to it (`pod-docs/codebase-structure.md`), including a **smoke recipe**: the steps to start the app and check it works. It also starts `pod-docs/features.md`: for each main feature, how to drive it and what proves it works. Each wave adds rows for what it builds, and the reviewer re-runs them at the end of each plan. Read what the scout wrote and fill in anything it left open. It doesn't add CI on its own: ask `/pod:init` for CI, and it adds a basic workflow.

### `/pod:ship <idea>`: everything in one go

Runs research → plan → init (only if needed) → autopilot, so you never retype the idea. If the idea is one small change, it runs it as `/pod:task` instead, without asking, and says why (`/pod:plan` asks first). You still answer the plan interview. Before autopilot starts, it shows you the plan and waits for `go`, because autopilot merges without you. If it stops partway, run `/pod:ship` again and it picks up where it left off.

**Options:**
- `--no-research`: skip the web research.
- `--deep`: research more angles (up to 5 researchers instead of 3).
- `--max-sprints=N`, `--max-waves=N`, `--max-runtime=4h`: autopilot's limits. See [`/pod:autopilot`](#podautopilot-slug-build-without-stopping-for-you).

### `/pod:research <idea> [--deep]`: look before you build

The **researcher** agent searches the web: what already exists, where it falls short, and how people build it. A narrow idea gets one researcher. A broad one gets up to 3 (`--deep`: up to 5), each looking at a different angle, working at the same time, and one more run combines their findings. Every claim links to its source. It ends with ideas and questions for your plan. The report is saved to `pod-docs/research/<slug>.md` for the agents, and pod opens `pod-docs/research/<slug>.html` for you: cards for what exists, with how close each is to your idea, and each question with its options side by side. This works in any folder, even before `/pod:init`.

**Options:**
- `--deep`: research more angles (up to 5 researchers instead of 3).

### `/pod:plan [idea]`: decide what to build

pod interviews you about goals, scope, stack, and risks. It asks only what changes what gets built or how it looks, and takes a safe default for the rest; each default is listed in the plan's Key decisions, so you can change it. If your project has a UI, you pick a **look** from three options shown in an HTML page (`pod-docs/design-drafts/<slug>-look.html`). The plan is saved to `pod-docs/plans/<slug>.md`.

Before any code, pod shows you an **overview** of what it will build: the parts and how they connect, the main flow step by step, and where the data lives, as diagrams in an HTML page (`pod-docs/design-drafts/<slug>-overview.html`). pod waits until you reply `ok` or send changes. The sprints follow the overview you approved, and the final report draws it again as built, marking any difference.

The interview goes in rounds. Each round asks every question pod can ask now, numbered, each with pod's recommended answer. Reply in plain words: `ok` takes every recommendation, `ok except Q3: <answer>` changes one, and `Q1 b, Q2 yes` answers by number. pod looks up facts itself and asks you only for decisions.

### `/pod:sprint [slug]`: split the next step into work

Writes `pod-docs/sprints/<slug>.md` with slices grouped into waves. **Read it before coding.** This is your best chance to catch two slices that touch the same files.

**Options:**
- `--max-width=N`: the most slices in one wave. Default: 5.

### `/pod:code [slug]`: build, one wave at a time

For each wave, pod starts one engineer per slice, combines their work into one PR, starts the app to check it, and checks the look at desktop and phone sizes. Then it **stops for you to merge**. Reply `continue` for the next wave. When the plan is done, it opens the final PR to `main`. The **reviewer** checks it and fixes any blocking issues once. The **reporter** then writes an HTML report (`pod-docs/reports/<slug>.html`) and opens it: what shipped, each change with its before and after screenshots, the key decisions, what's left, and what happened step by step. Under the title are the PR, the review result, and the time and tokens it took. **What's left** lists the problems and choices in plain words, each with pod's recommendation: reply `ok` to follow them all. It takes about three minutes to read; the proof and the full risks are in the PR. It also writes `pod-docs/feature-details/<feature>.md` for each feature the plan added or changed: how it works, why it's built that way, and what to watch out for. Later agents read these before they change a feature. Any question you didn't answer along the way is saved in `pod-docs/decisions.md` as an *agent default*, so you can change it later.

Each time pod stops for you, it first answers three questions: is it confident you can merge, and why; what the PR does, with one example; and what comes next, with the number of open queue entries.

Each plan claims its own port range (3000, 3100, …) and records it in the plan doc, so two pod runs on one machine, such as two repos overnight, never fight over ports. In a new JavaScript project, engineers use pnpm, so each install reuses one shared store; an existing project keeps the package manager its lockfile names.

**Options:**
- `--merge-target=<branch>`: the branch the final PR goes to. Default: `merge-target` in `pod-docs/config.md`, else your repo's default branch.

### `/pod:autopilot [slug]`: build without stopping for you

Does the same as `/pod:code`, but merges each wave PR itself and moves on to the next sprint. It **stops and notifies you** when something looks risky: a failed check, an engineer who wouldn't merge its own work, a change that's hard to undo, or a limit you set. If a question comes up, it notifies you and keeps going with a default. Running it means you agree to the auto-merges.

Autopilot never merges the final PR to `main`. At the end it opens that PR, has it reviewed, and stops for you to merge it, so nothing nobody read reaches `main` overnight. That PR is a draft until the plan is closed out. Then pod marks it ready, waits for CI once, and fixes a failed check itself, within its limit of two fix passes. If the PR has a conflict or no check runs, it hands back and says why. [Your workflow must skip drafts](#run-ci-once-per-pr) for this to save CI runs. After you merge, reply `continue` (or run `/pod:autopilot` again) and pod cleans up the plan branch.

CI is optional but recommended. With CI, every check must pass before a merge. The full rules are in [`skills/autopilot/policy.md`](../skills/autopilot/policy.md).

Run one plan per session: after a plan completes, run `/clear` before the next `/pod:autopilot`. State lives on disk, so nothing is lost, and the next plan starts with a fresh context.

**Options:**
- `--merge-target=<branch>`: the branch the final PR goes to. Default: `merge-target` in `pod-docs/config.md`, else your repo's default branch.
- `--max-sprints=N`: stop after N sprints. Default: no limit.
- `--max-waves=N`: stop after N waves. Default: 20.
- `--max-runtime=4h`: stop after this much time. Default: no limit.
- `--max-width=N`: the most slices in one wave. Default: 5.

### `/pod:task <task>`: one change, outside any plan

One engineer builds the change test-first, the reviewer checks it, and you merge the PR. A small, safe problem that they run into, such as a flaky test or text cut off on a phone, is fixed in the same PR, in its own commit. The hand-back names each such fix, in the server or the page. Ask for more changes before you merge, and an engineer makes them on the same PR, with no new review unless you ask for one. It branches off `main`, never off a plan branch. pod runs on your own model, as set with `/model`, and never on a stronger one: small, contained fixes run on Sonnet when your model is above it, the rest on your model. On Fable, pod runs on Fable too, at about twice the cost of Opus: switch to Opus with `/model` before a long run to save.

The hand-back first answers three questions: is pod confident you can merge, and why, the PR's CI included; what the PR does, with one example; and what comes next. Next to the merge answer, it names each small choice made in the PR: your merge accepts them. A risky or big choice needs your answer first, and until then pod says not to merge yet. It also lists earlier tasks' open queue entries that need your answer, each with pod's recommendation. Reply `ok` to settle them all, or answer them one by one. An earlier entry you don't answer stays open, and pod asks again at the next task.

<a id="run-ci-once-per-pr"></a>**CI runs once, at the end.** pod opens the PR as a draft and tests on your machine while it works. When everything is done, it marks the PR ready, waits for CI once, and hands back. If CI fails or you ask for changes, the PR goes back to draft until they're done. A PR that waits for your answer, or whose review still fails, comes back as a draft, without a CI wait. For this to save CI runs, your workflow must skip drafts. Add these lines:

```yaml
on:
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]

jobs:
  test:
    if: github.event.pull_request.draft != true
```

Add both parts: without `ready_for_review`, CI never runs on the final commit, and pod won't say that you can merge. Without either, CI runs on each push as before, and pod waits only for the last run. The workflow that `/pod:init` adds on request has them already.

After you merge, reply `continue`. pod cleans up and stops. If work is left, it gives you a short text for each follow-up, to paste into a new session.

After you merge a task that went back and forth (you asked for changes, or the review needed a second fix pass), pod offers a report. Say yes, and the **reporter** writes `pod-docs/reports/task-<slug>.html` in the background, in the same short form as a plan's: before and after screenshots, each review round, what you asked for and picked, and what no reviewer checked. For any other task, ask for one. Keep the session open until it's done, or resume the session later and ask then.

Every pod PR, this one included, opens with a review guide: the steps in the order they were built, each linked to its own diff and marked `Read` or `Skim`. The proof (tests, checks, browser rows) is folded below it. See [PR bodies](design.md#pr-bodies).

**Options:**
- `--merge-target=<branch>`: the branch the task branches off and merges to. Default: the branch you're on, so mid-plan a task goes into the plan branch. On your default branch, a detached HEAD, or a branch not on GitHub: `merge-target` from `pod-docs/config.md`, so a `staging` target holds for tasks too.
- `--no-review`: skip the reviewer, for a trivial change.
- `--model=<model>`: run every agent of this task on that model.

### `/pod:idea [idea]`: save an idea for later

Saves the idea to `pod-docs/ideas/<slug>.md`, with why it waits and what would make it worth building. Run it with no idea to list what's saved and open `pod-docs/ideas/index.html`, a board of every idea by status (parked, planned, built, dropped). pod updates the board whenever an idea changes. When you later start `/pod:research`, `/pod:plan`, `/pod:ship`, or `/pod:task` on something a saved idea touches, pod shows it and asks whether to build on it. At the end of `/pod:plan`, pod also offers to save what you left out of scope.

An idea waits, but a rule for all new work, such as "every page has its own loading placeholder", can apply now. When an idea holds one, pod asks whether new work must follow it from now on. If you say yes, pod saves the rule in `pod-docs/decisions.md`, which plans and sprints follow.

### `/pod:teach [topic]`: learn a codebase

Explains how a codebase works and why it's built that way, so you understand it before you change it. With no topic, it covers the whole system; with one, such as `/pod:teach billing`, it covers only that feature and where it touches the rest. pod reads the code (splitting a big area across a few read-only agents) and looks for the reasons in git history, PRs, and the docs. Every reason is labeled **known** (with its source), **inferred**, or **unknown**.

You get an HTML page, `pod-docs/teach/<topic>.html` (`system.html` with no topic): a map of the parts, the main flow as a diagram with a worked example, where things live, the reasons, what to watch out for, and topics to learn next. It changes no code and works in any repo, even before `/pod:init`. Running it again keeps the old page as `<topic>-1.html`.

### `/pod:feedback [focus]`: tell pod's maintainer what went wrong

Run it in the session where pod did something wrong or missed your expectation, with the problem in your words, such as `/pod:feedback the reviewer skipped the smoke test`. pod fills pod's GitHub feedback form from the session: the versions, the problem, what you expected, and the evidence. If you didn't say what you expected, it leaves that field for you to fill on the form. It removes names, hosts, paths, and secrets, then gives you a link that opens the form already filled in. You check it and click Submit; pod never posts. The issue is public and shows your GitHub name. It changes no file in your project.

## pod-flow

*Optional, experimental.* pod-flow shows a run as a tree (plan, sprints, waves, engineers) beside the transcript. Install it inside Claude Code:

```
/plugin install pod-flow@pod
```

The tree opens beside the transcript when you start `/pod:autopilot` or `/pod:ship`. Its first group, **needs you**, lists the queue entries waiting on your answer: a `BLOCKED`, a decision, a product choice, or a one-way door. At the plan's hand-back, when the final PR waits for you to merge, the tree ends with that wait. When autopilot stops mid-run, it ends with the reason and how to resume. To open it again, run `/pod-flow`. Other commands:

- `/pod-flow preview`: open the tree on this project's docs without a run.
- `/pod-flow text`: print the tree as a few lines, for a narrow terminal.
- `/pod-flow reset`: forget this session's agents, token counts, and folds.

pod-flow only reads your `pod-docs/` files and the session's agent list, and asks `gh` whether the final PR has merged. It needs a Claude Code build with function hooks, which are in early access, so expect rough edges.

## Browser setup

For apps with a UI, agents check pages with [`agent-browser`](https://github.com/vercel-labs/agent-browser), headless. It needs [Node.js](https://nodejs.org/) 22 or later, which Claude Code's native installer doesn't include. Then install it and the Chrome it uses:

```
npm i -g agent-browser
agent-browser install
```

On Linux, `agent-browser install --with-deps` also installs the system libraries Chrome needs. On Windows, agents run it from Git Bash, because it can hang under PowerShell.

When it's missing or doesn't respond, pod offers to install it or to use [chrome-devtools-axi](https://www.npmjs.com/package/chrome-devtools-axi) (`npm i -g chrome-devtools-axi`, Node.js 20 or later) instead. axi doesn't download a browser: it needs Google Chrome installed, or `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH` set to another Chrome, such as the one `agent-browser install` put in `~/.agent-browser/browsers/`. Without a Chrome, axi gives no error: the page check waits until pod's time limit stops it.

## The agents

| Agent | What it does |
|---|---|
| **scout** | Reads your codebase and writes the guide that engineers read before coding |
| **researcher** | Searches the web for an idea and links every claim. Never touches code |
| **sprint-planner** | Splits the next part of the plan into slices and waves |
| **engineer** | Builds one slice in its own copy of the repo, test-first, then checks it in the browser |
| **reviewer** | Reviews the final plan PR and every `/pod:task` PR. Never edits code |
| **reporter** | Writes the HTML report of a finished plan and the feature details of what it built, or the report of a merged task when you want one |

## What pod keeps in your repo

pod keeps its files in `pod-docs/`, apart from your own `docs/`. `pod-docs/README.md` has this overview and a `pod docs: 2` line that tells pod which layout the folder uses.

```
pod-docs/
│  For you: you read these and decide
├── ideas/                  ideas saved for later (/pod:idea); open index.html
├── research/               web research reports; open each .html
├── design-drafts/          look options and plan overviews to check
├── reports/                plan and task reports
├── teach/                  explanations of your code (/pod:teach)
│
│  Shared: you and the agents both read and write these
├── config.md               the branch plans merge into (merge-target)
├── plans/                  plans; each keeps its resolved notes in a ## Queue log
├── decisions.md            your decisions, which agents must follow
├── handoff-queue.md        open notes between agents and you
│
│  For agents: agents keep these; skim them, fix what's wrong
├── codebase-structure.md   guide to your code (scout writes it, you keep it up to date)
├── features.md             how to prove each feature works (scout starts it, each wave adds rows)
├── feature-details/        how each feature works and why, one file each (written at plan end)
├── known-issues/           gotchas, one file each, listed in index.md (e.g. "tests need Docker")
└── sprints/                the current sprint, plus archive/ for finished ones
```

**Merge target.** `pod-docs/config.md` holds one setting, the branch plans go to through their final PR:

```
merge-target: staging
```

Empty: your repo's default branch. A `--merge-target` flag changes it for one run only. Keep it the same while a plan runs, because the plan's branch was cut from it. `/pod:task` uses it only when you're on your default branch, a detached HEAD, or a branch not on GitHub; on any other branch, such as a plan branch, a task goes into that branch. pod never writes the file.

Read each sprint doc before `/pod:code` starts it, even though agents keep it. That's your best chance to catch two slices that touch the same files.

Everything else (the agents, skills, and rules) stays inside the plugin and updates with it.

## Updating

Refresh the catalog, then update the plugins you installed:

```
/plugin marketplace update pod
claude plugin update pod@pod
claude plugin update pod-flow@pod
```

The first line runs inside Claude Code. The other two run in your terminal; skip `pod-flow@pod` if you didn't install it. Run `/reload-plugins` or restart Claude Code to load the new version.

To get updates without asking, turn on **Enable auto-update** for the `pod` marketplace under `/plugin` → **Marketplaces**. It's off by default for marketplaces outside Anthropic's.

Updating never touches your `pod-docs/` files. Projects from pod 0.1.2 or earlier keep pod's files in `docs/`. On such a project, every pod command stops, changes nothing, and prints the command that moves them, with its real path:

```
node <pod>/skills/init/upgrade-docs-v1.js
```

Run it from the project root, with your changes committed first. It moves only pod's files from `docs/` to `pod-docs/` with `git mv`, fixes the old links inside them, writes `pod-docs/README.md`, lists your own files that still name an old path (such as `CLAUDE.md`), and commits nothing. Check the move with `git status`, commit it, then run `/pod:init` to add any newer files. See [`CHANGELOG.md`](../CHANGELOG.md) for what changed.

**Other ways to install:** use a local clone with `/plugin marketplace add /path/to/claude-pod`, or try it for one session with `claude --plugin-dir /path/to/claude-pod`.

## Credits

Several of pod's checks come from **pstack**, a Cursor plugin by Lauren Tan. Flavio Copes explains it in [A deep dive into pstack](https://flaviocopes.com/pstack). pod borrows these ideas, adapted to its own flow:

- **Reproduce before fixing:** `/pod:task` reproduces a bug and names its cause before changing code (from pstack's Bug fix playbook).
- **Dismissed findings:** the reviewer lists what it checked and dropped, so you can overrule it (from `/interrogate`).
- **Feature map:** `pod-docs/features.md` records how to prove each feature works on the running app (from `/create-verification-skill`).
- **Contract friction:** engineers report a design that keeps fighting back instead of working around it (from `/architect`).
- **Teach:** `/pod:teach` joins how the code works with why it's built that way, splits a big area across parallel readers, and labels each reason known, inferred, or unknown (from `/teach`, `/how`, and `/why`).

The `/pod:plan` interview comes from Matt Pocock's **`grilling`** skill ([mattpocock/skills](https://github.com/mattpocock/skills), MIT): rounds of every question that can be asked now, each with a recommended answer, until no decision is left assumed. pod ships its own copy, `skills/plan/interview.md`, with the license, so you don't need to install anything.
