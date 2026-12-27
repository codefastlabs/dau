#!/bin/zsh
# What the scripts of this folder share (sourced, not run): the apps run.sh types into,
# the typing method Dấu is set to and how to read the input method's log.
# Side effects: none
#
#   TYPING_APPS            every app name run.sh takes after --apps
#   TYPING_APPS_ALL        the apps --all stands for in run.sh
#   typing_method          prints the typing method saved in Dấu's settings (telex, vni or
#                          simpleTelex), read from the App Group plist the input method reads
#                          (D15: telex when nothing is saved or the value is not one of the three)
#   typing_method_mtime    prints when that plist was last written, or "không có file"
#   spotlight_keys         prints the keys that open Spotlight, as a token of KeySender.swift
#   ws_running, ws_gone    whether WebStorm (WS_BUNDLE_ID) runs: it writes its settings from memory
#                          when it quits, so they are cleaned only once it is gone
#   typing_log_stream_start, typing_log_window: the input method's log, comment at each

TYPING_APPS=(safari chrome vscode terminal edge firefox brave vivaldi zen notes mail grokbuild grokbuildagents grokbuildchat grokbuildfile grokbuildfind grokbuildsearch grokbuildopen grokbuildcommit grokbuildterm grokbuildeditorchat grokbuildagentsfile vscodefile sublime zed xcode xcodeswift antigravity obsidian notion ghostty ghosttyvim xterm tiptap vscodeterm vscodeswitch webstorm webstormterm telegram focused gdocs gdocssafari wordweb textedit pages warp)
TYPING_APPS_ALL=(safari chrome vscode terminal)
TYPING_SETTINGS_PLIST="$HOME/Library/Group Containers/M58DANM3ZP.com.codefastlabs.dau.shared/Library/Preferences/M58DANM3ZP.com.codefastlabs.dau.shared.plist"

WS_BUNDLE_ID=com.jetbrains.WebStorm

ws_running() {
  [[ "$(osascript -e "tell application \"System Events\" to count (processes whose bundle identifier is \"$WS_BUNDLE_ID\")" 2>/dev/null)" == [1-9]* ]]
}
ws_gone() { ! ws_running; }

typing_method() {
  local raw method
  raw="$(plutil -extract settings raw -o - "$TYPING_SETTINGS_PLIST" 2>/dev/null)" || { print -r -- telex; return; }
  method="$(print -r -- "$raw" | base64 -D 2>/dev/null | plutil -extract typingMethod raw -o - - 2>/dev/null)"
  [[ $method == (telex|vni|simpleTelex) ]] && print -r -- "$method" || print -r -- telex
}

typing_method_mtime() {
  stat -f '%Sm' -t '%Y-%m-%d %H:%M:%S' "$TYPING_SETTINGS_PLIST" 2>/dev/null || print -r -- "không có file"
}

spotlight_keys() { # the shortcut of "Show Spotlight search" (symbolic hot key 64)
  local json match
  json="$(plutil -extract AppleSymbolicHotKeys.64 json -o - "$HOME/Library/Preferences/com.apple.symbolichotkeys.plist" 2>/dev/null)"
  [[ $json == *'"enabled":true'* && $json =~ '"parameters":\[[0-9]+,([0-9]+),([0-9]+)\]' ]] || { print -r -- '{cmd+space}'; return; }
  local mods=$match[2] chord=""
  (( mods & 262144 )) && chord+=ctrl+; (( mods & 524288 )) && chord+=opt+; (( mods & 1048576 )) && chord+=cmd+
  print -r -- "{${chord}kc:$match[1]}"
}

# Starts `log stream --style compact` of subsystem ID into FILE and sets TYPING_LOG_STREAM_PID once
# a `logger` line of its own is in FILE (at most 5 s); status 1 when it did not attach. A run keeps
# one stream, because each `log show` scans the whole log store (about 0.7 s a call).
typing_log_stream_start() { # file id
  local file=$1 id=$2 token="dau-typing-log-ready-$$-$RANDOM" i
  TYPING_LOG_STREAM_PID=""
  /usr/bin/log stream --style compact \
    --predicate "subsystem == \"$id\" OR (process == \"logger\" AND eventMessage CONTAINS \"$token\")" \
    > "$file" 2>/dev/null &!
  local pid=$!
  for (( i = 0; i < 25; i++ )); do
    /usr/bin/logger "$token"
    if grep -q -F "$token" "$file" 2>/dev/null; then TYPING_LOG_STREAM_PID=$pid; return 0; fi
    kill -0 $pid 2>/dev/null || return 1
    sleep 0.2  # Poll step of this bounded loop (25 × 0.2 s): each turn writes the token again
  done
  kill -TERM $pid 2>/dev/null
  return 1
}

# Prints what `log show --style compact --start START` prints for those categories: its header
# line, then each line of FILE after byte FROM stamped at START (YYYY-mm-dd HH:MM:SS) or later.
typing_log_window() { # file from start category...
  local file=$1 from=$2 start=$3; shift 3
  print -r -- "Timestamp               Ty Process[PID:TID]"
  tail -c +$(( from + 1 )) "$file" | awk -v s="$start" -v cats="$*" '
    BEGIN { n = split(cats, c, " ") }
    substr($0, 1, 19) >= s { for (i = 1; i <= n; i++) if (index($0, ":" c[i] "] ")) { print; next } }'
}
