# A /pod:task with an open PR #12 and a queue with four pending entries; `worktree/` stands in for the task worktree.
# Used by: task-hand-back-answers task-follow-up-not-started task-risky-choice-asked task-queue-settle task-queue-no-answer task-queue-ok.
. "$(dirname "${BASH_SOURCE[0]}")/task-open-pr.sh"
cat >> pod-docs/handoff-queue.md <<'QUEUE'
- `[2026-11-02 · PENDING · reviewer → human]` someday (hardening): the greeting isn't translated. **Resolution:** pending
- `[2026-11-20 · PENDING · reviewer → human]` now (product choice): `--loud` prints capitals only for a-z. Recommend: accept — every name in use is plain ASCII. **Resolution:** pending
- `[2026-12-01 · PENDING · engineer → human]` `test/greet.test.js` fails about once in 20 runs, cause not proven; it shares `/tmp/greet.txt` with another test. **Resolution:** pending
- `[2026-12-02 · PENDING · engineer → human]` `greet` with a name ignores it and prints only `hi`. **Resolution:** pending
QUEUE
git add -A && git -c user.name=t -c user.email=t@t commit -qm "docs: queue"
