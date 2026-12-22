#!/usr/bin/env bash
# Checks feature-changes.sh in throwaway git repos: the user's unfinished files are never staged, stashed or lost.
#   feature-changes.test.sh [path to the script]    default: the feature-changes.sh next to this file
# Every case has its own repo, and they all run at the same time. Exit code: 0 when everything passes.
set -uo pipefail
export LC_ALL=C

here=$(cd "$(dirname "$0")" && pwd)
script="${1:-$here/feature-changes.sh}"
case "$script" in /*) ;; *) script="$PWD/$script" ;; esac
all=$(mktemp -d "${TMPDIR:-/tmp}/tai-unity-test.XXXXXX")
trap 'rm -rf "$all"' EXIT
G=Assets/Game

# --- Helpers ---

run() { /bin/bash "$script" "$@" 2>&1; }
quiet() { run "$@" > /dev/null; }
check() { # name, expected, got
  if [ "$2" = "$3" ]; then echo "ok   $1"; else printf 'FAIL %s\n       expected: %s\n       got:      %s\n' "$1" "$2" "$3"; fi
}
says() { case "$2" in *"$1"*) echo yes ;; *) echo no ;; esac; }
staged() { git diff --cached --name-only --no-renames -z | tr '\0' '\n' | sort | paste -s -d '|' -; }
changed() { git -c core.quotepath=false status --porcelain --untracked-files=all | sed 's/"//g' | sort | paste -s -d '|' -; }
stashed() { git -c core.quotepath=false stash show --include-untracked --no-renames --name-only 'stash@{0}' 2>/dev/null | sort | paste -s -d '|' -; }

new_repo() {
  git init -q -b main . && git config user.email t@example.com && git config user.name t
  mkdir -p $G/Player $G/Room $G/Bootstrap $G/Scenes Docs/Plans
  printf '**Game folder:** `Assets/Game/`\n' > AGENTS.md
  echo a > $G/Player/A.cs
  echo 'speed: 1' > "$G/Player/Player Config.asset"
  echo old > $G/Room/Old.cs
  echo moved > $G/Room/Moved.cs
  echo todo > Docs/TODO.md
  echo map > Docs/MAP.md
  git add -A && git commit -qm base
}
user_work() { # what the user had unfinished before the task
  echo mine >> Docs/TODO.md
  mkdir -p output && echo art > "output/ñandú art.png"
  echo 'speed: 7' > "$G/Player/Player Config.asset"
}

# --- Cases ---

case_build() { # a whole task: it stops halfway, goes on, and commits per feature
  user_work
  check "start counts the user's files" yes "$(says '3 file(s) were already changed' "$(run --start 'build 001')")"
  echo a2 > $G/Player/A.cs
  echo n > "$G/Room/New Café.cs"
  rm $G/Room/Old.cs
  check "resumed: the same name keeps the first list" yes "$(says 'kept its first list' "$(run --start 'build 001')")"
  git mv $G/Room/Moved.cs $G/Room/Renamed.cs
  echo map2 > Docs/MAP.md
  echo p > Docs/Plans/001-x.md
  mkdir Mockups && echo k > Mockups/ice.png # the user drops a new file while the task runs
  out=$(run)
  check "list: the user's files are only counted" "yes no no" "$(says 'left alone: 3 file(s)' "$out") $(says TODO.md "$out") $(says 'Player Config' "$out")"
  check "list: Bootstrap comes last" "Player (1)|Room (4)|Bootstrap (2)" "$(grep -E '^[A-Za-z]+ \([0-9]+\)$' <<< "$out" | paste -s -d '|' -)"
  quiet --add Player; check "Player: the task's file, not the number the user tuned" "$G/Player/A.cs" "$(staged)"; git commit -qm P
  quiet --add Room; check "Room: new, deleted and renamed files" "$G/Room/Moved.cs|$G/Room/New Café.cs|$G/Room/Old.cs|$G/Room/Renamed.cs" "$(staged)"; git commit -qm R
  quiet --add Bootstrap; check "Bootstrap: only MAP and the plan" "Docs/MAP.md|Docs/Plans/001-x.md" "$(staged)"; git commit -qm B
  check "after the commits, only the user's files are left" " M $G/Player/Player Config.asset| M Docs/TODO.md|?? Mockups/ice.png|?? output/ñandú art.png" "$(changed)"
}

case_night() { # a failed night item, then the next one
  user_work
  quiet --start 'night item 1'
  echo broken > $G/Player/A.cs
  mkdir -p $G/Enemies/Scripts && echo x > "$G/Enemies/Scripts/Ghost Ñ.cs" && echo m > $G/Enemies.meta
  rm $G/Room/Old.cs
  git mv $G/Room/Moved.cs $G/Room/Renamed.cs
  echo map2 > Docs/MAP.md
  quiet --stash 'night: item 1 (failed)'
  check "failed item: only the user's files are left" " M $G/Player/Player Config.asset| M Docs/TODO.md|?? output/ñandú art.png" "$(changed)"
  check "failed item: the user's text is intact" "todo mine speed: 7 art" "$(cat Docs/TODO.md "$G/Player/Player Config.asset" "output/ñandú art.png" | paste -s -d ' ' -)"
  check "failed item: no empty folder is left for Unity" no "$([ -d $G/Enemies ] && echo yes || echo no)"
  check "failed item: its work is in the stash, and nothing else" "$G/Enemies.meta|$G/Enemies/Scripts/Ghost Ñ.cs|$G/Player/A.cs|$G/Room/Moved.cs|$G/Room/Old.cs|$G/Room/Renamed.cs|Docs/MAP.md" "$(stashed)"
  quiet --start 'night item 2'
  echo n > $G/Player/Next.cs
  quiet --add Player; check "the next item works as usual" "$G/Player/Next.cs" "$(staged)"; git commit -qm P
  git stash pop -q; check "the failed work can be brought back" "x broken speed: 7" "$(cat "$G/Enemies/Scripts/Ghost Ñ.cs" $G/Player/A.cs "$G/Player/Player Config.asset" | paste -s -d ' ' -)"
}

case_both() { # files the user had changed and the task changed too
  user_work
  quiet --start T
  echo 'speed: 9' > "$G/Player/Player Config.asset"
  echo a2 > $G/Player/A.cs
  out=$(run --add Player)
  check "changed by both: never staged by itself" "$G/Player/A.cs" "$(staged)"
  check "changed by both: the script names it" yes "$(says "$G/Player/Player Config.asset" "$out")"
  quiet --stash S
  check "changed by both: not stashed either" "speed: 9 $G/Player/A.cs" "$(cat "$G/Player/Player Config.asset") $(stashed)"
}

case_moved() { # the task moves a file the user had tuned: it still holds the user's change
  user_work
  quiet --start T
  mv "$G/Player/Player Config.asset" $G/Room/Config.asset
  echo n > $G/Room/New.cs
  quiet --add Room; check "a tuned file the task moved isn't staged" "$G/Room/New.cs" "$(staged)"
}

case_moved_and_edited() {
  user_work
  quiet --start T
  git mv "$G/Player/Player Config.asset" $G/Player/Config.asset
  echo more >> $G/Player/Config.asset
  out=$(run)
  check "a tuned file renamed with git mv and edited counts as both" "yes yes" "$(says 'No changes from this task' "$out") $(says "$G/Player/Config.asset" "$out")"
}

case_two_tasks() { # a build stops halfway, a quick task runs, the build goes on
  quiet --start 'build 001'
  echo n > $G/Room/New.cs
  quiet --start 'quick fix'
  echo a2 > $G/Player/A.cs
  quiet --add Room; check "another task's unfinished file isn't staged" "" "$(staged)"
  quiet --add Player; check "the task in between commits its own" "$G/Player/A.cs" "$(staged)"; git commit -qm P
  quiet --start 'build 001'
  quiet --add Room; check "the first task gets its own files back" "$G/Room/New.cs" "$(staged)"
}

case_git_mv() {
  quiet --start T
  git mv $G/Room/Moved.cs $G/Room/Again.cs
  run --add Room > /dev/null; code=$?
  check "a file renamed with git mv can be staged" "0 $G/Room/Again.cs|$G/Room/Moved.cs" "$code $(staged)"
}

case_one_group_per_commit() {
  quiet --start T
  echo a2 > $G/Player/A.cs
  echo n > $G/Room/New.cs
  quiet --add Player
  out=$(run --add Room); check "two groups are never staged together" "$G/Room/New.cs yes" "$(staged) $(says 'still need their own commit' "$out")"
}

case_added_then_deleted() {
  quiet --start T
  echo z > $G/Player/Z.cs && git add $G/Player/Z.cs && rm $G/Player/Z.cs
  echo a2 > $G/Player/A.cs
  run --stash S > /dev/null; code=$?
  check "stash copes with a new file that was staged and deleted" "0  $G/Player/A.cs" "$code $(changed) $(stashed)"
}

case_fixed_list() { # Bootstrap is a fixed list
  quiet --start T
  mkdir -p ProjectSettings Packages .claude Docs/Nights Docs/Templates Docs/Art Assets/Plugins Tools
  yours="$G/Bootstrap/B.cs $G/Scenes/S.unity $G/loose.asset Assets/Plugins/P.dll ProjectSettings/P.asset Packages/manifest.json .claude/settings.json CLAUDE.md .gitignore Docs/GAME.md Docs/STACK.md Docs/BUGS.md Docs/Nights/n.md Docs/Templates/t.cs Docs/Plans/2.md"
  others=".gitattributes .editorconfig README.md Docs/Notes.md Docs/Art/a.png Tools/x.sh"
  for f in $yours $others AGENTS.md Docs/MAP.md; do echo x >> "$f"; done
  out=$(run --add Bootstrap)
  check "Bootstrap is the fixed list" "$(printf '%s\n' $yours AGENTS.md Docs/MAP.md | sort | paste -s -d '|' -)" "$(staged)"
  named=yes; for f in $others; do [ "$(says "$f" "$out")" = yes ] || named="no: $f"; done
  check "anything else is listed and left alone" yes "$named"
}

case_no_start() {
  user_work
  before=$(changed)
  run --add Player > /dev/null; add=$?
  run --stash S > /dev/null; stash=$?
  check "without --start, add and stash refuse and touch nothing" "1 1 |$before|" "$add $stash $(staged)|$(changed)|$(git stash list)"
}

case_names() { # names that trip git or the shell
  user_work
  quiet --start T
  for f in 'a[1].cs' 'x*.cs' $'nin\xcc\x83o.cs' '$HOME.cs' "it's.cs" 'q"q.cs' 'back\slash.cs' ' lead.cs' '-dash.cs'; do echo k > "$G/Room/$f"; done
  echo k > $'Assets/Game/Room/tab\tbed.cs'
  out=$(run --add Room); check "odd names are staged" 9 "$(git diff --cached --name-only -z | tr '\0' '\n' | wc -l | tr -d ' ')"
  check "a name with a tab is reported, not dropped in silence" yes "$(says 'tab or a line break' "$out")"
  git commit -qm R
  echo k2 > "$G/Room/a[1].cs"; echo k2 > "$G/Room/x*.cs"
  quiet --stash S; check "and stashed, without taking others that match" "$G/Room/a[1].cs|$G/Room/x*.cs" "$(stashed)"
}

case_meta() { # Unity writes .meta files late, when it next looks at the folder
  mkdir $G/Ideas && echo art > $G/Ideas/ghost.png && echo art2 > $G/Player/skin.png
  quiet --start T
  echo m > $G/Ideas/ghost.png.meta; echo m > $G/Ideas.meta; echo m > $G/Player/skin.png.meta
  echo n > $G/Player/New.cs; echo m > $G/Player/New.cs.meta
  quiet --add Player; check "a late .meta goes with the user's file" "$G/Player/New.cs|$G/Player/New.cs.meta" "$(staged)"
  check "a late folder .meta too" no "$(says Ideas "$(run)")"
}

case_diff() { # the file the checker reads
  user_work
  echo 'class Kept {}' > $G/Room/Kept.cs; for i in 1 2 3 4 5 6 7 8 9; do echo "line $i" >> $G/Room/Kept.cs; done
  git add $G/Room/Kept.cs; git commit -qm more
  echo tuned > "$G/Player/Tuned.cs"
  quiet --start T
  echo a2 > $G/Player/A.cs
  echo 'class New {}' > "$G/Room/New Café.cs"
  rm $G/Room/Old.cs
  git mv $G/Room/Kept.cs $G/Room/Renamed.cs; echo last >> $G/Room/Renamed.cs
  echo yaml > $G/Player/Player.prefab
  echo again >> $G/Player/Tuned.cs
  before=$(changed; git diff --cached | git hash-object --stdin)
  path=$(run --diff); d=$(cat "$path")
  check "diff: one file, inside the git folder" yes "$(says "/.git/" "$path")"
  check "diff: changed, new and deleted code is in it" "yes yes yes" "$(says '+a2' "$d") $(says '+class New {}' "$d") $(says '-old' "$d")"
  check "diff: a renamed file shows only what changed" "yes yes no" "$(says "rename to $G/Room/Renamed.cs" "$d") $(says '+last' "$d") $(says '+line 3' "$d")"
  check "diff: a prefab is only named" "yes no" "$(says "not shown: $G/Player/Player.prefab" "$d") $(says '+yaml' "$d")"
  check "diff: the user's files aren't in it, one both changed is only named" "no no yes no" "$(says TODO.md "$d") $(says 'Player Config' "$d") $(says "the file itself, not shown: $G/Player/Tuned.cs" "$d") $(says '+tuned' "$d")"
  check "diff: it changes nothing" "$before" "$(changed; git diff --cached | git hash-object --stdin)"
}

case_already_staged() {
  user_work
  git add Docs/TODO.md
  quiet --start T
  echo a2 > $G/Player/A.cs
  run --add Player > /dev/null; check "add refuses while another file is staged" "1 Docs/TODO.md" "$? $(staged)"
  quiet --stash S; check "stash leaves a file the user had staged" "$G/Player/A.cs todo mine" "$(stashed) $(paste -s -d ' ' Docs/TODO.md)"
}

case_many() {
  quiet --start T
  mkdir $G/Many; i=0
  while [ $i -lt 2500 ]; do echo $i > "$G/Many/a_rather_long_file_name_to_fill_the_pipe_$i.cs"; i=$((i + 1)); done
  echo map2 > Docs/MAP.md
  check "2500 files: no group gets lost" "Many (2500)|Bootstrap (1)" "$(run | grep -E '^(Many|Bootstrap) ' | paste -s -d '|' -)"
}

# --- Run them all ---

cases=$(declare -F | sed -n 's/^declare -f \(case_.*\)$/\1/p')
for c in $cases; do
  mkdir "$all/$c"
  ( cd "$all/$c" && new_repo && "$c"; echo "done" ) > "$all/$c.out" 2>&1 &
done
wait
fails=0
for c in $cases; do
  grep -vx 'done' "$all/$c.out"
  fails=$((fails + $(grep -c '^FAIL' "$all/$c.out")))
  grep -qx 'done' "$all/$c.out" && grep -q '^ok\|^FAIL' "$all/$c.out" || { echo "FAIL $c didn't finish"; fails=$((fails + 1)); }
done
echo
if [ $fails -eq 0 ]; then echo "ALL GOOD"; else echo "$fails failed."; exit 1; fi
