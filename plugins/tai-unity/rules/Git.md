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

Build in any order. When a change is done, checked and compiling, commit it by feature:

1. See the groups: `feature-changes.sh` (this plugin's `scripts/`) lists the changed files by feature.
2. One commit per feature: `feature-changes.sh --add <Feature>` stages exactly that feature's files, then `git commit`.
3. Order: a feature that others use goes first (Input before Player), so the history reads in order and most commits
   compile on their own.
4. Last, one `[Bootstrap]` commit with everything outside the feature folders: Bootstrap, scenes, project settings,
   packages, and the shared docs (MAP, GAME, BUGS, the plan file, the night report).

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
- Commit `Library/`, `Temp/`, `Logs/`, `UserSettings/`, `obj/` or build output.
