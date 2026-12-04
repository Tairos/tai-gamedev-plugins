# Unity editor

Work happens on the user's checkout, with the editor open. The user plays in that same editor, so every AI session in it
leaves it as it found it.

## Budget

| | During the day | In a night run |
|---|---|---|
| Compile | `unity recompile` after each C# change | Same |
| EditMode tests | The features' tests after each build | Same |
| Play mode | Only when the user asks (`/tai-unity:test <plan> play`) | One check per item: errors only, plus the plan's AI checks |
| Screenshots, images | Only when the user asks | Only when a plan's AI check needs one, small |
| Whole `.unity` / `.prefab` files, long logs | Never. Ask the editor for the one thing with `eval`; errors only, at most 30 lines | Same |
| Batch mode (`unity build`, `unity run`) | Only when the user asks | Never |

## Leave the editor clean

After any AI Play session:

- Exit Play mode.
- Put back every setting you changed: `Time.timeScale`, `Application.targetFrameRate`, quality level, editor prefs.
- Drive the game through its input or public methods. Never write private fields through reflection to force a state;
  if you must, put them back before you exit. *(Jam 2026: leftovers from a scripted test broke the user's next play:
  a Map that wouldn't load and two musics.)*
- Leave the user's scene open, and save only the scenes and assets you meant to change.
- Close any browser tab running a build of the game.

## Commands

The first time in a project, run `unity command` to list what this editor supports and fix this table if a name differs.

| What | Command |
|---|---|
| Editor connected? | `unity status` (shows the project and state) |
| Compile check | `unity recompile` (`--strict` also fails on warnings) |
| Tests | `unity test --mode EditMode --filter <GameName>.<Feature>` |
| List editor commands | `unity command` |
| Enter / exit Play mode | `unity command editor_play` / `unity command editor_stop` |
| Errors only | `unity command get_console_logs --severity error --limit 30` |
| Read or change state, create and wire assets | `unity command eval '<C#>'` |
| Run a menu item | `unity command menu --path "<Menu/Item>"` |
| Screenshot | `unity command capture_game_view` |

Prefer `unity` commands over the Unity MCP tools: they're faster and use fewer tokens.

## Gotchas

- **Stop Play mode before recompiling.** Play mode holds the recompile forever.
- **After a pull or a branch switch, refresh first:** `unity command eval 'UnityEditor.AssetDatabase.Refresh()'`, then
  `unity recompile`.
- **Save after editor changes** (`AssetDatabase.SaveAssets()` and the scenes you changed), so the files on disk match.
- **Let Unity make `.meta` files.** Never write GUIDs by hand.
- **Clear the Console before Play** (Console › Clear on Play), so old errors don't count.
- **Play mode frozen** while Unity is in the background: Project Settings › Player › Run In Background.
- **No editor connected** (`unity status` shows none): ask the user to open the project. In a night run, write it in the
  report and skip the items that need the editor.

## Web builds

When the game ships to the browser (AGENTS.md says so):

- No threads, no `System.IO` files for saves (use the save module in `Docs/STACK.md`, or `PlayerPrefs`), no audio before the first input.
- Browser builds run at a lower and less steady frame rate: Solid 9 matters.
- Make a development build and play it in a browser at least once a week, not only at the end.
