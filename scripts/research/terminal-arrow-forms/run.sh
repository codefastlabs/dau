#!/bin/zsh
# Which form of an arrow key, sent in one write with a word, does what the real key does there.
# Side effects: builds
#
# Usage: scripts/research/terminal-arrow-forms/run.sh [--only NAME,NAME] [-h|--help]
#   --only LIST   only these programs, by the names in the table
#   -h, --help    print this text
#
# Terminal sends ESC [ A for ↑, and ESC O A once the program asks for application cursor keys
# (ESC [ ? 1 h). In underline mode Dấu sends what the key types with the word (D13) and cannot tell
# which form is asked for. Each program runs in a pseudo-terminal of its own (xterm-256color) with an
# empty folder as HOME: no app opens and no key is typed. It gets two lines, of history or of text, and
# a word, then ↑ or ← in three ways: as the real key 0.3 s after the word, in the form the program
# asked for; and in each form with the word in one write. The table says which form does what the real
# key does, for docs/internal/research/TerminalAndUnderline.md section 3. A program this Mac lacks is
# left out by name. Takes about 20 s. Output: build/terminal-arrow-forms/<time>/, one folder per case
# with what the program wrote.
# Exit status: 0 the table was printed; 2 a bad call, or KeypadKeys.swift did not build.
set -uo pipefail
zmodload zsh/zpty zsh/zselect zsh/datetime
ROOT=${0:A:h:h:h:h}
source "$ROOT/scripts/lib/log.sh"
source "$ROOT/scripts/lib/args.sh"
source "$ROOT/scripts/lib/swift-tool.sh"

ONLY=()
while (( $# )); do
  case $1 in
    --only) arg_list ONLY "$@"; shift 2 ;;
    -h|--help) arg_help ;;
    *) arg_unknown "$1" ;;
  esac
done
KEYPAD=$(dau_swift_tool keypad-keys "${0:A:h}/KeypadKeys.swift") || exit 2

# name | command | first line | second line | a word that starts the first line
PROGRAMS=(
  "zsh|/bin/zsh -i|echo mot|print hai|echo"
  "bash|/bin/bash --norc -i|echo mot|printf 'hai\\n'|echo"
  "python3|python3 -q|print(\"mot\")|str(\"hai\")|print"
  "apple-python3|/usr/bin/python3 -q|print(\"mot\")|str(\"hai\")|print"
  "node|node|console.log(\"mot\")|String(\"hai\")|console"
  "irb|irb -f|puts \"mot\"|p \"hai\"|puts"
  "vim|vim -u NONE -N|||xin"
  "pico|pico|||xin"
  "keypad|$KEYPAD|||xin"
)

OUT=$ROOT/build/terminal-arrow-forms/$(date +%Y%m%d-%H%M%S)
mkdir -p "$OUT"
CR=$'\r' ESC=$'\e'

drain() { # seconds: reads what the program writes
  local chunk; local -F end=$(( EPOCHREALTIME + $1 ))
  while (( EPOCHREALTIME < end )); do
    while zpty -r -t p chunk 2>/dev/null; do seen+=$chunk; done
    zselect -t 3  # 30 ms between two reads
  done
}
type() { zpty -w -n p "$1" 2>/dev/null; drain 0.3; }
real_form() { # prints [ or O, as the program last asked
  local on="${ESC}[?1h" off="${ESC}[?1l"
  [[ $seen == *"$on"* && ${seen##*"$on"} != *"$off"* ]] && print O || print '['
}
arrow() { # word key form: typed as asked, in one write unless the key is the real one
  if [[ $3 == real ]]; then type "$1"; form=$(real_form); type "$ESC$form$2"; else type "$1$ESC$3$2"; fi
}
plain() { sed -E $'s|\e\\[[0-9;?<>=]*[ -/]*[@-~]||g; s|\e[()=>78MO][A-Z0-9]?||g' | tr '\r' '\n'; }

run_case() { # name key form: writes the form of the real key and the result
  local seen='' form=- got dir="$OUT/$1-$2-$3" p=("${(@s:|:)LINE[$1]}")
  mkdir -p "$dir/home"
  print "PS1='$ '" > "$dir/home/.zshrc"
  zpty -b p "stty rows 24 cols 100; cd ${(q)dir}/home; exec env HOME=${(q)dir}/home ZDOTDIR=${(q)dir}/home HISTFILE= TERM=xterm-256color LC_ALL=en_US.UTF-8 $p[2]"
  drain 1.5
  case $1 in
    vim|pico)
      [[ $1 == vim ]] && type i
      type "mot${CR}hai "; arrow "$p[5]" $2 $3; type Z
      if [[ $1 == vim ]]; then type "$ESC"; type ":w! t.txt$CR"; type ":q!$CR"
      else type $'\x0f'; type "t.txt$CR"; type $'\x18'; fi
      got=${"$(<"$dir/home/t.txt")"//$'\n'/⏎} ;;
    keypad)
      arrow "$p[5]" $2 $3; drain 1.5; got=${${(M)${(f)"$(print -r -- "$seen" | plain)"}:#keys:*}#keys: } ;;
    *)
      if [[ $2 == A ]]; then
        type "$p[3]$CR"; type "$p[4]$CR"; seen+=$'\n<<<\n'; arrow "$p[5]" A $3; type "$CR"; drain 0.4
        got=$(print -r -- "${seen##*<<<}" | plain | grep -oE "^[^a-z]*(mot|hai)[^a-z]*$" | grep -oE "mot|hai" | tail -1)
      else
        arrow chao D $3; type "f$CR"; drain 0.4
        got=$(print -r -- "$seen" | plain | grep -oE "chafo|chaof" | tail -1)
      fi ;;
  esac
  zpty -d p
  print -r -- "$seen" > "$dir/output"
  print -r -- "$form	${got:-không có gì}" > "$dir/result"
}

typeset -A LINE
names=() missing=()
for p in $PROGRAMS; do
  f=("${(@s:|:)p}")
  (( $#ONLY == 0 || ${ONLY[(Ie)$f[1]]} )) || continue
  LINE[$f[1]]=$p
  if (( $+commands[${f[2]%% *}] )) || [[ -x ${f[2]%% *} ]]; then names+=($f[1]); else missing+=($f[1]); fi
done
(( $#names )) || arg_missing "--only: không có chương trình nào tên như vậy"
log_step "Thử hai dạng mũi tên ở $#names chương trình"
for name in $names; do
  for key in A D; do
    for form in real '[' O; do
      while (( ${#jobstates} >= 10 )); do zselect -t 5; done  # 50 ms: a slot of the 10
      run_case $name $key $form &
    done
  done
done
wait

verdict() { # name key form: whether it did what the real key does
  local real="$(cut -f2 "$OUT/$1-$2-real/result")" got="$(cut -f2 "$OUT/$1-$2-$3/result")"
  [[ $got == "$real" ]] && print đúng || print -r -- "sai: $got, phím thật ra $real"
}
{
  print "| Chương trình | Dạng của phím thật | ← gửi ESC [ | ← gửi ESC O | ↑ gửi ESC [ | ↑ gửi ESC O |\n|---|---|---|---|---|---|"
  for n in $names; do
    print -r -- "| $n | ESC $(cut -f1 "$OUT/$n-A-real/result") | $(verdict $n D '[') | $(verdict $n D O) | $(verdict $n A '[') | $(verdict $n A O) |"
  done
} | tee "$OUT/summary.md"
(( $#missing )) && log_warn "Máy này không có: ${(j:, :)missing}"
log_facts "evidence: $OUT"
log_done "Đã so $#names chương trình"
