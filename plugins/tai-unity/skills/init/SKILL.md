---
name: init
description: Set up a Unity project for tai-unity - reviews the project's libraries, systems and existing code, then writes the game's AGENTS.md, docs, STACK.md and agent settings. Writes no code.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "[game name]"
disable-model-invocation: true
---

Set up this Unity project for tai-unity. Arguments: $ARGUMENTS

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

Templates: `../../templates/game/`. Roles: `../../rules/Architecture.md` › The stack.

1. **Look first, change nothing yet.**
   - The Unity version (`ProjectSettings/ProjectVersion.txt`), the render pipeline, 2D or 3D.
   - What already exists: `AGENTS.md`, `CLAUDE.md`, `Docs/`, `.claude/settings.json`, `.gitignore`, folders in `Assets/`,
     and whether the game's code already lives in a folder there.
2. **Review the project** for the libraries and systems that shape how features are built. A new, empty project only
   needs the first bullet. Search and sample; don't read whole folders.
   - **Packages:** `Packages/manifest.json` and `packages-lock.json` (registry, git and embedded packages).
   - **Imported assets:** folders in `Assets/` outside the game folder, including `Assets/Plugins/`. Their asmdef names and
     DLLs identify the library; read its README or `package.json` only when the name isn't clear.
   - **Existing game code:** how parts get their references (a container, singletons, static managers, scene lookups),
     how they talk (C# events, a messaging system, direct calls), how async work runs, how input is read, how data is
     saved, how scenes load.
   - **Project settings that change how code must behave:** active input handling, Enter Play Mode Options (domain
     reload off: Solid 14), the scripting backend for the target platform.

   Sort what you find:
   - **Fills a role** in The stack → a `Docs/STACK.md` row.
   - **A system worth considering:** something features will build on or must respect, such as networking, a UI
     framework, asset or scene loading, localization, analytics, or a gameplay framework → `Docs/STACK.md` › Other
     systems.
   - **Clashes:** two libraries for one role, a library that differs from the user's own stack, or existing code that
     goes against the architecture (singletons, static managers, scene lookups, code outside feature folders).
   - **Skip:** art, audio, sample scenes, demos, and editor tools that don't change how code is written.
3. **Ask, in one message, only what you couldn't find**, then wait:
   - the game's name, used for `Assets/<GameName>/`, namespaces and assemblies (PascalCase, no spaces),
   - the platform it ships on (for example WebGL on itch.io),
   - local only (Players on one computer) or online. Local is the default: no netcode,
   - whether they keep a stack they reuse across games: a folder or repo with a `STACK.md`, and maybe `Templates/`,
   - the review: the roles you'd fill and with what, the other systems, and each clash with its options and your
     recommendation.
4. **Copy the templates**, filling `<GameName>` and the project line:
   - `AGENTS.md` and `CLAUDE.md` (a single `@AGENTS.md` line, so every Claude Code version loads AGENTS.md).
   - `Docs/MAP.md`, `Docs/GAME.md`, `Docs/BUGS.md`, `Docs/Plans/README.md`.
   - `.claude/settings.json`: if one exists, merge into it, keeping its entries and adding the missing ones.
   - Never overwrite an existing file. Show what would change and ask.
5. **Write `Docs/STACK.md`**, the libraries this game uses:
   - Start from the user's own stack if they keep one (its `STACK.md`, and its `Templates/` to `Docs/Templates/`), or
     from the template's `Docs/STACK.md`.
   - Then match it to the review: the user's answers settle the clashes, roles the project already fills keep that
     library unless they chose otherwise, and the systems worth considering go under Other systems.
   - Each row gets the library's assembly name, the few API lines the AI needs (from the library's own docs in the
     project when needed) and what to avoid. "None" is a fine answer for a role.
6. **The game folder:** use the folder where the game's code already lives, or create `Assets/<GameName>/`. No code:
   Bootstrap and the features are written by the first plan that needs them. Don't move or change existing code.
7. **`.gitignore`:** make sure `Library/`, `Temp/`, `Logs/`, `UserSettings/`, `obj/`, build folders and
   `.claude/settings.local.json` are ignored.
8. **Libraries:** list the ones `Docs/STACK.md` names that aren't installed, and ask before adding anything.
9. **Commit** on a new branch `quick/tai-unity-setup`: `[Bootstrap] Set up tai-unity`.
10. **Report:** what was created and where; the stack in a few lines (roles filled, clashes settled, other systems);
    existing code that doesn't fit the architecture yet, with the first plan you'd suggest to bring it into features;
    what to fill in `Docs/GAME.md`; and the next step (`/tai-unity:plan <first feature>`).
