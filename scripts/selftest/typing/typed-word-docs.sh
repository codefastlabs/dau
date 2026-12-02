#!/bin/zsh
# Checks "Thêm dấu cho từ đã gõ" (D20) in Google Docs (Chrome, Safari) and Word for the web (Chrome): a
# sentence that goes back over the space (⌫) to add a tone or a vowel mark to the word just
# typed, with a ⌫ inside an English word, typed at a human pace. Dấu three times per
# document, then the macOS Vietnamese Telex once as the control (same keys, same document).
# Side effects: builds, takes the screen, changes input source, changes user settings
#
# Usage: scripts/selftest/typing/typed-word-docs.sh [--runs N] [gdocs] [gdocssafari] [wordweb]
#   gdocs           Google Docs in Chrome
#   gdocssafari     Google Docs in Safari
#   wordweb         Word for the web in Chrome
#   --runs N        Dấu runs per document (default 3)
# No cell named: all three. Each cell creates one new document in the account signed in in its
# browser (docs.new, word.new) and every run of the cell types into it; the document stays in
# that account (its link is printed at the end, to delete by hand). Each run goes through
# scripts/selftest/typing/run.sh (its safety rules apply, the document is left empty). Both
# input sources must be enabled already (N4). Text read back and the documents' links:
# build/typed-word-docs/<time>/ (git-ignored).
#
# Exit status: 0 every Dấu cell gave the expected text; 1 a Dấu cell gave other text; 2, 3, 4
# a cell did not run or stopped (run.sh codes: preparation failed, front/focus check, input
# source), which ends the whole run; 5 a cell had no result (the text could not be read back),
# the run went on. When there are several the order is 2, 3, 4, then 5, then 1. The control
# (Apple Telex) is reported, and its wrong text does not change the status: Apple's Telex has
# no D20. The summary block counts the Dấu cells apart: pass, wrong, no_result.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"

APPLE_TELEX=com.apple.inputmethod.VietnameseIM.VietnameseTelex
# Checked offline through the input method's model (ImkField) before it was used.
# ⌫ over the space then o / j / es / ej: D20 on the word before; onlinr⌫e: ⌫ inside a word.
KEYS='Hom ⌫o nay minhf hoc ⌫j tieng ⌫es Viet ⌫ej voiws banj, buooir hojc onlinr⌫e raats vui. '
EXPECT='Hôm nay mình học tiếng Việt với bạn, buổi học online rất vui. '
# A human pace: words in one burst, a stop between words (run.sh, --word-pause).
PACE=(--delay 80 --jitter 30 --word-pause 250)
RUNS=3
typeset -a APPS
while [[ $# -gt 0 ]]; do
  case "$1" in
    gdocs|gdocssafari|wordweb) APPS+=("$1"); shift ;;
    --runs) RUNS="${2:?--runs cần số lượt}"; shift 2 ;;
    -h|--help) log_usage "${0:A}"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done
(( ${#APPS} )) || APPS=(gdocs gdocssafari wordweb)
[[ "$RUNS" =~ ^[1-9][0-9]*$ ]] || log_die 2 "--runs phải là số nguyên dương"

OUT="$ROOT/build/typed-word-docs/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
typeset -a SUMMARY
PASS=0 WRONG=0 NO_RESULT=0 STOP=0
cell() { # app run-label [run.sh options]
  local app="$1" label="$2"; shift 2
  local dir="$OUT/$app-$label" st
  log_step "$app · $label"
  "$HERE/run.sh" "${PACE[@]}" --keys "$KEYS" --expect "$EXPECT" --save "$dir" \
    --doc-file "$OUT/$app.url" "$@" "$app"
  st=$?
  local verdict
  case $st in
    0) verdict=pass; SUMMARY+=("$app $label: đạt") ;;
    1) verdict=wrong; SUMMARY+=("$app $label: sai") ;;
    5) verdict=none; SUMMARY+=("$app $label: không có kết quả (mã 5)") ;;
    2) verdict=none; STOP=2; SUMMARY+=("$app $label: không chạy được (mã 2, lỗi chuẩn bị)") ;;
    3|4) verdict=none; STOP=$st; SUMMARY+=("$app $label: dừng (mã $st)") ;;
    *) verdict=none; STOP=$st; SUMMARY+=("$app $label: lỗi lạ (mã $st)") ;;
  esac
  # Apple's Telex has no "Thêm dấu cho từ đã gõ" (D20): its text is the control, not an
  # answer to score, so it stays out of the counts.
  if [[ $label != apple ]]; then
    case $verdict in
      pass) PASS=$(( PASS + 1 )) ;;
      wrong) WRONG=$(( WRONG + 1 )) ;;
      none) NO_RESULT=$(( NO_RESULT + 1 )) ;;
    esac
  fi
  return $st
}
DAU_WRONG=0 DAU_NO_RESULT=0
for app in "${APPS[@]}"; do
  for i in {1..$RUNS}; do
    cell "$app" "dau-$i"
    case $? in
      0) ;;
      1) DAU_WRONG=1; log_error "$app dau-$i: chữ khác chữ mong đợi" ;;
      5) DAU_NO_RESULT=1; log_error "$app dau-$i: không có kết quả" ;;
      *) log_error "Dừng cả lượt sau ô $app dau-$i."; break 2 ;;
    esac
  done
  cell "$app" apple --source "$APPLE_TELEX"
  case $? in
    0|1) ;;
    5) log_warn "$app apple: không có kết quả" ;;
    *) log_error "Dừng cả lượt sau ô $app apple."; break ;;
  esac
done
log_step "Tóm tắt"
print -rl -- "${SUMMARY[@]}"
for app in "${APPS[@]}"; do
  [[ -s "$OUT/$app.url" ]] && log_detail "tài liệu $app (xoá tay khi không cần): $(<"$OUT/$app.url")"
done
log_detail "chữ đọc lại: $OUT"
log_facts "evidence: $OUT (mỗi ô một thư mục <app>-<lượt>: chữ đọc lại, log perf, <app>.status)" \
  "pass: $PASS" "wrong: $WRONG" "no_result: $NO_RESULT"
if (( STOP )); then FAILED=$STOP
elif (( DAU_NO_RESULT )); then FAILED=5
elif (( DAU_WRONG )); then FAILED=1
else FAILED=0; fi
log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
exit $FAILED
