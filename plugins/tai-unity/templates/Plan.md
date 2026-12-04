# NNN — <Title>

**Status:** Plan draft
<!-- Goal draft → Goal approved → Plan draft → Plan approved → Building → Testing → Done (or Parked) -->
**Size:** Medium <!-- Medium or Big. Small changes go through /tai-unity:quick and get no plan file. -->
**Risk:** Normal <!-- High when it has state, async waits, physics, spawning or despawning, or scene changes: the builder and checker then run on the strongest model. -->
**Features:** <Feature> (changed) · <Feature> (new)
**New links:** none <!-- e.g. "Player uses Input", "HUD listens to Player", "ScoreToPlayerSubscriber in Bootstrap". No circles. -->
**Branch:** `plan/NNN-short-name`
**Next:** the user reads the plan and says "go"

## Decisions needed

- Nothing
<!-- Questions for the user, each with options and your recommendation. In a night run: "Decided for you" instead, with
the option you took. -->

## 1. Goal

<!-- Big: written and approved before the rest. Medium: 2–3 lines. -->
- **In the user's words:** "…"
- **The player:** what they see, do and feel.
- **Rules:** when X happens → Y.
- **Not included:** …

## 2. How it works

<!-- 3–6 sentences a designer understands: which parts it uses, what it adds, how they talk. -->

## 3. Parts by feature

<!-- One block per feature. Each becomes one commit. Bootstrap last. -->

### <Feature>
- <what changes> — `Assets/<GameName>/<Feature>/Scripts/<File>.cs` (new | changed)

### Bootstrap
- <installer list, subscribers, scene, MAP.md>

## 4. What can go wrong

<!-- For each part with state, timing, or objects that come and go: what the code does if it overlaps with itself or
another action, is interrupted, runs twice, its object is destroyed halfway, the frame rate is low, or the player Retries
in the middle. -->
- **<case>:** <what happens, and why that's safe>

## 5. Names

| Name | Feature | What it is | Never call it |
|---|---|---|---|
| … | … | … | … |

## 6. Tests

- EditMode: <the rule> → `<Feature>/Tests/<Class>Tests.cs`

## 7. Where you'll find it

<!-- Written here, corrected in wrap-up to match what was built. -->
- **Tweak it:** `<Feature>Config` → `<field>` — `Assets/<GameName>/<Feature>/Config/<Feature>Config.asset`
- **Logic:** `<Class>.<Method>()` — `Assets/<GameName>/<Feature>/Scripts/<Class>.cs`
- **In the editor:** scene `…` → GameObject `…`

## 8. Playtest checklist

**Scene:** `Assets/<GameName>/Scenes/<Scene>.unity`

**Happy path**
- [ ] …

**Try to break it** <!-- from section 4 -->
- [ ] …

**AI checks** <!-- for a night run or /tai-unity:test NNN play -->
- [ ] No errors in the Console after ~10 s of play
- [ ] eval: …

## 9. Build notes

<!-- Deviations from the plan, decisions taken while building, checker findings that stayed open. -->

## 10. Test results

- **User:** …
- **AI Play check:** …

## Ideas for later

<!-- Noticed, but out of scope. -->
