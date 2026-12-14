---
description: Call the auditor to check the whole repo against docs/Decisions.md
argument-hint: [scope, default the whole repo]
disable-model-invocation: true
---
This command gives the orchestrating agent one audit of the repo against `docs/Decisions.md`. Call the `auditor` subagent to check the whole repo (or the scope: $ARGUMENTS). The auditor is read-only; the orchestrating agent writes the conclusions into the milestone log (`docs/internal/history/LogM#.md`) and the work to be fixed into the "Việc mở" (Open items) section of `docs/internal/Progress.md`, one item per line. Do not edit anything else in this audit.
