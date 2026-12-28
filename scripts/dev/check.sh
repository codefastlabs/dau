#!/bin/zsh
# Runs every offline check a change needs: the parts it touches before a commit, all of them before a push.
# Side effects: builds
#
# Usage: scripts/dev/check.sh [--ref REF] [--all] [--passed] [--dry-run] [-h|--help]
#
# Without --all it looks at the files that differ from HEAD (untracked ones too) and runs only what
# they can break: the tests of the changed package and of the packages that use it, the tests of a
# changed script, what the change does to typing (scripts/check-typing-change) and the mutants added
# to the catalog or in a changed source. It asks first what the pre-commit hook will ask (format, comments). No package or
# app test reads a Markdown file, so one changed there picks none; tests of scripts do read them.
#   --ref REF   look at the files that differ from this commit instead; with --passed, the commit
#               to ask about
#   --all       every part of the last commit, as CI does and with every mutant; a part is skipped
#               when its files are the ones it last passed with, or the ones of origin/main, where a
#               push then changes nothing. The pre-push hook wants this before main
#   --passed    run nothing: exit 0 when --all would skip every part of the commit, 1 and name the
#               others when not
#   --dry-run   print the steps, run none
#   -h, --help  print this text
# Environment: DAU_CHECK_ROOT is the repository to look at (scripts/tests/dev-check-tests.sh);
# DAU_PROGRESS_SECONDS how often a running step says how far it is (default 60).
#
# One step runs at a time, at low priority and with two compile jobs, so the Mac stays usable. What
# passed is kept in build/checks/passed of the main checkout, by the git hash of the files the part
# reads: every worktree reads and writes that one file, so removing a worktree loses no result.
# Exit status: 0 every step passed; 1 at least one failed; 2 a bad call.
set -uo pipefail
setopt extended_glob
root=${DAU_CHECK_ROOT:-${0:A:h:h:h}}
source ${0:A:h:h}/lib/log.sh
source ${0:A:h:h}/lib/args.sh
source ${0:A:h:h}/lib/swift-testing.sh

ref=HEAD mode='' dry=0
typeset -ri jobs=2   # swift and xcodebuild would take every core
while (( $# )); do
  case $1 in
    --ref)     arg_value "$@"; ref=$2; shift 2 ;;
    --all)     arg_mode mode all; shift ;;
    --passed)  arg_mode mode passed; shift ;;
    --dry-run) dry=1; shift ;;
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done
[[ $mode == all && $ref != HEAD ]] && arg_conflict --all --ref
cd $root
commit=$(git rev-parse --verify --quiet "$ref^{commit}") || arg_missing "--ref: không có commit «$ref»"

# What each part of --all reads. A part passes for the content of these paths, not for a commit.
parts=(static tests scripts xcode mutants)
# Sentences a test of DauInputMethodCore types too.
sentences=scripts/selftest/typing/spotlight-sentences.tsv
typeset -A names=(
  static  "Dạng mã, comment và chữ giao diện"
  tests   "Test Swift của bốn gói"
  scripts "Test của các script"
  xcode   "Dựng app bản Debug và Release"
  mutants "Thử lại các lỗi đã sửa"
)
typeset -A inputs=(
  static  "Packages Apps Resources scripts .githooks .claude/hooks .swift-format"
  tests   "Packages Apps/Dau $sentences"
  scripts "scripts .githooks .claude/hooks"
  xcode   "Packages Apps Resources project.yml"
  mutants "Packages/DauEngine Packages/DauShared Packages/DauInputMethodCore scripts/check-mutants"
)
git_dir=$(git rev-parse --path-format=absolute --git-common-dir)
passed=${git_dir:h}/build/checks/passed
content_of() { git ls-tree $1 -- ${=inputs[$2]} | git hash-object --stdin; }   # commit part
key_of() { print -r -- "$1 $(content_of $commit $1)"; }                        # part
has_passed() { [[ -f $passed ]] && grep -qxF -- "$(key_of $1)" $passed; }      # part
main=$(git rev-parse --verify --quiet 'origin/main^{commit}')
same_on_main() { [[ -n $main && "$(content_of $main $1)" == "$(content_of $commit $1)" ]]; }   # part

if [[ $mode == passed ]]; then
  missing=()
  for p in $parts; do has_passed $p || same_on_main $p || missing+=($p); done
  (( $#missing )) || { log_done "Mọi phần của ${commit[1,8]} đã đạt hay giống hệt origin/main"; exit 0; }
  log_error "Chưa chạy đủ cho ${commit[1,8]}: ${(j:, :)missing}"
  log_hint "scripts/dev/check.sh --all"
  exit 1
fi

# Says now and then that a step still runs, and the last "N/M …" line of its log. Runs beside the
# step, not the other way round, so that ^C reaches the step.
tell_progress() { # title log second-it-began
  local -i waited=0
  local reached
  while zselect -t 100; kill -0 $$ 2>/dev/null; do
    (( ++waited % ${DAU_PROGRESS_SECONDS:-60} )) && continue
    reached=$(grep -E '^ +[0-9]+/[0-9]+ ' $2 | tail -1)
    log_detail "$1: đã $(log_duration $(( SECONDS - $3 )))${reached:+ · ${reached##[[:space:]]#}}"
  done
}

typeset -i steps=0
failed=()
by_part=0   # --all says one line per part, and names a step only when it fails
step() { # title command...
  local title=$1 began=$SECONDS; shift
  steps+=1
  if (( dry )); then log_detail "$title: $*"; return 0; fi
  mkdir -p build/checks
  local log=build/checks/${${title//[^a-zA-Z0-9]##/-}%-}.log
  : > $log
  tell_progress $title $log $began &!
  local -i teller=$! rc
  nice "$@" > $log 2>&1 < /dev/null   # a step that reads the keyboard would wait for ever
  rc=$?
  kill $teller 2>/dev/null
  if (( rc == 0 )); then
    (( by_part )) || log_ok "$title · $(log_duration $(( SECONDS - began )))"
  else
    failed+=("$title")
    log_error "$title · $(log_duration $(( SECONDS - began )))"
    sed $'s/\x1b\\[[0-9;]*m//g' $log | grep -E '✗|✘|error:|→' | head -8 | cut -c1-200 | sed 's/^/      /'
    log_hint "$root/$log"
    return 1
  fi
}
swift_tests() { step "test $1" swift test --jobs $jobs --package-path $2; }
xcode_build() { # configuration extra-setting...
  local configuration=$1; shift
  step "Xcode $configuration" xcodebuild build -project Dau.xcodeproj -scheme Dau -configuration $configuration \
    -jobs $jobs -destination 'generic/platform=macOS' -derivedDataPath build/DerivedData "$@" CODE_SIGNING_ALLOWED=NO -quiet
}

if [[ $mode == all ]]; then
  log_step "Kiểm đủ ${commit[1,8]} trước khi push"
  by_part=1
  typeset -i ran=0 longest=0 part_began part_steps took
  for p in $parts; do
    if has_passed $p; then log_detail "$names[$p]: đã đạt với đúng nội dung này, bỏ qua"; continue; fi
    if same_on_main $p; then log_detail "$names[$p]: giống hệt origin/main, bỏ qua"; continue; fi
    before=$#failed part_began=$SECONDS part_steps=$steps found=''
    case $p in
      static)
        step "format" scripts/check-format/check.sh --all
        step "comment" scripts/check-comments/check.sh --all
        step "String Catalog" scripts/check-l10n/check.sh ;;
      tests)
        for d in Packages/{DauEngine,DauShared,DauInputMethodCore} Apps/Dau/Tests; do swift_tests ${${d#*/}%/Tests} $d; done ;;
      scripts)
        for t in scripts/tests/*-tests.sh(N); do step ${t:t:r} $t; done ;;
      xcode)
        step "xcodegen" xcodegen generate
        xcode_build Debug
        # As .github/workflows/test.yml: the official build's settings, any key for a throwaway build.
        xcode_build Release DAU_OFFICIAL=YES DAU_SPARKLE_PUBLIC_KEY=AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA= ;;
      mutants)
        log_detail "$names[mutants]: đưa từng lỗi trở lại mã rồi chạy test, test phải báo hỏng"
        step "mutants" scripts/check-mutants/check.sh --recheck 5
        # Its last line, without "==> ok · " and the time: how many it tried and how many it kept.
        (( dry )) || found=$(sed -nE 's/^==> (ok · )?(.*) · ([0-9]+ phút )?[0-9]+ giây$/\2/p' build/checks/mutants.log | tail -1) ;;
    esac
    (( dry )) && continue
    ran+=1 part_steps=$(( steps - part_steps )) took=$(( SECONDS - part_began ))
    (( took > longest )) && longest=$took slowest=$names[$p]
    if (( $#failed > before )); then
      log_error "$names[$p] · $(log_duration $took) · hỏng $(( $#failed - before ))/$part_steps bước"
      continue
    fi
    log_ok "$names[$p] · $(log_duration $took) · ${found:-$part_steps bước}"
    if [[ -n $(git status --porcelain -- ${=inputs[$p]}) ]]; then
      log_warn "$names[$p]: có thay đổi chưa commit nên không ghi là đã đạt"
    else
      mkdir -p ${passed:h}
      key_of $p >> $passed
    fi
  done
else
  changed=(${(f)"$({ git diff --name-only $commit; git ls-files --others --exclude-standard } | sort -u)"})
  log_step "Kiểm $#changed file khác ${commit[1,8]}"
  has() { local hits=(${(M)changed:#${~1}}); (( $#hits )); }   # glob: whether a changed file matches
  # Both checks read the index: a temporary one shows them unstaged and untracked files too.
  if has '*.(swift|sh)'; then
    index=$(mktemp -d); trap 'rm -rf $index' EXIT
    cp "$(git rev-parse --git-path index)" $index/index
    GIT_INDEX_FILE=$index/index git add -A
    has '*.swift' && step "format" env GIT_INDEX_FILE=$index/index scripts/check-format/check.sh
    step "comment" env GIT_INDEX_FILE=$index/index scripts/check-comments/check.sh
  fi
  engine=0 shared=0 core=0 app=0
  has 'Packages/DauEngine/*~*.md' && engine=1 shared=1 core=1 app=1
  has 'Packages/DauShared/*~*.md' && shared=1 core=1 app=1
  has "(Packages/DauInputMethodCore/*~*.md|$sentences)" && core=1
  has 'Apps/Dau/*~*.md' && app=1
  (( engine )) && swift_tests DauEngine Packages/DauEngine
  (( shared )) && swift_tests DauShared Packages/DauShared
  (( core )) && swift_tests DauInputMethodCore Packages/DauInputMethodCore
  (( app )) && swift_tests Dau Apps/Dau/Tests
  has '*.xcstrings' && step "String Catalog" scripts/check-l10n/check.sh

  tests=() shell=()
  for f in ${(M)changed:#(scripts|.githooks|.claude/hooks)/*}; do
    [[ -f $f ]] || continue
    [[ $f == scripts/tests/*-tests.sh ]] && tests+=($f)
    [[ $f == *.sh || $f == .githooks/* ]] && shell+=($f)
    # check.sh names many scripts: its directory tells which one.
    name=${f:t}; [[ $name == check.sh ]] && name=${f:h:t}/check.sh
    tests+=(${(f)"$(grep -lF -- "$name" scripts/tests/*-tests.sh)"} scripts/tests/script-conventions-tests.sh)
  done
  (( $#shell )) && step "zsh -n" zsh -c 'rc=0; for f; do zsh -n $f || rc=1; done; exit $rc' zsh $shell
  for t in ${(u)tests}; do [[ -f $t ]] && step ${t:t:r} $t; done

  has '(Apps/*/Sources/*|Apps/Dau/*.swift|project.yml)' && { step "xcodegen" xcodegen generate; xcode_build Debug }

  # A changed source line may be the one a mutant replaces, or leave a mutant of its file with no test
  # that catches it: those run here. A change may do so in other files too, so --all asks for every one.
  has '(Packages/*/Sources/*|scripts/check-mutants/*.tsv)' && step "danh mục mutant" scripts/check-mutants/check.sh --list
  added=(${(f)"$(git diff -U0 $commit -- scripts/check-mutants | sed -n $'s/^+\\([a-z0-9-]*\\)\t.*/\\1/p')"})
  catalog=(scripts/check-mutants/*.tsv(N))
  (( $#catalog )) && added+=(${(f)"$(awk -F'\t' 'NR == FNR { changed[$0]; next } $2 in changed { print $1 }' \
    <(print -rl -- $changed) $catalog)"})
  (( $#added )) && step "mutant mới và của file đã đổi" scripts/check-mutants/check.sh --only ${(j:,:)${(u)added}}
  if has 'Packages/(DauEngine|DauShared|DauInputMethodCore)/Sources/*' && (( ! $#failed )); then
    step "gõ thử so với ${commit[1,8]}" scripts/check-typing-change/check.sh --ref $commit
    (( dry )) || sed -n '/đổi, cần xem/,/^---/p' build/checks/*${commit[1,8]}.log | sed '/^---/d'
  fi
  has '(Apps/DauInputMethod|Packages/DauInputMethodCore)/Sources/*' \
    && log_warn "Bản sửa phụ thuộc cách app trả lời còn cần gõ thật và dòng Typed: (docs/internal/RealRuns.md, \"Nhánh thử\")"
fi

if (( $#failed )); then log_done "Hỏng: ${(j:, :)failed}"; exit 1; fi
[[ $mode == all ]] && (( ! steps )) && { log_done "Không bước nào phải chạy cho ${commit[1,8]}"; exit 0; }
(( dry )) && { log_done "$steps bước, chưa chạy bước nào"; exit 0; }
if (( by_part )); then
  (( ran > 1 && longest )) && log_done "$ran phần đều đạt, lâu nhất: $slowest ($(log_duration $longest))" || log_done "$ran phần đều đạt"
  exit 0
fi
log_done "$steps bước đều đạt"
