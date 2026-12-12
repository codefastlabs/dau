#!/bin/zsh
# Types the first keys into a freshly launched Safari, run after run, and records in what order the
# page received the text (docs/internal/research/LateAnswerFixes.md section 5.5).
# Side effects: builds, takes the screen, kills processes
#
# Usage: scripts/research/safari-first-keys/run.sh [--runs N] [--keys "…"] [--expect "…"]
#   --runs N       runs (default 12)
#   --keys "…"     keys, sent as CGEvents 50 ms apart (default "Chieeuf nay anh ")
#   --expect "…"   the text they must give (default "Chiều nay anh ")
#
# Each run quits Safari the normal way (its windows close, Safari's own setting decides whether
# they come back), opens event-log-page.html in a fresh Safari and types with the input source
# selected now: the script switches nothing, so select Dấu or Apple Telex with the system shortcut
# before. Keys are sent only when the page's title says its text area has the focus, and
# key-sender stops if Safari is no longer frontmost. When the focus is in Safari's address field,
# one Tab moves it to the text area, as in scripts/selftest/typing/run.sh. Safari stays open at
# the end with no tab of this run.
#
# The page writes into its title the text and the first events of the text area with the ms since
# it loaded: bi:<data> (beforeinput), in@<caret> (input), kd:<key>/<keyCode>, kp:<key> (keypress),
# sc:<caret> (selectionchange), F (focus). A title collapses runs of spaces and drops the last one,
# so the text is compared with --expect read the same way. Output in build/safari-first-keys/<time>/: <n>.txt (the
# title), <n>.sent (gaps between sent keys) and summary.tsv (run, ok|wrong|none, text). For the
# gap between the first two keys as the input method got them, run a Debug Dấu with
# `defaults write -g DauPerfLog -bool true` and read `log show` (ev_ns of the first two keys);
# delete the key afterwards.
#
# Exit status: 0 every run gave a text (wrong texts are results); 5 some run gave none (no focus,
# Safari did not quit); 2 a bad call or a tool that did not build.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/swift-tool.sh"
source "$ROOT/scripts/lib/wait.sh"

RUNS=12 KEYS="Chieeuf nay anh " EXPECT="Chiều nay anh "
while [[ $# -gt 0 ]]; do
  case "$1" in
    --runs) RUNS="${2:?--runs cần số lượt}"; shift 2 ;;
    --keys) KEYS="${2:?--keys cần chuỗi phím}"; shift 2 ;;
    --expect) EXPECT="${2:?--expect cần chữ}"; shift 2 ;;
    -h|--help) log_usage "${0:A}"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done
[[ "$RUNS" =~ ^[0-9]+$ ]] && (( RUNS > 0 )) || log_die 2 "--runs phải là số nguyên dương"

KEY_SENDER="$(dau_swift_tool key-sender "$ROOT/scripts/selftest/typing/KeySender.swift")" || exit 2
INPUT_SOURCE="$(dau_swift_tool input-source "$ROOT/scripts/lib/InputSource.swift")" || exit 2
PAGE="$HERE/event-log-page.html"
OUT="$ROOT/build/safari-first-keys/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
print -r -- $'run\tresult\ttext' > "$OUT/summary.tsv"

title() { osascript -e 'tell application "Safari" to name of current tab of front window' 2>/dev/null; }
safari_running() { pgrep -x Safari >/dev/null; }
safari_quit() { ! safari_running; }
title_is() { [[ "$(title)" == "$1"* ]]; }
page_shown() { [[ "$(title)" == "["* ]]; }
# A page title has its runs of white space collapsed and its ends trimmed: compare the same way.
as_title() { print -r -- "${(j: :)${(s: :)1}}"; }

log_step "Gõ vào Safari vừa mở, $RUNS lượt, nguồn đầu vào: $("$INPUT_SOURCE" current)"
pass=0 wrong=0 none=0
for (( i = 1; i <= RUNS; i++ )); do
  osascript -e 'tell application "Safari" to quit' >/dev/null 2>&1
  if ! wait_until 10 safari_quit; then
    log_warn "Lượt $i: Safari chưa thoát sau 10 giây, không gõ"
    print -r -- "$i"$'\tnone\t' >> "$OUT/summary.tsv"; (( none++ )); continue
  fi
  # Safari reports quitting before its process is gone; a launch right after can reach the old one.
  sleep 1
  open -a Safari "$PAGE"
  wait_until 10 page_shown
  if ! title_is "[t]"; then
    [[ "$(osascript -e 'tell application "System Events" to tell process "Safari"
      if frontmost is false then error "Safari is not frontmost"
      return description of (value of attribute "AXFocusedUIElement")
    end tell' 2>/dev/null)" == "smart search field" ]] \
      && "$KEY_SENDER" --keys '{tab}' --delay 150 --jitter 0 --word-pause 0 >/dev/null
    wait_until 5 title_is "[t]"
  fi
  if ! title_is "[t]"; then
    log_warn "Lượt $i: ô nhập của trang chưa có focus ($(title)), không gõ"
    print -r -- "$i"$'\tnone\t' >> "$OUT/summary.tsv"; (( none++ )); continue
  fi
  # As typing/run.sh after selecting the source: time for the input method to be activated.
  sleep 1.2
  "$KEY_SENDER" --keys "$KEYS" --delay 50 --jitter 0 --word-pause 0 --trace "$OUT/$i.sent" \
    || log_warn "Lượt $i: key-sender dừng (mã $?)"
  # Fixed, as typing/run.sh's default --settle: Safari applies the text asynchronously.
  sleep 0.8
  title > "$OUT/$i.txt"
  osascript -e 'tell application "Safari" to close current tab of front window' >/dev/null 2>&1
  text="$(<"$OUT/$i.txt")"; text="${text#\[t\] }"; text="${text%% | *}"
  if [[ "$text" == "$(as_title "$EXPECT")" ]]; then result=ok; (( pass++ )); else result=wrong; (( wrong++ )); fi
  print -r -- "$i"$'\t'"$result"$'\t'"$text" >> "$OUT/summary.tsv"
  log_detail "lượt $i: $result \"$text\""
done

log_detail "kết quả: $OUT"
log_facts "evidence: $OUT (<n>.txt: chữ và sự kiện của trang; summary.tsv)" \
  "pass: $pass" "wrong: $wrong" "no_result: $none"
if (( none )); then log_done "$pass đạt, $wrong sai, $none không có kết quả"; exit 5; fi
log_done "$pass đạt, $wrong sai"
