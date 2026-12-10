---
name: menus-and-finishing
description: Menu kit, options, pause, saves and the finishing path. Read when the game needs menus or nears release.
---

# Menus and finishing the game

a main menu, options, pause, saves, languages and accessibility are not in an empty project.
When the game needs them, `factoria call project.add_menu_kit` (MCP `project_add_menu_kit`; `parts` picks main-menu, options, pause, loading, ...) copies the kit and merges its texts into the locales (`factoria docs read menus` explains it), and `factoria docs read finishing` the ordered
path to a game ready for a store, with a checklist.

## Make the menus look designed, not generated

Fill in the `## UI` section of `DESIGN.md` (fonts, type scale, spacing unit, button variants, palette, minimum contrast)
before building a menu, build from those values, then run `factoria call ui.lint` (MCP `ui_lint`) and fix each finding:
it reports the engine's default font, one text size everywhere, a centred stack of identical buttons with no primary,
text with too little contrast, uneven or off-unit spacing and colours outside the palette, each with the entity, its
rectangle and a concrete fix. `factoria docs read menus --heading "Checking a menu's look"` has the rules.
