#!/bin/zsh
# Writes the results of a selftest/typing/regression.sh run into site/src/data/measurements.json.
# Side effects: writes repo files (the typing object of site/src/data/measurements.json, or --out)
# Called by `regression.sh --all --changed --record --tag TAG`; run it by hand on an evidence folder the same way.
#
# Usage:
#   scripts/release/record-typing.sh --evidence DIR --tag vX.Y.Z[-beta.N] [--out FILE]
#     --evidence  a regression.sh evidence folder: cells.tsv and environment.txt.
#     --tag       the release tag the results are for (typing.tag, which check-measurements.sh compares).
#     --out       the JSON file to update (default site/src/data/measurements.json). Only its typing
#                 object is replaced.
# typing.cases maps every case typed to the apps (run.sh names) that held the right text and those that
# did not. An app is right when every run of its cell passed, or when the cell passed earlier on the same
# product and conditions (result "same", regression.sh --changed). Wrong cells are written too: the page
# shows them (docs/internal/Website.md, "Kiểm thử").
# It refuses to write (exit 1) when a cell has no result, or when the commit of the input method that was
# typed with is not known (7 hex characters; a trailing "+" means the build had uncommitted changes).
# The chip is read from the Mac running this script, which is the measured one when regression.sh calls it.
# A relative path is read from the current directory.
# Exit status: 0 written; 1 refused or unreadable evidence; 2 bad usage (an --evidence folder that does not
# exist included).

set -uo pipefail
source "${${(%):-%x}:A:h:h}/lib/log.sh"
source "${${(%):-%x}:A:h:h}/lib/args.sh"
DAU_ROOT=${${(%):-%x}:A:h:h:h}

out_given=0 evidence="" tag="" output=$DAU_ROOT/site/src/data/measurements.json
while (( $# )); do
  case $1 in
    --evidence) arg_value "$@"; evidence=$2; shift 2 ;;
    --tag)      arg_value "$@"; tag=$2; shift 2 ;;
    --out)      arg_value "$@"; output=$2; out_given=1; shift 2 ;;
    -h|--help)  arg_help ;;
    *)          arg_unknown "$1" ;;
  esac
done
[[ -n $evidence ]] || arg_missing "Cần --evidence DIR"
[[ -d $evidence ]] || log_die 2 "Không thấy thư mục $evidence (--evidence)."
[[ -n $tag ]] || arg_missing "Cần --tag vX.Y.Z[-beta.N]"
[[ $tag == v<->.<->.<-> || $tag == v<->.<->.<->-beta.<-> ]] || log_die 2 "--tag cần dạng vX.Y.Z[-beta.N]; nhận '${tag}'."
command -v jq >/dev/null || log_die 1 "Cần jq."

evidence=${evidence:A}
cells=$evidence/cells.tsv environment=$evidence/environment.txt
for f in $cells $environment; do [[ -f $f ]] || log_die 1 "Thư mục bằng chứng thiếu ${f:t}: $evidence"; done
[[ -f $output ]] || log_die $(( out_given ? 2 : 1 )) "Không thấy $output."
jq -e 'type == "object"' "$output" >/dev/null 2>&1 || log_die 1 "$output không phải JSON object hợp lệ."

log_step "Ghi kết quả gõ của $tag từ ${evidence:t}"
refusals=()

commit=$(sed -n 's/^installed: \([^ ]*\) .*/\1/p' "$environment" | head -1)
[[ $commit =~ ^[0-9a-f]{7}$ ]] \
  || refusals+=("environment.txt ghi bộ gõ đã cài là '${commit:-trống}': cần đúng 7 ký tự hex, không có '+'")
date_iso=$(sed -n 's/^date: \([0-9-]*\) .*/\1/p' "$environment" | head -1)
[[ $date_iso =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || refusals+=("environment.txt không có ngày đo")
macos=$(sed -n 's/^macos: macOS \([0-9.]*\).*/\1/p' "$environment" | head -1)
[[ -n $macos ]] || refusals+=("environment.txt không có phiên bản macOS")

missing=("${(@f)$(awk -F'\t' 'NR > 1 && $6 != "pass" && $6 != "wrong" && $6 != "same" { print $1 ", " $2 ": " $6 }' "$cells")}")
missing=(${missing:#})
for c in $missing; do refusals+=("ô không có kết quả ($c)"); done

# One line per cell, in the order typed: case, app, 1 when no run of it was wrong.
results=$(awk -F'\t' '
  NR > 1 { key = $2 "\t" $1; if (!(key in right)) { order[++n] = key; right[key] = 1 } if ($6 == "wrong") right[key] = 0 }
  END { for (i = 1; i <= n; i++) print order[i] "\t" right[order[i]] }' "$cells")
[[ -n $results ]] || refusals+=("cells.tsv không có ô nào")

if (( ${#refusals} )); then
  log_error "Không ghi kết quả gõ: thiếu bằng chứng (${#refusals} lý do)" "${(@)refusals}"
  log_facts "written: no" "refusals: ${#refusals}" "evidence: $evidence"
  log_done "Từ chối ghi kết quả gõ"
  exit 1
fi

machine=$(sysctl -n machdep.cpu.brand_string) || log_die 1 "Không đọc được tên chip."
machine=${machine#Apple }

tmp=$(mktemp "${${TMPDIR:-/tmp}%/}/dau-typing-results.XXXXXX")
trap 'command rm -f "$tmp"' EXIT
jq --arg tag "$tag" --arg results "$results" --arg machine "$machine" --arg macos "$macos" \
  --arg date "$date_iso" --arg commit "$commit" '
  .typing = {
    tag: $tag,
    cases: (reduce ($results | split("\n")[] | split("\t")) as [$case, $app, $right] ({};
      .[$case] //= {right: [], wrong: []} | .[$case][if $right == "1" then "right" else "wrong" end] += [$app])),
    machine: $machine, macOS: $macos, date: $date, commit: $commit
  }' "$output" > "$tmp" || log_die 1 "jq không ghi được typing."
cat "$tmp" > "$output"
log_ok "Đã ghi typing vào $output"

wrong=("${(@f)$(awk -F'\t' '$3 == 0 { print $2 " " $1 }' <<< "$results")}"); wrong=(${wrong:#})
log_facts "written: $output" "tag: $tag" "cells: $(grep -c . <<< "$results")" "wrong: ${#wrong}${wrong:+ (${(j:, :)wrong})}" \
  "machine: $machine" "macOS: $macos" "date: $date_iso" "commit: $commit" \
  "next: kiểm chứng bằng scripts/release/check-measurements.sh --tag $tag, rồi commit file này cùng mã đã gõ"
log_done "Đã ghi kết quả gõ của $tag"
