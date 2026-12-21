# Part of typing/run.sh, sourced by it, never run alone: what an app looks like when a cell cannot
# type into it, the app versions each cell last passed with, and putting the apps back as the run
# found them.
# Side effects: as typing/run.sh, which sources it

# The app version, its windows and the focused element with four of its ancestors (role, subrole,
# description, title, editable), read through Accessibility from the process with bundle ID $1.
# Electron and Chromium build the tree of web content only when asked, so it is asked first.
app_report() { # bundle-id
  local app_path version
  app_path="$(mdfind "kMDItemCFBundleIdentifier == '$1'" 2>/dev/null | head -1)"
  version="$(plutil -extract CFBundleShortVersionString raw -o - "$app_path/Contents/Info.plist" 2>/dev/null)"
  print -r -- "app: $1 ${version:-?} (${app_path:-không thấy})"
  osascript - "$1" <<'OSA' 2>&1
on describe(e)
  set r to ""
  tell application "System Events"
    try
      set r to role of e as text
    end try
    try
      set s to subrole of e as text
      if s is not "missing value" then set r to r & "/" & s
    end try
    try
      set d to description of e as text
      if d is not "missing value" and d is not "" then set r to r & " desc=\"" & d & "\""
    end try
    try
      set t to title of e as text
      if t is not "missing value" and t is not "" then set r to r & " title=\"" & t & "\""
    end try
    try
      set r to r & " editable=" & (value of attribute "AXEditable" of e as text)
    end try
  end tell
  return r
end describe
on run argv
  tell application "System Events"
    set ps to (every process whose bundle identifier is (item 1 of argv))
    if ps is {} then return "process: không chạy"
    set p to item 1 of ps
    try
      set value of attribute "AXManualAccessibility" of p to true
    end try
    try
      set value of attribute "AXEnhancedUserInterface" of p to true
    end try
    delay 1
    set out to "process: " & (name of p) & " frontmost=" & (frontmost of p as text) & linefeed
    set out to out & "windows: "
    repeat with w in (every window of p)
      try
        set out to out & "\"" & (name of w as text) & "\" "
      end try
    end repeat
    set out to out & linefeed
    try
      set out to out & "focused window: \"" & (name of (value of attribute "AXFocusedWindow" of p) as text) & "\"" & linefeed
    end try
    try
      set e to value of attribute "AXFocusedUIElement" of p
      set out to out & "focus: " & my describe(e) & linefeed
      repeat with i from 1 to 4
        try
          set e to value of attribute "AXParent" of e
        on error
          exit repeat
        end try
        set out to out & "  parent " & i & ": " & my describe(e) & linefeed
      end repeat
    on error
      set out to out & "focus: không đọc được" & linefeed
    end try
    return out
  end tell
end run
OSA
}

# The version each cell last ran through on a real run (typed, text read back), so a run on another
# version says so before it starts: a cell that stops after an app update is then read as "the app
# changed" first. Updated by hand after such a run.
tested_version() { # app
  case "$1" in
    safari) print 27.2 ;; chrome|tiptap) print 159.0.8154.113 ;; edge) print 159.0.4402.72 ;;
    firefox) print 162.0.1 ;; vscode) print 1.151.1 ;; terminal) print 2.15 ;;
    notes) print 4.13 ;; textedit) print 1.21 ;; mail) print 16.0 ;; pages) print 14.5 ;;
    xcode) print 27.3 ;; sublime) print "Build 4215" ;; zed) print 1.33.0 ;; telegram) print 13.3.0 ;;
    ghostty) print 1.4.0 ;; webstorm) print 2026.3.2 ;; notion) print 7.48.0 ;;
    antigravity) print 2.42.0 ;; warp) print 0.2026.12.16.08.18.00 ;;
  esac
}
installed_version() { # bundle-id
  local app_path
  app_path="$(mdfind "kMDItemCFBundleIdentifier == '$1'" 2>/dev/null | head -1)"
  [[ -n "$app_path" ]] && plutil -extract CFBundleShortVersionString raw -o - "$app_path/Contents/Info.plist" 2>/dev/null
}
# One line per app whose installed version is not the one it last passed with.
warn_untested_versions() { # apps...
  local app bid want have
  for app in "$@"; do
    bid="$(bundle_id "$app")"; [[ -n "$bid" ]] || continue
    want="$(tested_version "$app")"; have="$(installed_version "$bid")"
    [[ -n "$have" ]] || continue
    if [[ -z "$want" ]]; then log_warn "$app $have: chưa có bản nào đạt khi gõ thật được ghi lại (tested_version trong app-report.sh)"
    elif [[ "$have" != "$want" ]]; then log_warn "$app: bản cài là $have, bản đã đạt là $want; ô dừng thì xem $app.ax.txt trước"
    fi
  done
}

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
