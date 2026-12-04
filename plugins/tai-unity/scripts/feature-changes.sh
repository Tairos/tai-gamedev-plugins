#!/usr/bin/env bash
# Lists a tai-unity game's changed files grouped by feature, Bootstrap last.
#   feature-changes.sh                show the groups
#   feature-changes.sh --add <Group>  stage exactly that group's files (a feature's name, or Bootstrap)
#   --game Assets/<GameName>          the game folder (default: the "Game folder:" line in AGENTS.md)
# A feature is a folder directly under the game folder. Everything else (Bootstrap/, Scenes/, Docs/, ProjectSettings/,
# Packages/, AGENTS.md…) is the Bootstrap group, committed last.
set -euo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }

game=""
add=""
while [ $# -gt 0 ]; do
  case "$1" in
    --add) add="${2:-}"; shift 2 || { usage >&2; exit 2; } ;;
    --game) game="${2:-}"; shift 2 || { usage >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

root=$(git rev-parse --show-toplevel)
cd "$root"

if [ -z "$game" ] && [ -f AGENTS.md ]; then
  game=$(grep -m1 -o 'Game folder:\*\* `[^`]*`' AGENTS.md | sed 's/.*`\(.*\)`/\1/' || true)
fi
game="${game%/}"
if [ -z "$game" ] || [ ! -d "$game" ]; then
  echo "Game folder not found. Pass --game Assets/<GameName>, or set **Game folder:** in AGENTS.md." >&2
  exit 1
fi

group_of() {
  local path="$1" rest feature
  case "$path" in
    "$game"/*)
      rest="${path#"$game"/}"
      case "$rest" in
        */*) feature="${rest%%/*}" ;;
        *.meta)
          feature="${rest%.meta}"
          case "$feature" in *.*) feature="" ;; esac ;;
        *) feature="" ;;
      esac ;;
    *) feature="" ;;
  esac
  case "$feature" in
    ""|Bootstrap|Scenes) echo "Bootstrap" ;;
    *) echo "$feature" ;;
  esac
}

# One line per changed path: group <TAB> status <TAB> path. A rename lists its old path too.
lines=""
while IFS= read -r -d '' entry; do
  status="${entry:0:2}"
  path="${entry:3}"
  lines="${lines}$(group_of "$path")	${status}	${path}
"
  case "$status" in
    R*|C*)
      IFS= read -r -d '' old
      lines="${lines}$(group_of "$old")	${status}	${old}
" ;;
  esac
done < <(git status --porcelain=v1 -z --untracked-files=all)

if [ -z "$lines" ]; then
  echo "No changes."
  exit 0
fi

groups=$(printf '%s' "$lines" | cut -f1 | sort -u | grep -vx 'Bootstrap' || true)
if printf '%s' "$lines" | cut -f1 | grep -qx 'Bootstrap'; then
  groups="${groups:+$groups
}Bootstrap"
fi

if [ -z "$add" ]; then
  while IFS= read -r group; do
    [ -z "$group" ] && continue
    count=$(printf '%s' "$lines" | awk -F'\t' -v g="$group" '$1 == g' | wc -l | tr -d ' ')
    if [ "$group" = "Bootstrap" ]; then
      echo "Bootstrap — commit last ($count)"
    else
      echo "$group ($count)"
    fi
    printf '%s' "$lines" | awk -F'\t' -v g="$group" '$1 == g { print "  " $2 "  " $3 }'
  done <<< "$groups"
  exit 0
fi

if ! printf '%s\n' "$groups" | grep -qx -- "$add"; then
  echo "No changed files in group '$add'. Groups with changes:" >&2
  printf '%s\n' "$groups" | sed 's/^/  /' >&2
  exit 1
fi

# Refuse to mix groups: anything already staged must belong to the group being added.
others=""
while IFS= read -r -d '' staged; do
  if [ "$(group_of "$staged")" != "$add" ]; then
    others="${others}  ${staged}
"
  fi
done < <(git diff --cached --name-only -z)
if [ -n "$others" ]; then
  echo "Files of other groups are already staged. Commit or unstage them first (git restore --staged <file>):" >&2
  printf '%s' "$others" >&2
  exit 1
fi

paths=()
while IFS= read -r path; do
  [ -n "$path" ] && paths+=("$path")
done < <(printf '%s' "$lines" | awk -F'\t' -v g="$add" '$1 == g { print $3 }')

git add -A -- "${paths[@]}"
echo "Staged ${#paths[@]} file(s) for $add."
