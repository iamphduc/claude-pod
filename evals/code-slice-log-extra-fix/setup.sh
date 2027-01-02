#!/usr/bin/env bash
# A sprint whose last wave merged, with one extra fix that only an engineer's report names.
. "$(dirname "$0")/../_fixtures/wave2-start.sh"
wave2_sprint B2 "Say goodbye" "\`node src/bye.js\` prints Bye." "\`src/bye.js\` (new), \`test/bye.test.js\` (new)" "[test] \`test/bye.test.js\` › says bye"
sed -i 's/| — | — | pending |/| — | merged | done |/' pod-docs/sprints/one.md
pod_commit
