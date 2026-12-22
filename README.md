# tai-gamedev-plugins

AI skills for making games: generate game ideas and grow them toward an MVP, and build Unity games feature by feature
with an AI agent. Made by **TAI (Tairos Artificial Intelligence)**.

The skills follow the open [Agent Skills](https://agentskills.io) standard, so they work in **Claude Code**, **Codex**
(including Codex in the ChatGPT app) and other AI coding tools that support it. This repo is also a plugin
**marketplace** that Claude Code and Codex can install from directly.

| Plugin | What it does | Works in |
|---|---|---|
| [`tai-ideas-gen`](plugins/tai-ideas-gen) | Brainstorms game ideas from a one-line spark, branches them freely, and keeps them on an offline HTML idea map. Define, Develop, and Deliver take a selected idea through to an MVP scope | Claude Code, Codex and other Agent Skills tools |
| [`tai-unity`](plugins/tai-unity) | Builds Unity games feature by feature: a plan you approve, a fresh checker that reviews each task for bugs and plan gaps, one commit per feature, overnight runs | Claude Code, Codex and other coding agents |

## Quick start

### Claude Code

```bash
claude plugin marketplace add Tairos/tai-gamedev-plugins
```

```bash
claude plugin install tai-ideas-gen@tai-gamedev-plugins
```

```bash
claude plugin install tai-unity@tai-gamedev-plugins
```

To prepare an empty idea project, type `/tai-ideas-gen:init`. To start with a spark, type `/tai-ideas-gen:discover a city that dreams`. Skills run as `/<plugin>:<skill>`.

### Codex

```bash
codex plugin marketplace add Tairos/tai-gamedev-plugins
```

```bash
codex plugin add tai-ideas-gen@tai-gamedev-plugins
```

```bash
codex plugin add tai-unity@tai-gamedev-plugins
```

Or browse them with `/plugins` inside a session. Start a new session, then type
`$tai-ideas-gen:discover a city that dreams`. Skills run as `$<plugin>:<skill>`.

### Other AI tools

Any tool that supports Agent Skills can use a skill folder as it is (`plugins/<plugin>/skills/<skill>/`): copy it into
the folder where that tool looks for skills.

Each plugin needs a recent version of your tool: run `claude update` or `codex update` if a command above isn't found.

## tai-ideas-gen

Give it one or several starting sparks: an image, a feeling, a mechanic fragment, a "what if?". It answers with new
one-line sparks, each tagged with the spark it came from, using techniques like genre mixing, casualizing a hardcore
mechanic, or unexpected associations:

```
S1: A city that dreams.
S3 ← S1: A city that dreams only when its inhabitants disagree.
```

Branch from any spark, combine sparks, and say which ones you like. Everything goes onto an offline HTML map you open in
your browser. The workflow follows four phases, from Discover (spark) through Define (concept), Develop (Holistic Vision), and Deliver (MVP scope). More in the [plugin's README](plugins/tai-ideas-gen/README.md).

## tai-unity

A feature-first workflow for building Unity prototypes with an AI agent while you stay in control: you decide what to
build and you play it. The game is a set of features, each one responsibility in one folder, and everything follows that
split: plans list the features they touch, each feature owns its README and names, and every commit holds one feature.
A typical feature:

1. `/tai-unity:plan double jump` writes a short plan, including what could go wrong and a playtest checklist. You say
   **go**.
2. The AI writes the code, makes the prefabs in the editor and runs the tests. A fresh checker reviews it for bugs and plan
   gaps.
3. It commits one feature at a time, then hands you a **Try this** list to play.

It needs **Unity** with the Unity CLI connected to your open editor (`unity status` should show it), and **git**. Each
game's `Docs/STACK.md` lists the libraries it uses, one per role (dependency injection, event bus, async work, game
feel…). `/tai-unity:init` writes that file after reviewing your
project's packages, imported assets and code, starting from a stack you reuse across games if you keep one.

All commands, the day-to-day flow and overnight runs are in the [plugin's README](plugins/tai-unity/README.md).

## Make it yours

Keep your own stack, a `STACK.md` plus optional code templates, in a folder or repo you reuse: `/tai-unity:init` copies it
into each new game. To change the workflow itself, fork the repo and add your fork as the marketplace instead
(`claude plugin marketplace add <you>/tai-gamedev-plugins`, or a local folder). To teach `tai-unity` your own rules with
`/tai-unity:learn`, set the plugin's **Folder for new rules** option to that copy.

Questions or problems: open an issue.

## License

[MIT](LICENSE): use, change and share the plugins freely, including in commercial games, as long as you keep the copyright
notice.

## Develop the plugins

- **Edit live:** add your local copy as the marketplace, with `claude plugin marketplace add "/path/to/tai-gamedev-plugins"` or the
  same `codex plugin marketplace add`. Claude Code then reads the files in place, so an edit applies at the next session
  or after `/reload-plugins`.
- **Check after every edit:** `claude plugin validate ./plugins/<plugin>` and `claude plugin validate .`
- **Versions:** people who installed from GitHub get a new version only when `version` in the plugin's
  `.claude-plugin/plugin.json` changes. Bump it with every change you push.

### Add a plugin

1. Create `plugins/tai-<topic>/.claude-plugin/plugin.json` with at least
   `{ "name": "tai-<topic>", "version": "1.0.0", "description": "…", "author": { "name": "Tairos" } }`.
2. Put each skill in `plugins/tai-<topic>/skills/<name>/SKILL.md`. Name skills without the `tai-` prefix (`discover`,
   `research`): the plugin's name already carries it, so they run as `/tai-<topic>:discover`.
3. Add an entry to `plugins` in `.claude-plugin/marketplace.json`. The entry's `name` must equal the plugin.json `name`:

   ```json
   { "name": "tai-<topic>", "source": "./plugins/tai-<topic>", "description": "…" }
   ```

4. To keep a plugin in its own repo instead, use `"source": { "source": "github", "repo": "<owner>/<repo>" }`.
5. Run `claude plugin validate .`

### Keep skills portable

- **Frontmatter:** `name` (the folder's name: lowercase letters, digits and hyphens) and `description` work everywhere.
  Fields like `disable-model-invocation` and `argument-hint` are Claude Code extras that other tools ignore.
- **Run only when asked:** set `disable-model-invocation: true` for Claude Code, and add `agents/openai.yaml` with
  `policy:` / `allow_implicit_invocation: false` in the skill's folder for Codex.
- **Plugin files:** link them with paths relative to the skill's folder (`../../rules/…`). A subagent gets the plugin
  folder in its brief, as in the tai-unity build skill.
- **Self-contained skills:** a skill that doesn't need the rest of its plugin keeps every file inside its own folder and
  links them with relative paths, like `tai-ideas-gen`'s `discover`.
- **Where it runs:** a skill that only works in a coding agent says so in a `compatibility` line in its frontmatter,
  and stops with a clear message when its plugin files aren't there, as the tai-unity skills do.
- **Subagents:** files in a plugin's `agents/` folder load only in Claude Code. A skill that uses them says what to do
  elsewhere.
- **Read-only:** an installed plugin is a copy that is replaced on every update, so a skill never writes into its own
  folder. It copies what it needs into the user's project.
