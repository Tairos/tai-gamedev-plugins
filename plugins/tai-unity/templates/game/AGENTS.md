# AGENTS.md

Rules for any AI working on this game. Read this first, every session.

**Game:** `<GameName>` · Unity `<version>` · `<2D / 3D>` · `<render pipeline>` · ships on `<platform>` · `<local only>`
**Game folder:** `Assets/<GameName>/`
**The user** directs and plays the game, and doesn't read the code. Explain in plain words, and always say where things
live.

## Golden rules

1. **Features first.** Every file belongs to one feature folder, `Assets/<GameName>/<Feature>/`. Bootstrap wires them.
2. **One commit per feature, Bootstrap last.** Each commit holds only one feature's files and talks only about that
   feature.
3. **Solid before clever.** Code survives overlaps, interruptions, running twice and low frame rates. When unsure,
   choose the boring, robust way.
4. **Plan first** for anything beyond a few lines in one feature, and wait for "go", except in a night run.
5. **Never leave the project not compiling.** `unity recompile` after C# changes; zero errors and warnings. Then the
   feature's tests: `unity command test run --mode editor --filter <GameName>.<Feature>`.
6. **Keep the docs true in the same change:** the feature's README, including its Names table, and MAP.md for new
   features, links and scenes.
7. **One name per concept**, the name of its type in code. Check a new name is free before using it.
8. **Expensive editor work** (Play mode, screenshots, whole scene or prefab files) only when the user asks, or in a night
   run.
9. **Report short:** Needs your input / Done / Where / Try this / Next.
10. **English** for code, comments and docs.

Before writing or changing code, load the `tai-unity:rules` skill: it says which rule file each task needs.

## Commands (tai-unity plugin)

The user doesn't have to type these: plain words work too. "Go" builds the plan, "the map didn't load" is a bug, "I'm going
to sleep, finish it" is a night run. Load the skill that fits and follow it.

| Say | What happens |
|---|---|
| `/tai-unity:plan <idea>` | A plan in `Docs/Plans/`, then wait for "go". No arguments: the open plans |
| `/tai-unity:build <plan>` | The AI writes the code, a fresh checker reviews it for bugs and plan gaps, then one commit per feature, Bootstrap last |
| `/tai-unity:night <list>` | The whole list, one item after another, without waiting; a report in `Docs/Nights/` |
| `/tai-unity:test <plan> [play]` | Compile and tests, then the playtest checklist. `play`: the AI plays once |
| `/tai-unity:quick <change>` | A small change on its own branch |
| `/tai-unity:bug <what you saw>` | Root cause, fix, an entry in `Docs/BUGS.md` |
| `/tai-unity:learn <lesson>` | The lesson becomes a rule in the plugin, for every game |
| `/tai-unity:explain <thing>` | Where it is and how it works. Changes nothing |
| `/tai-unity:wrapup <plan>` | Docs up to date, branch ready for the user to merge |

## Where things are

| File | What's in it |
|---|---|
| `Docs/MAP.md` | Start here: features, who uses who, subscribers, scenes, where the logic for each thing is |
| `Docs/GAME.md` | The game's design: the idea, the loop, the rules, the controls |
| `Docs/STACK.md` | The libraries the game uses, one per role, and how to use them here; where the code templates are |
| `Docs/BUGS.md` | Bugs found, their causes and the rules they taught |
| `Docs/Plans/` | One file per Medium or Big task, with its Status and Next |
| `Docs/Nights/` | Night run reports |
| `Assets/<GameName>/<Feature>/README.md` | One feature: what it does, files, numbers, connections, names, decisions |
