# Animation: sync markers and generated blends for 3D clips

Part of [Animation](../ANIMATION.md). The blend spaces themselves, and how a synced blend uses the markers, are on
[ANIMATION_GRAPH.md](ANIMATION_GRAPH.md), "Blend states"; 3D clips and their generators on
[ANIMATION_3D.md](ANIMATION_3D.md).

## Sync markers

A sync marker is a named moment of a clip. In a walk or a run, `footL` and `footR` are when each foot lands: a blend with
`sync` keeps those moments together across its clips. A 3D clip file lists them next to its contacts:

```json
"markers": [ { "name": "footL", "time": 0 }, { "name": "footR", "time": 0.5 } ]
```

A clip with `contacts` and no `markers` has `footL` and `footR` where each foot lands, so a generated gait is marked
already. `anim.list` gives `markers` and `markersFrom` (`clip`, `contacts` or `none`) for each 3D clip, `anim3d.info`
the written list (`markerList`), and `anim.check` adds `syncMarkers` to its result and warns (kind `sync_markers`) about
two markers at the same moment, a looping clip with one foot marked and not the other, and a written mark away from the plant its limb has in
`contacts`.

## `anim3d.sync_markers`

```
factoria call anim3d.sync_markers '{"path":"anim/hero_walk.anim.json"}'
factoria call anim3d.sync_markers '{"path":"anim/mocap_walk.anim.json","detect":true,"dryRun":true}'
factoria call anim3d.sync_markers '{"path":"assets/models/hero.glb","clip":"Walk","graph":"anim/hero.animgraph.json"}'
```

| Argument | Meaning |
| --- | --- |
| `path` | a 3D clip file, or a skinned `.glb` together with `clip`, the name of one of its animations |
| `rig` | the baked rig; a clip file defaults to its own, a `.glb` to itself |
| `markers` | by hand, `[{name, time}]` (at most 256, inside the clip): they replace the whole list, `[]` removes it |
| `limbs` | rig roles to mark, default `["foot"]`; `["foot", "hand"]` adds `handL` and `handR` |
| `detect` | ignore the clip's contacts and find the plants in the motion (also done when the clip has none) |
| `contactHeight`, `contactSpeed`, `minContactTime` | the detection thresholds of `anim3d.clean` |
| `graph` | with a `.glb`: the `*.animgraph.json` whose `markers` block gets the list |
| `dryRun` | report only |

Markers that were found replace only those of `limbs` and keep the others. The result has `markerList`, `source`
(`given`, `contacts` or `detected`), `contactList`, `written`, and for found markers `confidence` with `reasons`: `low`
when nothing or only one side was found or a planted foot slides a quarter of a leg, `medium` when the two sides have
different counts or a foot slides a twentieth of a leg. When nothing is found, nothing is written. A detected plant runs
from the frame the foot touches down to the frame it leaves. Detection looks at the feet, and at the fore legs of a
quadruped.

A clip goes round, for this, when it loops or when its pose ends as it began once the travel and the turn of the hips
over the ground are left out: a walk whose root moves forward (a glTF animation with root motion, say) is detected
standing in place, across its seam. In a clip that does not go round (an attack, a start), a foot that is already planted
at time 0 gets no mark, since it did not land there. `anim3d.clean` itself treats these clips as before.

A `.glb` is never edited: the result has `block`, the `{"markers": {clip: [...]}}` of a graph file, and with `graph` it is
written into that file. Every write returns `undo`.

## `anim3d.blend_space`

```
factoria call anim3d.blend_space '{"rig":"assets/models/hero.rig.glb"}'
factoria call anim3d.blend_space '{"rig":"assets/models/hero.rig.glb","directions":true,"speeds":[0,1.2]}'
```

It makes the clips that are missing (`anim/<rig>_<name>.anim.json`) with `anim3d.generate`, marks them and writes
`anim/<rig>_locomotion.animgraph.json` (`out`) with one synced state, `locomotion`:

- without `directions`, a 1d blend on the parameter `speed`: idle, walk, jog and run (a quadruped: idle, walk, trot,
  gallop);
- with `directions` (`true` for eight, or a list of degrees: 0 forward, 90 left, 180 back, 270 right), a 2d
  `directional` blend on `moveX` (to the character's right) and `moveY` (forward), idle and walk by default;
- `speeds` (1 to 16, model units per second, `0` = idle, more than 5% apart) replaces the default speeds; each gets the
  gait that fits the length of the legs. A blend holds at most 64 points.

Each point stands at the speed its clip really goes: its root motion, else its `groundSpeed` and `groundHeading`. A clip
that exists is used as it is and measured (a note says when it goes elsewhere than asked), unless `overwrite`. A graph
that exists and differs is not replaced without `overwrite`. Nothing is written unless every clip can be made and the
graph is valid; if a file then cannot be written, the clips this call had written are put back and the error says so.

The result's `animator` is the component to put on the entity, `{model, graph, clips}`; `undos` has one `anim3d.restore`
call per file written. From a script:

```js
self.entity.animator.set("speed", Math.hypot(velocity.x, velocity.z));
```

A directional blend takes `moveX` and `moveY` in the character's own axes.

## What the other commands do with markers

| Command | Markers |
| --- | --- |
| `anim3d.generate` | with `markers: true` writes them from the contacts (without it the contacts stand for them) |
| `anim3d.mirror` | swaps `footL` and `footR`, and any name ending in `L`/`R` or `Left`/`Right` that the rig or the clip pairs |
| `anim3d.set_clip` | `stretch: true` with `duration` retimes keys, events, contacts and markers, and scales the speeds; a shorter `duration` without it drops the markers past the end (`droppedMarkers`) |
| `anim3d.retarget` | keeps them; drops those of a limb the target rig does not have, with a note |
| `anim3d.clean` | keeps them |
| `anim3d.set_keys`, `move_keys`, `remove_keys`, `set_interp`, `remove_track`, events, `mirror_pose`, `pose`, `ik3d.key` | leave them as they are |
| `anim3d.restore` | puts back the whole clip, or a `.animgraph.json` |

## Mirror and strafes

`anim3d.mirror {path, rig?, out?, overwrite?}` mirrors a whole clip left to right: bones, contacts, the `bone` of an
event's data, markers and `groundHeading` (one pose: `anim3d.mirror_pose`).

The gaits of `anim3d.generate` take `direction` in degrees (0 forward, 90 to the character's left, 180 back): the feet
step that way while the body keeps facing forward, and the clip records it as `groundHeading`, the direction it travels
at `groundSpeed`. Root motion, `anim3d.clean`, motion matching and `anim3d.exposure` read it.
