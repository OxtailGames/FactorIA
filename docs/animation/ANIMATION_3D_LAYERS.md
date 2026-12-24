# Animation: layers and bone masks of skinned models

Part of [Animation](../ANIMATION.md). A layer plays clips of its own on some bones, over what the base of the Animator
plays: reloading while running, a torso that keeps aiming while the hips turn, a hit on top of anything. The base is the
`Animator`'s clip, state machine or blend, or the pose of a [MotionMatcher](ANIMATION_3D_MOTION.md). 2D clip Animators
have [layers of their own](ANIMATION_2D.md#layers); this page is about glTF models.

## A first layer

```json
"Animator": {
  "params": { "speed": 0 },
  "clips": { "reload": "anim/reload.anim.json", "aim": "anim/aim.anim.json" },
  "states": { "move": { "blend": { "type": "1d", "x": "speed",
      "points": [ { "clip": "Walk", "at": 1.4 }, { "clip": "Run", "at": 4 } ] } } },
  "layers": [
    { "name": "upper", "mask": { "bones": ["spine*"] }, "space": "model", "clip": "aim" },
    { "name": "hands", "mask": { "bones": ["role:arm_upper.L", "role:arm_upper.R"] } } ] }
```

```js
if (input.pressed("reload")) hero.animator.playLayer("hands", "reload", { once: true, fade: 0.15 });
hero.animator.setLayerWeight("upper", aiming ? 1 : 0, { fade: 0.2 });
hero.animator.on("reload_done", () => { ammo = 30; });   // an event of the clip; its data has layer: "hands"
```

`hands` declares no clip: it plays nothing until `playLayer`, and nothing again when the reload is over.

## The keys of a layer

`layers` is an array, on the `Animator` or in its [graph file](ANIMATION_GRAPH.md#the-graph-file). Layers apply in the
order of the array, each over what is below it.

| Key | Meaning |
|---|---|
| `name` | Used by `setLayerWeight` and `playLayer`, and in the `layer` field of its events. Default `layer<index>`. |
| `clip`, `blend`, or `states` + `transitions` | What it plays: one clip, a [blend](ANIMATION_GRAPH.md#blend-states), or a state machine of its own with substates and fades. `state` picks its first state. `states` wins over the other two, `blend` over `clip`. None of them: it waits for `playLayer`. |
| `mask` | The bones it drives (below), or the name of a mask. Absent: every node. |
| `weight` | 0 to 1 (default 1; a number outside is clamped and reported), or the name of a parameter (a number, clamped, or a boolean). |
| `mode` | `override` (default) or `additive` (below). |
| `space` | `local` (default) or `model` (below). |
| `speed` | Playback speed of the layer (default 1). |
| `loop` | Whether its clip loops; without it the clip file's `loop` applies. |
| `sync` | `"base"` or the name of another layer: it copies that one's place in its cycle (0 to 1), so its own speed is not used. A layer later in the list gives the place of the step before. A `once` clip runs on its own time. Over a MotionMatcher, `"base"` is the clip the matcher plays, and a jump of the matcher reaches the layer one step later. |
| `root` | `true`: its root motion replaces the base's, by its weight (needs `Animator.rootMotion`). Without it the base moves the entity. |

The machine of a layer reads the Animator's `params` and triggers (a trigger is seen by the base and by every layer in
the step it is set). Its clips are those of the Animator: the model's animations and the keys of `Animator.clips`. It has
its own state, time and events: events of its clips, `onEnter` and `anim.finished` carry `layer`.

A layer at weight 0 is not playing: it costs nothing, fires no events, and when its weight falls to 0 it goes back to
what it declares, to start from the first pose when the weight rises. `Animator.playing` and `Animator.speed` are the
base's and do not stop or slow the layers (`time.scale` and a paused game do); `animator.stop()` sends every layer back
to its beginning.

A layer in the Animator's `layers` replaces the graph file's layer of the same name whole; other inline layers go after
the file's.

## Masks

```json
"mask": { "bones": ["spine*", "role:arm_upper.L"], "without": ["role:head"], "weights": { "spine_1": 0.3 },
          "feather": 1, "children": true, "morphs": ["*"] }
```

| Key | Meaning |
|---|---|
| `bones` | Node names, names with `*`, or rig roles: `role:<role>`, with `.L` or `.R` for one side ([RIGGING.md](../RIGGING.md)). Absent: every node. |
| `without` | Entries taken out of `bones`. |
| `children` | `true` (default): an entry of `bones` or `without` takes what hangs from its bone too. |
| `feather` | The weight ramps over the first bones of each chain the mask starts: with 1 the first bone has 0.5; with 2 the first two have 1/3 and 2/3. |
| `weights` | The exact weight (0 to 1) of the bones it names, not of their children. A mask with `weights` only has those bones. |
| `morphs` | Morph targets (names, `*`) the layer drives. A layer with a mask and no `morphs` leaves every morph target alone; a layer with no mask drives those its clips have. |

A list is the same as `{"bones": [...]}`. A graph file may name masks in `masks` (`{"upper": {"bones": ["spine*"]}}`), and
a layer, in the file or inline, then writes `"mask": "upper"`. `validate` reports a name or a role that matches no bone
of the model, with a suggestion, and a mask that leaves every bone at 0.

## Override and additive, local and model space

- **override**: the bone goes from what is below to the layer's pose by `weight` x mask weight (rotations by the short
  arc). A channel the clip does not have keeps what is below.
- **additive**: a change is added on top, scaled by the weight: rotations are turned by it, translations, scales and
  morph weights get the difference. A clip marked [`additive`](#additive-clips) holds the change in its keys, which are
  applied as they are. Of an ordinary clip the change is what it differs from its own first frame; `validate` notes it.
- **space `local`**: each bone's rotation is mixed relative to its parent, so the layer turns with the body below.
- **space `model`**: rotations are mixed in the model's space, so a torso that aims keeps pointing where the clip says
  while the hips below it turn. The layer's picture is its clip over the rest pose: a masked bone the clip does not turn
  takes its rest rotation there. Translations and scales are mixed in local space.

## Additive clips

A 3D clip file with an `additive` key holds differences, not poses: a rotation key is turned on top of a reference pose,
a translation or morph weight key is added to it, and a scale key is a factor of the bone's rest scale whose distance
from 1 is added. The clip alone, over the rest pose, shows the differences and nothing else.

```json
"additive": { "reference": { "clip": "anim/hero_idle.anim.json", "time": 0 }, "source": "anim/hero_wave.anim.json" }
```

`reference` records the pose the differences were taken from: `"rest"`, `"first"` (the first frame of `source`, the
ordinary clip it was made from) or `{ "clip", "time" }`. The game does not read it: an additive layer adds the keys over
whatever is below. Play such a clip on a layer with `"mode": "additive"`. As the base or on an override layer it shows
only its differences over the rest pose, which `validate` warns about.

```sh
factoria call anim3d.make_additive '{"clip": "anim/hero_wave.anim.json", "reference": {"clip": "anim/hero_idle.anim.json", "time": 0}}'
```

`anim3d.make_additive` writes a new clip (default `<clip>_additive.anim.json`) and never changes the original.
`reference` is `"first"` (default), `"rest"` or `{clip, time}`. The keys are reduced to `tolerance` degrees (0.25) and
`translationTolerance` model units (0.001), and `report` gives the largest error of reference plus result against the
original. It has `dryRun`, records its provenance and returns `undo`.

The kinds `breathe`, `flinch`, `recoil` and `lean` of [`anim3d.generate`](ANIMATION_3D.md#generators) make additive clips
without a source.

What the other tools do with an additive clip:

| Tool | With an additive clip |
|---|---|
| `anim3d.preview`, `anim3d.clean`'s pictures, the editor's 3D animation panel | draw it over its reference (the rest pose, with a warning, when the reference cannot be read). Keys written in the panel are stored as differences |
| `set_clip`, `set_keys`, `move_keys`, `remove_keys` and the other edits | keep the mark; the values they read and write are differences |
| `anim3d.retarget`, `anim3d.mirror` | keep the mark. A `first` or `{clip, time}` reference becomes `rest`, with a note: the pose it named is not the new rig's or side's |
| `anim3d.clean` | cleans the differences; refuses `lockFeet`, `rootOverFeet` and `detectContacts` |
| `anim3d.sync_markers` | needs `markers` or contacts given: it cannot find steps in differences |
| `anim3d.blend_space`, `anim3d.motion_db` | refuse it: they need poses |
| `ik3d.key` | takes it only when `reference` is `rest` |

## Aim offsets

An aim offset is a grid of additive poses, blended by the yaw and pitch of what the character aims at and layered over
whatever it is doing.

```sh
factoria call anim3d.aim_offset '{"rig": "assets/models/hero.rig.glb", "yaw": [-90, 90], "pitch": [-60, 60]}'
```

It needs a rig with bone roles ([RIGGING.md](../RIGGING.md)) and writes one pose clip per point (`poses`, default 5 x 3)
and a layer `aim` into the graph `out` (default `anim/<rig>_aim.animgraph.json`; an existing graph keeps the rest): an
additive `model` space layer with a [2d `grid` blend](ANIMATION_GRAPH.md#blend-states) over the parameters `aimYaw` and
`aimPitch`, in degrees. Yaw is positive to the character's left and pitch positive up. `bones` (default `spine`, `neck`,
`head`, `arm_upper`) share the angle: along each chain they add up to all of it, so the head and the hands turn by the
whole angle. Put the returned `animator.graph` and `animator.clips` on the entity's `Animator`.

`assets.regenerate` on one of the poses runs the whole command again: it writes every pose and the layer's `mode`, `space` and
`blend` anew, over what was changed by hand (the layer's other keys stay).

```js fragment
update() {
  this.entity.animator.aim(world.find("target").position);   // every step: sets aimYaw and aimPitch
}
```

`animator.aim(point, { yaw, pitch, speed, from, params })` computes the two angles of a world point as seen from the
bone `from` (default `head`, where it rests) in the entity's frame, limits them to `yaw` (default 90 on each side) and
`pitch` (default 60), moves the parameters towards them by at most `speed` degrees a second (default 360, a fixed step a
call; 0 = at once), and returns `{ yaw, pitch }`. It sets the parameters `params` (default
`["aimYaw", "aimPitch"]`), which the Animator or its graph must declare. A point right behind (within 10 degrees)
keeps the side already turned to instead of swinging across. `yaw` and `pitch` take a number for both sides or `[min, max]`; use the range the poses were made for.

## From scripts

- `animator.setLayerWeight(layer, weight, { fade })`: from then on this number is the layer's weight (a parameter's
  too), until `layers` declares another. `fade` ramps to it linearly over that many seconds; without it the change is
  at once. An inline layer with a number also shows it in `Animator.layers`.
- `animator.playLayer(layer, clip, fade)` or `playLayer(layer, clip, { fade, fadeOut, once })`: the layer plays that
  clip. `fade` defaults to `Animator.fade`. A layer that was playing nothing fades in over what is below.
- `once: true` plays it one time and then goes back to what the layer declares (a cross-fade of `fadeOut` seconds,
  default `fade`), or, when it declares nothing, fades the layer out over `fadeOut`. A clip with no length is over at its
  first step.
- `playLayer(layer, "")` fades the layer out and leaves it playing nothing.
- A layer with `states` is driven by its transitions; `playLayer(layer, "combat/slash")` jumps to that state.

Both throw with the layer names when there is no such layer.

## Order of a step, saves, cost

1. The base: its clip, blend or state machine, or the MotionMatcher.
2. The layers, in order.
3. Root motion: the base's, or that of the layers with `root`.
4. [IK3D](ANIMATION_3D.md#3d-ik), spring bones, [Face](ANIMATION_FACES.md). Things on bones
   ([BoneAttachment](ANIMATION_3D_ATTACH.md)) follow the final pose.

A save keeps each layer's state, clip, time, weight and fade in `Animator.blendState.layerMachines`, with the rest of
`blendState`; keep the fields that property's doc lists and a loaded game goes on as it was. Layer state is part of the
state hash. Setting `layers` from a script or the editor rebuilds the layers: one that keeps its name and what it plays
goes on playing.

Only layers with weight are stepped. A masked layer samples and mixes only the bones of its mask (in `model` space it
also reads their parents). Poses are built on worker threads.

## Which characters take layers

Layers are part of the Animator's pose, so everything that shows that pose shows them: skinned models and rigid parts
that follow nodes, instanced draws of one model (each in its own pose), far characters with `rateByDistance`, and
MotionMatcher characters. Clips made by `anim3d.retarget` are clip files like any other; a mask names the bones of the
model that plays them. `Crowd` agents have no Animator and take no layers.
