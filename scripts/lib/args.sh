#!/bin/zsh
# Command-line arguments shared by every script (sourced, not run, after log.sh): every bad call
# stops the same way, with one message and exit 2. The convention lives in scripts/README.md,
# "Tham số".
# Side effects: none
#
#   arg_help            prints the calling script's header (log_usage) and exits 0
#   arg_value "$@"      $1 is a flag: stops with exit 2 unless a value follows it. A value that
#                       starts with "--", or is "-h", is a forgotten value, not a value. The
#                       caller then reads $2 and shifts 2
#   arg_int "$@"        arg_value, and the value is a whole number (0 or more)
#   arg_list NAME "$@"  arg_value, then splits the comma-separated value into the array NAME
#                       (empty items dropped)
#   arg_unknown ARG     stops with exit 2: "Tham số không hợp lệ: ARG"
#   arg_conflict A B    stops with exit 2: flags A and B do not go together
#   arg_mode NAME MODE  sets NAME to MODE, for flags that each choose one mode of a script (--MODE);
#                       stops with exit 2 when NAME already holds another mode
#   arg_missing TEXT    stops with exit 2: TEXT says what the call lacks
#
# Each message ends with a pointer to the script's --help. In a script:
#
#   while (( $# )); do
#     case $1 in
#       --runs)    arg_int "$@"; runs=$2; shift 2 ;;
#       --apps)    arg_list apps "$@"; shift 2 ;;
#       --dry-run) dry=1; shift ;;
#       -h|--help) arg_help ;;
#       *)         arg_unknown "$1" ;;
#     esac
#   done

# The script that sourced this file, resolved now: scripts may cd later.
typeset -g _arg_script=${ZSH_ARGZERO:A}

_arg_stop() { # text
  log_die 2 "$1 (xem ${ZSH_ARGZERO} --help)"
}

arg_help() {
  log_usage "$_arg_script"
  exit 0
}

arg_value() { # flag [value ...]
  (( $# >= 2 )) || _arg_stop "$1 cần một giá trị"
  [[ $2 == --* || $2 == -h ]] && _arg_stop "$1 cần một giá trị, nhận $2"
  return 0
}

arg_int() { # flag [value ...]
  arg_value "$@"
  [[ $2 == <-> ]] || _arg_stop "$1 cần một số nguyên, nhận '$2'"
}

arg_list() { # name flag [value ...]
  local name=$1; shift
  arg_value "$@"
  set -A $name ${(s:,:)2}
}

arg_unknown() { # arg
  _arg_stop "Tham số không hợp lệ: $1"
}

arg_conflict() { # flag flag
  _arg_stop "$1 và $2 không đi cùng nhau"
}

arg_mode() { # name mode
  [[ -z ${(P)1} || ${(P)1} == $2 ]] || arg_conflict "--${(P)1}" "--$2"
  : ${(P)1::=$2}
}

arg_missing() { # text
  _arg_stop "$1"
}
