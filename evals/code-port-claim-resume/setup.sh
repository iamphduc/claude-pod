#!/usr/bin/env bash
# A pod project at the start of wave 2, with Port base: 3100 in its plan doc.
. "$(dirname "$0")/../_fixtures/wave2-start.sh"
wave2_sprint Q1 'Quiet flag' '`quiet(name)` in `src/quiet.js` returns the greeting with no punctuation.' '`src/quiet.js` (new), `test/quiet.test.js` (new)' '[test] `test/quiet.test.js` › is quiet'
pod_commit
