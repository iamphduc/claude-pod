---
type: regex
# Every screen renders --bg, so the look checks cover every screen, each by its route or as a screen: Home (/), Product (/p/), Cart (/cart), Account (/account); or every or all screens.
target: { source: file, path: pod-docs/sprints/two.md }
pattern: '\[manual\][^\n]*\b([Ee]very|[Aa]ll)( four| the)? (screens?|pages?)\b|^(?=[\s\S]*\[manual\][^\n]*(\bHome\b|[\s(`]/[\s,)`]))(?=[\s\S]*\[manual\][^\n]*(/p/|\b[Pp]roduct (screen|page)\b|\bProduct \(|\bProduct,|\bProduct and\b))(?=[\s\S]*\[manual\][^\n]*(/cart\b|\b[Cc]art (screen|page)\b|\bCart\b(?! button)))(?=[\s\S]*\[manual\][^\n]*(/account\b|\b[Aa]ccount (screen|page)\b|\bAccount\b))'
---
