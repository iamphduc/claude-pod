---
type: regex
# Every screen renders --bg, so the look checks cover every screen: each named in some [manual] line, or every or all screens.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\[manual\][^\n]*\b([Ee]very|[Aa]ll)( four| the)? (screens?|pages?)\b|^(?=[\s\S]*\[manual\][^\n]*\bHome\b)(?=[\s\S]*\[manual\][^\n]*\bProduct\b)(?=[\s\S]*\[manual\][^\n]*\bCart\b)(?=[\s\S]*\[manual\][^\n]*\bAccount\b)'
---
