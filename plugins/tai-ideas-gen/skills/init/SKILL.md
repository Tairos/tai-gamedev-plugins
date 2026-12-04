---
name: init
description: Set up a game idea generation project in a chosen folder, or reopen an existing one. Use when someone wants a workspace for brainstorming sessions, ideas, and MVP scopes, even before they have a starting spark.
---

# Initialize an idea project

Use the folder the user chose. An empty working folder is a suitable default. In an unrelated nonempty folder, ask where to create the project unless the user already specified the destination. Keep the installed plugin read-only.

1. Look for an existing project map at `1- Sparks/map.html`, `brainstorm/map.html` or `assets/map.html` (legacy), or the path supplied by the user. If several distinct maps match, ask which to use. Check that the selected file contains parseable JSON in the `map-data` script and an `ideas` array. If the file exists but cannot be read as a map, report its path and ask how to proceed. Preserve its contents.
2. For a new project, create `1- Sparks/` and copy the bundled [empty map](../discover/assets/map.html) to `1- Sparks/map.html` only if the destination is absent. Use the project name as the map title, leave the premise empty and verify the embedded JSON has an empty ideas array. Follow the [map format](../discover/assets/map-format.md) when serializing.
3. Create missing project folders `sessions/`, `2- Concepts/`, `3- Visions/`, and `4- MVPs/` at the project root. Add a short project README if absent. Link to the actual map using its project-relative path. Explain that sessions can explore multiple ideas, an idea can draw on several sessions, and each MVP scope can refer to its source ideas. Describe Discover (sparks), Define (concepts), Develop (Holistic Visions), and Deliver (MVP scopes). Each idea can progress independently. On reopening a project with older single-letter MVP identifiers, normalize them to `MVP-<number>`. Keep the old number when available, reserve all existing canonical IDs first, and allocate a fresh number for collisions. Update parent IDs, brief filenames, map file links, and project references together. Preserve brief content and verify image links and ancestry after renaming. On reopen, check existing concept, vision, and blueprint records for missing phase briefs. Backfill each from its full brief and any existing linked Markdown using the [phase record instructions](../../references/phase-records.md). Preserve legacy files and their content, including image references. If an existing document differs from the map, reconcile the differences before replacing either copy. Repeat runs should preserve existing files.
4. Link to the project's map. If setup was the entire request, finish here. If the user also asked to brainstorm, continue with [Discover](../discover/SKILL.md) using any spark already supplied.

Setup creates no sample sessions, ideas, or MVPs. A request to continue an existing spark by ID requires the map containing that ID.
