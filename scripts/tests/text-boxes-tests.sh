#!/bin/zsh
# Offline test of the list of text boxes, scripts/selftest/typing/text-boxes.tsv, of the sentences for
# Spotlight beside it, and of the calls of boxes.sh that open nothing.
# Side effects: none
#
# Usage: scripts/tests/text-boxes-tests.sh
#
# Cases: every line has its twelve columns with allowed values, and something that shows the box;
# codes are unique and kebab-case; every app has a bundle ID; every way uses steps boxes.sh knows and
# suits a set of sentences; every app the page counts as typed in has a box somebody typed in; every
# sentence for Spotlight has its five columns, a code of its own, keys boxes.sh can send and a mark §
# on both sides or on none; a call without a target, with an unknown app, box or file of sentences
# stops with 2; the plan of every app, and of the sentences, is printed without opening one.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
source $ROOT/scripts/lib/app-bundles.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

BOXES=$ROOT/scripts/selftest/typing/boxes.sh
LIST=$ROOT/scripts/selftest/typing/text-boxes.tsv
rows() { grep -v -e '^#' -e $'^app\t' $LIST; }

expect_eq "mỗi dòng đủ mười hai cột, không cột nào trống" \
  "$(rows | awk -F'\t' '{ bad = NF != 12; for (i = 1; i <= NF; i++) if ($i == "") bad = 1; if (bad) print $1 "/" $2 }')" ""
expect_eq "mã ô không trùng" "$(rows | cut -f1,2 | sort | uniq -d)" ""
expect_eq "mã viết kebab-case, không dấu" "$(rows | cut -f1,2 | tr '\t' '\n' | grep -v -x -E '[a-z0-9]+(-[a-z0-9]+)*')" ""
expect_eq "loại, mức và cách bắt đầu đúng giá trị" \
  "$(rows | awk -F'\t' '$4 !~ /^(system|web|own)$/ || $5 !~ /^(full|short|later|done)$/ || $9 !~ /^(filled|copy|line|-)$/ { print $1 "/" $2 }')" ""
expect_eq "ô nào cũng có bằng chứng là có thật" \
  "$(rows | awk -F'\t' '$10 !~ /^(screen|typed|page of boxes\.sh|class .+|menu .+|AppleScript .+)$/ { print $1 "/" $2 }')" ""
expect_eq "ô đã gõ có ngày và kết quả" \
  "$(rows | awk -F'\t' '$5 == "done" && $11 !~ /^[0-9]+\/[0-9]+\/[0-9]+, / { print $1 "/" $2 }')" ""

unknown=""
for app in ${(uf)"$(rows | cut -f1)"}; do [[ -n "$(bundle_id $app)" ]] || unknown+="$app "; done
expect_eq "ứng dụng nào cũng có bundle ID" "$unknown" ""

sets=(${(f)"$(sed -n 's/^SENTENCES\[\([a-z]*\)\]=.*/\1/p' $BOXES)"})
steps=(${(uf)"$(sed -n '/^run_step()/,/^}/s/^    \([a-z][a-z-]*\)).*/\1/p' $BOXES)"})
bad=""
while IFS=$'\t' read -r app box _ _ _ text open leave _; do
  [[ $open == ('?'|-) ]] && continue
  (( ${sets[(Ie)$text]} )) || bad+="$app/$box:$text "
  for step in "${(@s: ; :)open}" "${(@s: ; :)leave}"; do
    [[ $step == - ]] || (( ${steps[(Ie)${step%% *}]} )) || bad+="$app/$box:${step%% *} "
  done
done < <(rows)
expect_eq "đường tới ô dùng bước và bộ câu mà boxes.sh biết" "$bad" ""

missing="" compat=$ROOT/Apps/Dau/Resources/CompatibilityList.json
typed_in=(${(uf)"$(rows | awk -F'\t' '$11 != "-" { print $1 }')"})
typed_bundles=(${(f)"$(for app in $typed_in; do bundle_id $app; done)"})
for (( i = 0; ; i++ )); do
  bundle="$(plutil -extract apps.$i.bundleIDs.0 raw -o - $compat 2>/dev/null)" || break
  [[ "$(plutil -extract apps.$i.measured raw -o - $compat 2>/dev/null)" == true ]] || continue
  (( ${typed_bundles[(Ie)$bundle]} )) || missing+="$bundle "
done
expect_eq "ứng dụng mà trang web ghi đã gõ thử có ô đã gõ trong danh mục" "$missing" ""

sentences() { grep -v -e '^#' -e '^$' -e $'^id\t' $SENTENCES; }
for list in correction spotlight; do
  SENTENCES=$ROOT/scripts/selftest/typing/$list-sentences.tsv
  expect_eq "$list: câu đủ năm cột, không cột nào trống" \
    "$(sentences | awk -F'\t' '{ bad = NF != 5; for (i = 1; i <= NF; i++) if ($i == "") bad = 1; if (bad) print $1 }')" ""
  expect_eq "$list: mã câu không trùng, viết kebab-case" \
    "$(sentences | cut -f1 | sort | uniq -d; sentences | cut -f1 | grep -v -x -E '[a-z0-9]+(-[a-z0-9]+)*')" ""
  expect_eq "$list: phím nào cũng gửi được" \
    "$(sentences | cut -f2 | grep -oE '\{[^}]*\}' | sort -u | grep -v -x -E '\{(wait:[0-9]+|spotlight!?|((cmd|opt|shift|ctrl)\+)*([a-z]|delete|end|left|right|up|down))\}')" ""
  expect_eq "$list: § ở phím thì có ở chữ cần ra, chữ khi ô giữ ⌫ chỉ có ở câu xoá không nhìn" \
    "$(sentences | awk -F'\t' '($2 ~ /§/) != ($3 ~ /§/) || ($4 != "-" && $2 !~ /\{delete\}/) { print $1 }')" ""
done

expect_status "không chọn ô: dừng với mã 2" 2 $BOXES
expect_status "tệp câu không có: dừng với mã 2" 2 $BOXES --cases spotlight/search --sentences /nope --dry-run
expect_eq "kế hoạch đếm đủ câu của tệp" \
  "$($BOXES --cases spotlight/search --sentences $SENTENCES --dry-run 2>&1 | grep -oE '[0-9]+ câu')" \
  "$(sentences | grep -c .) câu"
expect_status "ứng dụng lạ: dừng với mã 2" 2 $BOXES --apps nope --dry-run
expect_status "ô lạ: dừng với mã 2" 2 $BOXES --cases finder/nope --dry-run
expect_status "kế hoạch của mọi ứng dụng in ra mà không mở gì" 0 $BOXES --all --dry-run

test_done
