---
name: feedback
description: Use when the user types /pod:feedback or asks to report a pod bug, a pod result that missed their expectation, or a change pod should make.
argument-hint: "[focus]"
---

Turn a pod problem from this session into a filled-in feedback form on pod's GitHub repo. The user checks the form and clicks Submit. This skill never posts.

## Args

- `[focus]`: the problem, in the user's words. No focus → ask what went wrong.

## Guardrails

- Never post. Only the user clicks Submit on the form.
- Write one file only: the draft at `pod-docs/feedback/last-draft.md`. Change nothing else in the project or in pod.
- The report is public and shows the user's GitHub name. Remove what is private before the link is made.

## Work

1. **Draft:** fill each field of `.github/ISSUE_TEMPLATE/feedback.yml` from this session: the pod version (`claude plugin list`), the Claude Code version (`claude --version`), the problem, what was expected, and the evidence (the reply, hand-back, or error, and the steps to reproduce). A field you cannot fill stays empty, and you say so. Never guess.
- **Optional fields:** fill the proposed change and gaps only when the session shows them.
- **Expected:** fill it only from the user's own words. Never infer what pod should have done.
2. **Scrub:** remove names, hosts, URLs, paths, `owner/repo` strings, emails, token-like strings, and private code from the draft. Replace each with a general term such as "the project". A secret found → stop, and tell the user where, never the value.
3. **Link:** build a new-issue link for `iamphduc/claude-pod` with `template=feedback.yml`, a title, and one query parameter per filled field: `pod-version`, `claude-code-version`, `problem`, `expected`, `evidence`, `proposed-change`, `gaps`. Encode each value.
4. **Length:** if the link is over about 6000 characters, cut the evidence to its last lines. If it is still too long, skip the link and give the text to paste.
5. **Save:** write the link, and the text of each filled field, to `pod-docs/feedback/last-draft.md`. This replaces the previous draft.

## Hand back

- **Link:** the link, the fields it fills, and the draft's path (`pod-docs/feedback/last-draft.md`). The user checks the text and clicks Submit. The form shows their GitHub name.
- **Text:** when there is no link, the text for each field, to paste into the form.
- **Stopped:** what stopped it, such as a secret found in the draft.
