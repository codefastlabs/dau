#!/bin/zsh
# Release tag shapes and the tag that follows a beta (sourced, not run).
# Side effects: as the script that sources it
# Callers: scripts/release/readiness.sh, scripts/tests/readiness-tests.sh.
#
#   release_is_tag TAG       status 0 when TAG has the shape vX.Y.Z or vX.Y.Z-beta.N
#   release_next_beta TAG    the beta after TAG on stdout (v0.1.0-beta.5 -> v0.1.0-beta.6); status 1
#                            and nothing printed when TAG is not a beta, since the version after a
#                            stable release is the releaser's choice

release_is_tag() {
  [[ $1 == v<->.<->.<->(|-beta.<->) ]]
}

release_next_beta() {
  [[ $1 == v<->.<->.<->-beta.<-> ]] || return 1
  print -r -- "${1%.*}.$(( ${1##*.} + 1 ))"
}
