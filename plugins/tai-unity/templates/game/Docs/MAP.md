# Map

Start here to find anything. Each feature's details are in its own README.

<!-- An index, under 80 lines: one line per item. Updated in the [Bootstrap] commit of each change that adds a feature,
a link, a subscriber or a scene. -->

**Game folder:** `Assets/<GameName>/`. Everything else in `Assets/` is imported: don't edit it.

## Features

| Feature | Responsibility (one line) | README |
|---|---|---|
| Bootstrap | Creates the event bus, runs every installer, holds the subscribers. No game rules | `Assets/<GameName>/Bootstrap/README.md` |

## Who uses who

Links go one way only, and together they never form a circle. A circle → a subscriber in Bootstrap instead. The event bus
is created by Bootstrap and can be injected anywhere; it isn't listed.

| Feature | Uses (services) | Listens to (events from) |
|---|---|---|
| Bootstrap | Every feature it wires | — |

**Subscribers in Bootstrap**

| Subscriber | Connects | Why it's there |
|---|---|---|
| — | — | — |

## Scenes

| Scene | What it's for | Path |
|---|---|---|
| — | — | `Assets/<GameName>/Scenes/…` |

## Where is the logic for…?

<!-- One line per question the user might ask, for example:
- …jumping? → Player › `PlayerService.TryJump()` — `Assets/<GameName>/Player/Scripts/PlayerService.cs`
-->
