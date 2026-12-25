#!/bin/zsh
# Offline test of scripts/selftest/typing/app-state.sh: when a run asks an app to come to the front, on a made-up Mac; no app is opened.
# Side effects: none
#
# Usage: scripts/tests/app-state-tests.sh
#
# Cases: an app just opened that is in front is not asked again; one that gave the front back is
# asked once; at the end the app the user had in front comes back, unless it is there already or no
# longer runs. Every AppleScript those steps run compiles.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
source $ROOT/scripts/selftest/typing/app-state.sh

# Every AppleScript the file runs, compiled instead of run. First, while its own functions are there.
osascript() {
  local -a lines=()
  while (( $# )); do if [[ $1 == -e ]]; then lines+=($2); shift 2; else shift; fi; done
  print -rl -- $lines | osacompile -o $WORK/out.scpt - 2>/dev/null && print compiled >> $WORK/compiled
}
front_app; app_is_running terminal; bring_forward terminal
expect_eq "mọi AppleScript biên dịch được" "$(grep -c compiled $WORK/compiled)" 3
unfunction osascript

# The made-up Mac: the app in front, the apps that run, and what was asked to come forward.
mac_front='' running=() asked=()
front_app() { print -r -- $mac_front; }
app_is_running() { (( ${running[(Ie)$1]} )); }
bring_forward() { asked+=($1); mac_front=$1; }
reset() { mac_front=$1 running=(terminal claude) asked=(); : > $APPS_LAUNCHED_FILE; }

reset terminal
keep_opened_in_front terminal
expect_eq "app vừa mở đang ở trước: không gọi lại" "$asked" ""

reset claude
keep_opened_in_front terminal
expect_eq "app vừa mở trả phía trước lại: gọi một lần" "$asked · $mac_front" "terminal · terminal"

reset claude; print claude > $FRONT_APP_FILE
restore_apps
expect_eq "app của người dùng đã ở trước: không gọi" "$asked" ""

reset terminal; print claude > $FRONT_APP_FILE
restore_apps
expect_eq "app khác ở trước: đưa app của người dùng lên" "$asked" "claude"

reset terminal; running=(terminal); print claude > $FRONT_APP_FILE
restore_apps
expect_eq "app của người dùng đã thoát: không mở lại" "$asked" ""

test_done
