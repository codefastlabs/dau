#!/bin/zsh
# Mutation check of the offline Swift tests: each mutant brings back a bug the project already fixed.
# Side effects: builds
#
# Usage: scripts/check-mutants/check.sh [--only ID,ID] [--list] [--fresh | --recheck N] [--workers N] [--timeout S] [--input DIR] [--out DIR] [-h|--help]
#
# A mutant is one small source change. The check applies each mutant to a copy of Packages/, runs
# the `swift test` of the mutant's own package and reports whether the tests catch it. Nothing
# under the real Packages/ is ever written.
#   --only ID,ID   run only these mutants (every id must exist)
#   --list         validate the data, print each mutant (id, package, fix) and exit 0; no build
#   --fresh        run every mutant, whatever an earlier run proved
#   --recheck N    run N of the mutants whose earlier catch still stands all the same, picked at random:
#                  one the tests now miss means that the evidence was wrong, and all of it is dropped
#   --workers N    mutants tested at the same time (default 2, so the Mac stays usable; at most
#                  half the cores, but 2 on a small machine), each worker in its own copy
#   --timeout S    seconds one `swift test` may run (default 600); past it the process tree is
#                  killed and the mutant counts as killed by timeout, reported apart
#   --input DIR    directory of the data files (default: next to this script)
#   --out DIR      work directory for the copies and the logs (default: build/mutants); two runs
#                  at once need two directories, and the second one in the same directory exits 2
#   -h, --help     print this text
# Environment: DAU_MUTANTS_ROOT is the repository root the data paths are relative to (default:
# the root of this script); scripts/tests/check-mutants-tests.sh points it at a fixture.
# DAU_PROGRESS_SECONDS is how often a run says how far it is (default 60).
#
# Data: every *.tsv next to the script, one mutant per line, six columns separated by one TAB,
# lines starting with # are comments:
#   id	file	old	new	fix	what
#   id    kebab-case, unique across all files
#   file  repo-relative path of a Swift source under Packages/<Package>/Sources/
#   old   exact text that must occur exactly once in the file; new is its replacement. In both,
#         \n is a newline, \t a tab and \\ a backslash (so a literal \n in Swift is written \\n)
#   fix   short hash of the commit that fixed the bug the mutant brings back
#   what  one English sentence
# The package of a mutant is the directory after Packages/.
# heavy-tests.txt, in the same directory (optional): the tests the first run of a mutant leaves out,
# package TAB name as `swift test list` prints it. A name that is no test of its package stops the
# check with exit 2, once that package has mutants to run.
#
# Evidence: a mutant caught before is not run again while nothing that catch rests on has changed: the
# code compiled, the mutant and one suite that failed (evidence.sh). <out>/evidence.tsv keeps it.
#
# Order: validate every row first (any bad row: file:line and the reason, exit 2, nothing built),
# mirror Packages/ with rsync into one copy per worker (<out>/w<N>/Packages, kept between runs so
# builds are incremental), leave out the mutants with evidence, run a baseline `swift test` with every test once per package with
# mutants (red baseline: exit 2), check heavy-tests.txt, then
#   1. every mutant with only the test files that caught it last, the three that failed first, when
#      evidence.tsv names some: one failed test is a catch, and these files take a fraction of a
#      second where all tests take twelve;
#   2. each mutant that has no such file, or that they did not catch, without the heavy tests. The
#      workers take 1 and 2 from one queue, the package with the most mutants first;
#   3. each mutant that run did not settle, because its tests passed or ran out of time, again with
#      every test and nothing else of this check running. Only this last run says "survived" or,
#      with more than one worker, "timeout": the load of the other workers can cause neither.
# Logs: <out>/logs/baseline-<Package>.log, <id>.log and <id>-all.log (last run). <out>/results.tsv has
# one line per mutant: id, verdict, seconds, failed tests, run that settled it (known, fast, all or kept).
# Verdict of a mutant: killed (swift test fails and tests ran; prints how many tests failed),
# crashed (the test process died before its summary: a trap or a signal, caught as well, named
# apart because no test said what was wrong), build_error (swift test failed before any test ran:
# the mutant does not compile, a data problem), timeout, survived (the tests miss the bug).
# Exit status: 0 every mutant killed or crashed; 1 any survived, build_error or timeout;
# 2 a bad call, bad data or a red baseline.
# Output (Vietnamese, via scripts/lib/log.sh): one line per mutant, in the order they end, a line
# "N/M lỗi cũ, …" now and then, then the summary block. It names the mutants to look at; those killed
# are only counted, results.tsv names them.
set -uo pipefail
setopt extended_glob
here=${0:A:h}
selfroot=${here:h:h}
source "$selfroot/scripts/lib/log.sh"
source "$selfroot/scripts/lib/args.sh"
source "$selfroot/scripts/lib/swift-testing.sh"
source "$here/evidence.sh"

root=${DAU_MUTANTS_ROOT:-$selfroot}
root=${root:A}
data=$here only=() list=0 fresh=0 recheck=0 timeout=600 workers=2 work=$root/build/mutants
while (( $# )); do
  case $1 in
    --only)    arg_list only "$@"; shift 2 ;;
    --list)    list=1; shift ;;
    --fresh)   fresh=1; shift ;;
    --recheck) arg_int "$@"; recheck=$2; shift 2 ;;
    --workers) arg_int "$@"; workers=$2; (( workers > 0 )) || arg_missing "--workers cần số lớn hơn 0"; shift 2 ;;
    --timeout) arg_int "$@"; timeout=$2; (( timeout > 0 )) || arg_missing "--timeout cần số giây lớn hơn 0"; shift 2 ;;
    --input)   arg_value "$@"; data=${2:A}; shift 2 ;;
    --out)     arg_value "$@"; work=${2:A}; shift 2 ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
[[ -d $data ]] || arg_missing "--input: $data không phải thư mục"
(( fresh && recheck )) && arg_conflict --fresh --recheck

logs=$work/logs
evidence=$work/evidence.tsv

# decode TEXT: sets REPLY; \n newline, \t tab, \\ backslash, any other \x stays as written.
decode() {
  local in=$1 out='' c n
  local -i i=1
  while (( i <= ${#in} )); do
    c=${in[i]}
    if [[ $c == '\' ]] && (( i < ${#in} )); then
      n=${in[i+1]}
      case $n in
        n)    out+=$'\n' ;;
        t)    out+=$'\t' ;;
        '\')  out+='\' ;;
        *)    out+="\\$n" ;;
      esac
      i+=2
    else
      out+=$c
      i+=1
    fi
  done
  REPLY=$out
}

# read_file PATH: sets REPLY to the exact content, trailing newlines kept.
read_file() {
  REPLY=$(<$1; print -rn x) || return 1
  REPLY=${REPLY%x}
}

typeset -A seen_at
ids=() files=() olds=() news=() fixes=() whats=() pkgs=()
bad=()

for tsv in $data/*.tsv(N); do
  typeset -i lineno=0
  while IFS= read -r line || [[ -n $line ]]; do
    lineno+=1
    [[ -z ${line//[[:space:]]/} || $line == '#'* ]] && continue
    cols=("${(@ps:\t:)line}")
    here_ref="${tsv:t}:$lineno"
    if (( $#cols != 6 )); then
      bad+=("$here_ref: cần 6 cột ngăn bằng tab, có $#cols"); continue
    fi
    id=$cols[1] file=$cols[2] fix=$cols[5]
    if [[ ! $id =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
      bad+=("$here_ref: id «$id» không phải kebab-case"); continue
    fi
    if (( ${+seen_at[$id]} )); then
      bad+=("$here_ref: id «$id» trùng với dòng ${seen_at[$id]}"); continue
    fi
    seen_at[$id]=$here_ref
    if [[ $file != Packages/*/Sources/*.swift ]]; then
      bad+=("$here_ref: file «$file» phải là Packages/<Package>/Sources/….swift"); continue
    fi
    if [[ ! -f $root/$file ]]; then
      bad+=("$here_ref: không có file $file"); continue
    fi
    decode "$cols[3]"; old=$REPLY
    decode "$cols[4]"; new=$REPLY
    if [[ -z $old ]]; then
      bad+=("$here_ref: cột old trống"); continue
    fi
    if [[ $old == $new ]]; then
      bad+=("$here_ref: old và new giống nhau"); continue
    fi
    read_file $root/$file || { bad+=("$here_ref: không đọc được $file"); continue; }
    stripped=${REPLY//"$old"/}
    count=$(( (${#REPLY} - ${#stripped}) / ${#old} ))
    if (( count != 1 )); then
      bad+=("$here_ref: old xuất hiện $count lần trong $file, cần đúng 1"); continue
    fi
    [[ -n $fix && -n $cols[6] ]] || { bad+=("$here_ref: cột fix và what không được trống"); continue; }
    ids+=($id) files+=($file) olds+=("$old") news+=("$new") fixes+=($fix) whats+=($cols[6])
    pkgs+=(${${file#Packages/}%%/*})
  done < $tsv
done

typeset -A heavy   # package → its heavy tests, one per line
if [[ -f $data/heavy-tests.txt ]]; then
  typeset -i lineno=0
  while IFS= read -r line || [[ -n $line ]]; do
    lineno+=1
    [[ -z ${line//[[:space:]]/} || $line == '#'* ]] && continue
    cols=("${(@ps:\t:)line}")
    here_ref="heavy-tests.txt:$lineno"
    if (( $#cols != 2 )) || [[ -z $cols[1] || -z $cols[2] ]]; then
      bad+=("$here_ref: cần 2 cột ngăn bằng tab: gói và tên test"); continue
    fi
    [[ -d $root/Packages/$cols[1] ]] || { bad+=("$here_ref: không có gói $cols[1]"); continue; }
    heavy[$cols[1]]+="$cols[2]"$'\n'
  done < $data/heavy-tests.txt
fi

if (( $#bad )); then
  for b in $bad; do log_error $b; done
  log_facts "mutants: 0" "invalid: $#bad"
  log_die 2 "Dữ liệu mutant sai: $#bad dòng (xem trên)"
fi

if (( $#only )); then
  for o in $only; do
    (( ${ids[(I)$o]} )) || arg_missing "--only: không có mutant «$o»"
  done
fi

selected=()
for i in {1..$#ids}; do
  (( $#only == 0 || ${only[(I)$ids[i]]} )) && selected+=($i)
done

if (( list )); then
  for i in $selected; do print -r -- "$ids[i]	$pkgs[i]	$fixes[i]"; done
  log_facts "mutants: $#selected"
  log_done "$#selected mutant hợp lệ"
  exit 0
fi

if (( $#selected == 0 )); then
  log_facts "killed: 0" "crashed: 0" "survived: 0" "build_error: 0" "timeout: 0"
  log_done "Không có mutant nào để chạy"
  exit 0
fi

# --- Running -------------------------------------------------------------------------------------
typeset -i cores=$(sysctl -n hw.ncpu)
typeset -i most=$(( cores / 2 > 2 ? cores / 2 : 2 ))
(( workers > most )) && workers=$most
(( workers > $#selected )) && workers=$#selected
# Compile jobs of one worker, two in all when there are two workers; swift build would take every core
# for each.
typeset -ri jobs=$(( workers > 1 ? 1 : 2 ))

# One slot per worker: the `swift test` it runs, the mutant, and the source file to put back.
w_pid=() w_mutant=() w_file=() w_log=() w_stage=()
typeset -a w_start
for k in {1..$workers}; do w_pid+=('') w_mutant+=('') w_file+=('') w_log+=('') w_stage+=('') w_start+=(0); done

# Every process of a worker carries the path of its copy in its arguments, so one that has left the
# tree of `swift test` (its parent ended first) is found too.
worker_processes() { # worker | '[0-9]+' for every worker
  pgrep -f -- "${work//(#m)[^[:alnum:]\/_-]/\\$MATCH}/w$1/Packages/"
}
descendants() { # pid -> it and every process below it
  local c
  print -r -- $1
  for c in ${(f)"$(pgrep -P $1 2>/dev/null)"}; do descendants $c; done
}
alive() { # pid... -> 0 when one is left
  local p
  for p in "$@"; do kill -0 $p 2>/dev/null && return 0; done
  return 1
}
stop_worker() { # worker
  local -a tree=(${(f)"$(worker_processes $1)"})
  local -i n=0
  [[ -z $w_pid[$1] ]] || tree+=(${(f)"$(descendants $w_pid[$1])"})
  (( $#tree )) || return 0
  kill -TERM $tree 2>/dev/null
  while alive $tree && (( n++ < 60 )); do zselect -t 5 2>/dev/null; done
  tree+=(${(f)"$(worker_processes $1)"})
  kill -KILL $tree 2>/dev/null
}
restore_source() { # worker: its copy holds the unchanged source again, with its modification time
  [[ -n $w_file[$1] ]] || return 0
  cp -p $work/w$1/original.swift $w_file[$1]
  w_file[$1]=''
}
cleanup() {
  trap '' INT TERM HUP
  local k
  for k in {1..$workers}; do stop_worker $k; done
  for k in {1..$workers}; do restore_source $k; done
  rm -f $work/run.pid
}

start_swift() { # worker package log argument...: `swift ARGUMENT…` on the worker's copy, in the background
  local k=$1 pkg=$2 logfile=$3; shift 3
  nice swift "$@" --jobs $jobs --package-path $work/w$k/Packages/$pkg > $logfile 2>&1 &
  local pid=$!
  w_pid[$k]=$pid w_log[$k]=$logfile w_start[$k]=$EPOCHREALTIME
}
# poll_swift WORKER: status 1 while it runs; when it ended or ran out of time, sets run_status,
# timed_out and run_seconds, and the worker is free.
poll_swift() {
  local -F spent=$(( EPOCHREALTIME - w_start[$1] ))
  timed_out=0
  if kill -0 $w_pid[$1] 2>/dev/null; then
    (( spent > timeout )) || return 1
    timed_out=1
    stop_worker $1
  fi
  wait $w_pid[$1] 2>/dev/null
  run_status=$?
  run_seconds=$spent
  w_pid[$1]=''
  return 0
}
pause() { zselect -t 5 2>/dev/null; return 0; }   # 0.05 s
run_swift() { # package log argument...: start_swift on worker 1, until it ends
  start_swift 1 "$@"
  until poll_swift 1; do pause; done
}

failing_tests() { # LOG -> count of failing tests
  local n
  n=$(grep -E '✘ Test .* failed after|Test Case .* failed' $1 | grep -vc '✘ Test run with')
  print -r -- ${n:-0}
}

# LOG -> 0 when swift test got as far as running tests. A test process that crashes can lose part of
# its output, the "Test run started" line too, so the start of any one test counts.
tests_ran() {
  grep -qE 'Test run (with|started)|◇ Test .* started|Test Suite .* started|Executed [0-9]+ test' $1
}

# LOG -> 0 when the test process ended by a signal, or before Swift Testing printed its summary
# (it prints one for a package without Swift Testing tests too).
tests_crashed() {
  grep -q 'unexpected signal' $1 || ! grep -qE 'Test run with .* (passed|failed) after' $1
}

log_plan "Mirror" "Baseline" "Mutant"
mkdir -p $logs || log_die 2 "Không tạo được $logs"
if [[ -s $work/run.pid ]] && [[ "$(ps -o command= -p "$(<$work/run.pid)" 2>/dev/null)" == *check-mutants* ]]; then
  log_die 2 "Một lượt khác đang dùng $work (tiến trình $(<$work/run.pid)): chọn --out khác"
fi
print -r -- $$ > $work/run.pid
trap 'cleanup' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
# Left by a run that was killed without a chance to clean up.
stale=(${(f)"$(worker_processes '[0-9]+')"})
(( $#stale == 0 )) || kill -KILL $stale 2>/dev/null

log_phase "Mirror" "chép Packages/ vào $workers bản ở $work"
for k in {1..$workers}; do
  mkdir -p $work/w$k/Packages
  # Copied from the first copy, so every worker has the same source even when the repository
  # changes meanwhile.
  (( k == 1 )) && from=$root/Packages/ || from=$work/w1/Packages/
  rsync -a --delete --exclude .build $from $work/w$k/Packages/ \
    || log_die 2 "rsync lỗi khi chép Packages/ vào $work/w$k"
  # Some tests read repo files relative to their own path (docs/, site/, scripts/); link them beside the
  # copy.
  for d in docs site scripts; do
    [[ -e $root/$d ]] && ln -sfn $root/$d $work/w$k/$d
  done
done
log_phase_ok "đã chép Packages/ thành $workers bản (giữ .build giữa các lần chạy)"

# --- Evidence ------------------------------------------------------------------------------------
names_of() { local i; for i in "$@"; do print -r -- $ids[i]; done; }   # index... -> their ids
wanted=()
for i in $selected; do (( ${wanted[(Ie)$pkgs[i]]} )) || wanted+=($pkgs[i]); done
evidence_read $work/w1/Packages $wanted
typeset -a keys kept again
for i in $selected; do
  evidence_key $pkgs[i] $files[i] "$olds[i]" "$news[i]"; keys[i]=$REPLY
  (( fresh )) || { evidence_of $ids[i] $keys[i] $pkgs[i] && kept+=($i) }
done
if (( recheck && $#kept )); then
  order=()
  for i in $kept; do order+=("$(( RANDOM * 32768 + RANDOM )) $i"); done
  again=(${${(on)order}[1,$recheck]#* })
  kept=(${kept:|again})
fi
selected=(${selected:|kept})
(( $#kept == 0 )) || log_phase_ok "$#kept mutant: bằng chứng cũ còn đúng, không chạy lại"
(( $#again == 0 )) || log_detail "kiểm chéo $#again mutant có bằng chứng: ${(j:, :)${(f)"$(names_of $again)"}}"

# Why these run: what a catch rests on changed in their package, no catch of theirs is kept (a new
# mutant, a test process that died, a suite that reads the clock), or they are picked to cross-check.
typeset -A mutants_of
typeset -i unproved=0
for i in ${selected:|again}; do
  if (( ! fresh )) && [[ -z ${caught_by[$ids[i]]:-} ]]; then unproved+=1; continue; fi
  mutants_of[$pkgs[i]]=$(( ${mutants_of[$pkgs[i]]:-0} + 1 ))
done
reasons=()
(( fresh )) && why='theo --fresh' || why='vì mã hay test của nó đã đổi'
for p in ${(ok)mutants_of}; do reasons+=("$mutants_of[$p] ở $p $why"); done
(( unproved )) && reasons+=("$unproved không có kết quả cũ dùng lại được")
(( $#again )) && reasons+=("$#again để kiểm chéo")
rerun=${(j:, :)reasons}
mutants_of=()
for i in $selected; do mutants_of[$pkgs[i]]=$(( ${mutants_of[$pkgs[i]]:-0} + 1 )); done
by_count=()
for p in ${(k)mutants_of}; do by_count+=("$mutants_of[$p] $p"); done
packages=(${${(On)by_count}#* })   # most mutants first
typeset -A skips   # package → the --skip arguments of the first run, one per line
for p in $packages; do
  log_phase "Baseline" "swift test $p chưa đột biến"
  run_swift $p $logs/baseline-$p.log test
  if (( timed_out || run_status != 0 )); then
    log_phase_fail "baseline $p đỏ${${timed_out:#0}:+ (quá hạn)}"
    log_facts "logs: $logs" "baseline: $p đỏ, xem $logs/baseline-$p.log"
    log_die 2 "Baseline của $p không xanh: sửa test trước khi đo mutant ($logs/baseline-$p.log)"
  fi
  if [[ -n ${heavy[$p]:-} ]]; then
    run_swift $p $logs/tests-$p.log test list --skip-build
    (( run_status == 0 )) || log_die 2 "Không liệt kê được test của $p ($logs/tests-$p.log)"
    for name in ${(f)heavy[$p]}; do
      grep -qxF -- $name $logs/tests-$p.log \
        || log_die 2 "heavy-tests.txt: $p không có test «$name»; sửa tên theo swift test list ($logs/tests-$p.log)"
      skips[$p]+="--skip"$'\n'"^${name//(#m)[][().+*?^\$|\{\}\\]/\\$MATCH}(/|\$)"$'\n'
    done
  fi
  log_phase_ok "baseline $p xanh"
done

start_mutant() { # worker mutant log [swift test argument...]
  local k=$1 i=$2 logfile=$3; shift 3
  local file=$work/w$k/$files[i]
  read_file $file
  [[ $REPLY == *"$olds[i]"* ]] || log_die 2 "$ids[i]: $files[i] đã đổi trong lúc chạy, chạy lại"
  cp -p $file $work/w$k/original.swift || log_die 2 "Không ghi được vào $work/w$k"
  w_file[$k]=$file w_mutant[$k]=$i
  print -rn -- "${REPLY/"$olds[i]"/$news[i]}" > $file   # ${…%%…*} takes seconds on a long file
  start_swift $k $pkgs[i] $logfile test "$@"
}

killed=() crashed=() survived=() build_error=() timeouts=() unsettled=() missed=()
typeset -i settled_count=0
results=$work/results.tsv
: > $results
for i in $kept; do killed+=($ids[i]); printf '%s\tkilled\t0.0\t-\tkept\n' $ids[i] >> $results; done
typeset -F mutants_began=$EPOCHREALTIME progress_told=$EPOCHREALTIME
progress() { # sets REPLY: how many mutants have a verdict, and when the rest ends at that pace
  REPLY="$settled_count/$#selected lỗi cũ"
  (( settled_count )) || return 0
  local -i left=$(( (EPOCHREALTIME - mutants_began) / settled_count * ($#selected - settled_count) ))
  REPLY+=", xong khoảng $(strftime %H:%M $(( EPOCHSECONDS + left ))) (còn $(log_duration $left))"
}
show_progress() { # the live view's row while mutants run; elsewhere a mutant's phase is its result line
  (( DAU_LOG_LIVE && settled_count < $#selected )) || return 0
  progress
  log_phase "Mutant" "$REPLY"
}
tell_progress() { # the same in a log, which scripts/dev/check.sh reads while it waits
  (( DAU_LOG_LIVE || EPOCHREALTIME - progress_told < ${DAU_PROGRESS_SECONDS:-60} )) && return 0
  progress_told=$EPOCHREALTIME
  progress
  log_detail "$REPLY"
}
settle() { # mutant verdict ok|fail run text
  local id=$ids[$1] took=$(log_duration $run_seconds)
  settled_count+=1
  printf '%s\t%s\t%.1f\t%s\t%s\n' $id $2 $run_seconds $(failing_tests $run_log) $4 >> $results
  if (( DAU_LOG_LIVE )); then
    log_phase_$3 "$id: $5" $took
  else
    log_phase "Mutant" "$id"
    log_phase_$3 "$id: $5 · $took"
  fi
  show_progress
}
judge() { # worker known|fast|all: what the run that just ended says about the worker's mutant
  local k=$1 stage=$2 i=$w_mutant[$1]
  local id=$ids[i]
  run_log=$w_log[k]
  restore_source $k
  # The files that caught it last can only say "caught": anything else is for the next run to tell.
  if [[ $stage == known ]] && { (( timed_out || run_status == 0 )) || ! tests_ran $run_log }; then
    queue=($i $queue)
    return
  fi
  if (( timed_out )); then
    if [[ $stage == fast ]] && (( workers > 1 )); then unsettled+=($i); return; fi
    timeouts+=($id)
    settle $i timeout fail $stage "quá hạn $timeout giây, tính là bị bắt"
  elif (( run_status == 0 )); then
    if [[ $stage == fast ]]; then unsettled+=($i); return; fi
    survived+=($id) missed+=($i)
    settle $i survived fail $stage "SỐNG SÓT, test không bắt được ($whats[i])"
  elif ! tests_ran $run_log; then
    build_error+=($id)
    settle $i build_error fail $stage "không biên dịch được, sửa dữ liệu mutant ($run_log)"
  elif tests_crashed $run_log; then
    crashed+=($id)
    settle $i crashed ok $stage "bị bắt, tiến trình test sập ($run_log)"
  else
    killed+=($id)
    evidence_note $id $keys[i] $pkgs[i] $run_log
    settle $i killed ok $stage "bị bắt, $(failing_tests $run_log) test hỏng"
  fi
}

queue=()
for p in $packages; do
  for i in $selected; do [[ $pkgs[i] != $p ]] || queue+=($i); done
done
typeset -A looked   # mutants whose known test files have run
(( $#queue )) && log_detail "0/$#queue lỗi cũ phải thử lại: $rerun"
show_progress
typeset -i running=0
while (( $#queue || running )); do
  for k in {1..$workers}; do
    if [[ -n $w_pid[k] ]]; then
      poll_swift $k || continue
      running+=-1
      judge $k $w_stage[k]
    fi
    (( $#queue )) || continue
    i=$queue[1]; shift queue
    w_stage[$k]=fast known=()
    if (( ! ${+looked[$i]} )); then
      looked[$i]=1
      for f in ${${(u)=caught_by[$ids[i]]:-}[1,3]}; do known+=(--filter "/${f//./\\.}:"); done
      (( $#known )) && w_stage[$k]=known
    fi
    start_mutant $k $i $logs/$ids[i].log ${(f)skips[$pkgs[i]]:-} $known
    running+=1
  done
  tell_progress
  pause
done
for i in $unsettled; do
  start_mutant 1 $i $logs/$ids[i]-all.log
  until poll_swift 1; do tell_progress; pause; done
  judge 1 all
done

second_run=()
for i in $unsettled; do second_run+=($ids[i]); done
wrong=(${again:*missed})
if (( $#wrong )); then
  rm -f $evidence
  log_error "Bằng chứng cũ sai ở ${(j:, :)${(f)"$(names_of $wrong)"}}: đã bỏ mọi bằng chứng, chạy lại từ đầu"
fi
left=(${(f)"$(worker_processes '[0-9]+')"})
times > $work/times   # in this shell: a subshell has run no test
cpu=$(awk '{ for (i = 1; i <= NF; i++) { split($i, t, /[ms]/); s += t[1] * 60 + t[2] } } END { printf "%.0f", s }' $work/times)
log_facts "kept: $#kept" "rechecked: $#again" "cpu_seconds: $cpu" "wall_seconds: $SECONDS" "left_running: $#left" \
  "killed: $#killed" "crashed: $#crashed ${crashed}" "survived: $#survived ${survived}" \
  "build_error: $#build_error ${build_error}" "timeout: $#timeouts ${timeouts}" \
  "second_run: $#second_run ${second_run}" "logs: $logs" "results: $results"
(( $#survived || $#build_error || $#timeouts )) && rc=1 || rc=0
if (( rc )); then
  log_done "${#survived} sống sót, ${#build_error} lỗi biên dịch, ${#timeouts} quá hạn, $(( $#killed + $#crashed )) bị bắt"
else
  log_done "test bắt được cả $(( $#killed + $#crashed )) lỗi cũ: $#selected vừa thử lại, $#kept giữ kết quả lần trước"
fi
exit $rc
