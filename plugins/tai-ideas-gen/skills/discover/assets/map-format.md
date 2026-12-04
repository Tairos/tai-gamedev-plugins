# HTML map data

For Discover, update the project's copy of `map.html` in place on every brainstorming turn (the Discover skill says where it lives; never edit the template inside the skill), preserving existing records and the offline renderer. Populate the JSON in `<script id="map-data" type="application/json">`. The asset works offline; it does not watch files. Serialize JSON and escape `<` as `\u003c` to keep text from terminating the script element.

```json
{
  "id": "spark-tree",
  "title": "Spark branches",
  "premise": "A city that dreams.",
  "ideas": [
    {
      "id": "S1",
      "title": "A city that dreams.",
      "kind": "spark",
      "author": "user",
      "status": "exploring",
      "tags": ["Dreams", "City"],
      "summary": "A city that dreams.",
      "parents": [],
      "file": "",
      "feedback": []
    }
  ]
}
```

Use unique IDs and existing parent IDs; do not create cycles. Multiple parents represent a combination. For sparks, title and summary can contain the same one-liner. `kind` identifies maturity (`spark`, `concept`, `vision`, or `blueprint`); `status` separately records disposition (`exploring`, `liked`, `parked`, or `unliked`). Legacy `direction` records also display as Holistic Vision. User choices determine liking, parking, or unliking.

Card backgrounds represent disposition: unliked is red, parked amber, exploring yellow, and liked green. These colours do not represent maturity; `kind` remains separate. Status is also available in the legend, card tooltip, accessible label, and details.

`author` records who originally proposed the spark: `"user"` displays 👤 and `"assistant"` displays 🤖. Record it for each new spark. Authorship is independent of ancestry, tags, and selection: a user choosing an assistant proposal does not change its author, and a user-supplied branch of an assistant spark belongs to the user. Preserve authorship when updating records; omit it for unknown legacy origins rather than guessing. The details panel and accessible labels also identify the author.

`tags` is an optional array of short concept labels, such as `"Delayed voice"` or `"Explosion jumps"`. Omit it or use `[]` for an untagged idea. Tags describe the idea, not its status or a user decision; assistant-suggested labels are descriptive metadata. Preserve existing tags when extending the map and add labels only where useful. Cards show up to two labels plus an overflow count; details show all labels, and search includes tags.

`file` is optional in practice: use an empty string when no Markdown file exists. Phase records link to their Markdown in `2- Concepts/`, `3- Visions/`, or `4- MVPs/` using a path relative to the map. Legacy idea links remain valid. Theme image paths are relative to the Markdown brief. Feedback entries contain `text` and `attribution` strings. Use attribution labels such as `User — starting spark`, `Assistant — proposal`, and `User — feedback` to distinguish provenance and actual user choices. Preserve the user’s fuller explanation here when the spark is an excerpt; do not invent user feedback.

Check IDs, parent relationships, one-liners, and any file links against the source material. Preserve existing branches when extending a map. Opening the HTML file directly provides an offline viewer. Opening the project through the map connector enables edits and conversation actions on the selected card.

Quick views: All shows every spark; Default hides parked and unliked sparks; Liked shows the union of each liked spark’s ancestors, itself, and descendants. Clicking a card highlights its ancestors and descendants without changing disposition. Clicking empty map space or pressing Escape clears the highlight. Menu and spark details share a left slide-out drawer over the full-page map. Filtering hides nonmatching nodes and recomputes a compact layout in parent/branch order, preserving creation order among siblings. Shared descendants use their deepest visible parent for layout while all visible parent edges remain.

`techniques` is an optional array naming techniques actually used to generate a spark. It is shown in details. Leave it absent when provenance is unknown; do not invent retrospective technique assignments.
