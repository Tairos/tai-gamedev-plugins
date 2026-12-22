---
name: learn
description: Teach tai-unity a lesson - turns a bug's root cause or a lesson in the user's words into a rule in the plugin, so every game gets it, or in the game's STACK.md when it's about a library. Use when the user corrects how you work ("always…", "never do that again"), or when the same checker finding or bug comes back.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<lesson, or a BUGS.md entry>"
---

The lesson: $ARGUMENTS (if empty, use the newest `Docs/BUGS.md` entry marked "new rule proposed").

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

**Where to write.** The plugin's **Folder for new rules** option says where: `${user_config.rules_folder}`. If that's
empty, still a placeholder, isn't a folder, or has no `plugins/tai-unity/` inside, ask the user where their own copy of
tai-gamedev-plugins is.
Don't edit the installed plugin, two levels above this skill's folder, unless it's that same folder (a marketplace added from a local
path is read in place).

If the user didn't ask for a rule in so many words, tell them the one sentence you'd add and wait for their OK: it goes to
every game. In a night run, write it in the night report instead and carry on.

1. **Turn it into a rule:** one sentence saying what to do (not what went wrong), and the case that taught it in a few
   words, in italics, like the existing rules.
2. **Put it where it's read at the right moment:**
   - `rules/Solid.md` for how code stays sound, `rules/Architecture.md` for how features fit together,
     `rules/Conventions.md` for names and layout, `rules/Unity.md` for editor use, `rules/Docs.md` for docs,
   - a skill's steps (`skills/<name>/SKILL.md`) or an agent (`agents/builder.md`, `agents/checker.md`) for a change in
     how work is done.
   If it repeats an existing rule, sharpen that rule instead of adding one.
   A lesson about a specific library goes in the game's `Docs/STACK.md`, and in the user's own stack if they keep one
   (ask where), not in the plugin's rules. Skip step 4 for it, and in step 5 mark
   the entry `Rule: STACK.md`.
3. **Keep the file small.** Merge or cut weaker rules rather than letting it grow.
4. **Bump the patch version** in `plugins/tai-unity/.claude-plugin/plugin.json`, run
   `claude plugin validate plugins/tai-unity` in that repo if the Claude Code CLI is installed, and commit there:
   `[tai-unity] Learn: <the rule in a few words>`.
5. **In the game,** mark the BUGS.md entry `Rule: tai-unity <version>`, in a `[Bootstrap]` commit with only that file, added
   by name.
6. **Report** the rule, the file it went into and the new version. Pushing the plugin repo is the user's call.
