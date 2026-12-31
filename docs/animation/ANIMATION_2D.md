# Animation: 2D clips, sprite sheets and bones

Part of [Animation](../ANIMATION.md): 2D clips, SpriteAnimator, rigid parts, 2D bones, SpriteSkin and IK2D.

## 2D clips: `*.anim.json`

An Animator with no glTF `model` plays keyframed clips from files. A clip animates fields of the entity that has the
Animator and of the entities under it, so a character made of child sprites (body, arm, hand...) moves by rotating and
moving those parts. The schema is `schemas/anim.schema.json`; the format is `factoria.anim/1`.

```json
{ "format": "factoria.anim/1",
  "duration": 0.8,
  "loop": true,
  "tracks": [
    { "path": "body", "component": "Transform", "field": "position.y",
      "keys": [ { "t": 0, "value": 0 },
                { "t": 0.4, "value": 6, "interp": "quadOut" },
                { "t": 0.8, "value": 0, "interp": "quadIn" } ] },
    { "path": "body/arm_l", "component": "Transform", "field": "rotation.z",
      "keys": [ { "t": 0, "value": -30 }, { "t": 0.4, "value": 30 }, { "t": 0.8, "value": -30 } ] },
    { "path": "body/arm_l", "component": "Sprite", "field": "flipX",
      "keys": [ { "t": 0, "value": false }, { "t": 0.4, "value": true } ] }
  ],
  "events": [ { "t": 0.4, "name": "footstep", "data": { "foot": "left" } } ] }
```

The Animator names the files; the keys of `clips` are the clip names everything else uses (`clip`, `play()`, `states`):

```json
{ "id": "hero",
  "components": {
    "Animator": { "clips": { "walk": "anim/hero_walk.anim.json", "idle": "anim/hero_idle.anim.json" },
                  "clip": "walk" } },
  "children": [ { "name": "body", "components": { "Sprite": { "texture": "assets/hero_body.png" } },
                  "children": [ { "name": "arm_l", "components": { "Sprite": { "texture": "assets/hero_arm.png" } } } ] } ] }
```

An Animator uses 2D clips when `clips` is a non-empty object, `model` is empty and the entity's MeshRenderer (if any)
does not point at a `.gltf` or `.glb`. Otherwise `clip` and `events` mean what they meant above (glTF animations), and `clips`
names the 3D bone clips of that model ([3D bone clips](ANIMATION_3D.md#3d-bone-clips)).

### The file

- `duration` (required): seconds. No key or event is later than it. `loop` (default true) is the clip's own choice;
  `doc` is free text. `generated` (optional object) is how `anim2d.generate` made the clip (kind, parameters, rig); the
  engine does not read it and the `anim.*` commands keep it as it is.
- A **track** drives one field. `path` names the entity as the `name` of each entity from the Animator's entity down,
  joined with `/` (`"body/arm_l"`; `""`, the default, is the entity itself; the first child with each name is used).
  `component` (default `"Transform"`) and `field` say which reflected field. A field can be given one channel:
  `rotation.z`, `position.x`, `scale.y`, `color.a` (x y z w, or r g b a for a colour); the other channels are not touched.
  Two tracks cannot drive the same channel (an error).
- A **key** is `{t, value, interp}`: `t` in seconds, ascending, one key per time. Before the first key and after the
  last one the track holds that key's value. `value` has the shape of the field: a number, an array for a vector or colour,
  a bool, an integer, an enum name, an asset path or a rect.
- An **event** is `{t, name, data}`. See "Events" below.

What can be animated:

| Field kinds | Between two keys |
|---|---|
| Numbers (float), vectors (`position`, `scale`), colours, one channel of those, angles | interpolates |
| Bool, int, enum, asset path (`Sprite.texture`), rect (`Sprite.region`) | **steps**: keeps the key's value until the next key |

`interp` on a key says how its value reaches the next key (a field that only steps ignores it):

| `interp` | Curve |
|---|---|
| `linear` (default) | straight line |
| `step` | holds the value until the next key |
| `bezier` | cubic Hermite curve using the `out` tangent of this key and the `in` tangent of the next one. Tangents are slopes in field units per second, a number or an array shaped like the value. A bezier key with no tangent gets a smooth one made from its neighbours (zero at both ends of the track). |
| an easing name | linear in value, shaped by the curve of `tween()`: `quadIn`, `quadOut`, `quadInOut`, `cubic...`, `quart...`, `quint...`, `sine...`, `expo...`, `circ...`, `back...`, `elastic...`, `bounce...` (`ease` in the scripting API). `back` and `elastic` overshoot. |

Angles are `Transform.rotation` (degrees) and any float named `angle` or ending in `Angle`. They interpolate between keys
like any number; they differ only when clips are blended (below), where they take the short way round.

### Playing

Everything of the glTF Animator works with these clips:

```js
const anim = hero.animator;
anim.play("walk", 0.2);     // cross-fade from the current clip over 0.2 s
anim.speed = 1.5;           // playback speed
anim.time = 0.3;            // seeks (no events fire for the jump)
anim.loop = false;          // stops on the last pose and sends "anim.finished"
anim.clips;                 // ["walk", "idle"]
anim.duration("walk");      // 0.8
anim.sample("walk", 0.4);   // poses the parts at 0.4 s and pauses (below)
```

- Whether a clip loops: the Animator's `loop` and the clip's own `loop` must both be true; a state of the state machine
  that writes `loop` decides alone. A clip that does not loop stops on its last pose, the Animator's `playing` becomes
  false and `anim.finished` is sent with `{ id, clip }`.
- The state machine (`params`, `states`, `transitions`, `onFinish`, `onEnter`) is the one above; a state's `clip` is a key
  of `clips`.
- Playing the clip that already plays does not restart it.

**Cross-fade.** While a fade runs, the fields both clips drive are lerped between the old clip's pose and the new one's.
Angles take the short way round (a fade from 350 to 10 degrees passes through 360, not through 180). Fields that only
step (a bool, an enum, a texture) keep the old clip's value until half the fade and switch to the new clip's after it.

**What a clip does not drive.** Every field a clip has driven has a rest value: what it held before the first clip
touched it. A field the current clip does not drive goes back to its rest value, so switching from `attack` (which moves
the arm) to `idle` (which does not) leaves the arm where it was authored. `stop()` and clearing `clip` also restore the
rest pose. A cross-fade to a clip that leaves a channel out lerps to that rest value.

### Layers

`layers` play more clips on top of the main one, each with a weight and, optionally, a mask that limits it to some parts
(skinned glTF models have [layers with bone masks](ANIMATION_3D_LAYERS.md)):

```json
"Animator": {
  "clips": { "walk": "anim/walk.anim.json", "shoot": "anim/shoot.anim.json", "breathe": "anim/breathe.anim.json" },
  "clip": "walk",
  "layers": [
    { "name": "arms",   "clip": "shoot",   "weight": 0, "mask": ["body/arm_l", "body/arm_r"] },
    { "name": "breath", "clip": "breathe", "weight": 1, "mode": "additive" } ] }
```

| Key | Meaning |
|---|---|
| `name` | Used by `setLayerWeight` and `playLayer`; also in the `layer` field of its events. Default `layer<index>`. |
| `clip` or `states` | One clip, or a state machine of its own (`states` and `transitions` like the Animator's, reading the same parameters; `state` picks the first one). `states` wins when both are given. |
| `weight` | 0 to 1 (default 1). A layer at weight 0 is not playing: it starts from its first pose when the weight rises, and its clip events do not fire. |
| `mode` | `override` (default): the layer's pose is lerped over the pose below it by `weight`. `additive`: the CHANGE of the clip from its first pose is added, scaled by `weight`: a breathing clip that goes 1.00 to 1.04 adds +0.04 to whatever the walk gives. |
| `mask` | Paths (as in a track's `path`). Only the tracks of the clip at or under one of them apply. Empty or absent: all of them. |
| `speed`, `loop` | Playback speed (default 1) and whether the layer's clip loops (default: the clip's own `loop`). |

Layers apply in order, after the main clip. A layer's clip only changes the fields it drives. Fields that only step
(`flipX`, a texture) switch to the layer's value once its weight is 0.5 or more in an `override` layer, and are ignored by an
`additive` one (there is no "difference" of a bool).

```js
hero.animator.setLayerWeight("arms", 1);               // raise a layer (e.g. while the shoot button is down)
hero.animator.playLayer("arms", "reload", 0.1);        // the layer plays another clip, with a fade
```

`playLayer` is for layers with a `clip`; a layer with `states` is driven by the parameters. Both throw with the layer
names when there is no such layer. Setting `layers` from a script (or the editor) rebuilds them: a layer that keeps its
name and its `clip` keeps playing.

### Events

Events of the clip file are sent as game events when the clip's time passes `t`, once per loop (an event at `duration`
fires when the clip wraps; one at 0 fires when the clip starts):

```js
hero.animator.on("footstep", (d) => audio.play("assets/step.wav"));   // d = { id, clip, time, foot: "left" }
world.on("footstep", (d, source) => {});                               // every animator
```

`data` is merged into the event next to `id`, `clip` (the name in `clips`) and `time` (the event's `t`); a layer's events
also carry `layer`. Those three keys are the engine's: a file that uses them in `data` is an error. The component's
`events` list (`{clip, time, name?, feel?}`) works for 2D clips too. An event of a clip file takes `feel` as well: one game feel
action or an array of them ([GAME_FEEL.md](../GAME_FEEL.md), "Effects as data"), run for the entity that plays the clip; an event
needs a `name`, `feel` or both. `anim.finished` carries `{ id, clip }` and `layer` when it comes from a layer.

### The pose is a runtime state

The fields a clip drives hold the pose of the current frame, like the transform of a physics body. **`scene.save`, prefabs
and the editor's Play/Stop write the rest value of a driven field, not the pose**, so a saved scene does not freeze a
character in mid-step. Inspecting commands (`entity.get`, the scene description, `entity.toJSON()`) show the pose that is
on screen. Duplicating an entity in the editor, or `entity.clone()`, copies what the fields hold now, pose included. An
Animator that is copied starts with no runtime state and binds to its own copy of the tree.

`animator.sample(clip, t)` poses the parts at `t` seconds of `clip` (clamped to the clip) without playing: it pauses the
Animator on that pose. The clip files are read once and shared by every Animator that names them (cached by path and
modification time).

### Frame order and where IK goes

The Animator runs in the fixed step, after physics (`update_animators`). The poses it wrote are what is drawn, so
anything that must correct the pose runs **after the Animator and before drawing**: in `engine.cpp` the point sits right
after `update_animators`, marked "After the Animator, before drawing". `IK2D` and `IK3D` ([3D IK](ANIMATION_3D.md#3d-ik)) run there, and skinned sprites are deformed
from the bones when drawing. Code that reads the
parts' transforms in `onFixedUpdate` sees the pose of the previous step.

### Hot reload, validation and errors

The Animator checks its clip files and the entities its tracks name every 15 updates (0.25 s at 60 Hz): a file saved with
new keys plays from the next check, and a part that was added to the tree starts being animated. A file with an error keeps
the last good version playing and logs the error once. The first update of an Animator logs, once per problem, every clip
whose tracks do not fit its entity.

Errors name the file, a JSON pointer, what is wrong and how to fix it:

```
anim/hero_walk.anim.json /tracks/1/path: no entity named 'bdy' under 'hero' (path 'bdy/arm_l')
    Did you mean 'body'? Valid: body.
anim/hero_walk.anim.json /tracks/0/field: Animator.clip cannot be animated: a string cannot be interpolated or switched by a clip
    Animatable fields of Animator: (the fields it lists)
anim/hero_walk.anim.json /tracks/2/keys/3/t: t is 0.5, not after the previous key (t 0.8): keys must be in ascending order of t
anim/hero_walk.anim.json /tracks/3/field: Transform.position.x on 'body' is already driven by an earlier track (position)
```

A file with problems lists the first one and "(and N more problems)". `animator.play(clip)` from a script is strict: a track
that names a missing entity or component is an error that lists the entities. The state machine, `clip` and the start of
the game are lenient: they warn once and play the tracks that resolve.

### Commands for clips

An AI (or the editor's Animation panel, [EDITOR.md](../EDITOR.md) "Animation panel") makes and fixes clips with commands, never by editing JSON by hand. Each one checks the whole file
with the loader's own rules before it writes, so nothing invalid reaches the disk, and every one that writes returns `undo`:
`{command: "anim.restore", args: {path, clip}}`. Calling `anim.restore` puts the whole previous document back (or deletes the file
when `clip` is null, the undo of `anim.create_clip`) and returns the `undo` that goes forward again.

These commands, `anim.*` (the table below) and `bones.create` / `skin.*` (the rigging commands further down), are authoring
commands: the editor, the `factoria` CLI, MCP and the AI sessions have them, the exported player does not, and a game script
cannot call them (a game plays clips with the `Animator` component and `entity.animator`, not with these).

| Command | What it does |
|---|---|
| `anim.create_clip {path, duration, loop?, doc?, tracks?, events?, overwrite?}` | Writes a new clip file; refuses to replace one unless `overwrite`. |
| `anim.set_keys {path, track, keys, entity?, extendDuration?}` | Adds or replaces keys of a track (`track` is `{path, component?, field}`), creating the track. With `entity`, the part and component must exist on it. |
| `anim.remove_keys {path, track, times \| all}` | Removes keys; a track left without keys disappears. |
| `anim.move_keys {path, keys: [{track, t}], offset?, scale?, pivot?}` | Moves and scales selected keys in time; refused if one would land on another key or outside the clip. |
| `anim.set_interp {path, keys, interp, in?, out?}` | `linear`, `step`, `bezier` (tangents) or a tween easing, for the selected keys. |
| `anim.add_track` / `anim.remove_track` | Adds a track (with keys, or the part's current value as its first key) or removes one; `track` is an index or `{path, component, field}`. |
| `anim.add_event` / `anim.move_event` / `anim.set_event` / `anim.remove_event` | Events `{t, name, data?}`; `event` is an index or `{t, name?}`. |
| `anim.set_clip {path, duration?, loop?, doc?}` | Duration (refused when shorter than the last key or event), loop, description. |
| `anim.list {entity \| path, full?}` | The Animator's clips with their tracks (the `index` the commands take), events and problems; `full` adds the whole file. |
| `anim.pose {entity, clip, t}` | Poses the entity (parts, bones, skins, IK) as the clip is at `t` and leaves it there; the Animator pauses. |
| `anim.filmstrip {entity, clip, frames?, onionSkin?, region?, zoom?, path?}` | One labelled picture with a grid of poses (the game is not stepped, the entity is put back). `onionSkin` draws faint neighbours under each pose. Needs graphics. |
| `anim.exposure {entity \| clip, from?, to?, step?, mode?, view?, width?, rig?, limits?, path?}` | One still picture of the whole motion (see "Exposure: a still of a motion" below) plus numbers: foot slides, pops, joints past their limits. No graphics needed. |
| `anim.check {entity \| path, clip?, rig?, samples?}` | Findings `{kind, severity, clip, track?, part?, message, hint}`: `no_change`, `loop_jump`, `unknown_part`, `leaves_view`, `ik_out_of_reach`, `foot_skate` (3D clips only, docs/animation/ANIMATION_3D.md), `invalid_clip`. |
| `bones.create {parent, points, names?}` | A chain of `Bone2D` entities along joint positions. |
| `skin.bind {entity, root \| bones, mesh?}`, `skin.auto_weights`, `skin.set_weights {entity, vertices, bone, weight, mode}` | Skin a Sprite to bones, write the automatic weights out, and paint them (`set`, `add`, `smooth`). |

`anim.check` with only `path` looks at the file (`no_change`, `loop_jump`); with `entity` it also poses the clip `samples` times
(the entity is put back afterwards) to find a part that is in the camera's view in some poses and completely outside it in
others, and an `IK2D` target the bones cannot reach in some poses. A clip with a track that names no part is reported once as
`unknown_part` and the posed checks are skipped for it until it is fixed. `leaves_view` needs an orthographic primary Camera.

### Generating clips: anim2d.generate

`anim2d.generate {rig, kind, params?, out, overwrite?}` writes a clip made from a rig's own proportions (a prefab made by
`rig2d.create`, "Rigging from parts" below), so a character with bones and no hand-keyed animation moves in one call. `anim2d.generators`
lists the kinds with their parameters. Every key is an absolute value (the bone's rest value plus an offset), rotations stay inside the
bones' limits, the same call writes the same bytes, and the clip records how it was made in `generated` (its provenance has `kind: "anim2d"`, and a clip made with `ai: true` is listed in the "2D animation" category of the AI declaration), so `assets.regenerate`
remakes it when the rig changes and the undo (`anim.restore`) puts the old file back.

The kinds that play once (`loop` false) are the actions, for the templates `humanoid_side`, `humanoid_front`, `quadruped` and `bird` (a
`chain` has no body: the error says so); a rig that lacks a bone the kind needs gets the list of its bones:

| Kind | What it does | Parameters |
|---|---|---|
| `jump` | Crouch (hips down, knees bent), take off with the legs extended and the arms up, hang in the air, land with a cushion and come back to the rest pose. | `height` (hips rise, in leg lengths, default 0.6), `crouch` (in leg lengths, 0.25). The height reached, in world units, is `generated.jumpHeight`. |
| `attack` | Wind up, strike and recover. A humanoid strikes with one arm (the torso and the hips go with it, the other arm balances); a quadruped and a bird strike with the neck and head. Ends in the rest pose. | `swing` (degrees, 100), `side` (`left` or `right`, the humanoid's striking arm; default `left`, which in `humanoid_side` is the near arm). |
| `hit` | A short recoil of the hips, spine and head (the head lags) and back to the rest pose. | `force` (1), `from` (`front` pushes the body back, `back` forwards). |
| `death` | A stagger, then the fall to the ground with a small bounce; the last key stays, the clip does not return to the rest pose. | `direction` (`forward` or `backward`). |

A foot on the ground keeps its `IK2D` target in a jump: the hips never rise above the rest height while it is planted, and when the
hips move sideways (attack, hit) they sink as far as the leg's reach needs. A rig without IK gets its legs folded by rotation
instead; a `humanoid_front` without IK does not fold its legs in `jump`, `attack`, `hit` or `death`. When the arms have `IK2D` hand targets, the targets follow the shoulder (hips, spine and chest) in every kind. A front view (`humanoid_front`) has no sideways movement of the feet: its arms raise outwards and chop, and it buckles and
rolls in a death. `idle`, `breath`, `blink`, `walk` and `run` are the kinds that loop (blink plays once).
`swing` of `attack` is ignored in `humanoid_front` (the arm always goes up and chops the same way); it sets the arc of the strike in the side views.

### Exposure: a still of a motion

`anim.exposure {entity, clip, from?, to?, step?, mode?}` draws ONE image of a clip over time, like a long-exposure photograph, so a bug
shows in a single picture. It samples the clip every `step` seconds (default: the window `from`..`to`, the whole clip, divided by 24, so 25 poses; at
most 600 poses, else the error says which `step` fits) and draws, on a light background: `ghosts` (the skeleton at up to 12 earlier poses,
fainter the older), `trails` (the path of every joint, blue at `from` to red at `to`, with a legend bar under the picture), `skeleton` (the
last pose solid: bones as lines, joints as dots) and, for 3D clips, `contacts` (a ring where each planted foot lands, a line to where it
ends and its slide in model units, pink when it slides 5% of its leg or more). `mode` is `all` (the default) or a comma list of those
names. The drawing is on the CPU, so it needs no graphics, and the same input gives the same PNG bytes and numbers. The joints of a 2D
clip are the entity's `Bone2D` bones (origin, and the tip of the last bone of a chain); an entity with none uses the parts the clip's
tracks drive. The entity is put back as it was. Without `path` the picture is temporary; with `path` it is kept.

The result carries what the picture cannot say: `pops` (`{joint, t, distance, typicalStep}`: a joint that moves over 5 times its mean step
and over 2% of the motion's size between two samples; `t` is the later sample, so it is the frame where the jump lands) and `limits`
(`{joint, t, by, value, min, max}`, the worst moment of each joint: a 2D bone whose pose is past its `Bone2D.minAngle`/`maxAngle`). Lower
`step` to find where a pop begins. For a 3D clip see "Exposure of a 3D clip" in docs/animation/ANIMATION_3D.md.

`factoria validate` checks every `*.anim.json` of the project (hidden folders, `node_modules` and a top-level `build/` skipped),
and every clip an `Animator` of a scene or prefab names: a missing file (with "did you mean" over the project's clips), and
tracks that resolve to no part of that Animator's entity or to a part without the component.

## Sprite sheets: SpriteAnimator

`SpriteAnimator` plays the frames of a sprite sheet on the `Sprite` of the same entity (it sets the sprite's `region` every
frame). A sheet that `assets.animate_svg`, `assets.bake_sheet`, `assets.slice_sheet`, an Aseprite import or the bake of an image document with frames and tags ([IMAGES.md](../IMAGES.md), "Frames and tags") made has a `sheet`
entry in `assets.json` with its grid, `padding`, `pivot` and named clips (`firstFrame`, `lastFrame`, `fps`, `loop`); the
game plays a clip by its name:

```json
{ "Sprite": { "texture": "assets/art/hero.png" },
  "SpriteAnimator": { "clip": "run" } }
```

- `clip` is a clip name of the sheet of `Sprite.texture`. A wrong name is an error that lists the clips and suggests the
  closest (`project.validate` reports it for scenes and prefabs). Empty plays the numeric range below.
- `columns`, `rows`, `firstFrame`, `lastFrame`, `fps` and `loop` are still there. With a `clip`, a value you set overrides the
  one of the clip (`fps` 24 over a clip's 12); one you leave at its default is taken from the clip. `loop` is the exception:
  only `loop: false` overrides (a looping clip then plays once); `loop: true` cannot make a clip baked as non-looping
  repeat, bake it with `loop: true`.
- `events` is a list of frame events, `[{frame, clip?, name?, data?, feel?}]`: when the animation shows `frame` (the absolute
  index in the sheet's grid, row by row) it sends the game event `name` with `{id, clip, frame, ...data}` and runs the game feel
  actions of `feel` ([GAME_FEEL.md](../GAME_FEEL.md), "Effects as data"), for example a hit-stop and a shake on the frame where the
  sword lands. `clip` limits the event to one clip of the sheet. A loop fires the frame once per pass and a long step fires the
  frames it skipped in order; a seek back fires nothing. The animators move on early in the frame, before the UI and the scripts,
  so the game event, the sound and the effect of a frame event are handled in the frame that shows the frame. Time that does not
  move (`time.scale` 0, the editor's edit mode) fires no event.
- `mode` is `forward` (default), `reverse` or `pingpong` (forward then back, without repeating the end frames; one that does not loop stops back on its first frame).
- The sheet's `padding` is skipped by itself; the sheet's `pivot` (and the clip's) is used when the Sprite has no pivot of its
  own. The sheet counts the pivot from the TOP-left, `Sprite.pivot` from the bottom-left (y flipped); see
  [ASSETS.md](../ASSETS.md). `sheetPivot: false` ignores it.
- A clip that does not loop stops on its last frame and sends the game event `clipEnded` with `{id, clip}` once. `ended` is
  true meanwhile (runtime, not saved).

From a script:

```js
const fx = world.spawn({ name: "Boom", components: {
  Transform: { position: [x, y, 0] },
  Sprite: { texture: "assets/art/shockwave.png" },
  SpriteAnimator: { clip: "boom" } } });
fx.spriteAnimator.on("clipEnded", () => fx.destroy());   // the handler only gets this entity's event
fx.spriteAnimator.play("pop");        // switch clip by name; play("pop", true) restarts it; throws on a wrong name
fx.spriteAnimator.clips;              // ["pop", "boom"]
fx.spriteAnimator.clipInfo("pop");    // {name, firstFrame, lastFrame, fps, loop, pivot}
```

The simulation steps the animators with the game clock (`update_sprite_animators`, `fa/scene/sprite_animator.h`, in the
fixed step after the vfx systems: no GPU needed), so the animation advances in a headless run, a replay, `factoria test` and
a run with `--no-graphics` as it does for a player, and the world state is the same frame by frame with or without a
renderer. It reads the size of the sheet from the image file (or the packed atlas) and not from a GPU texture; a texture that
exists only on the GPU (`runtime:`, `target:`) keeps the region the renderer gives it when it draws. At `time.scale` 0
no clip advances. A clip a script changes is shown in the same frame's picture.
`assets.preview_sheet` shows the clips and checks them before you wire them in; the editor's Project panel plays them.
The Neon Swarm example makes its kill effect this way (`examples/neon-swarm`, if you got it with `project.create {example: "neon-swarm"}`; the clip format and commands above are all you need).

## Where it runs and what the renderer reads

`update_animators` (`fa/scene/animation.h`, in `fa_scene`: no GPU needed) runs once per FIXED step, after physics and
before the step's game events are dispatched, so clip events reach `world.on` in the step that produced them. It does not
run while `time.scale` is 0. Headless runs animate exactly as windowed ones.

The result is `Animator::skinPalettes` (`components.h`): per skin of the model, one skinning matrix per joint, in the glTF's
model space (`jointGlobal * inverseBindMatrix`); `Animator::palette` is the first one. Entities without a skin or rigid
part keep empty palettes. `skeleton.h` reads the rig (`load_skeleton`: nodes, skins, clips, and the
`JOINTS_n`/`WEIGHTS_n` of every skinned primitive) and `animation.h` samples clips (`sample_clip`, `blend_poses`,
`skin_palette`), both testable without a GPU. LINEAR, STEP and CUBICSPLINE samplers are supported; morph-target weights
are not read yet (the targets themselves are imported with the model: `MorphWeights`).

## Rigid parts

Many models are not skinned: every body part is a plain mesh under a bone node (RobotExpressive, Blender exports with no
weight painting), or the mesh nodes themselves are animated (Kenney's cube pets). The Animator plays them with no change
to the file. The importer (`parse_skeleton`) gives every mesh with no skin of its own that sits on an animated node, or
under one, a rigid skin: one joint per animated node, every vertex 100% on its joint, the inverse bind matrix the inverse
of that node's rest matrix. A part follows its nearest animated ancestor (itself included). Meshes with no animated node
above them stay static, and a file with clips that nothing can play (no skin, no mesh on an animated node) logs one
warning that names the clips.

## How it is drawn

A skinned model with an `Animator` is drawn on the GPU: every vertex blends up to 4 joint matrices of the palette. Before
the first fixed step there is no palette yet and the model shows in its bind pose. Limits and choices:

- **Several skins:** each mesh is drawn with the palette of its own skin (a file with two skins over the same joints, one
  per hand, draws both right). The skins of a file are numbered as in the glTF; the importer's rigid skins come after.
- **At most 512 joints per skin** (3x4 matrices in an RGBA32F image the vertex stage reads with `texelFetch`, 3 texels a
  joint, so no vertex uniform limit of WebGL2/GLES3 applies). A vertex holds its joint indices in 9 bits (the low 8 in the
  joint byte, the ninth in the sign of the weight), so it is as large as it was: 20 bytes. Over the limit the model is drawn
  in bind pose and a warning says so; so is a GPU that cannot sample RGBA32F in the vertex stage. Rigs that FactorIA
  generates (`rig.fit`, `rig.skin`) have the same limit of 512 bones.
- Shadows follow the animation (the shadow pass uses the same palette).
- Each animated model is its own draw (a palette per entity): skinned entities never join an instanced batch, even with
  the same model. Many static copies of a model (no Animator) still instance.
- **Culling bounds:** the bounds of an animated model are the box of its bind pose carried by every joint of the palette,
  joined. It is recomputed every frame, never too small, and a little generous when a joint moves far from its vertices.
  The same box decides the camera and the shadow-light culling.

## Bones and IK

A 2D skeleton is plain entities with a `Bone2D` component, a sprite that follows them (`SpriteSkin`) and, where a limb must
reach a point, an `IK2D`. It is all `fa_scene` code: no GPU, the same numbers in a headless run, a replay and a window.

```json
{ "id": "arm", "components": {
    "Transform": { "position": [0, 0, 0] },
    "Sprite": { "texture": "assets/arm.png", "size": [100, 24], "pivot": [0, 0.5], "meshColumns": 10, "meshRows": 2 },
    "SpriteSkin": { "bones": ["upper", "lower"] } },
  "children": [
    { "id": "arm_upper", "name": "upper", "components": { "Bone2D": { "length": 50 } }, "children": [
      { "id": "arm_lower", "name": "lower", "components": {
          "Transform": { "position": [50, 0, 0] },
          "Bone2D": { "length": 50, "minAngle": 0, "maxAngle": 150 },
          "IK2D": { "target": "hand_goal", "bend": "positive" } } } ] } ] }
```

### Bone2D

A bone is an entity of the hierarchy with a `Bone2D`. It starts at the entity's origin and runs `length` world units along
the entity's local +X axis, so the bone of a child normally sits at `position: [parent.length, 0]`. A bone is posed by its
`Transform`: write `Transform.rotation.z` (degrees) from a script, a tween or an `onFixedUpdate`; a child bone follows its
parent as every child does. Nothing is drawn for a bone unless you ask (`debug.bones()`, the editor overlay).

`minAngle` and `maxAngle` are the range `Transform.rotation.z` may take. **Only `IK2D` enforces them**: a script that
writes the rotation directly is not clamped. A range of 360 degrees or more is free (the default, -180 to 180, is free).

### SpriteSkin

`SpriteSkin` bends the picture of the `Sprite` on the same entity. It deforms the sprite's 2D mesh, which is the
`meshColumns` x `meshRows` grid of the sprite (`Sprite` doc: mesh) or, with `outline: true`, a grid cut to the opaque pixels
of the texture. A skin on a sprite with neither says so (one warning) and the sprite is drawn as a plain quad.

- `bones` lists up to 64 bones, in the order the `weights` use. An entry is a name, a path of names (`"hip/knee"`, direct
  children one after the other) or an entity id. Names are looked up under the sprite's entity first, then under each of
  its parents (so a prefab instance finds its own skeleton, wherever the sprite sits in it), then ids anywhere. A name that
  matches no `Bone2D` is left out of the skin and one warning says which and suggests the nearest names.
- **Bind pose.** The skin remembers where the bones were relative to the sprite when it was bound (`bindPose`: six numbers
  per bone, the bone's matrix in the sprite's local space; written by the engine, you do not edit it). A bone that has
  moved from there drags its vertices by the difference, so a skeleton that is moved as a whole with the sprite deforms
  nothing, and bones at the bind pose draw the sprite exactly as it is. The engine binds a skin when the scene loads, at
  the start of every fixed step (before anything moves a bone) and before drawing, whenever it has bones and no valid
  `bindPose`: pose the skeleton the way the picture was drawn, in the scene file. A skin whose bones are not all found
  yet stays unbound, draws undeformed, and is tried again each step. Set `bindPose` to `[]` to bind again at the current pose.
- **Weights.** `weights: "auto"` (the default) gives each vertex to its nearest bones: the weight of a bone is
  `1 / (d^2 + 0.25)` with `d` the distance from the vertex to the bone's segment at the bind pose, the 4 heaviest bones are
  kept, those under 2% of the total are dropped and the rest are normalised; equal weights go to the lower bone index.
  It is a pure function of the bind pose, so it is the same everywhere. For your own weights give an array with one entry
  per vertex of the grid, in the order of `Sprite.vertexOffsets` (row 0 is the top edge, left to right): each entry is
  `[bone, weight, bone, weight, ...]` with `bone` an index into `bones` and up to 4 pairs, normalised on use; a vertex
  with no valid pair follows no bone. For an `outline` skin the array is indexed by the full grid (columns x rows below).
- **Outline.** `outline: true` replaces the `meshColumns` grid: a grid with `outlineDetail` cells along the longer side of the
  sprite (2 to 64) is laid over the picture and a cell is kept when one of its pixels (plus one pixel around, so the filtered
  edge is not cut) has alpha above 5%. Transparent margins cost no fill. The traced grid is cached per texture file and
  region and forgotten when the texture is reloaded. It reads the image file itself: a texture that exists only as a
  packed atlas or as a `.ktx2` twin, or a runtime texture, cannot be traced, so the full grid is drawn and one warning
  says why. A sprite without a texture (a colour quad) is opaque everywhere.
- **Drawing.** The vertices are deformed on the CPU into the same 2D vertex stream a mesh sprite uses: no new shader, a skinned
  sprite batches with its neighbours like any mesh sprite (a hundred of them are one draw call with the same texture and
  blend), and `Sprite.vertexOffsets` (applied before the bones), `skew`, `flipX`, `tint`, lights and `layer` work as they do on a
  mesh sprite. For each vertex the order is: grid place, `vertexOffsets`, bones, `skew`, the entity's matrix. Only
  world-space sprites are skinned; a screen-space sprite with a `SpriteSkin` is drawn undeformed. The outer effects of a
  `SpriteFx` (outline, glow, drop shadow) are cut at the skinned mesh: it has no margin around the picture.
- `entity.bounds()`, the editor's picking and the selection outline use the deformed mesh.

### IK2D

`IK2D` goes on the **last bone of the chain** (the entity needs a `Bone2D`) and turns the bones above it so the tip of that
bone (its origin plus `length` along its X axis) reaches `target`, the entity whose position it follows.

| Field | Meaning |
|---|---|
| `target` | Entity to reach, by id; its world position (x, y) is the goal. |
| `solver` | `twoBone` (default): exact, for a limb of exactly two bones (this bone and its parent, which needs a `Bone2D`); `ccd`: iterative, for `chainLength` bones up the parents (1 to 16, all with a `Bone2D`). |
| `chainLength` | Bones turned by `ccd`, counting this one. |
| `bend` | `twoBone` only: which way the joint folds. `positive`: this bone ends up turned counter-clockwise from its parent (its `rotation.z` greater), `negative`: clockwise. Under a mirrored parent the result is the mirror image, so a flipped character keeps its knees. |
| `weight` | 0 to 1: how much of the solution replaces the pose the bones had before the solver ran (0 leaves it alone, 1 is the full solution, a blend turns each bone the short way). |
| `groundMask` | Planted feet (below): bitmask of the physics layers the foot ray hits. 0 (default) = off, the target is reached as it is. |
| `groundReach` | The ray looks this far above and below the target, in world units (24 by default). Keep it smaller than the gap to a ceiling above the head: the ray starts at `target.y + groundReach`, so a thin ceiling in reach can be the first hit. |
| `groundOffset` | Distance from the hit point up to where the tip rests (the ankle above the sole), in world units. 0 by default. |
| `groundRest` | Height of the target over the character's origin (its root, see Planted feet) when the foot is planted on flat ground, in world units. 0 by default. |

The solver runs once per fixed step, **after the animators have posed the bones and before the frame is drawn**, in the
order the `IK2D` components were added (when two chains share a bone the later one has the last word). It writes
`Transform.rotation.z` of the chain's bones, so whatever a clip or a script set on those bones in the same step is
replaced by the solution (use `weight` to keep part of it); the other bones keep their pose. It does not run while
`time.scale` is 0.

- **Planted feet** (`groundMask` not 0): every solve casts a ray straight down at the target's x, from `groundReach` above the
  target to `groundReach` below it. The chain aims at the floor the ray finds instead of at the target.
  - The rule: `aim.y = hit.y + groundOffset + max(0, target.y - (root.y + groundRest))`. `root` is the character: the nearest
    ancestor of the IK2D entity that has a `RigidBody2D`, else the topmost ancestor. A scene container that holds both the
    character and the terrain is therefore not the character, as long as the character has a `RigidBody2D`.
  - A walk clip that moves a foot marker still works as the target. While the marker is at or below its rest height
    (`groundRest` over the root) the foot stands on the floor wherever it is (a step up, a ledge, a slope). The part of the
    marker's height above the rest height is kept as the swing lift on top of it. The target entity is never moved, only the
    point the solver aims at.
  - No hit within the reach = the target is used as it is. The engine warns once when a ray has never hit anything after 300
    solves (a wrong layer, a floor out of reach, or a character that is simply in the air).
  - The character's own colliders (the root entity and everything under it) are ignored by the ray.
  - `groundReach`, `groundOffset` and `groundRest` are world units, not scaled with the root's scale. The ray is always
    vertical (world down), even for a rotated character.
  - The distance that `solve_ik2d` returns and `anim.check`'s `ik_out_of_reach` judges is to the grounded aim, not to the target
    entity.
  - Switch `groundMask` to 0 where the legs should follow the marker alone (a jump: a script sets `ik.groundMask`).
  - Only the engine's fixed step has the physics world: `ik2d` one-off solves and the editor's bone tools leave `groundMask`
    alone and reach the plain target. Sky Hopper's hero uses it (`prefabs/player.prefab.json`).
- **Out of reach** the chain stretches straight toward the target and stops there; `twoBone` also stops at the nearest the two
  bones can fold (the difference of their lengths) when the target is too close.
- **Angle limits** (`minAngle`, `maxAngle` of each bone) are kept: when a limit forbids the way to the target the tip falls short
  instead of breaking the joint. `ccd` repeats (at most 24 sweeps, until the tip is within 0.01 of the target) and keeps
  the limits on every turn.
- A broken `IK2D` (no `Bone2D` on its entity, no target, a parent without a `Bone2D` for `twoBone`, a `chainLength` longer than
  the bones above it) changes nothing and logs one warning for that component that says how to fix it.
- The solvers use `fa::det` trigonometry and the skin only `+ - * /`, so the same scene gives the same bits on every
  platform and in a replay.

### Spring bones

`SpringBones2D` makes a chain of `Bone2D` entities (a tail, a scarf, hair, an antenna) swing after the character without a clip.
Put it on the entity of the chain's first bone; the chain is that bone, the first `Bone2D` child of it, the first `Bone2D` child of
that one and so on (at most 64 bones). `root` names the first bone instead (an entity name or id), so the component can sit on any
ancestor.

```json
{ "SpringBones2D": { "stiffness": 0.3, "damping": 0.15, "gravity": [0, -980],
                     "colliders": [{ "entity": "head", "offset": [0, 4], "radius": 12 }] } }
```

- Every fixed step, after the clips and `IK2D`, each bone's tip is a particle pulled back to where the animated pose puts it
  (`stiffness`, 0 hangs loose, 1 is rigid), loses speed (`damping`), falls (`gravity`, world units per second squared: pixels,
  default (0, -980)), keeps the bone's length and stays out of the circles of `colliders` (an entity, an `offset` in its frame
  and a `radius`). The result is written to each bone's `Transform.rotation.z`, kept inside the bone's `minAngle` and `maxAngle`.
- `sceneWind` (0..10, default 1) adds the scene's wind (`SceneSettings.wind`, x and y, docs/OUTDOORS.md "Wind"; 1 m/s is 100 units a
  second) to the fall: an acceleration of 0.6 per m/s of the wind, gusts included, at the root of the chain. 0 ignores it.
- The chain lags and swings when the character moves because it is simulated in world space; a root that jumps further than ten
  chain lengths in one step puts the chain back on the animated pose instead of whipping it.
- What a clip or `IK2D` gives a bone is the pose the spring returns to: a bone whose angle was not changed since the spring wrote it
  keeps the animated angle it had. With `enabled: false` (or when `root` or the bones change) the
  bones get the animated angle back. A `root` that is not a `Bone2D` changes nothing and logs one warning.
- `status` reports `{bones, active}` (`active` is false once the chain hangs still). The editor's bone tools solve `IK2D` alone and
  never run the spring, so the pose you edit is the animated one. Deterministic: `fa::det` trigonometry, the fixed step, no wall
  clock, the same scene gives the same bits.
- Things to know: the rest pose is the angle each bone has when the chain starts (after a reload, a bone that nothing animates and
  that was saved swung becomes its rest, so animate the bones or save the scene before they swing); bone k+1 is assumed to start
  at the tip of bone k (put its `Transform.position` at `(length, 0)` of bone k); `IK2D` on the same bones reads the sprung angle,
  because the spring runs after it in the same step. Deactivating the entity of the component gives the animated angles back;
  removing the component leaves the last written angles until a clip or IK2D sets them (set `enabled` to false first).

### Rigging from parts: rig2d.create

`rig2d.create {template, parts | image, out}` writes the whole prefab from the pictures of a character: one entity per
bone named as the template names it (`rig2d.templates` lists the templates, bone names and the words of a part name that
pick each bone), a child `<bone>_art` of each bone with the `Sprite` (pivot at the joint, upright at rest), a
`SpriteSkin` on the parts whose bone continues into another, the template's angle limits (around the rest angle), `IK2D`
on the legs with their target entities, and `SpringBones2D` on tails, ears and hair. `parts` lists `{name, image, x, y}`
(x, y: the picture's top-left corner in the figure, y down); `image` is a layered image document (each visible pixel layer
is a part) or a folder of PNGs, which the template lays out and orders (far-side limbs, tail and cape, body, near-side
limbs, head in front). A part may also give `bone` (when its name does not say which), `pivot` and `layer`; `skin`,
`pixelArt` and `name` are options. Without `template`, the one most part names fit is used; on a tie the one with fewer bones left without a part wins, then the first of the
catalog (humanoid_front never does), and a warning says so. The prefab root sits at the bottom centre of the figure and
world units are pixels divided by `pixelsPerUnit` (default 100). The joint of a bone is the part's `pivot`, else the centre
of where the visible pixels of the part overlap its parent's (an overlap of 60% or more of the part is ignored), else the
template's place. A part that matches no bone is listed in
`unmatched`; a required bone with no part is an error that names the part to add. Hand IK is not added. `overwrite`
replaces the whole prefab, and the `undo` it returns is a `rig2d.restore` call.

The prefab root also gets a `Puppet2D` (`puppet: false` leaves it out; `rig2d.split` takes the same option) whose
`deformations` come from the template, only for the bones the built rig has. Every template with a head gets `headTurn` and
`headTilt` (the head rotates; in the front view the head also slides sideways), `breath` (the chest grows 3%) and `lean`
(the spine rotates); a face bone the rig has (`eye_l`, `eyelid_l`, `brow_l`, `jaw`, `mouth`, `pupil_l`) would also get `eyeOpen`,
`browRaise`, `mouthOpen`, `mouthSmile`, `mouthRound`, `lookX` and `lookY` (a pupil, else the eye, slides inside the eye to the side `headTurn` moves the face parts), but no
template has one yet, so these parameters stay empty and a `Face` there has only the head to turn (`headTurn`). A bone that the
prefab's `IK2D` or `SpringBones2D` moves is never deformed (the engine would skip it). Slide amounts scale with the
head's length. The answer's `puppet` lists the `params` used and the number of `deformations`. They are ordinary
`Puppet2D` fields: edit them with the component commands, there are no puppet-specific commands.

**How a part name finds its bone.** The name is split into words (`Upper Arm L`, `upper_arm_l` and `upperArmL` are the same), the side
words `l`, `left`, `lt`, `r`, `right`, `rt` are taken out and set the side, and what is left is compared with the words each bone of
the template lists (`rig2d.templates`): a whole-name match wins; else a listed word of four letters or more found inside the name
(longest word first); a shorter word (`arm`, `ear`) only as a whole word, so `armor` is not an arm and `beard` is not an ear. A
side view puts a name with no side on the near (`_l`) limb. A `bone` on the part skips all this. Two limits to know:

- The template is chosen from the names only, never from the shape of the pictures: the one that fits most names wins, and on a tie
  the one with fewer bones left uncovered, then the first of the catalog (`rig2d.split` decides its template from the joint names the same way). A character lying down, or a quadruped standing on two legs, has the same names as an upright
  humanoid or a four-legged animal, so it is not told apart: pass `template`, and expect the template's rest angles and limits to
  be those of the pose it names, so draw the figure in that pose.
- Names the template does not know go to `unmatched` and are not built; a required bone with no part is an error.

### Rigging from one picture: rig2d.split

`rig2d.split {image, joints, out, template?, extend?, ik?, springs?, puppet?, skin?, name?, pixelArt?, overwrite?}` is for a
character drawn as ONE picture (a generated image, a sketch). `joints` is `[{name, x, y}]`: the bone names of the template
(`rig2d.templates`) and where each joint is in the picture's pixels (y down); every required bone needs one, and the template is
detected from the names unless `template` is given. Each opaque pixel goes to the nearest bone segment, so put each joint on its
own limb (a limb drawn over the body loses pixels to it near the joint). Each part is written as a PNG in `<out without
.prefab.json>.parts/`, then the rig is built as `rig2d.create` builds it (same `ik`, `springs`, `skin` and `puppet` options).

So that a bent joint shows no hole, every parent part is extended under its child: the edge colours of the picture continue past
the whole cut, and the parent is drawn behind the child. The depth is `extend` pixels (0 to 64) when given; otherwise automatic:
the larger of 4% of the figure's height (the opaque rows, at least 2) and half the cut's width plus 1, never more than 128 pixels. The part pictures are
written before the rig is built and stay if the build fails. The answer lists the parts, how many pixels each extension filled, the
joints outside the figure and the warnings.

### Puppet2D: face and body parameters

`Puppet2D` goes on the root entity of a `Bone2D` tree (`rig2d.create` and `rig2d.split` add it) and turns a few named parameters
into offsets of the bones' transforms, so a clip, a timeline or a script drives a face or a breath with one number.

A voice drives `mouthOpen`, `mouthSmile` and `mouthRound` by itself with a `LipSync` on the same entity ([Faces](ANIMATION_FACES.md)).
A `Face` on the same entity writes `eyeOpen` (blinks), `browRaise`, `mouthOpen`, `mouthSmile`, `mouthRound`, `lookX`, `lookY` and a quarter of `lookX` into `headTurn` on top of what a clip or a LipSync left ([Faces](ANIMATION_FACES.md#the-face-component)).

| Parameter | Neutral | Range of the generated table |
|---|---|---|
| `headTurn`, `headTilt` | 0 | -1 to 1 |
| `eyeOpen` | 1 | 0 (closed) to 1 |
| `browRaise`, `mouthSmile`, `lean` | 0 | -1 to 1 |
| `mouthOpen`, `mouthRound`, `breath` | 0 | 0 to 1 |
| `lookX`, `lookY` | 0 | -1 to 1 (`lookX` is on the character's side like `headTurn`: +1 its right; `lookY` +1 up) |

The parameters are ordinary float fields (`scene.set_component`, a clip track `{"path": "", "component": "Puppet2D", "field": "headTurn"}` when the Animator sits on the puppet's root, `entity.get("Puppet2D").headTurn = 1`);
the range is only where the generated table has keys (a value outside the keys holds the last one). In the table
`rig2d.create` writes, in a `humanoid_side`, `headTurn` +1 rotates the head by -6 degrees (clockwise: the character, facing +x, looks to
ITS right); in a `humanoid_front`, +1 slides the head and face parts towards -x (the character's right, the left of the picture)
and -1 towards +x, and the head's rotation goes to the same side as the slide. `headTilt` +1 is -10 degrees;
`lean` +1 is -8 degrees on the spine; `breath` 1 scales the chest by 1.03.

`deformations` is the table, a JSON array. Each entry says what one parameter does to one bone:

```json
{ "Puppet2D": { "headTurn": 0.5, "deformations": [
  { "param": "headTurn", "bone": "head",
    "at": [ { "value": -1, "rotation": 6 }, { "value": 0 }, { "value": 1, "rotation": -6 } ] } ] } }
```

`bone` is a name, id or path from the root; `at` lists keys by ascending `value`, each with optional `position` ([x, y], added) and `rotation`
(degrees, added) offsets and a `scale` ([x, y], default [1, 1]) that multiplies the bone's scale. The change is blended linearly
between the two keys around the parameter's value, and a value outside the keys holds the first or last key (the neutral key is
`{value: 0}`, or `{value: 1}` for `eyeOpen`). Several entries may move the same bone: positions and rotations add up, scales multiply.

- The order of a fixed step is: the clips and Animators pose the bones, then `Puppet2D` adds its offsets on top of that pose, then
  `IK2D`, then `SpringBones2D`. The offsets are re-applied every step on the animated pose, so they never pile up; a clip that
  poses the same bone again wins on that field (it is the new base).
- A bone that `IK2D` turns (any bone of a chain), a `SpringBones2D` chain swings, or another `Puppet2D` deforms is a CONFLICT: the
  later system would overwrite the result, so the entry is left out and reported. Deform the parent of the chain or move the IK
  target. An unknown parameter or bone, or a bad key, is left out too, with a message that names the JSON pointer, what is wrong and a
  "did you mean". `factoria validate` reports each one as a warning at the entry's pointer (`/components/Puppet2D/deformations/<i>/bone`), and also two `Puppet2D` that deform the same bone, which only a running game would find. A `Puppet2D` that comes from a prefab is reported in the prefab file, not in each scene that places it.
- A deactivated puppet, or one whose component is removed, gives its bones their animated pose back.
- There are no `puppet2d.*` commands: edit `deformations` and the parameters with the component commands (`scene.set_component`,
  `scene.add_component`) like any component. Only `+ - * /` are used, so the same scene gives the same bits everywhere.

### Scripts, debugging and cost

```js
import { Behaviour, debug, input, world } from "factoria";
export default class Reach extends Behaviour {
  onUpdate() {
    world.find("hand_goal").position = [input.mouse.world.x, input.mouse.world.y]; // the IK2D follows it at the next fixed step
    debug.bones(this.entity);                               // draws every Bone2D of this entity and below, for one frame
  }
}
```

`debug.bones(root?, color?)` draws a thin kite from the origin to the tip of every `Bone2D` of `root` and its descendants (all
the bones of the scene without `root`). In the editor, **Selection overlay** draws the bones of the selected entity and
those its `SpriteSkin` names. `Bone2D`, `SpriteSkin` and `IK2D` are components like any other: `entity.get("Bone2D").length`,
`entity.add("IK2D", { target: goal })`, `entity.transform.rotation = [0, 0, 30]`.

A skinned vertex costs one weighted sum of at most 4 matrices, so skins are cheap: the `skinned-sprites` fixture
(`tools/cli/tests/fixtures/skinned-sprites`: 50 skinned 8 x 2 sprites, 10 with `IK2D`, bones swung by a script every frame) is
one draw call, and its `drawCalls` and `entities` are checked by `tools/cli/tests/perf/skinned-sprites.perf.json`. Keep grids
small (8 x 8 is plenty for a limb; an outline of 16 to 24 cells for a body).

The editor's Panels > Bone tools draws a bone chain with clicks, binds a sprite, paints weights with a brush and drags IK targets
([EDITOR.md](../EDITOR.md), "Bone tools"); each step is the command described above (`bones.create`, `skin.bind`,
`skin.set_weights`), so an AI does the same without the window.

Not there yet: skinning of screen-space sprites. For the bones of a 3D model see "3D bone clips" and "3D IK" below.
