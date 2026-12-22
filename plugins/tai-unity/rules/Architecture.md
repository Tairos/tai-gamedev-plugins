# Architecture

How a game is put together. Read it before planning or building anything that adds a feature, a link between features,
an event or a spawned object. The libraries that fill each role are in the game's `Docs/STACK.md` (The stack, below).

## In one minute

- The game is a set of **features** (Player, Enemies, Score, Input, Audio…). Each does one job and lives in one folder:
  `Assets/<GameName>/<Feature>/`.
- Inside a feature, the **service** (plain C#) decides, and the **view** (a MonoBehaviour on a prefab) shows things and
  reports what happened. The **config** (a ScriptableObject) holds the numbers the user tweaks, and the **installer**
  registers the feature's parts with the dependency injection container.
- **Features use each other** through injected services, one way only, as listed in "Who uses who" in `Docs/MAP.md`.
- **Game-wide facts** go on the event bus (one injected instance). Use a plain C# event when the listener can reach the
  source.
- **Bootstrap** creates the event bus, runs every installer and holds the subscribers. It never holds game rules.
- **Everything in a scene is a prefab.**

## A feature, folder by folder

```
Assets/<GameName>/Player/
├── README.md                    the feature page (rules/Docs.md)
├── Scripts/
│   ├── <GameName>.Player.asmdef  its references = the libraries and features it uses
│   ├── PlayerInstaller.cs       on the prefab root: everything the feature is made of
│   ├── PlayerService.cs         the rules; drives the view
│   ├── PlayerView.cs            shows, animates, plays feedbacks, reports. No rules
│   ├── PlayerConfig.cs          the tweakable fields, with tooltips
│   ├── IPlayerService.cs        only when another feature uses Player
│   └── Events/PlayerJumpedEvent.cs
├── Prefabs/Player.prefab        root: PlayerInstaller; children: the views
├── Config/PlayerConfig.asset    the numbers
├── Art/  Audio/                 only when the feature has some
└── Tests/                       EditMode tests of the service's rules, own asmdef
```

- The feature's README starts from this plugin's `templates/feature/README.md`. Its code starts from the game's code
  templates (`Docs/STACK.md` › Code templates) or, if it has none, from the patterns in this file.
- Start with one service per feature. Split it (in a plan) when it does more than one clear job.
- Add an interface only when another feature uses the service. Inside the feature, use the class.

## Inside a feature: the service drives the view

- The view never decides. It has C# events for what happened (`OnHitWall`, `OnClicked`) and methods for what to show
  (`PlayJump()`, `SetHealth(int)`).
- The service gets the view injected, listens to its events, applies the rules and calls its methods.
- Services that need the game loop are registered as entry points of the dependency injection container, so it starts
  and ticks them (`Docs/STACK.md` › Dependency injection). They drop their subscriptions and cancel their async work
  when they're disposed.
- Player controls come from the `Input` feature's service, not from views.

## Between features: who uses who

- A feature may inject another feature's service interface when the link is in "Who uses who" in `Docs/MAP.md` (a new
  link is approved in the plan) and it goes **one way only**. Unity refuses circular assembly references.
- Listening to another feature's events also needs its assembly, to see the event type, so it counts as a link too.
- **Would it make a circle?** (A uses B, and now B must react to A.) Don't add the link. Add a **subscriber** in
  Bootstrap: it references both, listens to one and calls the other. It only forwards; the feature it calls decides.

## How to talk: pick one

| Situation | Use | Example |
|---|---|---|
| A view tells its service something happened | C# event on the view | `PlayerView.OnHitWall` |
| A feature needs another to do or answer something | Inject that feature's interface (one-way link) | `IScoreService.Add(10)` |
| A feature reacts to something in a feature it already uses | C# event on that feature's interface | `IPlayerService.OnDeath` |
| A game-wide fact with unknown listeners, raised by many or short-lived sources | The event bus | `EnemyDiedEvent`, raised by every enemy |
| The reaction would need a link that makes a circle | Subscriber in Bootstrap | `ScoreToPlayerSubscriber` |

## The event bus

- Bootstrap creates one instance per scope, and features get it injected (`Docs/STACK.md` › Event bus).
- A subscription gives back something to dispose. Keep it and dispose it when the listener's lifetime ends: a service
  when it's disposed, a view in `OnDisable()`.
- Raise a fact only after the work is done. Something that needs an answer is a direct call, not an event.
- Events are `readonly struct …Event`, named as a fact in the past tense, in the sender's `Scripts/Events/`.

## Bootstrap

- `Assets/<GameName>/Bootstrap/`: the dependency injection scope and its asmdef, `Subscribers/`, `Bootstrap.prefab`, and
  its README. One Bootstrap prefab in every scene.
- It creates the event bus, runs the installers in its list (set in the Inspector) and registers the subscribers. It
  references every feature it wires; no feature references Bootstrap.
- It's written the first time a feature needs wiring. Its README starts from this plugin's `templates/bootstrap/`.

## Spawning

- Anything spawned at runtime comes from a prefab and is created through the dependency injection container, so its
  views get their dependencies.
- Whoever spawns something owns its despawn, and despawning must be safe at any moment (Solid.md).

## Scenes

- `Assets/<GameName>/Scenes/`, owned by Bootstrap. Scenes only place and connect prefabs.
- Something that must survive scene changes (music, save) gets a parent scope, planned when it's needed.

## The stack

`Docs/STACK.md` says which library fills each role in this game, its assembly name, the few lines of API to use, and
where the code templates are. Read the section of the role your task
touches. Changing a library is a plan of its own.

| Role | Use it for | Avoid |
|---|---|---|
| Dependency injection | Wiring: installers, injection, entry points, spawning | Runtime lookups, singletons, static managers |
| Event bus | Game-wide facts (above) | Facts that need an answer |
| Async | Waits, sequences, loading. Always tied to its owner's lifetime (Solid.md) | Work that can't be cancelled |
| Motion | Code-driven motion, in views | Motion inside services |
| Game feel | Shakes, flashes, punches, sounds: set up on prefabs, played by views | Hard-coding juice in scripts |
| Inspector and validation | Clear Inspectors, catching missing references without Play mode | — |
| Input | The `Input` feature owns it; others use its service | Reading devices anywhere else |
| Config, saves, randomness | Shared modules, when the game needs them | Rewriting what a module already does |
| Asset references | Seeing where an asset is used before changing it | — |

## Assemblies

- One per feature: `<Feature>/Scripts/<GameName>.<Feature>.asmdef`, assembly and namespace `<GameName>.<Feature>`.
- Its references are the libraries it needs (assembly names in `Docs/STACK.md`) plus the features it uses or listens
  to, exactly as in "Who uses who".
- Tests: `<Feature>/Tests/<GameName>.<Feature>.Tests.asmdef`, Editor only, with the test runner references.
- Editor tools only when the user asks: `<Feature>/Editor/` with its own Editor-only asmdef.

## Tests

- Write EditMode tests for a service's rules whenever they decide something: counts, scores, ranges, timers, state
  changes. Don't test feel, visuals or wiring.
- Run them with `unity command test run --mode editor --filter <GameName>.<Feature>`.
- A bug in a rule gets a failing test first, then the fix.
