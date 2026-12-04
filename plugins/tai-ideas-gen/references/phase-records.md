# Saving concepts, visions, and MVP scopes

Use the source IDs named by the user or identified unambiguously in the conversation. Read the selected records, relevant ancestors, and feedback before drafting. If the user supplies a standalone premise, it can serve as the source directly. If they refer to a missing ID, ask for its project. Advance only the ideas and phases requested.

Return the complete phase brief in the conversation. In a project, save a new child record for each new concept, vision, or MVP scope. Use all contributing parent IDs. A directly supplied brief may start its own root when there is no existing source record; include its premise in the brief. Preserve existing records, ancestry, feedback, and disposition. Give new proposals the status `exploring`. For an explicit edit to an existing phase record, update its title and brief under the same ID.

- **Connected project.** Read the current revision with `read_map`. Use `save_phase` with the phase kind, title, complete brief in `summary`, original proposer, source IDs, and revision. For an edit, also pass the existing record ID and its existing parents. Use the returned ID. On conflict, reread and reconcile before retrying.
- **File-based project.** Locate the map as described in [Init](../skills/init/SKILL.md) and follow the [map format](../skills/discover/assets/map-format.md). Allocate the next unused numeric ID with prefix C for concept, V for vision, or `MVP-` for MVP scope (start at `MVP-1` and increment the numeric suffix). Save the complete brief in `summary`, with paragraph breaks. Verify the saved JSON, IDs, and parent links. Write one Markdown document for every phase record at its project-root path: `2- Concepts/C1.md`, `3- Visions/V1.md`, or `4- MVPs/MVP-1.md`, substituting the actual record ID. Include the title, ID, sources, and complete brief. Set `file` relative to the map HTML. Keep earlier phase briefs when the idea advances. On revision, update the same file and retain any images and user-authored material.
- **Conversation only.** Deliver the complete brief inline and identify its sources. Claim a project save only when it succeeds.


## Theme references

When exploring themes, show at least two genuinely different treatments of the same play moment unless the user already supplied a theme or requested a specific number. Use real supplied reference images or generate images for this idea. Give each image a descriptive caption and explain how the treatment affects what the player sees, understands, or does. Record the options and the user's decision in the brief, marking the decision pending until they choose. Carry the chosen theme and its source brief into later phases.

For a file-based project, store images beside the brief under `images/<record-id>/` and embed each using a relative Markdown image link. For a connected project, pass the PNG, JPEG, or WebP bytes as base64 and a caption for each item in `save_phase.theme_images`; the tool writes and embeds the files. If image assets are unavailable, save the written exploration and mark its images pending. Verify each referenced asset exists before reporting completion.

Existing `direction` records represent Holistic Visions. When revising one, preserve its ID, parent links, existing brief location, and relative image links. New visions use `vision`, V-prefixed IDs, and the `3- Visions/` folder.
