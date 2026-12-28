#!/bin/zsh
# Offline test of what scripts/lib/swift-testing.sh does when a script loads it.
# Side effects: none (a folder in $TMPDIR, deleted when it ends)
#
# Usage: scripts/tests/swift-testing-tests.sh
#
# Cases: two tests at the same time, or as many as the caller says; of the compiler's folders in
# $TMPDIR only an old one goes, one that holds the empty file or nothing; a script that stops inside
# a function says so in its last line and leaves no file (scripts/lib/log.sh).
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
mkdir $WORK/temp
sample() { print -r -- "source $ROOT/scripts/lib/log.sh; source $ROOT/scripts/lib/swift-testing.sh; $2" > $WORK/$1.sh; }
run() { env -u SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH TMPDIR=$WORK/temp/ "$@"; }

sample width 'print -r -- $SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH'
expect_eq "hai test cùng lúc" "$(run zsh $WORK/width.sh)" 2
expect_eq "số của người gọi giữ nguyên" \
  "$(run env SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=5 zsh $WORK/width.sh)" 5

sample stop 'stop() { log_die 2 "dừng"; }; stop'
expect_eq "script dừng trong một hàm: dòng cuối nói mã thoát, không file nào còn lại" \
  "$(run env DAU_OUTPUT=agent zsh $WORK/stop.sh 2>/dev/null | tail -1)$(ls -A $WORK/temp)" "==> fail · dừng, mã thoát 2"

for name in old new used; do
  mkdir $WORK/temp/TemporaryDirectory.$name
  : > $WORK/temp/TemporaryDirectory.$name/.keep-directory
done
: > $WORK/temp/TemporaryDirectory.used/main.o
mkdir $WORK/temp/TemporaryDirectory.{emptied,starting}
touch -t $(date -v-15M '+%Y%m%d%H%M') $WORK/temp/TemporaryDirectory.{old,used,emptied}
run zsh $WORK/width.sh > /dev/null
expect_eq "thư mục cũ mà trình biên dịch để lại thì mất, kể cả khi macOS đã xoá file trong đó; thư mục mới hay còn file khác thì không" \
  "$(cd $WORK/temp && print -r -- *(D) */*(D))" \
  "TemporaryDirectory.new TemporaryDirectory.starting TemporaryDirectory.used TemporaryDirectory.new/.keep-directory TemporaryDirectory.used/.keep-directory TemporaryDirectory.used/main.o"

test_done
