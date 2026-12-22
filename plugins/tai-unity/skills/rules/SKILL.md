---
name: rules
description: The rules for writing or changing code in a Unity game set up with tai-unity (features, solid-by-default code, naming, commits, Unity editor use, docs). Load before writing, changing, reviewing or committing code in such a project.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
---

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex._

The tai-unity rules. Read only the files your task needs, once per task:

| Your task | Read |
|---|---|
| Adding or changing a feature, a link between features, an event, spawning, Bootstrap | `../../rules/Architecture.md` |
| Writing or reviewing any code | `../../rules/Solid.md` |
| Naming anything, folders, comments, code layout, config | `../../rules/Conventions.md` |
| Committing | `../../rules/Git.md` |
| Using the Unity editor: compile, tests, Play mode | `../../rules/Unity.md` |
| Writing or updating the game's docs | `../../rules/Docs.md` |
| Using a library: injection, events, async, motion, feel, input, saves… | The game's `Docs/STACK.md`, the section of that role |

- Templates: the game's code templates (`Docs/STACK.md` › Code templates); READMEs and plans in
  `../../templates/feature/`, `templates/bootstrap/`, `templates/Plan.md`.
- `../../scripts/feature-changes.sh` keeps the user's unfinished files out of your commits. Run it with `--start <task>`
  before your first edit (the same name again when you carry on). After that it lists the task's files grouped by feature,
  `--add <Feature>` stages exactly that group, `--diff` writes the task's changes to one file for the checker, and
  `--stash <title>` puts only the task's files aside.
- `../../scripts/find-name.sh <word>` says whether a name is already taken in any feature's Names table.

Anything bigger than a few lines inside one feature gets a plan first (`/tai-unity:plan`), unless the user says
otherwise.
