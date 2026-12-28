#!/bin/zsh
# Types into the text boxes of apps, one box after another, from the list in text-boxes.tsv, and
# says of each box whether the text came out right.
# Side effects: builds, takes the screen, changes input source, changes user settings
#
# Usage: scripts/selftest/typing/boxes.sh (--apps A,B | --cases A/BOX,B/BOX | --all) [options]
#   --apps A,B      every box of these apps that is full or short in the list and whose way is known
#   --cases A/BOX   these boxes, comma-separated, whatever their depth
#   --all           the boxes of every app
#   --source ID     dau (default), or apple for macOS's own Vietnamese Telex, the control of a box
#                   that came out wrong
#   --underline     type with the app's underline rule on, also in an app without the "Đề xuất" label
#   --in-place      type with that rule off, also in an app with the label
#   --runs N        runs per sentence (default 1)
#   --pace MS       the pause between two keys, give or take three eighths (default 80)
#   --sentences F   type the sentences of the file F in every box, as spotlight-sentences.tsv, whose
#                   head explains the columns
#   --look          put the caret in each box and list what the window shows, but type nothing
#   --record        write the results of Dấu into the typed column of text-boxes.tsv
#   --out DIR       where the evidence goes (default build/text-boxes/<time>)
#   --dry-run       check the call and print the boxes, the sentences and the time they take
# Without --apps, --cases or --all the script prints the plan and exits 2, opening nothing.
#
# For each box: opens the app, follows the steps of the open column, checks that the box with the
# focus is a text box that holds nothing (or, with start "filled", text the first key replaces),
# selects Dấu with the system's shortcut, types, reads the box through the Accessibility API
# (TextBoxes.swift; with start "copy" through ⌘A ⌘C, for an app that shows its text to nobody),
# empties it and follows the leave column. ⌫ is pressed as a person does: again when the letter is
# still there, as in a box where the first one only drops a suggestion. A short box that comes out
# wrong gets the other sentences too, each with one kind of typing, to tell which kind goes wrong.
# An app that carries Dấu's "Đề xuất" label is typed in with its underline rule on, as Dấu asks the
# user to set it; the rule is put back after. Return is never sent, so no message goes out, no file
# is renamed or saved and no event is made. A failed step gives no result for that box, and the run
# goes on.
#
# Steps, separated by " ; ":
#   menu PATH         a menu command, "File>New Note"
#   key KEYS          keys of KeySender.swift, "{cmd+f}"
#   button NAME       a button of the window or its sheet
#   dismiss NAME      the same button when the app asks something, as Mail does about an empty draft
#   focus KIND LABEL  the box of that role whose label, identifier or web class holds LABEL, or with
#                     "=LABEL" is exactly it (the box of a conversation is not the one of a new one)
#   wait MS           for a window nothing else shows is ready
#   web               builds the interface tree of a Chromium page
#   folder            a Finder window on a folder of this run, with the files "Anh thu", "Anh dong"
#   pick NAME         selects that file in it
#   page              the test page of this run in the browser
#   text              a text file of this run in the app
#   reminder          a new reminder with a title of this run, and drop-reminder deletes that one
#   repo              a folder of this run with a git repository that has one new file
#   own-repo          the same folder in a VS Code with settings of this run, which does not ask whether
#                     to trust it; closed at the end of the box
#   pages             a new Pages document, closed without saving
#   spotlight         the box that Command-Space opens, over a text file of this run in TextEdit: a key
#                     the closed box misses goes there, not to an app of the user's
#   esc, close        Esc to the app; its front window's close button
#   ours TITLE        the front window is one this run has just made, when its title holds TITLE
#   close-ours        closes the tab or window of this run's page, file or folder, known by its title
# The menu paths are those of macOS in English.
#
# Before every sentence the app must be in front, the same box must hold the focus and Dấu must be
# the current source. Another app in front means that someone uses the Mac: the whole run stops.
# The screen must be unlocked. After a box the app's windows are searched for the last sentence, and
# what is still there is named. Apps the run opened are quit at the end, the ordinary way; the
# input source, the clipboard and the app in front are put back.
#
# Evidence: every sentence is printed with the keys sent, the text read back and the expected one, so
# a person can check the typing too. results.tsv in --out holds the same, one line per sentence:
# time, app, version, box, sentence, keys sent, their number, run, result, text read back, expected
# text, reason; <app>-<box>-<sentence>-<run>.sent the pauses in ms between them, "look" before one
# that followed a look at the box. They hold only what this script typed. <app>-<box>.png shows
# where the text went in an app that names no box.
# Exit: 0 every sentence right (or --look, --dry-run); 1 some text wrong; 2 a bad call or a failed
# preparation; 3 stopped, someone used the Mac; 5 no wrong text, but some box gave no result.
set -uo pipefail
zmodload zsh/datetime
export LC_ALL=en_US.UTF-8  # without it pbpaste gives a question mark for every Vietnamese letter
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/args.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/swift-tool.sh"
source "$ROOT/scripts/lib/source-shortcut.sh"
source "$ROOT/scripts/lib/app-bundles.sh"
source "$ROOT/scripts/lib/bundle-info.sh"
source "$ROOT/scripts/lib/page-frame.sh"
source "$ROOT/scripts/lib/underline-rule.sh"
source "$HERE/typing-common.sh"

LIST="$HERE/text-boxes.tsv"
APPLE_TELEX=com.apple.inputmethod.VietnameseIM.VietnameseTelex
# The pace of the regression run: a fast typist.
PACE_MS=80
# Seconds a sentence takes in the regression run (docs/internal/Compatibility.md, start of section 5),
# and a box to open and leave.
SECONDS_PER_SENTENCE=12 SECONDS_PER_BOX=8

# The sentences, by the text column. The first is the one a short box gets: it has a mark added
# after the space, a letter taken back inside a word and an English word. Ask
# scripts/check-typing-change/check.sh --keys what a new sentence types before it goes in here.
typeset -A SENTENCES
SENTENCES[sentence]='fixes|Hom ⌫o nay minhf mungf⌫⌫⌫uwngf sinh nhaatj banj, hoc ⌫j onlinr⌫e raats vui |Hôm nay mình mừng sinh nhật bạn, học online rất vui
plain|Chungs minhf cungf hocj tieengs Vieetj thaatj vui |Chúng mình cùng học tiếng Việt thật vui
back|Tooi yeeu Ha Nooij←←←←f|Tôi yêu Hà Nội
english|Quans Sunrise mowr cuwar, web server chayj toots |Quán Sunrise mở cửa, web server chạy tốt
overtype|Hoom nay trowif ddepj{cmd+a}Chucs muwngf |Chúc mừng
short-forms|Nhowf em noopj 50.000dd cho Sowr GDDDDT |Nhờ em nộp 50.000đ cho Sở GDĐT'
SENTENCES[name]='fixes|Sinh nhaatj me ⌫j nawm mowis|Sinh nhật mẹ năm mới
plain|Anhr Haf Nooij muaf thu|Ảnh Hà Nội mùa thu
back|Tooi yeeu Ha Nooij←←←←f|Tôi yêu Hà Nội
english|Quans Sunrise mowis|Quán Sunrise mới
overtype|Banr nhaps{cmd+a}Kees hoachj nawm mowis|Kế hoạch năm mới'
SENTENCES[word]='fixes|mungf⌫⌫⌫uwngf|mừng
plain|truowngf|trường
overtype|nhaf{cmd+a}vieecj|việc'
SENTENCES[query]='pauses|thowif tieets{wait:900} haf noi{wait:900}⌫oij|thời tiết hà nội
plain|quans phowr ngon gaanf ddaay|quán phở ngon gần đây
back|bieenr Nha Trang ddej⌫epj|biển Nha Trang đẹp
english|lichj web server mowis|lịch web server mới
overtype|vieecj lamf{cmd+a}khoas hocj tieengs Anh|khoá học tiếng Anh'
SENTENCES[event]='fixes|Hopj nhoms luc ⌫s 5 giowf chieeuf mai |Họp nhóm lúc 5 giờ chiều mai
plain|Ddi khams rawng saus giowf sangs |Đi khám răng sáu giờ sáng
back|Hopj lowps Ha Nooij←←←←f|Họp lớp Hà Nội
english|Hojc online cungf Sunrise toois nay |Học online cùng Sunrise tối nay
overtype|Mua hoa{cmd+a}Mua banhs sinh nhaatj |Mua bánh sinh nhật'

typeset -a APPS CASES
ALL=0 DRY=0 LOOK=0 RECORD=0 UNDERLINE="" RUNS=1 SOURCE_NAME=dau OUT="" FILE=""
while (( $# )); do
  case $1 in
    --apps)    arg_list APPS "$@"; shift 2 ;;
    --cases)   arg_list CASES "$@"; shift 2 ;;
    --all)     ALL=1; shift ;;
    --source)  arg_value "$@"; SOURCE_NAME=$2; shift 2 ;;
    --runs)    arg_int "$@"; RUNS=$2; shift 2 ;;
    --pace)    arg_int "$@"; PACE_MS=$2; shift 2 ;;
    --sentences) arg_value "$@"; FILE=$2; shift 2 ;;
    --look)    LOOK=1; shift ;;
    --underline) UNDERLINE+=on; shift ;;
    --in-place) UNDERLINE+=off; shift ;;
    --record)  RECORD=1; shift ;;
    --out)     arg_value "$@"; OUT=$2; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
(( ALL && ${#APPS} )) && arg_conflict --all --apps
(( ALL && ${#CASES} )) && arg_conflict --all --cases
(( ${#APPS} && ${#CASES} )) && arg_conflict --apps --cases
[[ $SOURCE_NAME == (dau|apple) ]] || arg_missing "--source chỉ nhận dau hoặc apple"
(( RECORD && LOOK )) && arg_conflict --record --look
[[ $RECORD == 1 && $SOURCE_NAME == apple ]] && arg_conflict --record "--source apple"
[[ $UNDERLINE == (on|off|) ]] || arg_conflict --underline --in-place
[[ -n $UNDERLINE && $SOURCE_NAME == apple ]] && arg_conflict "--underline, --in-place" "--source apple"
(( RUNS >= 1 )) || arg_missing "--runs phải là số nguyên dương"
(( PACE_MS >= 10 )) || arg_missing "--pace phải từ 10 ms trở lên"
PACE=(--delay $PACE_MS --jitter $(( PACE_MS * 3 / 8 )) --word-pause 0)
[[ -z $FILE || -s $FILE ]] || arg_missing "--sentences: không đọc được $FILE"
[[ -n $FILE && $RECORD == 1 ]] && arg_conflict --sentences --record

# The rows to go through: whole lines of the list, in its order, so an app's boxes stay together.
typeset -a ROWS
typeset -A KNOWN_APPS KNOWN_BOXES
while IFS= read -r line; do
  [[ -z $line || $line == \#* || $line == app$'\t'* ]] && continue
  f=("${(@ps:\t:)line}")
  KNOWN_APPS[$f[1]]=1 KNOWN_BOXES[$f[1]/$f[2]]=1
  if (( ${#CASES} )); then
    (( ${CASES[(Ie)$f[1]/$f[2]]} )) && ROWS+=("$line")
  elif [[ $f[5] == (full|short) && $f[7] != '?' ]] && (( ALL || ${APPS[(Ie)$f[1]]} )); then
    ROWS+=("$line")
  fi
done < "$LIST"
for a in "${APPS[@]}"; do (( ${+KNOWN_APPS[$a]} )) || arg_missing "Không có ứng dụng $a trong text-boxes.tsv"; done
for c in "${CASES[@]}"; do (( ${+KNOWN_BOXES[$c]} )) || arg_missing "Không có ô $c trong text-boxes.tsv"; done

sentences_of() { # depth text → lines "id|keys|expect", of a file "id|keys|expect|kept"
  if [[ -n $FILE ]]; then grep -v -e '^#' -e '^$' -e $'^id\t' "$FILE" | cut -f1-4 | tr '\t' '|'; return; fi
  local all="${SENTENCES[$2]:-}"
  if [[ $1 == full ]]; then print -r -- "$all"; else print -r -- "${all%%$'\n'*}"; fi
}

# --- the plan ------------------------------------------------------------------------
seconds_of() { # keys: the pauses it names, a pause for each key, then the reading back
  local rest="$1" ms=0
  while [[ $rest == *'{wait:'* ]]; do
    rest="${rest#*\{wait:}"; (( ms += ${rest%%\}*} )); rest="${rest#*\}}"
  done
  print $(( (ms + ${#${(S)1//\{*\}/x}} * PACE_MS) / 1000 + 2 ))
}
print_plan() {
  local row line n total=0
  local -a f lines
  for row in "${ROWS[@]}"; do
    f=("${(@ps:\t:)row}")
    lines=("${(@f)$(sentences_of $f[5] $f[6])}")
    n=$(( ${#lines} * RUNS ))
    (( total += SECONDS_PER_BOX ))
    if [[ -n $FILE ]]; then for line in "${lines[@]}"; do (( total += RUNS * $(seconds_of "${${line#*|}%%|*}") )); done
    else (( total += n * SECONDS_PER_SENTENCE )); fi
    log_detail "$f[1]/$f[2]  $f[3]  · $n câu"
  done
  log_detail "${#ROWS} ô, khoảng $(( (total + 59) / 60 )) phút"
}
if (( ! ALL && ! ${#APPS} && ! ${#CASES} )); then
  log_step "Chưa chọn ô: dùng --apps, --cases hoặc --all"
  log_die 2 "Không mở ứng dụng nào, không gõ (xem ${ZSH_ARGZERO} --help)"
fi
(( ${#ROWS} )) || log_die 2 "Không ô nào gõ được: chưa biết cách mở, đã gõ hoặc bị bỏ (cột depth và open của text-boxes.tsv)"
if (( DRY )); then
  log_step "Chỉ kiểm lời gọi (--dry-run), không mở ứng dụng, không gõ"
  print_plan
  log_done "lời gọi hợp lệ"
  exit 0
fi

# --- preparation ---------------------------------------------------------------------
BOXES="$(dau_swift_tool text-boxes "$HERE/TextBoxes.swift")" || exit 2
KEY_SENDER="$(dau_swift_tool key-sender "$ROOT/scripts/lib/KeySender.swift")" || exit 2
INPUT_SOURCE="$(dau_swift_tool input-source "$ROOT/scripts/lib/InputSource.swift")" || exit 2
SYSTEM_CORRECTION="$(dau_swift_tool system-correction "$HERE/SystemCorrection.swift")" || exit 2
CLIPBOARD="$(dau_swift_tool clipboard "$ROOT/scripts/lib/Clipboard.swift")" || exit 2
[[ "$("$BOXES" locked)" == 0 ]] || log_die 2 "Màn hình đang khoá: không gõ được."
IM_BUNDLE="$HOME/Library/Input Methods/DauInputMethod.app"
IM_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$IM_BUNDLE/Contents/Info.plist" 2>/dev/null)" \
  || log_die 2 "Chưa cài bộ gõ: chạy scripts/dev/install-app.sh"
if [[ $SOURCE_NAME == apple ]]; then
  SOURCE="$("$INPUT_SOURCE" enabled "$APPLE_TELEX" | head -1)"
else
  SOURCE="$("$INPUT_SOURCE" enabled "$IM_ID" | grep '\.vi$' | head -1)"
  [[ "$(typing_method)" == telex ]] || log_die 2 "Câu thử gõ theo Telex, mà Dấu đang đặt cách gõ $(typing_method)."
fi
[[ -n $SOURCE ]] || log_die 2 "Nguồn đầu vào cần đo chưa được bật (script không tự bật, N4)."

[[ -n $OUT ]] || OUT="$ROOT/build/text-boxes/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT" || log_die 2 "Không tạo được thư mục $OUT"
RESULTS="$OUT/results.tsv"
[[ -s $RESULTS ]] || print -r -- $'time\tapp\tversion\tbox\tsentence\tkeys\tsent\trun\tresult\tgot\texpect\treason' > "$RESULTS"
WORK="$(mktemp -d)/Dau"
mkdir -p "$WORK"
: > "$WORK/Anh thu"; : > "$WORK/Anh dong"
print -r -- "" > "$WORK/ghi-chu.txt"
REMINDER="Dấu gõ thử, xoá được"
REPO="$WORK/thu-go"
mkdir -p "$REPO" && git -C "$REPO" init -q && print -r -- "Mua hoa" > "$REPO/viec.txt"
PAGE_TITLE="Dấu gõ thử từng ô"
{ # Without the offer to translate it, which some browsers put over the page.
  page_open "$PAGE_TITLE" "Từng ô của trình duyệt" "Ô trong trang, thanh địa chỉ và ô tìm" '<meta name="google" content="notranslate">'
  print -r -- '<input class="field" style="flex: none" placeholder="Ô một dòng" autocomplete="off">'
  page_close "${${SENTENCES[name]%%$'\n'*}##*|}"
} > "$WORK/page.html"
"$CLIPBOARD" save "${WORK:h}/clipboard.plist" || log_die 2 "Không giữ được clipboard"
START_SOURCE="$("$INPUT_SOURCE" current 2>/dev/null)"
front_app() { "$BOXES" front 2>/dev/null; }
is_running() { "$BOXES" running "$1" 2>/dev/null; }
START_FRONT="$(front_app)"
typeset -a OPENED LEFT
RULE_BUNDLE="" RULE_WAS=""
NET=com.apple.TextEdit NET_OPEN=0

put_rule_back() {
  [[ -n $RULE_BUNDLE ]] || return 0
  underline_rule_store "$RULE_BUNDLE" "$RULE_WAS" 2>/dev/null \
    || log_warn "Chưa trả lại được quy tắc gạch chân của $RULE_BUNDLE (trước đó: $RULE_WAS)"
  RULE_BUNDLE=""
}
cleanup() {
  trap - EXIT INT TERM
  put_rule_back
  if (( NET_OPEN )); then "$BOXES" esc com.apple.campo 2>/dev/null; sleep 0.3; close_net; fi  # Fixed: as for the step esc
  local b
  for b in "${OPENED[@]}"; do
    is_running "$b" || continue
    "$BOXES" quit "$b" 2>/dev/null
    wait_until -i 0.4 8 eval '! is_running "$b"' || log_warn "$b chưa thoát, có thể đang hỏi lưu: đóng tay giúp, script không trả lời thay"
  done
  [[ "$("$INPUT_SOURCE" current 2>/dev/null)" == "$START_SOURCE" ]] || "$INPUT_SOURCE" select "$START_SOURCE" >/dev/null 2>&1
  "$CLIPBOARD" restore "${WORK:h}/clipboard.plist" 2>/dev/null || log_warn "Không khôi phục được clipboard"
  [[ -n $START_FRONT ]] && open -b "$START_FRONT" 2>/dev/null
  rm -rf "${WORK:h}"
}
trap cleanup EXIT
trap 'log_error "Dừng giữa chừng"; exit 2' INT TERM

# --- steps ---------------------------------------------------------------------------
REASON=""
send() { "$KEY_SENDER" --keys "$1" --delay 150 --jitter 0 --word-pause 0 >/dev/null 2>&1; }
title_of() { "$BOXES" title "$BUNDLE" 2>/dev/null; }
open_net() { # this run's empty text file, in front, under the box of Spotlight
  (( NET_OPEN )) && return 0
  local BUNDLE=$NET APP_BEFORE="" OURS=""
  opened_ours ghi-chu "$WORK/ghi-chu.txt" && NET_OPEN=1
}
close_net() { # says so when a key missed the box
  (( NET_OPEN )) || return 0
  local BUNDLE=$NET OURS=ghi-chu stray
  stray="$(tidy "$("$BOXES" text $NET 2>/dev/null)")"
  [[ -z $stray ]] || log_warn "Có phím không vào ô Spotlight mà rơi xuống tệp của lượt này: «$stray»"
  close_ours
  NET_OPEN=0
}
bring_app() { # [file]: opens the app, or brings it to the front, and waits for a window
  if ! is_running "$BUNDLE"; then OPENED+=("$BUNDLE")
  elif [[ -z $APP_BEFORE ]]; then title_of >/dev/null && APP_BEFORE=window || APP_BEFORE=empty; fi
  open -b "$BUNDLE" "$@" 2>/dev/null || { REASON="không mở được $BUNDLE"; return 1; }
  wait_until -i 0.2 15 eval '[[ "$(front_app)" == "$BUNDLE" ]]' || { REASON="$BUNDLE không lên trước sau 15 giây"; return 1; }
  wait_until -i 0.3 10 eval 'title_of >/dev/null' || { REASON="$BUNDLE không có cửa sổ nào sau 10 giây"; return 1; }
}
opened_ours() { # title-part file: opens this run's file and waits for its window or tab
  local title_part="$1" try
  # An app that is still restoring its own windows can drop the file: ask again.
  for try in 1 2 3; do
    bring_app "$2" || return 1
    wait_until -i 0.3 5 eval '[[ "$(title_of)" == *"$title_part"* ]]' && { OURS="$title_part"; return 0; }
  done
  REASON="$BUNDLE không hiện ${2:t}"; return 1
}
close_pages() { # the document this run made, by its name: others are the user's
  [[ $BUNDLE == com.apple.Pages && -n $OURS ]] || return 0
  osascript -e 'on run argv' -e 'tell application id "com.apple.Pages" to close (every document whose name is (item 1 of argv)) saving no' -e 'end run' "$OURS" >/dev/null 2>&1
  OURS=""
}
close_ours() { # only what this run opened: its title says so
  [[ $BUNDLE == com.apple.Pages ]] && { close_pages; return; }
  [[ -n $OURS ]] || return 0
  if [[ $BUNDLE == com.apple.finder ]]; then
    # A search leaves a second window, named after the folder too.
    local n
    for n in 1 2 3; do
      [[ "$(title_of)" == *"$OURS"* ]] || return 0
      "$BOXES" close "$BUNDLE" 2>/dev/null; sleep 0.5  # Fixed: the window closes after the press
    done
  elif [[ "$(title_of)" == *"$OURS"* ]]; then
    # The key goes to the app in front, which is the user's when somebody uses the Mac.
    if [[ "$(front_app)" == "$BUNDLE" ]]; then send '{cmd+w}'; sleep 0.5  # Fixed: the tab closes after the key
    else LEFT+=("«$OURS» trong $BUNDLE"); fi
  fi
}
reminder_gone() { # closes the row being edited, then deletes the reminder with this run's title
  "$BOXES" holds "$BUNDLE" "$REMINDER" || return 0
  "$BOXES" esc "$BUNDLE"; sleep 0.4  # Fixed: the row closes after the key
  "$BOXES" row "$BUNDLE" "$REMINDER" 2>/dev/null && "$BOXES" menu "$BUNDLE" "Edit>Delete" 2>/dev/null
  sleep 0.6; "$BOXES" button "$BUNDLE" OK 2>/dev/null  # Fixed: the notice of the first deletion shows after it
  return 1
}
run_step() { # step
  local verb="${1%% *}" rest="${1#* }" err  # one step of the open or leave column
  [[ $1 == *' '* ]] || rest=""
  case $verb in
    menu)      err="$("$BOXES" menu "$BUNDLE" "$rest" 2>&1)" || { REASON="$err"; return 1; }
               # Fixed: a sheet or a panel slides in, and nothing says when it takes keys.
               sleep 0.8 ;;
    key)       send "$rest" || { REASON="không gửi được $rest"; return 1; }; sleep 0.5 ;;  # Fixed: as for menu
    button)    err="$("$BOXES" button "$BUNDLE" "$rest" 2>&1)" || { REASON="$err"; return 1; }; sleep 0.4 ;;  # Fixed: the sheet slides out
    focus)     # A row being edited grows its smaller boxes a moment later.
               wait_until -i 0.3 4 eval 'err="$("$BOXES" focus "$BUNDLE" "${rest%% *}" "${rest#* }" 2>&1)"' || { REASON="$err"; return 1; } ;;
    dismiss)   wait_until -i 0.2 1.5 eval '"$BOXES" button "$BUNDLE" "$rest" 2>/dev/null'; sleep 0.4 ;;  # Fixed: as for button
    wait)      sleep "$(( rest / 1000.0 ))" ;;  # Fixed: the list says why this box needs it
    web)       "$BOXES" list "$BUNDLE" --web >/dev/null 2>&1; sleep 2 ;;  # Fixed: Chromium builds the tree in the background
    folder)    open "$WORK" || { REASON="Finder không mở được thư mục thử"; return 1; }
               wait_until -i 0.2 8 eval '[[ "$(title_of)" == "${WORK:t}" && "$(front_app)" == "$BUNDLE" ]]' || { REASON="Finder không hiện thư mục thử"; return 1; }
               OURS="${WORK:t}"; sleep 0.5 ;;  # Fixed: the window draws its rows
    pick)      open -R "$WORK/$rest" || { REASON="không chọn được tệp $rest"; return 1; }; sleep 0.6 ;;  # Fixed: Finder selects after it opens
    page)      opened_ours "$PAGE_TITLE" "$WORK/page.html" || return 1; sleep 0.8 ;;  # Fixed: the page takes the focus after its title shows
    text)      opened_ours ghi-chu "$WORK/ghi-chu.txt" || return 1; sleep 1 ;;  # Fixed: the editor takes the caret after the window shows
    repo)      opened_ours "${REPO:t}" "$REPO" || return 1; sleep 1.5 ;;  # Fixed: the editor reads the folder after its window shows
    reminder)  err="$("$BOXES" menu "$BUNDLE" "File>New Item" 2>&1)" || { REASON="$err"; return 1; }
               sleep 1; "$BOXES" set "$BUNDLE" "$REMINDER" || { REASON="không đặt được tên cho lời nhắc thử"; return 1; } ;;  # Fixed: the new row opens for typing
    # A reminder with notes and no title is kept under a title of the app's own: deleted by ours.
    drop-reminder) wait_until -i 0.5 10 reminder_gone || LEFT+=("lời nhắc «$REMINDER»") ;;
    own-repo)  (( ${OPENED[(Ie)$BUNDLE]} )) || { REASON="$BUNDLE đang mở sẵn: thoát nó rồi chạy lại ô này"; return 1; }
               is_running "$BUNDLE" && { "$BOXES" quit "$BUNDLE" 2>/dev/null; wait_until -i 0.4 8 eval '! is_running "$BUNDLE"' || { REASON="$BUNDLE đang mở, không mở thêm bản của lượt này"; return 1; }; }
               open -n -b "$BUNDLE" --args --user-data-dir="$WORK/vscode" --disable-workspace-trust --skip-welcome --skip-release-notes "$REPO"
               wait_until -i 0.4 20 eval '[[ "$(title_of)" == *"${REPO:t}"* && "$(front_app)" == "$BUNDLE" ]]' || { REASON="$BUNDLE không hiện ${REPO:t}"; return 1; }
               OURS="${REPO:t}"; sleep 2 ;;  # Fixed: the editor finds the repository after its window shows
    ours)      wait_until -i 0.3 8 eval '[[ "$(title_of)" == *"$rest"* ]]' || { REASON="cửa sổ ở trước không phải «$rest»"; return 1; }
               OURS="$rest" ;;
    close-ours) close_ours ;;
    pages)     close_pages
               osascript -e 'tell application id "com.apple.Pages" to make new document' >/dev/null 2>&1 \
                 || { REASON="Pages không tạo được tài liệu mới"; return 1; }
               sleep 1.2; OURS="$(title_of)" ;;  # Fixed: the caret enters the body after the window shows
    spotlight) open_net || return 1
               send "$(spotlight_keys)"; wait_until -i 0.2 4 eval '"$BOXES" focused "$BUNDLE" >/dev/null 2>&1' || { REASON="ô Spotlight không hiện"; return 1; } ;;
    esc)       "$BOXES" esc "$BUNDLE" 2>/dev/null; sleep 0.3 ;;  # Fixed: the panel closes after the key
    close)     "$BOXES" close "$BUNDLE" 2>/dev/null; sleep 0.4 ;;  # Fixed: the window closes after the press
    *)         REASON="bước lạ: $verb"; return 1 ;;
  esac
}
run_steps() { # "step ; step"
  [[ $1 == - ]] && return 0
  local step
  for step in "${(@s: ; :)1}"; do run_step "$step" || return 1; (( ++STEPS_DONE )); done
  return 0
}

# --- one box -------------------------------------------------------------------------
# Kind, label and identifier of the box with the focus: the same before every sentence.
focus_mark() { "$BOXES" focused "$BUNDLE" 2>/dev/null | cut -f1,3; }
box_ready() { # the start column
  local out f
  if ! out="$("$BOXES" focused "$BUNDLE" 2>&1)"; then
    [[ $1 == (copy|line) ]] || { REASON="$out"; return 1; }
    out=$'không rõ\t-\t-\tread\t?'
  fi
  f=("${(@ps:\t:)out}")
  [[ $f[1] == *AXSecureTextField* ]] && { REASON="ô mật khẩu"; return 1; }
  if [[ $f[1] != (AXTextField|AXTextArea|AXComboBox)* && $f[4] != edit ]]; then
    [[ $1 == (copy|line) ]] || { REASON="phần tử đang nhận phím ($f[1]) không phải ô gõ"; return 1; }
    # An app that draws its own boxes names none: only a window of this run is typed in.
    [[ -n $OURS && "$(title_of)" == *"$OURS"* ]] || { REASON="cửa sổ ở trước không phải của lượt này"; return 1; }
  fi
  if [[ $1 == line ]]; then
    print -rn -- Dấu | pbcopy; send '{cmd+v}'
    is_right line "$(last_line)" Dấu || { REASON="con trỏ không ở dấu nhắc lệnh"; return 1; }
    empty_box line; return
  fi
  # Some boxes report no text at all while they are empty: what ⌘A ⌘C gives then decides.
  [[ $1 == filled || $f[5] == 0 ]] && return 0
  [[ $1 != copy && $f[5] == <-> ]] && { REASON="ô đã có $f[5] ký tự, không đụng tới"; return 1; }
  [[ -z "$(tidy "$(copied_text)")" ]] || { REASON="ô đã có chữ, không đụng tới"; return 1; }
  [[ $1 == copy ]] || return 0
  # In a list or a tree the letters of a sentence are commands: a paste first shows it is a box.
  print -rn -- Dấu | pbcopy; send '{cmd+v}'
  [[ "$(tidy "$(copied_text)")" == Dấu ]] || { REASON="con trỏ không ở trong ô chữ nào"; return 1; }
  empty_box copy || { REASON="không xoá được chữ dán thử"; return 1; }
}
picture_of() { # file: what the front window shows, for a box that only ⌘A ⌘C reads
  local id; id="$("$BOXES" window "$BUNDLE" 2>/dev/null)" && screencapture -x -o -l "$id" "$1" 2>/dev/null
}
may_type() { # mark
  [[ "$("$BOXES" locked)" == 0 ]] || { REASON="màn hình đã khoá"; return 1; }
  [[ "$(front_app)" == "${${BUNDLE:#com.apple.campo}:-$NET}" ]] || { STOP=1; REASON="ứng dụng ở trước là $(front_app)"; return 1; }
  [[ "$(focus_mark)" == "$1" ]] || { REASON="con trỏ đã sang ô khác"; return 1; }
  if ! is_current_source "$SOURCE"; then
    switch_to_source "$SOURCE" send || "$INPUT_SOURCE" select "$SOURCE" >/dev/null 2>&1
    wait_until 3 is_current_source "$SOURCE" || { REASON="không chuyển được sang nguồn cần đo"; return 1; }
    sleep 0.3  # Fixed: the input method starts for the box after the switch, and nothing shows it
  fi
}
copied_text() { # what ⌘A ⌘C gives; an empty clipboard first, so that a copy that fails shows
  printf '' | pbcopy
  send '{cmd+a}{wait:100}{cmd+c}'
  wait_until -i 0.1 1 eval '[[ -n "$(pbpaste)" ]]'
  pbpaste
}
last_line() { # of a terminal, whose ⌘A ⌘C gives the whole screen
  local -a lines=("${(@f)$(copied_text)}")
  while (( ${#lines} )) && [[ $lines[-1] != *[^[:space:]]* ]]; do lines[-1]=(); done
  print -r -- "${lines[-1]:-}"
}
read_text() { # the start column
  case $1 in
    copy) copied_text ;;
    line) last_line ;;
    *)    "$BOXES" text "$BUNDLE" 2>/dev/null ;;
  esac
}
is_right() { # start got expect: a terminal's line starts with its prompt
  [[ $2 == "$3" || ( $1 == line && $2 == *[[:space:]]"$3" ) ]]
}
empty_box() { # the start column: takes back what was typed, in the box it was typed in
  if [[ $1 == line ]]; then send '{ctrl+u}'; return 0; fi
  send '{cmd+a}{delete}'
  if [[ $1 == copy ]]; then [[ -z "$(tidy "$(copied_text)")" ]]
  # Some boxes that could be read a moment ago report no text at all once they are empty.
  else wait_until -i 0.15 2 eval '[[ "$("$BOXES" focused "$BUNDLE" 2>/dev/null | cut -f5)" == (0|\?) ]]'; fi
}
tidy() { # a no-break space is how a page keeps a space at the end of a line
  local t="${1//$'\u00a0'/ }"
  while [[ $t == *[[:space:]] ]]; do t="${t%[[:space:]]}"; done
  print -r -- "$t"
}
record() { # box sentence keys sent run result got expect reason
  local field line
  line="$(date '+%Y-%m-%d %H:%M:%S')"$'\t'"$APP"$'\t'"$VERSION"
  for field in "$@"; do line+=$'\t'"${field//[$'\t\n']/ }"; done
  print -r -- "$line" >> "$RESULTS"
}
keys_planned() { "$KEY_SENDER" --keys "$1" "${PACE[@]}" --dry-run | wc -l | tr -d ' '; }
box_length() { local t; t="$("$BOXES" text "$BUNDLE" 2>/dev/null)"; print ${#t}; }
# What a person looks at the box for: ⌫, ⌥⌫ and ⌘⌫ are pressed again when nothing went, {spotlight}
# closes the box or opens it, and § is what it shows.
LOOKS=(⌫ '{opt+delete}' '{cmd+delete}' '{spotlight}' §)
next_part() { # keys → REPLY: the next look, or the keys before it
  local look
  for look in "${LOOKS[@]}"; do [[ $1 == "$look"* ]] && { REPLY="$look"; return; }; done
  REPLY="$1"
  for look in "${LOOKS[@]}"; do REPLY="${REPLY%%"$look"*}"; done
}
# The key sender does not wait after its last key: PAUSE is what KEYS end with, in ms, and REPLY the
# keys without it.
cut_last_pause() { # keys
  REPLY="$1" PAUSE=0
  local ms
  while [[ $REPLY == *'{wait:'<->'}' ]]; do
    ms="${REPLY##*\{wait:}"; (( PAUSE += ${ms%\}} )); REPLY="${REPLY%\{wait:*}"
  done
}
takes_keys() { # mark: the box has the focus, or in Spotlight a result picked with an arrow
  if [[ $BUNDLE == com.apple.campo ]]; then "$BOXES" focused "$BUNDLE" >/dev/null 2>&1
  else [[ "$(focus_mark)" == "$1" ]]; fi
}
toggle_spotlight() {
  local was=1; "$BOXES" focused "$BUNDLE" >/dev/null 2>&1; was=$?
  send "$(spotlight_keys)" || return
  # The box reads as focused for a moment after it closed.
  wait_until -i 0.1 4 eval '"$BOXES" focused "$BUNDLE" >/dev/null 2>&1; (( ($? == 0) != ('$was' == 0) ))'
}
# Sends KEYS and adds to SENT_KEYS what really went out; status of the key sender, 9 when the box lost the
# focus. SEEN_TEXT is what the box showed at §, KEPT_DELETES how many deletions the app left undone.
type_like_a_person() { # keys start trace mark
  local rest="$1" part before st presses open="$(spotlight_keys)" ended=""
  rest="${rest//\{spotlight!\}/$open}"
  SENT_KEYS="" SENT_COUNT=0 SEEN_TEXT="" KEPT_DELETES=0
  : > "$3"
  while [[ -n $rest ]]; do
    before=""
    if [[ $2 == (copy|line) ]]; then part="$rest"; else next_part "$rest"; part="$REPLY"; fi
    rest="${rest:${#part}}"
    cut_last_pause "$part"; part="$REPLY"
    case $part in
      '')            SENT_KEYS+="{wait:$PAUSE}"; sleep $(( PAUSE / 1000.0 )); continue ;;  # Fixed: the pause the sentence asks for
      §)             SEEN_TEXT="$(wait_settled -i 0.15 3 3 read_text $2)"; continue ;;
      '{spotlight}') toggle_spotlight || return 9; SENT_KEYS+="$part"; (( ++SENT_COUNT )); continue ;;
    esac
    if [[ $2 != (copy|line) ]]; then
      # Letters sent to a box that has closed would go to the app behind it.
      [[ $part == "$open"* ]] || takes_keys "$4" || return 9
      (( ${LOOKS[(Ie)$part]} )) && before="$(box_length)"
    fi
    presses=0
    while true; do
      (( ++presses ))
      [[ -z $ended ]] || printf 'look %.0f\n' $(( (EPOCHREALTIME - ended) * 1000 )) >> "$3"
      "$KEY_SENDER" --keys "$part" "${PACE[@]}" --trace "$3.part" >/dev/null 2>"$OUT/keys.err"; st=$?
      ended=$EPOCHREALTIME
      (( st == 0 )) || return $st
      SENT_KEYS+="$part"; (( SENT_COUNT += $(keys_planned "$part") ))
      cat "$3.part" >> "$3" 2>/dev/null; rm -f "$3.part"
      # A box that cannot be read has the length 0: there ⌫ is pressed once.
      (( ${before:-0} > 0 && presses < 3 )) || break
      wait_until -i 0.05 0.4 eval '[[ "$(box_length)" != "$before" ]]' && break
      (( ++KEPT_DELETES ))
    done
    if (( PAUSE )); then SENT_KEYS+="{wait:$PAUSE}"; sleep $(( PAUSE / 1000.0 )); fi  # Fixed: the pause the sentence asks for
  done
}
typeset -A VERDICT WRONG_IN
OK=0 WRONG=0 NONE=0 STOP=0 KEPT=0
type_box() { # row
  local f=("${(@ps:\t:)1}") mark line id keys expect kept run got result why trace i last=""
  local -a lines parts
  local box=$f[2] start=$f[9]
  REASON="" STEPS_DONE=0
  if ! run_steps "$f[7]" || ! box_ready $start; then
    log_warn "$APP/$box  không có kết quả: $REASON"
    record "$box" - - - - none "" "" "$REASON"; (( NONE++ )); VERDICT[$APP/$box]=none
    # A box never reached leaves nothing to leave, and its close would shut a window of the user's.
    (( STEPS_DONE )) && run_steps "$f[8]"
    return
  fi
  mark="$(focus_mark)"
  if (( LOOK )); then
    log_ok "$APP/$box  $f[3]: ${mark//$'\t'/ }"
    "$BOXES" list "$BUNDLE" --short | sed 's/^/    /'
    run_steps "$f[8]"; return
  fi
  VERDICT[$APP/$box]=ok
  lines=("${(@f)$(sentences_of $f[5] $f[6])}")
  for (( i = 1; i <= ${#lines}; i++ )); do
    line="$lines[i]"
    parts=("${(@s:|:)line}")
    id="$parts[1]" keys="$parts[2]" kept="${parts[4]:--}"
    for (( run = 1; run <= RUNS; run++ )); do
      REASON="" got="" why="" SENT_KEYS="" SENT_COUNT=0 expect="$parts[3]"
      trace="$OUT/$APP-$box-$id-$run.sent"
      if ! may_type "$mark"; then
        result=none why="$REASON"
      else
        last="$expect"
        type_like_a_person "$keys" $start "$trace" "$mark"
        case $? in
          0) if ! is_current_source "$SOURCE"; then result=none why="nguồn đầu vào đổi trong lúc gõ"
             else
               got="$(tidy "$(wait_settled -i 0.15 3 3 read_text $start)")"
               expect="$(tidy "${expect//§/$SEEN_TEXT}")"; last="$expect"
               (( KEPT += KEPT_DELETES ))
               (( KEPT_DELETES )) && why="ô giữ lại chữ ở $KEPT_DELETES lần xoá, bấm thêm"
               if is_right $start "$got" "$expect"; then result=ok
               elif [[ $kept != - && $got == "$kept" ]]; then result=ok why="ô giữ lại chữ ở ⌫ đầu, chữ sau đó đúng theo phím"
               elif [[ -z $got ]]; then result=none why="không đọc lại được chữ"
               # macOS corrects words in a page of WebKit too, and in none of Chromium.
               elif [[ $f[4] == system || $APP == safari ]] && why="$("$SYSTEM_CORRECTION" "$expect" "$got")"; then result=ok why="macOS tự sửa: ${why//$'\n'/; }"
               else result=wrong why=""; fi
             fi ;;
          3) result=none STOP=1 why="ứng dụng khác lên trước giữa lúc gõ" ;;
          9) result=none why="ô không còn nhận phím giữa lúc gõ" ;;
          *) result=none why="bộ gửi phím dừng: $(<"$OUT/keys.err")" ;;
        esac
      fi
      record "$box" "$id" "$SENT_KEYS" "$SENT_COUNT" "$run" "$result" "$got" "$expect" "$why"
      case $result in
        ok)    (( OK++ )); log_ok "$APP/$box  $id${why:+  · $why}" ;;
        wrong) (( WRONG++ )); VERDICT[$APP/$box]=wrong WRONG_IN[$APP/$box]+="$id "; log_error "$APP/$box  $id: chữ sai" ;;
        none)  (( NONE++ )); [[ $VERDICT[$APP/$box] == wrong ]] || VERDICT[$APP/$box]=none; log_warn "$APP/$box  $id  không có kết quả: $why" ;;
      esac
      log_detail "phím đã gửi: ${SENT_KEYS// /␣}  ($SENT_COUNT phím)"
      log_detail "chữ đọc lại: ${got:-không có}"
      log_detail "chữ cần ra:  $expect"
      [[ $start == (copy|line) && $i == 1 && $run == 1 ]] && picture_of "$OUT/$APP-$box.png"
      (( STOP )) && return
      [[ -z $last || "$(focus_mark)" != "$mark" ]] || empty_box $start || { log_warn "$APP/$box: chưa xoá được chữ vừa gõ"; break 2; }
      # A sentence of a file may leave the box: the next one starts in it again.
      if [[ -n $FILE && "$(focus_mark)" != "$mark" ]]; then
        run_steps "$f[8]"; run_steps "$f[7]" && box_ready $start && [[ "$(focus_mark)" == "$mark" ]] || break 2
      elif [[ $result == none ]]; then break 2; fi
    done
    [[ $f[5] == short && $i == 1 && $VERDICT[$APP/$box] == wrong ]] && lines=("${(@f)$(sentences_of full $f[6])}")
  done
  run_steps "$f[8]"
  if [[ -n $last ]] && "$BOXES" holds "$BUNDLE" "$last" 2>/dev/null; then
    LEFT+=("$APP/$box"); log_warn "$APP/$box: còn thấy «$last» trong cửa sổ, xem lại giúp"
  fi
}

# --- every app -----------------------------------------------------------------------
suggested() { # whether Dấu asks the user to underline in this app
  local list="$ROOT/Apps/Dau/Resources/CompatibilityList.json" i ids
  for (( i = 0; ; i++ )); do
    ids="$(plutil -extract apps.$i.bundleIDs json -o - "$list" 2>/dev/null)" || return 1
    [[ $ids == *"\"$1\""* ]] || continue
    [[ "$(plutil -extract apps.$i.suggestUnderline raw -o - "$list" 2>/dev/null)" == true ]]
    return
  done
}
end_app() {
  close_net
  close_ours
  # An app that ran without a window keeps running without one.
  if [[ $APP_BEFORE == empty ]]; then
    local n
    for n in 1 2 3; do title_of >/dev/null && "$BOXES" close "$BUNDLE" 2>/dev/null && sleep 0.4; done  # Fixed: the window closes after the press
  fi
  put_rule_back
}
APP="" BUNDLE="" VERSION="" APP_FAILED="" APP_BEFORE="" OURS="" STEPS_DONE=0
log_step "Gõ thử ${#ROWS} ô bằng $([[ $SOURCE_NAME == dau ]] && print Dấu || print 'Telex của Apple')"
for row in "${ROWS[@]}"; do
  f=("${(@ps:\t:)row}")
  if [[ $f[1] != $APP ]]; then
    [[ -z $APP ]] || end_app
    APP=$f[1] BUNDLE="$(bundle_id $f[1])" APP_FAILED="" REASON="" APP_BEFORE="" OURS=""
    # The input method reads the rule when the app takes the focus: store it before that.
    if [[ $SOURCE_NAME == dau ]] && { [[ -n $UNDERLINE ]] || suggested "$BUNDLE"; }; then
      RULE_WAS="$(underline_rule "$BUNDLE" 2>/dev/null)" && RULE_BUNDLE="$BUNDLE" && underline_rule_store "$BUNDLE" "${UNDERLINE:-on}" 2>/dev/null \
        || APP_FAILED="không đặt được gạch chân cho $APP"
    fi
    if [[ -z $APP_FAILED && $APP != (spotlight|finder) ]]; then bring_app || APP_FAILED="$REASON"; fi
    VERSION="$(defaults read "$(mdfind "kMDItemCFBundleIdentifier == '$BUNDLE'" 2>/dev/null | head -1)/Contents/Info" CFBundleShortVersionString 2>/dev/null || print -r -- "?")"
    [[ -z $APP_FAILED ]] || log_warn "$APP: $APP_FAILED"
  fi
  if [[ -n $APP_FAILED ]]; then
    record "$f[2]" - - - - none "" "" "$APP_FAILED"; (( NONE++ )); VERDICT[$APP/$f[2]]=none
    continue
  fi
  [[ $APP == (spotlight|finder) || "$(front_app)" == "$BUNDLE" ]] || bring_app
  type_box "$row"
  (( STOP )) && { log_error "Dừng: có người đang dùng máy, không gõ thêm phím nào"; break; }
done
end_app
rm -f "$OUT/keys.err"

if (( RECORD )); then
  day="$(date +%d/%m/%Y)"
  for key in "${(@k)VERDICT}"; do
    case $VERDICT[$key] in ok) word="đúng" ;; wrong) word="sai ở ${${WRONG_IN[$key]% }// /, }" ;; *) continue ;; esac
    version="$(awk -F'\t' -v a="${key%%/*}" '$2 == a { v = $3 } END { print v }' "$RESULTS")"
    awk -F'\t' -v OFS='\t' -v a="${key%%/*}" -v b="${key#*/}" -v t="$day, $version, $word" \
      '$1 == a && $2 == b { $11 = t } { print }' "$LIST" > "$OUT/list.new" && cat "$OUT/list.new" > "$LIST"
  done
  rm -f "$OUT/list.new"
fi

log_facts "source: $SOURCE_NAME" "evidence: ${OUT#$ROOT/}" "boxes: ${#ROWS}" "pass: $OK" "wrong: $WRONG" "no_result: $NONE" "kept_deletes: $KEPT" "left: ${(j:, :)LEFT:-không}"
(( STOP )) && { log_done "dừng giữa chừng"; exit 3; }
if (( WRONG )); then log_done "có chữ sai"; exit 1; fi
if (( NONE && ! LOOK )); then log_done "không câu nào sai, có ô không có kết quả"; exit 5; fi
log_done
