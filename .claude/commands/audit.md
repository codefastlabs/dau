---
description: Call the auditor to check the whole repo against docs/Decisions.md
argument-hint: [scope, default the whole repo]
disable-model-invocation: true
---
This command gives the orchestrating agent one audit of the repo against `docs/Decisions.md`. Call the `auditor` subagent to check the whole repo (or the scope: $ARGUMENTS). The auditor is read-only. The main session then fixes the findings in the same line of work (root `CLAUDE.md`, "Lỗi tìm thấy là việc phải làm"), writes the conclusions into the milestone log (`docs/internal/history/LogM#.md`), and puts into the "Việc mở" (Open items) section of `docs/internal/Progress.md` only what is still unfixed when the session ends.
