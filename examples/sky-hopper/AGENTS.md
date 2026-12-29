# Sky Hopper — guide for AI agents

This is a **FactorIA** game project (engine 0.21.0, created 2026-10-13). You build the
game by editing JSON and JavaScript, then checking the result with the engine tools. Everything
is text; you never need a GUI. The guide (`ai-guide`) is long: read its index first
(`factoria docs read ai-guide --heading Index`), then only the sections you need with `--heading`.

## The loop (follow it for every change)

1. **Read** what exists: the index of `ai-guide` first (`factoria docs read ai-guide --heading Index`), then only
   the sections your task needs with `--heading "..."`, never the bare command (it prints the whole 280 KB page).
   `factoria docs list` gives every other doc a one-line summary. Components and commands one at a time:
   `factoria call docs.components '{"name":"Sprite"}'` (or `{"filter":"physics"}`); never the `components` page whole
   (1.8 MB). (With MCP: tools `docs_list`, `docs_read`, `docs_search`: `docs_read {"name":"ai-guide","heading":"Index"}`,
   then `docs_read {"name":"ai-guide","heading":"..."}`; `docs_components {"name":"Sprite"}` gives one component in
   full, never `docs_components` with `full`.) Read before guessing component or API names.
2. **Edit** scenes (`scenes/*.scene.json`), prefabs, `scripts/*.js`, `tools/*.js`, `factoria.json`.
3. **Validate**: `factoria validate` (MCP: `project_validate`). Fix every error; each one has a
   file, a JSON pointer and a hint. After the engine API changes, `factoria validate --fix-types`
   regenerates `types/factoria.d.ts`.
4. **Run and LOOK**: `factoria run --headless --frames 120 --screenshot-at 119 --json` (MCP: `game_step`,
   then `game_screenshot`). Open the PNG and check it really shows what you intended. Do not
   assume the scene is right because validation passed.
5. **Test**: `factoria test` (MCP: `project_test`). Add or update a test in `tests/` for every
   behaviour you add; a bug fix starts with a failing test.
6. **Report engine gaps** (see below) the moment you hit one, not at the end.

Small steps: change one thing, validate, run, look. Commit-sized increments.

When the user says they played the game (in the editor) and found problems (slow, ugly UI, bugs),
call `play.report` (MCP: `play_report`) first: it has the frame times, errors, the user's notes and
screenshots, and an input replay of their session (`factoria run --headless --input <replay>`).

After a feature or a fix, before you ask the user to play, call `play.auto` (MCP: `play_auto`) to play the game yourself with nobody at the keyboard: a bot presses the input actions
headless and fast, for `seconds` of game time, and writes a session (`play.report` reads it: perf, errors, `phases`, the score,
how it ended, a picture per phase, and a mark with a screenshot for every place it got stuck, fell out of the world or hit a
script error loop). The bot is `scripts/autoplay.js`, a `game.autoplay((bot) => [...actions to hold])` hook that finishes the
sample level; keep it in step with your game (`end: "won"` when the level is done). Without that file the bot explores the
declared actions with the given `seed`. The session's `input.json` replays the problem: `factoria run --headless --input`.
Read the answer in this order: `ended` (`won`, `lost`, `timeout` = played the whole time, `stuck` / `broken` = it found a problem;
a mark of kind `hook` = `scripts/autoplay.js` did not load), then `problems` (one mark each with a note and a screenshot:
`play.report {"mark":2}` for the next), then `phases` (a stage it never reached is worth a look) and the errors the game
logged. A green run means a script can finish the game, not that a person finds it clear or fun.

## Where things live

| Path | What |
|---|---|
| `factoria.json` | project settings: name, display size, main scene, physics, input actions |
| `scenes/*.scene.json` | levels: entities with components (format `factoria.scene/1`) |
| `scripts/*.js` | behaviours attached to entities via the `Script` component |
| `tools/*.js` | project commands, become `project.<name>` / MCP tool `project_<name>` |
| `tools/windows/*.js` | windows of the editor for this game (`project.new_window`, tried with `window_test.*`; `factoria docs project-windows`) |
| `tools/inspector/*.js`, `tools/actions/*.js` | Inspector controls and menu actions of this game (`project.new_control`, `project.new_action`; `factoria docs extending-editor`) |
| `plugins/<name>/` | native plugins (C/C++: SDKs, platform services), `plugins.<name>.<fn>()` in scripts (optional: `project.new_plugin`, docs: extending, section G) |
| `tests/*.test.js` | headless tests run by `factoria test` |
| `levels/level1.json`, `level2.json` | ASCII maps of the two hand-made levels: the arguments of `scene.import_ascii`, the source of truth of their tiles, coins, crawlers, player and flag (see Levels below) |
| `levels/generator_base.scene.json` | the part of a level that is not map (settings, camera, `level` script, HUD); `project.generate_level` builds on it |
| `prefabs/*.prefab.json` | reusable entities (`factoria.prefab/1`), spawn with `world.spawnPrefab`; here the things a map spawns: `coin`, `enemy`, `player`, `goal`; `coin_sparkle` is the pickup effect (spawned by `scripts/player.js` with `feel.do`, its sheets are baked by `assets.animate_svg`, recipe in `assets.json`: edit `assets/src/anim/coin_sparkle.anim.js` and run `assets.regenerate`) |
| `levels/*.json` | ASCII level maps, the arguments of `scene.import_ascii`; the source of truth of a tile level (optional, skill `tile-levels`) |
| `data/*.json` | tuning data, imported with `import levels from "../data/levels.json";` (optional) |
| `assets/` | textures, audio, fonts, models (add only what you really need) |
| `types/factoria.d.ts` | script API typings (generated: `factoria validate --fix-types`) |
| `REVIEW.md` | the note the art critics and game reviewers read first (never exported, skill `review-ready`) |
| `skills/<name>/SKILL.md` | this game's own topic guides (optional, see Skills below) |
| `ENGINE_FEEDBACK.json` | engine gaps you found (below) |
| `.factoria/` | generated output (screenshots, logs, saves). Git-ignored; never edit. Scratch files: `.factoria/tmp/` |

## Conventions

- JSON keys are `camelCase`. Component names are PascalCase (`Sprite`, `RigidBody2D`).
  Run `factoria api --md` for every component and field; unknown names are errors with
  "did you mean" suggestions.
- Entities have a stable string `id` (`"player"`, `"coin_3"`) and optional `name`, `tags`.
  Entity references in components use these ids. Always give gameplay entities an `id`.
- Units: **+Y is up**, right-handed. Angles in degrees. Colors are `[r, g, b, a]` in 0..1 (or
  `"#rrggbb"`). 2D world units are design pixels, origin at the screen centre; screen-space UI
  (`"space": "screen"`) has origin top-left and +Y down. 3D units are meters.
- Read input through **actions** (`input.pressed("jump")`) declared in `factoria.json`
  `input.actions`, not raw keys. Add an action there before using it.
- Prefer built-in `Shape2D` / primitive meshes (`"mesh": "cube"`) until real art is needed, so
  the game runs with no binary assets.
- Game logic belongs in `scripts/` classes extending `Behaviour` (`onStart`, `onEnable`/`onDisable`, `onUpdate(dt)`,
  `onFixedUpdate`, `onCollisionEnter`, `onTriggerEnter`...). Tunable numbers are class fields
  that scenes can override via `"Script": {"path": ..., "props": {...}}`.
- Determinism: use `rng` from `"factoria"` (`Math.random` works, it draws from the same world
  stream, but write `rng`) and `time.dt` / the `dt` argument (never `Date.now`). Tests and replays depend on it. A tool or generator that must repeat from a seed uses
  its own `rng.create(seed)` (same methods as `rng`, never touches the game's RNG), not `rng.seed`. Guide section 9.16.
- Paths are project-relative with forward slashes (`assets/hero.png`).
- Never put API keys or secrets in this project. Keys live in `~/.factoria/ai.json` or env vars.
- Do not edit generated files (`.factoria/`, `types/factoria.d.ts`).

## Engine features you can rely on

- **HUD in the corners:** `"space": "screen"` with `anchor` ([0,0] top-left, [1,1] bottom-right) and `pivot`
  (Text default [0,1]). Guide section 9.4.
- **Prefab files and tidy JSON:** `prefab.save` (MCP `prefab_save`) saves an entity you built in the running game, with its
  children, as `prefabs/<name>.prefab.json` (it leaves out ids, the root position and `tilemap:` tags; it never overwrites
  without `"overwrite": true`). `scene.format` (MCP `scene_format`; `{"paths": [...]}` names the files, `{"check": true}` only lists; with neither it changes nothing and says so) puts hand-edited scenes and
  prefabs in the canonical layout. Guide section 6. Do not lay out prefab JSON by hand.
- **Sensing:** `entity.isGrounded()`, `entity.isTouching([dx, dy])`, `physics.raycast(a, b, {ignore: this.entity})`.
  Skip the first two fixed steps before probing (bodies are created by the first physics step).
- **Spawning:** `world.spawn(json, {position, parent, props})` and `world.spawnPrefab(path, {position, props, overrides})`;
  `parent` is an Entity or an id, and `position` is then local to it.
- **Cross-scene state:** `session` is a plain object that survives `scene.load`. `storage` is for save files.
- **Failing a check:** `throw new ToolError(message, hint, data?)`. For a list of every problem, return it as a
  normal result with `ok: false`.
- **Vectors:** `vec2(...)`, `[x, y]` and `{x, y}` are accepted wherever a vector is expected.
- **Replays:** `factoria run --headless --input replay.json` with `press`, `release`, `keys` and `mouse` entries.

## Debugging

- `factoria validate` first: it loads every scene and checks assets, input bindings, scripts.
- A screenshot that looks wrong: take it again with `game_screenshot {"region":[x,y,w,h],"zoom":8}` or a filmstrip (skill `inspect-the-picture`).
  If it is black, check there is a primary `Camera`, that sprites have a `layer` and size, and that the colors are not 0..255.
- `factoria run --headless --frames N --state-out out.json` dumps entities and components; MCP
  `game_state` / `scene_list_entities` give the same live. `game_logs` shows script errors.
- To click in the running game (MCP `game_click`, CLI `factoria call game.click`): `{"id":"play"}` clicks the centre of a UI
  widget, `{"position":[640,360]}` a screen point in design pixels, `{"world":[3,-2]}` a world point. It moves the mouse, presses, steps
  one frame, releases and steps one more, so scripts see `input.mouse.pressed` and then `released` and Buttons get their `click`.
  `game_input {"mouse":{"position":[x,y],"left":true}}` + `game_step` presses too, but the button stays held until you set `left:false`.
- To act on a running game, use `factoria session`: one JSON request per stdin line, one JSON answer per
  stdout line, and the game keeps its state. For example
  `printf '%s\n' '{"command":"game.step","args":{"frames":30}}' '{"command":"script.eval","args":{"code":"world.find(\"player\").position"}}' | factoria session`.
- `factoria call --batch '[{"command":"game.step","args":{"frames":30}},{"command":"script.eval","args":{"code":"..."}}]'`
  runs several commands on one engine; add `--press a,b` or `--input replay.json` after the array to set the start.
  A plain `factoria call <command> '<json>'` starts a NEW engine each time. All commands: `factoria commands`.
- To see inside a script without adding `console.log`, use `script.trace` (MCP: `script_trace`): it runs the
  project headless and records the stack, locals and watch expressions each time given lines run, e.g.
  `factoria call script.trace '{"points":[{"file":"scripts/player.js","line":17,"watch":["this.body.velocity","dt"]}],"frames":300,"maxHits":20}'`.
  A person debugs the same scripts with breakpoints in VS Code (F5; `factoria setup vscode`). Read `factoria docs read debugging`.
- Headless runs and tests simulate every frame but draw only for screenshots (fast); `--render-all` draws all.

## Skills (topic guides)

Longer guides are skills (the Agent Skills format: `skills/<name>/SKILL.md`), read only when the task needs one. List them with
`skills_list` (CLI `factoria call skills.list`) and read one with `skills_read {"name":"..."}` (CLI `factoria call skills.read
'{"name":"custom-shaders"}'`; a skill's other files with `"file"`). The engine's own: `custom-shaders`, `glow-and-effects`,
`tile-levels`, `physics-3d`, `web-requests`, `menus-and-finishing`, `publishing-and-exporting`, `inspect-the-picture`,
`make-art`, `make-audio` and `review-ready` (keep `REVIEW.md` current so the art critics and game reviewers can play the build:
read it before you finish a feature). This project can have its own in `skills/` (`skills_new`; `factoria validate` checks them).

## Levels (ASCII maps)

Do not edit the tiles or the coins, crawlers, player and flag of `scenes/level1.scene.json` and `level2.scene.json`
by hand, and do not compute their coordinates. Each level is an ASCII map in `levels/<name>.json`: the arguments
of the engine command `scene.import_ascii` (`rows`, `legend`, `tilemap`, `entity`, `anchor`/`position`, `path`).
The command writes the `map` Tilemap and spawns the objects from the prefabs in `prefabs/`, each in the cell of its
character, into the scene FILE named by `path` (it starts from that file, so the camera, `level` script and HUD stay).
To change a level: edit the map, rebuild, `factoria validate`, run and look at it.

```bash
# from this folder; each map names its scene in "path", so no --scene and no scene.load/scene.save
factoria call scene.import_ascii @levels/level1.json
factoria call scene.import_ascii @levels/level2.json
```

`path` makes the command edit the file in a scratch world: the running game (if any) is not touched. Do NOT put
`"save": true` in a map file instead: without `path` the command changes the running scene, and a `factoria call`
without `--scene` runs `scenes/level1.scene.json` (the main scene), so the engine refuses it (`unsafe_save`).

- Legend: `#` grass (tile 0), `%` dirt (1), `=` brick platform (2), `.` empty, `o` coin, `E` crawler, `P` player
  (`id: "player"`), `F` goal flag (`id: "goal"`; its `overrides` set `next`, the scene loaded when it is reached).
  `E` and `F` have a legend `offset` (crawler 4 px down, flag 16 px up) so they stand on the ground.
- Ids are stable: `player`, `goal`, and `coin_N` / `enemy_N` numbered in reading order (row by row, top first). Tests
  and scripts look entities up by these ids. Every spawned object also has the tag `tilemap:map`; rebuilding replaces
  them, so nothing is duplicated.
- The scene keeps everything that is not map: `camera`, the `level` script entity and the `hud`. The camera limits
  are not scene data: the `camera` Script prop `"bounds": "map"` names the Tilemap entity, and
  `scripts/follow_camera.js` clamps to its `entity.bounds()`, so a resized map moves the limits by itself (do not add
  `minX`..`maxY` props: they only narrow the map's limits). `tests/platformer.test.js` checks that and that each scene
  is exactly what its map builds, so a hand edit of a scene or a forgotten rebuild fails `factoria test`.
- A new level: copy `levels/generator_base.scene.json` to `scenes/levelN.scene.json`, set `levelIndex` in its
  `level` entity, give its camera `"bounds": "map"` in place of any `minX`..`maxY`, copy a map to `levels/levelN.json`
  with `"path": "scenes/levelN.scene.json"`, edit it and run the command above for it. Point the previous level's `F`
  legend `next` at the new scene. (Do not put `"from"` in a hand-made level's map file: `from` replaces the scene, so the
  camera, HUD and settings you set in it would be lost on every rebuild.)
- `project.generate_level` (`tools/generate_level.js`) makes a random level the same way: it composes `rows` and a
  `legend` from `width`, `seed` and `difficulty`, and calls
  `scene.import_ascii {path, from: "levels/generator_base.scene.json", edits, dryRun}`, where `edits` set this level's
  sky colour, camera height and level number on the base scene. The running game is never touched (nothing to save or
  restore), `dryRun` writes nothing. `scenes/generated.scene.json` is
  `factoria call project.generate_level '{"width":90,"seed":7,"difficulty":3}'`. The result lists the `rows`.

## Recording engine gaps

FactorIA improves from what game-making AIs report. When the engine lacked a feature or had a
bug and you built a workaround or dropped the feature, record it as soon as you meet it:

- MCP tool `feedback_report`, CLI `factoria feedback add ...` or `factoria call feedback.report '{...}'`,
  or append an object to the `entries` array of `ENGINE_FEEDBACK.json` by hand (schema `schemas/engine-feedback.schema.json`).
- Check first that the engine really lacks it (reports of things that exist are rejected): `docs_search` for the thing, `docs_components` for the fields of the component you mean,
  or `feedback_check {title, missing, suggestion}`. A report whose missing thing exists (a component field, a command) is refused with
  where it is documented. If it exists but does not work as documented, report a BUG: what you set, expected and got.
- Fields: `category`, `severity` (`blocker` | `major` | `minor` | `nice-to-have`), `title` (short
  noun phrase, reuse wording for the same gap), `missing` (what and why you needed it),
  `workaround` (what you did, with `workaroundFiles`), `suggestion` (how the engine could fix it).
- Reporting the same gap again merges into the existing entry (counts occurrences), so a repeat
  costs nothing.
- Time or tokens wasted that a doc, guide or command option would have saved: `factoria ai retrospective` files it as `kind: "efficiency"`
  (measured, at most three; never a model choice or a rewrite). Rules: `docs_read {"name":"engine-feedback","heading":"Efficiency feedback"}`.
- `ENGINE_FEEDBACK.json` holds the open entries; closed ones (including `rejected`, with its `statusReason`) move to `ENGINE_FEEDBACK.archive.json` (never edit it); reporting a fixed gap again reopens it.
- `share` (include it in every report): the gap for the engine developer, written in engine terms only (component, field and command names;
  `{title, missing, suggestion?}`, nothing about this game). The user sends feedback from the editor's Send feedback window; an entry
  without `share` only gets a text made from your own words there, less exact than yours. Then run `ai.review_feedback {id}`: a cheap model checks it and sets `reviewed: true`
  (it sends nothing). Only the user turns sending on (editor dialog, or `factoria feedback sharing always|ask|never`); if the report says it is not set up, tell them once.
- Examples worth reporting: a component field you expected is missing; an error message did not
  say how to fix the problem; a doc was wrong or absent; a command you wanted does not exist; a
  crash; slow or flaky headless runs; anything you had to emulate in JS.

## Definition of done for a task

`factoria validate` is clean, a screenshot shows the intended result, `factoria test` passes with
a test covering the new behaviour, and every engine gap you met is in `ENGINE_FEEDBACK.json`.
