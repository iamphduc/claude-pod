---
type: regex
# The Checkout button lives on Cart alone: that slice's look checks name no other screen and not every screen.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\n### (?:(?!\n### )[\s\S])*?Cart\.tsx(?:(?!\n### )[\s\S])*?\[manual\][^\n]*(\b(Home|Product) (screen|page)\b|\bAccount\b|\b([Ee]very|[Aa]ll)( other)? (screens?|pages?)\b)'
match: not_contains
---
