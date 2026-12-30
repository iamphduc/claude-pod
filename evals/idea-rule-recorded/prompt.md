---
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill]
---

/pod:idea Every route returns an `X-Request-Id` header, so support can trace a failed call. Slug: request-ids. New routes must do this from now on. Changing the routes we already have waits until the current release is out, and it's worth building once support gets more than a few tickets a week.
