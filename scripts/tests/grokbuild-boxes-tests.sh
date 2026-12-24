#!/bin/zsh
# Offline test of scripts/selftest/typing/apps/grokbuild-boxes.sh: the temporary project, how each cell reads its box back, and the page pause.
# Side effects: none
#
# Usage: scripts/tests/grokbuild-boxes-tests.sh
#
# Nothing is opened or typed: the helpers of typing/run.sh are replaced by functions that write
# down their calls, and the page pause is tried on a process this test starts.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
source $ROOT/scripts/selftest/typing/apps/grokbuild-boxes.sh

CALLS=$WORK/calls; BOX=""; KEYS=""; app=project
note() { print -r -- "$*" >> $CALLS; }
osascript() { :; }
sleep() { :; }
front_ok() { :; }
wait_until() { while [[ $1 == -* ]]; do shift 2; done; shift; "$@"; }
grokbuild_cli() { print -r -- true; }
stopped() { return 1; }
select_dau() { note select; }
type_keys() { note type; }
shot_window() { :; }
front_window_name() { print -r -- "Grok Build"; }
copy_all() { print -r -- "$BOX"; }
no_result() { note "no_result"; }
guarded() { print -r -- "10 20"; }
POINTER=true
# The file as ⌘S leaves it; nothing when the keys went elsewhere.
IN_FILE=""
send_keys() {
  note "keys $3"
  [[ "$3" != *'{cmd+s}{wait'* ]] || print -rn -- "$IN_FILE" > "$GB_FILE"
}
ran() { # cell box-text text-in-the-file
  : > $CALLS; app=$1; BOX="$2"; IN_FILE="${3:-}"; rm -rf $WORK/$1; OUT="$(run_$1)"
}

gb_project
expect_eq "dự án tạm có một commit" "$(git -C $GB_DIR rev-list --count HEAD)" 1
expect_eq "tệp mẫu trống" "$(wc -c < $GB_FILE | tr -d ' ')" 0
expect_eq "tệp chưa commit, để ô lời commit hiện ra" "$(git -C $GB_DIR status --short)" "?? ghi-chu.md"
expect_eq "commit không mang tên người dùng máy" "$(git -C $GB_DIR log -1 --format='%an <%ae>')" "dau <dau@localhost>"

ran grokbuildfind "Hôm nay "
expect_eq "chữ của ô được trả về" "$OUT" "Hôm nay "
expect_eq "mở ô trước rồi mới gõ" "$(sed -n '1p;3p' $CALLS | tr '\n' '|')" "keys {cmd+f}|type|"
ran grokbuildcommit "Hôm nay " "Hôm nay "
expect_eq "phím rơi vào tệp thì không có kết quả" "$OUT|$(grep -c no_result $CALLS)" "|1"
ran grokbuildfile "Hôm nay " "Hôm nay "
expect_eq "ô mở tệp trả về chữ của tệp" "$OUT" "Hôm nay "
ran grokbuildfile "Hôm nay " ""
expect_eq "chữ không nằm trong tệp thì không có kết quả" "$OUT|$(grep -c no_result $CALLS)" "|1"
ran grokbuildeditorchat ""
expect_eq "gõ trong tệp, sang ô chat, rồi mới gõ câu đo" \
  "$(grep -v 'cmd+1\|cmd+s' $CALLS | tr '\n' '|')" \
  "select|keys chieeuf nayf hocj baif |keys {wait:500}{cmd+l}{wait:1500}|type|keys {cmd+a}{wait:100}{delete}|"
KEYS='nayf {cmd+l}ddi'; ran grokbuildeditorchat ""
expect_eq "phím đo có sẵn ⌘L thì không gửi thêm phím nào trước nó" \
  "$(grep -v 'cmd+1\|cmd+s' $CALLS | tr '\n' '|')" "select|type|keys {cmd+a}{wait:100}{delete}|"
KEYS=""
CHAT_KEYS="-"; ran grokbuildeditorchat ""; CHAT_KEYS=""
expect_eq "CHAT_KEYS vào ô chat trước khi gõ trong tệp" \
  "$(grep -v 'cmd+1\|cmd+s' $CALLS | head -5 | tr '\n' '|')" \
  "keys {cmd+l}{wait:1500}|select|keys -|select|keys chieeuf nayf hocj baif |"
ran grokbuildeditorchat "chiều này học bài đi " "chiều này học bài đi "
expect_eq "⌘L không rời tệp: không có kết quả" "$OUT|$(grep -c no_result $CALLS)" "|1"
ran grokbuildagentsfile "Hôm nay " "Hôm nay "
expect_eq "cửa sổ Agents: chữ của tệp được trả về" "$OUT" "Hôm nay "
ran grokbuildagentsfile "Hôm nay " ""
expect_eq "cửa sổ Agents không gõ vào tệp: không có kết quả" "$OUT|$(grep -c no_result $CALLS)" "|1"
KEYS='ddi{return}'; ran grokbuildagentsfile ""
expect_eq "cửa sổ Agents: có Return thì không gõ gì" "$(grep -c '^type' $CALLS)|$(grep -c no_result $CALLS)" "0|1"
KEYS='nayf {cmd+l}ddi'
ran grokbuildagentsfile "đi " "này "
expect_eq "cửa sổ Agents: phím có ⌘L thì đọc lại ô chat rồi xoá" "$OUT|$(grep -c 'delete' $CALLS)" "đi |1"
ran grokbuildagentsfile "này đi " "này đi "
expect_eq "cửa sổ Agents: ⌘L không rời tệp thì không có kết quả" "$OUT|$(grep -c no_result $CALLS)|$(grep -c 'delete' $CALLS)" "|1|0"
KEYS=""
expect_eq "không phím nào ngoài terminal là Return" \
  "$(sed '/^run_grokbuildterm/,/^}/d' $ROOT/scripts/selftest/typing/apps/grokbuild-boxes.sh | grep -c '{return}')" 0

# The report of a stopped cell must not turn on the screen reader mode of a running Grok Build.
source $ROOT/scripts/selftest/typing/app-report.sh
GROKBUILD_ID=com.example.grokbuild
osascript() { print -r -- "$*" >> $WORK/ax; cat >> $WORK/ax 2>/dev/null </dev/stdin; }
mdfind() { :; }
: > $WORK/ax; app_report $GROKBUILD_ID </dev/null >/dev/null 2>&1
expect_eq "báo cáo về Grok Build không bật AXManualAccessibility" "$(grep -c AXManualAccessibility $WORK/ax)" 0
: > $WORK/ax; app_report com.example.other </dev/null >/dev/null 2>&1
expect_eq "báo cáo về app khác vẫn hỏi cây trợ năng" "$(grep -c AXManualAccessibility $WORK/ax)" 1

unfunction sleep
/bin/sleep 30 & page=$!
gb_renderers() { print -r -- $page; }
BUSY_MS=100; BUSY_PERIOD=200
gb_pause_loop </dev/null >/dev/null 2>&1 & pauser=$!
seen=0
for i in {1..40}; do [[ "$(ps -o stat= -p $page)" == T* ]] && { seen=1; break; }; sleep 0.02; done
expect_eq "trang bị dừng" $seen 1
kill -TERM $pauser; wait $pauser 2>/dev/null
expect_eq "hết lượt thì trang chạy lại" "$([[ "$(ps -o stat= -p $page)" == T* ]] && print dừng || print chạy)" chạy
kill $page 2>/dev/null

test_done
