# Part of load/run.sh and load/heavy.sh, sourced by them, never run alone: reading numbers out of a perf-report.sh output.
# Side effects: none

# Value of metric $2 in perf-report output $1 ("-" when absent): the count, or for a
# p50/p99 row the field named $3.
metric() {
  local line
  line="$(grep -E "^  $2 " "$1" 2>/dev/null | head -1)"
  [[ -n "$line" ]] || { print -r -- "-"; return; }
  if [[ -n "${3:-}" ]]; then
    print -r -- "${${line#*$3=}%% *}"
  else
    print -r -- "${${(z)line}[2]}"
  fi
}
sum() { # numbers or "-": their sum, "-" if all are "-"
  local total=0 any=0 v
  for v in "$@"; do [[ $v == - ]] || { (( total += v )); any=1; }; done
  (( any )) && print -r -- $total || print -r -- "-"
}
