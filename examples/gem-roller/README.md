# Gem Roller

**What it shows:** A 3D arcade game: moving platforms, checkpoints, a gem model baked from a recipe, a custom shader material and a timer.

**Read first:** `docs/MODELING.md`, `docs/SHADERS.md` (`docs.read`, or `factoria docs read <name>`).

A FactorIA 3D arcade game: roll a ball across floating platforms, ride two moving ones, and collect every gem
before the 90 second timer runs out. A fall costs 5 seconds and puts you back at the last checkpoint. Meshes are
built-in primitives plus one gem model, `assets/models/gem.glb`, baked from the recipe `assets/models/gem.model.json` (a cut-gem outline turned with `lathe`, flat shaded: edit it with `model.edit`, look at it with `model.preview` and `model.check`, or open it in the editor's Model panel, then bake with `model.bake`); the sounds are placeholders in `assets/sfx/`. The two textures, `assets/textures/ball.png` and `tile.png`, are baked from layered image documents (`ball.image.json`, `tile.image.json`: fills in a few layers): change a layer and run `image.bake` to remake the PNG.

```bash
factoria validate
factoria run                                   # play
factoria run --headless --frames 60 --screenshot-at 59
factoria test
```

Controls: W/A/S/D or the arrows roll the ball relative to the camera, Space jumps, Q/E orbit the camera, R restarts.

## The ragdoll yard

A second scene, `scenes/ragdoll_yard.scene.json`, plays with the scout as a ragdoll (`docs/animation/ANIMATION_RAGDOLL.md`).
Open it in the editor and press Play, or run it:

```bash
factoria run --scene scenes/ragdoll_yard.scene.json
```

Click shoots what is under the pointer (the scout gives and comes back), Shift+click is a hard shot that knocks it down,
holding the right button drags the part under the pointer, P pushes the scout at the top of the stairs down them, F slides
the door and R restarts. A scout that lies still gets up by itself. The weight hangs on a chain whose last joint breaks
under a hard shot.

## What is where

- `scenes/main.scene.json`: the level. A start platform, four more platforms, the goal platform, two kinematic
  movers (`mover_1`, `mover_2`), three checkpoints, the ball, the chase camera, a sun, the game manager and the HUD.
- `scripts/`: `ball.js` (camera-relative control, jump, respawn), `chase_camera.js` (orbiting chase camera),
  `mover.js` (kinematic platform), `checkpoint.js`, `gem.js` (pickup), `game.js` (timer, counter, HUD, win/lose).
- `assets/models/gem.model.json`: the gem's model document (docs/MODELING.md). `gem.glb` next to it is what it bakes to;
  the test fails when the .glb is older than the document.
- `assets/vfx/gem_burst.vfx.json`: the pickup effect a gem plays when it is picked up: sparks, a flash of light and the sound.
- `scripts/scatter_gems.js` places N gems on the platforms (entities tagged `platform`), deterministically from a
  seed; `game.js` imports it on start, so the layout is the same on every run and the exported game needs no tool
  (`tools/` is not shipped). `tools/scatter_gems.js` is the project tool `project.scatter_gems` over the same module:
  `factoria call project.scatter_gems '{"count":8,"seed":7,"clear":true}'`.
- `assets/models/scout.model.json`, `scout.rig.json`, `assets/anim/scout_walk.anim.json`, `scout_idle.anim.json`: the scout, a character
  made entirely with the engine, no imported file. The model is primitives (capsules, a sphere, rounded boxes; docs/MODELING.md); `rig.create`
  fitted a humanoid skeleton to it with automatic skin weights and baked `scout.rig.glb` (docs/RIGGING.md; `scout.glb` is the plain model);
  `anim3d.generate` made the walk and the idle from the skeleton's proportions (docs/ANIMATION.md, "Generators"). Open a clip in the editor's
  Animation panel (3D bone clips) to key it by hand. `scripts/scout.js` walks a loop at the walk clip's ground speed (no foot sliding) and
  cross-fades to the idle clip while the ball is near, turned towards it.
- `data/main.course.json`: the rules of the level (time limit, the cost of a fall, how many gems and their seed).
- `tests/editor_extensions.test.js`: the Course window and what the game does with what the editor files write.
- `tests/gem_roller.test.js`: movement, rolling, moving platforms, gems, falling, the timer, winning, restart and
  every sound (`game.audioLog()`).
- `prefabs/scout_doll.prefab.json`: the scout with its ragdoll, made by the engine: `ragdoll.create` (45 kg), then
  `Ragdoll.autoGetUp` and `fallImpulse`, saved with `prefab.save`. `assets/anim/scout_get_up_front.anim.json` and
  `scout_get_up_back.anim.json` are from `anim3d.generate`, like the walk and the idle.
- `scenes/ragdoll_yard.scene.json` and `scripts/ragdoll_yard.js`: three copies of that prefab, stairs, a door on a
  `slider` joint with a motor, and a chain of `ball` joints whose last one has a `breakForce`. The script shoots with
  `physics.raycast3d` and `ragdoll.hit`, drags with `ragdoll.grab` and `ragdoll.release` and pushes with
  `ragdoll.activate`.
- `tests/ragdoll_yard.test.js`: the push down the stairs and the get-up, both shots, a drag, the door and the chain.

## What this project adds to the editor

Small files under `tools/` that the editor runs and no export carries (`factoria docs editor-extensions` and
`factoria docs project-windows`). Each does one job a person making this level does by hand:

- `tools/windows/course.js`: the **Course** window (Panels, under the project's name): the gap of every jump from the
  start to the goal, and which one the ball cannot make.
- `tools/inspector/mover.js`: how a moving platform shows in the Inspector: metres each way, seconds a round trip.
- `tools/scene/mover_path.js`: the line each mover travels, drawn in the scene view, with an arrow to drag.
- `tools/scene/gem_brush.js`: **Paint gems**, a brush of the scene's toolbar. A painted gem is tagged `bonus`, so the
  scatter at the start of the game keeps it.
- `tools/actions/make_mover.js`: **Make a moving platform**, in the menu of a selected platform.
- `tools/editors/course.js`: a double click on `data/main.course.json` (time, penalty, gems) opens it as a form; the
  game reads that file. `course.schema.json` beside it says what is valid.

`scripts/gem_entity.js` is what a gem is made of, for the scatter and for the brush alike. In a project you have not
trusted none of these run: the editor asks when it opens it.

## What the engine does for this game

The scripts are short because the engine covers these things (see `docs/AI_GUIDE.md` sections 9.4, 9.12, 9.17-9.19):

- **Moving platforms.** `mover.js` only sets the `velocity` of a kinematic `RigidBody3D`. A dynamic body resting on
  it is carried by the platform, so the ball's own `velocity` is relative to the ground and `ball.js` needs no
  platform bookkeeping.
- **Rolling.** The ball is a sphere `RigidBody3D` with the default `rollWithMotion`, so the engine spins its mesh to
  match its motion. A rolling sphere is slowed by `rollingFriction` (default 0.02), not by sliding friction, and
  `ball.js` sets the velocity directly every frame, so nothing slows it noticeably.
- **Ground check.** `physics.raycast3d(origin, [0, -1, 0], dist, { ignore: this.entity })` from the ball centre.
  No collider layers are needed to keep the ray from hitting the ball.
- **HUD.** Panels and texts use `anchor` and `pivot`, so they stay glued to the screen corners (and the win/lose
  overlay and messages to the centre) at any window size.
- **Gem sparkle.** `assets/vfx/gem_burst.vfx.json` is an effect document: a 3D `ParticleEmitter` burst of 40
  sparks, a short point-light flash and the pickup sound on one timeline, played with `vfx.play(path, { position })`.
  The effect removes itself when its last particle has died. It was graded with the review loop: `vfx.budget`
  (40 live particles, well inside a phone's budget) and `vfx.filmstrip` (in a 3D game it plays the effect 5 m in front of the main camera unless a `position` is given).
  The first version used additive white-cyan sparks, which vanished on the pale floor in the filmstrip; the
  saturated cyan-to-teal gradient with normal blending reads.
- **Ids.** `world.destroy()` frees an id at once, so `project.scatter_gems` with `clear` always produces
  `gem_1` ... `gem_N`.

Units are meters, +Y up. The camera looks toward -Z at yaw 0; "forward" for the ball is away from the camera.
