# Templates

The game's starting docs, a plan, and the READMEs of a feature and of Bootstrap. A game's code templates are listed in
its `Docs/STACK.md` › Code templates.

| Folder or file | Used by | What it is |
|---|---|---|
| `game/` | `/tai-unity:init` | The game's starting docs and settings: `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `Docs/` with `STACK.md` |
| `Plan.md` | `/tai-unity:plan` | A plan file |
| `feature/README.md` | `/tai-unity:build`, and the builder in a night run | A new feature's README |
| `bootstrap/README.md` | The same, the first time a feature needs wiring | Bootstrap's README |

## A new feature

1. Create `Assets/<GameName>/<Feature>/` with the folders its first files need (rules/Conventions.md § 2).
2. Write the code from the game's code templates (`Docs/STACK.md` › Code templates), replacing the placeholder names with
   the feature's and the game's. With no templates, write it from the patterns in rules/Architecture.md: installer,
   service, view, config, an interface only if another feature uses it, and EditMode tests.
3. The asmdef references the libraries the feature uses (assembly names in `Docs/STACK.md`) and the features it uses or
   listens to: exactly the links the plan approved.
4. Keep the patterns of rules/Solid.md: the lifetime token, the state enum, subscriptions in pairs.
5. Fill in the README from `feature/README.md`: Files, Tweak it with the values, Connections, Names (checked free),
   Decisions.
6. In the editor (`unity command eval`): create `Prefabs/<Feature>.prefab` with the installer on the root and the views
   as children, create `Config/<Feature>Config.asset`, wire the installer's references, save. Let Unity make the `.meta`
   files.
7. Put the prefab in the scene, add its installer to Bootstrap's list, and add the feature to `Docs/MAP.md`. These go in
   the `[Bootstrap]` commit.

## Bootstrap, the first time

Write `Assets/<GameName>/Bootstrap/` from the game's code templates (or rules/Architecture.md › Bootstrap) and its
README from `bootstrap/README.md`. Create `Prefabs/Bootstrap.prefab` with the scope on it, and put it in every scene.

A subscriber references the two features it connects, listens to one and calls the other, and is registered by the
scope. Add both features to Bootstrap's asmdef.
