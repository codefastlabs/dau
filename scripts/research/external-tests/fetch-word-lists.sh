#!/bin/zsh
# Fetch the word lists of other Vietnamese input methods, normalized, for sweeping the engine over large dictionaries.
# Side effects: builds, network, writes repo files
#
# Usage: scripts/research/external-tests/fetch-word-lists.sh
#   Takes no argument but -h: a bare run does the whole job.
#   Exit status: 0 done; 1 a download failed or the English list's SHA-256 differs; 2 a bad call.
#
# Downloads each file below at its pinned commit from raw.githubusercontent.com (network), then
# normalizes it with word_lists.py (python3 -I; NFC, original order, duplicates and blank lines dropped).
# Writes:
#   docs/internal/research/external-test-inputs/word-lists/<name>.txt   the two Vietnamese lists (committed)
#   build/word-lists/english-100k.txt   the English list, verbatim, SHA-256 checked (git-ignored)
# The English list is not committed: its upstream provenance is not stated in its repository.
# With the pinned commits it re-creates the committed lists byte for byte
# (git diff --stat docs/internal/research/external-test-inputs/word-lists is empty afterwards).
# Sources, licences and attribution: docs/internal/research/external-test-inputs/NOTICE.md.
set -euo pipefail
here=${0:A:h}
root=${0:A:h:h:h:h}
source "${0:A:h:h:h}/lib/log.sh"
source "${0:A:h:h:h}/lib/args.sh"
while (( $# )); do
  case $1 in
    -h|--help) arg_help ;;
    *)         arg_unknown "$1" ;;
  esac
done

out=$root/docs/internal/research/external-test-inputs/word-lists
english_out=$root/build/word-lists/english-100k.txt
english_sha=92a1379beb9399073a2b19b1d7b22bf90384f63baa9e4dde921fc540e70106c7
raw=$root/build/word-lists/raw
raw_base=https://raw.githubusercontent.com
mkdir -p $out $raw ${english_out:h}

# name repo commit file
sources=(
  vi-rs-all-syllables        zerox-dg/vi-rs              192e246d37e83094a1228e798b160f3cee14c879 testdata/all_syllables.txt
  gonhanh-vietnamese-22k     khaphanspace/gonhanh.org    1edca56dd5acac3bfc76c8a2d8092221e650c37c core/tests/data/vietnamese_22k.txt
)
gonhanh_commit=1edca56dd5acac3bfc76c8a2d8092221e650c37c

download() { # url file
  curl -fsSL --retry 3 --max-time 120 -o $2 $1 || log_die "Tải không được: $1"
}

facts=()
for name repo sha file in $sources; do
  log_step "$name $sha"
  download $raw_base/$repo/$sha/$file $raw/$name.raw
  stats=$(python3 -I $here/word_lists.py $raw/$name.raw $out/$name.txt)
  facts+=("$name: ${(j:/:)${=stats}} (dòng vào/dòng NFC đổi/dòng trống/dòng còn lại)")
done

log_step "english-100k $gonhanh_commit"
download $raw_base/khaphanspace/gonhanh.org/$gonhanh_commit/core/tests/data/english_100k.txt $english_out.part
actual=$(shasum -a 256 $english_out.part | cut -d' ' -f1)
if [[ $actual != $english_sha ]]; then
  rm -f $english_out.part
  log_die "SHA-256 của english_100k.txt khác bản đã ghim: $actual (cần $english_sha)"
fi
mv $english_out.part $english_out
log_ok "english-100k.txt đúng SHA-256 đã ghim"

log_facts "${facts[@]}" "english: ${english_out#$root/}" "check: git status --short docs/internal/research/external-test-inputs/word-lists"
log_done "Đã tạo 2 danh sách từ tiếng Việt và tải danh sách tiếng Anh"
log_hint "So với bản đã commit: git diff --stat docs/internal/research/external-test-inputs/word-lists"
