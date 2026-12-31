#!/bin/zsh
# Offline test of scripts/selftest/typing/CellDigest.swift, which says what went wrong in a wrong
# cell and counts the keys the script did not send, on hand-made log lines.
# Side effects: builds
#
# Usage: scripts/tests/cell-digest-tests.sh
#
# Cases: every key matched; keys of someone at the Mac before and between the posted ones; one event
# handed over twice; a log whose times fit no posted key; no log; a posted key the input method never got;
# the place, the words, the keys and the unusual log fields of a wrong text; the length of a digest.
# Exit status: 0 every case passed; 1 at least one failed; 2 the tool did not build.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/swift-tool.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

DIGEST=$(dau_swift_tool cell-digest $ROOT/scripts/selftest/typing/CellDigest.swift) || exit 2
WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT

# Times are in ms; the files hold ns.
post() { print -r -- "${1}000000"$'\t'"$2" >> $WORK/posted; }   # ms label
key() { # ms seq [kind] [fields]
  print -r -- "2026-01-01 10:00:00.000 Df DauInputMethod[1:1a] [dau.test:perf] key kind=${3:-pass} t_ns=$(( $1 + 10 ))000000 ev_ns=$(( $1 + 9 ))000000 app=a typed_read=none diff=- held=0 mid_replace=0 seq=$2${4:+ $4}" >> $WORK/log
}
replace() { # seq deleted inserted range [fields]
  print -r -- "2026-01-01 10:00:00.000 Df DauInputMethod[1:1a] [dau.test:diag] replace kind=replace del=$2 sel=0,0 expected=-1 rep=$4 ins_len=$3 app=a seq=$1 reject=${5:--} replayed=-1" >> $WORK/log
}
# "as " typed at 1000, 1100, 1200 ms.
as_typed() {
  : > $WORK/posted; : > $WORK/log
  post 1000 a; post 1100 s; post 1200 " "
  key 1000 1; key 1100 2 replace; replace 2 1 1 0,1 "${1:--}"; key 1200 3
}
foreign() { $DIGEST foreign --posted $WORK/posted --log $WORK/log; }
digest() { $DIGEST digest --posted $WORK/posted --log $WORK/log --expect "$1" --got "$2" > $WORK/out; }

as_typed
expect_eq "mọi phím đều của script" "$(foreign)" 0
key 400 8; key 1150 9
expect_eq "phím của người gõ, trước và giữa phím của script" "$(foreign)" 2
as_typed; key 1100 2
expect_eq "một sự kiện app đưa hai lần không phải phím lạ" "$(foreign)" 0
as_typed; : > $WORK/log; key 5000 1; key 5100 2; key 5200 3
expect_eq "giờ của app không khớp phím nào: không kết luận" "$(foreign)" -
: > $WORK/log
expect_eq "không có nhật ký: không kết luận" "$(foreign)" -

as_typed later-edit
digest "á vui" "as vui"
expect_eq "chỗ lệch" "$(sed -n 1p $WORK/out)" "lệch từ ký tự 1 (mong đợi 5 ký tự, đọc lại 6)"
expect_eq "từ sai" "$(grep '^từ sai' $WORK/out)" "từ sai: 1/2: á → as"
expect_eq "phím, việc bộ gõ làm và trường khác thường" "$(grep '^  s ' $WORK/out)" "  s  +100 ms  replace xoá 1 chèn 1 ở 0,1  [reject=later-edit]"
expect_eq "không báo phím lạ khi không có" "$(grep -c 'phím lạ' $WORK/out)" 0
key 400 8; digest "á" "xá"
expect_eq "báo phím lạ" "$(grep '^phím lạ' $WORK/out)" "phím lạ: 1 (bộ gõ nhận, script không gửi)"

as_typed; post 1300 ⌫; digest "á" "a"
expect_eq "phím không tới bộ gõ" "$(grep '^phím không tới' $WORK/out)" "phím không tới bộ gõ: 1/4"

: > $WORK/posted; : > $WORK/log
for (( i = 1; i <= 300; i++ )); do post $(( i * 100 )) a; key $(( i * 100 )) $i; done
long=${(l:299::a:):-}
digest "${long}b" "${long}c"
expect_eq "ô dài vẫn dưới 1 KB" "$(( $(wc -c < $WORK/out) < 1024 ))" 1

expect_status "thiếu --got là gọi sai" 2 $DIGEST digest --posted $WORK/posted --log $WORK/log --expect a
test_done
