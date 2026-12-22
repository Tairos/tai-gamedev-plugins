---
name: night
description: A night run - plans, builds, checks and commits a whole list of tai-unity changes one after another without waiting for the user, and leaves a morning report. Use only when the user says they are going to sleep or will be away and wants the work finished meanwhile, never just because a task is long.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<list of things to build>"
---

A night run. The list: $ARGUMENTS (if empty, use the list the user gave in this conversation, or the plan in progress when
they say "finish it"; if there's neither, ask now, before they leave).

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

The user is asleep and wants the work done while their usage budget is free. **Never stop to ask.** Decide, write the
decision down, and carry on.

## Set up

1. `unity status` must show the editor on this project. If it doesn't, write that in the night report and stop.
2. Create the branch `night/YYYY-MM-DD` from `main`, and `Docs/Nights/YYYY-MM-DD.md` from the format below. If the night is
   for finishing a plan that's already being built, stay on that plan's branch instead.
3. Split the list into items. Put an item that another one needs first.

## Each item, one at a time (there's one Unity editor)

1. **Start** it, before its first edit: `../../scripts/feature-changes.sh --start "night YYYY-MM-DD <item>"`. It remembers
   what was already changed (the user's files, and the night report), so that stays out of the item's commits and out of
   its stash. For a half-built plan, use the name its build started with (`build NNN`).
2. **Plan** it as `../plan/SKILL.md` does, into a plan file, and set Status `Plan approved`
   yourself. A question you'd have asked the user: pick the recommended option and list it under "Decided for you" in
   the plan and in the night report. A Small item is still planned, in a few lines. An item that already has an
   approved or half-built plan goes straight to Build.
3. **Build** it with a fresh builder, so every item starts clean from its plan file: the
   `tai-unity:builder` agent in Claude Code, elsewhere a new subagent told to follow
   `../../agents/builder.md`. Its brief: the tai-unity plugin folder (the absolute path), the
   plan file path and what to build (the whole plan, or one feature at a time for a Big plan),
   the game folder and the features involved, `Play check: yes` and `Night run: yes`. Then
   follow `../build/SKILL.md` steps 3 to 6, but send the findings to that same builder instead
   of fixing them yourself.
4. **Commit** per feature, Bootstrap last, so each item is complete and can be reverted on its own. The script never
   stages a file that was changed before the item and again since: name it in the report. (The night report itself shows
   up there too: leave it for the end.)
5. **If it still fails** after two fix rounds, or it breaks the compile: put its uncommitted work aside with
   `../../scripts/feature-changes.sh --stash "night: <item> (failed)"`, never delete it. It takes only the item's files, its
   plan included; the user's stay where they are. Then refresh and recompile (`../../rules/Unity.md` › Gotchas). Clean:
   write why it failed in the report and go on to the next item. Not clean, because of a file you left alone: write that
   in the report and stop. A builder that runs out of turns twice counts as failed too.
6. **Write the item in the night report now**, so a crash still leaves a report.
7. **Two failed items in a row end the run:** what they share is broken, and the next ones would
   hit it too. List the rest as Skipped and go to End.

## End

1. Commit the night report, by name (`git add Docs/Nights/YYYY-MM-DD.md`), as `[Bootstrap] Night report YYYY-MM-DD`. Don't
   merge, don't push.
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
- **Your files:** each file you had changed that this item changed too, not committed (only when there is one)
- **Skipped because:** … (only when skipped; the work and its plan are in the stash `night: <item> (failed)`)
- **Plugin:** anything in tai-unity that was wrong or had to be worked around (only when there is something)
```
