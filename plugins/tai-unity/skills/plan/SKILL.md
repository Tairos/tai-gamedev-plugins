---
name: plan
description: Plan a change to a tai-unity game - writes a plan file split by feature, with what can go wrong and a playtest checklist, then waits for "go". With no arguments, lists the open plans. Use when the user has an idea for the game, asks for something bigger than a small tweak, wants a plan changed, or asks which plans are open.
compatibility: Needs a coding agent with the full tai-unity plugin installed and access to the Unity project, git and the Unity CLI, such as Claude Code or Codex. Not for chat apps.
argument-hint: "<idea> | <plan number>"
---

Plan: $ARGUMENTS

_Paths below are relative to this skill's folder: turn them into full paths before reading or running them. If `../../rules/` isn't there, stop and say this skill needs the full tai-unity plugin in a coding agent such as Claude Code or Codex. If the request above is still a literal placeholder, use the user's message._

Read `Docs/MAP.md`, the parts of `Docs/GAME.md` this touches, the README of each feature involved, then only the code
you need, and the sections of `Docs/STACK.md` for the libraries it uses. Rules:
`../../rules/Architecture.md` and `../../rules/Solid.md`.
Template: `../../templates/Plan.md`.

## No arguments

List every plan in `Docs/Plans/` whose Status isn't `Done` or `Parked`: number, name, Status, Next. Then stop.

## A plan number

Open that plan and carry on from its Status and Next.

## An idea

1. **Pick the size and say it.** The user can change it.
   - **Small:** inside one feature, a few lines, nothing new. Say it's a quick change and suggest `/tai-unity:quick`.
     Stop.
   - **Medium:** one feature extended or added, or a few features touched lightly.
   - **Big:** a new system, several new features, or a change to how features connect. Write only section 1 (Goal)
     first, set Status `Goal draft`, report, and wait for "ok" before the rest.
2. **Write `Docs/Plans/NNN-short-name.md`** from the template, with the next free number:
   - **Features:** each one touched, and any new feature. The user approves new features with the plan.
   - **New links:** every new use, event listened to or subscriber. No circles in "Who uses who": a circle becomes a
     subscriber in Bootstrap.
   - **Libraries:** only those in `Docs/STACK.md`. A new or swapped library is its own change to STACK.md, approved with
     the plan.
   - **How it works:** plain words first, then the parts per feature with class and method names.
   - **What can go wrong:** for each part with state, timing or objects that come and go, say what the code does if it
     overlaps with itself or another action, is interrupted, runs twice, its object is destroyed halfway, the frame rate
     is low, or the player Retries in the middle.
   - **Risk:** High when it has state, async waits, physics, spawning or despawning, or scene changes. Otherwise Normal.
   - **Names:** each new name, checked free with `../../scripts/find-name.sh <word>`.
   - **Tests:** the rules worth an EditMode test.
   - **Playtest checklist:** the scene to open, the happy path, and "try to break it" lines that come from "What can go
     wrong". Plus AI checks (`eval` lines) for a night run or `/tai-unity:test <plan> play`.
   - A Medium plan fits on one screen, about 60 lines.
3. **Change nothing but the plan file.** No editor commands.
4. **Set Status `Plan draft`, report** in the AGENTS.md format, and wait. On "go", set Status `Plan approved` and follow
   `../build/SKILL.md` for this plan.
