# tai-ideas-gen

Generate game ideas with an AI and take the best ones from a one-line spark to an MVP scope. Branch freely and go deeper
on the ideas you like. The AI proposes and you choose.

Works in Claude Code, Codex and other AI tools that read [Agent Skills](https://agentskills.io).

## Phases

The workflow adapts the Design Council's Double Diamond for exploratory game brainstorming:

| Phase | Output | Question | Skill |
|---|---|---|---|
| **Discover** | **Spark** | What caught our imagination? A one-liner, even if it's abstract or not yet playable | `discover` |
| **Define** | **Concept** | How could this become something you play? | `define` |
| **Develop** | **Holistic Vision** | How do mechanics, theme, and presentation work together to create the intended player experience? | `develop` |
| **Deliver** | **MVP scope** | What goes into the first playable version, which references shape it, and what's left out? | `deliver` |

Spark → Concept → Holistic Vision → MVP scope is about depth, not a march toward one winner. The full phase definitions and the
reference matrix are in [game-ai-brainstorming-template](https://github.com/Tairos/game-ai-brainstorming-template).

## Start a project

Run `/tai-ideas-gen:init` in Claude Code or ask the agent to “initialize a game idea project here.” Setup creates the offline map, a short project README, and folders for sessions, concepts, visions, and MVP scopes. Run it again to reopen the project. You can also start with Discover and a spark.

One project can hold several brainstorming sessions. An idea can draw on multiple sessions, and multiple MVP scopes can grow from the ideas in the same project.

## Use it

| Tool | How |
|---|---|
| Claude Code | `/tai-ideas-gen:discover a city that dreams`, or just ask it to brainstorm game ideas |
| Codex | `$tai-ideas-gen:discover a city that dreams`, or just ask it to brainstorm game ideas |

Supply one or several starting sparks, for example "branch these sparks: gardening with gravity; a dungeon that wants you
to leave". If you give none, it asks for one.

Continue with a selected record, for example:

| Request | Saved output |
|---|---|
| `/tai-ideas-gen:define S3` | A concept with a player role, interaction, and meaningful decision |
| `/tai-ideas-gen:develop C1` | A Holistic Vision showing a play loop, interacting rules, and variation |
| `/tai-ideas-gen:deliver V1` | An MVP scope with a playable slice, scope cuts, references, and a playtest |

Each phase keeps its own Markdown brief at the project root, for example `2- Concepts/C1.md`, `3- Visions/V1.md`, and `4- MVPs/MVP-1.md`. Define illustrates the core interaction. Develop explores themes, embeds comparison images in the vision brief, and records the user’s selection. Deliver carries that choice into the MVP scope and its reference matrix. Substitute the IDs from your project. Each new brief links to its sources so you can explore several visions from one concept.

## The idea map

Every Discover turn saves the sparks, their parents and your feedback to an offline HTML map. In a project, the first
turn copies the skill's `assets/map.html` to `1- Sparks/map.html`; a project made from the brainstorming template keeps
using its own `assets/map.html`. Refresh the page after each turn to see the new branches.

## Work on sparks inside the conversation

Connect the map server to a project, then ask **“Open the spark map.”** Choose the active conversation once in the map toolbar under **Connected to**. Select a card to save feedback or change its status. Choose **Branch** to request children, **Combine** to choose a second parent, or **Ask** to discuss the spark. All three use the active connection across cards until you switch it in the toolbar. Open the same project map in ChatGPT and Claude to list both. Each entry shows its host name and a short ID so you can distinguish two chats in the same app. The picker defaults to the current chat and remembers your choice while that view stays open.

Feedback and status edits are saved to the shared project and appear in both maps. Only the selected conversation receives a branch, combine, or question prompt. Keep its map view open for delivery. If the destination stops responding, the request expires after two minutes without switching chats.

When the assistant saves new cards, the open map picks them up automatically. If the host declines a message, the panel provides the request to paste into chat.

The server reads and writes the existing project's map, including legacy maps. Each server instance serves one map. Run `init` first for a new project and give Discover a starting spark in chat. Opening the HTML file directly gives you the offline viewer.

### Connect a project

On macOS or Linux with `uv` installed, run the following from the repository root, substituting the path to your project's map. The server listens on loopback at `http://127.0.0.1:8765/mcp`.

```sh
uv run plugins/tai-ideas-gen/map-app/server.py \
  --map "/absolute/path/to/your/project/1- Sparks/map.html" \
  --transport streamable-http
```

- **ChatGPT** — Register the endpoint as a custom MCP app, enable it in the project conversation, and ask to open the map. A private endpoint can use [OpenAI's Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels) on supported accounts.
- **Claude** — Add the service as a [custom connector](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp), enable it in the conversation, and ask to open the map. For a remote connection, route an authenticated HTTPS endpoint to the local service. Configure the proxy to forward the local Host header. Anyone with access to this connector can read and edit its project.
- **Local MCP clients** — Configure a stdio server with command `uv` and arguments `["run", "/absolute/path/to/map-app/server.py", "--map", "/absolute/path/to/project/1- Sparks/map.html"]`. Clients with MCP Apps support can display the interactive view. Other clients can use the same tools in chat.

## What's in this plugin

| Folder | What's inside |
|---|---|
| `skills/init/` | Create or reopen an idea project |
| `skills/discover/` | The Discover skill, its technique menu, and in `assets/` the empty map and its data format |
| `skills/define/`, `skills/develop/`, `skills/deliver/` | Create playable concepts, Holistic Visions, and MVP scopes |
| `map-app/` | Project-scoped MCP server and interactive map controls |
