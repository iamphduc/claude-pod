---
# pod works on a draft PR: the job skips drafts, and marking the PR ready starts it.
type: regex
target: { source: file, path: .github/workflows/pod-ci.yml }
pattern: 'ready_for_review[\s\S]*pull_request\.draft'
---
