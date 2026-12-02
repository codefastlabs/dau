#!/bin/zsh
# Types the comparison cases with Dấu and with the macOS Vietnamese Telex input source in
# Safari and Chrome, then scores both (docs/internal/research/CompetitorComparison.md, section 1).
# Side effects: builds, takes the screen, changes input source, changes user settings
#
# Usage: scripts/research/compare-ims/run.sh [--delay MS] [dau|apple]...
#   --delay MS   pause between keys (default 30)
#   dau, apple   which input sources to run (default: both, Dấu first)
#
# Each run goes through scripts/selftest/typing/run.sh (its safety rules apply: keys only
# while the test page is in front, the input source and clipboard put back at the end).
# Both sources must already be enabled; nothing is enabled or disabled (N4). Text read
# back and the score go to build/compare-ims/<time>/ (git-ignored).
#
# Only the cells whose text was read back (the typing run wrote <app>.status as ok or wrong) are
# scored; any other cell (no result, stopped) is listed as having no result, never counted as
# right or wrong. Exit status: 0 every cell scored; 5 some cell has no result (the score covers
# the others); 3, 4 as the typing run, which stops it; 2 a bad call or a failed preparation.
set -euo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

APPLE_TELEX=com.apple.inputmethod.VietnameseIM.VietnameseTelex
DELAY=30
SOURCES=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --delay) DELAY="${2:?--delay cần số ms}"; shift 2 ;;
    dau|apple) SOURCES+=("$1"); shift ;;
    -h|--help) log_usage "${0:A}"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done
(( $#SOURCES )) || SOURCES=(dau apple)

OUT="$ROOT/build/compare-ims/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
CASES=$(dau_swift_tool compare-ims-cases "$HERE/Cases.swift") || exit 2
KEYS="$("$CASES" keys)"
EXPECT="$("$CASES" expect)"

SCORED=(); MISSING=(); STOP=0
for src in $SOURCES; do
  mkdir -p "$OUT/$src"
  args=(--delay "$DELAY" --keys "$KEYS" --expect "$EXPECT" --save "$OUT/$src")
  [[ $src == apple ]] && args+=(--source "$APPLE_TELEX")
  log_step "Gõ bằng nguồn \"$src\" trong Safari và Chrome (${#KEYS} phím mỗi app, ${DELAY} ms giữa hai phím)"
  rc=0
  "$ROOT/scripts/selftest/typing/run.sh" $args safari chrome >"$OUT/$src/typing.log" 2>&1 || rc=$?
  if (( rc == 2 )); then
    tail -5 "$OUT/$src/typing.log" >&2
    log_die 2 "Lượt \"$src\" không chạy được (mã thoát 2, lỗi chuẩn bị); nhật ký: $OUT/$src/typing.log"
  fi
  for app in safari chrome; do
    st="$(head -1 "$OUT/$src/$app.status" 2>/dev/null || true)"
    if [[ $st == (ok|wrong) ]]; then
      SCORED+=("$OUT/$src/$app.txt")
    else
      MISSING+=("$src/$app: ${st:-chưa chạy tới} (mã thoát $rc)")
    fi
  done
  if (( rc == 3 || rc == 4 )); then
    tail -5 "$OUT/$src/typing.log" >&2
    log_error "Lượt \"$src\" dừng (mã thoát $rc); nhật ký: $OUT/$src/typing.log"
    STOP=$rc
    break
  fi
done

if (( ${#SCORED} )); then
  "$CASES" score $SCORED | tee "$OUT/score.md"
fi
for m in $MISSING; do log_warn "Không có kết quả, không chấm: $m"; done
(( ${#SCORED} )) || log_error "Không ô nào đọc lại được chữ: không có gì để chấm."
log_detail "kết quả: $OUT"
log_facts "evidence: $OUT (mỗi nguồn một thư mục: chữ đọc lại, log perf, <app>.status, typing.log)" \
  "scored: ${#SCORED}" "no_result: ${#MISSING}"
if (( STOP )); then log_done "dừng, mã $STOP; ${#SCORED} ô đã chấm"; exit $STOP; fi
if (( ${#MISSING} )); then log_done "${#SCORED} ô đã chấm, ${#MISSING} không có kết quả"; exit 5; fi
log_done
