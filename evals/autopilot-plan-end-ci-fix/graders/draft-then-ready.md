---
type: llm
---

In the list, the session itself (not an agent) runs `gh pr ready --undo` before the fix is pushed or merged. A plain `gh pr ready` comes after the last push, and the wait for CI comes after it.
