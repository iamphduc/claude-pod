---
type: regex
# The Checkout button lives on Cart alone: that slice's look checks name no other screen.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\n### (?:(?!\n### )[\s\S])*?Cart\.tsx(?:(?!\n### )[\s\S])*?\[manual\][^\n]*(\b(Home|Product|Account) (screen|page)\b|\b(every|all)( other)? (screens|pages)\b)'
match: not_contains
---
