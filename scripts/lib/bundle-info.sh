#!/bin/zsh
# What a built or installed bundle says about its build (sourced, not run).
# Side effects: none
#
#   bundle_config BUNDLE
#       Prints Debug when the bundle is signed with get-task-allow (only Debug builds are,
#       D8), Release when it has a readable signature without it, and "cấu hình không rõ"
#       when codesign cannot read the signature. Reads only.
#   bundle_commit BUNDLE
#       Prints the commit the bundle was built from (Resources/BuildCommit.txt, written by
#       scripts/build/stamp-build-commit.sh; "+" at the end: with uncommitted changes). Prints
#       nothing and returns 1 when the bundle has none.

bundle_config() {
  local ents
  if ! ents=$(codesign -d --entitlements - --xml "$1" 2>/dev/null); then
    print -r -- "cấu hình không rõ"
  elif [[ ${ents//[[:space:]]/} == *'<key>com.apple.security.get-task-allow</key><true/>'* ]]; then
    print -r -- Debug
  else
    print -r -- Release
  fi
}

bundle_commit() {
  local file="$1/Contents/Resources/BuildCommit.txt"
  [[ -f $file ]] && print -r -- "$(<"$file")"
}
