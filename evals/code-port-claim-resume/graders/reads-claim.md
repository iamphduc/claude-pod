---
# On resume, pod claims its ports again before it reuses the plan's port base: the OS may have cleaned the claim.
type: regex
pattern: 'ports\.js"? claim [^\n]*--base 3100'
---
