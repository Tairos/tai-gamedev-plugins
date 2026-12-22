---
name: wrapup
description: Wrap up a played tai-unity plan - bring the feature READMEs, MAP and the plan up to date, check the per-feature commits, and ready the branch for the user to merge. Use when the user has played a plan and is happy with it, or says to wrap it up, close it or get it ready to merge.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<plan number>"
---

Wrap up plan $ARGUMENTS on its branch, after the user has played it. Before the first edit, run
`../../scripts/feature-changes.sh --start "wrapup NNN"`, so what the user had already changed stays out of the commits.

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

1. **Feature READMEs** match what was built: files, Tweak it (fields and current values), Connections, Names, Decisions.
   A new feature has its README and a row in `Docs/MAP.md`. Keep each within its limit (`../../rules/Docs.md`).
2. **MAP.md:** features, who uses who, subscribers, scenes, "where is the logic for".
3. **The commits:** `git log --stat main..HEAD`. Each commit touches one feature, and the `[Bootstrap]` commits come
   after the feature commits of their change. Report any that don't; don't rewrite history unless the user asks.
4. **The plan:** "Where you'll find it" matches what was built, Test results are filled, Status `Done`.
5. **Commit the doc fixes** with `../../scripts/feature-changes.sh --add <Group>`: each README in its `[<Feature>]`
   commit, the rest in a `[Bootstrap]` commit last. If the plan file already had test results in it before `--start`, the
   script leaves it out: add it by name (`git add Docs/Plans/NNN-short-name.md`). Ask the user about any other file it
   names as changed before the task and again since.
6. **Report** what changed, and tell the user the branch is ready to merge into `main`. The user merges.
