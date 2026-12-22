---
name: bug
description: Fix a bug the user saw in a tai-unity game - find the root cause (the decision in the code, not the symptom), fix it, and record it in Docs/BUGS.md with the rule it teaches. Use when the user describes something wrong in the game, such as "the map didn't load after Retry" or "the jump feels stuck", even if they never say "bug".
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<what you saw>"
---

A bug the user saw: $ARGUMENTS

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

1. **Investigate before asking.** Read `Docs/BUGS.md` (has this happened before?), the READMEs of the features involved,
   then the code. Read the Console's errors (`unity command console get --level error --tail 30`). If you still
   can't see it, ask the one question that would tell you, usually what they did just before.
2. **Find the root cause, not the symptom.** What choice in the code let this happen? Name the Solid rule it breaks, if
   any (`../../rules/Solid.md`). Look for the same mistake elsewhere in the game and list where.
3. **Fix it** as `../quick/SKILL.md` steps 2 to 6 do, or propose a plan if it's big. A bug in
   a rule gets a failing EditMode test first, then the fix.
4. **Record it** at the top of `Docs/BUGS.md`, in the `[Bootstrap]` commit:

   ```markdown
   ## YYYY-MM-DD — <what the user saw, in their words>
   - **Cause:** <the decision in the code that let it happen>
   - **Fix:** <what changed> (`<commit>`)
   - **Rule:** Solid N | new rule proposed | none
   ```

5. **A new kind of mistake?** Propose the rule in one sentence and suggest `/tai-unity:learn`, so every game gets it.
6. **Report:** the cause in plain words, the fix, where else the same mistake was (fixed or listed), and how to check it.
