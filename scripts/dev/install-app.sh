#!/bin/zsh
# Builds Dấu.app and installs it into /Applications; the app then replaces the installed input method.
# Side effects: builds; unless --build-only: installs app, installs input method, kills processes, deletes data
# The only install script. Release unless --debug: Release is the build for day-to-day
# typing (no get-task-allow, no per-key log, D8); Debug only while measuring.
#
# 1. Builds scheme Dau (the app with the input method inside it, universal), shown as the X.Y.Z
#    of the nearest vX.Y.Z[-beta.N] tag on HEAD (no tag: the number in project.yml), and checks the
#    build before anything outside the repo is touched: each bundle holds only the icon set
#    its Info.plist names (an earlier build's other set, left by Xcode after DAU_OFFICIAL
#    changed, is removed by one clean rebuild; D25), the app's signature (--deep --strict)
#    and the input method inside it (dau_check_input_method, scripts/lib/build.sh).
#    --build-only stops here.
# 2. Quits a running Dấu.app normally. The new copy is written next to the installed one
#    first (a hidden sibling in /Applications), so a failed copy leaves the installed app
#    as it was; then the installed copy goes to the Trash with /usr/bin/trash (it can be
#    put back; no Finder, so no Automation prompt) and the new one is renamed into place.
#    It is then registered with LaunchServices: ditto alone does not register it, and
#    Spotlight and "Open With" miss an unregistered copy (HostApp, behind the input
#    menu's "Cài đặt Dấu…", also looks in /Applications itself: docs/internal/Architecture.md).
# 3. Runs `Dau --reconcile-input-method` from the copy now in /Applications, the owner
#    copy (D37): the app itself replaces the installed input method with the one inside
#    it, as it does at every launch, and stops the old input method process. The script
#    copies no input method. The command's line is printed; its exit status decides:
#      0, 3  the installed input method is the one inside the app: done
#      4     no input method installed: not an error. The first install is the user's
#            click on "Bật Dấu" in the app; the script installs and enables nothing (N4)
#      6     the installed input method's signature is wrong: not replaced; the user
#            clicks "Cài lại" in the app. The script exits 1
#      1, 5, 7, other  error: Dấu.app is in /Applications, the input method is unchanged.
#            The script exits 1
# 4. Opens Dấu.app again if it was running, then sums up what is installed and running
#    (scripts/dev/dau-version.sh --summary); the full table of dau-version.sh follows only
#    when something is off.
#
# Output: four phases (Build, Kiểm, Cài, Bộ gõ) with one result line each, then the summary
# (scripts/README.md, "Đầu ra"). xcodebuild's own output goes to build/logs/; its error lines
# are printed when it fails.
#
# Nothing is enabled or selected (N4).
#
# Usage:
#   scripts/dev/install-app.sh               build Release of HEAD, install: the build for day-to-day
#                                            use (on main, after git pull). Stops when tracked files
#                                            have uncommitted changes, so an installed Release is
#                                            always one commit; warns when HEAD lacks origin/main
#   scripts/dev/install-app.sh --debug       Debug of the working tree, uncommitted changes included
#   scripts/dev/install-app.sh --build-only  build and check only, touch nothing outside the repo
#                                            (any working tree, Release or Debug)
#   scripts/dev/install-app.sh --no-build    skip xcodegen and xcodebuild: check and install the
#                                            build already in build/DerivedData.noindex. Debug and
#                                            Release builds sit side by side there, so after a Debug
#                                            run `--no-build` puts the last Release back without a
#                                            build, even while the working tree has changes (also
#                                            used by scripts/selftest/app-group.sh after its build)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/wait.sh"
source "$ROOT/scripts/lib/build.sh"
source "$ROOT/scripts/lib/bundle-config.sh"
DERIVED="$DAU_DERIVED"
DEST="/Applications/Dau.app"
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

CONFIG=Release
BUILD_ONLY=0
SKIP_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --debug) CONFIG=Debug ;;
    --build-only) BUILD_ONLY=1 ;;
    --no-build) SKIP_BUILD=1 ;;
    -h|--help) log_usage "$0"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $arg (dùng --debug, --build-only, --no-build hoặc không có tham số)" ;;
  esac
done
if [[ "$SKIP_BUILD" == 1 && "$BUILD_ONLY" == 1 ]]; then
  log_die 2 "--no-build và --build-only không đi cùng nhau."
fi

# An installed Release is always one commit: built from a clean HEAD, never from
# uncommitted changes (the stamp would carry "+"). Debug and --build-only take any tree.
if [[ "$CONFIG" == Release && "$BUILD_ONLY" == 0 && "$SKIP_BUILD" == 0 ]]; then
  if [[ -n "$(git -C "$ROOT" status --porcelain --untracked-files=no 2>/dev/null)" ]]; then
    log_error "Cây làm việc có thay đổi chưa commit: bản Release chỉ build từ một commit."
    log_hint "Commit trước rồi chạy lại." \
      "Cần cài lại bản Release đã build (ví dụ sau một lượt đo Debug): scripts/dev/install-app.sh --no-build" \
      "Cần thử thay đổi chưa commit: scripts/dev/install-app.sh --debug"
    exit 1
  fi
  # Offline: compares with origin/main as of the last fetch.
  if git -C "$ROOT" rev-parse --verify --quiet origin/main >/dev/null \
     && ! git -C "$ROOT" merge-base --is-ancestor origin/main HEAD; then
    log_warn "HEAD chưa có commit mới nhất của origin/main (theo lần fetch gần nhất): bản cài sẽ không phải bản mới nhất."
    log_hint "Trên main: git pull --ff-only rồi chạy lại."
  fi
fi

head_commit="$(git -C "$ROOT" rev-parse --short=7 HEAD 2>/dev/null || true)"
# The install before this run, for the agent output's "how to put it back".
IM_INSTALLED="$HOME/Library/Input Methods/DauInputMethod.app"
installed_as() { # bundle -> "<commit> · <configuration>", or empty when not there
  [[ -f "$1/Contents/Resources/BuildCommit.txt" ]] || return 0
  print -r -- "$(<"$1/Contents/Resources/BuildCommit.txt") · $(bundle_config "$1")"
}
before_im=$(installed_as "$IM_INSTALLED")
head_label=$head_commit
[[ -n "$(git -C "$ROOT" status --porcelain --untracked-files=no 2>/dev/null)" ]] && head_label+="+"
version="$(dau_marketing_version)"
[[ -n "$version" ]] || version="$(sed -n 's/^ *MARKETING_VERSION: *//p' "$ROOT/project.yml" | head -1)"
if [[ "$BUILD_ONLY" == 1 ]]; then
  log_plan Build Kiểm
  log_title "$version" "$head_label · $CONFIG · universal · chỉ build"
else
  log_plan Build Kiểm Cài "Bộ gõ"
  log_title "$version" "$head_label · $CONFIG · universal → /Applications"
fi

if [[ "$SKIP_BUILD" == 0 ]]; then
  log_phase Build "$CONFIG universal"
  # dau_build stops before building when the keychain has no usable certificate.
  dau_build Dau "$CONFIG" || log_die "Không build được Dau.app."
else
  log_phase Build "--no-build: bản $CONFIG có sẵn trong build/DerivedData.noindex"
fi

APP="$DERIVED/Build/Products/$CONFIG/Dau.app"
EMBEDDED_IM="$APP/Contents/Library/Input Methods/DauInputMethod.app"
[[ -d "$APP" ]] || log_die "Không thấy $APP (bản $CONFIG chưa build)."
built_commit="$(cat "$APP/Contents/Resources/BuildCommit.txt" 2>/dev/null || true)"

# --no-build installs whatever is in build/ (stamp rule of scripts/build/stamp-build-commit.sh:
# "+" = built with uncommitted changes). A Release with "+" (only --build-only makes one) is
# not installed: an installed Release is one commit.
if [[ "$SKIP_BUILD" == 1 && "$CONFIG" == Release && ( -z "$built_commit" || "$built_commit" == *+ ) ]]; then
  log_die "Bản Release trong build/ không phải của một commit (${built_commit:-không có mã}): không cài. Commit rồi chạy scripts/dev/install-app.sh."
fi

# D25: a bundle must hold only the icon set its Info.plist names. Xcode's incremental build
# keeps the other set's .icns after DAU_OFFICIAL changes (assetcatalog_output and the
# product bundle are never pruned), and AppKit then showed the standard icon on a
# development build (docs/internal/history/LogM6.md). Prints the stray files.
stray_icons() { # bundle
  local named
  named=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' "$1/Contents/Info.plist" 2>/dev/null) || named=""
  local f
  for f in "$1"/Contents/Resources/*.icns(N); do
    [[ ${f:t:r} == ${named%.icns} ]] || print -r -- "${f#$DAU_ROOT/}"
  done
}
stray=("${(@f)$(stray_icons "$APP"; stray_icons "$EMBEDDED_IM")}")
stray=(${stray:#})
if (( ${#stray} )) && [[ "$SKIP_BUILD" == 0 ]]; then
  log_warn "Bản build còn biểu tượng của lần build trước: ${stray[*]}. Xoá đầu ra asset catalog cũ rồi build lại."
  rm -rf "$DERIVED"/Build/Intermediates.noindex/Dau.build/"$CONFIG"/*.build/assetcatalog_output \
         "$DERIVED/Build/Products/$CONFIG/Dau.app" "$DERIVED/Build/Products/$CONFIG/DauInputMethod.app"
  dau_build Dau "$CONFIG" || log_die "Không build được Dau.app."
  stray=("${(@f)$(stray_icons "$APP"; stray_icons "$EMBEDDED_IM")}")
  stray=(${stray:#})
fi
(( ${#stray} )) && log_die "Bản build có biểu tượng không đúng tên trong Info.plist: ${stray[*]} (D25): không cài."

if [[ "$SKIP_BUILD" == 0 ]]; then
  log_phase_ok "Dau.app $CONFIG, commit ${built_commit:-không rõ}"
elif [[ "${built_commit%+}" != "$head_commit" ]]; then
  log_phase_warn "dùng bản $CONFIG đã build của ${built_commit:-?}, không phải HEAD ($head_commit)"
else
  log_phase_ok "dùng bản $CONFIG đã build: ${built_commit}"
fi

log_phase Kiểm "codesign --deep --strict"
if ! codesign --verify --deep --strict "$APP" 2>/dev/null; then
  log_phase_fail "Chữ ký của Dau.app không hợp lệ: không cài."
  log_hint "Xem chứng chỉ \"Apple Development\" trong Keychain Access (docs/internal/Troubleshooting.md)."
  exit 1
fi
log_phase_status "bộ gõ nằm trong Dau.app"
dau_check_input_method "$EMBEDDED_IM" "$CONFIG" --quiet || log_die "Bộ gõ nằm trong Dấu.app không đạt: không cài."
checks="chữ ký hợp lệ · universal (D1) · không mạng (N2)"
[[ "$CONFIG" == Release ]] && checks+=" · không get-task-allow"
log_phase_ok "$checks"

if [[ "$BUILD_ONLY" == 1 ]]; then
  log_receipt "Đã build, chưa cài" "ok|Dau.app $CONFIG, commit ${built_commit:-không rõ}" "info|${APP#$ROOT/}"
  log_facts "built: ${APP#$ROOT/} · ${built_commit:-không rõ} · $CONFIG" \
    "install_with: scripts/dev/install-app.sh${${CONFIG:#Release}:+ --debug} --no-build"
  log_done "Đã build Dấu.app"
  exit 0
fi

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Contents/Info.plist")
log_phase Cài "$DEST"

# Quit a running copy normally (never force quit) and remember to open it again, in the
# background (open -g): its window must not take the focus from the app the user, or a
# typing script, is in.
was_running=0
if pgrep -f "$DEST/Contents/MacOS/" >/dev/null 2>&1; then
  was_running=1
  log_phase_status "chờ Dấu.app đang chạy thoát"
  osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
  app_gone() { ! pgrep -f "$DEST/Contents/MacOS/" >/dev/null 2>&1; }
  wait_until 10 app_gone || true
  if pgrep -f "$DEST/Contents/MacOS/" >/dev/null 2>&1; then
    log_phase_fail "Dấu.app chưa thoát sau 10 giây: không cài."
    log_hint "Thoát app rồi chạy lại."
    exit 1
  fi
fi

# Copy first, swap after. The copy's name does not end in .app, so LaunchServices does not
# take it for an app while it is being written.
STAGED="${DEST:h}/.${DEST:t}.new-$$"
old_trashed=0
install_cleanup() {
  rm -rf "$STAGED"
  # Stopped between the Trash and the rename: /Applications has no Dấu.app now.
  if [[ "$old_trashed" == 1 && ! -e "$DEST" ]]; then
    log_error "Dừng giữa chừng: bản cũ đã vào Thùng rác, bản mới chưa vào $DEST."
    log_hint "Chạy lại script để cài, hoặc Put Back bản cũ từ Thùng rác."
  fi
}
trap install_cleanup EXIT
trap 'exit 130' INT TERM HUP
log_phase_status "chép bản mới cạnh $DEST"
if ! copy_out=$(ditto "$APP" "$STAGED" 2>&1); then
  log_phase_fail "Không chép được Dau.app vào ${DEST:h}: bản đã cài giữ nguyên."
  log_hint "${(@f)copy_out}"
  exit 1
fi
installed="bản mới đã đăng ký LaunchServices"
if [[ -e "$DEST" || -L "$DEST" ]]; then
  log_phase_status "chuyển bản cũ vào Thùng rác"
  # Set before the move: stopped while trash runs, install_cleanup still sees that
  # /Applications lost its copy (it only speaks when $DEST is gone).
  old_trashed=1
  if ! /usr/bin/trash -s "$DEST" >/dev/null 2>&1; then
    log_phase_fail "Không chuyển được $DEST vào Thùng rác: bản đã cài giữ nguyên."
    log_hint "Kéo $DEST vào Thùng rác bằng tay rồi chạy lại."
    exit 1
  fi
  installed="bản cũ → Thùng rác, $installed"
fi
log_phase_status "đặt bản mới vào $DEST, đăng ký với LaunchServices"
if ! mv "$STAGED" "$DEST"; then
  log_phase_fail "Không đổi tên $STAGED thành $DEST."
  exit 1   # install_cleanup says where the old copy is
fi
# Not fatal: the app is in place; only Spotlight and "Open With" may miss it for a while.
if ! "$LSREGISTER" -f "$DEST" >/dev/null 2>&1; then
  log_phase_warn "Dấu.app đã vào $DEST, nhưng lsregister lỗi: LaunchServices có thể chưa biết bản này."
else
  log_phase_ok "$installed"
fi

# The app replaces the input method, not the script (D37). The binary is run directly,
# not through `open`, so its line and exit status come back (ReconcileCommand).
RECONCILE=("$DEST/Contents/MacOS/Dau" --reconcile-input-method)
log_phase "Bộ gõ" "Dấu.app thay bộ gõ đã cài bằng bản nằm trong nó"
reconcile_status=0
reconcile_line="$("${RECONCILE[@]}" 2>&1)" || reconcile_status=$?
result=0
next=()
case "$reconcile_status" in
  0) log_phase_ok "bộ gõ đã cài đã là bản nằm trong Dấu.app vừa cài" ;;
  3) log_phase_ok "đã thay bộ gõ đã cài bằng bản nằm trong Dấu.app vừa cài" ;;
  4)
    log_phase_warn "Bộ gõ chưa cài trên tài khoản này: script không cài lần đầu và không bật gì (N4)."
    next+=("next|Mở Dấu trong /Applications rồi bấm \"Bật Dấu\"")
    ;;
  6)
    log_phase_fail "Bộ gõ đã cài có chữ ký sai hoặc khác Team ID: không thay (D37). Dấu.app đã vào /Applications."
    [[ -n "$reconcile_line" ]] && log_detail "$reconcile_line"
    log_hint "Mở Dấu trong /Applications rồi bấm \"Cài lại\"."
    result=1
    ;;
  *)
    retry="scripts/dev/install-app.sh --no-build"
    [[ "$CONFIG" == Debug ]] && retry+=" --debug"
    log_phase_fail "Dấu.app đã vào /Applications, còn bộ gõ đã cài thì CHƯA đổi (lệnh thoát với mã $reconcile_status)."
    [[ -n "$reconcile_line" ]] && log_detail "$reconcile_line"
    log_hint "Chạy lại riêng bước này: ${RECONCILE[*]}" \
      "Hoặc cài lại từ bản đã build: $retry"
    result=1
    ;;
esac

if [[ "$was_running" == 1 ]]; then
  open -g "$DEST"
  next+=("info|Dấu.app đã mở lại ở nền, như trước lần cài")
fi

installed_version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$DEST/Contents/Info.plist" 2>/dev/null || true)
summary=("${(@f)$("$ROOT/scripts/dev/dau-version.sh" --summary 2>/dev/null)}")
summary=(${summary:#})
# "todo|WHY|COMMAND" lines are steps, not findings: they go to the to-do list.
summary_todo=(${${(M)summary:#todo\|*}#todo|})
summary=(${summary:#todo\|*})
title="Đã cài"
(( result )) && title="Đã cài Dấu.app, bộ gõ chưa đổi"
log_receipt "$title" "ok|Dấu ${installed_version:-?} · ${built_commit:-?} · $CONFIG trong /Applications" \
  "${summary[@]}" "${next[@]}"
# Something is off: the full table says which bundle, commit and signature (the live view
# points to it; plain output, read by scripts and assistants, gets it at once).
if (( result )) || [[ -n ${(M)summary:#warn\|*} ]]; then
  if (( DAU_LOG_LIVE )); then
    log_todo "Cần làm" $summary_todo "Bản nào đã cài, của commit nào, chữ ký nào|scripts/dev/dau-version.sh"
  elif (( ! DAU_LOG_AGENT )); then   # agent output: the facts below carry the fix
    log_step "Chi tiết: scripts/dev/dau-version.sh"
    "$ROOT/scripts/dev/dau-version.sh" || true
  fi
fi
# Agent output: before, after, what changed and how to put the earlier install back.
after_im=$(installed_as "$IM_INSTALLED")
restore="không cần: bản trước và bản sau là một"
if [[ -z $before_im ]]; then
  restore="trước lần chạy chưa cài bộ gõ: gỡ bằng nút \"Gỡ cài đặt\" trong Dấu nếu cần"
elif [[ $before_im != $after_im ]]; then
  before_cfg=${before_im##* · }
  in_build=$(installed_as "$DERIVED/Build/Products/$before_cfg/Dau.app")
  if [[ $in_build == $before_im ]]; then
    restore="scripts/dev/install-app.sh${${before_cfg:#Release}:+ --debug} --no-build   (bản $before_cfg trong build/ là bản trước)"
  else
    restore="bản trước ($before_im) không còn trong build/ (ở đó: ${in_build:-không có}): Put Back Dau.app cũ từ Thùng rác rồi mở nó một lần, hoặc dựng lại commit ${before_im%% *}"
  fi
fi
changed=("$DEST")
(( reconcile_status == 3 )) && changed+=("${IM_INSTALLED/#$HOME/~}")
log_facts "before: ${before_im:-chưa cài bộ gõ}" "after: ${after_im:-chưa cài bộ gõ}" \
  "changed: ${(j:, :)changed}" \
  ${${old_trashed:#0}:+"trash: Dau.app cũ (Put Back để lấy lại)"} \
  "restore: $restore" ${summary_todo/#/fix: } \
  ${${SKIP_BUILD:#1}:+"build_log: build/logs/xcodebuild-Dau-$CONFIG.log"}
if [[ "$result" != 0 ]]; then
  log_die "$result" "Đã cài Dấu.app; bộ gõ chưa đổi (xem lỗi ở trên)."
fi
log_done "Đã cài Dấu.app"
