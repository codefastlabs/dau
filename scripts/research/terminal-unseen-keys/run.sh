#!/bin/zsh
# Types the cells of docs/internal/research/UnseenEdits.md (section 1) in Terminal.app at a human pace, with Dấu and Apple's Vietnamese Telex as the control: keys a shell's line editor acts on, to learn which ones reach the input method.
# Side effects: builds, takes the screen, changes input source, changes user settings, kills processes
#
# Usage: scripts/research/terminal-unseen-keys/run.sh (--all | --cases ID,ID) [--runs N] [--underline] [--no-control] [--dry-run]
#   --all        every cell, in table order
#   --cases A,B  ids or glob patterns from the table below, comma-separated; quote a pattern so the
#                shell does not expand it
#   --runs N     runs of each Dấu cell (default 1, at least 1); the Apple cells run once
#   --underline  the Dấu cells type in underline mode (D13); it has no D20, so cell left gives
#                "chafo". A space is typed after a cell that ends inside a word: Terminal does
#                not give the marked text back
#   --no-control leave out the Apple cells, when an earlier run under the same conditions has them
#                (CONTRIBUTING.md, "Đáp án và bản gốc")
#   --dry-run    print the cells that would run, type nothing (exit 0)
# A call with neither --all nor --cases prints the plan like --dry-run and exits 2: the run takes
# the screen and switches the input source.
#
# Each cell is one call of scripts/selftest/typing/run.sh (its safety rules apply). The
# Terminal window runs zsh with the settings in zshrc next to this script (no plugins, one
# history entry, a folder holding hanoi.txt for Tab, prompt "$ "), started with a leading
# space so a shell that ignores such lines keeps it out of the user's history. The clipboard holds
# the text of cell paste for the length of the run. Needs the Debug input method for the perf log,
# which tells which keys reached it (a key Dấu sees leaves a line of its own: pass, reset…); Dấu
# and Apple's Telex must be enabled already (N4). The text, the perf/diag log and the full output
# of each cell go to
# build/terminal-unseen-keys/<time>/<cell>-<run>/, a table of all cells to summary.md there.
# Exit status: 0 when every cell gave the expected text; 1 when a cell gave other text; 5
# when a cell had no result; 2 a bad call, or the run stopped at a cell (the typing run's code 2:
# preparation failed); 3 the run stopped at a cell (a failed check before typing); 6 a cell left
# something it made (the typing run's code 6; the run stops; see that cell's typing.log). When
# there are several the order is 6, then 2 or 3, then 1, then 5.
# "expect" is correct Vietnamese typing (Telex, D20, D32) after what the shell did with the
# key, not the predicted result.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/args.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

APPLE_TELEX=com.apple.inputmethod.VietnameseIM.VietnameseTelex
TYPING="$ROOT/scripts/selftest/typing/run.sh"
DELAY=120
RUNS=1
# The prompt in zshrc. The typing run compares the end of the line only, so without the prompt in
# the expected text "baanh" passes for "anh".
PROMPT_SHOWN='$ '

# id | keys | expect | expect with --underline, when it differs (complete: no space is added)
# Marks (typing/run.sh): ⌫ Delete, ← left arrow, → right arrow, ↑ up arrow, ⇥ Tab, ␗ ⌃W,
# ␕ ⌃U, ↩ Return. What zsh does with each (emacs keymap): ⌫ deletes the letter before the caret;
# ⌃W the word before it ("a"); ⌃U the whole line; ← moves the caret one letter left; →
# at the end of the line changes nothing (zsh-autosuggestions would accept a suggestion
# there); ↑ puts the history entry "echo xin chào" in the line; ⇥ completes "ha" into
# "hanoi.txt ".
# - bksp: the cell of docs/internal/Compatibility.md 6.5. "ha", ⌫ → "h", then three times
#   a s → "há" and ⌫ → "h" (⌫ takes the last letter with its mark, D32): the line ends "h".
# - sentence: a whole sentence with ⌫ inside a word ("hoaf⌫f"): ⌫ takes "à" with its mark, f
#   puts the mark on "ho".
# - ctrlw: "chào a", ⌃W takes "a", then "anh": "chào anh".
# - ctrlu: "ba", ⌃U empties the line, then "anh".
# - left: "chao", ← before the o, f puts the huyền mark on the word before the caret
#   (D20) as in other apps: "chào".
#   Underline has no D20: f stays a letter, "chafo", with the space that ends the cell.
# - right: "chào", →, then " anh".
# - up: "xin", ↑ replaces the line with "echo xin chào", then " nhé" (nhes).
# - tab: "cat ha", ⇥ completes the file name.
# - return: "chào bạn", Return leaves "↵" in the line and runs nothing (zshrc).
# - return-twice: Return right after the first word and right after the next one.
# - return-restore: Return right after a word that D4 restores.
# - esc: Esc leaves "␛" in the line (zshrc).
# - optbksp: ⌥⌫ takes "ạn" down to "ạ" (zshrc), then n: "chào bạn".
# - optleft: "bạn", ⌥← goes to its start, then "chào ".
# - paste: "chào", then ⌘V of " bạn".
CELLS=(
  "bksp|ha⌫as⌫as⌫as⌫|h"
  "sentence|tooi dungf windows ddeer hoaf⌫f hats vowis banj |tôi dùng windows để hò hát với bạn "
  "ctrlw|chaof a␗anh|chào anh"
  "ctrlu|ba␕anh|anh"
  "left|chao←f|chào|chaf o"
  "right|chaof→ anh|chào anh"
  "up|xin↑ nhes|echo xin chào nhé"
  "tab|cat ha⇥|cat hanoi.txt "
  "return|chaof banj↩|chào bạn↵"
  "return-twice|chaof↩banj↩|chào↵bạn↵"
  "return-restore|cd windows↩|cd windows↵"
  "esc|chaof banj{esc}{wait:300}|chào bạn␛"
  "optbksp|chaof banj{opt+delete}n|chào bạn"
  "optleft|banj{opt+left}chaof |chào bạn"
  "paste|chaof{cmd+v}|chào bạn"
)
CLIPBOARD_TEXT=" bạn"

WANT=() ALL=0 DRY_RUN=0 UNDERLINE=0 SOURCES=(dau apple)
while (( $# )); do
  case "$1" in
    --runs) arg_int "$@"; RUNS=$2; shift 2 ;;
    --cases) arg_list WANT "$@"; shift 2 ;;
    --all) ALL=1; shift ;;
    --underline) UNDERLINE=1; shift ;;
    --no-control) SOURCES=(dau); shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) arg_help ;;
    *) arg_unknown "$1" ;;
  esac
done
(( ALL && ${#WANT} )) && arg_conflict --all --cases
(( RUNS >= 1 )) || arg_missing "--runs cần số nguyên dương"
ids=(${CELLS%%|*})
wanted() { # id
  (( $#WANT == 0 )) && return 0
  local w
  for w in $WANT; do [[ $1 == ${~w} ]] && return 0; done
  return 1
}
for w in $WANT; do
  n=0
  for i in $ids; do [[ $i == ${~w} ]] && n=$(( n + 1 )); done
  (( n > 0 )) || arg_missing "Không có ô \"$w\" (--cases nhận id hoặc mẫu glob của bảng trên)"
done
if (( DRY_RUN || ! (ALL || ${#WANT}) )); then
  log_step "Ô sẽ gõ (${DELAY} ms giữa hai phím; ô của Dấu $RUNS lượt${${(M)UNDERLINE:#1}:+, gạch chân}, $([[ $SOURCES == *apple* ]] && print 'ô của Apple 1 lượt' || print 'không có ô của Apple')):"
  for i in $ids; do wanted $i && log_detail $i; done
  (( DRY_RUN )) && { log_done "kế hoạch, không chạy gì"; exit 0; }
  arg_missing "Chưa chọn ô: thêm --all hoặc --cases ID,ID (hoặc --dry-run để chỉ xem kế hoạch)"
fi

OUT="$ROOT/build/terminal-unseen-keys/$(date +%Y%m%d-%H%M%S)"
ZDOT="$OUT/zdot"
mkdir -p "$ZDOT/files" || log_die 2 "Không tạo được $ZDOT"
# Without it Return would run the line.
cp "${0:A:h}/zshrc" "$ZDOT/.zshrc" || log_die 2 "Không chép được zshrc vào $ZDOT"
: > "$ZDOT/files/hanoi.txt"
SHELL_CMD=" exec env ZDOTDIR=${(q)ZDOT} zsh -i"
CLIPBOARD="$(dau_swift_tool clipboard "$ROOT/scripts/lib/Clipboard.swift")" || exit 2
USER_CLIPBOARD="$(mktemp -d)/clipboard.plist"
"$CLIPBOARD" save "$USER_CLIPBOARD" || log_die 2 "Không lưu được clipboard để trả lại"
restore_clipboard() {
  "$CLIPBOARD" restore "$USER_CLIPBOARD" 2>/dev/null || log_warn "Không khôi phục được clipboard"
  rm -rf "${USER_CLIPBOARD:h}"
}
trap restore_clipboard EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# pbcopy reads its input in the encoding of the locale.
print -rn -- "$CLIPBOARD_TEXT" | LC_CTYPE=UTF-8 pbcopy
{
  print "| ô | bộ gõ | lượt | phím | mong đợi | được | mã thoát |"
  print "|---|---|---|---|---|---|---|"
} > "$OUT/summary.md"

PASS=0 WRONG=0 NO_RESULT=0 STOP=0
NO_RESULT_IDS=()
for cell in $CELLS; do
  parts=("${(@s:|:)cell}")
  id=$parts[1] keys=$parts[2] expect=$parts[3]
  wanted "$id" || continue
  for src in $SOURCES; do
    runs=$RUNS; [[ $src == apple ]] && runs=1
    for (( r = 1; r <= runs; r++ )); do
      dir="$OUT/$id-$src-$r"; mkdir -p "$dir"
      typed=$keys wanted_text=$expect
      if [[ $src == dau && $UNDERLINE == 1 && $keys != *" " ]]; then
        typed+=" " wanted_text="${parts[4]:-$expect }"
      fi
      args=(--delay "$DELAY" --keys "$typed" --expect "$PROMPT_SHOWN$wanted_text" --out "$dir" --terminal-command "$SHELL_CMD")
      [[ $src == apple ]] && args+=(--source "$APPLE_TELEX")
      [[ $src == dau && $UNDERLINE == 1 ]] && args+=(--underline)
      log_step "Ô $id, $src, lượt $r: phím \"$typed\""
      rc=0
      "$TYPING" $args --apps terminal > "$dir/typing.log" 2>&1 || rc=$?
      got="$(cat "$dir/terminal.txt" 2>/dev/null)"
      print -r -- "| $id | $src | $r | \`$typed\` | $wanted_text | ${got:-—} | $rc |" >> "$OUT/summary.md"
      case $rc in
        0) PASS=$(( PASS + 1 )); log_ok "$id $src $r: \"$got\"" ;;
        1) WRONG=$(( WRONG + 1 )); log_error "$id $src $r: \"$got\" (mong đợi \"$wanted_text\")" ;;
        2|3) tail -5 "$dir/typing.log" >&2
          NO_RESULT=$(( NO_RESULT + 1 )); NO_RESULT_IDS+=($id-$src-$r); STOP=$rc
          log_error "Dừng ở ô $id: không chạy được hoặc kiểm tra trước khi gõ không đạt (mã $rc)"; break 3 ;;
        6) tail -5 "$dir/typing.log" >&2
          NO_RESULT=$(( NO_RESULT + 1 )); NO_RESULT_IDS+=($id-$src-$r); STOP=6
          log_error "Dừng ở ô $id $src $r: lượt gõ để sót thứ nó tạo ra (mã 6; xem $dir/typing.log)"; break 3 ;;
        *) tail -5 "$dir/typing.log" >&2
          NO_RESULT=$(( NO_RESULT + 1 )); NO_RESULT_IDS+=($id-$src-$r)
          log_error "Ô $id $src $r không có kết quả (mã $rc), sang ô sau" ;;
      esac
    done
  done
done

cat "$OUT/summary.md"
log_detail "kết quả: $OUT"
log_facts "evidence: $OUT (mỗi ô một thư mục: chữ đọc lại, log perf, typing.log)" \
  "pass: $PASS" "wrong: $WRONG" "no_result: $NO_RESULT${NO_RESULT_IDS:+ (${(j: :)NO_RESULT_IDS})}"
if (( STOP )); then FAILED=$STOP
elif (( WRONG )); then FAILED=1
elif (( NO_RESULT )); then FAILED=5
else FAILED=0; fi
log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
exit $FAILED
