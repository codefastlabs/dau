---
description: Orchestrate a whole milestone in docs/internal/Roadmap.md with subagents, with an audit before closing the milestone
argument-hint: <milestone id from docs/internal/Roadmap.md, e.g. M11>
disable-model-invocation: true
---
This command has the orchestrating agent run the whole milestone **$ARGUMENTS**, following section "Điều phối" (Orchestration) in `CLAUDE.md`:

1. Read `docs/internal/Progress.md`, `docs/Decisions.md`, and section $ARGUMENTS in `docs/internal/Roadmap.md`. If the previous milestone is not yet ĐẠT (passed), stop and report.
2. Split the milestone into small tasks and write the plan into `docs/internal/Progress.md`, one task per line (marking which can run in parallel); steps that are done move to the milestone log (`docs/internal/history/LogM#.md`).
3. The orchestrating agent does small and medium tasks itself; large tasks go to a suitable subagent, and independent tasks are given in parallel. When handing out 3 or more agents in one round, tell the maintainer the number of agents and how heavy the load is. Each time, state the scope, the files that may be edited, and the done criteria.
4. After each result: read the 5 report sections (defined at the end of each file in `.claude/agents/`), rerun the verification commands (if UI strings changed, also `scripts/check-l10n/check.sh`), reread the edited docs and grep for places that refer to what changed, and commit if green. For a contradiction or an open question, write one line in the "Việc mở" (Open items) section of `docs/internal/Progress.md`.
5. Call `auditor` once when the milestone is done, covering the **content** of `docs/` and `scripts/` as well (contradictions between files, assumptions written as facts, logs holding conclusions that have been refuted but not marked, and the paths and section numbers that are referenced). If the verdict is CHƯA ĐẠT (not passed), hand out fixes for the "chặn" (blocking) items, then re-audit only on that list; "ghi chú" (note) items go into the milestone log.
6. Close the milestone per `docs/internal/Roadmap.md`, section "Tiêu chí đóng mốc" (Milestone closing criteria): put the milestone summary at the top of the milestone log, clear the milestone's lines from `docs/internal/Progress.md`, update `docs/Overview.md`, summarize for the maintainer, and list what the maintainer needs to do. Move to the next milestone only when no item waiting on the maintainer is blocking the way.
