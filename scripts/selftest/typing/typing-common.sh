#!/bin/zsh
# What run.sh and regression.sh both need to know (sourced, not run): the apps run.sh types into
# and the typing method Dấu is set to.
# Side effects: none
#
#   TYPING_APPS            every app name run.sh takes after --apps
#   TYPING_APPS_ALL        the apps --all stands for in run.sh
#   typing_method          prints the typing method saved in Dấu's settings (telex, vni or
#                          simpleTelex), read from the App Group plist the input method reads
#                          (D15: telex when nothing is saved or the value is not one of the three)
#   typing_method_mtime    prints when that plist was last written, or "không có file"

TYPING_APPS=(safari chrome vscode terminal edge firefox brave vivaldi zen notes mail cursor cursoragents cursorchat vscodefile sublime zed xcode xcodeswift antigravity obsidian notion ghostty ghosttyvim xterm tiptap vscodeterm vscodeswitch webstorm webstormterm telegram focused gdocs gdocssafari wordweb textedit)
TYPING_APPS_ALL=(safari chrome vscode terminal)
TYPING_SETTINGS_PLIST="$HOME/Library/Group Containers/M58DANM3ZP.com.codefastlabs.dau.shared/Library/Preferences/M58DANM3ZP.com.codefastlabs.dau.shared.plist"

typing_method() {
  local raw method
  raw="$(plutil -extract settings raw -o - "$TYPING_SETTINGS_PLIST" 2>/dev/null)" || { print -r -- telex; return; }
  method="$(print -r -- "$raw" | base64 -D 2>/dev/null | plutil -extract typingMethod raw -o - - 2>/dev/null)"
  [[ $method == (telex|vni|simpleTelex) ]] && print -r -- "$method" || print -r -- telex
}

typing_method_mtime() {
  stat -f '%Sm' -t '%Y-%m-%d %H:%M:%S' "$TYPING_SETTINGS_PLIST" 2>/dev/null || print -r -- "không có file"
}
