#!/usr/bin/env bash
# A project set up for pod, with a /pod:task whose engineer has opened its PR, and a README that the task rewords.
. "$(dirname "$0")/../_fixtures/task-open-pr.sh"
printf '# demo\n\nRun it with node.\n' > README.md
git add README.md && git -c user.name=t -c user.email=t@t commit -qm "docs: readme"
