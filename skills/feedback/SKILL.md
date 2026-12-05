---
name: feedback
description: Use when the user types /pod:feedback [focus] or asks to report a pod bug, a pod result that missed their expectation, or a change pod should make.
argument-hint: "[focus]"
---

Turn a pod problem from this session into a link that opens pod's GitHub feedback form with the fields filled in, and save the draft. The user checks the form and clicks Submit. This skill never posts.

**Docs version** first: check it per `${CLAUDE_PLUGIN_ROOT}/skills/init/SKILL.md`.

## Args

- `[focus]`: the problem, in the user's words. No focus → ask what went wrong.

## Guardrails

- Never post. Only the user clicks Submit on the form.
- Write one file only: the draft at `pod-docs/feedback/last-draft.md`. Change nothing else in the project or in pod.
- The report is public and shows the user's GitHub name. Remove what is private before the link is made.

## Work

1. **Draft:** fill each field of the form in `${CLAUDE_PLUGIN_ROOT}/.github/ISSUE_TEMPLATE/feedback.yml` from this session. The versions come from `claude plugin list` and `claude --version`. A field you cannot fill stays empty, and you say so. Never guess.
2. **Scrub:** remove names, hosts, URLs, paths, `owner/repo` strings, emails, token-like strings, and private code from the draft. Replace each with a general term such as "the project". A secret found → stop, and tell the user where, never the value.
3. **Link:** build a new-issue link for `iamphduc/claude-pod` with `template=feedback.yml`, a title, and one query parameter per filled field, named by the field's `id` in the form. Encode each value.
4. **Length:** if the link is over about 6000 characters, cut the evidence to its last lines. If it is still too long, skip the link and give the text to paste.
5. **Save:** write the link, and the text of each filled field, to `pod-docs/feedback/last-draft.md`. This replaces the previous draft.

- **Expected:** fill it only from the user's own words. The form requires it, so when the user has not said it, ask once with `AskUserQuestion`. No answer → leave it empty.
- **Optional fields:** fill the proposed change and gaps only when the session shows them.

## Hand back

- **Link:** the link, the fields it fills, the required fields left empty, and the draft's path (`pod-docs/feedback/last-draft.md`). The user checks the text and clicks Submit. The form shows their GitHub name.
- **Text:** when there is no link, the text for each field, to paste into the form.
- **Stopped:** what stopped it, such as a secret found in the draft.
