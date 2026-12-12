#!/bin/zsh
# Removes from WebStorm's settings what the typing self test (webstorm, webstormterm) left there,
# and only that, once the paths it used are gone.
# Side effects: builds, changes user settings
#
# Usage: scripts/selftest/typing/webstorm-cleanup.sh [--dry-run] [--settings DIR] [--tmp DIR]
#   --dry-run       list what would go, change nothing
#   --settings DIR  the IDE's settings folder (default: ~/Library/Application Support/JetBrains/
#                   <dataDirectoryName of the installed WebStorm.app>); a copy, to try it out
#   --tmp DIR       the temporary folder the runs used (default $TMPDIR)
#
# What goes: the run's temporary projects in options/trusted-paths.xml (Trusted Locations) and
# options/recentProjects.xml (Recent Projects), its files in options/externally-opened-files.xml
# and the workspace/<id>.xml files whose only project roots are those files. A path is the self
# test's when build/webstorm-selftest/ledger.tsv lists it (run.sh writes it before opening
# anything, so it outlives a run that was stopped) or when it has the self test's own name in the
# temporary folder; it goes only when it no longer exists. WebStormSettings.swift says how each
# file is changed. Every file is copied to build/webstorm-selftest/backup-<time>/ (same layout as
# the settings folder) before it is changed or removed: copy it back to undo. WebStorm writes these
# files from memory when it quits, so nothing is changed while it runs (status 3).
#
# Exit status: 0 done (or nothing to remove); 1 a file was left unchanged because it could not be
# changed safely (named in the output); 2 a bad call, no WebStorm.app or a tool that did not
# build; 3 WebStorm is running.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

DRY_RUN=0 SETTINGS="" TMP="${TMPDIR:-/tmp}"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --settings) SETTINGS="${2:?--settings cần thư mục}"; shift 2 ;;
    --tmp) TMP="${2:?--tmp cần thư mục}"; shift 2 ;;
    -h|--help) log_usage "$0"; exit 0 ;;
    *) log_die 2 "Tham số không hợp lệ: $1" ;;
  esac
done

STATE="$ROOT/build/webstorm-selftest"
LEDGER="$STATE/ledger.tsv"
TOOL="$(dau_swift_tool webstorm-settings "$HERE/WebStormSettings.swift")" || exit 2

if [[ -z "$SETTINGS" ]]; then
  app=""
  for d in "$HOME/Applications/WebStorm.app" /Applications/WebStorm.app; do
    [[ -x "$d/Contents/MacOS/webstorm" ]] && { app="$d"; break; }
  done
  [[ -n "$app" ]] || log_die 2 "Không thấy WebStorm.app trong ~/Applications hay /Applications"
  name="$(plutil -extract dataDirectoryName raw -o - "$app/Contents/Resources/product-info.json" 2>/dev/null)"
  [[ -n "$name" ]] || log_die 2 "Không đọc được dataDirectoryName trong product-info.json của $app"
  SETTINGS="$HOME/Library/Application Support/JetBrains/$name"
  # Only the real settings folder is written by a running IDE; a copy given with --settings is not.
  if [[ "$(osascript -e 'tell application "System Events" to count (processes whose bundle identifier is "com.jetbrains.WebStorm")' 2>/dev/null)" == [1-9]* ]]; then
    log_error "WebStorm đang chạy: nó ghi lại cài đặt từ bộ nhớ khi thoát, nên script không sửa gì."
    log_hint "Thoát WebStorm (không Force Quit) rồi chạy lại: scripts/selftest/typing/webstorm-cleanup.sh"
    log_facts "settings: $SETTINGS" "exit: 3"
    exit 3
  fi
fi
[[ -d "$SETTINGS/options" ]] || log_die 2 "Không có thư mục options trong $SETTINGS"

BACKUP="$STATE/backup-$(date +%Y%m%d-%H%M%S)"
args=(prune --settings "$SETTINGS" --tmp "$TMP" --ledger "$LEDGER" --backup "$BACKUP")
(( DRY_RUN )) && args+=(--dry-run)
log_step "Dọn cài đặt WebStorm của self-test${${DRY_RUN:#0}:+ (chỉ liệt kê)}"
out="$("$TOOL" "${args[@]}")"; rc=$?
(( rc == 2 )) && log_die 2 "webstorm-settings không chạy được"
removed=0 skipped=0
for line in ${(f)out}; do
  parts=("${(@s:	:)line}")
  case "${parts[1]}" in
    removed) (( removed++ )); log_detail "${${DRY_RUN:#0}:+sẽ }gỡ ${parts[2]}: ${parts[3]}" ;;
    skipped) (( skipped++ )); log_warn "Không sửa ${parts[2]}: ${parts[3]}" ;;
  esac
done
if (( removed == 0 && skipped == 0 )); then
  log_ok "Không có mục nào của self-test cần gỡ"
elif (( DRY_RUN )); then
  log_ok "$removed mục sẽ được gỡ (chưa sửa gì)"
elif (( removed )); then
  log_ok "Đã gỡ $removed mục; bản sao trước khi sửa: $BACKUP"
fi
log_facts "settings: $SETTINGS" "removed: $removed" "skipped: $skipped" \
  "backup: $( (( DRY_RUN || removed == 0 )) && print không có || print -r -- "$BACKUP")" "exit: $(( skipped ? 1 : 0 ))"
log_done
exit $(( skipped ? 1 : 0 ))
