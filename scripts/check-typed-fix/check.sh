#!/bin/zsh
# Checks that a fix of the input method reaches main only with the result of typing in a real app.
# Side effects: none
#
# Usage: scripts/check-typed-fix/check.sh --file FILE | --range A..B
#   --file FILE   the message of the commit being made, as git hands it to the commit-msg hook
#                 (.githooks/commit-msg); checked only while main is checked out, against the
#                 staged files
#   --range A..B  every commit of the range (.githooks/pre-push, for a push to main)
#   -h, --help    print this text
# Exactly one of --file and --range.
#
# A commit is checked when its subject is of type "fix" and it changes a Swift file under
# Apps/DauInputMethod/Sources/ or Packages/DauInputMethodCore/Sources/. It needs one line, in its
# own message or, with --range, in a later commit of the range that names it:
#   Typed: APP VERSION, 3 of 3 right      the app, and right runs of all runs ("3/3" too)
#   Typed: HASH APP VERSION, 9 of 9 right the same for an earlier commit (7 or more hex digits)
#   Typed: not needed, REASON             the fix does not depend on how an app answers
# docs/internal/RealRuns.md, "Nhánh thử", says which one to write.
# Exit status: 0 nothing to check or every fix has its line; 1 a fix has none; 2 a bad call.
# Output (Vietnamese, via scripts/lib/log.sh): one line per fix without a result, then the verdict.
set -uo pipefail
root=${0:A:h:h:h}
source "$root/scripts/lib/log.sh"
source "$root/scripts/lib/args.sh"

file='' range=''
while (( $# )); do
  case $1 in
    --file)     [[ -z $range ]] || arg_conflict --file --range; arg_value "$@"; file=$2; shift 2 ;;
    --range)    [[ -z $file ]] || arg_conflict --file --range; arg_value "$@"; range=$2; shift 2 ;;
    -h|--help)  arg_help ;;
    *)          arg_unknown "$1" ;;
  esac
done
[[ -n $file || -n $range ]] || arg_missing "cần --file FILE hoặc --range A..B"
[[ -z $range || $range == *..* ]] || arg_missing "--range cần A..B, nhận $range"
[[ -z $file || -r $file ]] || arg_missing "Không đọc được file commit message: $file"

# The repository of the caller: a hook runs in the one being committed to or pushed.
sources=(':(glob)Apps/DauInputMethod/Sources/**/*.swift' ':(glob)Packages/DauInputMethodCore/Sources/**/*.swift')

is_fix() { [[ $1 =~ '^fix(\([^)]+\))?!?: ' ]]; }   # subject

# Sets own=1 when the message has a result for its own commit, and named to the hashes it has one for.
read_results() { # message
  own=0 named=()
  local line text hash
  for line in "${(@f)1}"; do
    [[ $line == 'Typed: '* ]] || continue
    text=${line#Typed: } hash=''
    if [[ $text =~ '^([0-9a-f]{7,40}) +(.*)$' ]]; then hash=$match[1] text=$match[2]; fi
    [[ $text =~ '^not needed, *[^ ]' || $text =~ '[^ ].*[ ,][0-9]+( of |/)[0-9]+' ]] || continue
    if [[ -n $hash ]]; then named+=($hash); else own=1; fi
  done
}

typeset -a missing named
typeset -i own=0 checked=0
if [[ -n $file ]]; then
  if [[ "$(git symbolic-ref -q --short HEAD)" == main ]]; then
    message=$(git stripspace --strip-comments < $file)
    if is_fix "${message%%$'\n'*}" && [[ -n "$(git diff --cached --name-only -- $sources)" ]]; then
      checked=1
      read_results "$message"
      (( own )) || missing+=("${message%%$'\n'*}")
    fi
  fi
else
  commits=$(git rev-list $range 2>/dev/null) || log_die 2 "Không đọc được khoảng $range"
  typeset -a later   # hashes that a newer commit of the range has a result for
  for commit in ${(f)commits}; do   # newest first
    message=$(git log -1 --format=%B $commit)
    read_results "$message"
    if is_fix "${message%%$'\n'*}" && [[ -n "$(git diff-tree --root --no-commit-id --name-only -r $commit -- $sources)" ]]; then
      checked+=1
      for hash in $later; do [[ $commit != $hash* ]] || own=1; done
      (( own )) || missing+=("${commit[1,8]} ${message%%$'\n'*}")
    fi
    later+=($named)
  done
fi

for m in $missing; do log_error "Bản sửa bộ gõ chưa có kết quả gõ thật: $m"; done
log_facts "checked: $checked" "missing: $#missing"
if (( $#missing )); then
  log_hint "Gõ thật trên nhánh thử rồi thêm dòng «Typed: APP PHIÊN BẢN, 3 of 3 right» vào thân commit." \
    "Kết quả không phụ thuộc app: «Typed: not needed, LÝ DO». Cách viết: docs/internal/RealRuns.md, mục «Nhánh thử»."
  log_done "$#missing bản sửa chưa gõ thật"
  exit 1
fi
log_done "Mọi bản sửa bộ gõ đều có kết quả gõ thật ($checked bản sửa)"
exit 0
