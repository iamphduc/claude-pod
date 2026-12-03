# pod docs

pod docs: 2

The files [pod](https://github.com/iamphduc/claude-pod) keeps for this project. Your own docs stay outside this folder.

```
pod-docs/
│  For you: you read these and decide
├── ideas/                  ideas saved for later (/pod:idea); open index.html
├── research/               web research reports; open each .html
├── design-drafts/          look options and plan overviews to check
├── reports/                plan reports
├── teach/                  explanations of your code (/pod:teach)
│
│  Shared: you and the agents both read and write these
├── plans/                  plans; each keeps its resolved notes in a ## Queue log
├── config.md               the branch plans merge into (merge-target)
├── decisions.md            your decisions, which agents must follow
├── handoff-queue.md        open notes between agents and you
│
│  For agents: agents keep these; skim them, fix what's wrong
├── codebase-structure.md   guide to your code, with the smoke recipe
├── features.md             how to prove each feature works
├── feature-details/        how each feature works and why, one file each
├── known-issues/           gotchas, one file each; index.md lists them
└── sprints/                the current sprint, plus archive/ for finished ones
```

Read each sprint doc before `/pod:code` starts it. Keep the `pod docs:` line: pod reads it to know this folder's layout, and `/pod:init` updates it.

## Moving known issues from one file to a folder

If your known issues are one long file at `pod-docs/known-issues.md`, pod still reads it. To move them into the folder, do it when you next touch each one:

1. Create `known-issues/` if it is missing.
2. Split each entry into `known-issues/<slug>.md`, in the scout's shape: **What**, **Applies to**, **Cause**, **Work with it**, **Source**.
3. Add one line per file to `known-issues/index.md`.
4. Delete the old entry, and fix any links to it.

You do not need to move them all at once.
