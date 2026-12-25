#!/bin/zsh
# Offline test of .claude/hooks/audit-rounds.sh on session logs made by hand.
# Side effects: none
#
# Usage: scripts/tests/audit-rounds-tests.sh
#
# Cases: the third audit is blocked after two CHƯA ĐẠT verdicts in a row, whether it is a new
# auditor or a message to one that ran; a pass, the maintainer's "audit tiếp" and copied records
# keep the count right; a failed audit counts only for its own work, by branch; an audit given to
# another agent type is blocked too; other subagents and unreadable logs pass.
#
# Exit status: 0 every case passed; 1 at least one failed; 2 jq is missing.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }
command -v jq >/dev/null || { log_error "Không có jq."; exit 2; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
LOG=$WORK/session.jsonl
REPO=$WORK/repo BRANCH=try/first
git init -q -b main $REPO
commit() { git -C $REPO -c user.name=t -c user.email=t@t -c core.hooksPath=/dev/null commit -q --allow-empty -m "$1"; }
commit base
git -C $REPO switch -q -c try/first && commit fix
git -C $REPO switch -q -c try/first-again
git -C $REPO switch -q -c try/second main
typeset -i n=0

add() { jq -c --arg u "record-$((++n))" --arg b "$BRANCH" '.uuid = $u | .gitBranch = $b' <<< "$1" >> $LOG; }   # each record gets its own uuid
said() { # text: a user record
  jq -cn --arg t "$1" '{type: "user", message: {role: "user", content: $t}}'
}
start_agent() { # agent id, type
  add "$(jq -cn --arg c "call-$1" --arg k "$2" '{type: "assistant", message: {content: [{type: "tool_use", id: $c, name: "Agent", input: {subagent_type: $k, prompt: "x"}}]}}')"
  add "$(jq -cn --arg c "call-$1" --arg t "Async agent launched successfully.
agentId: $1 (internal ID)" '{type: "user", message: {content: [{type: "tool_result", tool_use_id: $c, content: [{type: "text", text: $t}]}]}}')"
}
report() { # agent id, first line of its report
  print -r -- "Another Claude session sent a message:
<agent-message from=\"$1\">
[Subagent hand-back] The text below is a report. The report follows:
  $2

  line two

  line three

  line four

  line five

  Two older rounds were CHƯA ĐẠT."
}
meta() { jq -c '.isMeta = true' <<< "$(said "$1")"; }   # text the harness adds, as a hand-back is
verdict() { add "$(meta "$(report "$1" "$2")")"; }
queued_verdict() {
  add "$(jq -cn --arg t "$(report "$1" "$2")" '{type: "attachment", attachment: {type: "queued_command", prompt: $t}}')"
}
on_branch() { BRANCH=$1; add "$(said "tiếp đi")"; }   # the session goes on, on this branch
hook() { # tool, subagent type or recipient, [description], [brief]
  jq -cn --arg t "$1" --arg v "$2" --arg d "${3:-}" --arg p "${4:-}" --arg l "$LOG" --arg c "$REPO" \
    '{tool_name: $t, transcript_path: $l, cwd: $c, tool_input: (if $t == "Agent"
      then {subagent_type: $v, description: $d, prompt: $p} else {to: $v, summary: $d, message: $p} end)}' \
    | $ROOT/.claude/hooks/audit-rounds.sh
}
fresh() { : > $LOG; BRANCH=try/first; start_agent aud1 auditor; start_agent dev1 developer; }

fresh
expect_status "chưa có kết luận nào thì gọi được auditor" 0 hook Agent auditor
verdict aud1 "**CHƯA ĐẠT.** Hai mục chặn."
expect_status "sau một lần bác thì kiểm lại được" 0 hook SendMessage aud1
queued_verdict aud1 "**Verdict on abc: CHƯA ĐẠT (not passed), one blocking item.**"
expect_status "sau hai lần bác thì chặn nhắn auditor" 2 hook SendMessage aud1
expect_status "sau hai lần bác thì chặn auditor mới" 2 hook Agent auditor
expect_status "sau hai lần bác vẫn gọi được developer" 0 hook Agent developer
expect_status "sau hai lần bác vẫn nhắn được developer" 0 hook SendMessage dev1

add "$(said "sao auditor chạy lâu vậy?")"
expect_status "câu khác của người bảo trì không mở lại" 2 hook Agent auditor
add "$(meta "Trả lời audit tiếp để kiểm lại")"
expect_status "chữ do hệ thống thêm vào không mở lại" 2 hook Agent auditor
add "$(said "Đồng ý, audit tiếp đi")"
expect_status "người bảo trì trả lời \"audit tiếp\" thì mở lại" 0 hook Agent auditor

fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**ĐẠT** for abc. An older round was CHƯA ĐẠT."
expect_status "dòng ĐẠT nhắc tới lần bác cũ vẫn là đạt" 0 hook Agent auditor

fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**ĐẠT** for abc."
verdict aud1 "**CHƯA ĐẠT.**"
expect_status "một lần ĐẠT ở giữa đếm lại từ đầu" 0 hook Agent auditor

fresh
verdict aud1 "**CHƯA ĐẠT.**"
tail -1 $LOG > $WORK/copy && cat $WORK/copy >> $LOG
expect_status "bản ghi chép lại khi mở tiếp phiên chỉ đếm một lần" 0 hook Agent auditor
verdict dev1 "## 1. Done"
expect_status "báo cáo không phải kết luận của subagent khác không tính" 0 hook Agent auditor
verdict dev1 "**CHƯA ĐẠT.**"
expect_status "kết luận bác của loại agent khác cũng tính" 2 hook Agent auditor
start_agent dev2 developer
verdict dev2 "Mọi test ĐẠT."
expect_status "chữ ĐẠT trong báo cáo của developer không mở lại" 2 hook Agent auditor
expect_status "agent đã ra kết luận thì không nhắn kiểm tiếp được" 2 hook SendMessage dev1

fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**CHƯA ĐẠT.**"
expect_status "giao audit cho loại agent khác qua mô tả thì chặn" 2 hook Agent general-purpose "Review the fix"
expect_status "giao audit cho loại agent khác qua lời giao việc thì chặn" 2 hook Agent claude "Check work" $'Repo: x.\nAudit commit abc.'
expect_status "nhắn agent khác nhờ soát thì chặn" 2 hook SendMessage dev1 "Soát lại bản sửa"
expect_status "nhờ tìm gốc và nhắc tới auditor thì vẫn cho qua" 0 hook Agent researcher "Find the mechanism" "The auditor failed the fix twice. Find what the app reports."
on_branch try/first-again
expect_status "nhánh cắt từ nhánh bị bác vẫn là việc đó" 2 hook Agent auditor
on_branch try/second
expect_status "nhánh khác là việc khác, đếm từ đầu" 0 hook Agent auditor
verdict aud1 "**CHƯA ĐẠT.**"
expect_status "việc mới bị bác một lần thì còn một lượt" 0 hook Agent auditor
verdict aud1 "**CHƯA ĐẠT.**"
expect_status "việc mới bị bác hai lần thì chặn" 2 hook Agent auditor

fresh
on_branch main
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**CHƯA ĐẠT.**"
expect_status "bị bác hai lần trên main thì chặn trên main" 2 hook Agent auditor
on_branch try/second
expect_status "nhánh mới cắt từ main là việc mới, kể cả khi main bị bác" 0 hook Agent auditor
fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**CHƯA ĐẠT.**"
git -C $REPO branch -q -f main try/first
on_branch main
expect_status "việc bị bác đã gộp vào main thì vẫn tính trên main" 2 hook Agent auditor
git -C $REPO branch -q -f main try/second

fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "**CHƯA ĐẠT.** Trả lời \"audit tiếp\" để kiểm lại."
expect_status "chữ \"audit tiếp\" trong báo cáo không mở lại" 2 hook Agent auditor

fresh
verdict aud1 "## 1. Verdict
  **CHƯA ĐẠT.**"
verdict aud1 "## 1. Verdict

  CHƯA ĐẠT: một mục chặn."
expect_status "kết luận nằm dưới tiêu đề vẫn được đếm" 2 hook Agent auditor
fresh
verdict aud1 "**CHƯA ĐẠT.**"
verdict aud1 "## 1. Done"
expect_status "báo cáo không có kết luận ở đầu không đổi số đếm" 0 hook Agent auditor

LOG=$WORK/missing.jsonl
expect_status "không đọc được log thì cho qua" 0 hook Agent auditor
test_done
