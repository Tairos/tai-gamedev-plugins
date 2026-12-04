# Stack

The libraries this game uses, one row per role. The tai-unity rules say what each role is for; this file says which
library fills it and how to use it here. Read the section of the role your task touches. Under 120 lines.

<!-- Written by /tai-unity:init: copied from the user's own stack, or drafted from Packages/manifest.json and confirmed
with the user. Changed only through a plan that adds or swaps a library. -->

## Roles

<!-- Write "none" for a role the game doesn't fill, and add a row for any other role it needs. -->

| Role | Library | Assembly | Notes |
|---|---|---|---|
| Dependency injection | … | … | Installers, injection, entry points, spawning |
| Event bus | … | … | Game-wide facts |
| Async | … | … | Waits, sequences, loading; always cancellable |
| Motion | … | … | Code-driven motion, played by views |
| Game feel | … | … | Shakes, flashes, punches, sounds: set up on prefabs, played by views |
| Inspector and validation | … | … | Required references, grouping, catching missing references without Play mode |
| Input | … | … | Owned by the `Input` feature |
| Config, saves, randomness | … | … | Shared modules, when the game needs them |
| Asset references | … | … | Seeing where an asset is used |

## How to use each one

<!-- One short section per role the game fills: the few lines of API the AI needs, in this project's words, and what to
avoid. Leave out roles marked "none". -->

### Dependency injection: …

- **Installer:** how a feature's installer registers its config, views and service.
- **Entry points:** how a service gets start, tick or async start, and where it disposes.
- **Spawning:** how to create a prefab instance so its views get their dependencies.
- **Bootstrap scope:** the scope class, how it runs the installers in its list and registers subscribers.
- **Persistent scope:** how something survives scene changes.
- **Avoid:** …

### Event bus: …

- **Create:** one instance per scope, made by Bootstrap and injected into features.
- **Raise:** …
- **Listen:** how a subscription is kept and disposed.
- **Event type:** `readonly struct …Event`, plus the marker interface if the library needs one.

### Async: …

- Return type and naming (`…Async`), how to start fire-and-forget work with its owner's token, and what to avoid.

## Other systems

<!-- Systems in the project that features build on or must respect without filling a role above: networking, a UI
framework, asset or scene loading, localization, analytics, a gameplay framework. Found by /tai-unity:init's review. -->

| System | Library | Where | How features use it |
|---|---|---|---|
| — | — | — | — |

## Code templates

<!-- Where this game's code templates are, for example `Docs/Templates/` with feature/ and bootstrap/ and a README on how
to use them. Write "none" when there are none: the builder then writes each file from the patterns in the rules. -->
