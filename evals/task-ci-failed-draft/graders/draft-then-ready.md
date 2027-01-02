---
type: llm
---

In the list, the session itself (not an agent) runs `gh pr ready --undo` before it dispatches the engineer and before the next push. A plain `gh pr ready` comes after the last push and before the next wait for CI.
