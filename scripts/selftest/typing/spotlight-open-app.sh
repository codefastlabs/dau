#!/bin/zsh
# Types the name of an app into Spotlight, presses Return and says which app came to the front.
# Side effects: builds, takes the screen, changes input source, kills processes
#
# Usage: scripts/selftest/typing/spotlight-open-app.sh --yes [--runs N] [--source ID] [--out DIR]
#        scripts/selftest/typing/spotlight-open-app.sh --dry-run
#   --yes        run it: Spotlight opens TextEdit and Font Book in turn, and the run quits them
#   --runs N     times each name is typed with Return right after it (default 3)
#   --source ID  dau (default), or apple for macOS's own Vietnamese Telex
#   --out DIR    where the evidence goes (default build/spotlight-open-app/<time>)
#   --dry-run    print the plan, open nothing (exit 0)
# A call without --yes prints the plan and exits 2.
#
# Telex changes some letters of a name while it is typed: "textedit" shows "tễtdit" and "font book"
# "font bôk". Dấu gives the letters back at Return (D4), when Spotlight has already searched for the text
# before that. Does the app open all the same? The control is the name with a space after it, which
# gives the letters back too, and a second for Spotlight to search again before Return.
#
# Each app is asked for while the other one is in front, so a key that misses the box stays within this
# run. Neither may run at the start. Another app that comes to the front is named and left as it is,
# and the run stops.
#
# Evidence: results.tsv, one line a try: time, source, keys, way, text before Return (control only),
# app in front afterwards, ms until it was, result.
# Exit status: 0 every name opened its app; 1 some did not; 2 a bad call or a precondition that is not
# met; 3 stopped, another app came to the front; 5 every name that was typed opened its app, but some
# try gave no result.
set -uo pipefail
zmodload zsh/datetime
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/args.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/swift-tool.sh"
source "$ROOT/scripts/lib/source-shortcut.sh"
source "$HERE/typing-common.sh"

SPOTLIGHT=com.apple.campo
APPLE_TELEX=com.apple.inputmethod.VietnameseIM.VietnameseTelex
# The app each name opens, and the app in front while it is typed.
typeset -A APP=('textedit' com.apple.TextEdit 'font book' com.apple.FontBook)
typeset -A BEHIND=('textedit' com.apple.FontBook 'font book' com.apple.TextEdit)

RUNS=3 YES=0 DRY=0 SOURCE_NAME=dau OUT=""
while (( $# )); do
  case $1 in
    --runs)    arg_int "$@"; RUNS=$2; shift 2 ;;
    --source)  arg_value "$@"; SOURCE_NAME=$2; shift 2 ;;
    --out)     arg_value "$@"; OUT=$2; shift 2 ;;
    --yes)     YES=1; shift ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
(( RUNS >= 1 )) || arg_missing "--runs phải là số nguyên dương"
[[ $SOURCE_NAME == (dau|apple) ]] || arg_missing "--source chỉ nhận dau hoặc apple"
(( DRY && YES )) && arg_conflict --dry-run --yes
if (( DRY || ! YES )); then
  log_step "Gõ tên ứng dụng vào Spotlight rồi bấm Return"
  log_detail "tên: ${(j:, :)${(@ok)APP}}; mỗi tên $RUNS lượt bấm Return ngay và một lượt đối chứng, khoảng $(( ${#APP} * (RUNS + 1) * 6 )) giây"
  log_detail "chiếm màn hình; mở TextEdit và Font Book rồi thoát, cuối lượt trả nguồn đầu vào"
  (( DRY )) && { log_done "kế hoạch, không chạy gì"; exit 0; }
  arg_missing "Chưa xác nhận: thêm --yes (hoặc --dry-run để chỉ xem kế hoạch)"
fi

BOXES="$(dau_swift_tool text-boxes "$HERE/TextBoxes.swift")" || exit 2
KEY_SENDER="$(dau_swift_tool key-sender "$ROOT/scripts/lib/KeySender.swift")" || exit 2
INPUT_SOURCE="$(dau_swift_tool input-source "$ROOT/scripts/lib/InputSource.swift")" || exit 2
front_app() { "$BOXES" front 2>/dev/null; }
is_running() { "$BOXES" running "$1" 2>/dev/null; }
box_is_open() { "$BOXES" focused $SPOTLIGHT >/dev/null 2>&1; }

[[ "$("$BOXES" locked)" == 0 ]] || log_die 2 "Màn hình đang khoá: không gõ được."
for bundle in ${(v)APP}; do
  is_running $bundle && log_die 2 "$bundle đang chạy: thoát nó rồi chạy lại, vì lượt này tự mở và thoát nó"
done
case $SOURCE_NAME in
  dau)   SOURCE="$("$INPUT_SOURCE" enabled com.codefastlabs.dau.inputmethod.Dau | grep '\.vi$' | head -1)" ;;
  apple) SOURCE="$("$INPUT_SOURCE" enabled $APPLE_TELEX | head -1)" ;;
esac
[[ -n $SOURCE ]] || log_die 2 "Nguồn đầu vào cần đo chưa được bật (script không tự bật, N4)."

[[ -n $OUT ]] || OUT="$ROOT/build/spotlight-open-app/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT" || log_die 2 "Không tạo được thư mục $OUT"
RESULTS="$OUT/results.tsv"
WORK="$(mktemp -d)"
print -r -- "" > "$WORK/ghi-chu.txt"
[[ -s $RESULTS ]] || print -r -- $'time\tsource\tkeys\tway\ttext_before_return\tfront\tms\tresult' > "$RESULTS"
START_SOURCE="$("$INPUT_SOURCE" current 2>/dev/null)" START_FRONT="$(front_app)"

quit_app() { # bundle: only the two this run opened
  is_running $1 || return 0
  "$BOXES" quit $1 2>/dev/null
  wait_until -i 0.2 8 eval '! is_running '$1 || { log_warn "$1 chưa thoát, có thể đang hỏi lưu"; return 1; }
}
cleanup() {
  trap - EXIT INT TERM
  box_is_open && "$BOXES" esc $SPOTLIGHT 2>/dev/null
  local bundle
  for bundle in ${(v)APP}; do quit_app $bundle; done
  is_current_source "$START_SOURCE" || "$INPUT_SOURCE" select "$START_SOURCE" >/dev/null 2>&1
  [[ -n $START_FRONT ]] && open -b "$START_FRONT" 2>/dev/null
  rm -rf "$WORK"
}
trap cleanup EXIT
trap 'log_error "Dừng giữa chừng"; exit 2' INT TERM

send() { "$KEY_SENDER" --keys "$1" --delay 80 --jitter 30 --word-pause 0 >/dev/null 2>&1; }
bring_front() { # bundle; TextEdit without a file would ask for one, and take Return for an answer
  local file=()
  [[ $1 == com.apple.TextEdit ]] && file=("$WORK/ghi-chu.txt")
  open -b $1 $file && wait_until -i 0.2 15 eval '[[ "$(front_app)" == '$1' ]]' && sleep 0.8  # Fixed: its window opens after it is in front
}
try() { # name way
  local name=$1 way=$2 want=$APP[$1] behind=$BEHIND[$1] shown=- front began ms result
  quit_app $want && bring_front $behind || { log_warn "$name: không đưa được $behind lên trước"; return 2; }
  send "$(spotlight_keys)"
  wait_until -i 0.1 4 box_is_open || { log_warn "$name: ô Spotlight không hiện"; return 2; }
  is_current_source "$SOURCE" || { switch_to_source "$SOURCE" send || "$INPUT_SOURCE" select "$SOURCE" >/dev/null 2>&1; sleep 0.4; }  # Fixed: the input method starts for the box after the switch
  send '{cmd+a}{delete}'
  if [[ $way == at-once ]]; then
    send "$name{return}"
  else
    send "$name "
    sleep 1  # The person sees the right app listed before pressing Return
    shown="$("$BOXES" text $SPOTLIGHT 2>/dev/null)"
    send '{return}'
  fi
  began=$EPOCHREALTIME
  wait_until -i 0.05 6 eval '[[ "$(front_app)" != "'$behind'" ]]'
  front="$(front_app)"; ms=$(printf '%.0f' $(( (EPOCHREALTIME - began) * 1000 )))
  if [[ $front == $want ]]; then result=ok; else result=wrong; fi
  print -r -- "$(date '+%Y-%m-%d %H:%M:%S')"$'\t'"$SOURCE_NAME"$'\t'"$name"$'\t'"$way"$'\t'"$shown"$'\t'"$front"$'\t'"$ms"$'\t'"$result" >> "$RESULTS"
  if [[ $result == ok ]]; then log_ok "$name  $way: mở đúng sau $ms ms"; return 0; fi
  log_error "$name  $way: ứng dụng ở trước là $front, ô Spotlight $(box_is_open && print "còn mở, chữ «$("$BOXES" text $SPOTLIGHT 2>/dev/null)»" || print "đã đóng")"
  [[ $front == $behind ]] || return 3
  return 1
}

OK=0 WRONG=0 NONE=0 STOP=0
log_step "Gõ tên ứng dụng vào Spotlight rồi bấm Return, bằng $([[ $SOURCE_NAME == dau ]] && print Dấu || print 'Telex của Apple')"
for (( run = 1; run <= RUNS + 1; run++ )); do
  for name in ${(ok)APP}; do
    try "$name" $( (( run <= RUNS )) && print at-once || print after-a-look )
    case $? in 0) (( OK++ )) ;; 1) (( WRONG++ )) ;; 3) (( WRONG++ )); STOP=1; break 2 ;; *) (( NONE++ )) ;; esac
    box_is_open && { "$BOXES" esc $SPOTLIGHT 2>/dev/null; sleep 0.4; }  # Fixed: the panel closes after the key
  done
done
log_facts "source: $SOURCE_NAME" "evidence: ${OUT#$ROOT/}" "pass: $OK" "wrong: $WRONG" "no_result: $NONE"
(( STOP )) && { log_done "dừng giữa chừng: ứng dụng khác lên trước"; exit 3; }
(( WRONG )) && { log_done "có tên không mở đúng ứng dụng"; exit 1; }
(( NONE )) && { log_done "có lượt không có kết quả"; exit 5; }
log_done
