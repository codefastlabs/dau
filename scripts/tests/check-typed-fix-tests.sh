#!/bin/zsh
# Offline test of scripts/check-typed-fix/check.sh on a repository made by hand.
# Side effects: none
#
# Usage: scripts/tests/check-typed-fix-tests.sh
#
# Cases: a fix of the input method is stopped without a "Typed:" line, on a commit to main and in
# a range; a count of right runs, a reason why none is needed or a later commit that names the fix
# lets it through; other types, other files and other branches are not checked; the two hooks stop
# the commit and the push.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'cd /; rm -rf $WORK' EXIT
CHECK=$ROOT/scripts/check-typed-fix/check.sh
CORE=Packages/DauInputMethodCore/Sources/DauInputMethodCore/CursorTracker.swift
IMK=Apps/DauInputMethod/Sources/DauInputController.swift
git init -q -b main $WORK/repo
cd $WORK/repo
git config user.name t; git config user.email t@t; git config core.hooksPath /dev/null
typeset -i n=0
change() { mkdir -p ${1:h}; print -r -- $((++n)) >> $1; git add $1; }   # file: one more line, staged
commit() { change $1; git commit -qm "$2"; }                            # file message
commit README.md "docs: start"

on_commit() { # name wanted file message: the check on a commit about to be made, then unstaged
  change $3
  print -r -- "$4" > $WORK/message
  expect_status "$1" $2 $CHECK --file $WORK/message
  git reset -q --hard
}
FIX="fix(input-method): keep the mark"
on_commit "main: bản sửa không có dòng Typed thì chặn" 1 $CORE "$FIX"
on_commit "main: lớp IMK cũng được kiểm" 1 $IMK "$FIX"
on_commit "main: có số lượt đúng thì cho qua" 0 $CORE "$FIX"$'\n\nTyped: Zed 1.33.0, 3 of 3 right'
on_commit "main: số lượt viết 3/3 cũng được" 0 $CORE "$FIX"$'\n\nTyped: Zed 1.33.0, 3/3'
on_commit "main: có lý do không cần gõ thì cho qua" 0 $CORE "$FIX"$'\n\nTyped: not needed, a crash on an empty word'
on_commit "main: «not needed» thiếu lý do thì chặn" 1 $CORE "$FIX"$'\n\nTyped: not needed'
on_commit "main: nói chưa gõ thì chặn" 1 $CORE "$FIX"$'\n\nTyped: not in the app yet'
on_commit "main: tên app không có số lượt thì chặn" 1 $CORE "$FIX"$'\n\nTyped: Zed 1.33.0'
on_commit "main: số lượt trong câu Evidence không thay được" 1 $CORE "$FIX"$'\n\nEvidence: model, 3 of 3 right'
on_commit "main: dòng Typed trong chú thích của git không tính" 1 $CORE "$FIX"$'\n\n# Typed: Zed 1.33.0, 3 of 3 right'
on_commit "main: commit không phải fix thì không kiểm" 0 $CORE "refactor(input-method): rename"
on_commit "main: bản sửa ở file khác thì không kiểm" 0 scripts/a.sh "$FIX"
on_commit "main: test của bộ gõ không phải mã bộ gõ" 0 Packages/DauInputMethodCore/Tests/T.swift "$FIX"
git switch -qc try/mark
on_commit "nhánh thử: chưa gõ vẫn commit được" 0 $CORE "$FIX"

base=$(git rev-parse HEAD)
range() { expect_status "$1" $2 $CHECK --range $base..HEAD; }   # name wanted
commit $CORE "$FIX"
fix=$(git rev-parse HEAD)
range "khoảng: bản sửa chưa gõ thì chặn" 1
commit README.md $'docs: record the runs\n\nTyped: Zed 1.33.0, 3 of 3 right'
range "khoảng: kết quả ở commit khác mà không nêu mã thì vẫn chặn" 1
commit README.md $'docs: record the runs\n\nTyped: '${fix[1,8]}$' Zed 1.33.0, 3 of 3 right'
range "khoảng: commit sau nêu mã bản sửa thì cho qua" 0
commit $IMK "$FIX again"
range "khoảng: bản sửa thứ hai chưa gõ thì chặn" 1
expect_status "khoảng không đọc được là gọi sai" 2 $CHECK --range nowhere..HEAD
expect_status "không có tham số là gọi sai" 2 $CHECK

# The hooks, from a copy of the scripts they call.
mkdir -p scripts && cp -R $ROOT/scripts/lib $ROOT/scripts/check-typed-fix $ROOT/scripts/check-commit-msg scripts/
cp -R $ROOT/.githooks .
mkdir -p scripts/dev && print -r -- 'exit ${UNCHECKED:-0}' > scripts/dev/check.sh && chmod +x scripts/dev/check.sh
print -r -- $'scripts/\n.githooks/' > .git/info/exclude
git init -q --bare $WORK/remote.git
git remote add origin $WORK/remote.git
git push -q origin ${base}:refs/heads/main && git fetch -q origin
git config core.hooksPath .githooks
rm .githooks/pre-commit
expect_status "hook pre-push chặn đẩy bản sửa chưa gõ lên main" 1 git push origin HEAD:main
expect_status "hook pre-push cho đẩy nhánh thử" 0 git push origin HEAD:try/mark
git reset -q --hard HEAD~1
expect_status "hook pre-push chặn khi máy này chưa kiểm đủ" 1 env UNCHECKED=1 git push origin HEAD:main
expect_status "hook pre-push cho đẩy khi mọi bản sửa đã gõ" 0 git push origin HEAD:main
git switch -q main
change $CORE
expect_status "hook commit-msg chặn commit thẳng lên main" 1 git commit -m "$FIX"
expect_status "hook commit-msg cho qua khi có kết quả" 0 git commit -m "$FIX" -m "Typed: Zed 1.33.0, 3 of 3 right"

test_done
