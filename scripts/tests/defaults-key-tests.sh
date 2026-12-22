#!/bin/zsh
# Offline test of scripts/lib/defaults-key.sh on a throwaway plist, never the user's defaults.
# Side effects: none
#
# Usage: scripts/tests/defaults-key-tests.sh
#
# Cases: a key of each type comes back with its type and value after a script changed it; an absent
# key is absent again; a type that cannot be put back is refused and left alone; restoring a key
# that was not remembered changes nothing; two keys do not mix.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
source $ROOT/scripts/lib/defaults-key.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
D=$WORK/sample.plist
state() { print -r -- "$(defaults read-type $D $1 2>/dev/null) = $(defaults read $D $1 2>/dev/null)"; }

round() { # name key type value
  defaults write $D $2 -$3 "$4"
  local before="$(state $2)"
  defaults_save $D $2
  defaults write $D $2 -string changed
  defaults_restore $D $2
  expect_eq "$1" "$(state $2)" "$before"
}
round "boolean bật" flagOn bool true
round "boolean tắt" flagOff bool false
round "số nguyên" count int 42
round "số thực" ratio float 1.5
round "chuỗi có dấu cách" text string "một hai"

expect_status "nhớ khoá chưa có" 0 defaults_save $D absent
defaults_save $D absent
defaults write $D absent -bool true
expect_status "trả lại khoá chưa có" 0 defaults_restore $D absent
defaults_restore $D absent
expect_status "khoá lại không có" 1 defaults read $D absent

defaults write $D list -array a b
before="$(state list)"
expect_status "từ chối kiểu mảng" 1 defaults_save $D list
defaults_restore $D list
expect_eq "kiểu bị từ chối giữ nguyên" "$(state list)" "$before"
defaults write $D stranger -int 7
expect_status "khoá chưa nhớ thì không làm gì" 0 defaults_restore $D stranger
expect_eq "khoá chưa nhớ giữ nguyên" "$(state stranger)" "Type is integer = 7"

defaults write $D one -int 1; defaults write $D two -int 2
defaults_save $D one; defaults_save $D two
defaults write $D one -int 9; defaults write $D two -int 9
defaults_restore $D one; defaults_restore $D two
expect_eq "hai khoá không lẫn nhau" "$(defaults read $D one) $(defaults read $D two)" "1 2"

test_done
