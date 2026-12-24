#!/bin/zsh
# Measures when macOS tells a process that Dấu was turned on or off, or that the input source changed, against when the change can be read (docs/internal/research/InputMethodInstall.md section 10.10).
# Side effects: builds
#
# Usage: scripts/research/input-source-events/run.sh [--seconds N]
#   --seconds N   how long to listen (default 120, 5 to 900)
#
# Only reads and listens. Meanwhile someone removes Dấu with "–" and adds it back with "+" in
# System Settings > Keyboard > Input Sources, and switches the input source a few times.
# One line per event, in ms since the first: "stored-changed" is when a process reading every
# 5 ms sees the stored list change; "stored-observed" (key-value observation of the preference)
# and "enabled-notified" (kTISNotifyEnabledKeyboardInputSourcesChanged) are when a waiting
# process is told, with the state it reads then; "selected-notified" is followed by
# "selected-caught-up" when Text Input Sources still answered the old source.
# The events go to build/input-source-events/<time>/events.tsv.
# Exit status: 0 done; 1 the tool did not build or nothing happened while listening; 2 a bad call.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/args.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

seconds=120
while (( $# )); do
  case $1 in
    --seconds) arg_int "$@"; seconds=$2; shift 2 ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
(( seconds >= 5 && seconds <= 900 )) || arg_missing "--seconds cần số từ 5 tới 900, nhận $seconds"

tool=$(dau_swift_tool input-source-events "${0:A:h}/InputSourceEvents.swift") || exit 1
out=$ROOT/build/input-source-events/$(date +%Y%m%d-%H%M%S)
mkdir -p "$out"

log_step "Nghe trong $seconds giây: gỡ Dấu bằng –, thêm lại bằng +, rồi đổi nguồn đầu vào vài lần"
$tool reader $seconds > "$out/reader.tsv" &
$tool listener $seconds > "$out/listener.tsv" &
wait

sort -n "$out/reader.tsv" "$out/listener.tsv" \
  | awk -F'\t' -v OFS='\t' 'NR == 1 { start = $1 } { $1 = sprintf("%.1f", $1 - start); print }' > "$out/events.tsv"
cat "$out/events.tsv"
events=$(grep -vc -- '-start' "$out/events.tsv")
log_facts "events: $events" "evidence: $out"
(( events > 0 )) || { log_error "Không có thay đổi nào trong lúc nghe"; log_done "Không đo được"; exit 1; }
log_done "Đã nghe xong"
