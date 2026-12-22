---
name: explain
description: Explain where something is in a tai-unity game and how it works. Read-only. Use when the user asks where something is, how it works, or which number to change.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<thing to find or explain>"
---

Explain: $ARGUMENTS. Change nothing.

_If the request above is still a literal placeholder, use the user's message._

1. Look in `Docs/MAP.md` first, then the feature's README, then the code.
2. Answer with what it does, when it runs, what it talks to, what the user can tweak (config field and current value),
   and where it lives: path → class → method, plus the prefab or scene object.
3. If MAP.md or a README is missing something or is wrong, say so and offer to fix it.
