#!/bin/zsh
# Switches the input source the way the user does, with macOS's own "Select next source in Input
# menu" shortcut (sourced, not run). A source selected from a script's process
# (TISSelectInputSource) is reported as current and shown in the menu bar while the focused field
# keeps the old input method, so a typing run needs the shortcut.
# Side effects: changes input source
#
#   next_source_keys [PLIST]   prints the shortcut as a key-sender token ({ctrl+kc:49}), read from
#                              the user's settings (symbolic hot key 61 of
#                              com.apple.symbolichotkeys, or of PLIST); status 1 when it is off or
#                              cannot be read
#   is_current_source ID       status 0 when macOS reports ID as the current source
#   source_changed_from ID     status 0 when macOS reports another source than ID
#   switch_to_source ID SEND [ARG…]
#                              runs SEND ARG… KEYS with the shortcut until macOS reports ID, at
#                              most 10 times. Status 0 when ID is current (nothing is sent when it
#                              already is), 1 when the shortcut is off or cannot be read, 2 when
#                              SEND failed, 3 when ID did not come up. Prints nothing: the caller
#                              says what happened
#
# Needs INPUT_SOURCE (the compiled InputSource.swift) and scripts/lib/wait.sh sourced first.

next_source_keys() { # [plist]
  local plist=${1:-$HOME/Library/Preferences/com.apple.symbolichotkeys.plist} json chord="" match
  json="$(plutil -extract AppleSymbolicHotKeys.61 json -o - "$plist" 2>/dev/null)"
  [[ "$json" == *'"enabled":true'* && "$json" =~ '"parameters":\[[0-9]+,([0-9]+),([0-9]+)\]' ]] || return 1
  local key=$match[1] mods=$match[2]
  (( mods & 131072 )) && chord+="shift+"
  (( mods & 262144 )) && chord+="ctrl+"
  (( mods & 524288 )) && chord+="opt+"
  (( mods & 1048576 )) && chord+="cmd+"
  print -r -- "{${chord}kc:$key}"
}

is_current_source() { [[ "$("$INPUT_SOURCE" current 2>/dev/null)" == "$1" ]]; }
source_changed_from() { [[ "$("$INPUT_SOURCE" current 2>/dev/null)" != "$1" ]]; }

switch_to_source() { # id send [arg...]
  local id=$1 keys before n; shift
  is_current_source "$id" && return 0
  keys="$(next_source_keys)" || return 1
  for n in {1..10}; do
    before="$("$INPUT_SOURCE" current 2>/dev/null)"
    "$@" "$keys" || return 2
    # Each press moves to the next source: wait for that move, not a fixed time.
    wait_until -i 0.05 1 source_changed_from "$before"
    is_current_source "$id" && return 0
  done
  return 3
}
