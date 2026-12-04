---
name: night
description: A night run - plans, builds, checks and commits a whole list of tai-unity changes one after another without waiting for the user, and leaves a morning report.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<list of things to build>"
disable-model-invocation: true
---

A night run. The list: $ARGUMENTS (if empty, use the list the user gave in this conversation; if there's none, ask).

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

The user is asleep and wants the work done while their usage budget is free. **Never stop to ask.** Decide, write the
decision down, and carry on.

## Set up

1. `unity status` must show the editor on this project. If it doesn't, write that in the night report and stop.
2. Create the branch `night/YYYY-MM-DD` from `main`, and `Docs/Nights/YYYY-MM-DD.md` from the format below.
3. Split the list into items. Put an item that another one needs first.

## Each item, one at a time (there's one Unity editor)

1. **Plan** it as `../plan/SKILL.md` does, into a plan file, and set Status `Plan approved`
   yourself. A question you'd have asked the user: pick the recommended option and list it under "Decided for you" in
   the plan and in the night report. A Small item is still planned, in a few lines.
2. **Build** it as `../build/SKILL.md` steps 2 to 6 describe, with `Play check: yes` and
   `Night run: yes` in the builder's brief. The builder compiles, runs the tests, does one Play session (errors only and
   the plan's AI checks) and leaves the editor clean (`../../rules/Unity.md`).
3. **Commit** per feature, Bootstrap last, so each item is complete and can be reverted on its own.
4. **If it still fails** after two fix rounds, or it breaks the compile: put its uncommitted work aside with
   `git stash push --include-untracked -m "night: <item> (failed)"`, never delete it. Write why in the report and move
   on to the next item.
5. **Write the item in the night report now**, so a crash still leaves a report.

## End

1. Commit the night report as `[Bootstrap] Night report YYYY-MM-DD`. Don't merge, don't push.
2. Your final message is the report's summary: what's built, what's skipped, what to try first.

## Night report format

```markdown
# Night YYYY-MM-DD

**Branch:** `night/YYYY-MM-DD` · **Built:** N · **Skipped:** M

## <Item> — Built | Skipped

- **Plan:** `Docs/Plans/NNN-short-name.md`
- **What changed:** one line per feature
- **Decided for you:** each choice, with the other options, or "Nothing"
- **Checked:** compile, tests (n passed), Play check (errors, AI checks)
- **Try this:** the playtest checklist, "try to break it" lines included
- **Skipped because:** … (only when skipped; the stash is `night: <item> (failed)`)
```
