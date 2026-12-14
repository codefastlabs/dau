#!/bin/zsh
# PreToolUse hook (Bash): runs scripts/check-comments/check.sh before a `git commit`.
# Side effects: none
#
# Any non-zero exit of check.sh blocks the call (exit 2, its output on stderr): a failure (1) and a
# bad call or a git error (2) alike, so a broken check never passes silently. Warnings let the commit
# through and reach the agent as context (additionalContext, and stderr). The commit's own diff is
# checked: the index, or with `git commit [--only] <paths>` (--paths) and `git commit -a` (--worktree)
# the working tree against HEAD. A path with a comma cannot go in a --paths list: --worktree then.
set -uo pipefail
setopt extendedglob

cmd=$(jq -r '.tool_input.command // empty' <<< "$(cat)")
[[ -z $cmd ]] && exit 0
root=${CLAUDE_PROJECT_DIR:-${0:A:h:h:h}}
check=$root/scripts/check-comments/check.sh
[[ -x $check ]] || exit 0

# Options of `git commit` that take a value as the next word.
valued=(-m -F -C -c -t -u --message --file --author --date --fixup --squash --reuse-message
  --reedit-message --template --cleanup --untracked-files --pathspec-from-file)
found=0 all=0 paths=()
for seg in ${(f)${cmd//(\&\&|\|\||[;|\&()])/$'\n'}}; do
  words=(${(Q)${(z)seg}})
  [[ $words[1] == git ]] || continue
  shift words
  while (( $#words )) && [[ $words[1] == -* ]]; do   # git's own options (-C dir, -c k=v)
    [[ $words[1] == (-C|-c) ]] && shift words
    shift words
  done
  [[ $words[1] == commit ]] || continue
  shift words; found=1
  while (( $#words )); do
    w=$words[1]; shift words
    if [[ $w == -- ]]; then paths+=($words); break
    elif [[ $w == --all ]]; then all=1
    elif [[ $w == -[a-zA-Z]## ]]; then   # a cluster such as -am: a means all, a last m/F/C/c/t takes a value
      [[ $w == *a* ]] && all=1
      [[ $w == *[mFCct] ]] && shift words
    elif (( ${valued[(Ie)$w]} )); then shift words
    elif [[ $w == -* ]]; then :
    else paths+=($w)
    fi
  done
done
(( found )) || exit 0

args=()
if (( $#paths )) && [[ $paths != *,* ]]; then args=(--paths ${(j:,:)paths})
elif (( $#paths || all )); then args=(--worktree); fi
out=$(cd "$root" && DAU_OUTPUT=agent $check $args 2>&1)
rc=$?
case $rc in
  0) ;;
  *) print -r -- "$out" >&2; exit 2 ;;
esac
if [[ $out == *'==> warn'* ]]; then
  print -r -- "$out" >&2
  jq -n --arg c "check-comments: cảnh báo về comment trong commit này (không chặn):"$'\n'"$out" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $c}}'
fi
exit 0
