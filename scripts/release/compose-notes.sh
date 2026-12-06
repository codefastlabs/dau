#!/bin/zsh
# Composes the notes of a release from its notes file: the GitHub release body (Markdown) or the Sparkle update dialog text (HTML), or checks that the file is there.
# Side effects: none (reads scripts/release/notes/ and git tags; prints to stdout)
# The notes of a version are written by hand in scripts/release/notes/<version>.md (version = the tag
# without "v"): a leading HTML comment, then the sections "## Tiếng Việt" and "## English", each with
# only "- " bullets of plain text, and optionally "## Giới hạn đã biết" and "## Known limits" in the
# same form (both or neither). Vietnamese comes first everywhere (D41). What the releaser writes and from which commits:
# docs/internal/Releasing.md, "Đường beta".
#
# Usage:
#   scripts/release/compose-notes.sh <tag> --check
#   scripts/release/compose-notes.sh <tag> --markdown [--notarized]
#   scripts/release/compose-notes.sh <tag> --html
#     --check      fails (exit 1) when the notes file is missing, a language has no bullet, or the
#                  known limits are in one language only.
#     --markdown   the release body: release-notes-template.md with the bullets of the notes file
#                  (the known limits left out when the file has none), the Gatekeeper part kept only
#                  without --notarized (D6), and the link "Full Changelog" from the previous v* tag
#                  (left out when there is none). build-release.sh and promote-release.sh use it.
#     --html       an HTML fragment (no DOCTYPE, no body) for the item of the appcast: Vietnamese
#                  first under "Có gì mới" and "Giới hạn đã biết", then English under "What's new"
#                  and "Known limits". generate_appcast embeds a .html file named like the DMG as the
#                  <description> of the new item.
# Exit status: 0 done; 1 the notes are missing or incomplete; 2 bad usage.

set -euo pipefail
source "${${(%):-%x}:A:h:h}/lib/log.sh"
DAU_ROOT=${${(%):-%x}:A:h:h:h}

tag="" mode="" notarized=0
while (( $# )); do
  case $1 in
    --check)     mode=check; shift ;;
    --markdown)  mode=markdown; shift ;;
    --html)      mode=html; shift ;;
    --notarized) notarized=1; shift ;;
    -h|--help)   log_usage "${(%):-%x}"; exit 0 ;;
    -*)          log_die 2 "Tuỳ chọn lạ: $1" ;;
    *)           [[ -z $tag ]] || log_die 2 "Chỉ nhận một tag."; tag=$1; shift ;;
  esac
done
[[ $tag == v<->.<->.<->(|-beta.<->) ]] || log_die 2 "Cần một tag dạng vX.Y.Z hoặc vX.Y.Z-beta.N; nhận '${tag}'."
[[ -n $mode ]] || log_die 2 "Cần một trong --check, --markdown, --html."
(( ! notarized )) || [[ $mode == markdown ]] || log_die 2 "--notarized chỉ đi với --markdown."

file=$DAU_ROOT/scripts/release/notes/${tag#v}.md
rel=${file#$DAU_ROOT/}

# bullets FILE SECTION: the "- " lines of a "## SECTION" heading, without the dash.
bullets() {
  awk -v sec="$2" '
    /^## / { insec = ($0 == "## " sec); next }
    insec && /^- / { sub(/^- /, ""); print }
  ' "$1"
}

[[ -f $file ]] || log_die "Thiếu $rel: bản $tag cần ghi chú của bản này, viết bằng hai thứ tiếng (docs/internal/Releasing.md, \"Đường beta\")."
en=(${(f)"$(bullets "$file" English)"})
vi=(${(f)"$(bullets "$file" "Tiếng Việt")"})
(( ${#en} )) || log_die "$rel không có dòng \"- \" nào dưới \"## English\"."
(( ${#vi} )) || log_die "$rel không có dòng \"- \" nào dưới \"## Tiếng Việt\"."
en_limits=(${(f)"$(bullets "$file" "Known limits")"})
vi_limits=(${(f)"$(bullets "$file" "Giới hạn đã biết")"})
(( (${#en_limits} > 0) == (${#vi_limits} > 0) )) || log_die "$rel có giới hạn đã biết ở một thứ tiếng mà thiếu ở thứ tiếng kia (\"## Giới hạn đã biết\", \"## Known limits\")."

case $mode in
  check)
    log_ok "$rel: ${#vi} dòng tiếng Việt, ${#en} dòng tiếng Anh, ${#vi_limits} giới hạn đã biết"
    ;;

  html)
    esc() { print -r -- "${${${1//&/&amp;}//</&lt;}//>/&gt;}"; }
    list() { print "<ul>"; local b; for b in "$@"; do print -r -- "<li>$(esc "$b")</li>"; done; print "</ul>"; }
    print "<h3>Có gì mới</h3>"; list "${vi[@]}"
    (( ! ${#vi_limits} )) || { print "<h3>Giới hạn đã biết</h3>"; list "${vi_limits[@]}"; }
    print "<h3>What's new</h3>"; list "${en[@]}"
    (( ! ${#en_limits} )) || { print "<h3>Known limits</h3>"; list "${en_limits[@]}"; }
    ;;

  markdown)
    # The previous v* tag; without the tag itself (a check run before tagging) it is the latest from HEAD.
    ref=$tag; git -C "$DAU_ROOT" rev-parse --verify --quiet "$tag^{commit}" >/dev/null || ref=HEAD
    prev=$(git -C "$DAU_ROOT" describe --tags --abbrev=0 --match 'v*' "${ref}^" 2>/dev/null || true)
    [[ $prev != $tag ]] || prev=""
    changelog=""
    if [[ -n $prev ]]; then
      changelog="---"$'\n\n'"**Full Changelog**: https://github.com/codefastlabs/dau/compare/$prev...$tag"
    fi
    # Drops the template comment and the marker lines; the part between the gatekeeper markers only
    # without notarization; the notes markers become the bullets; the limits markers become a heading
    # and the bullets, or nothing.
    # The texts go through the environment: awk -v would turn backslashes and refuse newlines.
    limits_en="" limits_vi=""
    (( ! ${#en_limits} )) || limits_en=$'\n'"**Known limits of this build**"$'\n\n'${(F)${en_limits[@]/#/- }}
    (( ! ${#vi_limits} )) || limits_vi=$'\n'"**Giới hạn đã biết của bản này**"$'\n\n'${(F)${vi_limits[@]/#/- }}
    NOTES_EN=${(F)${en[@]/#/- }} NOTES_VI=${(F)${vi[@]/#/- }} LIMITS_EN=$limits_en LIMITS_VI=$limits_vi CHANGELOG=$changelog awk -v notarized=$notarized '
      /^<!-- Template/ {comment=1}
      comment {if (/-->/) comment=0; next}
      /^<!-- gatekeeper:begin -->$/ {part=1; next}
      /^<!-- gatekeeper:end -->$/ {part=0; next}
      /^<!-- notes:en -->$/ {print ENVIRON["NOTES_EN"]; next}
      /^<!-- notes:vi -->$/ {print ENVIRON["NOTES_VI"]; next}
      /^<!-- limits:en -->$/ {if (ENVIRON["LIMITS_EN"] != "") print ENVIRON["LIMITS_EN"]; next}
      /^<!-- limits:vi -->$/ {if (ENVIRON["LIMITS_VI"] != "") print ENVIRON["LIMITS_VI"]; next}
      /^<!-- changelog -->$/ {if (ENVIRON["CHANGELOG"] != "") print ENVIRON["CHANGELOG"]; next}
      !(part && notarized) {print}
    ' "$DAU_ROOT/scripts/release/release-notes-template.md"
    ;;
esac
