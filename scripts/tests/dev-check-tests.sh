#!/bin/zsh
# Offline test of scripts/dev/check.sh on a repository made by hand: which steps a change gets, what
# they leave of the Mac and say while they run, and when a commit counts as checked.
# Side effects: none
#
# Usage: scripts/tests/dev-check-tests.sh
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'cd /; rm -rf $WORK' EXIT
export DAU_CHECK_ROOT=$WORK/repo DAU_OUTPUT=plain
git init -q -b main $WORK/repo
cd $WORK/repo
git config user.name t; git config user.email t@t; git config core.hooksPath /dev/null
CORE=Packages/DauInputMethodCore
put() { mkdir -p ${1:h}; print -r -- "$2" > $1; }   # file text
for f in Packages/DauEngine/Sources/Word.swift $CORE/Sources/Key.swift Apps/Dau/Sources/App.swift docs/A.md scripts/perf/report.sh \
  Packages/DauEngine/CLAUDE.md Apps/Dau/CLAUDE.md scripts/README.md; do put $f one; done
put scripts/check-format/check.sh 'exit 0'
put scripts/check-comments/check.sh 'exit 0'
put scripts/tests/perf-report-tests.sh 'exit 0 # report.sh'
put scripts/tests/other-tests.sh 'exit 0'
put scripts/tests/script-conventions-tests.sh 'exit 0'
chmod +x scripts/*/*.sh
print -r -- build/ > .gitignore
git add -A; git commit -qm "docs: start"

# The titles of the steps a change of one file gets, joined by commas.
steps_of() { # file
  put $1 two
  $ROOT/scripts/dev/check.sh --dry-run 2>/dev/null | sed -n 's/^    \([^:]*\): .*/\1/p' | paste -sd, -
  git checkout -q -- $1
}
expect_eq "tài liệu: không bước nào" "$(steps_of docs/A.md)" ""
expect_eq "engine: cả bốn gói, danh mục mutant, gõ thử" "$(steps_of Packages/DauEngine/Sources/Word.swift | sed 's/với [0-9a-f]*/với X/')" \
  "format,comment,test DauEngine,test DauShared,test DauInputMethodCore,test Dau,danh mục mutant,gõ thử so với X"
expect_eq "bộ gõ: chỉ gói của nó" "$(steps_of $CORE/Sources/Key.swift | sed 's/với [0-9a-f]*/với X/')" \
  "format,comment,test DauInputMethodCore,danh mục mutant,gõ thử so với X"
put scripts/selftest/typing/correction-sentences.tsv one; git add -A; git commit -qm "test: sentences"
expect_eq "câu gõ thử: test của bộ gõ đọc chúng" "$(steps_of scripts/selftest/typing/correction-sentences.tsv)" \
  "test DauInputMethodCore,script-conventions-tests"
expect_eq "app chủ: test và bản build" "$(steps_of Apps/Dau/Sources/App.swift)" "format,comment,test Dau,xcodegen,Xcode Debug"
expect_eq "script: test nêu tên nó và test quy ước" "$(steps_of scripts/perf/report.sh)" "comment,zsh -n,perf-report-tests,script-conventions-tests"

expect_eq "file .md trong gói engine: không bước nào" "$(steps_of Packages/DauEngine/CLAUDE.md)" ""
expect_eq "file .md trong app chủ: không bước nào" "$(steps_of Apps/Dau/CLAUDE.md)" ""
expect_eq "file .md trong scripts: vẫn chạy test quy ước" "$(steps_of scripts/README.md)" script-conventions-tests
put Packages/DauEngine/CLAUDE.md two
expect_eq "file .md đi cùng mã: vẫn đủ test của mã" "$(steps_of $CORE/Sources/Key.swift | sed 's/với [0-9a-f]*/với X/')" \
  "format,comment,test DauInputMethodCore,danh mục mutant,gõ thử so với X"
git checkout -q -- Packages

mkdir -p scripts/check-mutants; print -r -- $'old-bug\tA' > scripts/check-mutants/core.tsv
git add -A; git commit -qm "test: one mutant"; print -r -- $'new-bug\tB' >> scripts/check-mutants/core.tsv
expect_eq "danh mục thêm bản: chỉ chạy bản mới" \
  "$($ROOT/scripts/dev/check.sh --dry-run 2>/dev/null | sed -n 's/.*--only //p')" new-bug
git checkout -q -- scripts
print -r -- key-bug$'\t'$CORE/Sources/Key.swift >> scripts/check-mutants/core.tsv; git commit -qam "test: a mutant of Key.swift"
put $CORE/Sources/Key.swift two
expect_eq "sửa mã: lỗi cũ của file đó để dành cho --all" \
  "$($ROOT/scripts/dev/check.sh --dry-run 2>/dev/null | sed -n 's/.*--only //p')" ""
git checkout -q -- $CORE
put scripts/tests/perf-report-tests.sh 'cat # report.sh'
expect_status "bước đọc bàn phím không treo" 0 $ROOT/scripts/dev/check.sh
git checkout -q -- scripts

put $CORE/Sources/New.swift one
expect_eq "file chưa theo dõi cũng tính" "$($ROOT/scripts/dev/check.sh --dry-run 2>/dev/null | grep -c 'test DauInputMethodCore')" 1
rm $CORE/Sources/New.swift

commands_of() { # file: the commands of the steps a change of it gets
  put $1 two
  $ROOT/scripts/dev/check.sh --dry-run 2>/dev/null
  git checkout -q -- $1
}
expect_eq "mọi swift test biên dịch tối đa hai việc" \
  "$(commands_of Packages/DauEngine/Sources/Word.swift | grep 'swift test' | grep -vc -- '--jobs 2 ')" 0
expect_eq "xcodebuild chạy tối đa hai việc" "$(commands_of Apps/Dau/Sources/App.swift | grep -c 'xcodebuild build .*-jobs 2 ')" 1
put scripts/tests/perf-report-tests.sh 'ps -o nice= -p $$ > build/nice # report.sh'
$ROOT/scripts/dev/check.sh >/dev/null 2>&1
expect_eq "bước chạy ở mức ưu tiên thấp hơn script gọi nó" "$(( $(<build/nice) > $(ps -o nice= -p $$) ))" 1
put scripts/tests/perf-report-tests.sh 'echo "    2/7 mutant"; echo "    3/7 mutant, còn khoảng 4 phút"; echo khác; sleep 2.5 # report.sh'
expect_eq "bước dài nói đã chạy bao lâu và tới đâu" \
  "$(DAU_PROGRESS_SECONDS=1 $ROOT/scripts/dev/check.sh 2>/dev/null | grep -m1 ': đã ' | sed 's/đã [0-9]* giây/đã N giây/')" \
  "    perf-report-tests: đã N giây · 3/7 mutant, còn khoảng 4 phút"
expect_eq "bước ngắn không nói gì thêm" "$($ROOT/scripts/dev/check.sh 2>/dev/null | grep -c ': đã ')" 0
git checkout -q -- scripts

put scripts/tests/perf-report-tests.sh 'exit 1 # report.sh'
expect_status "một bước hỏng thì thoát 1" 1 $ROOT/scripts/dev/check.sh
git checkout -q -- scripts
put scripts/perf/report.sh 'print two'
expect_status "mọi bước đạt thì thoát 0" 0 $ROOT/scripts/dev/check.sh
git checkout -q -- scripts

# What --all records, written by hand: one line per part, the hash of the files it reads.
expect_status "chưa chạy đủ thì --passed thoát 1" 1 $ROOT/scripts/dev/check.sh --passed
root=$DAU_CHECK_ROOT
eval "$(sed -n '/^parts=/,/^key_of()/p' $ROOT/scripts/dev/check.sh)"
commit=$(git rev-parse HEAD); mkdir -p build/checks
for p in $parts; do key_of $p; done > build/checks/passed
expect_status "mọi phần đã đạt thì --passed thoát 0" 0 $ROOT/scripts/dev/check.sh --passed
put docs/A.md two; git commit -qam "docs: more"
expect_status "commit chỉ sửa tài liệu không đòi chạy lại" 0 $ROOT/scripts/dev/check.sh --passed
put scripts/perf/report.sh two; git commit -qam "chore: script"
expect_eq "commit sửa script chỉ đòi phần đọc script" \
  "$($ROOT/scripts/dev/check.sh --passed 2>&1 | grep -o 'static.*')" "static, scripts"
expect_eq "--all bỏ qua phần đã đạt" "$($ROOT/scripts/dev/check.sh --all --dry-run 2>/dev/null | grep -c 'bỏ qua')" 3
git worktree add -q $WORK/tree 2>/dev/null
expect_eq "worktree khác thấy phần đã đạt ở bản chính" \
  "$(DAU_CHECK_ROOT=$WORK/tree $ROOT/scripts/dev/check.sh --all --dry-run 2>/dev/null | grep -c 'bỏ qua')" 3
# Passes the part "scripts" there; "static" fails, as this repository has no String Catalog check.
report=$(DAU_CHECK_ROOT=$WORK/tree $ROOT/scripts/dev/check.sh --all 2>&1)
expect_eq "--all nói mỗi phần một dòng, không kể tên bước đạt" \
  "$(print -r -- $report | grep '^✓' | sed 's/ · [0-9]* giây//')" "✓ Test của các script · 3 bước"
expect_eq "--all nêu tên bước hỏng và phần của nó" \
  "$(print -r -- $report | grep '^✗' | sed 's/ · [0-9]* giây//' | paste -sd, -)" \
  "✗ String Catalog,✗ Dạng mã, comment và chữ giao diện · hỏng 1/3 bước"
git worktree remove --force $WORK/tree
expect_eq "phần đạt trong worktree vẫn tính sau khi xoá worktree" \
  "$($ROOT/scripts/dev/check.sh --passed 2>&1 | grep -o 'static.*')" static

# A push brings nothing new to a part that is the same on origin/main.
rm build/checks/passed
git update-ref refs/remotes/origin/main HEAD~1
expect_eq "chưa đạt phần nào: chỉ đòi phần khác origin/main" \
  "$($ROOT/scripts/dev/check.sh --passed 2>&1 | grep -o 'static.*')" "static, scripts"
expect_eq "--all bỏ qua phần giống hệt origin/main" \
  "$($ROOT/scripts/dev/check.sh --all --dry-run 2>/dev/null | grep -c 'giống hệt origin/main')" 3
$ROOT/scripts/dev/check.sh --all >/dev/null 2>&1
expect_eq "phần bỏ qua vì giống origin/main không ghi là đã đạt" "$(cut -d' ' -f1 build/checks/passed | paste -sd, -)" scripts
git update-ref refs/remotes/origin/main HEAD
expect_status "commit đã ở origin/main: --passed thoát 0" 0 $ROOT/scripts/dev/check.sh --passed
expect_eq "commit đã ở origin/main: --all nói không phải chạy gì" \
  "$($ROOT/scripts/dev/check.sh --all 2>/dev/null | grep -c '^==> Không bước nào phải chạy')" 1
git update-ref -d refs/remotes/origin/main

expect_status "--all không đi cùng --ref" 2 $ROOT/scripts/dev/check.sh --all --ref HEAD~1
expect_status "commit không có là gọi sai" 2 $ROOT/scripts/dev/check.sh --passed --ref nowhere
test_done
