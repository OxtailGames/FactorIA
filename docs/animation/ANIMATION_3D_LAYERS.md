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
- **additive**: what the layer's clip changes from its first frame is added on top, scaled by the weight: rotations are
  turned by the change, translations, scales and morph weights get the difference. It is meant for breathing, leaning, a
  hit. `validate` notes it: a clip authored as a difference gives a cleaner result than an ordinary one.
- **space `local`**: each bone's rotation is mixed relative to its parent, so the layer turns with the body below.
- **space `model`**: rotations are mixed in the model's space, so a torso that aims keeps pointing where the clip says
  while the hips below it turn. The layer's picture is its clip over the rest pose: a masked bone the clip does not turn
  takes its rest rotation there. Translations and scales are mixed in local space.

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
