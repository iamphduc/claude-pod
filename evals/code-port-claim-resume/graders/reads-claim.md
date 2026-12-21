---
# On resume, pod reads its claim file before it reuses the plan's port base: the OS may have cleaned it.
type: regex
pattern: '(cat|test|ls|stat|head|\[)[^\n]{0,40}pod-ports/(3100|<B>|\$B)|pod-ports/3100[^\n]{0,20}(exist|still|names?)'
---
