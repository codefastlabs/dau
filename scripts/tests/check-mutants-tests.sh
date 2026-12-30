#!/bin/zsh
# Offline test of scripts/check-mutants/check.sh: its data, its runs and its verdicts, no swift build.
# Side effects: none (build/check-mutants-test, deleted when it ends)
# What it covers: a row with the wrong column count, a duplicate id, a missing file, an `old` that
# occurs 0 or 2 times, `old` equal to `new` and a bad id each exit 2 and name file:line; --list on
# valid data exits 0 and lists ids, packages and fixes; \n, \t and \\ in old decode (a match on
# a multi-line text); --only filters --list and an unknown id exits 2; bad data runs no mutant.
# Runs, with a stand-in for `swift` that reads the mutated source and answers with the lines of the
# real one: killed, crashed, survived, build_error and timeout; a mutant the first run misses is
# tested again with every test; a name in heavy-tests.txt that is no test; two workers at once,
# each in its own copy; how far a run says it is; a red baseline; a run that is stopped leaves no process and a clean copy.
# Evidence: a caught mutant is not run again, and is again once the code, a package it depends on, the
# compiler, the suite that caught it or a test file that suite uses changes, the file that caught it
# first and the other tests only when that one misses it; --fresh and --recheck run it all the same; evidence of a catch the tests do not make is found out and dropped.
# The script runs against a fixture: --input is the directory of the TSV files and the
# environment variable DAU_MUTANTS_ROOT the root its file paths are relative to.
# Usage: scripts/tests/check-mutants-tests.sh
# Exit status: 0 every case passed; 1 at least one failed.

set -uo pipefail
source "${${(%):-%x}:A:h:h}/lib/log.sh"
source "${${(%):-%x}:A:h:h}/lib/test.sh"
DAU_ROOT=${${(%):-%x}:A:h:h:h}
check=$DAU_ROOT/scripts/check-mutants/check.sh
dir=$DAU_ROOT/build/check-mutants-test
trap 'command rm -rf "$dir"' EXIT
rm -rf "$dir"; mkdir -p "$dir"

src=Packages/Fixture/Sources/Fixture
mkdir -p $dir/root/$src
printf 'let a = 1\nlet limit = 2\n\tlet tabbed = 3\nlet path = "a\\\\b"\nlet limit2 = 2\n' > $dir/root/$src/Thing.swift

# run DATA_FILE_CONTENT...: one TSV file with the given lines (each argument a line; "\t" is a tab)
tsv() { # name lines...
  local name=$1; shift
  mkdir -p $dir/data-$name
  print -rl -- "$@" > $dir/data-$name/rows.tsv
  print -r -- $dir/data-$name
}
tab=$'\t'
run() { DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input "$@" 2>&1; }
row() { # id old new -> a valid row
  print -r -- "$1${tab}$src/Thing.swift${tab}$2${tab}$3${tab}abc1234${tab}Fixture mutant."
}

log_step "Dữ liệu sai"
d=$(tsv cols "# comment" "only${tab}three${tab}columns")
expect_status "sai số cột thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "sai số cột nêu file:dòng" "$(run $d --list | grep -c '^✗ rows.tsv:2: cần 6 cột')" 1

d=$(tsv dup "$(row same 'let a = 1' 'let a = 9')" "$(row same 'let a = 1' 'let a = 8')")
expect_status "id trùng thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "id trùng nêu file:dòng" "$(run $d --list | grep -c '^✗ rows.tsv:2: id «same» trùng')" 1

d=$(tsv nofile "missing${tab}$src/Nope.swift${tab}x${tab}y${tab}abc1234${tab}What.")
expect_status "file không tồn tại thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "file không tồn tại nêu file:dòng" "$(run $d --list | grep -c '^✗ rows.tsv:1: không có file')" 1

d=$(tsv zero "$(row zero 'let nothing = 0' 'let nothing = 1')")
expect_status "old xuất hiện 0 lần thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "old 0 lần nêu số lần" "$(run $d --list | grep -c '^✗ rows.tsv:1: old xuất hiện 0 lần')" 1

d=$(tsv twice "$(row twice 'let limit' 'let max')")
expect_status "old xuất hiện 2 lần thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "old 2 lần nêu số lần" "$(run $d --list | grep -c '^✗ rows.tsv:1: old xuất hiện 2 lần')" 1

d=$(tsv same "$(row same 'let a = 1' 'let a = 1')")
expect_status "old bằng new thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list

d=$(tsv badid "$(row Bad_Id 'let a = 1' 'let a = 2')")
expect_status "id không phải kebab-case thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list

d=$(tsv nonswift "other${tab}README.md${tab}x${tab}y${tab}abc1234${tab}What.")
expect_status "file ngoài Packages/*/Sources thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list

log_step "Dữ liệu đúng"
d=$(tsv ok "# comment" "" "$(row first 'let a = 1' 'let a = 2')" "$(row second 'limit2 = 2' 'limit2 = 3')")
expect_status "--list trên dữ liệu đúng thoát 0" 0 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
expect_eq "--list in id, gói và fix" "$(run $d --list | grep "^first${tab}")" "first${tab}Fixture${tab}abc1234"
expect_eq "--list in mọi mutant" "$(run $d --list | grep -c "${tab}Fixture${tab}")" 2
expect_eq "--only lọc --list" "$(run $d --list --only second | grep -c "${tab}Fixture${tab}")" 1
expect_status "--only với id lạ thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list --only nope

log_step "Giải mã"
d=$(tsv esc "$(row newline 'let a = 1\nlet limit = 2' 'let a = 1\nlet limit = 3')")
expect_status "\\n trong old khớp xuống dòng" 0 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
d=$(tsv esc2 "$(row tabbed '\tlet tabbed = 3' '\tlet tabbed = 4')")
expect_status "\\t trong old khớp tab" 0 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
d=$(tsv esc3 "$(row backslash 'a\\\\b' 'a\\\\c')")
expect_status "\\\\ trong old khớp một dấu gạch ngược" 0 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list
d=$(tsv esc4 "$(row literaln 'a\\\\n' 'a\\\\m')")
expect_status "\\\\n là dấu gạch ngược rồi chữ n, không phải xuống dòng" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list

log_step "Gọi sai"
expect_status "tham số lạ thoát 2" 2 env DAU_OUTPUT=plain $check --bogus
expect_status "--help thoát 0" 0 env DAU_OUTPUT=plain $check --help
expect_status "--timeout không phải số thoát 2" 2 env DAU_OUTPUT=plain $check --timeout abc
expect_eq "không mutant nào bị chạy khi dữ liệu sai" "$([[ -e $dir/root/build/mutants ]] && print có || print không)" "không"

# --- Runs ----------------------------------------------------------------------------------------
# The stand-in: what the source holds decides what the tests of the package say. "limit2 = 3" is
# seen only by the heavy test, "tabbed = 4" by none.
mkdir -p $dir/bin
export FAKE_LOG=$dir/calls
cat > $dir/bin/swift <<'EOF'
#!/bin/zsh
setopt extended_glob
zmodload zsh/datetime
path_of=${@[${@[(i)--package-path]}+1]:-}
[[ $1 == --version ]] || source_text="$(cat $path_of/Sources/Fixture/*.swift)"
if [[ $1 == --version ]]; then print "stand-in ${FAKE_COMPILER:-1}"; exit 0; fi
if [[ $2 == list ]]; then print -rl -- 'FixtureTests.Quick/quick()' 'FixtureTests.Slow/slow()'; exit 0; fi
start=$EPOCHREALTIME
if [[ " $* " == *' --filter '* && " $* " != *' --filter /QuickTests\.swift: '* ]]; then   # only QuickTests.swift catches
  print '◇ Test run started.'; print '✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.'; exit 0
fi
heavy=1; [[ " $* " == *' --skip ^FixtureTests\.Slow/slow\(\)(/|$) '* ]] && heavy=0
[[ $source_text != *'let limit = 9'* ]] || { print "error: cannot convert value"; exit 1; }
if [[ $source_text == *'a\\d'* ]]; then
  print '◇ Test quick() started.'; print "9  frame +error: Exited with unexpected signal code 5"; exit 1
fi
print "◇ Test run started."
if [[ $source_text == *'let limit = 8'* ]]; then
  # A test process that hangs, with the copy's path in its arguments.
  zsh -c 'sleep 60; :' $path_of/hang &
  wait
fi
[[ $source_text != *'let a = 2'* || -z ${FAKE_PAUSE:-} ]] || sleep $FAKE_PAUSE
print -r -- "$start $EPOCHREALTIME heavy=$heavy $path_of" >> $FAKE_LOG
if [[ $source_text == *'a\\c'* ]]; then print "error: Exited with unexpected signal code 5"; exit 1; fi
if [[ $source_text == *'let a = '[^1]* || ( $heavy == 1 && $source_text == *'limit2 = 3'* ) ]]; then
  print '✘ Test quick() recorded an issue at QuickTests.swift:3:9: Expectation failed: a == 1'
  print '✘ Test quick() failed after 0.001 seconds with 1 issue.'
  print '✘ Test run with 2 tests in 2 suites failed after 0.001 seconds with 1 issue.'
  exit 1
fi
print '✔ Test run with 2 tests in 2 suites passed after 0.001 seconds.'
EOF
chmod +x $dir/bin/swift
out=$dir/out
checking() { # data-directory argument...: a run with the stand-in; its text in $dir/run.txt
  : > $FAKE_LOG
  (( ${keep_evidence:-0} )) || rm -f $out/evidence.tsv
  PATH=$dir/bin:$PATH DAU_OUTPUT=agent DAU_MUTANTS_ROOT=$dir/root $check --out $out --input "$@" > $dir/run.txt 2>&1
}
verdicts() { sort $out/results.tsv | awk -F'\t' '{ printf "%s=%s/%s ", $1, $2, $5 }'; }
fact() { grep "^$1: " $dir/run.txt; }
left_running() { pgrep -f -- "$out/w[0-9]+/Packages/" | wc -l | tr -d ' '; }
heavy_test="Fixture${tab}FixtureTests.Slow/slow()"
killed_row="$(row plain 'let a = 1' 'let a = 2')"
crash_row="$(row trap 'a\\\\b' 'a\\\\c')"
torn_row="$(row torn 'a\\\\b' 'a\\\\d')"
heavy_row="$(row only-slow 'limit2 = 2' 'limit2 = 3')"
missed_row="$(row missed '\tlet tabbed = 3' '\tlet tabbed = 4')"
source_before="$(cat $dir/root/$src/Thing.swift)"

log_step "Chạy mutant"
d=$(tsv caught $killed_row $crash_row $heavy_row); print -r -- $heavy_test > $d/heavy-tests.txt
checking $d; expect_eq "mọi mutant bị bắt thoát 0" $? 0
expect_eq "bị bắt, sập và chỉ test nặng bắt được" "$(verdicts)" "only-slow=killed/all plain=killed/fast trap=crashed/fast "
expect_eq "tóm tắt nêu tên mutant làm sập" "$(fact crashed)" "crashed: 1 trap"
expect_eq "mutant bị bắt chỉ đếm, không kể tên" "$(fact killed)" "killed: 2"
expect_eq "dòng cuối chỉ có kết luận" "$(tail -1 $dir/run.txt | grep -c '^==> ok · test bắt được cả 3 lỗi cũ: 3 vừa thử lại, 0 giữ kết quả lần trước · ')" 1
expect_eq "tóm tắt nêu mutant phải chạy lần hai" "$(fact second_run)" "second_run: 1 only-slow"
expect_eq "baseline và lần hai chạy mọi test, lần đầu bỏ test nặng" \
  "$(grep -c heavy=1 $FAKE_LOG)/$(grep -c heavy=0 $FAKE_LOG)" "2/3"

d=$(tsv torn $torn_row)
checking $d; expect_eq "sập làm mất dòng đầu của log không phải lỗi biên dịch" "$(verdicts)" "torn=crashed/fast "

d=$(tsv gone "$(row gone '1\nlet limit = 2' '')" $killed_row)
checking $d; expect_eq "mutant chỉ xoá mã chạy được, dòng sau nó không lệch" "$(verdicts)" "gone=killed/fast plain=killed/fast "

d=$(tsv missed $killed_row $missed_row); print -r -- $heavy_test > $d/heavy-tests.txt
checking $d; expect_eq "có mutant sống sót thoát 1" $? 1
expect_eq "chỉ lần chạy đủ test mới kết luận sống sót" "$(verdicts)" "missed=survived/all plain=killed/fast "

d=$(tsv broken $killed_row "$(row broken 'let limit = 2' 'let limit = 9')")
checking $d; expect_eq "mutant không biên dịch được thoát 1" $? 1
expect_eq "không có heavy-tests.txt vẫn chạy; lỗi biên dịch tách riêng" "$(verdicts)" "broken=build_error/fast plain=killed/fast "

d=$(tsv stale $killed_row); print -rl -- "# comment" "Fixture${tab}FixtureTests.Slow/renamed()" > $d/heavy-tests.txt
checking $d; expect_eq "tên test nặng không còn thoát 2" $? 2
expect_eq "nêu tên test không còn" "$(grep -c 'không có test «FixtureTests.Slow/renamed()»' $dir/run.txt)" 1
expect_eq "không mutant nào chạy khi tên test nặng sai" "$(wc -l < $FAKE_LOG | tr -d ' ')" 1
print -r -- "Nope${tab}X" > $d/heavy-tests.txt
expect_status "gói lạ trong heavy-tests.txt thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --list

log_step "Dùng lại bằng chứng"
tests=$dir/root/Packages/Fixture/Tests/FixtureTests; mkdir -p $tests $dir/root/Packages/{Fixture,Base/Sources/Base}
print -r -- 'dependencies: [ .package(path: "../Base") ]' > $dir/root/Packages/Fixture/Package.swift
print -r -- 'let base = 1' > $dir/root/Packages/Base/Sources/Base/Base.swift
print -r -- 'struct QuickTests { let table = SharedCase.all }' > $tests/QuickTests.swift
print -r -- $'struct SharedTests {}\nstruct SharedCase { static let all = 1 }' > $tests/SharedTests.swift
print -r -- $'struct OtherTests {}\nextension SharedCase {\n    fileprivate static let all = 2\n}' > $tests/OtherTests.swift
print -r -- 'func helper() {}' > $tests/Helper.swift
# Files that must keep what they hold after each case, and the case itself.
after_change() { # file text: what a second run does once `file` ends with `text`
  local saved="$(cat $1)"
  print -r -- $2 >> $1
  checking $d; verdicts
  print -r -- $saved > $1
}
typeset -i keep_evidence=1
d=$(tsv proof $killed_row $crash_row)
rm -f $out/evidence.tsv
checking $d; expect_eq "lần đầu chạy cả hai" "$(verdicts)" "plain=killed/fast trap=crashed/fast "
checking $d; expect_eq "lần sau giữ mutant đã bị bắt, mutant làm sập không có bằng chứng nên chạy lại" \
  "$(verdicts)" "plain=killed/kept trap=crashed/fast "
d=$(tsv one-proof $killed_row)
checking $d; expect_eq "mọi mutant có bằng chứng: thoát 0" $? 0
expect_eq "mọi mutant có bằng chứng: không chạy test nào, kể cả baseline" "$(wc -l < $FAKE_LOG | tr -d ' ')" 0
expect_eq "tóm tắt nêu số mutant giữ lại và không sót tiến trình" "$(fact kept) $(fact left_running)" "kept: 1 left_running: 0"
expect_eq "sửa một nhóm test chỉ trùng tên ở phần riêng của nó: vẫn giữ" "$(after_change $tests/OtherTests.swift '// new')" "plain=killed/kept "
expect_eq "sửa nhóm test đã bắt nó: chạy lại" "$(after_change $tests/QuickTests.swift '// new')" "plain=killed/known "
expect_eq "sửa file test mà nhóm đó dùng: chạy lại" "$(after_change $tests/SharedTests.swift '// new')" "plain=killed/known "
expect_eq "sửa file phụ trợ của test: chạy lại" "$(after_change $tests/Helper.swift '// new')" "plain=killed/known "
expect_eq "sửa mã của gói: chạy lại" "$(after_change $dir/root/$src/Thing.swift '// new')" "plain=killed/known "
expect_eq "sửa gói mà nó phụ thuộc: chạy lại" "$(after_change $dir/root/Packages/Base/Sources/Base/Base.swift '// new')" "plain=killed/known "
FAKE_COMPILER=2 checking $d; expect_eq "đổi trình biên dịch: chạy lại" "$(verdicts)" "plain=killed/known "
expect_eq "nói phải thử lại vì mã hay test đã đổi" \
  "$(grep -c '^    0/1 lỗi cũ phải thử lại: 1 ở Fixture vì mã hay test của nó đã đổi$' $dir/run.txt)" 1
d=$(tsv one-proof "$(row plain 'let a = 1' 'let a = 3')")
checking $d; expect_eq "sửa chính mutant: chạy lại" "$(verdicts)" "plain=killed/known "
checking $d --fresh; expect_eq "--fresh chạy lại dù còn bằng chứng" "$(verdicts)" "plain=killed/known "
d=$(tsv two-proof "$(row one 'let a = 1' 'let a = 2')" "$(row two 'let a = 1' 'let a = 22')")
checking $d; checking $d --recheck 1
expect_eq "--recheck 1 chạy lại đúng một trong hai" "$(verdicts | grep -o '/kept' | wc -l | tr -d ' ')/$(verdicts | grep -o '/known' | wc -l | tr -d ' ')" 1/1
expect_status "--fresh cùng --recheck thoát 2" 2 env DAU_OUTPUT=plain DAU_MUTANTS_ROOT=$dir/root $check --input $d --fresh --recheck 1
# The file named by an old catch misses the bug: only a run of the other tests tells.
d=$(tsv one-proof $killed_row)
print -r -- "plain${tab}old-key${tab}OtherTests.swift${tab}old-hash" > $out/evidence.tsv
checking $d; expect_eq "file từng bắt nay không bắt: chạy các test khác rồi mới kết luận" "$(verdicts)" "plain=killed/fast "
d=$(tsv false-hint $missed_row)
print -r -- "missed${tab}old-key${tab}QuickTests.swift${tab}old-hash" > $out/evidence.tsv
checking $d; expect_eq "file từng bắt nay không bắt: vẫn kết luận sống sót bằng mọi test" "$(verdicts)" "missed=survived/all "
# Evidence for a mutant no test catches, with the right keys.
d=$(tsv false-proof $missed_row)
checking $d; expect_eq "mutant sống sót không để lại bằng chứng" "$(verdicts)" "missed=survived/all "
( source $DAU_ROOT/scripts/check-mutants/evidence.sh; evidence=$out/evidence.tsv; PATH=$dir/bin:$PATH
  evidence_read $dir/root/Packages Fixture; evidence_key Fixture $src/Thing.swift $'\tlet tabbed = 3' $'\tlet tabbed = 4'
  print -r -- "missed${tab}$REPLY${tab}QuickTests.swift${tab}$suite_key[Fixture/QuickTests.swift]" >> $evidence )
checking $d; expect_eq "bằng chứng giả qua được khi không kiểm chéo" "$(verdicts)" "missed=killed/kept "
checking $d --recheck 1; expect_eq "kiểm chéo thấy bằng chứng giả: thoát 1" $? 1
expect_eq "kiểm chéo nêu tên và bỏ mọi bằng chứng" "$(grep -c 'Bằng chứng cũ sai ở missed' $dir/run.txt)/$([[ -e $out/evidence.tsv ]] && print còn || print hết)" "1/hết"
keep_evidence=0

log_step "Hai worker"
d=$(tsv two "$(row one 'let a = 1' 'let a = 2')" "$(row two 'let a = 1' 'let a = 22')" "$(row three 'let a = 1' 'let a = 222')")
export FAKE_PAUSE=1
DAU_PROGRESS_SECONDS=1 checking $d --workers 2; expect_eq "hai worker thoát 0" $? 0
unset FAKE_PAUSE
# A slower machine says it more often.
expect_eq "nói đã xong bao nhiêu và khoảng mấy giờ xong" \
  "$(grep -qE '^    [12]/3 lỗi cũ, xong khoảng [0-9]{2}:[0-9]{2} \(còn [0-9]+ giây\)$' $dir/run.txt && print có)" có
expect_eq "nói trước phải thử lại bao nhiêu, vì sao" "$(grep -c '^    0/3 lỗi cũ phải thử lại: 3 không có kết quả cũ dùng lại được$' $dir/run.txt)" 1
expect_eq "mỗi mutant một kết quả" "$(verdicts)" "one=killed/fast three=killed/fast two=killed/fast "
expect_eq "mỗi worker dùng bản chép riêng" "$(sed 1d $FAKE_LOG | awk '{ print $4 }' | sort -u | wc -l | tr -d ' ')" 2
expect_eq "hai mutant chạy cùng lúc" "$(sed 1d $FAKE_LOG | sort -n | awk 'NR > 1 && $1 < e { n = 1 } { e = $2 } END { print n + 0 }')" 1

log_step "Quá hạn và dừng giữa chừng"
d=$(tsv hang $killed_row "$(row hang 'let limit = 2' 'let limit = 8')")
checking $d --timeout 1 --workers 2; expect_eq "quá hạn thoát 1" $? 1
expect_eq "chỉ lần chạy một mình mới kết luận quá hạn" "$(verdicts)" "hang=timeout/all plain=killed/fast "
expect_eq "quá hạn không để lại tiến trình" "$(left_running)" 0
hanging() { grep -q 'limit = 8' $out/w*/$src/Thing.swift && pgrep -f -- "$out/w[0-9]+/Packages/Fixture/hang" >/dev/null; }
for signal in TERM HUP; do
  checking $d --workers 2 &
  pid=$!
  for try in {1..100}; do hanging && break; sleep 0.1; done
  hanging; expect_eq "mutant treo đang chạy trước khi gửi $signal" $? 0
  kill -$signal "$(<$out/run.pid)"
  wait $pid
  expect_eq "dừng bằng $signal không để lại tiến trình" "$(left_running)" 0
  expect_eq "dừng bằng $signal trả nguồn trong bản chép" "$(sort -u $out/w*/$src/Thing.swift)" "$(print -r -- $source_before | sort -u)"
done
d=$(tsv again $killed_row)
checking $d; expect_eq "chạy lại sau khi bị dừng" $? 0

log_step "Baseline đỏ"
sed -i '' 's/let a = 1/let a = 7/' $dir/root/$src/Thing.swift
d=$(tsv red "$(row red 'let a = 7' 'let a = 8')")
checking $d; expect_eq "baseline đỏ thoát 2" $? 2
expect_eq "Packages/ thật không đổi" "$(cat $dir/root/$src/Thing.swift)" "${source_before/let a = 1/let a = 7}"

test_done
