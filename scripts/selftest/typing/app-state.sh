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
record_apps() { # apps...
  local app bid
  : > "$APPS_LAUNCHED_FILE"
  osascript -e 'tell application "System Events" to get bundle identifier of first process whose frontmost is true' \
    > "$FRONT_APP_FILE" 2>/dev/null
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
  [[ -n "$front" ]] && app_is_running "$front" \
    && osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to activate' -e 'end run' "$front" >/dev/null 2>&1
}
