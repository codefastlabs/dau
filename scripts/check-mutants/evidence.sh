#!/bin/zsh
# Which mutants need no new run (sourced by check.sh, not run).
# Side effects: none
#
# A catch rests on the code compiled (the package, the packages it depends on, the compiler), on the
# mutant, and on one suite that failed with every test file it uses. While none of them changes, a new
# run can say nothing else. EVIDENCE keeps one line per mutant and suite, columns separated by a TAB:
#   id	key of the mutant and the code	suite	key of the suite
# A line counts only while both keys are the ones of the files read now, so an old line does no harm.
#
#   evidence_read COPY PACKAGE...  reads the keys of these packages in COPY (a directory like Packages/)
#   evidence_key PACKAGE FILE OLD NEW  sets REPLY to the key of a mutant
#   evidence_of ID KEY PACKAGE     sets REPLY to a suite whose catch still stands; status 1 when none does
#   evidence_note ID KEY PACKAGE LOG  writes a line for every suite that failed in LOG
# evidence_read also sets caught_by: mutant → the test files that caught it last, whether that catch
# still stands or not. They say where to look first, never what the verdict is.
# The caller sets `evidence`, the path of the file.

typeset -gA code_key suite_key evidence_lines caught_by

# A test file may use what another one declares, at its top level or in an extension there, and does not
# keep private. Any mention of such a name counts, so a file is asked for too often rather than missed.
suites_using_suites() { # test file... -> "file TAB other file it uses" per line
  awk '
    function note(line, n) { sub(/[^A-Za-z0-9_].*$/, "", line); if (line != "") { owners[line] = owners[line] " " FILENAME } }
    { text[FILENAME] = text[FILENAME] "\n" $0 }
    /^extension / { inside = 1 }
    /^}/ { inside = 0 }
    match($0, /^(@[A-Za-z]+ |final |public )*(struct|class|enum|actor|protocol|func|let|var|typealias) /) { note(substr($0, RSTART + RLENGTH)) }
    inside && !/^    ([a-z@]+ )*(file)?private / && match($0, /^    ([a-z@]+ )*(func|let|var) /) { note(substr($0, RSTART + RLENGTH)) }
    END {
      for (f in text) {
        n = split(text[f], words, /[^A-Za-z0-9_]+/)
        split("", used)
        for (i = 1; i <= n; i++) if (words[i] in owners) {
          m = split(owners[words[i]], from, " ")
          for (j = 1; j <= m; j++) if (from[j] != f) used[from[j]] = 1
        }
        for (o in used) print f "\t" o
      }
    }' "$@"
}

evidence_read() { # copy package...
  setopt local_options extended_glob
  local copy=$1 compiler p d file other hash
  local -a packages sources suites waiting
  shift
  compiler=$(swift --version 2>/dev/null | md5 -q)
  for p in "$@"; do
    packages=($p) waiting=($p)
    while (( $#waiting )); do
      d=$waiting[1]; shift waiting
      for other in ${(f)"$(sed -nE 's/.*package\(path: *"\.\.\/([^"]+)".*/\1/p' $copy/$d/Package.swift 2>/dev/null)"}; do
        (( ${packages[(Ie)$other]} )) || packages+=($other) waiting+=($other)
      done
    done
    sources=($copy/${^packages}/Package.swift(N.) $copy/${^packages}/Sources/**/*(N.) $copy/$p/Tests/**/*~*Tests.swift(N.))
    code_key[$p]=$({ print -r -- $compiler; (cd $copy && md5 -r -- ${sources#$copy/}) } | md5 -q)

    local -A hash_of=() uses=()
    suites=($copy/$p/Tests/**/*Tests.swift(N.))
    (( $#suites )) || continue
    while read -r hash file; do hash_of[$file]=$hash; done < <(cd $copy && md5 -r -- ${suites#$copy/})
    while IFS=$'\t' read -r file other; do uses[$file]+=" $other"; done < <(cd $copy && suites_using_suites ${suites#$copy/})
    for file in ${suites#$copy/}; do
      # What it reads of the clock or of other files of the repository is in no key.
      grep -qE '#filePath|ContinuousClock|SuspendingClock|DispatchTime|mach_absolute_time' $copy/$file && continue
      local -a all=($file); waiting=($file)
      while (( $#waiting )); do
        d=$waiting[1]; shift waiting
        for other in ${=uses[$d]:-}; do (( ${all[(Ie)$other]} )) || { all+=($other); waiting+=($other) }; done
      done
      hash=''
      for d in $file ${(o)all:#$file}; do hash+=" $hash_of[$d]"; done
      suite_key[$p/${file:t}]=$(md5 -qs "$hash")
    done
  done
  local -A last_key=()
  evidence_lines=() caught_by=()
  [[ -f $evidence ]] || return 0
  while IFS=$'\t' read -r p d file hash; do
    evidence_lines[$p:$d]+=" $file:$hash"
    [[ ${last_key[$p]:-} == $d ]] || { last_key[$p]=$d; caught_by[$p]='' }
    caught_by[$p]+=" $file"
  done < $evidence
}

evidence_key() { REPLY=$(md5 -qs "$2"$'\x1f'"$3"$'\x1f'"$4"$'\x1f'"$code_key[$1]"); }   # package file old new

evidence_of() { # id key package
  local line
  for line in ${=evidence_lines[$1:$2]:-}; do
    REPLY=${line%%:*}
    [[ -n ${suite_key[$3/$REPLY]:-} && ${line#*:} == $suite_key[$3/$REPLY] ]] && return 0
  done
  return 1
}

evidence_note() { # id key package log
  local suite
  for suite in ${(fu)"$(sed $'s/\x1b\\[[0-9;]*m//g' $4 | grep -oE 'recorded an issue.* at [A-Za-z0-9_]+\.swift:[0-9]+' | sed -E 's/.* at (.*):[0-9]+/\1/')"}; do
    [[ -n ${suite_key[$3/$suite]:-} ]] || continue
    [[ " ${evidence_lines[$1:$2]:-} " == *" $suite:$suite_key[$3/$suite] "* ]] && continue
    evidence_lines[$1:$2]+=" $suite:$suite_key[$3/$suite]"
    print -r -- "$1"$'\t'"$2"$'\t'"$suite"$'\t'"$suite_key[$3/$suite]" >> $evidence
  done
}
