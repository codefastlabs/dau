# Part of typing/run.sh, sourced by it, never run alone: putting the apps back as the run found them.
# Side effects: as typing/run.sh, which sources it

# The apps as the run found them: which of the run's apps were not running (the run quits those at
# the end, normally, never Force Quit) and which app was in front (brought back to the front). An
# app that was running keeps running; its cell closes the window or tab it opened. An app that
# asks something on quit (a document to save) is left running and named, the question unanswered.
APPS_LAUNCHED_FILE="$WORK/apps.launched"
FRONT_APP_FILE="$WORK/front.app"
app_is_running() { # bundle-id
  [[ "$(osascript -e 'on run argv' -e 'return application id (item 1 of argv) is running' -e 'end run' "$1" 2>/dev/null)" == true ]]
}
front_app() {
  osascript -e 'tell application "System Events" to get bundle identifier of first process whose frontmost is true' 2>/dev/null
}
bring_forward() { # bundle-id
  osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to activate' -e 'end run' "$1" >/dev/null 2>&1
}
# An app that is starting can take the front and give it back to the app before it some 12 ms later
# (Terminal: macOS completes a service request in its name); asked once more, it stays. Call it right
# after opening the app and at no other time: once keys may go out, another app in front is the
# user's doing, and the guard of keys.sh stops the run.
keep_opened_in_front() { # bundle-id
  [[ "$(front_app)" == "$1" ]] || bring_forward "$1"
}
record_apps() { # apps...
  local app bid
  : > "$APPS_LAUNCHED_FILE"
  front_app > "$FRONT_APP_FILE"
  for app in "$@"; do
    bid="$(bundle_id "$app")"
    [[ -n "$bid" ]] || continue
    grep -qxF "$bid" "$APPS_LAUNCHED_FILE" && continue
    app_is_running "$bid" || print -r -- "$bid" >> "$APPS_LAUNCHED_FILE"
  done
}
restore_apps() {
  local bid front
  if [[ -s "$APPS_LAUNCHED_FILE" ]]; then
    while IFS= read -r bid; do
      app_is_running "$bid" || continue
      osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to quit' -e 'end run' "$bid" >/dev/null 2>&1
      if wait_until -i 0.5 10 eval '! app_is_running "$bid"'; then
        log_detail "đã thoát $bid (lượt chạy đã mở nó)"
      else
        log_warn "$bid chưa thoát (có thể đang hỏi lưu tài liệu): thoát tay giúp, script không trả lời thay"
      fi
    done < "$APPS_LAUNCHED_FILE"
  fi
  front="$(<"$FRONT_APP_FILE" 2>/dev/null)"
  # macOS brings an app forward itself when the one before it quits.
  [[ -n "$front" && "$(front_app)" != "$front" ]] && app_is_running "$front" && bring_forward "$front"
}
