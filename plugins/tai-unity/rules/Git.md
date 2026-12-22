# Git

## Branches

| Branch | What it is | Merged by |
|---|---|---|
| `main` | Finished work. Nobody commits to it directly | The user |
| `plan/NNN-short-name` | One per plan, from `main` | The user, into `main`, after playing it |
| `quick/short-name` | One per small change, from `main` (or work on the plan branch it belongs to) | The user |
| `night/YYYY-MM-DD` | One per night run, from `main` | The user, after reading the night report |

No branch or pull request per feature: the commits carry the split.

## Commits: one per feature, Bootstrap last

`feature-changes.sh` (this plugin's `scripts/`) tells the task's files from the ones the user had already changed, and
those never go into a task's commit or stash. Before the first edit, run `feature-changes.sh --start <task>` (`build 003`,
`quick jump-height`): it remembers every file that's already changed. The same name again keeps the first list, so use it
when you carry on after an interruption, and a new name for new work.

Build in any order. When a change is done, checked and compiling, commit it by feature:

1. See the groups: `feature-changes.sh` lists the task's files by feature, and what it leaves alone.
2. One commit per feature: `feature-changes.sh --add <Feature>` stages exactly that feature's files, then `git commit`.
3. Order: a feature that others use goes first (Input before Player), so the history reads in order and most commits
   compile on their own.
4. Last, one `[Bootstrap]` commit (`feature-changes.sh --add Bootstrap`). That group is a fixed list: `Bootstrap/`,
   `Scenes/`, the rest of `Assets/`, `ProjectSettings/`, `Packages/`, `.claude/`, `AGENTS.md`, `CLAUDE.md`, `.gitignore`,
   and in `Docs/` only MAP, GAME, STACK, BUGS, `Plans/`, `Nights/` and `Templates/`.

What the script leaves alone:

| It says | What to do |
|---|---|
| Already changed before the task | Nothing. It's the user's unfinished work: it's only counted |
| Changed before the task, and changed again since | Ask the user what to do with it, or write it in the night report. The plan file and the night report also land here: add those by name |
| Not in a feature or in Bootstrap | Add it by name only if the task made it |

To put a failed task aside: `feature-changes.sh --stash <title>` takes only the task's files. Never `git stash` by hand, and
never `git add -A`, `git add .` or `git commit -a`: they take the user's files too.

The message talks only about that feature:

```
[Player] Double jump: a second jump in the air at 80% of the first's height

- PlayerService: one extra jump per time in the air, given back on landing
- PlayerConfig: DoubleJumpHeight (0.8)
- README: Names (Double Jump), Tweak it
```

- Title: `[<Feature>]` and what changed for this feature, in the game's words, under 72 characters.
- Body: bullets of this feature's changes only.
- A feature's README changes go in that feature's commit.
- A change that spans two features (renaming an event both use) becomes two commits. The first may not compile alone;
  the branch compiles after the last.
- Never mix two features in one commit. The checker flags files that don't fit a group.

## Never, unless the user asks

- Commit to `main`, push to `main`, force-push, rebase, or delete a branch. (`.claude/settings.json` blocks the worst.)
- Merge. The user merges after playing.
- Rewrite history that's already pushed.
- Drop a stash.
- Commit `Library/`, `Temp/`, `Logs/`, `UserSettings/`, `obj/` or build output.
