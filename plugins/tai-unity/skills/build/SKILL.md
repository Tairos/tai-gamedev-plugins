---
name: build
description: Build an approved tai-unity plan - a fresh builder writes it, a fresh checker reviews it, then one commit per feature with Bootstrap last. Use when the user says "go", "build it" or "can you continue with the plan?" about a plan in Docs/Plans/, new or half built.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<plan number>"
---

Build plan $ARGUMENTS. With no number, it's the plan this conversation is about, or the only one with Status
`Plan approved` or `Building`; if that leaves more than one, ask. Its Status must be `Plan approved`, or `Building` to
carry on. A "go" from the user approves a `Plan draft`.

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

You're the main session: you brief, check and commit. The builder writes the code and the checker reviews it, each a
fresh subagent: in Claude Code the `tai-unity:builder` and `tai-unity:checker` agents, elsewhere a new subagent told to
follow `../../agents/builder.md` or `checker.md`. Use your strongest model for them when the plan says
Risk: High (`opus` in Claude Code). If your tool can't start subagents, do each role yourself in turn, reading only what
that role's file says to read. Keep your own context small: read their reports, not the code.

## Steps

1. **Branch, editor, start.** Work on `plan/NNN-short-name`, created from `main` if it doesn't exist. `unity status` must
   show the editor on this project; if not, ask the user to open it. Then, before the first edit, run
   `../../scripts/feature-changes.sh --start "build NNN"`: it remembers what the user had already changed, so that stays
   out of the commits. Use the same name when you carry on. Now set the plan's Status to `Building`.
2. **Brief the builder.** The brief holds everything it needs and nothing more:
   - the tai-unity plugin folder (the absolute path), so it can find the rules and templates,
   - the plan file path, and what to build: the whole plan, or one feature at a time for a Big plan,
   - the game folder (from AGENTS.md) and the features involved,
   - `Play check: no` (the user plays), or `yes` in a night run,
   - `Night run: no`, or `yes`.
3. **Check.** When the builder reports, start the checker on the task's uncommitted changes, with the plugin folder, the plan
   path and its Risk.
4. **Fix.** Findings go to a new builder with the same brief, plus the findings and "fix only these". Then check again.
   At most two rounds; anything still open goes in the report under Needs your input.
5. **Verify it yourself:** `unity recompile`, and once it's clean, the features' tests
   (`unity command test run --mode editor --filter <GameName>.<Feature>`). Both must pass.
6. **Commit by feature** (`../../rules/Git.md`):
   - `../../scripts/feature-changes.sh` shows the task's files by group, and what it leaves alone. A file that was changed
     before the task and again since is never staged for you: ask the user, or in a night run write it in the report.
   - One `[<Feature>]` commit per group with `feature-changes.sh --add <Feature>`, features that others use first. Write
     each message from the builder's "Per feature" notes.
   - The `[Bootstrap]` commit last: Bootstrap, scenes, MAP.md, and the plan file with its Build notes filled and Status
     `Testing`. After `--add Bootstrap`, add the plan by name (`git add Docs/Plans/NNN-short-name.md`): it was written
     before `--start`, so the script leaves it out.
7. **Report:** Needs your input / Done / Where / **Try this** (the plan's playtest checklist, "try to break it" lines
   included) / Next (play it, then `/tai-unity:wrapup NNN`; or `/tai-unity:test NNN play` for an AI check) / **Plugin**:
   anything in tai-unity that was wrong or had to be worked around, yours, the builder's and the checker's. Leave the
   line out when there's nothing.

Don't merge, push or enter Play mode yourself.
