#!/bin/zsh
# Checks webstorm-cleanup.sh on a made-up WebStorm settings folder: it removes the self test's
# expired entries and workspace files and keeps everything else, byte for byte.
# Side effects: builds
#
# Usage: scripts/selftest/typing/check-webstorm-cleanup.sh
#
# Cases: an expired temporary project in Trusted Locations, Recent Projects and lastOpenedProject;
# expired opened files with the self test's name and one listed only in the ledger; a run in
# progress (its file still exists) and the user's own projects and files, all kept; workspace files
# of the self test (removed) and of the user and of a mixed project (kept); --dry-run changing
# nothing; a file whose entry shares a line with another element, left unchanged; the backup copy
# giving back the original. Everything happens in a temporary folder, deleted at the end.
#
# Exit status: 0 every case passed; 1 a case failed; 2 the tool did not build.
set -uo pipefail
ROOT="${0:A:h:h:h:h}"
HERE="${0:A:h}"
source "$ROOT/scripts/lib/log.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
TMP="$T/tmp"                     # stands for $TMPDIR
S="$T/settings"
mkdir -p "$TMP/tmp.LIVErun1" "$S/options" "$S/workspace" "$T/state"
: > "$TMP/tmp.LIVErun1/dau-selftest-webstorm.txt"   # a run in progress
GONE_PROJECT="$TMP/dau-selftest-webstorm.txt"
LIVE_FILE="$TMP/tmp.LIVErun1/dau-selftest-webstorm.txt"
GONE_FILE="$TMP/tmp.GONErun1/dau-selftest-webstormterm.txt"
LEDGER_FILE="$TMP/elsewhere/typed.txt"               # the self test's only by the ledger
USER_FILE="$TMP/notes.txt"

cat > "$S/options/trusted-paths.xml" <<EOF
<application>
  <component name="Trusted.Paths">
    <option name="TRUSTED_PROJECT_PATHS">
      <map>
        <entry key="\$USER_HOME\$/Projects/mine" value="true" />
        <entry key="$GONE_PROJECT" value="true" />
      </map>
    </option>
  </component>
</application>
EOF
cat > "$S/options/recentProjects.xml" <<EOF
<application>
  <component name="RecentProjectsManager">
    <option name="additionalInfo">
      <map>
        <entry key="\$USER_HOME\$/Projects/mine">
          <value>
            <RecentProjectMetaInfo projectWorkspaceId="MINE">
              <option name="build" value="WS-1" />
            </RecentProjectMetaInfo>
          </value>
        </entry>
        <entry key="$GONE_PROJECT">
          <value>
            <RecentProjectMetaInfo projectWorkspaceId="GONE">
              <option name="build" value="WS-1" />
            </RecentProjectMetaInfo>
          </value>
        </entry>
      </map>
    </option>
    <option name="lastOpenedProject" value="$GONE_PROJECT" />
  </component>
</application>
EOF
cat > "$S/options/externally-opened-files.xml" <<EOF
<application>
  <component name="ExternallyOpenedFiles">
    <option name="EXTERNALLY_OPENED_FILE_PATHS">
      <list>
        <option value="$USER_FILE" />
        <option value="$GONE_FILE" />
        <option value="$LIVE_FILE" />
        <option value="$LEDGER_FILE" />
      </list>
    </option>
  </component>
</application>
EOF
workspace() { # name root-url...
  local name=$1; shift
  { print '<project>'; print '  <component name="ProjectRoots">'
    for u in "$@"; do print -r -- "    <project-root url=\"file://$u\" />"; done
    print '  </component>'; print '</project>'; } > "$S/workspace/$name.xml"
}
workspace GONE "$GONE_FILE"
workspace MINE "$USER_FILE"
workspace MIXED "$GONE_FILE" "$USER_FILE"
workspace LIVE "$LIVE_FILE"
print -r -- "file	$LEDGER_FILE" > "$T/state/ledger.tsv"
print -r -- "file	$LIVE_FILE" >> "$T/state/ledger.tsv"
cp -Rp "$S" "$T/original"

# webstorm-cleanup.sh keeps its ledger under build/; this check gives the tool a ledger of its own.
source "$ROOT/scripts/lib/swift-tool.sh"
TOOL="$(dau_swift_tool webstorm-settings "$HERE/WebStormSettings.swift")" || exit 2
prune() { "$TOOL" prune --settings "$S" --tmp "$TMP" --ledger "$T/state/ledger.tsv" --backup "$T/backup" "$@"; }

failures=0
check() { # description, command...
  local what="$1"; shift
  if "$@"; then log_ok "$what"; else log_error "$what"; (( failures++ )); fi
}
has() { grep -qF -- "$2" "$S/$1"; }
lacks() { ! grep -qF -- "$2" "$S/$1"; }

log_step "--dry-run"
prune --dry-run > "$T/dry.out"
check "--dry-run liệt kê 6 mục" grep -q $'^summary\tremoved 6\tskipped 0$' "$T/dry.out"
check "--dry-run không đổi file nào" diff -rq "$T/original" "$S"

log_step "Gỡ"
prune > "$T/run.out"; rc=$?
check "mã thoát 0, 6 mục" [ $rc -eq 0 -a "$(tail -1 "$T/run.out")" = $'summary\tremoved 6\tskipped 0' ]
check "Trusted Locations: còn dự án của người dùng" has options/trusted-paths.xml 'Projects/mine'
check "Trusted Locations: hết dự án tạm" lacks options/trusted-paths.xml "$GONE_PROJECT"
check "Recent Projects: còn dự án của người dùng" has options/recentProjects.xml 'projectWorkspaceId="MINE"'
check "Recent Projects: hết dự án tạm và lastOpenedProject trỏ tới nó" lacks options/recentProjects.xml "$GONE_PROJECT"
check "file đã mở: còn file của người dùng và của lượt đang chạy" \
  zsh -c "grep -qF -- '$USER_FILE' '$S/options/externally-opened-files.xml' && grep -qF -- '$LIVE_FILE' '$S/options/externally-opened-files.xml'"
check "file đã mở: hết file của self-test (theo tên và theo sổ)" \
  zsh -c "! grep -qF -- '$GONE_FILE' '$S/options/externally-opened-files.xml' && ! grep -qF -- '$LEDGER_FILE' '$S/options/externally-opened-files.xml'"
check "workspace: chỉ GONE đi, MINE, MIXED, LIVE còn" \
  [ "$(ls "$S/workspace" | tr '\n' ' ')" = "LIVE.xml MINE.xml MIXED.xml " ]
check "mọi file còn đọc được" xmllint --noout "$S"/options/*.xml
check "chỉ xoá dòng, không thêm hay sửa dòng nào" \
  zsh -c "! diff -r '$T/original/options' '$S/options' | grep -q '^>'"
check "sổ chỉ còn đường dẫn đang tồn tại" [ "$(<"$T/state/ledger.tsv")" = "file	$LIVE_FILE" ]
check "bản sao trước khi sửa giống bản gốc" \
  zsh -c "diff -q '$T/original/options/recentProjects.xml' '$T/backup/options/recentProjects.xml' && diff -q '$T/original/workspace/GONE.xml' '$T/backup/workspace/GONE.xml'"

log_step "Chạy lại"
prune > "$T/again.out"
check "lần hai không còn gì để gỡ" grep -q $'^summary\tremoved 0\tskipped 0$' "$T/again.out"

log_step "Phần tử chung dòng"
cp -p "$T/original/options/trusted-paths.xml" "$S/options/trusted-paths.xml"
sed -i '' "s|<entry key=\"$GONE_PROJECT\" value=\"true\" />|<entry key=\"$GONE_PROJECT\" value=\"true\" /><entry key=\"x\" value=\"true\" />|" "$S/options/trusted-paths.xml"
cp -p "$S/options/trusted-paths.xml" "$T/shared-line.xml"
prune > "$T/shared.out"; rc=$?
check "mã thoát 1, file được báo là không sửa" [ $rc -eq 1 ]
check "file giữ nguyên từng byte" cmp -s "$T/shared-line.xml" "$S/options/trusted-paths.xml"

log_facts "failures: $failures" "exit: $(( failures ? 1 : 0 ))"
(( failures )) && { log_done "Không đạt"; exit 1; }
log_done "Đạt"
exit 0
