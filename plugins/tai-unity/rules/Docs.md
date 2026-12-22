# The game's docs

Each doc is shaped by the task that reads it, so a task reads AGENTS.md plus one or two files. Read `Docs/MAP.md`
first, then the READMEs of the features involved, then only the code you need.

| File | What it holds | Limit | Updated |
|---|---|---|---|
| `AGENTS.md` | The game in one line, the rules, the commands, where things are | 80 lines | At init, rarely after |
| `Docs/MAP.md` | Index: features, who uses who, subscribers, scenes, "where is the logic for…" | 80 lines | In the `[Bootstrap]` commit of a change that adds a feature, link, subscriber or scene |
| `Docs/STACK.md` | The libraries, one per role: assembly, the API lines to use, what to avoid, where the code templates are | 120 lines | At init; in the plan that adds or swaps a library |
| `Docs/GAME.md` | The design: the idea, the loop, the rules, controls, what's not in the game, design names without code yet | 150 lines | When the design changes (a Big plan's Goal) |
| `Docs/BUGS.md` | One entry per bug: what was seen, cause, fix, rule | 4 lines per bug | By `/tai-unity:bug` |
| `Docs/Plans/NNN-*.md` | One Medium or Big task, from goal to test results | ~60 lines for Medium | By plan, build, test, wrapup |
| `Docs/Nights/YYYY-MM-DD.md` | One night run's report | — | By `/tai-unity:night`, as it goes |
| `<Feature>/README.md` | What it does, files, Tweak it (with values), connections, Names, Decisions | 120 lines | In the same change as the code, by whoever writes it |

- **No history in docs.** Git has it. A decision is one "why" line in the feature's Decisions; progress lives in plan
  files; MAP and READMEs describe how things are now.
- **When a file passes its limit, split it or cut it.** The limit is part of the rule: a big doc costs tokens in every
  task that reads it.
- **Numbers live with their feature.** The "Tweak it" table in the feature's README lists each config field and its
  current value. There's no separate balancing doc.
- **Names live with their feature** (Conventions § 5).
- MAP.md is an index: one line per item, details in the feature READMEs.
