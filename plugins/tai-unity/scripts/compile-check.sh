#!/usr/bin/env bash
# Stop hook (hooks/hooks.json): Claude can't finish while the game's C# has compile errors.
# Exit 0 lets it finish. Exit 2 sends it back to work with the errors.
# The same errors are reported once per session, so errors that aren't Claude's to fix can't trap it.
set -uo pipefail

input=$(cat)
# A helper agent is still writing code. This runs again when the main session finishes after it.
grep -Eq '"type" *: *"(subagent|workflow|teammate)"' <<< "$input" && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
grep -q 'Game folder:\*\*' AGENTS.md 2>/dev/null || exit 0
command -v unity >/dev/null || exit 0

# Nothing to do when this exact code already compiled, or this session already got its errors.
session=$(sed -n 's/.*"session_id" *: *"\([^"]*\)".*/\1/p' <<< "$input" | head -1)
seen="$(git rev-parse --absolute-git-dir)/tai-unity-compiled"
code=$(find Assets Packages \( -name '*.cs' -o -name '*.asmdef' \) -type f -exec shasum {} + 2>/dev/null | sort | shasum | cut -d' ' -f1)
grep -qxF -e "clean $code" -e "reported $session $code" "$seen" 2>/dev/null && exit 0

# --project-path matters: without it the CLI can answer for another open editor.
# Never while the user is playing: a compile would wait for the game to stop, or stop it.
state=$(unity command editor status --project-path "$root" 2>/dev/null) || exit 0
grep -qx 'playMode: stopped' <<< "$state" || exit 0

errors=$(unity recompile --project-path "$root" --timeout 90 2>&1)
result=$(unity command script recompile_status --project-path "$root" 2>/dev/null) || exit 0
grep -Eqx 'status: (completed|up_to_date)' <<< "$result" || exit 0    # no answer in time isn't a compile error
if grep -qx 'failed: false' <<< "$result"; then
  echo "clean $code" > "$seen"
  exit 0
fi

echo "reported $session $code" >> "$seen"
{
  echo "The game doesn't compile. Fix these errors before you finish. If they come from someone else's unfinished work, leave them and tell the user."
  head -c 4000 <<< "$errors"
} >&2
exit 2
