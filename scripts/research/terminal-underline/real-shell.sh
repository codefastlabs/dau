#!/bin/zsh
# Types lines into the user's own Ghostty window (their real shell and configuration) and records what the shell's line editor ended with.
# Side effects: builds, takes the screen, changes input source
#
# Usage: scripts/research/terminal-underline/real-shell.sh <source-id> <label> <keys-line>...
#   source-id  input source to type with (Dấu: com.codefastlabs.dau.inputmethod.Dau.vi;
#              Apple's Telex: com.apple.inputmethod.VietnameseIM.VietnameseTelex), switched
#              to with macOS's "Select next source in Input menu" shortcut once Ghostty is
#              in front, as the user does (typing/run.sh, cycle_to_source)
#   label      prefix of each recorded line (dau, apple)
#   keys-line  keys of one line, typed 120 ms apart as CGEvents (KeySender.swift syntax: ⌫
#              sends Delete). With Apple's Telex, end each line with a space: Telex keeps
#              the last word as marked text, and the paste that closes the line is lost.
#
# Needs a Ghostty window at an idle zsh prompt. Each line: pastes ` print -r -- "<label>|`
# (pasted text does not go through the input method), types the keys, pastes
# `" >> <out>` and presses Return, so <out> holds exactly the line zsh accepted (DEL
# already applied by zle). The leading space keeps it out of the history when
# hist_ignore_space is set (oh-my-zsh sets it). Bringing Ghostty to the front is an
# activation of the input method, as when the user switches to it.
# Output: build/terminal-underline/real-shell-<time>.txt, one file per run, with one line per
# keys-line. The run counts the lines that reached the file: none is an error, fewer than
# the keys-lines is a warning. The clipboard is put back at the end. Exit status: 0 done;
# 3 Ghostty left the front (stopped); 4 the source did not switch; 5 no line reached the
# file; 6 fewer lines than keys-lines.
# Measured with it: docs/internal/history/ResearchLog.md section 4 (the removed D43 approach) and
# docs/internal/research/GhosttyInput.md section 2 (underline).
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/swift-tool.sh
CLIP="$(dau_swift_tool clipboard $ROOT/scripts/selftest/typing/Clipboard.swift)" || exit 1
SRC="$(dau_swift_tool input-source $ROOT/scripts/lib/InputSource.swift)" || exit 1
KS="$(dau_swift_tool key-sender $ROOT/scripts/selftest/typing/KeySender.swift)" || exit 1

OUT=$ROOT/build/terminal-underline/real-shell-$(date +%Y%m%d-%H%M%S).txt; mkdir -p ${OUT:h}
WANT=$1 LABEL=$2; shift 2
SAVED=$(mktemp -t dau-clip)
$CLIP save $SAVED
trap '$CLIP restore $SAVED 2>/dev/null' EXIT

front() { osascript -e 'tell application "System Events" to get name of first process whose frontmost is true'; }
# Keys as CGEvents, $2 ms apart (default 150); the key sender stops (status 3) when the front
# app changes while it types.
send() { # keys [delay-ms]
  "$KS" --keys "$1" --delay "${2:-150}" --jitter 0 --word-pause 0 >/dev/null \
    || { log_error "dừng giữa chừng: key-sender thoát mã $? khi gửi \"$1\""; exit 3; }
}
paste_text() { # text
  print -rn -- "$1" | pbcopy
  [[ "$(front)" == ghostty ]] || { log_error "Ghostty không ở trước, dừng"; exit 3; }
  send '{cmd+v}'
  sleep 0.4 # Fixed: Ghostty draws the pasted text with nothing to read from outside the terminal
}
cycle_to() { # id
  local json key mods chord="" n
  json="$(plutil -extract AppleSymbolicHotKeys.61 json -o - $HOME/Library/Preferences/com.apple.symbolichotkeys.plist)"
  [[ "$json" =~ '"parameters":\[[0-9]+,([0-9]+),([0-9]+)\]' ]] || { log_error "không đọc được phím tắt chuyển nguồn"; exit 3; }
  key=$match[1]; mods=$match[2]
  (( mods & 131072 )) && chord+="shift+"
  (( mods & 262144 )) && chord+="ctrl+"
  (( mods & 524288 )) && chord+="opt+"
  (( mods & 1048576 )) && chord+="cmd+"
  for n in {1..6}; do
    [[ "$($SRC current)" == $1 ]] && return 0
    send "{${chord}kc:$key}"
    sleep 0.6 # Fixed: the loop itself re-reads the source; one switch per pass
  done
  [[ "$($SRC current)" == $1 ]] || { log_error "không chuyển được sang $1"; exit 4; }
}

osascript -e 'tell application "Ghostty" to activate'
sleep 1 # Fixed: Ghostty takes the front; checked on the next line
[[ "$(front)" == ghostty ]] || { log_error "Ghostty không ở trước, dừng"; exit 3; }
cycle_to $WANT
log_detail "nguồn: $($SRC current)"
for keys in "$@"; do
  paste_text " print -r -- \"$LABEL|"
  [[ "$(front)" == ghostty ]] || { log_error "Ghostty không ở trước, dừng"; exit 3; }
  send "$keys" 120
  sleep 0.5 # Fixed: time for the input method to handle the last key; nothing to read
  paste_text "\" >> '$OUT'"
  send '{return}'
  sleep 0.8 # Fixed: time for zsh to run the line before the next paste; the output file is
            # appended by zsh itself, so its size is not a sign that the prompt is back
done
LINES_WRITTEN=0
[[ -f $OUT ]] && LINES_WRITTEN=$(wc -l < $OUT | tr -d ' ')
(( LINES_WRITTEN > 0 )) || log_die 5 "Không có dòng nào vào $OUT: lệnh print của zsh không chạy (Ghostty không ở dấu nhắc rỗi?)"
if (( LINES_WRITTEN < $# )); then
  log_warn "Chỉ $LINES_WRITTEN trên $# dòng vào $OUT"
  log_done "$LABEL: thiếu dòng"
  exit 6
fi
log_ok "$LABEL: $LINES_WRITTEN dòng trong $OUT"
log_done
