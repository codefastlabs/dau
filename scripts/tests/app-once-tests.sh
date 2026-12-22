#!/bin/zsh
# Offline test of scripts/selftest/typing/app-once.sh: which apps regression.sh opens once and which
# of them it quits, on a made-up table of running processes; no app is opened.
# Side effects: none
#
# Usage: scripts/tests/app-once-tests.sh
#
# Cases: an app that is not running is opened once and quit; one that was running, one whose state
# macOS did not tell and one the user opened again since are never quit; an app that starts late is
# still quit; other apps are left to run.sh; the end after a stop quits what is left, once. Every
# AppleScript in the file compiles.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
source $ROOT/scripts/lib/wait.sh
source $ROOT/scripts/selftest/typing/app-once.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

# The made-up Mac: bundle ID → process ID, and what was launched and quit.
typeset -A running
calls=() slow=0
app_once_pid() { [[ ${running[$1]:-0} == unknown ]] || print -r -- ${running[$1]:-0}; }
app_once_has_window() { [[ ${running[$1]:-0} != 0 ]]; }
app_once_launch() { calls+=("launch $1"); (( slow )) || running[$2]=501; }
app_once_quit() { calls+=("quit $1"); running[$1]=0; }
wait_until() { shift; [[ $1 == 0.3 ]] && shift 2; "$@"; }   # one try, no clock
reset() { running=() calls=() slow=0 APP_ONCE_BUNDLE=() APP_ONCE_PID=(); }

reset
app_once_start zed z; app_once_start zed z; app_once_finish zed; app_once_finish zed
expect_eq "app chưa chạy: mở một lần, thoát một lần" "${(j:, :)calls}" "launch zed, quit z"

reset; running[s]=77
app_once_start safari s; app_once_finish safari; app_once_finish_all
expect_eq "app người dùng đang mở: không mở, không thoát" "${(j:, :)calls}" ""

reset; running[s]=unknown
app_once_start safari s; running[s]=77; app_once_finish safari
expect_eq "không đọc được trạng thái app: không mở, không thoát" "${(j:, :)calls}" ""

reset
app_once_start vscodefile v; running[v]=900; app_once_finish vscodefile
expect_eq "app người dùng mở lại giữa lượt: không thoát" "${(j:, :)calls}" "launch vscodefile"

reset; slow=1
app_once_start zed z 2>/dev/null; running[z]=640; app_once_finish zed
expect_eq "app khởi động chậm vẫn được thoát" "${(j:, :)calls}" "launch zed, quit z"

reset
app_once_start chrome c; app_once_start textedit t; app_once_finish chrome; app_once_finish textedit
expect_eq "app khác để run.sh lo" "${(j:, :)calls}" ""

reset
app_once_start safari s; app_once_start zed z; app_once_finish safari; app_once_finish_all; app_once_finish_all
expect_eq "dừng giữa chừng: thoát app còn lại, mỗi app một lần" "${(j:, :)calls}" "launch safari, launch zed, quit s, quit z"

# The real functions again, with osascript replaced by the compiler of its arguments.
source $ROOT/scripts/selftest/typing/app-once.sh
scratch=$(mktemp -d); trap 'rm -rf $scratch' EXIT
osascript() {
  local -a lines=()
  while [[ ${1:-} == -e ]]; do lines+=("$2"); shift 2; done
  print -rl -- $lines | osacompile -o $scratch/out.scpt - 2>/dev/null && print compiled >> $scratch/compiled
}
app_once_pid com.apple.Safari; app_once_has_window com.apple.Safari
app_once_launch safari com.apple.Safari; app_once_quit com.apple.Safari
expect_eq "mọi AppleScript biên dịch được" "$(grep -c compiled $scratch/compiled)" 4

test_done
