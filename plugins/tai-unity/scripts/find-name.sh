#!/usr/bin/env bash
# Is a name taken? Searches the Names table of every feature README, and Docs/GAME.md, for a word or phrase.
#   find-name.sh <word or phrase> [--game Assets/<GameName>]
# Matches whole words, ignoring case, in both the names and the "never call it" words.
# Exit code: 0 when the name is free, 1 when it's taken.
set -euo pipefail

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }

game=""
word=""
while [ $# -gt 0 ]; do
  case "$1" in
    --game) game="${2:-}"; shift 2 || { usage >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    *) word="${word:+$word }$1"; shift ;;
  esac
done
if [ -z "$word" ]; then
  usage >&2
  exit 2
fi

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root"

if [ -z "$game" ] && [ -f AGENTS.md ]; then
  game=$(grep -m1 -o 'Game folder:\*\* `[^`]*`' AGENTS.md | sed 's/.*`\(.*\)`/\1/' || true)
fi
game="${game%/}"

files=()
if [ -n "$game" ] && [ -d "$game" ]; then
  for readme in "$game"/*/README.md; do
    [ -f "$readme" ] && files+=("$readme")
  done
fi
[ -f Docs/GAME.md ] && files+=("Docs/GAME.md")
if [ ${#files[@]} -eq 0 ]; then
  echo "No feature READMEs or Docs/GAME.md found. Pass --game Assets/<GameName>, or set **Game folder:** in AGENTS.md." >&2
  exit 2
fi

matches=$(awk -v w="$(printf '%s' "$word" | tr '[:upper:]' '[:lower:]')" '
  function has_word(s, w,    i, start, pre, post) {
    start = 1
    while ((i = index(substr(s, start), w)) > 0) {
      i = i + start - 1
      pre = (i == 1) ? "" : substr(s, i - 1, 1)
      post = substr(s, i + length(w), 1)
      if (pre !~ /[a-z0-9]/ && post !~ /[a-z0-9]/) return 1
      start = i + 1
    }
    return 0
  }
  FNR == 1 { names = 0 }
  /^## / { names = ($0 ~ /^## Names/) ; next }
  names && /^\|/ {
    line = tolower($0)
    if (line ~ /^\|[ :|-]*$/) next
    if (line ~ /never call it/) next
    if (has_word(line, w)) print FILENAME ":" FNR ": " $0
  }
' "${files[@]}")

if [ -z "$matches" ]; then
  echo "'$word' is free."
  exit 0
fi
echo "'$word' is taken:"
printf '%s\n' "$matches" | sed 's/^/  /'
exit 1
