#!/bin/zsh
# Offline test of the Xcode pin checks (scripts/lib/xcode-pin.sh) on a sample runner image list.
# Side effects: none
# What it covers: version order past a two-digit minor; a build the image has, lacks, or has only as
# another build of the same version; a version that is a prefix of another one.
# Usage: scripts/tests/xcode-pin-tests.sh
# Exit status: 0 every case passed; 1 at least one failed.

set -uo pipefail
source "${${(%):-%x}:A:h:h}/lib/log.sh"
source "${${(%):-%x}:A:h:h}/lib/test.sh"
source "${${(%):-%x}:A:h:h}/lib/xcode-pin.sh"

readme='### Xcode
| Version        | Build   | Path                                           | Symlinks                                                       |
| 27.4 (beta)    | 27E5194 | /Applications/Xcode_27.4_beta.app              | /Applications/Xcode_27.4.0.app<br>/Applications/Xcode_27.4.app |
| 27.3           | 27C47   | /Applications/Xcode_27.3_Release_Candidate.app | /Applications/Xcode_27.3.0.app<br>/Applications/Xcode_27.3.app |
| 27.2.1         | 27B60   | /Applications/Xcode_27.2.1.app                 |                                                                |'
on_runner() { print -r -- "$readme" | xcode_on_runner "$@"; }

log_step "So với bản ghim"
expect_eq "cùng bản" "$(xcode_against_pin 27.3 27.3)" same
expect_eq "mới hơn" "$(xcode_against_pin 27.4 27.3)" newer
expect_eq "mới hơn, số phụ hai chữ số" "$(xcode_against_pin 27.10 27.9)" newer
expect_eq "mới hơn, bản vá" "$(xcode_against_pin 27.3.1 27.3)" newer
expect_eq "cũ hơn" "$(xcode_against_pin 27.3 28.0)" older

log_step "Runner của GitHub"
expect_status "có đúng bản build" 0 on_runner 27.3 27C47
expect_status "chưa có phiên bản" 1 on_runner 27.5 27F10
expect_status "mới có bản beta cùng số" 1 on_runner 27.4 27E200
expect_status "số phiên bản là phần đầu của bản khác" 1 on_runner 27.2 27B60

test_done
