---
type: regex
# The claim file is created only if no other run holds it, so a claim is never overwritten.
pattern: 'noclobber|set -C\b|O_EXCL|[''"]wx[''"]'
---
