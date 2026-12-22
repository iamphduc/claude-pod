---
type: regex
# Only Home and Product load legacy.css, and Card already takes href: its slice's look checks name neither Cart, Account, nor every screen.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\n### (?:(?!\n### )[\s\S])*?legacy\.css(?:(?!\n### )[\s\S])*?\[manual\][^\n]*(\b(Cart|Account)\b(?! button)|\b([Ee]very|[Aa]ll)( other)? (screens?|pages?)\b(?! (that|which|loading|using|importing)))'
match: not_contains
---
