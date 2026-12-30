# Gem Roller — guide for AI agents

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
| `prefabs/*.prefab.json` | reusable entities (`factoria.prefab/1`), spawn with `world.spawnPrefab` |
| `scripts/*.js` | behaviours attached to entities via the `Script` component |
| `tools/*.js` | project commands, become `project.<name>` / MCP tool `project_<name>` |
| `tools/windows/*.js` | windows of the editor for this game (`project.new_window`, tried with `window_test.*`; `factoria docs project-windows`) |
| `tools/inspector/*.js`, `tools/actions/*.js` | Inspector controls and menu actions of this game (`project.new_control`, `project.new_action`; `factoria docs extending-editor`) |
| `plugins/<name>/` | native plugins (C/C++: SDKs, platform services), `plugins.<name>.<fn>()` in scripts (optional: `project.new_plugin`, docs: extending, section G) |
| `tests/*.test.js` | headless tests run by `factoria test` |
| `levels/*.json` | ASCII level maps, the arguments of `scene.import_ascii`; the source of truth of a tile level (optional, skill `tile-levels`) |
| `data/*.json` | tuning data, imported with `import levels from "../data/levels.json";` (optional) |
| `assets/vfx/*.vfx.json` | effect documents (`factoria.vfx/1`): emitters, a light flash and sounds on one timeline, played with `vfx.play`; here `gem_burst`, the pickup effect of a gem. Grade one with `vfx.check`, `vfx.budget` and `vfx.filmstrip` (in this 3D game it plays the effect a few metres in front of the main camera unless you give a `position`; `vfx.budget` projects the 3D emitters through that camera) |
| `materials/*.material.json`, `shaders/*.surface.glsl` | custom material of the gems (`gem`: emission pulsing with `fa_time`), named by `MeshRenderer.material` in `scripts/scatter_gems.js`. It is compiled by sokol-shdc: `factoria setup shaders` once, then `factoria validate` compiles it for every platform |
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

## Gem Roller: what the engine does, so the scripts do not

Do not emulate these in JavaScript (earlier versions did; the engine now covers them):

- **Moving platforms and rolling.** The ball is a dynamic sphere `RigidBody3D`; `scripts/mover.js` only sets the
  `velocity` of kinematic `RigidBody3D` platforms. Bodies resting on a kinematic platform ride it, and a sphere on
  the ground spins to match its motion (`rollWithMotion`, default true). So `ball.js` sets `velocity` relative to the
  ground and never touches `Transform.rotation`. A rolling sphere is slowed by `RigidBody3D.rollingFriction`
  (default 0.02), not by the collider's sliding `friction`, which is 0 here anyway.
- **Raycasts.** `physics.raycast3d(origin, dir, dist, { ignore: this.entity })` (arrays are fine). No collider layers
  are needed to stop the ball hitting itself.
- **HUD.** Screen-space items use `anchor` and `pivot` (top-left `[0, 0]`, top-right `[1, 0]`, centre `[0.5, 0.5]`), so
  `position` is an offset from that point and never needs half a size added by hand (AI guide 9.4).
- **One-shot effects.** `assets/vfx/gem_burst.vfx.json` bundles the sparks, a flash of light and the pickup sound:
  `vfx.play(path, { position })` and forget it. No timer cleans it up.
- **Ids.** `world.destroy()` frees an id at once: spawn with the plain id (`gem_1`), no `_rN` suffixes.
- **Scenes** are saved in the compact layout by the engine. After editing `scenes/main.scene.json` by hand, run
  `factoria call scene.save '{}' --scene scenes/main.scene.json` to normalise it. It only drops default values, and
  a fresh call has not stepped yet, so `game.js` has not scattered gems into the world it saves.
- **Tests** do not draw, so `game.step(5400)` (the whole 90 s) is cheap: let time run instead of poking `timeLeft`,
  and assert sounds with `expect(game.audioLog()).toContainPlayed("gem.wav")`.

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
