#!/usr/bin/env bash
# Usage: compile-check.test.sh [compile-check.sh]. Runs the hook in a throwaway game with a fake Unity CLI.
H="${1:-$(dirname "$0")/compile-check.sh}"; H="$(cd "$(dirname "$H")" && pwd)/$(basename "$H")"   # the checks below change folder
fails=0; T=$(mktemp -d "${TMPDIR:-/tmp}/tai hook ñ.XXXXXX"); T=$(cd "$T" && pwd -P)   # macOS temp folders are links, and git names the real one
mkdir -p "$T/bin" "$T/game/Assets/Game/Player" "$T/other"
export FAKE_LOG="$T/log"; : > "$FAKE_LOG"
cat > "$T/bin/unity" <<'X'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_LOG"
case "$*" in
  "command editor status"*) [ "$FAKE_EDITOR" = closed ] && { echo "Error: No Pipeline instance found" >&2; exit 5; }
    printf 'status: ready\nplayMode: %s\n' "$FAKE_EDITOR" ;;
  recompile*) [ "$FAKE_CODE" = broken ] && { echo "Assets/Game/Player/A.cs(3,1): error CS1002: ; expected"; exit 1; }; echo ok ;;
  "command script recompile_status"*)
    case "$FAKE_CODE" in broken) printf 'status: completed\nfailed: true\n' ;; slow) printf 'status: compiling\nfailed: false\n' ;; *) printf 'status: completed\nfailed: false\n' ;; esac ;;
esac
X
chmod +x "$T/bin/unity"; A="$T/game/Assets/Game/Player/A.cs"
( cd "$T/game" && git init -q -b main . && printf '**Game folder:** `Assets/Game/`\n' > AGENTS.md ); ( cd "$T/other" && git init -q -b main . )
# check <what> <exit code> <compiles> <editor> <code> [session] [background tasks] [folder] [PATH]
check() {
  : > "$FAKE_LOG"
  printf '{"session_id":"%s","hook_event_name":"Stop","stop_hook_active":false,"background_tasks":[%s]}' "${6:-s1}" "${7:-}" |
    ( cd /; FAKE_EDITOR="$4" FAKE_CODE="$5" CLAUDE_PROJECT_DIR="${8:-$T/game}" PATH="${9:-$T/bin:/usr/bin:/bin}" bash "$H" >/dev/null 2>"$T/err" ); local got=$?
  local n; n=$(grep -c '^recompile' "$FAKE_LOG")
  if [ "$got $n" = "$2 $3" ]; then echo "ok   $1"; else echo "FAIL $1: expected exit $2 and $3 compile(s), got exit $got and $n"; fails=$((fails+1)); fi
  if grep -v -- "--project-path $T/game" "$FAKE_LOG" | grep -q .; then echo "FAIL $1: a Unity command didn't name the project"; fails=$((fails+1)); fi
}
echo v1 > "$A"
check "not a tai-unity game: finishes"                      0 0 stopped good s1 "" "$T/other"
check "no Unity CLI: finishes"                              0 0 stopped good s1 "" "" /usr/bin:/bin
check "editor closed: finishes"                             0 0 closed  good
check "game in Play mode: finishes without compiling"       0 0 playing good
check "game paused: finishes without compiling"             0 0 paused  good
check "a helper agent is still writing: finishes"           0 0 stopped broken s1 '{"id":"a","type":"subagent","status":"running"}'
check "a background shell command doesn't skip the check"   0 1 stopped good   s1 '{"id":"b","type":"shell","status":"running"}'
check "same code again: no second compile"                  0 0 stopped good
echo v2 > "$A"
check "broken code: sent back to work"                      2 1 stopped broken
if grep -q 'A.cs(3,1): error CS1002' "$T/err"; then echo "ok   and it gets the errors"; else echo "FAIL and it gets the errors"; fails=$((fails+1)); fi
check "same errors, same session: not trapped"              0 0 stopped broken
check "same errors, another session: it's told too"         2 1 stopped broken s2
echo v3 > "$A"
check "another try, still broken: sent back again"          2 1 stopped broken
echo v4 > "$A"
check "fixed: finishes"                                     0 1 stopped good
check "from a subfolder: same answer"                       0 0 stopped good s1 "" "$T/game/Assets/Game"
rm "$A"
check "a deleted script counts as a change"                 0 1 stopped good
echo v5 > "$A"
check "Unity too slow to answer: finishes"                  0 1 stopped slow
check "and the next time it checks again"                   2 1 stopped broken
echo; [ $fails = 0 ] && echo "ALL GOOD" || echo "$fails failed"; rm -rf "$T"; exit $fails
