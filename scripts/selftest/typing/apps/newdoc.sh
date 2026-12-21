# Part of typing/run.sh, sourced by it, never run alone: apps typed into through a window the
# script opens (pages, warp).
# Side effects: as typing/run.sh, which sources it

# Per app: the System Events process, the bundle ID, how the window is opened and how it is
# emptied and closed. Opening: "make" asks the app's AppleScript for a new blank document (Pages
# skips its template chooser).
# Closing: "close" asks the app's AppleScript to close the front document without saving;
# anything else is keys.
newdoc_spec() { # app -> process␟bundle␟open␟close
  local s=$'\x1f'
  case "$1" in
    pages) print -r -- "Pages${s}com.apple.iWork.Pages${s}make${s}close" ;;
  esac
}
front_window_name() { # process
  osascript -e 'on run argv' -e 'tell application "System Events" to get name of (value of attribute "AXFocusedWindow" of process (item 1 of argv))' \
    -e 'end run' "$1" 2>/dev/null
}
is_frontmost() { [[ "$(osascript -e 'tell application "System Events" to get name of first process whose frontmost is true' 2>/dev/null)" == "$1" ]]; }
# The keys go only to the window the script opened: its title must be new (not among the titles
# before), and every later key is guarded by it, so no document of the user's is touched.
run_newdoc() { # app
  local spec proc bundle how close_how before="" title
  spec="$(newdoc_spec "$1")"
  IFS=$'\x1f' read -r proc bundle how close_how <<< "$spec"
  open -b "$bundle" || { no_result "không mở được $bundle"; return 0; }
  wait_until -i 0.5 20 is_frontmost "$proc" || { no_result "$proc không lên trước sau 20 giây"; return 0; }
  sleep 2
  if [[ "$how" == make ]]; then
    before="$(window_names "$proc")"
    osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to make new document' -e 'end run' "$bundle" >/dev/null \
      || { no_result "$proc không tạo được tài liệu mới"; return 0; }
    sleep 2
  fi
  title="$(front_window_name "$proc")"
  if [[ -z "$title" || ( -n "$before" && ", $before, " == *", $title, "* ) ]]; then
    no_result "$proc: cửa sổ trước không phải cửa sổ của lượt chạy (\"$title\")"
    return 0
  fi
  select_dau; type_keys "$proc" "$title"
  shot_window "$proc" "$1"
  copy_all "$proc" "$title"
  if [[ "$close_how" == close ]]; then
    front_ok "$proc" "$title" && osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to close front document saving no' \
      -e 'end run' "$bundle" >/dev/null 2>&1
  else
    send_keys "$proc" "$title" "$close_how" >/dev/null || return 0
  fi
  sleep 1.5
  [[ "$(window_names "$proc")" != *"$title"* ]] || log_warn "Còn cửa sổ \"$title\" của $proc (có thể còn hộp thoại lưu), đóng tay giúp (không lưu)"
}
run_pages() { run_newdoc pages; }

# Warp: a new window on a folder of this run, opened through Warp's documented URI scheme
# (warp://action/new_window?path=…), so its title names that folder and the guard tells it from
# the user's windows. Warp has no AppleScript dictionary.
WARP_PROC=stable
run_warp() {
  local dir="$WORK/$SELFTEST_TITLE-warp" title
  mkdir -p "$dir"
  open "warp://action/new_window?path=$dir" || { no_result "Warp không mở được URI new_window"; return 0; }
  wait_until -i 0.5 30 is_frontmost "$WARP_PROC" || { no_result "Warp không lên trước sau 30 giây"; return 0; }
  wait_until -i 0.5 10 eval '[[ "$(front_window_name "$WARP_PROC")" == *"$SELFTEST_TITLE-warp"* ]]'
  title="$(front_window_name "$WARP_PROC")"
  if [[ "$title" != *"$SELFTEST_TITLE-warp"* ]]; then
    no_result "cửa sổ trước của Warp là \"$title\", không phải cửa sổ mở trên thư mục của lượt chạy"
    return 0
  fi
  select_dau; type_keys "$WARP_PROC" "$SELFTEST_TITLE-warp"
  shot_window "$WARP_PROC" warp
  # Keys that end with Return ran the line in the shell: a line that wrote out.txt gives the text.
  # No file means Return did not run it, and the line is still in the input to read.
  if [[ "$KEYS" == *(↩|\{return\}) ]] && wait_until 5 test -s "$dir/out.txt"; then
    print -rn -- "$(<"$dir/out.txt")"
  else
    copy_all "$WARP_PROC" "$SELFTEST_TITLE-warp"
  fi
  send_keys "$WARP_PROC" "$SELFTEST_TITLE-warp" '{cmd+a}{wait:100}{delete}{wait:200}{cmd+w}' >/dev/null || return 0
  sleep 1.5
  [[ "$(window_names "$WARP_PROC")" != *"$SELFTEST_TITLE-warp"* ]] || log_warn "Còn cửa sổ Warp \"$title\" của lượt chạy, đóng tay giúp"
}
