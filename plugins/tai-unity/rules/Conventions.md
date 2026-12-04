# Conventions

How the project is organized and named, so the user can always find things. Features are the main angle for everything:
planning, building, docs and commits. Naming and code layout follow the
[Unity Style Guide](https://github.com/justinwasilenko/Unity-Style-Guide), except for its project structure and comment
rules, which this file replaces.

## 1. Features first

- A **feature** is one responsibility: Player, Enemies, Score, Menu… Every file belongs to exactly one feature.
- Before adding anything, decide which feature owns it. If none fits, propose a new feature in the plan; never create
  one without the user's approval.
- **There is no "Core".** Shared services are features too (`Input`, `Audio`, `Save`).
- Each feature owns its public parts: the interfaces, events and config other features use live in its folder.
- **Bootstrap is the glue.** It wires features and holds subscribers. No game rules, ever.

## 2. Folders

```
Assets/
├── …imported stuff (packages, store assets, plugins)   ← don't edit, don't add our files here
└── <GameName>/
    ├── Bootstrap/      the dependency injection scope, Subscribers/, Bootstrap.prefab, README.md
    ├── Scenes/         owned by Bootstrap
    └── <Feature>/
        ├── README.md
        ├── Scripts/    (Events/ inside; Editor/ only if the user asks)
        ├── Prefabs/
        ├── Config/     every tweakable value (ScriptableObject assets)
        ├── Art/        sprites, models, materials, animations
        ├── Audio/
        └── Tests/
```

- Create a folder only when its first file needs it.
- An imported asset needs changes? Copy it into the feature's folder first, then change the copy.

## 3. Naming code

| What | Rule | Example |
|---|---|---|
| Types, methods, properties, constants, static and public fields, enum types and values | PascalCase | `PlayerService`, `MaxClicks` |
| Private fields | `_camelCase` | `_clickCount` |
| Local variables and parameters | camelCase | `clickCount` |
| Interfaces | `I` + PascalCase | `IScoreService` |
| Methods | Start with a verb, with enough context | `Fire`, `GetArmOffset` (not `ProcessData`) |
| Yes/no questions without side effects | `Is`, `Has`, `Can`, `Was` | `IsDead`, `HasWeapon` |
| Events, and methods that raise or handle them | `On` + something specific | `OnDeath`, `OnViewClicked` (not `OnData`) |
| Booleans | A state, not an action in progress | `IsVisible`, `_hasKey` (not `IsRunning`) |
| Enums | Singular. `[Flags]` enums plural, with `None = 0` | `WeaponType.Knife` |
| Collections | Plural nouns | `Targets` (not `TargetList`) |

- Names don't repeat their context: inside `PlayerService`, `Speed`, not `PlayerSpeed`.
- Acronyms of up to 3 letters in capitals (`UI`, `HUD`), 4 or more in PascalCase.
- Two booleans that depend on each other become one enum (Solid 5).
- File name = type name. One public type per file.
- Namespace and assembly: `<GameName>.<Feature>`.
- Async methods end in `Async`, return the async type in `Docs/STACK.md` and take their owner's cancellation token.

| Suffix | What it is | Example |
|---|---|---|
| `…Installer` | Registers the feature's parts with the dependency injection container. On the feature prefab root | `PlayerInstaller` |
| `…Service` | Plain C# with the rules | `PlayerService` |
| `I…Service` | Interface, only when another feature uses the service | `IScoreService` |
| `…View` | MonoBehaviour that shows and reports. No rules | `PlayerView` |
| `…Config` | ScriptableObject with tweakable values | `PlayerConfig` |
| `…Event` | A fact a feature announces: past tense, `readonly struct` | `PlayerJumpedEvent` |
| `…Subscriber` | Bootstrap only: connects two features | `ScoreToPlayerSubscriber` |
| `…Tests` | EditMode tests of one class | `PlayerServiceTests` |

## 4. Naming assets

Pattern: `Prefix_BaseName_Variant_Suffix`, in PascalCase, with `_` only between the parts. No spaces, accents or symbols.
Variants are descriptive (`Bob_Evil`) or two digits (`Rock_01`). Start the base name with what the asset belongs to.

| Asset | Prefix / suffix | Example |
|---|---|---|
| Prefab, ScriptableObject, scene | None | `Player`, `PlayerConfig`, `Game` |
| UI prefab, UI Toolkit file | `UI_` | `UI_MainMenu` |
| Texture | `T_` + map suffix: `_BC` color, `_N` normal, `_AO`, `_E` emissive, `_M` mask, `_MS`, `_A` alpha, `_H` height | `T_Rock_01_N` |
| Sprite | `T_`, plus `_GUI` for UI sprites | `T_Player_Idle`, `T_PlayButton_GUI` |
| Material / variant | `M_` / `MI_` | `M_Rock`, `MI_Rock_Wet` |
| Shader Graph | `MSG_` | `MSG_Water` |
| Physics material | `PM_` | `PM_Ice` |
| Static / skeletal mesh | `SM_` / `SK_` | `SM_Crate`, `SK_Player` |
| Animation clip, audio clip | `A_` | `A_Player_Jump`, `A_Coin_Pickup` |
| Animator controller / avatar mask | `AC_` / `AM_` | `AC_Player` |
| Audio mixer | `MIX_` | `MIX_Main` |
| Particle system / VFX Graph | `PS_` / `VFX_` | `PS_Dust` |
| Font, render texture | `Font_`, `RT_` | `Font_Title`, `RT_Minimap` |
| URP asset / post-process profile | `URP_` / `PP_` | `URP_Web`, `PP_Night` |

## 5. Names: one name per concept

- Every concept has exactly one name: the name of its type in code. Use it everywhere: code, comments, tooltips,
  Inspector labels, logs, player-facing text, commits, and when talking to the user. Never swap in a synonym.
  The one exception: a concept's authored data adds `Config` (`EnemyConfig` is an Enemy's data). Proper nouns are exempt.
- **A name lives in the Names table of the feature that holds its type** (its README). A design word with no code yet
  lives in `Docs/GAME.md` until a feature takes it over.
- **Before naming something, search:** `find-name.sh <word>` (this plugin's `scripts/`) looks through every Names table
  and GAME.md. If the word appears as a name or as a "never call it" word anywhere, pick another.
- Renaming a concept renames it everywhere in the same change: code, assets, docs, its Names row.

## 6. Everything is a prefab

- Everything in a scene is a prefab instance. Scenes only place and connect prefabs.
- Code spawns only what's meant to be spawned (bullets, enemies, pickups), always from a prefab.
- Don't build from code at startup (`new GameObject`, `AddComponent`) anything that could be a prefab.

## 7. Config

- Every number the user might change goes in the feature's `<Feature>Config` asset. No magic numbers in scripts.
- Every serialized field: `[SerializeField] private`, a `[Tooltip]` saying how it affects the game, and `[Range]` or
  `[Min]` when the limits are known. Every reference is marked required, as `Docs/STACK.md` › Inspector and
  validation says, or checked by the installer.
- 5 or more fields: group them (`[Header]`, or the grouping in `Docs/STACK.md`).
- `[CreateAssetMenu(menuName = "<GameName>/<Feature>/…")]` on config classes.
- The feature README's "Tweak it" table lists each field and its current value. Change a value → update the table.

## 8. Comments

- Every class, interface and struct gets one `// RESPONSIBILITY:` line right above it.
- Every event gets a line saying when it's raised and what its values mean. An event struct says it in its RESPONSIBILITY
  line.
- **A non-obvious choice gets a one-line why**: `// Why: …`. The next fresh agent can't ask you, and without it may
  "fix" the choice back into a bug.
- No other comments: names explain the rest. No commented-out code. Format: `// ` and a full sentence.

## 9. Code layout

- Member order: constants → static fields → fields → constructors → properties → events → lifecycle methods → public
  methods → private methods → nested types. Inside a group: public, internal, protected, private, then alphabetical.
- Lifecycle methods (`Awake`, `OnEnable`, `Start`, `Update`, `OnDisable`, `OnDestroy`, `Dispose`, and the entry-point
  methods of the dependency injection container) go in the order they're called.
- No `#region`. Access modifiers always written. `[SerializeField] private`, not public fields.
- `var` only when the type is obvious from the right side. Target-typed `new()`.
- Braces on their own line, always. One-line members use `=>`.
- Block-scoped namespaces (`namespace X { … }`).
- Zero compile warnings, zero errors.
