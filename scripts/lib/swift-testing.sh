#!/bin/zsh
# How many tests one `swift test` runs at the same time (sourced, not run).
# Side effects: none
#
# Swift Testing starts every test at once and leaves the number of threads to the system. The tests of
# DauInputMethodCore then wait for each other's locks on every core: 238 seconds of CPU for work that
# takes 6 with two at a time, and five times as long on the clock (measured on an M3 Max with
# `/usr/bin/time -p swift test --skip-build`, the same 555 tests passing). `--jobs` limits only the
# compiler, `--num-workers` only XCTest.
#
# A script that runs `swift test` sources this. A value set by the caller stays.

export SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=${SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH:-2}
