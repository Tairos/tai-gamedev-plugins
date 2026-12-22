# tai-unity

Build Unity prototypes with an AI agent, feature by feature, while you stay in control. You decide what to build and you play
it. The AI plans the work, writes the code, has a fresh checker review it for bugs and plan gaps, and commits one feature at
a time. It reads only what each task needs.

Works in Claude Code, Codex and other agents that read [Agent Skills](https://agentskills.io). It needs the Unity editor
and git on your computer.

## Feature first

Everything is organized around **features**: Player, Enemies, Score, Input, Menu. A feature is one responsibility and
one folder, and it owns its files, its numbers, its names and its README. Plans list the features they touch, the
AI writes each file into its feature's folder, a fresh checker reviews the code for bugs and plan gaps, and every commit
holds one feature. Features use each other one way only, and **Bootstrap** wires them together without holding any game rules.

## Set up a game

1. Install the plugin (see the marketplace [README](../../README.md)).
2. Open the Unity project, connect the Unity CLI (`unity status` shows the editor) and run `/tai-unity:init`. It reviews
   the project first: its packages, imported assets, settings and any existing code, looking for the libraries and
   systems that shape the architecture and anything that clashes with it. Then it asks the game's name, platform,
   whether it's local or online, and what to do about each clash, and writes the game's docs, `STACK.md` and settings.
   It writes no code and moves nothing: Bootstrap and the features come with the first plan that needs them, and the
   report suggests the first plan for existing code that doesn't fit yet.
3. Fill in `Docs/GAME.md` with the game's idea, or ask the AI to draft it with you.

## Your stack

Each game lists its libraries in `Docs/STACK.md`, one per role (dependency injection, event bus, async work, motion,
game feel, Inspector validation, input, saves), with the few lines of API the AI needs, what to avoid, and where the
game's code templates are.

`/tai-unity:init` writes it. If you reuse a stack across games, keep it in a folder or repo with a `STACK.md` and an
optional `Templates/` folder of code templates, and `init` copies both into the game, then matches them to what the project
already has. Otherwise it drafts `STACK.md` from its review of the project and asks about the rest. Systems that don't
fill a role but matter to features, such as networking, a UI framework or localization, go under Other systems. The architecture needs a dependency injection container and an event
bus.

## Commands

You don't have to type them. Say what you want ("go", "can you continue with the plan?", "the map didn't load after Retry",
"I'm going to sleep, finish it") and the AI starts the command that fits. Only `init` waits for you to type it.

Commands are written in Claude Code's form. In Codex, type `$tai-unity:plan` instead of `/tai-unity:plan`, and so on.

| Command | What it does |
|---|---|
| `/tai-unity:init` | Reviews the project's libraries and code, then sets up the game's docs, stack and settings. No code |
| `/tai-unity:plan <idea>` | Writes a plan split by feature, then waits for "go". With nothing after it, lists the open plans |
| `/tai-unity:build <plan>` | Builds an approved plan: the AI writes the code → a fresh checker reviews it for bugs and plan gaps → fixes → one commit per feature, Bootstrap last |
| `/tai-unity:night <list>` | Builds a whole list while you sleep, without waiting, and leaves a morning report |
| `/tai-unity:test <plan> [play]` | Compiles, runs the tests, gives you the playtest checklist. `play`: the AI plays once |
| `/tai-unity:quick <change>` | A small change on its own branch, same commit rule |
| `/tai-unity:bug <what you saw>` | Finds the root cause, fixes it, writes it in `Docs/BUGS.md` |
| `/tai-unity:learn <lesson>` | Moves a lesson into this plugin's rules, so every game gets it |
| `/tai-unity:explain <thing>` | Where something is and how it works. Changes nothing |
| `/tai-unity:wrapup <plan>` | Brings the docs up to date and readies the branch for you to merge |

The AI also loads `tai-unity:rules` by itself whenever it writes or changes code outside these commands.

## A feature, during the day

1. `/tai-unity:plan double jump` writes `Docs/Plans/003-double-jump.md`: the goal, how it works, the features it
   touches, what can go wrong (overlaps, interruptions, running twice, low frame rate), the names, the tests, and your
   playtest checklist. You read it and say **go**.
2. Before the first edit, the AI notes which files you had already changed: your notes, your art, a number you were tuning.
   They stay out of its commits. If the task needs to change one of them, it asks you what to do with that file.
3. The AI writes the code itself, on your checkout, with the editor open. It makes prefabs and config assets in the editor,
   compiles, and runs the feature's tests.
4. The **checker** starts fresh and reviews the task's changes for bugs and plan gaps: soundness first (the Solid rules),
   then the architecture. It can only read. The AI fixes what it finds and asks it again, at most twice.
5. The AI commits one feature at a time, used features first, and Bootstrap last:

   ```
   [Input]     Expose the jump action for a second jump
   [Player]    Double jump: a second jump in the air at 80% of the first's height
   [HUD]       Jumps-left counter
   [Bootstrap] Wire double jump: HUD in the Game scene, installer list, MAP
   ```

6. You get the report with a **Try this** list, including ways to try to break it, and a **Plugin** line if something in
   tai-unity itself got in the way. You play, then run `/tai-unity:wrapup 003` and merge the branch into `main` yourself.

## A night

`/tai-unity:night` with your list, before you go to sleep. Start the session in a mode that doesn't stop for approvals (auto mode in Claude Code) so nothing waits for a click.
For each item, one after another (there's one Unity editor): the AI plans it, a fresh **builder** writes the code from the
plan and does one quick Play check that leaves the editor clean, a fresh checker reviews it, and the AI commits per feature
with Bootstrap last. The builder is only for night runs, so every item starts clean. Questions it would have asked get the recommended answer and
are listed under **Decided for you**. An item that still fails after two fix rounds is stashed, not deleted, and the
night moves on. The stash takes only that item's files: the ones you had unfinished stay in the folder.
Two failed items in a row end the night. Everything lands on a `night/<date>` branch and in `Docs/Nights/<date>.md`, written as it goes.

## Bugs and lessons

- `/tai-unity:bug the Map didn't load after Retry` finds the root cause (the decision in the code, not the symptom),
  fixes it and adds four lines to `Docs/BUGS.md`: what you saw, the cause, the fix, the rule.
- `/tai-unity:learn` turns a lesson into a rule in this plugin, so the next game starts with it. Set the plugin's
  **Folder for new rules** option to your own copy of this repo (in Claude Code: `/plugin` › Installed › tai-unity ›
  Configure options); `learn` writes there and bumps the version.

## What a game looks like

```
<project root>
├── AGENTS.md                  read every session: the game, the rules, the commands
├── CLAUDE.md                  one line, @AGENTS.md, so every Claude Code version loads it
├── .claude/settings.json      turns tai-unity on for this repo; git guardrails
├── Docs/
│   ├── MAP.md                 index: features, who uses who, scenes, where the logic is
│   ├── GAME.md                the design: the loop, the rules, the controls
│   ├── STACK.md               the libraries, one per role, and how to use them here
│   ├── Templates/             the game's code templates, if its stack has some
│   ├── BUGS.md                bug → root cause → rule
│   ├── Plans/003-double-jump.md
│   └── Nights/2026-11-14.md
└── Assets/<GameName>/
    ├── Bootstrap/             the dependency injection scope, subscribers, Bootstrap prefab
    ├── Scenes/                only place prefabs
    └── Player/                one folder = one feature = one commit
        ├── README.md          what it does, files, numbers, connections, names, decisions
        ├── Scripts/  Prefabs/  Config/  Art/  Audio/
        └── Tests/             EditMode tests of the service's rules
```

Each feature owns its names in its README's **Names** table. Before naming something, the AI searches every Names table
(`scripts/find-name.sh`), so two features never share a name or reuse another's banned word.

## What's in this plugin

| Folder | What's inside |
|---|---|
| `skills/` | The commands above, plus `rules` (loaded by the AI when it writes code) |
| `agents/` | `checker`, started fresh to review each task for bugs and plan gaps, and `builder`, which writes the code in night runs only |
| `hooks/` | One check: Claude Code can't finish its turn while the game's code doesn't compile. It runs only in a tai-unity game with the editor open and out of Play mode |
| `rules/` | `Architecture`, `Solid`, `Conventions`, `Git`, `Unity`, `Docs`: read only by the tasks that need them |
| `templates/` | The game's starting docs and settings (with a blank `STACK.md`), a plan, the feature and Bootstrap READMEs |
| `scripts/` | `feature-changes.sh` (keeps your unfinished files apart, groups the task's by feature, stages or stashes them), its test `feature-changes.test.sh`, `compile-check.sh` (the check in `hooks/`) with its test, and `find-name.sh` (is a name taken?) |

The AI always sees each command's one-paragraph description, so it knows when to start it, and reads the rest only when it
does. `init` stays hidden until you type it.
