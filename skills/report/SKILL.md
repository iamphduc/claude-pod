---
name: report
description: Use when the user types /pod:report or asks to report a pod bug, or a pod result that missed their expectation.
argument-hint: "[focus]"
---

Turn a pod problem from this session into a filled-in bug report on pod's GitHub form. The user checks the form and clicks Submit. This skill never posts.

## Args

- `[focus]`: the problem, in the user's words. No focus → ask what went wrong.

## Guardrails

- Never post. Only the user clicks Submit on the form.
- Change nothing in the project or in pod.
- The report is public and shows the user's GitHub name. Remove what is private before the link is made.

## Work

1. **Draft:** fill each field of `.github/ISSUE_TEMPLATE/bug.yml` from this session: the pod version (`claude plugin list`), the Claude Code version (`claude --version`), what happened, what was expected, the steps to reproduce, and the logs. A field you cannot fill stays empty, and you say so. Never guess.
2. **Scrub:** remove names, hosts, URLs, paths, `owner/repo` strings, emails, token-like strings, and private code from the draft. Replace each with a general term such as "the project". A secret found → stop, and tell the user where, never the value.
3. **Link:** build a new-issue link for `iamphduc/claude-pod` with `template=bug.yml`, a title, and one query parameter per filled field. Encode each value.
4. **Length:** if the link is over about 6000 characters, cut the logs to their last lines. If it is still too long, skip the link and give the text to paste.

- **Command:** the link does not fill the Command dropdown. Name the command in the text, and the user picks it on the form.

## Hand back

- **Link:** the link, the fields it fills, and the steps left: pick the Command, check the text, click Submit.
- **Text:** when there is no link, the text for each field, to paste into the form.
- **Stopped:** what stopped it, such as a secret found in the draft.
