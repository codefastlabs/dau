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
#   --all       every part of the last commit, as CI does and with every mutant; a part whose files
#               are the ones it last passed with is skipped. The pre-push hook wants this before main
#   --passed    run nothing: exit 0 when every part has passed for the commit, 1 and name the
#               others when not
#   --dry-run   print the steps, run none
#   -h, --help  print this text
# Environment: DAU_CHECK_ROOT is the repository to look at (scripts/tests/dev-check-tests.sh).
#
# One step runs at a time, so the Mac stays usable. What passed is kept in build/checks/passed of the
# main checkout, by the git hash of the files the part reads: every worktree reads and writes that
# one file, so removing a worktree loses no result.
# Exit status: 0 every step passed; 1 at least one failed; 2 a bad call.
set -uo pipefail
setopt extended_glob
root=${DAU_CHECK_ROOT:-${0:A:h:h:h}}
source ${0:A:h:h}/lib/log.sh
source ${0:A:h:h}/lib/args.sh
source ${0:A:h:h}/lib/swift-testing.sh

ref=HEAD mode='' dry=0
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
typeset -A inputs=(
  static  "Packages Apps Resources scripts .githooks .claude/hooks .swift-format"
  tests   "Packages Apps/Dau $sentences"
  scripts "scripts .githooks .claude/hooks"
  xcode   "Packages Apps Resources project.yml"
  mutants "Packages/DauEngine Packages/DauShared Packages/DauInputMethodCore scripts/check-mutants"
)
git_dir=$(git rev-parse --path-format=absolute --git-common-dir)
passed=${git_dir:h}/build/checks/passed
key_of() { print -r -- "$1 $(git ls-tree $commit -- ${=inputs[$1]} | git hash-object --stdin)"; }  # part
has_passed() { [[ -f $passed ]] && grep -qxF -- "$(key_of $1)" $passed; }                             # part

if [[ $mode == passed ]]; then
  missing=()
  for p in $parts; do has_passed $p || missing+=($p); done
  (( $#missing )) || { log_done "Mọi phần đã đạt cho ${commit[1,8]}"; exit 0; }
  log_error "Chưa chạy đủ cho ${commit[1,8]}: ${(j:, :)missing}"
  log_hint "scripts/dev/check.sh --all"
  exit 1
fi

typeset -i steps=0
failed=()
step() { # title command...
  local title=$1 began=$SECONDS; shift
  steps+=1
  if (( dry )); then log_detail "$title: $*"; return 0; fi
  mkdir -p build/checks
  local log=build/checks/${${title//[^a-zA-Z0-9]##/-}%-}.log
  if "$@" > $log 2>&1 < /dev/null; then   # a step that reads the keyboard would wait for ever
    log_ok "$title · $(( SECONDS - began )) giây"
  else
    failed+=("$title")
    log_error "$title · $(( SECONDS - began )) giây"
    sed $'s/\x1b\\[[0-9;]*m//g' $log | grep -E '✗|✘|error:|→' | head -8 | cut -c1-200 | sed 's/^/      /'
    log_hint "$root/$log"
    return 1
  fi
}
swift_tests() { step "test $1" swift test --package-path $2; }
xcode_build() { # configuration extra-setting...
  local configuration=$1; shift
  step "Xcode $configuration" xcodebuild build -project Dau.xcodeproj -scheme Dau -configuration $configuration \
    -destination 'generic/platform=macOS' -derivedDataPath build/DerivedData "$@" CODE_SIGNING_ALLOWED=NO -quiet
}

if [[ $mode == all ]]; then
  log_step "Kiểm đủ ${commit[1,8]} trước khi push"
  for p in $parts; do
    if has_passed $p; then log_detail "$p: đã đạt với đúng nội dung này, bỏ qua"; continue; fi
    before=$#failed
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
        step "mutants" scripts/check-mutants/check.sh --recheck 5 ;;
    esac
    (( dry || $#failed > before )) && continue
    if [[ -n $(git status --porcelain -- ${=inputs[$p]}) ]]; then
      log_warn "$p: có thay đổi chưa commit nên không ghi là đã đạt"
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
(( dry )) && { log_done "$steps bước, chưa chạy bước nào"; exit 0; }
log_done "$steps bước đều đạt"
