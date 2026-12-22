---
name: test
description: Test a built tai-unity plan - compile and run its tests, then hand the playtest checklist to the user. With "play", the AI plays it once. Use when the user asks to test or check a built plan, or wants to know what to try; add "play" only when they ask the AI to play it.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<plan number> [play]"
---

Test: $ARGUMENTS. Work on the plan's branch, in the user's checkout.

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

1. **Compile and test.** `unity command eval 'UnityEditor.AssetDatabase.Refresh()'`, then `unity recompile`, then the
   tests of the plan's features (`unity command test run --mode editor --filter <GameName>.<Feature>`). To fix a
   failure, run `../../scripts/feature-changes.sh --start "test NNN"` before the first edit, and commit it as
   `[<Feature>]` with `--add <Feature>`.
2. **Without `play`: hand over.** Report the plan's playtest checklist and the scene to open. The user plays and replies.
   Each problem they find becomes a `/tai-unity:quick` or `/tai-unity:bug`, or a change to the plan. Write the results
   in the plan's Test results.
3. **With `play`: one AI Play session**, plus one retry after a fix:
   - Clear the Console, enter Play mode, run the plan's AI checks with `eval`, and read errors only.
   - A screenshot only if the user asked for one.
   - Exit Play mode and leave the editor clean (`../../rules/Unity.md`).
   - Write the results in the plan's Test results. Say plainly what passed, what failed, and what only a person can judge
     (feel, readability, fun).
4. Set Status `Testing` if it isn't already.
