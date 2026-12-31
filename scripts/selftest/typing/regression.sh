#!/bin/zsh
# Types the Vietnamese scenarios from the selected method corpus into real apps with installed Dấu
# and checks the text each app holds at the end (one run.sh call per app, case and run).
# Side effects: builds, takes the screen, changes input source, changes user settings, kills processes, writes repo files
# (writes repo files only with --record; the rest is what run.sh does: a call to it per cell; webstorm and webstormterm: a WebStorm that was not
# running is launched once before its first cell and quit normally after its last, then
# webstorm-cleanup.sh removes the entries the self test left in its settings; textedit: a TextEdit
# that was not running is launched once before its first cell and quit after its last when no
# document is left; safari, zed, vscodefile: the same, app-once.sh. An app that was running is never quit)
#
# Usage:
#   scripts/selftest/typing/regression.sh (--apps A,B | --cases ID,ID | --all) [--method MODE] [options]
#   Without --apps, --cases or --all the script prints the plan (the cases and the apps --all would
#   type into) and exits 2, opening nothing.
#   --all             every case in the default apps (textedit safari chrome tiptap vscodefile
#                     webstorm zed notes obsidian). Not together with --apps or --cases.
#   --apps A,B        apps to type into, comma-separated, any app of run.sh (with --cases alone:
#                     those of --all). A case whose apps column leaves an app out, or whose keys
#                     use ↩ where run.sh refuses it, is skipped for it and shown as such.
#   --cases ID,ID     only these cases of the selected method corpus (default: all of them)
#   --method MODE     telex, simpleTelex or vni: type the cases of that typing method, setting it in
#                     Dấu for the suite (needs the Debug app) and giving the old one back; default the
#                     method Dấu has. Not with --source
#   --runs N          runs of every case in every app (default 1)
#   --delay MS --jitter MS --word-pause MS
#                     pauses of the key sender (default 80, 30, 250: close to everyday typing)
#   --busy MS:PERIOD  safari chrome edge firefox brave vivaldi zen only (run.sh --busy: the
#                     page blocks its main thread MS ms every PERIOD ms); other apps are skipped
#                     with a note
#   --source ID       control: type with this input source instead of Dấu (run.sh --source)
#   --out DIR         evidence folder (default build/regression/<YYYYmmdd-HHMMSS>): environment.txt,
#                     cells.tsv (start time and exit status of every cell; a cell --changed skips
#                     is there with result "same") and, per cell, <app>/<case>-<run>/ with run.sh's
#                     evidence (--out) and run.log. A passed cell keeps no log of its own: it is in
#                     input-method.log
#   --changed         type only the cells whose key changed: a cell is skipped (shown as =) when
#                     the newest ledger row with its key, among builds with the same product as
#                     the installed one, passed (regression-ledger.sh). A build from a tree with
#                     uncommitted changes (commit ending in +) has no product to compare: every
#                     cell is typed. Not with --source.
#   --record --tag vX.Y.Z[-beta.N]
#                     after a run in which every cell has a result, right or wrong, writes the
#                     results into site/src/data/measurements.json for that release tag
#                     (scripts/release/record-typing.sh). Only with --all, at the default pace.
#   --dry-run         print the cases, the apps and the typing method and send nothing
#
# Every cell typed with Dấu from a committed build is added to the ledger
# build/regression/ledger.tsv (date, result, commit, configuration, key, app, case, evidence), and
# the input method's log of the whole suite is one `log stream` that every run.sh call reads
# (--log-stream), kept as input-method.log in the evidence folder.
#
# regression-cases.tsv (Telex), regression-cases-simple-telex.tsv and regression-cases-vni.tsv: one case
# per line, columns separated by one TAB: id, apps (all or a comma list of run.sh app names), keys (run.sh --keys), expect (run.sh --expect, \n for a new line),
# what. Lines that start with # are comments.
#
# Needs what run.sh needs (Accessibility, Dấu installed and enabled, Automation for Notes and
# TextEdit, the apps). All cases of one app (every run) are typed before the next app, so an app
# that fails is seen at that cell (scripts/CLAUDE.md). environment.txt is written before the first
# cell: date, macOS, repo commit and state, the installed Dấu build, Dấu's typing settings (read
# again after the last cell; a change is warned) and the version of each app.
#
# Per cell run.sh's exit status is read as: 0 pass; 1 wrong; 4 or 5 no result; 3 stopped on a guard
# (no result, the next cell goes on); 6 something the cell made is still there after its cleanup,
# and 2 not run or interrupted: the whole suite stops.
#
# Exit status: 0 every cell passed; 1 a cell was wrong, or --record could not write the results; 5 none wrong but some without a result;
# 6 a cell left something it made (each named, left: in the summary); 3 Dấu did not take --method,
# nothing typed; 7 every cell passed but the old typing method is not back; 2 not run (a bad call, no target, or run.sh could not run). The summary block (--- tóm tắt) has evidence, pass, pass_system_correction (passes where macOS changed words by itself, run.sh), wrong, no_result,
# level, the installed build and, per wrong cell, the run.sh line that runs it alone.
set -uo pipefail

SELF="${0:A}"
ROOT="${SELF:h:h:h:h}"
HERE="$ROOT/scripts/selftest/typing"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/args.sh"
source "$HERE/typing-common.sh"
source "$HERE/regression-ledger.sh"
source "$HERE/app-once.sh"
source "$ROOT/scripts/lib/bundle-info.sh"
source "$ROOT/scripts/lib/wait.sh"
RUN="$HERE/run.sh"
APP_BIN=/Applications/Dau.app/Contents/MacOS/Dau
CASES_FILE=""
DEFAULT_APPS=(textedit safari chrome tiptap vscodefile webstorm zed notes obsidian)
# The apps run.sh accepts Return (↩) in, and its apps that take --busy.
RETURN_APPS=(ghostty xterm vscodeterm vscodeswitch webstormterm safari chrome edge firefox brave vivaldi zen vscode vscodefile grokbuild notes textedit mail sublime zed xcode obsidian tiptap webstorm)
BUSY_APPS=(safari chrome edge firefox brave vivaldi zen)
SETTINGS_PLIST=$TYPING_SETTINGS_PLIST

APPS=(); CASES=(); RUNS=1; DELAY=80; JITTER=30; WORD_PAUSE=250; BUSY=""; SOURCE_ID=""; METHOD=""; METHOD_GIVEN=0; OUT=""; DRY_RUN=0; ALL=0; CHANGED_ONLY=0; RECORD=0; RECORD_TAG=""
while (( $# )); do
  case $1 in
    --apps)       arg_list APPS "$@"; shift 2 ;;
    --cases)      arg_list CASES "$@"; shift 2 ;;
    --all)        ALL=1; shift ;;
    --runs)       arg_int "$@"; RUNS=$2; shift 2 ;;
    --delay)      arg_int "$@"; DELAY=$2; shift 2 ;;
    --jitter)     arg_int "$@"; JITTER=$2; shift 2 ;;
    --word-pause) arg_int "$@"; WORD_PAUSE=$2; shift 2 ;;
    --busy)       arg_value "$@"; BUSY=$2; shift 2 ;;
    --source)     arg_value "$@"; SOURCE_ID=$2; shift 2 ;;
    --method)     arg_value "$@"; METHOD=$2; METHOD_GIVEN=1; shift 2 ;;
    --out)        arg_value "$@"; OUT=$2; shift 2 ;;
    --dry-run)    DRY_RUN=1; shift ;;
    --changed)    CHANGED_ONLY=1; shift ;;
    --record)     RECORD=1; shift ;;
    --tag)        arg_value "$@"; RECORD_TAG=$2; shift 2 ;;
    --list)       log_die 2 "--list đã đổi thành --dry-run (xem $SELF --help)" ;;
    -h|--help)    arg_help ;;
    *)            arg_unknown "$1" ;;
  esac
done
(( ALL && ( ${#APPS} || ${#CASES} ) )) && arg_conflict --all "--apps hay --cases"
(( CHANGED_ONLY )) && [[ -n "$SOURCE_ID" ]] && arg_conflict --changed --source
(( RECORD )) && [[ -n "$SOURCE_ID" ]] && arg_conflict --record --source
(( METHOD_GIVEN )) && [[ -n "$SOURCE_ID" ]] && arg_conflict --method --source
(( RECORD )) && [[ -n "$BUSY" ]] && arg_conflict --record --busy
(( RECORD && ! ALL )) && arg_missing "--record cần --all: trang chỉ hiện kết quả của lượt đầy đủ"
(( RECORD )) && [[ "$DELAY $JITTER $WORD_PAUSE" != "80 30 250" ]] && arg_missing "--record cần nhịp gõ mặc định"
(( RECORD )) && [[ -z "$RECORD_TAG" ]] && arg_missing "--record cần --tag vX.Y.Z[-beta.N]"
(( ! RECORD )) && [[ -n "$RECORD_TAG" ]] && arg_missing "--tag chỉ dùng cùng --record"
TARGETED=$(( ALL || ${#APPS} || ${#CASES} ))
(( ${#APPS} )) || APPS=($DEFAULT_APPS)
(( RUNS >= 1 )) || arg_missing "--runs phải là số nguyên dương"
(( DELAY >= 1 )) || arg_missing "--delay ít nhất là 1 ms: phím gửi không cách nhau bị mất trước khi tới app (docs/internal/Compatibility.md 4.2)"
[[ -z "$BUSY" || "$BUSY" =~ ^[0-9]+:[0-9]+$ ]] || arg_missing "--busy phải có dạng MS:PERIOD, ví dụ 300:1000"
[[ -x "$RUN" ]] || log_die 2 "Không thấy $RUN"

CURRENT_METHOD="$(typing_method)"
TYPING_METHOD=""
[[ -z "$SOURCE_ID" ]] && TYPING_METHOD="$CURRENT_METHOD"
if [[ -z "$METHOD" ]]; then
  [[ -z "$SOURCE_ID" ]] && METHOD="$CURRENT_METHOD" || METHOD=telex
fi
[[ "$METHOD" == (telex|simpleTelex|vni) ]] || arg_missing "--method phải là telex, simpleTelex hoặc vni"
(( RECORD )) && [[ "$METHOD" != telex ]] && arg_missing "--record hiện chỉ nhận corpus Telex"
case "$METHOD" in
  telex) CASES_FILE="$HERE/regression-cases.tsv" ;;
  simpleTelex) CASES_FILE="$HERE/regression-cases-simple-telex.tsv" ;;
  vni) CASES_FILE="$HERE/regression-cases-vni.tsv" ;;
esac
[[ -f "$CASES_FILE" ]] || log_die 2 "Chưa có corpus hồi quy cho $METHOD: $CASES_FILE"

# The apps run.sh accepts, from the list both scripts share, so a typo stops here and not mid-suite.
for app in $APPS; do
  (( ${TYPING_APPS[(Ie)$app]} )) || arg_missing "App không có trong run.sh: $app"
  same=(${(M)APPS:#$app}); (( ${#same} == 1 )) || arg_missing "App $app có hai lần trong --apps"
done

# Cases: parallel arrays, in file order.
CASE_ID=(); CASE_APPS=(); CASE_KEYS=(); CASE_EXPECT=(); CASE_WHAT=()
NL=$'\n'
while IFS=$'\t' read -r id apps keys expect what; do
  [[ -z "$id" || "$id" == '#'* ]] && continue
  [[ -n "$apps" && -n "$keys" && -n "$expect" ]] || log_die 2 "Dòng sai trong ${CASES_FILE:t}: $id (cần id, apps, keys, expect, what)"
  CASE_ID+=("$id"); CASE_APPS+=("$apps"); CASE_KEYS+=("$keys")
  CASE_EXPECT+=("${expect//\\n/$NL}"); CASE_WHAT+=("$what")
done < "$CASES_FILE"
(( ${#CASE_ID} )) || log_die 2 "${CASES_FILE:t} không có ca nào"
for c in $CASES; do
  same=(${(M)CASES:#$c}); (( ${#same} == 1 )) || arg_missing "Ca \"$c\" có hai lần trong --cases"
  (( ${CASE_ID[(Ie)$c]} )) || log_die 2 "Không có ca \"$c\" trong ${CASES_FILE:t}"
done
SELECTED=()   # indexes into CASE_*
for (( i = 1; i <= ${#CASE_ID}; i++ )); do
  (( ${#CASES} == 0 || ${CASES[(Ie)${CASE_ID[i]}]} )) && SELECTED+=($i)
done

print -r -- "Ca (${CASES_FILE:t}):"
for i in $SELECTED; do printf '  %-16s %-8s %s\n' "${CASE_ID[i]}" "${CASE_APPS[i]}" "${CASE_WHAT[i]}"; done
print -r -- "App: ${APPS[*]}"
if (( ! DRY_RUN && ! TARGETED )); then
  arg_missing "Chưa chọn đích: dùng --apps, --cases hoặc --all (trên đây là việc --all sẽ làm); không mở app, không gõ"
fi

if (( DRY_RUN )); then
  log_detail "cách gõ của Dấu: ${TYPING_METHOD:-không áp dụng (--source)}; corpus: $METHOD"
  log_done "chỉ liệt kê (--dry-run), không mở app, không gõ"
  exit 0
fi

[[ -n "$OUT" ]] || OUT="$ROOT/build/regression/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT" || log_die 2 "Không tạo được thư mục $OUT"
OUT="${OUT:A}"

# --- typing method -------------------------------------------------------------------
method_is() { [[ "$(typing_method)" == "$1" ]]; }
set_method() { "$APP_BIN" --set-typing-method "$1" >/dev/null 2>&1; wait_until -i 0.1 10 method_is "$1"; }
restore_method() {
  # Only a method this suite set: one changed by hand meanwhile stays.
  [[ "$CURRENT_METHOD" == "$METHOD" ]] && return 0
  method_is "$CURRENT_METHOD" || set_method "$CURRENT_METHOD" && return 0
  log_error "Không trả lại được cách gõ $CURRENT_METHOD; đặt lại trong Cài đặt của Dấu"
  return 1
}
finish() {
  local st=$?
  app_once_finish_all; te_finish; ws_finish; stop_log_stream
  [[ -n "$SOURCE_ID" ]] || restore_method || (( st )) || st=7
  exit $st
}
trap 'exit 130' INT
trap 'exit 143' TERM
if [[ -z "$SOURCE_ID" && "$CURRENT_METHOD" != "$METHOD" ]]; then
  [[ "$(bundle_config /Applications/Dau.app)" == Debug ]] || log_die 3 "Đổi cách gõ cần Dau.app bản Debug (scripts/dev/install-app.sh --debug)"
  log_step "đổi tạm cách gõ từ $CURRENT_METHOD sang $METHOD"
  trap 'restore_method' EXIT   # the suite's own cleanup takes over below
  set_method "$METHOD" || log_die 3 "Dấu không nhận cách gõ $METHOD; không gõ"
  TYPING_METHOD=$METHOD
fi

# --- environment --------------------------------------------------------------------
settings_text() { # the typing settings JSON of Dấu, decoded
  local raw
  raw="$(plutil -extract settings raw -o - "$SETTINGS_PLIST" 2>/dev/null)" || { print -r -- "không đọc được khoá settings"; return; }
  print -r -- "$raw" | base64 -D 2>/dev/null || print -r -- "$raw"
}
settings_mtime() { typing_method_mtime; }
app_bundle_id() {
  case "$1" in
    safari) print com.apple.Safari ;; chrome|tiptap|xterm|gdocs|wordweb) print com.google.Chrome ;;
    textedit) print com.apple.TextEdit ;; notes) print com.apple.Notes ;; mail) print com.apple.mail ;;
    edge) print com.microsoft.edgemac ;; firefox) print org.mozilla.firefox ;;
    brave) print com.brave.Browser ;; vivaldi) print com.vivaldi.Vivaldi ;; zen) print app.zen-browser.zen ;;
    vscode|vscodefile|vscodeterm|vscodeswitch) print com.microsoft.VSCode ;;
    webstorm|webstormterm) print com.jetbrains.WebStorm ;; zed) print dev.zed.Zed ;;
    obsidian) print md.obsidian ;; terminal) print com.apple.Terminal ;; sublime) print com.sublimetext.4 ;;
    ghostty|ghosttyvim) print com.mitchellh.ghostty ;; xcode|xcodeswift) print com.apple.dt.Xcode ;;
    notion) print notion.id ;; telegram) print ru.keepcoder.Telegram ;;
  esac
}
app_version() { # app name of run.sh
  local id app_path v
  id="$(app_bundle_id "$1")"
  [[ -n "$id" ]] || { print -r -- "không rõ"; return; }
  app_path="$(mdfind "kMDItemCFBundleIdentifier == '$id'" 2>/dev/null | head -1)"
  [[ -n "$app_path" ]] || { print -r -- "không thấy app"; return; }
  v="$(defaults read "$app_path/Contents/Info" CFBundleShortVersionString 2>/dev/null)"
  print -r -- "${v:-không đọc được} ($app_path)"
}
# The Zed settings that decide what Return does in the cell's file: a custom keymap, vim or helix
# mode and the base keymap (restore-return, Compatibility.md 5.13). Only these keys are copied.
zed_setup() {
  local dir="$HOME/.config/zed" keys
  keys="$(grep -o -E '"(base_keymap|vim_mode|helix_mode)"[[:space:]]*:[[:space:]]*[^,}[:space:]]+' \
    "$dir/settings.json" 2>/dev/null | tr -d ' \t' | tr '\n' ' ')"
  print -r -- "file .${CLI_EDITOR_EXT:-txt}; settings: ${keys:-mặc định}; keymap.json: $([[ -s "$dir/keymap.json" ]] && print có || print không)"
}
typeset -A APP_VERSION
write_environment() {
  local dirty versions app
  dirty="$(git -C "$ROOT" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  versions="$(DAU_OUTPUT=agent "$ROOT/scripts/dev/dau-version.sh" 2>/dev/null | grep -E '^(installed|process):')"
  {
    print -r -- "date: $(date '+%Y-%m-%d %H:%M:%S %z')"
    print -r -- "macos: $(sw_vers -productName) $(sw_vers -productVersion) ($(sw_vers -buildVersion))"
    print -r -- "repo: $(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null) · $([[ "$dirty" == 0 ]] && print sạch || print "có $dirty file đổi")"
    print -r -- "$versions"
    print -r -- "settings file mtime: $(settings_mtime)"
    print -r -- "typing_method: ${TYPING_METHOD:-không áp dụng (--source)}"
    print -r -- "settings: $(settings_text)"
    print -r -- "options: method=$METHOD apps=${APPS[*]} runs=$RUNS delay=$DELAY jitter=$JITTER word-pause=$WORD_PAUSE busy=${BUSY:-không} source=${SOURCE_ID:-Dấu}"
    for app in $APPS; do
      APP_VERSION[$app]="$(app_version "$app")"
      print -r -- "app $app: ${APP_VERSION[$app]}"
    done
    (( ${APPS[(Ie)tiptap]} )) && print -r -- "app tiptap: TipTap 2.26.1"
    (( ${APPS[(Ie)zed]} )) && print -r -- "app zed setup: $(zed_setup)"
  } > "$OUT/environment.txt"
  BUILD_LINE="$(print -r -- "$versions" | grep '^installed:' | head -1)"
}

# --- WebStorm -----------------------------------------------------------------------
# A WebStorm that is not running is launched once for all its cells (run.sh would launch and quit it
# per cell) and quit normally after the last one, then its settings are cleaned.
WS_USED=0; WS_LAUNCHED=0; WS_FINISHED=0; WS_LAST=0; WS_STARTED=0
for app in $APPS; do [[ $app == (webstorm|webstormterm) ]] && WS_USED=1; done
for (( i = 1; i <= ${#APPS}; i++ )); do [[ ${APPS[i]} == (webstorm|webstormterm) ]] && WS_LAST=$i; done
ws_start() {
  (( WS_USED && ! WS_STARTED )) || return 0
  WS_STARTED=1
  if ws_running; then
    log_detail "WebStorm đang chạy: giữ nguyên; thoát nó rồi chạy webstorm-cleanup.sh --yes sau lượt này"
    return 0
  fi
  log_detail "mở WebStorm một lần cho mọi ô của nó"
  open -b "$WS_BUNDLE_ID"
  WS_LAUNCHED=1
  if ! wait_until -i 1 60 ws_running; then log_warn "WebStorm chưa chạy sau 60 giây: run.sh sẽ tự mở nó"; return 0; fi
  # Fixed: the IDE shows its first window after the process is up; nothing common to poll.
  sleep 8
}
ws_finish() {
  (( WS_STARTED && ! WS_FINISHED )) || return 0
  WS_FINISHED=1
  if (( WS_LAUNCHED )); then
    osascript -e "tell application id \"$WS_BUNDLE_ID\" to quit" >/dev/null 2>&1
    if wait_until -i 0.5 40 ws_gone; then
      "$HERE/webstorm-cleanup.sh" --yes || log_warn "webstorm-cleanup.sh báo lỗi: chạy lại tay sau khi xem thông báo"
    else
      log_warn "WebStorm chưa thoát sau 40 giây (có thể đang hỏi xác nhận): thoát tay (không Force Quit), rồi chạy scripts/selftest/typing/webstorm-cleanup.sh --yes"
    fi
  elif ws_running; then
    log_warn "WebStorm vẫn chạy: thoát nó rồi chạy scripts/selftest/typing/webstorm-cleanup.sh --yes"
  fi
}

# --- TextEdit ------------------------------------------------------------------------
# A TextEdit that is not running is launched once for all its cells (run.sh would launch and quit
# it per cell) and quit after the last one, only when no document is left: the windows macOS
# restores at launch are the user's (run.sh release_textedit_app). Each cell still types into a new
# document of its own.
te_running() { pgrep -xq TextEdit; }
te_gone() { ! te_running; }
TE_USED=0; TE_LAUNCHED=0; TE_FINISHED=0; TE_LAST=0; TE_STARTED=0
for (( i = 1; i <= ${#APPS}; i++ )); do [[ ${APPS[i]} == textedit ]] && { TE_USED=1; TE_LAST=$i; }; done
te_start() {
  (( TE_USED && ! TE_STARTED )) || return 0
  TE_STARTED=1
  te_running && return 0
  log_detail "mở TextEdit một lần cho mọi ô của nó"
  # `launch`, as run.sh does: no Untitled document and no Open panel.
  osascript -e 'tell application "TextEdit" to launch' >/dev/null 2>&1
  TE_LAUNCHED=1
  wait_until -i 0.3 15 te_running || log_warn "TextEdit chưa chạy sau 15 giây: run.sh sẽ tự mở nó"
}
te_finish() {
  (( TE_STARTED && ! TE_FINISHED )) || return 0
  TE_FINISHED=1
  (( TE_LAUNCHED )) && te_running || return 0
  local n; n="$(osascript -e 'tell application "TextEdit" to count documents' 2>/dev/null)"
  if [[ "$n" != 0 ]]; then
    log_detail "TextEdit để chạy: còn ${n:-?} tài liệu không phải của lượt này"
    return 0
  fi
  osascript -e 'tell application "TextEdit" to quit' >/dev/null 2>&1
  wait_until -i 0.3 10 te_gone || log_warn "TextEdit chưa thoát sau 10 giây: thoát tay (không Force Quit)"
}

# The input method's log for every cell: one stream for the suite, read by each run.sh call.
LOG_STREAM_FILE=""; LOG_STREAM_PID=""
stop_log_stream() {
  [[ -n "$LOG_STREAM_PID" ]] && kill -TERM "$LOG_STREAM_PID" 2>/dev/null
  [[ -n "$LOG_STREAM_FILE" ]] && rm -f "$LOG_STREAM_FILE.pid"
  LOG_STREAM_PID=""
}
trap finish EXIT

# --- the cells ----------------------------------------------------------------------
typeset -A CELL_N CELL_PASS CELL_WRONG CELL_NONE CELL_SKIP
PASS=0; WRONG=0; WRONG_CELLS=0; NO_RESULT=0; SKIPPED=0; SYSTEM_CORRECTED=0
WRONG_LINES=(); STOPPED_NOT_RUN=0; NOT_RUN_WHY=""; STOPPED_LEFT=0; LEFT_LINES=()
CELLS_TSV="$OUT/cells.tsv"
print -r -- "app	case	run	start	exit	result" > "$CELLS_TSV"

case_applies() { # index app → status 0 when the case is typed into the app
  local list="${CASE_APPS[$1]}"
  [[ "$list" == all ]] || (( ${${(s:,:)list}[(Ie)$2]} ))
}
shown() { local t="${1%%[[:space:]]#}"; print -r -- "${t//$'\n'/\\n}"; }
rerun_command() { # index app
  local i=$1 cmd="scripts/selftest/typing/run.sh --delay $DELAY --jitter $JITTER --word-pause $WORD_PAUSE"
  [[ -n "$BUSY" ]] && cmd+=" --busy $BUSY"
  [[ -n "$SOURCE_ID" ]] && cmd+=" --source $SOURCE_ID"
  cmd+=" --keys ${(qq)CASE_KEYS[i]} --expect ${(q+)CASE_EXPECT[i]} --apps $2"
  print -r -- "$cmd"
}

run_cell() { # index app run → sets CELL_RESULT: pass|wrong|none|stopped|notrun
  local i=$1 app=$2 n=$3 dir st got
  local -a args
  dir="$OUT/$app/${CASE_ID[i]}-$n"
  mkdir -p "$dir"
  args=(--delay "$DELAY" --jitter "$JITTER" --word-pause "$WORD_PAUSE" --out "$dir" --keys "${CASE_KEYS[i]}" --expect "${CASE_EXPECT[i]}")
  [[ -n "$BUSY" ]] && args+=(--busy "$BUSY")
  [[ -n "$LOG_STREAM_PID" ]] && args+=(--log-stream "$LOG_STREAM_FILE")
  [[ -n "$SOURCE_ID" ]] && args+=(--source "$SOURCE_ID")
  CELL_START="$(date '+%H:%M:%S')"
  "$RUN" "${args[@]}" --apps "$app" > "$dir/run.log" 2>&1
  st=$?
  CELL_EXIT=$st
  case $st in
    0) CELL_RESULT=pass ;;
    1) CELL_RESULT=wrong ;;
    4|5) CELL_RESULT=none ;;
    3) CELL_RESULT=stopped ;;
    6) CELL_RESULT=left ;;
    *) CELL_RESULT=notrun ;;
  esac
  CELL_TEXT=""
  [[ -r "$dir/$app.txt" ]] && CELL_TEXT="$(<"$dir/$app.txt")"
  # The suite's log holds the same lines.
  [[ $CELL_RESULT == pass && -s "$LOG_STREAM_FILE" ]] && rm -f "$dir/$app.perf.log"
  CELL_REASON="$(sed -n 's/^reason: //p' "$dir/$app.status" 2>/dev/null)"
  CELL_SYSTEM_CORRECTION="$(sed -n 's/^system_correction: //p' "$dir/$app.status" 2>/dev/null)"
}

write_environment
SETTINGS_BEFORE="$(settings_text)|$(settings_mtime)"
log_step "Hồi quy gõ: ${#SELECTED} ca × ${#APPS} app × $RUNS lượt (${APPS[*]})"
log_detail "nhịp gõ: nghỉ $DELAY ms ±$JITTER, sau mỗi dấu cách thêm $WORD_PAUSE ms${BUSY:+; trang bận $BUSY}${SOURCE_ID:+; nguồn đối chứng $SOURCE_ID}"
log_detail "bằng chứng: $OUT"

IM_BUNDLE="$HOME/Library/Input Methods/DauInputMethod.app"
IM_ID="$(plutil -extract CFBundleIdentifier raw -o - "$IM_BUNDLE/Contents/Info.plist" 2>/dev/null)" || IM_ID=""
if [[ -n "$IM_ID" ]]; then
  LOG_STREAM_FILE="$OUT/input-method.log"
  if typing_log_stream_start "$LOG_STREAM_FILE" "$IM_ID"; then
    LOG_STREAM_PID=$TYPING_LOG_STREAM_PID
    print -r -- "$LOG_STREAM_PID" > "$LOG_STREAM_FILE.pid"
  else
    log_warn "Không mở được log stream của bộ gõ: mỗi ô của run.sh tự mở một stream"
  fi
fi

# --- ledger (regression-ledger.sh) -----------------------------------------------------
LEDGER_FILE="$ROOT/build/regression/ledger.tsv"
BUILD_COMMIT="$(bundle_commit "$IM_BUNDLE")"
BUILD_CONFIG="$(bundle_config "$IM_BUNDLE")"
LEDGER_ON=0
if [[ -z "$SOURCE_ID" && "$BUILD_COMMIT" =~ ^[0-9a-f]{7,40}$ ]]; then
  LEDGER_ON=1
  mkdir -p "${LEDGER_FILE:h}"
elif [[ -z "$SOURCE_ID" ]]; then
  log_warn "Bộ gõ đã cài là bản ${BUILD_COMMIT:-không rõ commit}: không so được mã sản phẩm, không ghi sổ$( (( CHANGED_ONLY )) && print -r -- ", --changed gõ mọi ô")"
fi
# The text settings of macOS that change typed text, and the input sources it offers.
system_text_settings() {
  local k
  for k in NSAutomaticSpellingCorrectionEnabled NSAutomaticCapitalizationEnabled NSAutomaticPeriodSubstitutionEnabled \
    NSAutomaticQuoteSubstitutionEnabled NSAutomaticDashSubstitutionEnabled NSAutomaticTextCompletionEnabled; do
    print -r -- "$k=$(defaults read -g "$k" 2>/dev/null)"
  done
  defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null
}
KEY_BASE=("$(sw_vers -buildVersion)" "$(sysctl -n machdep.cpu.brand_string)" "$(settings_text)" "$(system_text_settings)"
  "delay=$DELAY jitter=$JITTER word-pause=$WORD_PAUSE busy=$BUSY")
typeset -A CELL_KEY CELL_SAME
UNCHANGED=0
cell_is_typed() { # index app → status 0 when the case applies to the app and run.sh takes its keys there
  case_applies $1 $2 || return 1
  [[ "${CASE_KEYS[$1]}" != *(↩|'{return}')* ]] || (( ${RETURN_APPS[(Ie)$2]} ))
}
if (( LEDGER_ON )); then
  for app in $APPS; do
    app_env="${APP_VERSION[$app]%% \(*}"
    [[ $app == zed ]] && app_env+=" · $(zed_setup)"
    for i in $SELECTED; do
      cell_is_typed $i $app || continue
      cell="$app|${CASE_ID[i]}"
      CELL_KEY[$cell]="$(regression_ledger_key "${KEY_BASE[@]}" "$app" "$app_env" "${CASE_ID[i]}" "${CASE_KEYS[i]}" "${CASE_EXPECT[i]}")"
      if (( CHANGED_ONLY )) && same="$(regression_ledger_unchanged "$LEDGER_FILE" "$BUILD_COMMIT" "${CELL_KEY[$cell]}")"; then
        CELL_SAME[$cell]="$same"
      fi
    done
  done
fi
app_has_cells() { # app → status 0 when one of its cells is typed in this run
  local i
  for i in $SELECTED; do
    cell_is_typed $i $1 && [[ -z "${CELL_SAME[$1|${CASE_ID[i]}]:-}" ]] && return 0
  done
  return 1
}
ledger_record() { # index app run
  (( LEDGER_ON )) || return 0
  local result=$CELL_RESULT
  [[ $result == (pass|wrong) ]] || result=none
  regression_ledger_append "$LEDGER_FILE" "$(date '+%Y-%m-%d %H:%M:%S')" "$result" "$BUILD_COMMIT" "$BUILD_CONFIG" \
    "${CELL_KEY[$2|${CASE_ID[$1]}]:-}" "$2" "${CASE_ID[$1]}" "${${OUT}#$ROOT/}/$2/${CASE_ID[$1]}-$3"
}

APP_INDEX=0
for app in $APPS; do
  (( APP_INDEX++ ))
  (( STOPPED_NOT_RUN || STOPPED_LEFT )) && break
  if [[ -n "$BUSY" ]] && (( ! ${BUSY_APPS[(Ie)$app]} )); then
    log_detail "$app: bỏ qua, --busy chỉ dùng với ${BUSY_APPS[*]}"
    for i in $SELECTED; do CELL_SKIP["$app|${CASE_ID[i]}"]=1; (( SKIPPED++ )); done
    continue
  fi
  if app_has_cells $app; then
    [[ $app == (webstorm|webstormterm) ]] && ws_start
    [[ $app == textedit ]] && te_start
    app_once_start "$app" "$(app_bundle_id "$app")"
  fi
  for i in $SELECTED; do
    id="${CASE_ID[i]}"; key="$app|$id"
    if ! case_applies $i $app; then
      CELL_SKIP[$key]=1; (( SKIPPED++ ))
      print -r -- "– $app  $id  (không áp dụng cho app này)"
      continue
    fi
    if [[ "${CASE_KEYS[i]}" == *(↩|'{return}')* ]] && ! (( ${RETURN_APPS[(Ie)$app]} )); then
      CELL_SKIP[$key]=1; (( SKIPPED++ ))
      print -r -- "– $app  $id  (run.sh không nhận ↩ ở app này)"
      continue
    fi
    if [[ -n "${CELL_SAME[$key]:-}" ]]; then
      (( UNCHANGED++ ))
      print -r -- "$app	$id	0	${CELL_SAME[$key]#* }	-	same" >> "$CELLS_TSV"
      print -r -- "= $app  $id  (đạt ở ${CELL_SAME[$key]%% *} lúc ${CELL_SAME[$key]#* }; mã sản phẩm và điều kiện không đổi)"
      continue
    fi
    for (( n = 1; n <= RUNS; n++ )); do
      run_cell $i $app $n
      CELL_N[$key]=$(( ${CELL_N[$key]:-0} + 1 ))
      print -r -- "$app	$id	$n	$CELL_START	$CELL_EXIT	$CELL_RESULT" >> "$CELLS_TSV"
      ledger_record $i $app $n
      case $CELL_RESULT in
        pass)
          CELL_PASS[$key]=$(( ${CELL_PASS[$key]:-0} + 1 )); (( PASS++ ))
          if [[ -n "$CELL_SYSTEM_CORRECTION" ]]; then
            (( SYSTEM_CORRECTED++ ))
            print -r -- "✓ $app  $id  #$n  $CELL_START  macOS tự sửa: $CELL_SYSTEM_CORRECTION"
          elif (( ! ${DAU_LOG_AGENT:-0} )); then   # an agent reads it off the matrix
            print -r -- "✓ $app  $id  #$n  $CELL_START"
          fi ;;
        wrong)
          CELL_WRONG[$key]=$(( ${CELL_WRONG[$key]:-0} + 1 )); (( WRONG++ ))
          (( CELL_WRONG[$key] == 1 && ++WRONG_CELLS ))
          print -r -- "✗ $app  $id  #$n  $CELL_START  đọc lại: \"$(shown "$CELL_TEXT")\"  mong đợi: \"$(shown "${CASE_EXPECT[i]}")\""
          # Three digests say whether the cells fail alike; the others are in the evidence folder.
          (( CELL_WRONG[$key] == 1 && WRONG_CELLS <= 3 )) && [[ -s "$OUT/$app/$id-$n/$app.digest.txt" ]] && sed 's/^/    /' "$OUT/$app/$id-$n/$app.digest.txt"
          (( CELL_WRONG[$key] == 1 )) && WRONG_LINES+=("$app $id #$n: $(rerun_command $i $app)") ;;
        none|stopped)
          CELL_NONE[$key]=$(( ${CELL_NONE[$key]:-0} + 1 )); (( NO_RESULT++ ))
          print -r -- "– $app  $id  #$n  $CELL_START  không có kết quả: ${CELL_REASON:-không rõ lý do} (run.sh thoát $CELL_EXIT; xem $OUT/$app/$id-$n/run.log)" ;;
        left)
          CELL_NONE[$key]=$(( ${CELL_NONE[$key]:-0} + 1 )); (( NO_RESULT++ ))
          STOPPED_LEFT=1
          LEFT_LINES=("${(@f)$(<"$OUT/$app/$id-$n/left.txt")}")
          print -r -- "– $app  $id  #$n  $CELL_START  chưa dọn xong: ${(j:; :)LEFT_LINES}"
          break ;;
        notrun)
          CELL_NONE[$key]=$(( ${CELL_NONE[$key]:-0} + 1 )); (( NO_RESULT++ ))
          STOPPED_NOT_RUN=1
          [[ -s "$OUT/$app/$id-$n/left.txt" ]] && LEFT_LINES=("${(@f)$(<"$OUT/$app/$id-$n/left.txt")}")
          if (( CELL_EXIT >= 128 )); then NOT_RUN_WHY="bị ngắt giữa $app/$id (run.sh thoát $CELL_EXIT)"; else NOT_RUN_WHY="run.sh không chạy được $app/$id (thoát $CELL_EXIT, xem $OUT/$app/$id-$n/run.log)"; fi
          print -r -- "– $app  $id  #$n  $CELL_START  chưa chạy: $NOT_RUN_WHY"
          break ;;
      esac
    done
    (( STOPPED_NOT_RUN || STOPPED_LEFT )) && break
  done
  (( APP_INDEX == WS_LAST )) && ws_finish
  (( APP_INDEX == TE_LAST )) && te_finish
  app_once_finish "$app"
done
app_once_finish_all
te_finish
ws_finish
stop_log_stream

# --- report -------------------------------------------------------------------------
SETTINGS_AFTER="$(settings_text)|$(settings_mtime)"
if [[ "$SETTINGS_AFTER" != "$SETTINGS_BEFORE" ]]; then
  log_warn "Cài đặt gõ của Dấu đã đổi trong lượt chạy (settings hoặc giờ ghi file): kết quả có thể lẫn hai chế độ gõ"
  print -r -- "settings after: ĐÃ ĐỔI: $(settings_text) · mtime $(settings_mtime)" >> "$OUT/environment.txt"
else
  print -r -- "settings after: không đổi" >> "$OUT/environment.txt"
fi

cell_text() { # app case
  local key="$1|$2" n=${CELL_N[$1|$2]:-0} s
  if (( ${CELL_SKIP[$key]:-0} )); then print -r -- "skip"; return; fi
  if [[ -n "${CELL_SAME[$key]:-}" ]]; then print -r -- "="; return; fi
  (( n )) || { print -r -- "·"; return; }
  s="${CELL_PASS[$key]:-0}/$n"
  (( ${CELL_WRONG[$key]:-0} )) && s+="✗"
  (( ${CELL_NONE[$key]:-0} )) && s+="–"
  print -r -- "$s"
}
print -r -- ""
print -r -- "Ma trận (đạt/số lượt; ✗ có ô sai, – có ô không có kết quả, skip không áp dụng, = đã đạt trên cùng mã sản phẩm và điều kiện, · chưa chạy):"
printf "%16s" ""
for app in $APPS; do print -rn -- "${(r:12:)app}"; done
printf '\n'
for i in $SELECTED; do
  print -rn -- "${(r:16:)${CASE_ID[i]}}"
  for app in $APPS; do print -rn -- "${(r:12:)$(cell_text $app ${CASE_ID[i]})}"; done
  printf '\n'
done
print -r -- ""

RECORDED=""; RECORD_FAILED=0
if (( RECORD )); then
  if (( STOPPED_LEFT || STOPPED_NOT_RUN || NO_RESULT )); then
    log_warn "Lượt gõ chưa trọn: không ghi kết quả cho $RECORD_TAG."
  elif "$ROOT/scripts/release/record-typing.sh" --evidence "$OUT" --tag "$RECORD_TAG" > "$OUT/record.log" 2>&1; then
    RECORDED="site/src/data/measurements.json cho $RECORD_TAG"
    log_ok "Đã ghi kết quả vào $RECORDED"
  else
    grep -E '^(✗|    )' "$OUT/record.log" >&2
    log_error "Kết quả chưa được ghi cho $RECORD_TAG (nhật ký $OUT/record.log)."
    RECORD_FAILED=1
  fi
fi

LEVEL="tích hợp trên app thật"
[[ -z "$BUSY" ]] || LEVEL+=" · trang bận $BUSY"
log_facts "typing_method: ${TYPING_METHOD:-không áp dụng (--source)}" "evidence: $OUT" "pass: $PASS" "pass_system_correction: $SYSTEM_CORRECTED" "wrong: $WRONG" "no_result: $NO_RESULT" "skipped: $SKIPPED" "unchanged: $UNCHANGED" "recorded: ${RECORDED:-no}" "ledger: $( (( LEDGER_ON )) && print -r -- "$LEDGER_FILE" || print -r -- "không ghi")" \
  ${LEFT_LINES[@]/#/left: } "level: $LEVEL" "${BUILD_LINE:-installed: không đọc được}" "environment: $OUT/environment.txt" "$WRONG_LINES[@]"
if (( ! ${DAU_LOG_AGENT:-0} )); then
  for l in $WRONG_LINES; do log_detail "chạy lại ô sai: $l"; done
fi

if (( STOPPED_LEFT )); then
  for l in $LEFT_LINES; do log_error "Chưa dọn được: $l"; done
  log_error "Dừng: một ô chưa dọn xong thứ nó đã tạo (mã thoát 6); các ô sau không chạy"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả; chưa dọn xong"
  exit 6
elif (( STOPPED_NOT_RUN )); then
  for l in $LEFT_LINES; do log_error "Chưa dọn được: $l"; done
  log_error "Không chạy được: $NOT_RUN_WHY (mã thoát 2)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả; dừng giữa chừng"
  exit 2
elif (( WRONG )); then
  log_error "Có ô sai (mã thoát 1)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
  exit 1
elif (( NO_RESULT )); then
  log_warn "Không ô nào sai nhưng $NO_RESULT ô không có kết quả (mã thoát 5)"
  log_done "$PASS đạt, $WRONG sai, $NO_RESULT không có kết quả"
  exit 5
fi
if (( RECORD_FAILED )); then
  log_done "$PASS ô đạt, nhưng kết quả chưa được ghi"
  exit 1
fi
if (( PASS == 0 && UNCHANGED )); then
  log_ok "Không ô nào cần gõ lại: $UNCHANGED ô đã đạt trên cùng mã sản phẩm và điều kiện"
else
  log_ok "Mọi ô đạt"
fi
log_done "$PASS ô đạt$( (( UNCHANGED )) && print -r -- ", $UNCHANGED ô không đổi")"
exit 0
