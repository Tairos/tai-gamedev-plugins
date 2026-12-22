#!/usr/bin/env bash
# Lists a tai-unity game's changed files grouped by feature, Bootstrap last, and keeps the user's own files out of it.
#   feature-changes.sh --start <task>    before the task's first edit: remember every file that's already changed. The same
#                                        task name again keeps the first list, so a task that stopped halfway can go on
#   feature-changes.sh                   show the task's files by group, and what's left alone
#   feature-changes.sh --add <Group>     stage exactly that group's files (a feature's name, or Bootstrap)
#   feature-changes.sh --diff            write the task's changes to one file for the checker, and print its path
#   feature-changes.sh --stash <title>   put the task's uncommitted files in a stash; the user's stay where they are
#   --game Assets/<GameName>             the game folder (default: the "Game folder:" line in AGENTS.md)
# A feature is a folder directly under the game folder. Bootstrap is a fixed list: Bootstrap/, Scenes/, the rest of
# Assets/, ProjectSettings/, Packages/, .claude/, AGENTS.md, CLAUDE.md, .gitignore, and in Docs/ only MAP, GAME, STACK,
# BUGS, Plans/, Nights/ and Templates/. Anything else is listed and never touched.
# Test: feature-changes.test.sh
set -euo pipefail
export LC_ALL=C # Why: compare names byte by byte, whatever the accents and the machine's language.

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }

game=""
mode="list"
arg=""
while [ $# -gt 0 ]; do
  case "$1" in
    --start|--add|--stash)
      mode="${1#--}"
      arg="${2:-}"
      [ -n "$arg" ] || { usage >&2; exit 2; }
      shift 2 ;;
    --diff) mode="diff"; shift ;;
    --game) game="${2:-}"; shift 2 || { usage >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

root=$(git rev-parse --show-toplevel)
lists="$(git rev-parse --absolute-git-dir)/tai-unity" # one list per task, and "current": the task started last
cd "$root"
work=$(mktemp -d "${TMPDIR:-/tmp}/tai-unity.XXXXXX")
trap 'rm -rf "$work"' EXIT

# --- What's changed now ---

# $work/now: "<content hash, or gone> TAB <path> TAB <new|changed> TAB <old path, if git knows it was renamed>".
read_changes() {
  local entry code path old
  git status --porcelain=v1 -z --untracked-files=all > "$work/status"
  while IFS= read -r -d '' entry; do
    path="${entry:3}"
    old=""
    case "${entry:0:2}" in '??'|A*|*R*|*C*) code="new" ;; *) code="changed" ;; esac
    case "${entry:0:2}" in *R*|*C*) IFS= read -r -d '' old ;; esac
    case "$path$old" in
      *$'\t'*|*$'\n'*) printf 'Left alone, a tab or a line break in its name: %q\n' "$path" >&2; continue ;;
    esac
    printf '%s\t%s\t%s\n' "$path" "$code" "$old"
    [ -z "$old" ] || printf '%s\tchanged\t\n' "$old"
  done < "$work/status" | sort -u > "$work/changed"

  while IFS= read -r path; do
    if [ -L "$path" ]; then printf 'link:%s\n' "$(readlink "$path" | git hash-object --stdin)"
    elif [ -f "$path" ]; then printf 'file\n'; printf './%s\n' "$path" >&3
    elif [ -e "$path" ]; then printf 'folder\n'
    else printf 'gone\n'
    fi
  done < <(cut -f1 "$work/changed") > "$work/kinds" 3> "$work/files"
  git hash-object --no-filters --stdin-paths < "$work/files" > "$work/hashes"
  awk -v hashes="$work/hashes" '$0 == "file" { getline < hashes } { print }' "$work/kinds" |
    paste - "$work/changed" > "$work/now"
}

# --- Start ---

if [ "$mode" = "start" ]; then
  mkdir -p "$lists"
  list=$(printf '%s' "$arg" | git hash-object --stdin)
  if [ -f "$lists/$list" ]; then
    echo "$list" > "$lists/current"
    echo "Carrying on with '$arg': kept its first list, from $(sed -n '2s/^# //p' "$lists/$list")."
    echo "If '$arg' was already finished, this is a new task: start it again under a new name."
    exit 0
  fi
  read_changes
  { printf '# %s\n# %s\n' "$arg" "$(date '+%Y-%m-%d %H:%M')"; cut -f1,2 "$work/now"; } > "$work/list"
  mv "$work/list" "$lists/$list"
  echo "$list" > "$lists/current"
  echo "Task '$arg' started. $(($(wc -l < "$work/now"))) file(s) were already changed: they aren't this task's."
  exit 0
fi

# --- Whose is each file, and in which group ---

if [ -z "$game" ] && [ -f AGENTS.md ]; then
  game=$(grep -m1 -o 'Game folder:\*\* `[^`]*`' AGENTS.md | sed 's/.*`\(.*\)`/\1/' || true)
fi
game="${game%/}"
if [ -z "$game" ] || [ ! -d "$game" ]; then
  echo "Game folder not found. Pass --game Assets/<GameName>, or set **Game folder:** in AGENTS.md." >&2
  exit 1
fi

list=/dev/null
task=""
if [ -f "$lists/current" ] && [ -f "$lists/$(cat "$lists/current")" ]; then
  list="$lists/$(cat "$lists/current")"
  task="$(sed -n '1s/^# //p' "$list")"
fi
if [ -z "$task" ]; then
  case "$mode" in
    add) echo "No --start for this task, so the user's files can't be told apart. Nothing was staged: stage the task's own files by name (git add <file>)." >&2; exit 1 ;;
    stash) echo "No --start for this task, so the user's files can't be told apart. Nothing was put aside." >&2; exit 1 ;;
  esac
fi

read_changes

# $work/lines: "<group> TAB <new|changed|deleted> TAB <path>". Groups that are never staged start with "?":
# ?yours (on the list, same content), ?both (on the list, changed since), ?other (not a feature, not Bootstrap).
GAME="$game" awk -F'\t' '
  function group_of(p,    rest, feature) {
    if (index(p, game "/") == 1) {
      rest = substr(p, length(game) + 2)
      feature = ""
      if (index(rest, "/")) feature = substr(rest, 1, index(rest, "/") - 1)
      else if (rest ~ /\.meta$/) { feature = substr(rest, 1, length(rest) - 5); if (index(feature, ".")) feature = "" }
      return (feature == "" || feature == "Bootstrap" || feature == "Scenes") ? "Bootstrap" : feature
    }
    if (p ~ /^(Assets|ProjectSettings|Packages|\.claude)\//) return "Bootstrap"
    if (p == "AGENTS.md" || p == "CLAUDE.md" || p == ".gitignore") return "Bootstrap"
    if (p ~ /^Docs\/(MAP|GAME|STACK|BUGS)\.md$/ || p ~ /^Docs\/(Plans|Nights|Templates)\//) return "Bootstrap"
    return "?other"
  }
  # Who the file belongs to: "?yours", "?both", or "" for the task.
  function owner(p,    base, from) {
    if (p in was) return was[p] == now[p] ? "?yours" : "?both"
    if (old[p] != "" && old[p] in was) return "?both"
    if (now[p] != "gone" && now[p] in listed) { # a file on the list that was moved, content and all
      from = listed[now[p]]
      if (!(from in now) || now[from] != now[p]) return "?both"
    }
    if (p ~ /\.meta$/) { # Unity writes a .meta late: it goes with its file or folder
      base = substr(p, 1, length(p) - 5)
      return (base in now) ? owner(base) : folder_owner(base "/")
    }
    return ""
  }
  function folder_owner(folder,    p, any) {
    any = ""
    for (p in now) if (index(p, folder) == 1) { if (owner(p) != "?yours") return ""; any = "?yours" }
    return any
  }
  BEGIN { game = ENVIRON["GAME"] }
  FILENAME == ARGV[1] { if (FNR > 2) { was[$2] = $1; if ($1 != "gone") listed[$1] = $2 } next }
  { now[$2] = $1; code[$2] = ($1 == "gone") ? "deleted" : $3; old[$2] = $4; path[++n] = $2 }
  END {
    for (i = 1; i <= n; i++) {
      whose = owner(path[i])
      print (whose != "" ? whose : group_of(path[i])) "\t" code[path[i]] "\t" path[i]
    }
  }' "$list" "$work/now" > "$work/lines"

awk -F'\t' '$1 !~ /^\?/ && $1 != "Bootstrap" { print $1 }' "$work/lines" | sort -u > "$work/groups"
awk -F'\t' '$1 == "Bootstrap" { print $1; exit }' "$work/lines" >> "$work/groups"

count_in() { awk -F'\t' -v g="$1" '$1 == g { n++ } END { print n + 0 }' "$work/lines"; }
show() { awk -F'\t' -v g="$1" '$1 == g { printf "  %-8s %s\n", $2, $3 }' "$work/lines"; }

say_left_alone() {
  if [ "$(count_in '?both')" -gt 0 ]; then
    echo "Already changed before the task, and changed again since. Left alone, ask the user (or write it in the night report):"
    show '?both'
  fi
  if [ "$(count_in '?other')" -gt 0 ]; then
    echo "Not in a feature or in Bootstrap. Left alone, stage by name only if the task made it:"
    show '?other' | head -30
    [ "$(count_in '?other')" -le 30 ] || echo "  ... and $(($(count_in '?other') - 30)) more"
  fi
  if [ "$(count_in '?yours')" -gt 0 ]; then
    echo "Already changed before the task, left alone: $(count_in '?yours') file(s)"
  fi
}

# The paths on stdin that git can still find, on disk or in its index. Why: git stops on a path that's in neither, such as
# the old name after "git mv", or a new file that was staged and then deleted.
still_known() {
  git ls-files -z --cached --others --exclude-standard | tr '\0' '\n' | sort -u > "$work/known"
  sort -u | comm -12 - "$work/known"
}

# --- Show, stage or stash ---

case "$mode" in
  list)
    if [ -n "$task" ]; then
      echo "Task '$task', started $(sed -n '2s/^# //p' "$list")"
    else
      echo "No --start for this task: files the user had already changed can't be told apart."
    fi
    [ -s "$work/groups" ] || echo "No changes from this task."
    while IFS= read -r group; do
      echo "$group ($(count_in "$group"))"
      show "$group"
    done < "$work/groups"
    say_left_alone ;;

  add)
    if ! grep -qxF -- "$arg" "$work/groups"; then
      { echo "No changed files in group '$arg' for task '$task'. Groups with changes:"; sed 's/^/  /' "$work/groups"; say_left_alone; } >&2
      exit 1
    fi
    awk -F'\t' -v g="$arg" '$1 == g { print $3 }' "$work/lines" | sort -u > "$work/mine"
    # One group per commit. The task's files of other groups are unstaged ("git mv" stages by itself); anybody else's staged
    # files stop it, because unstaging those isn't this script's call.
    git diff --cached --name-only --no-renames -z | tr '\0' '\n' | sort -u | comm -13 "$work/mine" - > "$work/others"
    awk -F'\t' '$1 !~ /^\?/ { print $3 }' "$work/lines" | sort -u | comm -13 - "$work/others" > "$work/foreign"
    if [ -s "$work/foreign" ]; then
      { echo "Files that aren't this task's are already staged. Commit them first, or unstage them (git restore --staged <file> keeps the changes):"; sed 's/^/  /' "$work/foreign"; } >&2
      exit 1
    fi
    if [ -s "$work/others" ]; then
      tr '\n' '\0' < "$work/others" | git --literal-pathspecs reset -q --pathspec-from-file=- --pathspec-file-nul
      echo "Unstaged, they belong to other groups: $(($(wc -l < "$work/others"))) file(s). They still need their own commit."
    fi
    still_known < "$work/mine" > "$work/paths"
    if [ -s "$work/paths" ]; then
      tr '\n' '\0' < "$work/paths" | git --literal-pathspecs add -A --pathspec-from-file=- --pathspec-file-nul
    fi
    echo "Staged for $arg, task '$task': $(($(git diff --cached --name-only --no-renames -z | tr '\0' '\n' | wc -l))) file(s)."
    say_left_alone ;;

  diff)
    # Code and docs in full, new files included. Scenes, prefabs, art and .meta files by name only.
    awk -F'\t' '$1 !~ /^\?/ { print $2 "\t" $3 }' "$work/lines" > "$work/mine"
    git ls-files -z --cached | tr '\0' '\n' | sort -u > "$work/tracked"
    : > "$work/old"; : > "$work/fresh"; : > "$work/named"
    while IFS=$'\t' read -r what path; do
      case "$path" in
        *.cs|*.asmdef|*.asmref|*.md|*.txt|*.json|*.shader|*.hlsl|*.cginc|*.compute|*.uxml|*.uss|*.tss)
          if [ "$what" = "new" ]; then printf '%s\n' "$path" >> "$work/fresh"; else printf '%s\n' "$path" >> "$work/old"; fi ;;
        *) echo "Also changed, not shown: $path ($what)" >> "$work/named" ;;
      esac
    done < "$work/mine"
    # A new file that git already knows (staged, or renamed with "git mv") is compared together with the old ones, so a
    # rename shows only what changed in it.
    sort -u "$work/fresh" | comm -12 - "$work/tracked" >> "$work/old"
    mkdir -p "$lists"
    {
      [ -n "$task" ] || echo "No --start for this task: this can include files the user had already changed."
      awk -F'\t' '$1 == "?both" { print "The user had already changed this one too, open the file itself, not shown: " $3 " (" $2 ")" }' "$work/lines"
      cat "$work/named"
      if [ -s "$work/old" ]; then
        tr '\n' '\0' < "$work/old" |
          xargs -0 git -c core.quotepath=false --literal-pathspecs diff --no-color --no-ext-diff --no-textconv -M HEAD --
      fi
      sort -u "$work/fresh" | comm -23 - "$work/tracked" | while IFS= read -r path; do
        # git diff ends with 1 when the files differ, and here they always do.
        git -c core.quotepath=false diff --no-color --no-ext-diff --no-textconv --no-index -- /dev/null "$path" || [ $? -eq 1 ]
      done
    } > "$lists/review.diff"
    echo "$lists/review.diff" ;;

  stash)
    awk -F'\t' '$1 !~ /^\?/ { print $3 }' "$work/lines" > "$work/mine"
    git reset -q # Why: a stash takes everything that's staged, the user's files too. The files themselves don't change.
    still_known < "$work/mine" > "$work/paths"
    before=$(git rev-parse -q --verify refs/stash || true)
    if [ -s "$work/paths" ]; then
      tr '\n' '\0' < "$work/paths" |
        git --literal-pathspecs stash push -q --include-untracked -m "$arg" --pathspec-from-file=- --pathspec-file-nul
    fi
    if [ "$(git rev-parse -q --verify refs/stash || true)" = "$before" ]; then
      echo "Task '$task' has no changes to put aside."
    else
      echo "Put aside in stash '$arg': $(($(wc -l < "$work/paths"))) file(s) of task '$task'."
    fi
    say_left_alone ;;
esac
