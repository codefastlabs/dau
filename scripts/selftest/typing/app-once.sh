# Part of typing/regression.sh, sourced by it, never run alone: Safari, Zed and VS Code opened once for all their cells.
# Side effects: as typing/regression.sh, which sources it
#
#   app_once_start APP BUNDLE_ID   opens APP (safari, zed, vscodefile) when it is not running
#   app_once_finish APP            quits it, only the process app_once_start opened
#   app_once_finish_all            the same for every APP started, also after a stop
#
# run.sh launches and quits an app that is not running at every cell; one that is running it leaves
# alone. An app is quit normally, never Force Quit: one that asks something is left running and named.

typeset -gA APP_ONCE_BUNDLE APP_ONCE_PID   # APP → its bundle ID; the process opened, "pending" until it is seen

app_once_pid() { # bundle-id → its process ID, 0 when it is not running, nothing when macOS did not answer
  osascript -e 'on run argv' -e 'set wanted to item 1 of argv' \
    -e 'tell application "System Events" to set found to unix id of every process whose bundle identifier is wanted' \
    -e 'if found is {} then return 0' -e 'return item 1 of found' -e 'end run' "$1" 2>/dev/null
}
app_once_has_window() { # bundle-id
  [[ "$(osascript -e 'on run argv' -e 'set wanted to item 1 of argv' \
    -e 'tell application "System Events" to count windows of (first process whose bundle identifier is wanted)' \
    -e 'end run' "$1" 2>/dev/null)" == [1-9]* ]]
}
# The two editors open one empty window: launched with nothing to open, they bring back the user's
# windows of the last session. Safari is only launched; its cells open the test page themselves.
app_once_launch() { # app bundle-id
  case $1 in
    zed)        /Applications/Zed.app/Contents/MacOS/cli -n ;;
    vscodefile) "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" --new-window ;;
    *)          osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to launch' -e 'end run' "$2" ;;
  esac >/dev/null 2>&1
}
app_once_quit() { # bundle-id
  osascript -e 'on run argv' -e 'tell application id (item 1 of argv) to quit' -e 'end run' "$1" >/dev/null 2>&1
}

app_once_ready() { # app bundle-id
  [[ "$(app_once_pid "$2")" == [1-9]* ]] || return 1
  [[ $1 == safari ]] || app_once_has_window "$2"
}
app_once_start() { # app bundle-id
  local app=$1 bundle=$2 pid
  [[ $app == (safari|zed|vscodefile) && -z "${APP_ONCE_BUNDLE[$app]:-}" ]] || return 0
  APP_ONCE_BUNDLE[$app]=$bundle
  # Only a clear "not running" makes the app this run's to quit.
  [[ "$(app_once_pid "$bundle")" == 0 ]] || return 0
  log_detail "mở $app một lần cho mọi ô của nó"
  APP_ONCE_PID[$app]=pending
  app_once_launch "$app" "$bundle"
  wait_until -i 0.3 20 app_once_ready "$app" "$bundle" || log_warn "$app chưa sẵn sàng sau 20 giây: run.sh sẽ tự mở nó"
  pid="$(app_once_pid "$bundle")"
  [[ "$pid" != [1-9]* ]] || APP_ONCE_PID[$app]=$pid
}
app_once_gone() { [[ "$(app_once_pid "$1")" != "$2" ]]; } # bundle-id pid
app_once_finish() { # app
  local app=$1 bundle="${APP_ONCE_BUNDLE[$1]:-}" opened="${APP_ONCE_PID[$1]:-}" pid
  [[ -n "$opened" ]] || return 0
  APP_ONCE_PID[$app]=""
  pid="$(app_once_pid "$bundle")"
  [[ "$pid" == [1-9]* ]] || return 0
  # Another process: the one opened here is gone and the user has opened the app since.
  [[ "$opened" == (pending|$pid) ]] || return 0
  app_once_quit "$bundle"
  wait_until -i 0.3 10 app_once_gone "$bundle" "$pid" \
    || log_warn "$app chưa thoát sau 10 giây (có thể đang hỏi lưu tài liệu): thoát tay (không Force Quit)"
}
app_once_finish_all() {
  local app
  for app in ${(k)APP_ONCE_PID}; do app_once_finish "$app"; done
}
