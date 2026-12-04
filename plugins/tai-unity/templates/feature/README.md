# <Feature>

**Responsibility:** one sentence: what this feature is in charge of, and nothing else.
**State:** Prototype <!-- Prototype → Working → Polished -->

<!-- Under 120 lines. Describes how the feature is now: no history (git has it). -->

## What it does

<!-- 2–4 sentences in plain words, as if explaining to a designer. -->

## Files

| What | Where |
|---|---|
| The rules | `Scripts/<Feature>Service.cs` — `<Method>()` |
| What's shown | `Scripts/<Feature>View.cs` — on `Prefabs/<Feature>.prefab` |
| Wiring | `Scripts/<Feature>Installer.cs` — on the prefab root |
| Tests | `Tests/<Feature>ServiceTests.cs` |
| In the scene | scene `…` → GameObject `…` |

## Tweak it

`Config/<Feature>Config.asset`

| Field | What it changes | Value |
|---|---|---|
| `…` | … | … |

## Connections

<!-- Must match "Who uses who" in Docs/MAP.md. -->
- **Uses:** …
- **Used by:** …
- **Sends events:** …
- **Listens to:** …
- **Installed by:** Bootstrap's dependency injection scope

## Names

The names this feature owns. Before adding one, check it's free: `find-name.sh <word>`.

| Name | What it is | Never call it |
|---|---|---|
| <Feature> | … | … |

## Decisions

<!-- One line per non-obvious choice: what, and why. -->
- …
