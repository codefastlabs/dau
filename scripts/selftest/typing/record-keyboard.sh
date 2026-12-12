#!/bin/zsh
# Records the same keys twice, typed by a person on the real keyboard and posted by key-sender, so
# the two can be compared field by field (KeyEventRecorder.swift).
# Side effects: builds, takes the screen
#
# Usage: scripts/selftest/typing/record-keyboard.sh [--seconds N]
#   --seconds N   how long the keyboard is recorded (default 20)
#
# Before running: open an empty TextEdit document and click into it. The script counts down, then
# records every key event for N seconds while the person types, in this order:
#   A (Shift+a)  b  ⌘Z  c  ⌥⌫ (Option+Delete)  ⌘⇧Z  Esc  Home (fn+←)  ←  e
# The keys reach TextEdit as usual. Then key-sender posts the same keys as check-key-sender.sh
# does; those are recorded and kept from every app. Both tables go to
# build/keyboard-compare/<time>/ (keyboard.tsv, key-sender.tsv; columns in KeyEventRecorder.swift)
# and are printed side by side. The recording holds key codes only, of every key pressed in those
# N seconds: type nothing else meanwhile. Nothing is concluded here: the tables are the evidence.
#
# Exit status: 0 both recorded; 1 no keyboard event was recorded; 2 a tool did not build or the
# recorder could not start.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

SECONDS_TO_RECORD=20
while [[ $# -gt 0 ]]; do
  case "$1" in
    --seconds) SECONDS_TO_RECORD="${2:?--seconds cần số giây}"; shift 2 ;;
    -h|--help) log_usage "$0"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done
[[ "$SECONDS_TO_RECORD" == <1-> ]] || log_die 2 "--seconds cần một số giây lớn hơn 0"

RECORDER="$(dau_swift_tool key-event-recorder "$HERE/KeyEventRecorder.swift")" || exit 2
SENDER="$(dau_swift_tool key-sender "$HERE/KeySender.swift")" || exit 2
OUT="$ROOT/build/keyboard-compare/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
# The burst of check-key-sender.sh: A b ⌘Z c ⌥⌫ ⌘⇧Z Esc Home ← e.
KEYS='Ab{cmd+z}c{opt+delete}{cmd+shift+z}{esc}{home}←e'

log_step "Gõ trên bàn phím thật: A b ⌘Z c ⌥⌫ ⌘⇧Z Esc Home(fn+←) ← e"
for n in 3 2 1; do log_detail "bắt đầu sau $n"; sleep 1; done
log_detail "đang ghi $SECONDS_TO_RECORD giây"
"$RECORDER" --out "$OUT/keyboard.tsv" --listen "$SECONDS_TO_RECORD" 2>/dev/null \
  || { log_error "Không ghi được (quyền Accessibility?)"; log_facts "exit: 2"; exit 2; }

log_step "key-sender gửi cùng chuỗi phím (không tới app nào)"
"$RECORDER" --out "$OUT/key-sender.tsv" -- "$SENDER" --keys "$KEYS" --delay 80 2>/dev/null \
  || { log_error "Không ghi được phím của key-sender"; log_facts "exit: 2"; exit 2; }

table() { # file
  awk -F'\t' '{
      printf "  %-5s %4s  indep %-10s dev %-6s state %2s  kbd %3s  pid %-6s gap %s\n", $1, $2, $10, $11, $8, $9, $7, $5
    }' "$1"
}
print -r -- "--- bàn phím thật (mọi nguồn trong lúc ghi; cột pid cho biết nguồn)"
table "$OUT/keyboard.tsv"
print -r -- "--- key-sender"
table "$OUT/key-sender.tsv"
keyboard_events=$(wc -l < "$OUT/keyboard.tsv" | tr -d ' ')
log_facts "keyboard_events: $keyboard_events" "evidence: $OUT" "exit: $(( keyboard_events ? 0 : 1 ))"
(( keyboard_events )) || { log_error "Không có phím nào trong $SECONDS_TO_RECORD giây ghi bàn phím"; log_done; exit 1; }
log_done "Đã ghi"
