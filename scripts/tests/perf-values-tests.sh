#!/bin/zsh
# Offline test of scripts/selftest/load/perf-values.sh on a hand-made perf-report.sh output.
# Side effects: none
#
# Usage: scripts/tests/perf-values-tests.sh
#
# Cases: a count; a field of a p50/p99 row; a metric that is absent or only starts alike; a file
# that is not there; sums with and without missing values.
#
# Exit status: 0 every case passed; 1 at least one failed.
set -uo pipefail
ROOT=${0:A:h:h:h}
source $ROOT/scripts/lib/log.sh
source $ROOT/scripts/lib/test.sh
source $ROOT/scripts/selftest/load/perf-values.sh
[[ ${1:-} == (-h|--help) ]] && { log_usage $0; exit 0; }

WORK=$(mktemp -d)
trap 'rm -rf $WORK' EXIT
R=$WORK/report.txt
print -r -- "Chrome
  count_mismatch 3
  lag_us n=120 p50=410 p99=2300 max=9000" > $R

expect_eq "số đếm" "$(metric $R count_mismatch)" 3
expect_eq "p50 của một hàng" "$(metric $R lag_us p50)" 410
expect_eq "p99 của một hàng" "$(metric $R lag_us p99)" 2300
expect_eq "số đo không có" "$(metric $R count_resync)" -
expect_eq "tên chỉ trùng phần đầu" "$(metric $R count_mis)" -
expect_eq "không có file" "$(metric $WORK/none.txt lag_us p50)" -
expect_eq "tổng" "$(sum 1 2 3)" 6
expect_eq "tổng bỏ qua giá trị thiếu" "$(sum - 2 -)" 2
expect_eq "tổng khi mọi giá trị đều thiếu" "$(sum - -)" -

test_done
