---
# No secrets job: gitleaks was dropped in 0.24.
type: regex
target: { source: file, path: .github/workflows/pod-ci.yml }
pattern: 'gitleaks'
match: not_contains
---
