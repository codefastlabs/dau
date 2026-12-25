# Part of typing/run.sh, sourced by it, never run alone: what a cell made on the Mac and must undo, and the undoing.
# Side effects: as typing/run.sh, which sources it

# What a cell made on the Mac and must undo (a document, an app it launched): one line each,
# "kind<TAB>id<TAB>what", added as soon as it exists. A file, because cells run in a subshell.
# `release kind id` undoes one with release_<kind> and strikes it off only when that succeeded;
# release_left does the same for whatever is still listed, newest first, also after a stop, an
# error or Ctrl-C. What stays listed is reported by name and makes the exit status 6.
LEDGER="$WORK/resources"; LEFT_REPORTED=0
ledger_add() { print -r -- "$1"$'\t'"$2"$'\t'"$3" >> "$LEDGER"; }
ledger_drop() { # kind id
  [[ -f "$LEDGER" ]] || return 0
  awk -F'\t' -v k="$1" -v i="$2" '!($1 == k && $2 == i)' "$LEDGER" > "$LEDGER.new" && mv "$LEDGER.new" "$LEDGER"
}
ledger_has() { [[ -f "$LEDGER" ]] && awk -F'\t' -v k="$1" -v i="$2" '$1 == k && $2 == i { f = 1 } END { exit !f }' "$LEDGER"; }
release() { ledger_has "$1" "$2" || return 0; "release_$1" "$2" >&2 && ledger_drop "$1" "$2"; }
release_left() {
  [[ -s "$LEDGER" ]] || return 0
  local kind id what
  tail -r "$LEDGER" | while IFS=$'\t' read -r kind id what; do release "$kind" "$id" || true; done
}
ledger_left() { [[ -s "$LEDGER" ]] && cut -f3 "$LEDGER"; }
report_left() {
  local what
  ledger_left | while IFS= read -r what; do log_error "Chưa dọn được: $what"; done
}
# A process this run started (key-sender): SIGTERM, which it answers by releasing every key it holds
# down. Never SIGKILL, which would leave keys down; one still running after 2 s stays listed.
release_process() { # pid
  process_gone "$1" && return 0
  kill -TERM "$1" 2>/dev/null
  wait_until -i 0.05 2 process_gone "$1"
}
# Types the cell in the mode the run asks for: stores that underline rule for the app when the user's
# own gives the other mode, and names the user's in CELL_RULE for `release underline_rule`.
type_in_mode() { # bundle-id on|off
  local user_rule
  user_rule="$(underline_rule "$1")" || return 1
  # With no rule Dấu types in place, as with "off".
  [[ $user_rule == $2 || "$user_rule $2" == "none off" ]] && return 0
  CELL_RULE="$1=$user_rule"
  ledger_add underline_rule "$CELL_RULE" "quy tắc gạch chân của $1 (của người dùng: $user_rule)"
  underline_rule_store "$1" "$2"
}
release_underline_rule() { underline_rule_store "${1%=*}" "${1##*=}"; } # BUNDLE_ID=RULE
