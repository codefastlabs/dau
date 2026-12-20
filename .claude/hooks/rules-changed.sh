#!/bin/zsh
# PostToolUse hook (every tool): tells a running session or subagent which rule files changed
# on disk since it loaded them, so a rule edited mid-session applies at its next tool call.
# Side effects: none (keeps per-session snapshots under $TMPDIR/dau-rules-hook)
#
# Claude Code reads the root CLAUDE.md at launch and after /compact only, and a subagent gets
# the rules its session loaded. This hook keeps, per session and per subagent (`agent_id`),
# a copy of the rule files as that context last saw them. The first copy comes from the last
# commit before the session's first transcript entry. When the files on disk differ from the
# copy, the hook returns their diff as `additionalContext` and stores the new copy.
set -uo pipefail

input=$(cat)
session=$(jq -r '.session_id // empty' <<< "$input")
agent=$(jq -r '.agent_id // empty' <<< "$input")
transcript=$(jq -r '.transcript_path // empty' <<< "$input")
[[ -z $session ]] && exit 0

root=${CLAUDE_PROJECT_DIR:-${0:A:h:h:h}}
cd "$root" 2>/dev/null || exit 0

# The always-loaded rules, the path-scoped rule files and the subagent definitions.
files=(CLAUDE.md docs/CLAUDE.md scripts/CLAUDE.md Apps/Dau/CLAUDE.md Packages/DauEngine/CLAUDE.md Apps/DauInputMethod/CLAUDE.md
       docs/internal/RealRuns.md docs/internal/CodeConventions.md docs/internal/CodeComments.md .claude/agents/*.md(N))

state=${TMPDIR:-/tmp}/dau-rules-hook/$session
start=$state/start
seen=$state/${agent:-main}

# Copies the given revision of every rule file into a folder; "" means the working tree.
snapshot() {
  local rev=$1 dir=$2 f
  mkdir -p "$dir"
  for f in $files; do
    mkdir -p "$dir/${f:h}"
    if [[ -z $rev ]]; then
      cat "$f" > "$dir/$f" 2>/dev/null || : > "$dir/$f"
    else
      git show "$rev:$f" > "$dir/$f" 2>/dev/null || : > "$dir/$f"
    fi
  done
}

# Names and text of every rule file in a folder, so a removed or added file changes the digest.
digest() { (cd "$1" && local l=(**/*(.DNon)) && print -l $l && cat $l 2>/dev/null) | shasum | cut -d' ' -f1 }

if [[ ! -d $start ]]; then
  began=""
  [[ -r $transcript ]] && began=$(jq -r 'select(.timestamp) | .timestamp' "$transcript" 2>/dev/null | head -1)
  rev=""
  [[ -n $began ]] && rev=$(git rev-list -1 --before="$began" HEAD 2>/dev/null)
  snapshot "${rev:-HEAD}" "$start"
fi
[[ -d $seen ]] || cp -R "$start" "$seen"

# A context that just wrote a rule file already knows its new text: take that file into the
# copy without reporting it, so only edits made elsewhere come back as a diff.
tool=$(jq -r '.tool_name // empty' <<< "$input")
if [[ $tool == (Write|Edit|MultiEdit) ]]; then
  written=$(jq -r '.tool_input.file_path // empty' <<< "$input")
  written=${written#$root/}
  if (( ${files[(Ie)$written]} )); then
    mkdir -p "$seen/${written:h}"
    cat "$written" > "$seen/$written" 2>/dev/null
  fi
fi

live=(${^files}(N.))
now=$( (print -l ${(on)live}; cat ${(on)live} 2>/dev/null) | shasum | cut -d' ' -f1)
[[ $now == $(digest "$seen") ]] && exit 0

current=$state/current.$$
snapshot "" "$current"
changed=$(cd "$state" && git diff --no-index --name-only --diff-filter=AM "${seen:t}" "${current:t}" 2>/dev/null \
  | sed -e "s#^${current:t}/##" -e "s#^${seen:t}/##" | sort -u)
# A removed file is named, not printed: its old text no longer applies anyway.
removed=$(cd "$state" && git diff --no-index --name-status --diff-filter=D "${seen:t}" "${current:t}" 2>/dev/null \
  | cut -f2 | sed -e "s#^${seen:t}/##" | sort -u)
changes=$(cd "$state" && git diff --no-index --no-color -U0 --diff-filter=AM "${seen:t}" "${current:t}" 2>/dev/null \
  | grep -v '^diff --git\|^index \|^--- \|^new file mode' \
  | sed -e "s#^+++ b/${current:t}/#== #")
[[ -n $removed ]] && changes="== removed, no longer apply: ${(j:, :)${(f)removed}}
$changes"
changed=$(print -l ${(f)changed} ${(f)removed})
rm -rf "$seen"
mv "$current" "$seen"
[[ -z $changed ]] && exit 0

# Claude Code moves a long hook context into a file and shows only its start, so the diff
# stays short; past the limit the agent reads the changed files instead.
limit=6000
if (( ${#changes} > limit )); then
  changes="${changes[1,limit]}
[cut at $limit characters: read the changed files above in full before your next step]"
fi

note="Rule files changed on disk after this context loaded them: ${(j:, :)${(f)changed}}. Lines with + are the current rule and apply from now on; lines with - no longer apply. A line '== <file>' starts each file; each @@ header gives its line numbers.

$changes"
jq -n --arg ctx "$note" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $ctx}}'
