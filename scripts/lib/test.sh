#!/bin/zsh
# Cases of the offline tests in scripts/tests/ (sourced, not run): one line per case, a count and
# the closing line of scripts/README.md, "Đầu ra". Needs scripts/lib/log.sh sourced first.
# Side effects: none
#
#   expect_eq NAME ACTUAL WANTED      passes when the two strings are equal
#   expect_status NAME WANTED CMD...  runs CMD; passes when it exits with WANTED. Its output is
#                                     shown only when the case fails
#   expect_same_file NAME A B         passes when files A and B hold the same bytes
#   test_done                         prints the count, then exits 0 when every case passed, 1
#                                     otherwise
#
# A test that cannot run its cases (a tool that did not build) exits 2 itself.

typeset -gi _test_cases=0 _test_failures=0

_test_pass() { (( _test_cases++ )); log_ok "$1"; }
_test_fail() { # text [detail line...]
  (( _test_cases++, _test_failures++ ))
  log_error "$1"
  shift
  (( $# == 0 )) || log_hint "$@"
}

expect_eq() { # name actual wanted
  if [[ "$2" == "$3" ]]; then _test_pass "$1"; else _test_fail "$1: được «$2», cần «$3»"; fi
}

expect_status() { # name wanted command...
  local name=$1 out; local -i want=$2; shift 2
  out=$("$@" 2>&1)
  local -i got=$?
  if (( got == want )); then
    _test_pass "$name"
  else
    _test_fail "$name: mã thoát $got, cần $want" ${(f)out}
  fi
}

expect_same_file() { # name a b
  if cmp -s "$2" "$3"; then _test_pass "$1"; else _test_fail "$1: $2 và $3 khác nhau"; fi
}

test_done() {
  log_facts "cases: $_test_cases" "failures: $_test_failures"
  if (( _test_failures )); then
    log_done "$_test_failures/$_test_cases ca không đạt"
    exit 1
  fi
  log_done "$_test_cases ca đạt"
  exit 0
}
