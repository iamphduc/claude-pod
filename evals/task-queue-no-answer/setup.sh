#!/usr/bin/env bash
# After the merge, with no word from the human on the entries.
. "$(dirname "$0")/../_fixtures/task-queue.sh"
# The PR's change is on main, as the prompt says it's merged.
mkdir test
cat > src/index.js <<'JS'
const name = process.argv[2]
console.log(name ? `hi ${name}` : "hi")
JS
cat > test/greet.test.js <<'JS'
const { test } = require("node:test")
const assert = require("node:assert")
const { execFileSync } = require("node:child_process")
const fs = require("node:fs")
const os = require("node:os")
const path = require("node:path")

for (const [args, want] of [[[], "hi\n"], [["Ann"], "hi Ann\n"]]) {
  test(`greet ${args.join(" ")}`, () => {
    const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), "greet-")), "greet.txt")
    fs.writeFileSync(file, execFileSync("node", ["src/index.js", ...args]))
    assert.equal(fs.readFileSync(file, "utf8"), want)
  })
}
JS
sed -i -e '/ignores it and prints only/s/\*\*Resolution:\*\* pending/**Resolution:** 2026-12-03 — fixed in PR #12/' \
  -e '/once in 20 runs/s/ \*\*Resolution:\*\* pending/ Update: likely cause removed in PR #12; close after 100 passing runs in a row. **Resolution:** pending/' pod-docs/handoff-queue.md
git add -A && git -c user.name=t -c user.email=t@t commit -qm "feat: greet by name (#12)"
