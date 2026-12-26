#!/bin/zsh
# Offline test of scripts/release/record-typing.sh, which writes the results of a regression.sh run into
# measurements.json, on evidence folders made here.
# Side effects: none
#
# Usage: scripts/tests/record-typing-tests.sh
#
# Cases: right, wrong and unchanged cells sorted by case; a cell wrong in one of its runs; the rest of
# the file kept; refused, with the file left as it was: a cell without a result, a build with
# uncommitted changes, no cells; a bad tag and a missing folder.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
JSON=$WORK/measurements.json
TAG=v0.1.0-beta.9

evidence() { # name installed-commit [cell...] → a folder; a cell is app:case:run:result
  local dir=$WORK/$1 commit=$2 cell; shift 2
  mkdir -p $dir
  print -rl -- "date: 2026-12-21 07:24:49 +0700" "macos: macOS 27.3 (26C62)" "repo: 04fa18f7 · sạch" \
    "installed: $commit · Release · ghi 2026-12-21 07:18" > $dir/environment.txt
  print -r -- $'app\tcase\trun\tstart\texit\tresult' > $dir/cells.tsv
  for cell in "$@"; do
    print -r -- "${cell%%:*}"$'\t'"${${cell#*:}%%:*}"$'\t'"${${cell#*:*:}%%:*}"$'\t07:00:00\t0\t'"${cell##*:}" >> $dir/cells.tsv
  done
  print -r -- $dir
}
fresh() { print -r -- '{"engineTests": {"cases": 1}, "typing": {"tag": "old"}}' > $JSON; }
record() { $ROOT/scripts/release/record-typing.sh --tag $TAG --out $JSON --evidence "$1"; }

fresh
good=$(evidence good 0e44da0 chrome:return:1:pass notes:return:1:pass notes:undo-redo:1:wrong chrome:undo-redo:0:same)
expect_status "lượt trọn, có ô sai: ghi" 0 record $good
expect_eq "ô đúng, ô sai và ô không đổi nằm đúng ca" "$(jq -cS .typing.cases $JSON)" \
  '{"return":{"right":["chrome","notes"],"wrong":[]},"undo-redo":{"right":["chrome"],"wrong":["notes"]}}'
expect_eq "tag, ngày, macOS, commit" "$(jq -r '.typing | "\(.tag) \(.date) \(.macOS) \(.commit)"' $JSON)" "$TAG 2026-12-21 27.3 0e44da0"
expect_eq "phần khác của file giữ nguyên" "$(jq -c .engineTests $JSON)" '{"cases":1}'

twice=$(evidence twice 0e44da0 chrome:return:1:pass chrome:return:2:wrong chrome:return:3:pass)
expect_status "ca gõ ba lượt: ghi" 0 record $twice
expect_eq "sai một lượt là ô sai" "$(jq -c '.typing.cases.return' $JSON)" '{"right":[],"wrong":["chrome"]}'

refused() { # name evidence
  fresh
  local before=$(<$JSON)
  expect_status "$1: từ chối" 1 record $2
  expect_eq "$1: file giữ nguyên" "$(<$JSON)" "$before"
}
refused "có ô không có kết quả" "$(evidence none 0e44da0 chrome:return:1:pass notes:return:1:none)"
refused "bản dựng từ mã chưa commit" "$(evidence dirty 0e44da0+ chrome:return:1:pass)"
refused "không có ô nào" "$(evidence empty 0e44da0)"

expect_status "tag sai dạng" 2 $ROOT/scripts/release/record-typing.sh --tag beta9 --out $JSON --evidence $good
expect_status "thư mục không có" 2 $ROOT/scripts/release/record-typing.sh --tag $TAG --out $JSON --evidence $WORK/nowhere

test_done
