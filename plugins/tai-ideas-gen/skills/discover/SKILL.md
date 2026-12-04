---
name: discover
description: Generate and branch one-line game idea sparks from one or several starting sparks. Use for open-ended game ideation, unexpected associations, genre mixes, and mechanic transformations; not for defining full gameplay or planning prototypes.
---

# Discover → Spark

Generate sparks: one-liners that kick off ideas. A spark can be an image, feeling, theme, contradiction, mechanic fragment, or “what if?”. It need not describe something playable or even something we can picture yet. Do not expand it into a pitch, core loop, rules, feasibility assessment, or prototype plan.

## Starting points

Use one or several starting sparks supplied in the request or unambiguously identified in the conversation. If none are available, ask for a starting spark or several and wait. Do not substitute your own starting point. A vague sentence is sufficient; do not turn it into a questionnaire or require a problem to solve.

Preserve the starting wording. When multiple sparks are supplied, explore them individually and combine them where interesting; do not silently collapse them into one premise. Respect explicit constraints, but do not import assumptions about genre, engine, budget, audience, or game-jam scope.

## Branching

Read [the technique menu](references/techniques.md) when generating sparks. Choose varied techniques that suit the input; do not mechanically apply every technique or force every spark into a gameplay mechanic. Include close associations and more distant departures when breadth is requested.

Branch from starting sparks and from generated sparks. Any descendant may become the next starting point. It is fine to lose the original thematic focus: ancestry records how an idea arose, not a requirement to justify it against the root. Combinations can have multiple parents.

Favor meaningfully different provocations over repeated wording or many cosmetic versions of one idea. Keep surprising or unresolved sparks; lack of a known implementation is not a reason to discard them. Do not rank a winner or move to Define without the user asking. Incorporate feedback without treating approval of a spark as approval of an entire game.

## Check for existing sparks

Before assigning a new ID, compare each user starting spark and each assistant proposal with the existing map and the current batch. Compare their central idea, emotional promise, and relationships between characters or actions, not just wording or tags. Read fuller user feedback when a short title leaves the meaning unclear. A different setting, presentation, or example does not necessarily make a different idea.

When there is a plausible overlap, briefly name the existing IDs, explain the shared idea and any meaningful difference, and ask whether the user sees them as the same idea, a refinement, or separate branches. Bundle closely related comparisons rather than interrupting for every spark. Do not automatically merge, discard, reparent, or change authorship or disposition. A similarity link is not an ancestry link.

If that decision is pending, record the possible overlap and the user's wording in feedback on the relevant existing sparks; do not create another record just to hold an unresolved restatement. Continue unrelated exploration when useful. For assistant-generated near-duplicates, revise toward a meaningfully different spark or offer them as a possible refinement instead of presenting them as unquestionably new. If both IDs already exist, preserve both records and descendants until the user decides how they relate. Record the answer before making any agreed consolidation, preserving provenance and valid parent links.

This is a comparison against the project's existing sparks, not an originality claim about published games. If the user requests comparisons with existing games, research those separately and distinguish sourced similarities from interpretation.

When branching or combining existing sparks, use the parent IDs identified in the request and read their feedback first. A question about a spark starts a discussion. Create a new spark when the user asks for one.

## Output

Match the requested number and branching depth. When unspecified, start with a manageable batch of about 8–12 new sparks; do not recursively expand without a stopping point.

Each spark’s creative content is exactly one sentence on one line. Use lightweight IDs and parent labels outside that sentence to make branches traceable, for example `S3 ← S1: A city that dreams only when its inhabitants disagree.` Use multiple parent IDs for combinations. Keep existing IDs when continuing an identified tree and avoid duplicates. Parent labels are bookkeeping, not extra pitch content.

A flat list with parent labels is usually enough; group by parent when it improves readability. Do not append an explanation, evaluation, or question to every spark. Technique names can be group labels when useful, but should not overwhelm the ideas.

Return sparks in the conversation and save them to the project's spark map on every brainstorming turn.

If project map tools are available, read the current records and revision with `read_map`. Use `edit_spark` for feedback and disposition and `add_sparks` for new sparks. Use the returned IDs. On a revision conflict, reread the map and check whether the change already landed before retrying.

Without map tools, use the project map the user identified, or look for `1- Sparks/map.html` and the legacy paths `brainstorm/map.html` and `assets/map.html`. If multiple maps match, ask which to use. If the user refers to an existing spark ID and its map is missing, ask for that project or map before proceeding. When starting fresh, follow the [project setup instructions](../init/SKILL.md) through map and folder creation, then continue here with the supplied spark. For a standalone copy of Discover without the setup skill, copy [the bundled empty map](assets/map.html) to `1- Sparks/map.html` in the chosen project. Keep the installed template read-only. On the first brainstorming turn in an empty map, set its premise from the user's starting spark or sparks. Read [the map format](assets/map-format.md) and existing map data before assigning IDs or generating branches. Update the embedded JSON in place, preserving the offline renderer, existing sparks, wording, IDs, ancestry, and feedback; do not overwrite the tree with only the latest batch. Record new user starting sparks as well as assistant proposals, and persist user feedback and explicit choices when continuing an existing branch. Use `exploring` for proposals unless the user chooses otherwise; liking a branch does not like all descendants. Record each spark’s original proposer in the `author` field (`user` or `assistant`) so the map shows the correct person or robot icon, and attribute user input and assistant proposals clearly in feedback records. Selection or ancestry does not change authorship.

Verify that the saved JSON parses, IDs are unique, and parents exist without cycles before finishing. Link to the updated map when a project file is available. No separate idea files are required. If saving fails, report that explicitly instead of implying the map is up to date.

## Technique visibility

When generating a batch, briefly identify the techniques actually used and store them in each new assistant spark’s `techniques` array in the map. Make the transformation apparent in the spark itself; a label alone is not evidence of applying a technique. When the user asks to explore casualizing or hardcorizing, include recognizable branches for both: name the demand reduced or intensified in a short batch-level note, while keeping each spark one sentence. Do not claim every menu technique was used or retroactively label older sparks without evidence.
