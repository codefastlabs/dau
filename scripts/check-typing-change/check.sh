#!/bin/zsh
# Types the same key sequences through two versions of the input method and says what changed.
# Side effects: builds
#
# Usage: scripts/check-typing-change/check.sh [--ref REF] [--keys KEYS]... [-h|--help]
#
# "After" is the working tree, "before" the commit --ref names. Both type the sequences of
# TypingChangeTests.swift (DauInputMethodCore) into a field that answers at once, at the default
# settings, with D20 off and, fewer of them, in VNI, each also in AppKit's own text view. It says
# nothing about how an app answers: that needs a real app (docs/internal/RealRuns.md, "Tính offline
# trước").
#   --ref REF    the version to compare with (default HEAD, so the uncommitted change is checked)
#   --keys KEYS  type this sequence instead of the lists, and print both texts; give it again for
#                more. ⌫ and ← are keys, ⏎ a Return, ↩ a Return the app runs itself without the input
#                method seeing it. ◂, ▣ and ↶ are the mouse in an app that does not tell of it: the
#                caret one letter back, the word before it selected, the last change undone, and ◎ a
#                click where the caret is. At ✎ macOS
#                corrects the word before the last character, if it was seen to correct it; from ⊘
#                on the field gives no text. ▭ at the start makes the field AppKit's own text view, and so does
#                ␡, a ⌫ the app spends on a suggestion of its own, as Spotlight does. ▱ at the start
#                makes it a page of WebKit
#   -h, --help   print this text
#
# Copies, builds and results are in build/typing-change; the text of a commit is typed once and kept.
# Exit status: 0 no sequence got worse; 1 a right text became wrong, or a wrong one has more wrong words
# now; 2 a bad call, or a version does not build with these tests.
set -uo pipefail
root=${0:A:h:h:h}
source $root/scripts/lib/log.sh
source $root/scripts/lib/args.sh
source $root/scripts/lib/swift-testing.sh

ref=HEAD keys=()
while (( $# )); do
  case $1 in
    --ref)     arg_value "$@"; ref=$2; shift 2 ;;
    --keys)    arg_value "$@"; keys+=("$2"); shift 2 ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
commit=$(git -C $root rev-parse --verify --quiet "$ref^{commit}") || arg_missing "--ref: không có commit «$ref»"

work=$root/build/typing-change
tests=Packages/DauInputMethodCore/Tests/DauInputMethodCoreTests
list=$root/$tests/TypingChangeTests.swift
mkdir -p $work
stage=$(mktemp -d); trap 'rm -rf $stage' EXIT
keyfile=''
if (( $#keys )); then keyfile=$stage/keys; print -rl -- $keys > $keyfile; fi

# Keeps of the package's tests only the field and the sequences, both of the working tree, so any
# commit builds, and fast.
# Unchanged files keep their date, and so their build.
mirror() { # before|after, $stage/<it>/Packages filled
  local from=$stage/$1 f
  for f in $from/$tests/*(N); do rm -rf $f; done
  cp $list $root/$tests/FakeDocument.swift $from/$tests/
  rsync -rc --delete --exclude .build $from/Packages/ $work/$1/Packages/
}

type_keys() { # before|after: writes $work/<it>.tsv
  local out=$work/$1.tsv
  local vars=(DAU_TYPING_OUT=$out)
  [[ -z $keyfile ]] || vars+=(DAU_TYPING_KEYS=$keyfile)
  rm -f $out
  env $vars nice swift test -Xswiftc -O --jobs 2 \
    --package-path $work/$1/Packages/DauInputMethodCore --filter TypingChangeTests/write \
    > $work/$1.log 2>&1
  [[ -s $out ]]
}

mkdir -p $stage/{before,after} $work/{before,after}/Packages
log_step "So bộ gõ của ${commit[1,8]} với cây làm việc"
rsync -a --exclude .build $root/Packages $stage/after/ && mirror after || log_die 2 "Không chép được Packages/"
stamp="$(git -C $root rev-parse ${commit}:Packages) $(cat $list $root/$tests/FakeDocument.swift | cksum)"
type_keys after & after_pid=$!
if [[ -z $keyfile && -s $work/before.kept && $(<$work/before.stamp) == $stamp ]]; then
  cp $work/before.kept $work/before.tsv; before_rc=0
else
  git -C $root archive $commit Packages | tar -x -C $stage/before && mirror before || log_die 2 "Không lấy được Packages/ của $ref"
  type_keys before; before_rc=$?
  if [[ -z $keyfile ]] && (( before_rc == 0 )); then cp $work/before.tsv $work/before.kept; print -r -- $stamp > $work/before.stamp; fi
fi
wait $after_pid || log_die 2 "Cây làm việc không gõ được: $work/after.log"
(( before_rc == 0 )) || log_die 2 "$ref không gõ được với các test này: $work/before.log"
[[ $(wc -l < $work/before.tsv) == $(wc -l < $work/after.tsv) ]] || log_die 2 "Hai bản không gõ cùng số chuỗi phím"

if (( $#keys )); then
  paste $work/before.tsv $work/after.tsv | awk -F'\t' '{
    printf "    %s · %s\n      trước: %s (%d lời gọi)\n      sau:   %s (%d lời gọi)%s\n", $2, $1, $4, $5, $9, $10, ($4 == $9 ? "" : "   ← khác") }'
  log_done "${#keys} chuỗi phím, mỗi chuỗi ở hai cài đặt"
  exit 0
fi

# Columns of each side: settings, keys, the right texts with "¦" between them or "-", text, calls.
rm -f $work/{broken,worse,fixed,wrong,changed}.tsv  # a run writes only the lists that have a line
paste $work/before.tsv $work/after.tsv | awk -F'\t' -v dir=$work '
  # How many words of text are not those of the right text; where a word was lost or split, how many
  # there are from the first wrong one to the last.
  function wrong_words(text, right,    a, b, m, n, i, wrong, start, end) {
    m = split(text, a, / |⏎/); n = split(right, b, / |⏎/)
    if (m == n) {
      for (i = 1; i <= n; i++) wrong += a[i] != b[i]
      return wrong + (text != right && !wrong)
    }
    while (start < m && start < n && a[start + 1] == b[start + 1]) start++
    while (end < m - start && end < n - start && a[m - end] == b[n - end]) end++
    return (m > n ? m : n) - start - end
  }
  # The fewest, over the texts that are right; 0 for one of them.
  function mistakes(text, rights,    list, n, i, wrong, least) {
    n = split(rights, list, "¦")
    for (i = 1; i <= n; i++) {
      wrong = wrong_words(text, list[i])
      if (i == 1 || wrong < least) least = wrong
    }
    return least
  }
  $2 != $7 { bad = 1 }
  { kind = ""
    # Some expected texts are typed too, as those of a sequence told of the mouse: one that differs
    # between the versions is a change to look at, not a measure.
    if ($3 != $8) kind = "changed"
    else if ($8 == "-") { if ($4 != $9) kind = "changed" }
    else {
      was = mistakes($4, $8); is = $4 == $9 ? was : mistakes($9, $8)
      if (is) kind = !was ? "broken" : is > was ? "worse" : "wrong"
      else if (was) kind = "fixed"
    }
    if (kind != "") { n[kind]++; print $2 "\t" $1 "\t" $4 "\t" $9 "\t" $8 > (dir "/" kind ".tsv") }
    before += $5; after += $10 }
  END { print n["broken"] + 0, n["worse"] + 0, n["fixed"] + 0, n["wrong"] + 0, n["changed"] + 0, before, after, NR, bad + 0 }' \
  | read -r broken worse fixed wrong changed calls_before calls_after total bad
(( bad )) && log_die 2 "Hai bản không gõ cùng các chuỗi phím"

show() { # kind count title: the shortest examples
  (( $2 )) || return 0
  log_detail "$3: $2"
  awk -F'\t' '{ print length($1) "\t" $0 }' $work/$1.tsv | sort -n | cut -f2- | awk -F'\t' '!seen[$1]++' | sed -n 1,6p \
    | awk -F'\t' '{ printf "      %s · %s → %s%s\n", $1, $3, $4, ($5 == "-" ? "" : " (đúng: " $5 ")") }'
}
show broken $broken "Đúng thành sai"
show worse $worse "Vốn sai, nay sai thêm từ"
show wrong $wrong "Trước và sau đều sai"
show fixed $fixed "Sai thành đúng"
show changed $changed "Chữ đổi, cần xem ca nào đúng hơn"
log_facts "sequences: $total" "broken: $broken" "worse: $worse" "fixed: $fixed" "still_wrong: $wrong" "changed: $changed" \
  "calls: $calls_before → $calls_after" "results: $work"
if (( broken + worse )); then
  log_error "$broken chuỗi phím từ đúng thành sai, $worse chuỗi vốn sai nay sai thêm từ"
  log_done "Bản đang sửa gõ sai hơn $ref"; exit 1
fi
log_done "Không chuỗi phím nào gõ sai hơn $ref"
