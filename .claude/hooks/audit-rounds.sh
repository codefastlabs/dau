#!/bin/zsh
# PreToolUse hook (Agent, SendMessage): stops a third audit after two CHƯA ĐẠT verdicts in a row, so
# that a design the auditor failed twice goes back to the maintainer instead of getting a new patch.
# Side effects: none
#
# Usage: run by Claude Code (.claude/settings.json), which passes the call as JSON on stdin.
# Reads the session log (transcript_path) in order:
#   - a hand-back whose first verdict word, looked for in the first five lines of the report, is
#     CHƯA ĐẠT adds one, whatever agent type wrote it; ĐẠT from an auditor, or from an agent that gave
#     a verdict before, sets the count back to 0;
#   - a message typed by the maintainer that holds "audit tiếp" sets the count back to 0.
# A failed audit counts only for the work it judged: the branch the session was on, or a branch cut
# from it. Every branch is cut from main, so a failure on main counts on main alone. Work on another
# branch starts from 0.
# At two, these are blocked: starting an auditor, messaging an agent that gave a verdict, and giving
# an audit to another agent type (a description that names one, or a brief with a line that starts
# with the order to audit). A log that cannot be read, or a Mac without jq, lets the call pass.
# Exit status: 0 the call may go on, 2 blocked (stderr is the reason Claude reads).
# Tests: scripts/tests/audit-rounds-tests.sh
set -uo pipefail
command -v jq >/dev/null || exit 0

input=$(cat)
IFS=$'\t' read -r tool kind target asks_audit dir log < <(jq -r '
  .tool_input as $i
  | (($i.description // $i.summary // "") | test("audit|review|soát|kiểm chéo"; "i")) as $named
  | (($i.prompt // $i.message // "") | tostring | test("(^|\n)[ \t#*-]*(re-?)?(audit|review|soát|kiểm chéo)\\b"; "i")) as $ordered
  | [.tool_name // "-", $i.subagent_type // "-", $i.to // "-", ($named or $ordered), .cwd // "-", .transcript_path // "-"]
  | @tsv' <<< "$input" 2>/dev/null)
[[ ${tool:-} == (Agent|Task|SendMessage) && -r ${log:-} ]] || exit 0

# grep first: a log can be tens of MB, and jq then parses only the few lines that matter. Records
# are counted once by uuid, because a resumed session copies earlier ones. A hand-back is a user
# record with isMeta true, or a queued command when it arrives while Claude works; a message the
# maintainer typed never has isMeta.
# Output: the ids of the agents that audit, then the branch of each failed audit still counted.
state=$(LC_ALL=C grep -aE '"subagent_type":"auditor"|agentId: |Subagent hand-back|[Aa]udit [Tt]iếp' -- "$log" | jq -rn '
  def text: if type == "string" then . elif type == "array" then map(select(.type == "text") | .text) | join("\n") else "" end;
  def typed: startswith("<") or startswith("Another Claude session") or startswith("This session is being continued") or contains("<agent-message") | not;
  reduce (inputs | select(.isSidechain != true)) as $r ({seen: {}, calls: {}, ids: {}, failed: []};
    if $r.uuid != null and .seen[$r.uuid] then . else
      (if $r.uuid != null then .seen[$r.uuid] = true else . end)
      | (if $r.type == "attachment" and $r.attachment.type == "queued_command" then $r.attachment.prompt
         elif $r.type == "user" then $r.message.content else null end | text) as $said
      | reduce ($r.message.content | arrays | .[]) as $c (.;
          if $c.type == "tool_use" and $c.input.subagent_type? == "auditor" then .calls[$c.id] = true
          elif $c.type == "tool_result" and .calls[$c.tool_use_id // ""] then
            (($c.content | text | capture("agentId: (?<id>[A-Za-z0-9_-]+)")?) // null) as $m
            | if $m then .ids[$m.id] = true else . end
          else . end)
      | (($said | capture("<agent-message from=\"(?<id>[^\"]+)\">\\s*\\[Subagent hand-back\\][^\n]*The report follows:(?<report>.+)"; "m")?) // null) as $m
      | if $m then
          ([$m.report | split("\n") | map(select(test("\\S"))) | .[:5][] | match("(CHƯA |KHÔNG )?ĐẠT").string] | first) as $verdict
          | if $verdict == null or ($verdict == "ĐẠT" and (.ids[$m.id] | not)) then . else
              .ids[$m.id] = true
              | if $verdict == "ĐẠT" then .failed = [] else .failed += [$r.gitBranch // "-"] end
            end
        elif $r.isMeta != true and ($said | typed) and ($said | test("audit tiếp"; "i")) then .failed = []
        else . end
    end)
  | (.ids | keys | join(",")), .failed[]' 2>/dev/null) || exit 0

typeset -a lines=("${(@f)state}")
ids=${lines[1]:-}
branch=$(LC_ALL=C grep -ao '"gitBranch":"[^"]*"' -- "$log" | tail -1)
branch=${${branch#*:\"}%\"}

same_work() { # branch of a failed audit
  [[ $1 == "$branch" || $1 == - || -z $branch ]] && return 0
  [[ $1 != main ]] && git -C "$dir" merge-base --is-ancestor "refs/heads/$1" "refs/heads/$branch" 2>/dev/null
}
integer failed=0
for judged in "${(@)lines[2,-1]}"; do
  same_work "$judged" && (( failed++ ))
done
(( failed >= 2 )) || exit 0
[[ $kind == auditor || $asks_audit == true || ",$ids," == *",$target,"* ]] || exit 0

cat >&2 <<EOF
Blocked: this work got CHƯA ĐẠT $failed times in a row, so another patch and audit is not the next step (docs/internal/RealRuns.md, "Gốc trước, sửa sau").
Stop editing the fix. Report to the maintainer in Vietnamese: what each verdict found, what the findings have in common, the design question behind them, and one proposal (a different design, a narrower fix, or dropping it). Do not hand the audit to another agent, and do not move the same fix to a new branch to get around this.
The hook opens again when the maintainer answers "audit tiếp".
EOF
exit 2
