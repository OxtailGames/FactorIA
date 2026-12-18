# Animation: 3D bone clips and IK

Part of [Animation](../ANIMATION.md): 3D bone clips, 3D IK, generators, retargeting and previews.

## 3D bone clips

A skinned model made by `rig.bake` ([RIGGING.md](../RIGGING.md)) is animated with the same `*.anim.json` files, whose `format` is
`factoria.anim3d/1` (`schemas/anim3d.schema.json`). A 2D clip drives fields of entities; a 3D clip drives the **bones** of the
skin, each named by its canonical name (`thigh_l`, `spine_2`, `root`). The keys (`t`, `value`, `interp`, `in`, `out`), the easings
and the events are the ones of the 2D clips.

```json
{ "format": "factoria.anim3d/1",
  "rig": "assets/models/hero.rig.json", "template": "humanoid",
  "duration": 1.0, "loop": true, "groundSpeed": 1.26,
  "tracks": [
    { "bone": "thigh_l", "channel": "rotation",
      "keys": [ { "t": 0, "value": [-28, 0, 0] }, { "t": 0.5, "value": [24, 0, 0], "interp": "quadInOut" }, { "t": 1, "value": [-28, 0, 0] } ] },
    { "bone": "root", "channel": "translation",
      "keys": [ { "t": 0, "value": [0, -0.03, 0] }, { "t": 0.25, "value": [0, 0, 0] }, { "t": 0.5, "value": [0, -0.03, 0] } ] } ],
  "events": [ { "t": 0.0, "name": "footstep", "data": { "bone": "foot_l" } } ],
  "contacts": [ { "bone": "foot_l", "from": 0.0, "to": 0.6 } ] }
```

- **Channels.** `rotation` is the bone's rotation from its rest pose, in degrees as `(x, y, z)` = (pitch, yaw, roll) in the
  engine's order (`Quat::from_euler_deg`), in the bone's local frame; with `"rotation": "quat"` at the top of the file the values
  are quaternions `(x, y, z, w)`. Every `rig.bake` bone rests with an identity rotation, so the rotation is the bone's local
  rotation in a frame with the model's axes (+Y up, the character faces +Z; +X rotation tips an upward-pointing bone towards +Z).
  `translation` is an offset from the rest position in the parent's frame, in model units (normally only `root` has one).
  `scale` multiplies the rest scale per axis. A bone with no track rests. `weights` animates one morph target (blend shape) of the
  model: `"bone"` is the glTF node that carries the mesh, `"target"` names the target (the names of `MorphWeights.names`) and each key's
  `value` is one number; one track per target:
  `{ "bone": "Face", "channel": "weights", "target": "smile", "keys": [ { "t": 0, "value": 0 }, { "t": 0.4, "value": 1 } ] }`.
  Keep `"factoria.anim3d/1"`: every older file stays valid and only an engine from before the channel existed rejects a file that
  uses it (its "unknown channel" error lists the valid ones). A `weights` track on a node the model lacks is skipped like a missing bone.
- **Morph weights in glTF animations.** A glTF animation channel on `weights` (LINEAR, STEP or CUBICSPLINE) plays like a bone
  channel: each target is named by the mesh's `extras.targetNames` (`target0`, `target1`... when unnamed). The Animator writes the
  sampled weights into the entity's `MorphWeights` by target name, in the order of the Animators, adding the component the first
  time a playing clip has weight tracks. A cross-fade blends a target both clips drive; a target only one of them drives fades from
  or to 0. **The rule for a target nobody drives:** while a playing clip drives a target, the Animator writes it every step. A target
  that no clip has ever driven keeps the value the game set (it is not reset to 0 every frame), so a script can hold `blink` by hand
  while a clip animates `smile`. When the last clip that drove a target stops driving it (a cross-fade ended, another clip started
  without a fade, `animator.stop()`), the Animator writes 0, its rest value, once, and from the next step the game's value stays again.
  A clip that does not loop (`loop: false`) holds its last key at its end: the Animator stops, the weights stay at that key, and
  nothing is written or released afterwards, because the Animator writes only on a step that builds a pose (play, seek, a clip or
  state change, the end of a fade, `animator.stop()`). Stop it with `animator.stop()` to release its targets to 0. If the game
  removed the entity's `MorphWeights`, a release adds nothing back; only a clip that drives weights adds the component again.
  All meshes of the model share the entity's one `MorphWeights`: the same target name on two meshes is one weight. A non-finite
  weight is written as 0. The Animator's layers and masks are for 2D clips,
  so 3D clips have none. Importing a glTF animation as a 3D clip (`anim3d.clean` with a glTF animation name) converts its weight channels into
  `weights` tracks (CUBICSPLINE keeps the key values, linear); `anim3d.retarget` and the cleaning keep the `weights` tracks as they are.
- **`contacts`** say when a bone rests on the ground (`from`/`to` in seconds; `from > to` wraps through the end of a looping clip).
  `groundSpeed` is the speed in model units per second at which the ground moves under the feet in stance. The generators write
  both; retargeting uses them to keep feet planted; `anim3d.info` and the preview show them. A hand-made clip may leave them out.
- **`rig`/`template`** record what the clip was made for (informational; `anim3d.retarget` reads them). `generated` records the
  generator and its parameters.
- Errors name the file and a JSON pointer like the 2D clips: a track on a bone the rig lacks gets "did you mean", a key out of
  order or after `duration` says how to fix it. Numbers are written with 7 digits so the files stay stable and readable.

### Playing them

Put the clips in the `Animator.clips` of the entity that has the skinned model (its `MeshRenderer.mesh` or `Animator.model` is the
`.rig.glb`):

```json
{ "components": {
    "MeshRenderer": { "mesh": "assets/models/hero.rig.glb" },
    "Animator": { "clips": { "walk": "anim/hero_walk.anim.json", "idle": "anim/hero_idle.anim.json" }, "clip": "idle" } } }
```

An Animator whose model is a glTF treats `clips` as 3D clips (without a model they are the 2D clips above). The clips sit next to
the glTF's own animations: `clip`, `animator.play("walk", fade)` with cross-fades, `states` and `transitions`, `speed`, `loop` and
`events` work as they do for those (a state's own `loop` wins, else the file's `loop`; a clip name in `clips` wins over a glTF
animation of the same name). The clip's own events are sent when its time passes them, with `{clip, time}` plus the event's
`data`, to `world.on(name, fn)` and `entity.animator.on(name, fn)`. A bone the model lacks is skipped with one warning that
points at `anim3d.retarget`; a file that does not load, or is a 2D clip, is skipped with one warning and `play` of its name says
why. Nothing is baked into the `.glb`; assigning `clips` again rebuilds the bindings (the files are cached by path and
modification time). The pose is the same on every platform: sampling uses `+ - * /` and `fa::det` trigonometry only.

`factoria validate` checks the 3D clips (the file, the bones against the model of the Animator that names it) and an `IK3D` against the model's
bones. A 3D clip is made, edited and previewed with the commands below, and the editor's Animation panel edits it too: its dopesheet,
the rotation gizmo and the IK handles in a 3D viewport of the posed model are these commands (see [EDITOR.md](../EDITOR.md), "Animation panel", "3D bone clips").

### Root motion

A walk or a run clip moves its root bone forward. By default that movement stays inside the clip: the model walks away from its
entity, which stays where it was. Set `Animator.rootMotion` to let the clip move the entity instead (`planar` takes the horizontal
movement and the turn around the vertical axis, `full` also takes the vertical movement, `off` is the default):

```json
{ "Animator": { "clips": { "walk": "anim/hero_walk.anim.json" }, "clip": "walk", "rootMotion": "planar" },
  "CharacterController3D": {} }
```

- **Which bone.** `Animator.rootBone` names it; empty takes the rig's `root` role (the hips of every `rig.bake` rig), else a bone
  called `hips` or `pelvis`, else the first joint of the skin. A name the model lacks warns once (in the log, with "did you mean")
  and takes no root motion. The movement is the bone's position and heading in the model, so a bone below the hips gives the
  movement of the whole body above it.
- **What moves.** Every fixed step, right after the animators, the movement the root made in that step is given to the entity, in its
  own frame: forward of the clip is forward of the entity (its yaw), multiplied by the entity's scale. With a `CharacterController3D`
  it goes through `physics.moveCharacter` (walls stop it, steps and slopes work, `isGrounded` stays right; the controller's own `velocity` adds
  to it, so leave the horizontal part at 0); with a dynamic `RigidBody3D` it becomes the body's velocity for the next physics step
  (`planar` keeps the body's own vertical speed); otherwise it moves the `Transform` (through the parent's matrix). The turn adds to the
  `Transform`'s yaw in every case.
- **Requirements.** Root motion needs the Mesh3D feature: a build or server profile without it plays no skinned model and moves no
  character. The root bone's forward at rest must face +Z (every `rig.bake` rig does); the movement is read in the model's frame and
  turned by the entity's yaw, not by the bone's rest heading.
- **The pose.** The visible pose has the extracted part removed: with `planar` the root keeps its starting x, z and heading (its height and
  the sway of the hips stay), with `full` its starting position too. A looping clip does not jump when it wraps.
- **No jump.** Playing a clip, entering a state, a cross-fade (the two clips' movements blend with the fade's weight) and a seek (`time =`
  from a script) never throw the entity: the step after a seek moves nothing, and a stopped Animator (`playing: false`) moves nothing.
  `speed` and the time scale scale the movement like they scale the clip.
- **Reading it.** `Animator.rootDelta` (x, y, z, in model units, before the entity's scale) and `Animator.rootYawDelta` (degrees) are what
  the last step took; they are zero when it took nothing. They are runtime values (not saved); in a script they are
  `entity.animator.rootDelta` and `entity.animator.rootYawDelta`.
- **Checking a clip.** `anim3d.info` reports `rootMotion`: the bone, the distance it travels from the start to the end of the clip
  (`displacement`, meters) and the mean speed on the ground (`groundSpeed`, m/s). A clip generated by `anim3d.gen` stays in place and
  slides its feet at `groundSpeed`, so it moves nothing here: add a travel to the root's `translation` track (or use a clip made for it) for root motion.
  `anim3d.retarget` multiplies the root's translation by its `scale`, so the displacement of the retargeted clip is the original's times the
  leg-length ratio (or your `scale`), and a smaller character covers a shorter distance per cycle.
- The movement is computed from the clip's keys, not from the position of the model, so it is the same on every machine and in a replay,
  and a model that is not drawn (an Animator off screen) still moves.

### Many characters of one model

Skinned entities that show the same model (the same mesh file and LOD level, material, `materialParams`, `materialColors` and
`MeshRenderer.color`) are one batch: one draw call per part and pass (colour, shadows, depth prepass, G-buffer), each character in
its own pose, whatever its Animator, clip or time. The joints of every character go into one buffer that the GPU reads on every
backend, and the motion vectors read each character's previous pose. Use `MeshRenderer.tint` (an RGB multiplied into the base color; its alpha is ignored) to vary a crowd
without splitting its batch: the tint is a value of each character, not part of the batch.

What is not shared: an entity that blends morph targets, one with a baked lightmap, one drawn from a material's `buffers`, and models
whose skins have different joint counts. Each LOD level (and each cross-fade) is its own batch. Every character costs its joints each
frame, 3 texels (48 bytes) a joint per camera, in an image of 1024 x 1024 texels (fewer rows on a GPU with a smaller texture limit,
128 joints a skin at most): when the characters of a camera do not fit, the ones past the image are drawn in their bind pose and the
log warns once, each character whole, never half of its skins.

#### Baked clips for a crowd

A character that plays one clip does not need its pose built every step: `bake_clip` (`fa/scene/anim_bake.h`) samples the clip of a model once, 30
times a second (`kBakeDefaultFps`; a looping clip does not repeat its first pose at its end), into the same joint palettes the live characters
use, and the agents that play it index a frame. The result depends only on the model, the clip and the rate (no clock, no random), is cached by
(model, clip, rate, loop) and refuses what is too large before it allocates: more than 4096 frames, or more texels than
`QualityLimits.bakedAnimationTexels` (4 MB of texels on Low, 16 MB on Medium, 32 MB on High and 64 MB on Ultra and Custom, 16 bytes a texel).
The agents of a `Crowd` are drawn by the renderer from the list `collect_crowd_instances` makes of the crowd's runtime state (position, yaw, clip, phase, tint, tier),
in the tier the simulation gave each one:

- **Baked** (`CrowdInstance::tier` 1): drawn from those frames. The renderer groups the agents by crowd and clip and makes one instanced draw of each
  group, with the palette of the frame each agent shows and the one before it (the motion vectors follow the clip). A frame is uploaded once per
  camera however many agents show it, so a thousand agents on a 60-frame clip upload 60 palettes, not a thousand. The baked frames stay in
  memory between frames and are freed after 8 frames in which no agent used them.
- **Full** (tier 0): skinned live, by the clip's own keys at the agent's time (no 30 samples a second step), in the same instanced draw as the
  baked ones. A pose is built once for every agent that stands at the same time of the same clip. At most 256 Full agents in view of a camera are
  built each frame (the nearest ones); an agent past that, or outside the view, is drawn baked. A model with no skeleton clip to play (a `Crowd.clips`
  entry that is a `.anim.json` file is played live too) is drawn baked.
- **Impostor** (tier 2): a card of the animated impostor atlas `Crowd.impostor` (`model.bake_impostor` with a `clip`), showing the frame
  `floor(phase * frames)` of the atlas (a card never blends two frames, so the agents of a crowd do not shimmer). The atlas holds one clip: every
  far agent shows that clip's frames, whichever clip it plays near. With no `Crowd.impostor`, or one that cannot be read (the log says why, once), the
  far agents are drawn baked.
- **Culled** (tier 3) never reaches the renderer.

The `MeshRenderer` of the `Crowd` entity says how the agents look (mesh, material, `color`, flags): put the same model in `MeshRenderer.mesh` as in
`Crowd.model`; the entity itself is not drawn, nor are its shadows. A `Crowd` without a `MeshRenderer`, one whose model cannot be read or has no skin,
or whose `Crowd.clips` name a clip the model does not have, draws no agents and the log says why once (with the clips the model has); the agents
count as dropped. The `MeshRenderer.tint` of the Crowd entity is multiplied by each agent's `tint` for the Full and Baked agents. A card of the far tier shows the atlas's own colours: the impostor shader reads no tint, so neither tint reaches it.

Two caps keep a frame bounded: `QualityLimits.maxCrowdAgents` is the most agents a camera frame draws, the nearest to the camera stay and the
rest are `crowdDropped` (the same agents every frame for the same positions), and `QualityLimits.bakedAnimationTexels` is the total of texels of the
baked clips of all the crowds, checked before a clip is baked (one that would pass it is refused, and its `Crowd` draws no agents). `renderStats` counts `crowdFull`, `crowdBaked`, `crowdImpostors` and `crowdDropped` (agents of the main camera before frustum
culling) and `crowdDrawCalls` (draw calls of the batches whose first agent is a crowd's; a batch that mixes crowd and other characters counts
whole or not at all). Card agents are also in `impostors`, the others in `meshes`.

A drawn agent is not an entity: it has no `Animator`, it is not traced by hardware ray tracing (the RT scene leaves every Crowd agent out and warns
once; `RtSceneStats::skippedBaked` counts them), and its motion vectors follow its animation and, when the simulation fills the runtime lists `prevPosition` and
`prevFacing` (the position and facing of the step before), its movement as well; without them an agent's motion vector holds only its animation.
The cards of the far tier have no motion vectors. `crowd.budget` says what a
scene's crowds cost on each preset (agents per tier, baked texels, draw calls and palette texels a frame) and what to change.

#### Animators far from the camera

`Animator.rateByDistance` (default off, so nothing changes) lets an Animator rebuild its pose less often when the camera cannot tell: up to
`QualityLimits.animationFullRateDistance` metres from the camera every step, up to `animationBakedDistance` every 2nd step, beyond it every 4th
(Low 12 / 30 m, Medium 25 / 60 m, High 45 / 100 m; Ultra and Custom 100000 m, which is never), and never while the character is outside the view
cone of the first rendering camera (3 m margin; the first pose is always built). Time, events, the state machine and cross-fades run every
step whatever the rate, so a script sees the same clock, `trigger`s and state with and without the saving; only the palettes (the picture)
are built less often. Only a perspective camera measures a distance: with an orthographic one every Animator keeps the full rate. The rate is
presentation state: a replay hash does not include it.

### Commands for 3D clips

| Command | What it does |
|---|---|
| `anim3d.generators {}` | The catalog of generators with every parameter's doc, default and range. |
| `anim3d.generate {rig, kind, params?, out?, overwrite?}` | Makes a clip for a rig (`.rig.glb` or `.rig.json`): `kind` is `walk`, `run`, `trot`, `gallop`, `idle`, `swing`, `hit`, `jump`, `attack`, `crouch`, `death`, `fall`, `wave`, `climb`, `sit`, `turn` or `push` (17 kinds in all, `anim3d.generators` lists them); `out` defaults to `anim/<rig>_<kind>.anim.json`. Returns the contacts and the Animator snippet. |
| `anim3d.create {path, duration, loop?, rotation?, rig?, doc?, overwrite?}` | An empty clip, to fill with `anim3d.set_keys`. |
| `anim3d.set_keys {path, bone, channel?, keys, duration?, rig?}` | Adds or replaces keys (within 1e-4 s of an existing key replaces it) of one bone's channel; with `rig` the bone must exist. The whole clip is checked before it is written, so a refused edit leaves the file untouched. |
| `anim3d.remove_track {path, bone, channel?}` | Removes the track of that channel, or every track of the bone without `channel`. |
| `anim3d.info {path?, rig?}` | The clip's bones, channels, keys, events and contacts, or (no path) every 3D clip of the project; with `rig` it also lists the bones the rig lacks (`rigCheck`). |
| `anim3d.retarget {path, to, from?, out?, plantFeet?, scale?, fps?, overwrite?}` | See "Retargeting". |
| `anim3d.clean {path, clip?, rig?, out?, jitter?, lockFeet?, rootOverFeet?, detectContacts?, errorBudget?, overwrite?...}` | See "Cleaning an imported clip". |
| `anim3d.preview {path, rig, frames?, cell?, yaw?, yaws?, pitch?, springs?, out?, overwrite?}` | See "Previewing a clip". |
| `anim3d.move_keys {path, keys, dt, extendDuration?}` | Moves keys by `dt` seconds. `keys` is `[{bone, channel?, t}]` (channel `rotation`, `translation` or `scale`). Refused when a key would land before 0, on another key, or past the end without `extendDuration`. |
| `anim3d.remove_keys {path, keys}` | Removes those keys (a track left with no key is removed too). |
| `anim3d.set_interp {path, keys, interp}` | Sets how the segment after each key is interpolated: `linear`, `step`, `bezier` or an easing name of `tween()`. |
| `anim3d.set_clip {path, duration?, loop?, groundSpeed?, doc?}` | Changes the clip's own fields (the file is parsed again before it is written, so a clip the format refuses is not saved). |
| `anim3d.add_event {path, t, name?, data?, feel?, extendDuration?}` / `anim3d.set_event {path, event, t?, name?, data?, feel?, extendDuration?}` / `anim3d.remove_event {path, event}` | Clip events (`event` is the index in the clip's list, in time order). |
| `anim3d.mirror_pose {path, rig, time?, from?, to?, interp?}` | Keys the pose at `time` mirrored left/right at `to` (default the same time): `from` is `swap` (the default: both sides trade places), `left` (the left pose is copied onto the right) or `right` (the other way). Bones are paired by their `_l` / `_r` names; bones on the mid plane are mirrored in place. |
| `anim3d.pose {path, rig?, pose, at, side?, amount?}` / `anim3d.poses {rig}` | Keys a named pose at `at` (see "Named poses"); `anim3d.poses` lists the poses and which of them the rig can be given. |
| `ik3d.key {path, rig, time?, solver, interp?, groundHeight?}` | Runs one IK solver (a `two_bone` with a pole, or a `look_at`, the objects of `ik3d.solve`) on the clip's pose at `time` and keys the bones it moved. |
| `anim3d.restore {path, clip, provenance?}` | Writes `clip` (the whole document; a `.motiondb.json` path puts back a motion database) back, or deletes the file and its `assets.json` record when `clip` is null. `provenance` (what every `undo` carries) is the record to put back exactly, with its recipe (it needs `origin` and `date`; null removes it; ignored with a null `clip`). Every writing `anim3d.*` command returns the call that undoes it as `undo`; the editor keeps that on its undo stack. |
| `anim3d.motion_db {clips, rig, out?, mirror?, tags?, fps?, overwrite?}` / `anim3d.motion_db_info {path?}` | Builds the motion database of a set of clips and lists its holes with the `anim3d.generate` call that fills each; the info command lists the databases, or one's clips and whether any changed since. See "Motion database". |
| `ik3d.check {rig, solvers}` | Checks `IK3D.solvers` against a rig: every problem with its JSON pointer, what is wrong and how to fix it. |
| `ik3d.solve {rig, solver, clip?, time?, groundHeight?}` | Runs one solver offline on the rig's rest pose or a clip's pose at `time` and tells where the bones end up. |

## 3D IK

The `IK3D` component goes on the entity that has the `Animator` of a skinned model. After the Animator has posed the bones in
the fixed step (`update_animators`), the engine runs `update_ik3d` ("After the Animator, before drawing" in `engine.cpp`), copies the animated
pose, applies the `solvers` in order and draws the result. The animated pose is not modified: with `enabled: false`, `weight: 0` or no
solvers the model is drawn as the clip posed it. `weight` multiplies every solver's own `weight`.

```json
"IK3D": { "solvers": [
  { "type": "lookAt", "bone": "head", "target": "player", "yawLimit": 70, "pitchLimit": 40 },
  { "type": "twoBone", "limb": "arm", "side": "r", "target": "lever_handle", "pole": [0.5, 1.2, -0.5] },
  { "type": "foot", "side": "l" }, { "type": "foot", "side": "r" } ] }
```

A target (`target`, `pole`) is an entity id or name, a world position `[x, y, z]`, or `{"entity": "player", "offset": [x, y, z]}`.
Every solver also has `name`, `weight` (0..1) and `enabled`. A solver with a problem (a bone the model lacks, a wrong key) is
skipped and logged once; its entry in `IK3D.status` says `problem: true`, and `ik3d.check` lists every problem with its pointer.

| Solver | Keys | What it does |
|---|---|---|
| `twoBone` | `limb` (`arm`\|`leg`) + `side` (`l`\|`r`), or `root`, `mid`, `end` bone names; `target`; `pole`? | Turns the two bones so the head of `end` (a hand or an ankle) reaches the target. The middle joint bends towards `pole` (the plane of root, target and pole); without a pole it keeps the side it bends to. Out of reach the limb stretches straight towards the target (`reached: false` in the status, `error` is the distance left). `arm` is `arm_upper`, `arm_lower`, `hand` (the front leg of a quadruped too), `leg` is `thigh`, `shin`, `foot`. |
| `lookAt` | `bone`; `target`; `forward` (`"+z"` default, an axis name or `[x, y, z]`); `yawLimit` (70); `pitchLimit` (45); `turnSpeed` (360 degrees per second, 0 = snap) | Turns the bone so its `forward` axis points at the target, within the limits measured from where the animation aims it. The status has `clamped` (the target is beyond the limits: the bone aims as far as they allow), `yaw` (positive turns +Z towards +X, character-left) and `pitch`. With no target the bone eases back to the animated aim. |
| `foot` | `side` or `thigh`, `shin`, `foot`; `footHeight`; `alignToGround` (true); `maxFootAngle` (30) | Foot placement: casts a ray down from each foot, puts the ankle on the ground (the foot's rest height above the model's origin, or `footHeight`) and tilts the foot to the ground's normal up to `maxFootAngle`. The ankle only follows the ground while the animated foot is near it (a foot in the air in a swing keeps its path). |

Foot placement is shared by all `foot` solvers (it runs at the first one): the **pelvis** bone (`IK3D.pelvis`, `root` by default)
moves down to the lowest ground under the feet (at most `maxPelvisDrop`, or up `maxPelvisRise`) so the legs can reach it, and
`pelvisSmooth` seconds smooth the changes so steps do not jerk. The ray starts `rayUp` world units above the animated foot and reaches
`rayDown` below it, hits the layers of `groundMask`, and ignores the entity's own colliders. It needs a physics world with colliders;
without a hit (no ground under the foot) the foot keeps the animated pose. Only the geometry the physics world has can be hit.

`IK3D.status` is an array, one object per solver `{name, type, active, ...}` with the results above (`reached`/`error`,
`clamped`/`yaw`/`pitch`, `contact`/`lift` for feet), readable from scripts: `e.get("IK3D").status`. Scripts change a target by
assigning `solvers` (or the solver's `target`) and read or set any other field the same way, the way they do any component.

```js
const ik = this.entity.get("IK3D");
ik.solvers = [{ type: "lookAt", bone: "head", target: "player" }];   // look at the player
this.after(2, () => { ik.weight = 0; });                              // two seconds later, stop
```

## Morph targets

A glTF model can carry morph targets (blend shapes): whole-mesh shapes such as a smile, a blink or a muscle bulge, blended over the
base shape. The `MorphWeights` component holds their weights: `names` lists the targets the weights belong to (empty: the
model's own order of targets; the engine never fills it, so a script reads the same with and without a renderer) and `weights` gives
each one a value, 0 the base shape and 1 the full target (negative and larger values extrapolate). A clip with weight tracks adds the
names it drives. Without the component the model shows its own default weights.

A `LipSync` on the same entity writes the mouth targets from a voice (`viseme_aa`, `jawOpen`...); see [Faces](ANIMATION_FACES.md).
A `Face` on the same entity adds the blink, the brows, the mood and the look on top of the weights a clip or a LipSync left (`blinkLeft`, `browDownLeft`, `lookLeft`, `smile`...) and, when the skeleton has `eye_l` and `eye_r` bones, turns those instead of the look targets; see [Faces](ANIMATION_FACES.md#the-face-component).

A model made in the engine can carry targets too: `mesh_to_glb` and `rig_to_glb` (with a `MeshMorphs`) write them as glTF `targets`
(POSITION, and NORMAL and TANGENT where a target has them), `mesh.weights` for the default weights (0) and `mesh.extras.targetNames`
for the names; a target that moves fewer than a third of the vertices is a sparse accessor. At most 64 targets are written, as many as the
renderer keeps.
In a model document the targets come from its `morphs` section (`model.morph.add`, docs/MODELING.md, "Morph targets").

```js
const face = this.entity.morphWeights;
face.names = ["smile", "blink"];   // the targets of the model, by name
face.weights = [0.8, 0];           // assign the whole array: weights is a copy
```

The GPU blends the targets in the vertex stage, with or without a skin (the shape is blended before the joints move it), on every
backend. Per mesh it blends the targets with the largest weights, at most the preset's `maxActiveMorphTargets` (4, 8 and 16 on Low,
Medium and High; 64, all of them, on Ultra). A weight that is not a number counts as 0. An entity whose weights are all 0 costs what
a plain mesh costs; one that blends is drawn on its own: it never shares a draw with another entity (see "Many characters of one model" above for what does).

Every pass draws the blended shape: the main pass and subsurface scattering, the shadows it casts, the depth prepass, the thin
G-buffer, the debug views, the parts whose glTF material has `alphaMode` `MASK` (cut-outs such as eyelashes), and the parts drawn with a
custom material (`MeshRenderer.material`, a tooling material; `vertex()` sees the blended shape) or placed by mesh buffers. The motion vectors
(temporal antialiasing, motion blur, the upscalers) follow a weight change, from the weights of the frame before to the current
ones, a weight going back to 0 included. Hardware ray tracing (reflections, shadows and GI from the ray-traced scene) traces the
blended shape too. What keeps the base shape:

- A part drawn with a custom material of mode `"full"` (its own vertex stage has no morph variant). The log says so once per run,
  naming the mesh and the material.
- `model.bake_impostor` bakes the base shape (not the model's default weights), so the card drawn past `impostorDistance` shows it. With `clip` (a clip of the model or a `*.anim.json`) and `frames` it bakes the clip's moments instead, and the card
  plays them (docs/BIG_WORLDS_LOD.md, "Animated impostors").

A lightmapped mesh that blends is lit like a dynamic one while some weight is not 0: its baked light would not follow the new shape.

## Spring bones

`SpringBones` makes the chains of a skinned model swing after the body without a clip: hair, a tail, a cape, a skirt, ears, a scarf.
It goes on the entity that has the `Animator`. The model marks its chains itself: the bones that `rig.add_chain` makes, and the bones
of the whole-model `tail` and `chain` templates of `rig.create`, carry the chain's name in the glTF node extras (`"chain"`). With
`chains` empty every chain the model marks springs; a model that marks none gives a warning (and `validate` an error) that says how
to add one.

```json
"SpringBones": { "stiffness": 0.5, "damping": 0.2,
  "chains": [ { "root": "hair", "stiffness": 0.3, "gravity": [0, -9.8, 0], "radius": 0.02 }, { "root": "tail" } ],
  "colliders": [ { "bone": "head", "offset": [0, 0.05, 0], "radius": 0.11 } ] }
```

| Field | What it does |
|---|---|
| `enabled` | `false` draws the animated pose untouched (the very next step). |
| `stiffness`, `damping` | 0 to 1, the defaults of every chain. Stiffness: how hard a chain returns to the pose the clip gives it (0 hangs loose, 1 follows the clip exactly). Damping: the share of its speed a bone loses in 1/60 s (0 swings for a long time, 1 stops). |
| `gravity` | World acceleration, units per second squared; (0, 0, 0) = chains that do not sag. |
| `sceneWind` | 0..10 (default 1): how much the scene's wind (`SceneSettings.wind`, docs/OUTDOORS.md "Wind") pushes the chains, as an acceleration of 0.6 per m/s (gusts included) added to `gravity`. 0 ignores it. A chain in the wind does not go to sleep, so `status.active` stays true while it blows. |
| `chains` | `[{root, stiffness?, damping?, gravity?, radius?}]`. `root` is a chain name (all its strands spring: `rig.add_chain` with `count` makes one strand per copy) or the name of a bone: the path from that bone down, while each bone has exactly one child, springs. An entry leaves out what it does not set. A chain not listed does not spring when the array has entries. `radius` (model units) keeps the bones' tails that far from a collider. |
| `colliders` | `[{bone, offset, radius}]`: a sphere fixed to `bone`, centred `offset` from the bone's head in its own frame, in model units. The chains stay out of it. |
| `status` | Runtime, one object per chain `{name, bones, active}`; `active` is false while the chain hangs still and nothing moves. |

**What the step does.** Every fixed step, after `update_ik3d` (the order in `engine.cpp` is clips, IK3D, spring bones, drawing), each
strand starts from the pose the animation and IK3D solved (the Animator keeps it as `rt.solvedPose`, so the springs never change what
the clip or IK made) and is simulated as a string of particles, one per bone tail, in world space:

1. the particle keeps its speed minus `damping`, falls with `gravity`, and is pulled back to where the animated pose puts it (the
   `stiffness` spring; at 1 it is placed there);
2. every bone's length is kept, from the root of the chain down, and the particles are pushed out of the colliders (twice, ending
   with the colliders);
3. each bone is turned the shortest way from where the animated pose points it to where its tail went, so the twist the animation
   gave it stays; the palettes are written from the result.

The chain lags behind the entity because the particles keep their place in the world while the entity moves; when the entity jumps
further than ten chain lengths in one step (a teleport) the chain is put back on the animated pose instead of whipping. The
parameters are per second, so a different fixed step gives the same hang. The palettes are rewritten every step also while the clip
is still; a chain that hangs still while nothing moves and nobody else rewrites the palettes (a clip playing, IK3D) goes to sleep
and costs only a look at the entity's matrix. The same inputs give the same bits (fixed step, no random numbers).

**Picking values.** Start from the defaults. A hair strand that should bounce: `stiffness` 0.2 to 0.35, `damping` 0.1 to 0.2. A heavy
tail or cape that hangs and follows slowly: `stiffness` 0.1, `damping` 0.3. A stiff antenna: `stiffness` 0.7 and more. Put a collider
on the head and the shoulders (`radius` about the size of the part) so hair and capes do not go through them, and give the chain a
`radius` of its own thickness. Models are in their own units: a collider's `radius` and `offset` are model units, the sphere is scaled
with the entity.
A collider pushes the particles, the tails of the bones, not the whole bone: a long segment can pass through a small sphere
between two particles. Give a collider a `radius` bigger than half the longest bone it guards, or split the chain into shorter
bones (`segments` of `rig.add_chain`).

**Cost.** A strand costs a few multiplications per bone and collider per step, plus rebuilding the skeleton's frames and palettes
(proportional to the number of bones of the model, like an animator that plays a clip); writing the palettes allocates a list of
matrices each step. An entity whose chains are asleep costs a look at its matrix and a comparison of the `chains` and `colliders`
settings with the ones the layout was made for. Changing a number of the component while it runs (a slider in the editor) keeps the
swinging chains. Deactivating the entity gives the animated pose back; removing the component does not: the model keeps the last
swung pose until its Animator writes the palettes again (a clip that plays does it every step; to get the pose back at once set
`enabled` to false before you remove it). Limits: a branch of the chain (a bone with two children
that are both of the chain) starts a strand of its own, which follows the animated pose of its parent bone, not the swinging one. Give every strand of a cape or skirt its own root bone on the body.

## Motion database

`anim3d.motion_db {clips, rig, out?, mirror?, tags?, fps?, overwrite?}` turns a set of 3D clips into the table motion matching searches:
`anim/<rig name>.motiondb.json` (format `factoria.motiondb/1`, schemas/motiondb.schema.json), one row for every frame of every clip
at `fps` rows per second (30, the rate the format is made for). Each row is the 27 numbers of "Motion matching" in the character's root
space (origin at the root bone's ground position, +Z along its facing, +Y up):

- the root's place at 0.2, 0.4 and 0.6 s seen from where it is now: x and z in metres, then the sine and cosine of the change of facing
  (positive turns to the character's left, as in `anim3d.generate`'s `turn`);
- the left then the right foot (the rig's `foot` roles, or `footL` / `footR` of the build): position x y z, and velocity x y z over the
  ground, so a planted foot is 0 and a swinging one moves with the body;
- the hip velocity over the ground, which for a walk is the walk's speed.

Where the root travels: a clip whose root bone moves (an imported or retargeted clip with a root translation) keeps its own motion. A
clip that stays in place but names a `groundSpeed` (every clip `anim3d.generate` makes: walk, run, trot, gallop...) travels straight
along its starting heading at that speed, as a game plays it, so a generated walk has a trajectory and a speed. A clip that does neither
(an idle) stands still. A looping clip repeats its path and its facing turns at the steady rate of its cycle (the sway of a walking
hip stays in the pose and does not turn the trajectory); a clip that does not loop stops at its end. A clip that lasts under 0.05 s or
over an hour, or names a bone the rig does not have, is refused with the clip's path and the bone; so is a set that would make more than
1 000 000 rows, before any row is made (`mirror: false` halves the rows).

`mirror` (default true) adds every frame mirrored left to right after the clip's own frames, flagged `mirrored`: x goes to -x, the two feet
change places. It assumes a symmetric rig, as `rig.bake` makes; a rig that is not symmetric gets mirrored rows that are not exactly its
own mirror image. Every row carries tags: the clip's `generated.kind` (walk, run...), its file name, `loop` or `once`, then `tags`.

`scale` in the file is the standard deviation of each of the 27 dimensions over all rows (at least 0.0001): the matcher divides every
dimension by it before it weighs the distance, so metres, speeds and angles count alike. Numbers are rounded (0.1 mm and 1e-4 of a
unit, `scale` to 6 decimals) and the same clips give the same bytes. Each clip's content hash is recorded: `anim3d.motion_db_info {path?}`
says per clip whether it is `current`, `changed`, `missing` or `unreadable`, and `project.validate` warns "Stale motion database" for any
that is not (and reports a file that does not read as an error with the JSON pointer). The result of the command carries `undo` (a call of
`anim3d.restore` with the database's path, which puts the previous file back or deletes the one the call made; a previous file over 4 MB is
not carried and the result says so). The recipe is recorded, so `assets.regenerate` builds the file again after its clips or rig change.

**Holes.** The result lists `holes`: the cells of the standard grid the database has no (or fewer than 3) rows for. The grid is speed
0, 1.4, 3 and 5 m/s by facing change per second 0, +-45, +-90 and +-180 deg/s, restricted to what the generators can make: standing still
(`idle`), straight walking and running at each speed (`walk` for 1.4, `run` for 3 and 5, with a stride length that gives that speed) and
turning in place at each angle (`turn`); moving and turning at once is not asked for. A row belongs to the speed and turn nearest to its
hip speed and to its facing change over 0.6 s. Each hole of these carries `generate`, the arguments of the `anim3d.generate` call that
makes a clip for it, ready to send. Holes `start` (standing, then moving off) and `stop` (moving, then standing) have no generator: their
`note` says to import a clip that does it (`anim3d.clean` turns a glTF animation into a clip) or to key one with a root translation.
Add the new clips to `clips` and call `anim3d.motion_db` again with `overwrite: true`.

Example: `{"clips":["anim/hero_walk.anim.json","anim/hero_run.anim.json"],"rig":"assets/models/hero.rig.glb","tags":["locomotion"]}`.

## Motion matching

A `MotionMatcher` component on the entity of a skinned `Animator` chooses, every `searchInterval` seconds, the frame of a motion
database (`database`, a `*.motiondb.json` made by `anim3d.motion_db`) whose pose and future path fit `desiredVelocity` and
`desiredFacing` best, plays on from there and blends every jump over `blendTime`. The matcher poses the Animator's bones itself: the
Animator's own `clip` does not play while a `MotionMatcher` has a database.

**The database row** is 27 numbers in the character's root space (+Z ahead, +Y up): the root's position and facing at 0.2, 0.4 and 0.6 s
(12), both feet's position and velocity (12) and the hip velocity (3). Each dimension is divided by its entry of the database's `scale`
(its spread) before it is compared, so metres, metres per second and sin/cos count alike.

**The cost** of a row is the sum of three parts, each the mean of its squared normalised differences to the query times its weight:
`weights.trajectory`, `weights.feet`, `weights.hips` (1 each when the key is missing, 0 to 1,000,000; a key that is not one of the three,
or a value that is not a number, is said once in the log and counts 1; a weight that is 0 turns its part off). The search is brute force
with an early out: of equal costs the lowest index wins, and the same inputs always give the same row. A query number that is not finite counts 0.

**The query** is what the character wants (a straight path at `desiredVelocity`, the facing turning to `desiredFacing` over 0.6 s, both
seen from the entity's heading) plus the feet of the frame that is playing, so the next frame continues them, and the hips moving at the wanted
velocity (their vertical speed is the playing frame's). Before the first frame there are no feet to continue. `followController` on reads the wanted velocity every step from the
`CharacterController3D` of the entity, else from its dynamic `RigidBody3D`, else from how far the entity moved, writes it back to
`desiredVelocity` (y is 0) and sets `desiredFacing` to the direction of travel when the entity moves faster than 0.1 m/s (else it keeps
the entity's own heading); with it off a script writes the two fields.

**When it searches**: at the first step, every `searchInterval` (0.016 to 1 s), at once when the playing frame's future path is far from
the wanted one (a stick pushed the other way), and when a clip that does not loop has ended. The playing row has to be beaten by 5% to
lose, the rows within three frames of it in its own clip are not candidates, a clip that does not loop is only entered where
`searchInterval` seconds are left, and the mirrored rows are candidates only when `mirror` is on (a mirrored row plays the pose with the
left and right bones, names ending in `_l` / `_r`, swapped, so a left turn serves for a right one).

**The blend** is inertial, never a cross-fade: at a jump the matcher keeps, per bone, the difference between the pose that was showing
and the new frame's pose (a position offset and a rotation offset) and fades it out over `blendTime` along a quintic curve, so the pose
does not jump and the new clip plays at its own speed. The offsets carry no speed of their own. `blendTime` 0 jumps at once.

**Movement**: the root bone of every frame stays where its clip starts (and keeps its heading and height unless the mode is `full`), and
the root's travel and turn of each step go to the entity through `Animator.rootMotion` exactly as for an Animator with a clip:
`planar` moves along the ground and turns the entity, `full` moves up and down too, `off` moves nothing (a character controller or a script
does). A looping clip travels at the steady speed of its cycle; a clip that stays in place but names a `groundSpeed` (the generated gaits)
moves the entity at that speed. For a `CharacterController3D` that follows its own velocity, set `rootMotion` to `off`.

The matcher keeps its row, clip time, costs and counts in runtime fields that are not saved. `footLock` is not applied yet.

A database that is missing or damaged, a clip it names that does not load (build the database again) or a row that names a clip it
does not have is said once in the log, with the file and JSON pointer; the matcher tries again at the next search.

## Generators

`anim3d.generate {rig, kind, params}` makes a clip from the rig's proportions and a few numbers instead of keys typed by hand.
The result is an ordinary 3D clip that `anim3d.set_keys` can then change key by key. Every parameter is optional, unknown ones are an
error with "did you mean", and the clip's `generated` records the kind and every value used, so the same call writes the same bytes.
`anim3d.generators` lists them all with ranges and defaults.

| Kind | For | Makes |
|---|---|---|
| `walk` | humanoid, bird, quadruped | A walk cycle with planted feet; the lateral-sequence walk on four legs. |
| `run` | humanoid, bird, quadruped | A run with a flight phase (the gallop on four legs). |
| `trot`, `gallop` | quadruped | The diagonal-pair trot and the transverse gallop. |
| `idle` | humanoid, bird, quadruped | Breathing, a slow weight shift and a swaying tail; the feet do not move. |
| `swing` | any rig with those bones | A tail, tentacle, antenna or chain swinging (`bones`, `period`, `amplitude`, `lag`, `growth`...). |
| `hit` | humanoid, bird, quadruped | A hit reaction: the torso recoils from `fromAngle`, the head lags, everything settles; plays once and sends `event`. |
| `jump` | humanoid, bird, quadruped | A jump in place: crouch (`anticipation`, `crouch`), a push, an arc of `height` and a landing with the feet planted by IK. Events `takeoff` and `land`; contacts before the take-off and after the landing. Plays once. |
| `attack` | humanoid, bird, quadruped | `variant` `chop` (a humanoid arm rises and comes down, an overhead strike) or `lunge` (the body reaches forward and the head snaps down: a wolf's bite, a bird's peck; a humanoid thrusts an arm). `reach`, `speed`, `side`; the `event` (default `hit`) is at the strike frame. Feet planted all the way; plays once. |
| `crouch` | humanoid, bird, quadruped | Down and hold with the feet planted (`depth`, `lean`, a slow `breath`): a loop of the held pose, or with `lowering` above 0 a descent that plays once and holds. |
| `death` | humanoid, bird, quadruped | The knees buckle and the body tips over (`direction`: forward, backward, left or right; a quadruped and a bird fall on their side) and ends lying `lieHeight` above the ground plane (y = 0); a bird folds its wings. Plays once; the `event` (default `impact`) is when the body reaches the ground. |
| `fall` | humanoid, bird, quadruped | An airborne loop: the limbs flail softly (`flail`), the arms go up (`armRaise`, humanoid), the wings open (bird). |
| `wave` | humanoid, bird | One arm raises (`raise`) and the hand sways out and in `waves` times (`amplitude`, `side` l or r); a bird flaps one wing. With `loop` true the clip is the waving alone and loops; otherwise it raises, waves and lowers once. Feet planted. |
| `climb` | humanoid | A ladder or wall climb loop, in place: hands and feet alternate on rungs `rung` apart (IK), the left hand with the right foot. Each holds a rung for 60% of the `period` and slides down the body at `generated.climbSpeed`, the speed (model units per second) the game moves the entity up. Contacts for the four limbs. |
| `sit` | humanoid, bird, quadruped | Lowers onto a seat `height` high in `lowering` seconds and holds `hold` seconds, breathing. The feet stay where they are and the hips slide back over them (hips end 0.1 x leg above the seat); a humanoid puts its hands on its knees, a quadruped sits on its haunches, a bird folds its wings and settles. Event `seated` (`event`) when it reaches the seat; plays once. |
| `turn` | humanoid, bird, quadruped | An in-place turn by `angle` degrees (positive to the character's left, negative to the right, 5 or more) in `duration` seconds: the body yaws while each foot steps twice, half the angle each time, with contacts while they stand. `generated.yaw` is the angle turned, so the game can turn the entity by it when the clip ends. |
| `push` | humanoid, quadruped | Leans into a push (`lean`): a humanoid with the hands forward at chest height, a quadruped with its head down; the legs drive with a slow step (`stride`, `period`). A loop; `groundSpeed` is the speed the entity moves at. |

A gait is built from foot paths, not from joint angles: each foot stands still on the ground in stance (relative to the ground it
moves back at the walking speed), lifts, passes the body and lands one `strideLength` further; the pelvis follows a bounce curve
(`bounce`, `crouch`), lowered only as far as the legs need; a two-bone solver puts each ankle on its path. So the feet do not
slide: the clip's `contacts` say when each is planted and `groundSpeed` (= `strideLength` x `cadence`) is the speed a character must
move at for the feet to stand still on the floor. Stride, cadence and duty (the fraction of the cycle on the ground; below 0.5 both
feet leave the ground, a run) default to values proportional to the leg length of the rig, so a giant and a dwarf each get a fitting
stride. The arms swing against the legs (`armSwing`, `elbowBend`), the torso leans and twists (`lean`, `twist`), the hips sway
(`hipSway`) and the tail follows (`tailSwing`). A `footstep` event (`footstepEvent`, empty = none) is sent when a foot lands, with
`data.bone`. Errors say what the rig lacks (legs, spine, tail) and which template has it. `jump`, `attack`, `crouch`, `wave` and `sit` plant the feet with the same solver as a gait, so a foot named in `contacts` stays where it rests while the contact lasts; `death` writes no contacts, because the body tips over. `climb`, `turn` and `push` write contacts too: in `climb` and `push` a planted limb slides back in the clip at `generated.climbSpeed` (up the wall) or `groundSpeed` (along the ground), which is the speed the entity moves at, and in `turn` a foot stands still between its two steps while the body yaws. The kinds are made for the templates the table names; any other template gets an error that names the ones that can.

Example: `factoria call anim3d.generate '{"rig":"assets/models/hero.rig.glb","kind":"walk","params":{"strideLength":1.6}}'`
writes `anim/hero_walk.anim.json` (the default `out` is `anim/<rig file name without .rig.glb>_<kind>.anim.json`).

The clip gets a provenance record in `assets.json` with a recipe whose input is the rig, so `assets.regenerate {"stale": true}`
makes it again after the rig is fitted again. `anim3d.retarget` does the same (inputs: the source clip and both rigs). Editing
a clip by hand (`anim3d.set_keys`...) removes the recipe.

### Named poses

`anim3d.pose` keys a ready-made pose (`head_down`, `head_up`, `look_left`, `look_right`, `arm_up`, `arms_up`, `arm_forward`, `reach_forward`, `crouch`, `lean_forward`, `lean_back`, `jaw_open`, `tail_up`, `tail_down`, `wings_open`, `wings_folded`, `bite_ready`, `rest`) into a clip at the time `at`. A pose is built from the rig's own proportions (leg length, bone directions), so it reads right on any fitted rig; it keys only the bones it touches (rotations, and the root's translation for `crouch`, whose feet stay planted), and other bones and times are left alone. `side` (`l` default, or `r`) picks the arm of `arm_up` and `arm_forward`; `amount` (0 to 1) blends from the pose the clip already has at `at`, so `{"pose":"arms_up","at":1,"amount":0.5}` raises the arms half way; `rest` puts every bone the clip animates back to rest. The humanoid, quadruped and bird templates can do the head, lean and crouch poses; the arm poses need a humanoid, the wings a bird, `bite_ready` a quadruped, `tail_*` any rig with a tail and `jaw_open` any rig with a joint named `jaw`. `tail_up` and `tail_down` turn the tail about its own axis (the way its bones point, so a tail built along `+z` or `+x` rises and falls too). A rotation key lands next to the clip's nearest key of the same bone by whole turns (a key at 350 degrees beside one at -10 would spin the bone the long way round), a clip with quaternion rotation takes `amount` the same way, and the strength of the C++ `PoseOptions` goes up to 1.5 for the poses made of angles (head, lean, jaw, tail, crouch) while the arm and wing poses point a bone at a direction and are in full at 1. A pose the rig cannot do is refused with the poses it can (`anim3d.poses {rig}` lists them with the bones each keys, and for a pose it cannot make, `why` and a `hint`). The result carries `undo` like the other editing commands. Key two named poses at different times and the clip blends between them, or key a pose before a generated clip's hit to shape it (the quadruped's bite is `attack` with `variant` `lunge`; `bite_ready` is the pose before it).

## Retargeting

`anim3d.retarget {path, to, out, from?}` carries a clip from one rig to another: a walk made for one humanoid plays on another
humanoid with other proportions (or a bird, or the legs of a quadruped). `from` defaults to the rig the clip says it was made for.

- Bones are matched by their canonical **(role, index, side)** triple, not by name.
- A matched bone gets the source's track: rotations are copied (every rest pose is an identity rotation, so a rotation means the
  same on either rig), translations are scaled.
- A chain with a different number of bones (`spine_1..3` against `spine_1..2`, a longer tail) keeps its total bend: the source's
  rotations are composed and shared evenly; the keys of such a chain become linear keys at the union of the source key times
  (`resampled` lists the roles).
- A bone with no counterpart (a tail on a rig without one, toes) is `dropped` and listed; the target's bones the clip does not move
  rest.
- The root translation, the `groundSpeed` and the feet are scaled by the ratio of the leg lengths (hip to ankle), or by `scale`.
- **Planted feet.** If the clip has `contacts` and `plantFeet` is true (the default), the legs with a contact are solved again with
  the two-bone solver: each ankle follows the source ankle's path (its offset from the rest pose, scaled), so a foot that stands still on
  the ground in the source stands still in the result whatever the proportions. The legs are sampled at `fps` keys per second (30)
  for that. A leg that cannot reach is stretched straight and told in `notes`. Without contacts the rotations are simply copied.

The result has `scale`, `mapped`, `dropped`, `resampled`, `planted` and `notes`, and is written to `out` (required; `overwrite` replaces a file). Its
`rig` is the target rig; a retargeted clip keeps the source's `generated`.

## Cleaning an imported clip

A clip from a motion-capture export, a glTF animation or a hand-keyed pass has noise in its keys, feet that slide on the ground and
more keys than it needs. `anim3d.clean {path, clip?, rig?, out?, ...}` writes a cleaned `factoria.anim3d/1` clip and leaves the source
alone. `path` is a 3D `.anim.json`, or a skinned `.glb` with `clip` naming one of its glTF animations (a wrong name lists the
animations with a did-you-mean). The bones are matched to the rig by name: `rig` defaults to the clip's own `rig`, or to the `.glb`
itself. The animation of a `.glb` is always read from that file (its own skeleton and rest pose), even when `rig` is another baked
rig: its channels go onto the rig's bones by node name, rotations as `source rest^-1 * q` (the Animator applies them on the rig's
own rest), translations as `t - source rest` unscaled, and the rig's bones the animation lacks stay at rest. A glTF animation
becomes a clip of quaternion rotations from the rest pose; channels on nodes the rig has no bone for are listed in `skippedNodes`, and CUBICSPLINE channels keep their key values with linear interpolation (said in `notes`).

The steps run in this order, each only when asked for:

1. `jitter` (0 to 1) smooths every track; rotations are averaged as quaternions, so nothing flips.
2. `detectContacts` finds when each foot stands (its height near its lowest, its speed relative to the ground under `contactSpeed`
   for `minContactTime`) and writes the contacts into the clip (`mergeContacts` false replaces the clip's own). The ground is where
   the clip's own feet come lowest, so a walk on a platform or a stair, or with the root offset up, still finds its steps; a foot
   that stays more than a tenth of its leg (plus `contactHeight`) above the lowest foot of the clip is held up and gets none, and a
   clip whose feet never come within one leg length of the rig's standing height is flying or swimming and gets none at all (a note
   says so): for a clip recorded on ground higher than that (a tall stair, a ledge), lower its `root` track first, or
   cut the clip where the feet change level and clean each part.
3. `lockFeet` holds each planted foot where it landed with the two-bone solver, blended over `blendFrames`. A glTF animation has no
   contacts, so `lockFeet` needs `detectContacts` there.
4. `rootOverFeet` (needs `lockFeet`) pulls the root back over the planted feet: it leaves the root alone while it is within
   `supportMargin` model units (default 0.4, a large margin on a person about 1.8 tall) of the box the planted feet span, and only moves
   it when it is further, so at the default it corrects a large drift and not a small one. Lower `supportMargin` (0.05 to 0.1) to keep a
   root that wanders half a step over its feet.
5. Keys are removed while rotations stay within `errorBudget` degrees and translations and scales within `translationBudget` units.

A clip is refused before any work when its length and rig would need more than 192 MB (the dense tracks and the world pose of every
bone at every frame, 9000 frames at most): the error points at `/options/fps` and says to lower `fps` or cut the clip.

The result's `report` gives the keys before and after, the largest rotation error, the foot skate before and after (model units per
second a planted foot slides) and the contacts per foot. `$image` is a before/after sheet: the source in the top row and the cleaned
clip in the bottom row, at the same times and from the same side (`yaw`, `frames`, `cell`); `previewOut` keeps it as a PNG, otherwise it
is a temporary file. A rig whose model cannot be drawn gets `pictureSkipped` with the reason. The clip goes to `out` (default
`<stem>_clean.anim.json` beside the clip, or `anim/<glb name>_<clip>.anim.json` for a `.glb`; `overwrite` replaces it) with a recipe, so
`assets.regenerate` makes it again; the result's `undo` puts the file back. The same call writes the same bytes.

## Previewing a clip

`anim3d.preview {path, rig, frames?, cell?, yaw?, yaws?, pitch?, out?}` skins the model on the CPU at `frames` (2 to 12, default 8) evenly
spaced times of the clip and draws them with the software renderer of `model.preview` into one labelled picture (the time under each
cell, the bones in contact marked). No window or GPU is needed, the picture is the same on every machine, and the poses are the ones the
Animator plays (foot placement and look-at are not part of it: `ik3d.solve` shows a solver). The cells share one framing so the
walking distance is visible. `yaw` -90 shows a character that faces +Z from the side, facing right (the default is -70); `out` keeps a PNG
(`overwrite` replaces one). `yaws` is a list of 1 to 6 angles (degrees, 0 = front, 90 = the character's left; at most 48 poses in all) and makes a filmstrip: one row of cells per angle, the same times in
every row (give `yaws` or `yaw`, not both), so a gait is seen from the side, the front and the back at once; the Animation panel's
**Filmstrip** button calls it with `[-70, 0, 90]`. A bad rig, a clip that drives bones the rig lacks or a missing file is an error that says which.

`springs` (`true`, or an object with `stiffness`, `damping`, `gravity`, `chains`, `colliders` and `settle`, the `SpringBones` fields and
seconds of settling at the first pose, 0 to 10, default 0) draws the chains swung: one simulation runs the engine's own step at 1/60 s
from the first pose through the clip (at most 7200 steps in all, `settle` included) and each cell shows the swung pose of the step
nearest its time, so the result is the same on every machine. The sheet's header says "springs on", and the result's `springs` field
reports the chains, `settle` and `steps`. Settings the `SpringBones` check refuses are an error with the pointer under `/springs`.

## Exposure of a 3D clip

`anim.exposure {clip, rig?, entity?, from?, to?, step?, mode?, view?, limits?}` draws a 3D bone clip over time in one picture, without a
window (layers, `step` and the numbers: "Exposure: a still of a motion" in docs/animation/ANIMATION_2D.md). `clip` is a clip file (or a clip
of the entity's Animator); the rig is found as `anim.check` finds it. `view` is `side` (the character faces right, the default) or `front`.
The ground moves under the feet at the clip's `groundSpeed`, so a planted foot stays where it lands in the picture. The result's `feet`
lists every contact of the clip in the window as `{bone, from, to, slide, slideRatio, atT, skates}`: `slide` is the largest horizontal
distance the foot moves from where the contact began (the number `anim.check`'s `foot_skate` judges), `atT` the moment of it and `skates`
is true from 5% of the leg. A rig carries no joint limits, so for 3D the `limits` you pass are checked: `{"knee_l": {"x": [-5, 140]}}`
(degrees of the clip's euler rotation, `x`, `y` or `z`; not for quaternion clips) and the worst moment per bone and axis is returned with
`by` degrees past the range. `pops` finds a bone that jumps between two samples.

## Checking a 3D clip

`anim.check {path, rig?}` takes a 3D bone clip as well as a 2D one (`entity` and `clip` are for 2D clips: a 3D clip is never posed). Its findings
are `{kind, severity, clip, track?, part?, message, hint}`:

- `no_change`: a track (`<bone>.<channel>`) whose keys all hold one value.
- `loop_jump`: a looping clip whose last key differs from its first (rotations by more than half a degree, translations and scales by more
  than 2% of the track's range), so it snaps back every cycle.
- `unknown_part`: a track that drives a bone the rig lacks (needs the rig).
- `foot_skate`: a foot that slides while the clip's `contacts` say it is planted (the measure of `foot_skate` in fa/scene/anim3d_clean.h: the
  ground moves under the character at the clip's `groundSpeed`). One finding per contact, naming the foot and the time range. The severity
  is the largest slide of the foot over the contact relative to the length of its leg (foot to shin to thigh at rest): a `warning` from 5%,
  an `error` from 25%. The hint is the call that fixes it: `anim3d.clean {path, out, lockFeet: true}` writes a cleaned copy and leaves the
  original alone.

The rig is the first of these that loads: `rig`, the clip's own `rig`, the `Animator.model` of `entity`, the `MeshRenderer.mesh` of `entity`
when it is a model file, the model the Animator has loaded. A `.rig.json` stands for the file its `output.path` names, else for the `.rig.glb`
next to it (the suffix in any case). A `rig` that does not load is an error; the others are skipped. Without a rig only `no_change` and
`loop_jump` run, and `notes` always says "no rig found" with what was tried. `unknown_part` is reported once per bone. The `foot_skate` hint
carries `rig` whenever the rig measured is not the clip's own, and `overwrite` when the cleaned file already exists.
A contact on a bone the rig lacks cannot be measured: `notes` names
the bone and the contact is left out of `foot_skate`.
