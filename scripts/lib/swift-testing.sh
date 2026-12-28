#!/bin/zsh
# What a script that starts Swift again and again needs first (sourced, not run): how many tests run
# at the same time, and no heap of the compiler's empty folders.
# Side effects: none
#
# Swift Testing starts every test at once and leaves the number of threads to the system. The tests of
# DauInputMethodCore then wait for each other's locks on every core: 238 seconds of CPU for work that
# takes 6 with two at a time, and five times as long on the clock (measured on an M3 Max with
# `/usr/bin/time -p swift test --skip-build`, the same 555 tests passing). `--jobs` limits only the
# compiler, `--num-workers` only XCTest. A value set by the caller stays.
#
# The compiler leaves a folder with one empty file in $TMPDIR at every call and never removes it, 50 in
# a minute of check-mutants. After three days macOS deletes the file and leaves the folder. Finder
# reads the user's temporary folder again at each change there: with 35,000 of them in it, Finder took
# 8.7 seconds of CPU in 20 while the Mac was idle, and 0.4 in 24 without. $TMPDIR itself stays the
# user's: SwiftPM keeps there the lock that makes two builds of one package wait for each other.

export SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=${SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH:-2}

# Removes the folders of the compiler that hold the empty file or nothing and are ten minutes old, so
# that no compiler still uses them.
clear_swift_leftovers() {
  zmodload -F zsh/files b:zf_rm b:zf_rmdir   # no process of its own for each folder
  local left inside
  for left in ${${TMPDIR:-/tmp}%/}/TemporaryDirectory.*(N/mm+10); do
    inside=($left/*(ND:t))
    [[ "$inside" == (|.keep-directory) ]] && zf_rm -f $left/.keep-directory && zf_rmdir $left
  done
  return 0
}
clear_swift_leftovers
