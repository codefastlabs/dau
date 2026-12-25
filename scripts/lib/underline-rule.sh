#!/bin/zsh
# Reads and stores the underline rule of an app through the installed Dấu.app (sourced, not run).
# Side effects: changes user settings
#
# It is the rule the "Ứng dụng" page of Dấu stores (D5, D13), so what is typed is what a user with
# that rule gets, on a Release build as on a Debug one. Dấu.app does the writing because macOS keeps
# a shell out of the App Group where the settings are.
#
#   underline_rule_known               whether the installed Dấu.app has the command; a copy without
#                                      it would open its window instead of answering
#   underline_rule BUNDLE_ID           prints the rule: on, off or none
#   underline_rule_store BUNDLE_ID RULE   stores on, off or none, then asks again: the answer to
#                                      the first call can come from that process alone
#
# Both have status 1 when the app did not do it; what the app said is then on stderr.
# DAU_PROGRAM is the program asked: the one in /Applications unless set.

: ${DAU_PROGRAM:=/Applications/Dau.app/Contents/MacOS/Dau}

underline_rule_known() {
  # Every file there: a Debug build keeps its code in a dylib next to the program.
  local files=(${DAU_PROGRAM:h}/*(N.))
  (( ${#files} )) && grep -qsaF -e --underline-rule $files
}

underline_rule() { _underline_rule_ask "$1"; }

underline_rule_store() { _underline_rule_ask "$1" "$2" >/dev/null && [[ "$(underline_rule "$1")" == "$2" ]]; }

_underline_rule_ask() { # bundle-id [rule]
  local answer
  if answer="$("$DAU_PROGRAM" --underline-rule "$@" 2>&1)" && [[ $answer == "underline-rule: "(on|off|none) ]]; then
    print -r -- "${answer#underline-rule: }"
  else
    print -ru2 -- "$answer"
    return 1
  fi
}
