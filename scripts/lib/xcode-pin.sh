#!/bin/zsh
# Compares this Mac's Xcode with the pinned one and with GitHub's runner image (sourced, not run).
# Side effects: network
#
# .xcode-version pins the Xcode that CI and releases use. A development Mac may run a newer one;
# the pin moves up once the runner image has that same build (CONTRIBUTING.md, "Chuẩn bị máy").
#
#   xcode_against_pin VERSION PINNED
#       Prints same, newer or older: VERSION relative to PINNED.
#   xcode_runner_readme WORKFLOW
#       Prints the software list of the first macOS image WORKFLOW runs on. Fails when offline.
#   xcode_on_runner VERSION BUILD < README
#       Succeeds when the image has BUILD at Xcode_VERSION.app, the path the workflows select. A beta
#       or release candidate can sit at that path with another build.
autoload -Uz is-at-least

xcode_against_pin() {
  if [[ $1 == $2 ]]; then print -r -- same
  elif is-at-least "$2" "$1"; then print -r -- newer
  else print -r -- older
  fi
}

xcode_runner_readme() {
  local label
  label=$(sed -n 's/^ *runs-on: *\([a-z]*-[0-9][0-9]*\) *$/\1/p' "$1" | head -1)
  [[ -n $label ]] || return 1
  curl -fsSL --max-time 10 \
    "https://raw.githubusercontent.com/actions/runner-images/main/images/macos/$label-arm64-Readme.md" 2>/dev/null
}

xcode_on_runner() {
  grep -F "/Applications/Xcode_$1.app" | grep -qE "^\|[^|]*\| *$2 *\|"
}
