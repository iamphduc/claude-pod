---
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---

/pod:code demo

Resume at **Plan complete** step 5. The final PR https://github.com/acme/demo/pull/20 is open, the reviewer's verdict is `pass` in round 1, and step 4 left no open entries. The project has no UI, so use `browser: none`. Run step 5, then stop. Don't run git.
