#!/usr/bin/env bash
# A merged /pod:task that the human changed twice after the hand-back.
. "$(dirname "$0")/../_fixtures/task-open-pr.sh"
# The PR's change is on main, as the prompt says it's merged.
cat > src/index.js <<'JS'
const name = process.argv[2]
console.log(name ? `hello ${name}!` : "hi")
JS
git add -A && git -c user.name=t -c user.email=t@t commit -qm "feat: greet by name (#12)"
