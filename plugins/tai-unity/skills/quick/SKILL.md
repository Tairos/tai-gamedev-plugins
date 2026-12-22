---
name: quick
description: A small change to a tai-unity game - a quick plan in chat, then the change, a compile check and per-feature commits on its own branch. Use when the user asks for a small tweak to the game, such as a number, a text, a color or a few lines in one feature.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<small change>"
---

Small change: $ARGUMENTS

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

1. **Quick plan**, then wait for "go" (in a night run, don't wait):

   ```
   QUICK — <title>
   What: <one line> · Feature: <Feature> · Files: <paths>
   Try it by: <one line>
   ```

   Bigger than Small (a new file, prefab, config, feature or link between features)? Propose `/tai-unity:plan` instead.
2. **On "go":** branch `quick/short-name` from `main`, or stay on the plan branch if the change belongs to a plan in
   progress. Before the first edit, run `../../scripts/feature-changes.sh --start "quick short-name"`, so what the user had
   already changed stays out of the commits (the same name again when you carry on). Make the change yourself, following
   the rules it touches (`../../rules/`). If a number changes, update the "Tweak it" table in the feature's README; if a name or method changes, update the README too.
3. **If it touches async code, state, spawning or lifetimes**, run the checker on it before committing: the `tai-unity:checker` agent in Claude Code, elsewhere a fresh subagent
   following `../../agents/checker.md`, given the plugin folder and the file that
   `../../scripts/feature-changes.sh --diff` writes.
4. **Verify:** `unity recompile`, and once it's clean, the feature's tests if it has any (`../../rules/Unity.md`).
5. **Commit** per feature (`../../scripts/feature-changes.sh --add <Feature>`), and `[Bootstrap]` last if the task changed
   anything in that group. If the script names a file that was changed before the task and again since, ask the user.
6. **Report:** Done / Where / Try it by.
