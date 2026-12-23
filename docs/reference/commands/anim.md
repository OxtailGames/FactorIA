[Back to the index](../README.md)

# Commands: anim

## `anim.add_event` (modifies state)

Since 0.7.0.

Add an event to a clip: a game event and/or game feel actions run when the clip passes its time.

Capabilities: read, writeProject

The event {t, name?, data?, feel?} reaches world.on(name, fn) and entity.animator.on(name, fn) with {id, clip, time} plus `data` (an object; the keys id, clip and time are reserved), once per loop. `feel` is one game feel action or an array of them (hitStop, shake, flash, knockback or push, squash, spawn, sound: docs/GAME_FEEL.md, "Effects as data"), run on the entity that plays the clip; they are checked now, so a typo is refused with the option names. An event needs `name` or `feel`. Events stay sorted by t. A time past the duration is refused unless `extendDuration`. Result: {path, event (index), undo}. Example: anim.add_event {"path":"anim/hero_attack.anim.json","t":0.3,"feel":[{"action":"hitStop","duration":0.06},{"action":"shake","amount":0.3}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `t` | number | yes | Seconds from the start of the clip. |
| `name` | string | no | The game event name. Optional when `feel` is given. |
| `data` | object | no | Extra fields sent with the event. |
| `feel` | any | no | Game feel action(s) to run, each {action: shake\|hitStop\|flash\|knockback\|push\|squash\|spawn\|sound, ...options}. |
| `extendDuration` | boolean | no |  Default false. |

## `anim.add_track` (modifies state)

Since 0.7.0.

Add a track to a clip, with keys or the part's current value as its first key.

Capabilities: read, writeProject

`track` is {path, component?, field}. Give `keys` (as anim.set_keys), or `entity` (the entity that plays the clip) to start the track with one key at t=0 holding the part's current value; with neither it is refused. An existing track of the same field is refused (use anim.set_keys to edit it); two tracks may not drive the same field channel. Result: {path, track (index), keys, undo}. Example: anim.add_track {"path":"anim/hero_walk.anim.json","track":{"path":"body","field":"position.y"},"entity":"hero"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | no | The first keys [{t, value, interp?}]. |
| `entity` | string | no | Entity that plays the clip: checks the part and gives the first key its current value. |
| `extendDuration` | boolean | no | Raise the duration when a key is later than it. Default false. |
| `track` | object | yes |  |

## `anim.check` (modifies state)

Since 0.7.0.

Find what is wrong with a clip, and with how it fits its character.

Capabilities: read, state

Checks clips and returns {checked, findings, ok, samples, notes}. Each finding is {kind, severity, clip, track?, part?, message, hint}: it names the track or part and says how to fix it. Kinds: `no_change` (a track whose keys all hold one value), `loop_jump` (a looping clip whose last pose differs from its first), `unknown_part` (a track that names no part of the entity, or a part without the component), `leaves_view` (a part that is in the camera view in some poses and completely outside it in others), `ik_out_of_reach` (an IK2D whose target cannot be reached in some poses), `foot_skate` (3D clips: a planted foot slides; a warning from 5% of the leg's length, an error from 25%; the hint is an anim3d.clean call), `sync_markers` (3D clips: two markers at one moment, a looping clip with one foot marked and not the other, a mark outside its limb's plants) and `invalid_clip` (the file does not load). `syncMarkers` lists what each 3D clip plays with: {from: clip, contacts or none, markers}. A 3D bone clip is checked for no_change, loop_jump, bones the rig lacks (unknown_part), foot_skate and sync_markers; the rig is `rig`, else the clip's own, else the entity's Animator `model` or mesh (without one a note says so); it is never posed.

 A 2D clip with `path` alone gets only the first two; with `entity` it is also posed `samples` times (the entity is put back) and all of the Animator's clips are checked unless `clip` names one. With `graph` (a .animgraph.json), or `entity` alone and a state machine or graph file, the graph is checked too: graph_error and graph_warning (what `validate` says), unreachable_state, param_never_set (a text search of the project's files), foreign_clip (a clip of another skeleton), blend_hole, blend_speed (a point far from its clip's ground speed), mask_empty and sync_no_markers; `fix` {command, args} is a call that mends it. Example: anim.check {"entity":"hero"} or anim.check {"path":"anim/hero_walk.anim.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity with the Animator whose clips to check (id or name). |
| `graph` | string | no | A .animgraph.json to check. Path the command reads. |
| `path` | string | no | One clip file to check (with `entity`: checked against that entity). |
| `clip` | string | no | With `entity`: check only this clip of Animator.clips. |
| `rig` | string | no | For a 3D clip: the baked rig (.rig.glb) it is for; default the clip's own `rig`, then the entity's Animator model or mesh. |
| `samples` | integer | no | Poses to check along the clip. Default 24. |

## `anim.create_clip` (modifies state)

Since 0.7.0.

Write a new keyframed 2D clip file (*.anim.json).

Capabilities: read, writeProject

Creates the file with `duration` seconds, `loop`, and optionally its `tracks` and `events` in the format of docs/ANIMATION.md ("2D clips", schemas/anim.schema.json). Everything is checked with the loader's own rules and nothing is written if it is wrong (errors name the JSON pointer). It refuses to replace a file unless `overwrite` is true. Result: {path, duration, loop, tracks, events, undo} where `undo` is {command, args} that puts the file back (or deletes the new file); run it with anim.restore. Then add keys with anim.set_keys and play it from an Animator: Animator.clips {"walk": path}. Example: anim.create_clip {"path":"anim/hero_walk.anim.json","duration":0.8,"loop":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative file ending in .anim.json, inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `duration` | number | yes | Length of the clip in seconds. |
| `loop` | boolean | no | true repeats the clip, false stops on the last pose (anim.finished). Default true. |
| `doc` | string | no | What the clip shows. |
| `tracks` | array | no | Tracks [{path, component, field, keys:[{t, value, interp?}]}]; none = an empty clip to fill with anim.set_keys. |
| `events` | array | no | Events [{t, name?, data?, feel?}]: a game event and/or game feel actions run when the clip passes t. |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |

## `anim.exposure` (modifies state)

Since 0.61.0.

One still picture of a 2D or 3D clip over time (ghost poses, joint trails, skeleton, foot contacts) plus the numbers: foot slides, pops and joints past their limits. CLI, editor, MCP only (not in the exported player).

Capabilities: read, state

Like a long-exposure photograph of the motion, drawn without a renderer (no graphics needed), so an agent sees an animation bug in one picture. The clip is sampled every `step` seconds from `from` to `to` (default: the whole clip in 24 equal steps, so 25 poses; at most 600 poses). Layers (`mode`, default "all", or a comma list): `ghosts` (the skeleton at up to 12 earlier poses, fainter the older), `trails` (the path of every joint, coloured blue at `from` to red at `to`, with a legend bar), `skeleton` (the last pose solid: bones as lines, joints as dots), `contacts` (3D: a ring where each planted foot lands, a line to where it ends and its slide in model units; pink when it slides 5% of its leg or more). Give `entity` (a 2D clip needs it; the entity is put back as it was) and `clip` (an Animator clip name or file); a 3D clip may be a file `clip` alone, with the baked `rig` (else as anim.check finds it). Example: anim.exposure {"entity":"hero","clip":"walk","mode":"trails,skeleton"}. Details: docs.read animation-2d, "Exposure: a still of a motion".

Result: {path?, width, height, samples, from, to, step, mode, joints, feet: [{bone, from, to, slide, slideRatio, atT, skates}], pops: [{joint, t, distance, typicalStep}] (a joint that moves over 5x its mean step and 2% of the motion's size between two samples; t is the later sample), limits: [{joint, t, by, value, min, max, axis?}] (2D: Bone2D minAngle/maxAngle vs the pose; 3D: the `limits` you pass, degrees per euler axis; t is the worst moment), counts popCount and limitCount, notes, $image}. Foot contacts are 3D only (a 2D clip has none). Same input, same PNG bytes. Without `path` the picture is temporary; with `path` it is kept.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity with the Animator (id or name). Required for a 2D clip. |
| `clip` | string | no | Clip name from Animator.clips, or a clip file (a 3D clip file may be used without `entity`). |
| `from` | number | no | Window start, seconds into the clip. Default 0. |
| `to` | number | no | Window end, seconds (default: the clip's duration). |
| `step` | number | no | Seconds between two poses (default: the window / 24, so 25 poses). At most 600 poses. |
| `mode` | string | no | Layers: all, or a comma list of ghosts, trails, skeleton, contacts. Default "all". |
| `view` | string ["side","front"] | no | 3D only: side (the character faces right) or front. Default "side". |
| `width` | integer | no | Picture width in pixels; the height follows the motion (at most 4096). Default 960. |
| `rig` | string | no | 3D: the baked rig (.rig.glb) the clip is for; default the clip's own, then the entity's model. |
| `limits` | object | no | 3D: joint limits to check, {bone: {x\|y\|z: [min, max]}} in degrees of the clip's euler rotation tracks. |
| `path` | string | no | Keep the PNG here, inside the project (needs the writeProject capability; absolute paths need writeAnywhere, and the managed folders are refused). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `anim.filmstrip` (modifies state)

Since 0.7.0.

One picture with a grid of a clip's poses, to see the whole motion at once. CLI, editor, MCP only (not in the exported player).

Capabilities: read, state

Poses the entity as `clip` at `frames` evenly spaced times (a looping clip: 0, d/n, ... never the duplicate end pose; otherwise 0 .. duration) and captures each, into one labelled grid PNG (label "f3 +250" = pose 3, 250 ms into the clip). The game is not stepped: only the pose changes, and the entity is put back as it was afterwards. By default the view is the box around the entity's visuals over all poses (plus a margin), magnified so the sheet is about 1600 px wide; `region` [x, y, width, height] (design pixels) and `zoom` override it. `onionSkin: true` draws each pose over faint copies of the previous and next ones, so a stride or a swing shows its arc and a jump between two poses shows as a double image. At most 64 poses, a sheet at most 8192 px a side. Needs graphics. Without `path` the picture is temporary (the MCP server shows it then deletes the file); with `path` it is kept. Result: {width, height, frames: [{index, t}], columns, rows, tileWidth, tileHeight, zoom, region, $image}. Example: anim.filmstrip {"entity":"hero","clip":"walk","frames":8,"onionSkin":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity with the Animator (id or name). |
| `clip` | string | yes | Clip name from Animator.clips, or its file. |
| `frames` | integer | no | Number of poses. Default 8. |
| `columns` | integer | no | Tiles per row (default: nearly square). |
| `onionSkin` | boolean | no | Draw faint copies of the neighbouring poses under each pose. Default false. |
| `region` | array | no | [x, y, width, height] in design pixels; default: around the character. |
| `zoom` | number | no | Magnification of the region (default: a sheet about 1600 px wide). |
| `path` | string | no | Keep the PNG here, inside the project (needs the writeProject capability; absolute paths need writeAnywhere, and the managed folders are refused). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `anim.list`

Since 0.7.0.

List the 2D clips of an entity's Animator (or of a clip file): tracks, events, layers and the current state. CLI, editor, MCP only (not in the exported player).

Capabilities: read

With `entity`: its Animator's state (`clip`, `time`, `playing`, `state`, `speed`, `loop`), its `layers`, its `graph` file when it names one, and every clip of Animator.clips as {name, file, duration, loop, tracks: [{index, path, component, field, keys, first, last, stepped}], events: [{t, name}], problems}; `problems` lists tracks that name no part of this entity, and a clip file that does not load has `error` and `issues` instead. A 3D bone clip is {name, file, format, duration, loop, tracks: [{bone, channel, keys}], events, contacts, markers: [{name, time}], markersFrom}: the sync markers it plays with, its own (`clip`), the ones its foot contacts stand for (`contacts`) or `none`. With `path`: the same description of one clip file (no entity). With neither: every Animator that plays clip files in the scene. `full: true` adds `source`, the whole file, for editors. The track `index` is what the anim.* editing commands accept as `track`. Example: anim.list {"entity":"hero"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity with the Animator (id or name). |
| `path` | string | no | A clip file to describe on its own. |
| `full` | boolean | no | Include `source`, the whole clip document. Default false. |

## `anim.move_event` (modifies state)

Since 0.7.0.

Move an event of a clip to another time.

Capabilities: read, writeProject

`event` is the event's index in the clip's events, or {t, name?} (name needed when two events share the time). Events stay sorted, so the index in the result is the new one. Result: {path, event, from, to, undo}. Example: anim.move_event {"path":"anim/hero_walk.anim.json","event":{"t":0.2,"name":"footstep"},"to":0.25}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `event` | any | yes | Index of the event, or {t, name?}. |
| `to` | number | yes | The new time in seconds. |
| `extendDuration` | boolean | no |  Default false. |

## `anim.move_keys` (modifies state)

Since 0.7.0.

Move and scale a selection of keys in time.

Capabilities: read, writeProject

`keys` selects keys as [{track, t}] (`track` is the index in the clip's tracks or {path, component, field}; anim.list shows them). Each selected key goes to `pivot + (t - pivot) * scale + offset` (scale first, about `pivot`; the default pivot is the earliest selected key, scale 1, offset 0). Keys that are not selected stay. Refused (nothing written) when a key would land on another key of its track, before 0, or after the duration (unless `extendDuration`). Result: {path, moved, keys: [{track, from, to}], undo}. Example: slow the swing down by half from its start: anim.move_keys {"path":"anim/hero_walk.anim.json","keys":[{"track":0,"t":0.2},{"track":0,"t":0.4}],"scale":2,"extendDuration":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes |  |
| `offset` | number | no | Seconds added after scaling (negative moves earlier). Default 0. |
| `scale` | number | no | Time scale about the pivot: 2 doubles the spacing, 0.5 halves it. Default 1. |
| `pivot` | number | no | Seconds the scale is about (default: the earliest selected key). |
| `extendDuration` | boolean | no | Raise the duration when a key moves past it. Default false. |

## `anim.pose` (modifies state)

Since 0.7.0.

Pose an entity as one of its clips is at a time, and leave it there. CLI, editor, MCP only (not in the exported player).

Capabilities: read, state

`clip` is a name of Animator.clips (or the file one of them names), `t` seconds into it (clamped to the clip). The entity's parts, bones, skins and IK take that pose and the Animator pauses there until play() or a new `clip`; save the scene only if you want the pose kept. Result: {entity, clip, t, duration, values: [{track, value}]} with the sampled value of every track. Use it with game.screenshot to look at one pose, or anim.filmstrip to look at many. Example: anim.pose {"entity":"hero","clip":"walk","t":0.2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity with the Animator (id or name). |
| `clip` | string | yes | Clip name from Animator.clips, or its file. |
| `t` | number | no | Seconds into the clip. Default 0. |

## `anim.remove_event` (modifies state)

Since 0.7.0.

Remove an event from a clip.

Capabilities: read, writeProject

`event` is the event's index, or {t, name?}. Result: {path, removed: {t, name?, data?, feel?}, undo}. Example: anim.remove_event {"path":"anim/hero_walk.anim.json","event":{"t":0.2,"name":"footstep"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `event` | any | yes | Index of the event, or {t, name?}. |

## `anim.remove_keys` (modifies state)

Since 0.7.0.

Remove keys of one track of a clip, by time or all of them.

Capabilities: read, writeProject

`times` lists the times (seconds) of the keys to remove; each must be a key of the track (the error lists its times). `all` removes every key, which removes the track (a track needs at least one key). Result: {path, removed, trackRemoved, undo}. Example: anim.remove_keys {"path":"anim/hero_walk.anim.json","track":{"path":"body","field":"rotation.z"},"times":[0.4]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `times` | array | no | Times of the keys to remove. |
| `all` | boolean | no | Remove every key (and so the track). Default false. |
| `track` | any | yes | Index in the clip's tracks, or {path, component, field}. |

## `anim.remove_track` (modifies state)

Since 0.7.0.

Remove a whole track (all its keys) from a clip.

Capabilities: read, writeProject

`track` is the index in the clip's tracks or {path, component, field}. The tracks after it shift down by one. Result: {path, removed: {path, component, field, keys}, undo}. Example: anim.remove_track {"path":"anim/hero_walk.anim.json","track":{"path":"body","field":"rotation.z"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | Index in the clip's tracks, or {path, component, field}. |

## `anim.restore` (modifies state)

Since 0.7.0.

Put a clip file back to a whole document, or delete it: the undo and redo of the anim.* edits.

Capabilities: read, writeProject

Every editing command returns `undo` = {command: "anim.restore", args: {path, clip}}; calling it writes `clip` (the whole previous document, checked like any clip) or, when `clip` is null, deletes the file (the undo of anim.create_clip). Its own result carries the `undo` that goes forward again (redo). `provenance` (an undo of anim2d.generate or of an edit of a generated clip carries it) puts the clip's assets.json record back, or removes it when null; deleting a clip removes its record. Example: anim.restore {"path":"anim/hero_walk.anim.json","clip":null}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `clip` | any | yes | The whole clip document to write, or null to delete the file. |
| `provenance` | any | no | The assets.json provenance record the clip has afterwards (what an undo returned): an object with origin and date, or null for none. Leave it out to keep the record. |

## `anim.set_clip` (modifies state)

Since 0.7.0.

Set the duration, loop or description of a clip.

Capabilities: read, writeProject

Give any of `duration` (seconds), `loop` and `doc`. A duration shorter than the last key or event is refused, naming the key (move it with anim.move_keys first). Result: {path, duration, loop, undo}. Example: anim.set_clip {"path":"anim/hero_walk.anim.json","duration":1.2,"loop":false}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `duration` | number | no | Length of the clip in seconds. |
| `loop` | boolean | no | true repeats the clip, false stops on the last pose. |
| `doc` | string | no | What the clip shows. |

## `anim.set_event` (modifies state)

Since 0.7.0.

Rename an event of a clip, or replace its data or its game feel actions.

Capabilities: read, writeProject

`event` is the event's index, or {t, name?}. Give `name`, `data` (an object that REPLACES the event's data; {} clears it) and/or `feel` (an action or an array of actions that REPLACE the event's; null or [] removes them). `name` null removes the name; an event keeps `name` or `feel`. Result: {path, event, undo}. Example: anim.set_event {"path":"anim/hero_walk.anim.json","event":0,"name":"step","data":{"foot":"right"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `event` | any | yes | Index of the event, or {t, name?}. |
| `name` | any | no | The new event name; null removes it (the event then needs `feel`). |
| `data` | object | no | The new data object. |
| `feel` | any | no | The new game feel action(s); null or [] removes them. |

## `anim.set_interp` (modifies state)

Since 0.7.0.

Set how selected keys reach the next key: interp or easing, and bezier tangents.

Capabilities: read, writeProject

`keys` selects keys as [{track, t}] (as anim.move_keys). `interp` is linear, step, bezier or a tween easing (quadIn, quadOut, backInOut, elasticOut...). `in` and `out` set the bezier tangents of the selected keys (slope in field units per second, shaped like the value); without them a bezier key gets a smooth tangent through its neighbours. Result: {path, changed, undo}. Example: anim.set_interp {"path":"anim/hero_walk.anim.json","keys":[{"track":0,"t":0.4}],"interp":"quadOut"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes |  |
| `interp` | string | yes | linear, step, bezier or an easing of tween(). |
| `in` | any | no | bezier: incoming slope for every selected key. |
| `out` | any | no | bezier: outgoing slope for every selected key. |

## `anim.set_keys` (modifies state)

Since 0.7.0.

Add or replace keys of one track of a clip, creating the track if it is missing.

Capabilities: read, writeProject

`track` is {path, component?, field}: the part (names from the entity that plays the clip, "" = itself), the component (default Transform) and the field with an optional channel ("rotation.z", "position", "color.a"). Each key is {t, value, interp?, in?, out?}: a key at an existing time REPLACES that key, any other time adds one; the keys stay sorted. Numbers, vectors, colours and angles interpolate (`interp`: linear, step, bezier with in/out tangents, or a tween easing such as quadOut); bool, int, enum, asset and rect fields only step. With `entity` (the entity that plays the clip) the track's part and component must exist on it, with "did you mean" over the names. A key past the duration is refused unless `extendDuration` is true (the duration grows to it). Result: {path, track (index), added, replaced, keys, undo}. Example: anim.set_keys {"path":"anim/hero_walk.anim.json","track":{"path":"body/arm_l","field":"rotation.z"},"keys":[{"t":0,"value":-30},{"t":0.4,"value":30,"interp":"quadInOut"},{"t":0.8,"value":-30}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The clip file (.anim.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes |  |
| `entity` | string | no | Entity that plays the clip (id or name): the track's part and component are checked against it. |
| `extendDuration` | boolean | no | Raise the clip's duration when a key is later than it. Default false. |
| `track` | object | yes |  |

## `anim2d.generate` (modifies state)

Since 0.62.0.

Write a 2D clip (idle, breath, blink, walk, run, jump, attack, hit, death) made from the proportions of a rig2d.create rig, the feet planted by IK2D.

Capabilities: read, writeProject

Reads the rig prefab (`rig`), finds its template from the bone names (or takes `template`), and writes `out` (*.anim.json) with tracks on the bones' Transform and on the IK2D target entities, so a walk's stride, a jump's height and an attack's reach follow the figure's size. `kind` is one of anim2d.generators; `params` changes its parameters (the same call with the same params writes the same bytes). The clip carries `generated` {kind, params (resolved with the defaults), rig, template}, and the call records a recipe in assets.json, so assets.regenerate remakes it after the rig changes. A rig that lacks a bone the kind needs fails and writes nothing; the error names the bone. The answer lists the tracks, the Animator snippet that plays the clip, and the undo (anim.restore). Example: {"rig":"prefabs/hero.prefab.json","kind":"walk","out":"anim/hero_walk.anim.json","params":{"duration":0.7}}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The rig prefab, project-relative, written by rig2d.create (bones named as its template does). Path the command reads. |
| `kind` | string | yes | What to make: idle, breath, blink, walk, run, jump, attack, hit or death. |
| `out` | string | yes | Where to write the clip, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `params` | object | no | The kind's parameters (anim2d.generators lists them); the others take their default. |
| `template` | string | no | The rig template, when the bone names do not tell: humanoid_side, humanoid_front, quadruped, bird or chain (rig2d.templates). |
| `overwrite` | boolean | no | Replace a clip that is already there. Default false. |

## `anim2d.generators`

Since 0.62.0.

List the 2D clip generators (idle, breath, blink, walk, run, jump, attack, hit, death) with the parameters of each: type, range, default and what it does.

Capabilities: read

anim2d.generate makes a 2D clip (`*.anim.json`) for a rig built by rig2d.create from the rig's own proportions: a walk strides as far as the legs are long, the feet planted by IK2D. This returns, for each kind, what it is, whether it loops, its default length and its `params` (name, type, min and max or the allowed values, default, what it does). Pass any of them in anim2d.generate's `params`; the ones you leave out take the default, and the clip records the resolved set in `generated`. Takes no arguments. Example: {}

## `anim3d.add_event` (modifies state)

Since 0.16.0.

Add an event to a 3D clip: a game event and/or game feel actions the Animator runs when the clip passes its time.

Capabilities: read, writeProject

The event {t, name?, data?, feel?} reaches world.on(name, fn) and entity.animator.on(name, fn) with {id, clip, time} plus `data` (an object; the keys id, clip and time are reserved), once per loop. `feel` is one game feel action or an array (hitStop, shake, flash, knockback or push, squash, spawn, sound: docs/GAME_FEEL.md, "Effects as data") run on the entity that plays the clip; they are checked now. An event needs `name` or `feel`. Events stay sorted by t. A time past the duration is refused unless `extendDuration`. Result: the clip summary plus {event, undo}. Example: {"path":"anim/hero_walk.anim.json","t":0.2,"name":"footstep","data":{"foot":"left"}} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `t` | number | yes | Seconds from the start of the clip. |
| `name` | string | no | The game event name. Optional when `feel` is given. |
| `data` | object | no | Extra fields sent with the event. |
| `feel` | any | no | Game feel action(s) to run, each {action: shake\|hitStop\|flash\|knockback\|push\|squash\|spawn\|sound, ...options}; on set_event they replace the old ones, null or [] removes them. |
| `extendDuration` | boolean | no | Lengthen the clip when t is past its end. |

## `anim3d.aim_offset` (modifies state)

Since 0.78.0.

Make the poses of an aim offset (a rig turning its spine, neck and arms by yaw and pitch) and the animation graph layer that blends them.

Capabilities: read, writeProject

Writes one additive pose clip per yaw and pitch of a grid and a layer into the graph file `out` (default anim/<rig>_<layer>.animgraph.json; an existing graph keeps everything else): a 2d grid blend on an additive model-space layer, read from two parameters in degrees (aimYaw positive to the character's left, aimPitch positive up). Result: `animator` {model, graph, clips} for the entity, `poses`, `shares` (the part of the angle each bone takes) and `notes`. In a script, entity.animator.aim(point, {yaw, pitch}) sets the parameters. Docs: docs/animation/ANIMATION_3D_LAYERS.md.

Along every chain of the chosen `bones` the shares add up to the whole angle, so the head (spine, neck, head) and the hands (spine, arm) both turn by it. `yaw` and `pitch` are the range of the grid, a number for both sides or [min, max] (default [-90, 90] and [-60, 60]); `poses` is [columns, rows] (default [5, 3]; 2 to 9 on each side and at most 64 poses). dryRun: true only reports. Example: {"rig": "assets/models/hero.rig.glb"} The result carries `undo`: {command: "anim3d.restore", args} puts a file back as it was (`undos` when there are several), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | no | The baked rig: a .rig.glb or the .rig.json that bakes it. Path the command reads. |
| `model` | string | no | The same as `rig`, by the name the Animator uses. Path the command reads. |
| `yaw` | any | no | A number (both sides) or [min, max], degrees. |
| `pitch` | any | no | A number (both sides) or [min, max], degrees. |
| `bones` | array | no | Bones or roles that turn (default spine, neck, head, arm_upper). |
| `poses` | array | no | [columns of yaw, rows of pitch], default [5, 3]. |
| `out` | string | no | The graph file that gets the layer (.animgraph.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `layer` | string | no | The layer's name, also in the clip names (default "aim"). |
| `params` | array | no | The yaw and pitch parameters (default aimYaw, aimPitch). |
| `dryRun` | boolean | no | Only report what would be written. |
| `overwrite` | boolean | no | Replace the pose clips and the layer if they exist. |

## `anim3d.blend_space` (modifies state)

Since 0.78.0.

Make a walk/jog/run (or eight-way strafe) blend for a rig: the clips, their sync markers and the animation graph.

Capabilities: read, writeProject

For a humanoid, bird or quadruped rig: generates the clips that are missing (anim/<rig>_<name>.anim.json), with sync markers, and writes a .animgraph.json with one synced blend state `locomotion` whose points stand at the speed each clip really goes. Docs: docs/animation/ANIMATION_3D_BLEND.md.

Without `directions`: a 1d blend on the parameter `speed` with idle, walk, jog and run (quadruped: walk, trot, gallop). With `directions` (true = eight, or degrees: 0 forward, 90 left): a 2d directional blend on moveX (to the right) and moveY (forward), idle plus walk by default. `speeds` (units per second, 0 = idle) replaces the default speeds; each gets the gait that fits the length of the legs. A clip that exists is used as it is, and measured, unless overwrite: true. Result: {path, points, written, animator, undos (one anim3d.restore call per file written)}. Example: {"rig":"assets/models/hero.rig.glb","directions":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `speeds` | array | no | Speeds in model units per second; 0 is the idle. |
| `directions` | any | no | true for eight directions, or a list of degrees. |
| `out` | string | no | The graph file (default anim/<rig>_locomotion.animgraph.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Make the clips again and replace the graph. |

## `anim3d.clean` (modifies state)

Since 0.48.0.

Clean a 3D clip (an imported glTF animation or any .anim.json): smooth jitter, find and plant the feet, keep the root over them, drop keys within an error budget; returns a before/after filmstrip.

Capabilities: read, writeProject

Writes a new `factoria.anim3d/1` clip and leaves the source alone. `path` is a 3D .anim.json, or a skinned .glb with `clip` naming one of its glTF animations; `rig` defaults to the clip's own rig, or the .glb itself. Result: `report` (keys before and after, rotation error, foot skate before and after, contacts) and `$image`, a before/after sheet (source above, cleaned below; `previewOut` keeps it as a PNG). Refuses to replace a file unless `overwrite`. Deterministic. Steps, options and example: docs/animation/ANIMATION_3D.md, "Cleaning an imported clip".

Steps, in order: `jitter` smooths every track; `detectContacts` finds when each foot stands (`contactHeight`, `contactSpeed`, `minContactTime`) and writes the contacts; `lockFeet` holds each planted foot where it landed with the two-bone solver, blended over `blendFrames`; `rootOverFeet` (needs `lockFeet`) pulls the root back over the planted feet (`supportMargin`); then keys are removed while rotations stay within `errorBudget` degrees and translations and scales within `translationBudget` units. A glTF animation has no contacts, so `lockFeet` needs `detectContacts` there. `out` defaults to `<stem>_clean.anim.json` beside the clip, or `anim/<glb name>_<clip>.anim.json` for a .glb; the recipe is recorded, so assets.regenerate makes it again. Example: {"path":"assets/models/hero.glb","clip":"Walk","jitter":0.4,"detectContacts":true,"lockFeet":true} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | A 3D clip (.anim.json) or a skinned .glb with `clip`. Project-relative. Path the command reads. |
| `clip` | string | no | The name of the glTF animation to clean (only with a .glb as `path`). |
| `rig` | string | no | The baked rig or skinned .glb whose bones the clip drives (default: the rig recorded in the clip, or the .glb itself). Path the command reads. |
| `out` | string | no | Where to write the cleaned clip (ending in .anim.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `jitter` | number | no | Smoothing strength from 0 (none, default) to 1 (a Gaussian of 3 frames). |
| `lockFeet` | boolean | no | Hold each foot still on the ground while its contact lasts (needs contacts). |
| `rootOverFeet` | boolean | no | Keep the root over the planted feet (needs lockFeet). |
| `detectContacts` | boolean | no | Find the foot contacts from the motion and write them into the clip. |
| `mergeContacts` | boolean | no | With detectContacts: keep the contacts the clip already has too (default true). |
| `errorBudget` | number | no | Degrees a rotation may differ after key reduction (default 0.5). |
| `translationBudget` | number | no | Model units a translation or scale may differ after key reduction (default 0.002). |
| `fps` | number | no | Frames per second of the work grid (default 30). |
| `contactHeight` | number | no | Model units from its lowest height within which a foot is on the ground (default 0.03). |
| `contactSpeed` | number | no | Fastest a planted foot may move relative to the ground, units per second (default 0.3). |
| `minContactTime` | number | no | Seconds a foot must stay down to count as a contact (default 0.1). |
| `blendFrames` | number | no | Frames a foot lock takes to blend in and out (default 3). |
| `supportMargin` | number | no | Units the root may stray from the box around the planted feet (default 0.4). |
| `frames` | number | no | Poses per row of the before/after sheet, 2 to 12 (default 6). |
| `cell` | number | no | Pixels per side of each pose (default 128). |
| `yaw` | number | no | The side to look from in degrees: 0 the front, 90 the character's left, -90 its right (default -70). |
| `previewOut` | string | no | Keep the before/after sheet as a PNG at this project-relative path. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace the files at `out` and `previewOut` if they exist. |

## `anim3d.create` (modifies state)

Since 0.16.0.

Write a new, empty 3D bone clip (*.anim.json, format factoria.anim3d/1) for a skinned rig; add tracks with anim3d.set_keys.

Capabilities: read, writeProject

Creates the file with `duration` seconds and `loop`, no tracks. `rotation` is "euler" (keys are [pitch, yaw, roll] degrees, the default) or "quat" (keys are [x, y, z, w]). `rig` (optional) records the rig the clip is for and its template (retargeting and anim3d.preview read it). It refuses to replace a file unless `overwrite` is true. For a whole walk, run, idle, swing or hit clip use anim3d.generate instead. Format: schemas/anim3d.schema.json, docs/ANIMATION.md, "3D bone clips". Example: {"path":"anim/hero_wave.anim.json","duration":1.2,"loop":false,"rig":"assets/models/hero.rig.glb"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `duration` | number | no | Length of the clip in seconds (default 1). |
| `loop` | boolean | no | true repeats the clip (default), false stops on its last pose. |
| `rotation` | string ["euler","quat"] | no | How rotation keys are written: euler degrees (default) or quaternions. |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `doc` | string | no | What the clip shows and when it is used. |
| `overwrite` | boolean | no | Replace the file if it exists. |

## `anim3d.generate` (modifies state)

Since 0.16.0.

Generate a 3D bone clip for a baked rig from parameters: walk and run (stride, cadence, bounce, arm swing), quadruped trot and gallop, idle breathing, swings of tails and chains, hit reactions and whole-body actions (anim3d.generators lists every kind). Planted feet do not slide.

Capabilities: read, writeProject

Writes `out` (default anim/<rig>_<kind>.anim.json), an ordinary 3D clip you can then edit key by key (anim3d.set_keys). `kind`: walk, run (biped legs; walk also fits a quadruped), trot, gallop (a quadruped's four legs), idle (spine breathing, a little sway), swing (the bones of a tail or chain swinging with a phase delay), hit (a reaction that recoils and settles), the whole-body actions and the additive ones to layer over another clip (breathe, flinch, recoil, lean; the clip is marked `additive`). anim3d.generators lists them all. `params` are the kind's own (anim3d.generators lists them with ranges; an unknown name is an error with 'did you mean'). A gait is solved with the rig's own proportions: each foot follows a path that stands still on the ground in stance (the clip's `contacts` say when) and the clip's `groundSpeed` is the speed to move the entity at so the planted feet do not slide. A rig that lacks what the kind needs (legs, spine, tail) is an error that says which template has it. Refuses to replace a file unless `overwrite`.

The clip records the kind and every parameter used in `generated`, so the same call writes the same bits. A gait with a `direction` steps that way and records it as `groundHeading`. `markers` also writes the footL and footR sync markers into the clip (anim3d.sync_markers). Example: {"rig":"assets/models/hero.rig.glb","kind":"walk","params":{"strideLength":1.2,"cadence":1.0},"out":"anim/hero_walk.anim.json"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `kind` | string ["walk","run","trot","gallop","idle","swing","hit","jump","attack","crouch","death","fall","wave","climb","sit","turn","push","breathe","flinch","recoil","lean"] | yes | What to generate. |
| `params` | object | no | The kind's parameters (anim3d.generators lists them): strideLength, cadence, bounce, armSwing, fps... |
| `out` | string | no | Where to write the clip (ending in .anim.json). Default anim/<rig name>_<kind>.anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `markers` | boolean | no | Write the sync markers footL and footR where each foot lands (a gait), so they can be seen and edited. Default false: a clip without markers plays with those its contacts stand for anyway. |
| `overwrite` | boolean | no | Replace the file if it exists. |

## `anim3d.generators`

Since 0.16.0.

List the clip generators of anim3d.generate with their parameters, ranges and defaults.

Capabilities: read

The catalog behind anim3d.generate: for each kind what it makes, the rig templates it fits and every parameter with its meaning, default and range. Defaults that scale with the leg are written as 'N x leg' (the leg is hip to ankle in the rig's rest pose). The gait tables are in docs/ANIMATION.md, "Generators". Nothing is written. Example: {}

## `anim3d.info`

Since 0.16.0.

Describe a 3D bone clip (duration, tracks, events, contacts, how it was generated) and, with `rig`, check its bones against a baked rig; with no `path`, list the 3D clips of the project.

Capabilities: read

Reads the clip with the loader's own rules, so a file the game could not play comes back as an error with the JSON pointer of each problem. The result gives the length, whether it loops, the ground speed, the tracks (bone, channel, key count, first and last time), the events and the contacts (stretches where a foot is on the ground), and, for a generated clip, `generated` (kind and parameters). With `rig` it also reports bones the rig does not have (with 'did you mean'). `rootMotion` (when the clip moves its root bone, `root`, `hips` or `pelvis`) gives how far the root travels from the start to the end of the clip in meters (`displacement` x, y, z) and the mean speed on the ground in m/s: what an Animator with rootMotion moves its entity by. Example: {"path":"anim/hero_walk.anim.json","rig":"assets/models/hero.rig.glb"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The 3D clip file, project-relative, ending in .anim.json. Path the command reads. |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |

## `anim3d.make_additive` (modifies state)

Since 0.78.0.

Turn a 3D clip into an additive one (its differences from a reference pose) to layer over other clips; writes a new file.

Capabilities: read, writeProject

Writes a new `factoria.anim3d/1` clip marked `additive` and leaves `clip` alone. `reference` is what the differences are taken from: "first" (default, the clip's first frame), "rest" (the bind pose) or {clip, time} (a frame of another clip, e.g. the idle it will play over). Playing the result on an additive layer over the reference gives the original again. `out` defaults to <clip>_additive.anim.json. Result: `report` {bones, keys, maxRotationError (degrees), maxTranslationError, maxScaleError, maxWeightError} and `notes`; dryRun: true reports without writing. Docs: docs/animation/ANIMATION_3D_LAYERS.md.

The keys are reduced while rotations stay within `tolerance` degrees and translations within `translationTolerance` units, measured on a grid of `fps` frames per second. The recipe is recorded, so assets.regenerate makes it again. Example: {"clip": "anim/hero_hit.anim.json"} The result carries `undo`: {command: "anim3d.restore", args} puts a file back as it was (`undos` when there are several), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `clip` | string | yes | The 3D clip to take the differences of (.anim.json). Path the command reads. |
| `reference` | any | no | "first" (default), "rest" or {clip, time}. |
| `out` | string | no | Where to write the additive clip (ending in .anim.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `rig` | string | no | The baked rig whose bones the clip drives (default: the clip's own). Path the command reads. |
| `tolerance` | number | no | Degrees a rotation may be off after key reduction (default 0.25). |
| `translationTolerance` | number | no | Model units a translation may be off (default 0.001). |
| `fps` | number | no | Frames per second of the work grid (default 60). |
| `dryRun` | boolean | no | Only report what would be written. |
| `overwrite` | boolean | no | Replace the file at `out` if it exists. |

## `anim3d.mirror` (modifies state)

Since 0.78.0.

Mirror a whole 3D clip left to right (bones, contacts, footL/footR markers, travel direction).

Capabilities: read, writeProject

Makes `out` (default: the clip itself) the mirror image of the clip `path`: tracks, contacts and event bones change side, rotations and translations are reflected, markers swap (footL <-> footR and other paired names) and `groundHeading` turns the other way. `rig` defaults to the clip's own. A separate `out` records a recipe, so assets.regenerate makes it again. anim3d.mirror_pose mirrors one pose instead. Example: {"path":"anim/hero_strafe_left.anim.json","out":"anim/hero_strafe_right.anim.json"} The result carries `undo`: {command: "anim3d.restore", args} puts the file back as it was, which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip to mirror. Path the command reads. |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `out` | string | no | Where to write the mirrored clip. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace `out` if it exists. |

## `anim3d.mirror_pose` (modifies state)

Since 0.16.0.

Key the left/right mirror of a 3D clip's pose at a time: swap both sides, or copy one side onto the other (bones are paired by canonical name: thigh_l <-> thigh_r).

Capabilities: read, writeProject

Samples the clip at `time`, mirrors the pose across the character's mid plane and writes it as keys at `to` (default `time`) for every bone the clip animates: `from` "swap" (default) puts each side's pose on the other side and mirrors the bones with no side (spine, head, root) in place; "left" copies the left side onto the right bones; "right" the other way. A mirrored rotation keeps pitch and flips yaw and roll (a quaternion (x, y, z, w) becomes (x, -y, -z, w)); a translation flips x. Only channels the clip has a track for are keyed. `rig` defaults to the clip's own. Use it to build the second half of a cycle from the first. Result: the clip summary plus {time, from, keys, bones, undo}. Example: {"path":"anim/hero_walk.anim.json","time":0,"to":0.5} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `time` | number | yes | Seconds into the clip: the pose to mirror. |
| `to` | number | no | Where to key the mirrored pose (default: `time`). |
| `from` | string ["swap","left","right"] | no | swap (default), left or right: which side's pose is copied. |
| `interp` | string | no | Interpolation of the new keys (default: what an existing key has, else linear). |

## `anim3d.motion_db` (modifies state)

Since 0.70.0.

Build the motion database of a set of 3D clips (one row of 27 features per frame, mirrored copies too) and list the speeds and turns it has no clip for.

Capabilities: read, writeProject

Samples every clip at `fps` (30) and writes `*.motiondb.json` (format factoria.motiondb/1): for each frame the character's future path at 0.2, 0.4 and 0.6 s, the feet (position and velocity) and the hip velocity, all in the root's own space, plus `scale`, the spread of every dimension. `mirror` (default true) adds every frame mirrored left to right. Result: `rows`, `clips`, and `holes`: the standard speeds and in-place turns with no rows, each with the ready `generate` arguments for anim3d.generate. Refuses to replace a file unless `overwrite`. Deterministic. Details and example: docs/animation/ANIMATION_3D_MOTION.md, "Motion database".

A clip that stays in place but names a groundSpeed (every generated walk and run) travels at that speed; a clip whose root moves keeps its own motion. Mirroring assumes a symmetric rig, as rig.bake makes. Every row is tagged with the clip's generator kind, its file name, loop or once, and `tags`. Each clip's content hash is recorded, so anim3d.motion_db_info and project.validate say when a clip changed after the database was built. Holes: speeds 0, 1.4, 3 and 5 m/s, in-place turns of +-45, +-90 and +-180 deg, plus start and stop transitions, which no generator makes (`note` says what to do). The recipe is recorded, so assets.regenerate makes it again. Example: {"clips":["anim/hero_walk.anim.json","anim/hero_run.anim.json"],"rig":"assets/models/hero.rig.glb"} The result carries `undo`: {command: "anim3d.restore", args} puts the previous database file back (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `clips` | array | yes | The 3D clips the database is made from, each once. |
| `rig` | string | yes | The baked rig the clips were made for: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `out` | string | no | Where to write the database (ending in .motiondb.json; default anim/<rig name>.motiondb.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `mirror` | boolean | no | Add every frame mirrored left to right too (default true). |
| `tags` | array | no | Tags added to every row (the matcher can filter by tag). |
| `fps` | number | no | Rows per second of clip (default 30, the rate the format is made for). |
| `overwrite` | boolean | no | Replace the database at `out` if it exists. |

## `anim3d.motion_db_info`

Since 0.70.0.

List the motion databases of the project, or one's clips, holes and whether a clip changed since it was built.

Capabilities: read

Without `path`: the *.motiondb.json files. With it: the rig, the rate, the rows, each clip with its `state` (current, changed, missing or unreadable: the content hash recorded at build time against the clip file now; `stale` is true when any is not current), `scale` and the `holes` as anim3d.motion_db reports them. Nothing is written. Example: {"path":"anim/hero.motiondb.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The motion database (ending in .motiondb.json), project-relative; omit it to list them. Path the command reads. |

## `anim3d.move_keys` (modifies state)

Since 0.16.0.

Move keys of a 3D clip in time by dt seconds (a dopesheet drag); a moved key replaces the key it lands on.

Capabilities: read, writeProject

`keys` selects keys as [{bone, channel?, target?, t}] (`target` for a weights key); each moves to t + dt (rounded to 0.1 ms). A key may not leave the clip: before 0 is an error, past the duration is an error unless `extendDuration`. Two moved keys of one track landing on the same time is an error; a moved key replaces an unselected key at its new time. Bezier keys get smooth tangents again. Result: the clip summary plus {moved, dt, undo}. Example: {"path":"anim/hero_walk.anim.json","keys":[{"bone":"thigh_l","t":0.5}],"dt":0.05} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes | The keys, each {bone, channel (default rotation), target (weights keys), t}. |
| `dt` | number | yes | Seconds to move by (negative = earlier). |
| `extendDuration` | boolean | no | Lengthen the clip when a key moves past its end. |

## `anim3d.pose` (modifies state)

Since 0.48.0.

Key a named pose (head_down, arms_up, crouch, wings_open...) into a 3D clip at a time.

Capabilities: read, writeProject

Makes the pose from the rig's own proportions and keys the bones it touches at `at` (rotations, and the root's translation for a crouch); other bones and other times are left alone. `side` (l default, or r) picks the arm of the one-sided poses. `amount` (0..1, default 1) blends from the pose the clip has at `at` towards the named one. The pose `rest` puts back every channel the clip animates. `rig` defaults to the clip's own. An unknown pose or one the rig's template cannot do is refused with the poses it can; anim3d.poses lists them. Result: the clip summary plus {pose, at, amount, keys, bones, undo}. Example: {"path":"anim/hero_wave.anim.json","pose":"arm_up","at":0.4,"side":"r"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was, which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `pose` | string | yes | The pose name: see anim3d.poses. |
| `at` | number | yes | Seconds into the clip where the pose is keyed. |
| `side` | string ["l","r"] | no | Which arm the one-sided poses use (default l). |
| `amount` | number | no | Blend from the clip's current pose, 0 to 1 (default 1). |

## `anim3d.poses`

Since 0.48.0.

List the named poses (head_down, arms_up, crouch, wings_open...) and which of them a rig can be given.

Capabilities: read

For each pose of the catalog: its doc, the rig templates it is made for, whether it takes a `side`, and for this rig `available` with the bones it keys, or `why` it cannot be made (a missing bone, another template) and a `hint` with the poses it can be given. Nothing is written. Key one into a clip with anim3d.pose. Example: {"rig":"assets/models/hero.rig.glb"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |

## `anim3d.preview` (modifies state)

Since 0.16.0.

Draw a 3D bone clip as a filmstrip: the baked rig posed at evenly spaced times, shaded, on a ground grid, with the feet that are on the ground marked; returns the PNG.

Capabilities: read, state

The way to SEE a clip without a window. It poses the rig's skin with the clip at `frames` times (a looping clip does not repeat its first pose at the end) and draws each with the software renderer of model.preview (no graphics device, the same pixels on every machine), all framed the same way so the motion reads across the strip. Under each pose: its time and the bones the clip's contacts say are on the ground. The mesh is skinned with the vertex weights stored in the .glb (rigid per bone as rig.bake writes them). `yaw` picks the side (default -70: from the character's right and a little in front); `yaws` (a list, e.g. [-70, 0, 90]) draws one row of poses per side in one sheet, which is how a pose is checked from several angles at once; the picture is returned as $image in a temporary file, pass `out` (a .png) to keep it. Nothing in the project changes otherwise. `springs` draws the chains the rig marks (rig.add_chain, the tail and chain templates) swung by the spring simulation of the SpringBones component instead of straight, so hair, a tail or a cape can be judged without a game. Example: {"path":"anim/hero_walk.anim.json","rig":"assets/models/hero.rig.glb","frames":8}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command reads. |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `frames` | number | no | How many poses, 2 to 12 (default 8), evenly spaced over the clip. |
| `cell` | number | no | Pixels per side of each pose (default 200). |
| `yaw` | number | no | The side to look from in degrees: 0 the front (+Z), 90 the character's left (+X), -90 its right (default -70). |
| `yaws` | array | no | Several sides in one sheet: one row of `frames` poses per angle (instead of `yaw`), at most 6 angles and 48 poses. Example [-70, 0, 90]. |
| `pitch` | number | no | Degrees above the horizon (default 10). |
| `springs` | any | no | true, or an object with the values of a SpringBones component, draws the spring chains of the model (hair, a tail, a cape) swung by the engine's own simulation instead of straight: it runs at 1/60 s from time 0 through the last pose (at most 7200 steps) and each pose shows the chains at that moment. Left out or false: the animated poses only. |
| `out` | string | no | Keep the picture as a PNG at this project-relative path (needs the writeProject capability). Left out, it is a temporary file under .factoria/. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace the file at `out` if it exists. |

## `anim3d.remove_event` (modifies state)

Since 0.16.0.

Remove an event from a 3D clip.

Capabilities: read, writeProject

`event` is the event's index in the clip's events, or {t, name?}. Result: the clip summary plus {removed, undo}. Example: {"path":"anim/hero_walk.anim.json","event":0} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `event` | any | yes | The event: its index in the clip's events, or {t, name?}. |

## `anim3d.remove_keys` (modifies state)

Since 0.16.0.

Delete keys of a 3D clip by bone, channel and time; a track left with no key goes away.

Capabilities: read, writeProject

`keys` selects keys as [{bone, channel?, target?, t}] (anim3d.info lists the tracks; a time within 1 ms matches). Result: the clip summary plus {removed, tracksRemoved, undo}. Example: {"path":"anim/hero_walk.anim.json","keys":[{"bone":"thigh_l","t":0.5}]} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes | The keys, each {bone, channel (default rotation), target (weights keys), t}. |

## `anim3d.remove_track` (modifies state)

Since 0.16.0.

Remove the tracks of one bone from a 3D clip (all its channels, or the one in `channel`; a weights track by `target`).

Capabilities: read, writeProject

The clip is checked with the loader's rules and written in canonical form. A bone with no track is an error that lists the bones that have one. Example: {"path":"anim/hero_walk.anim.json","bone":"hand_l"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `bone` | string | yes | The bone whose track to remove. |
| `channel` | string ["rotation","translation","scale","weights"] | no | Which channel of the bone (default rotation). weights drives one morph target (blend shape) of the mesh node `bone`: it needs `target`, and each key's value is one number. |
| `target` | string | no | weights channel only: the morph target the track drives, as MorphWeights.names spells it ("smile"). One track per target; remove_track without it removes every weights track of the node. |

## `anim3d.restore` (modifies state)

Since 0.16.0.

Put a 3D clip file back to a whole document, or delete it: the undo and redo of the anim3d.* edits.

Capabilities: read, writeProject

Every writing anim3d.* command returns `undo` = {command: "anim3d.restore", args: {path, clip, provenance}} (anim3d.blend_space returns `undos`, one per file); calling it writes `clip` (the whole previous document, checked with the loader's rules) or, when `clip` is null, deletes the file and its record in assets.json (the undo of a command that created it). `provenance` is the record the clip had in assets.json (the recipe included): restoring writes it back exactly (it needs `origin` and `date`), null removes it; with `clip: null` it is ignored (the record is removed with the file); without it a restore keeps the record the usual way. The manifest is checked first. Its own result carries the `undo` that goes forward again (redo). Example: {"path":"anim/hero_walk.anim.json","clip":null} A path ending in .motiondb.json puts back a motion database (anim3d.motion_db's undo) the same way: `clip` is the whole database document; one ending in .animgraph.json puts back an animation graph (anim3d.blend_space, anim3d.sync_markers), which has no record in assets.json and of which only `format` is checked.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file (ending in .anim.json), the motion database (.motiondb.json) or the animation graph (.animgraph.json), project-relative. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `clip` | any | yes | The whole clip (or motion database) document to write, or null to delete the file. |
| `provenance` | any | no | The assets.json provenance record to put back as it is (null removes it); the undo of a call returns it. |

## `anim3d.retarget` (modifies state)

Since 0.16.0.

Carry a 3D clip from one baked rig to another (other proportions, a different template) by bone role, index and side; root motion and feet are scaled and planted feet stay planted.

Capabilities: read, writeProject

Bones are matched by (role, index, side). Rotations are copied (every rig.bake bone rests with an identity rotation); between two humanoids whose arms or legs rest in another direction (T-pose against A-pose), `matchRest` (default) turns arm_upper, arm_lower, thigh and shin so that they point where the source's point (the hand follows, the foot stays flat; a difference under 1 degree is none) and lists them in `compensated`. A chain with a different bone count keeps its total bend, a bone the target lacks is dropped and listed in `dropped`, a bone the clip does not move rests (a constant turn when `matchRest` needs one). Root translation, ground speed and feet are scaled by the ratio of the leg lengths (hip to ankle) or `scale`; with `plantFeet` (default) the legs the clip has contacts for are solved again with the two-bone solver so planted feet stay planted on the new proportions (`planted`); a foot the new legs cannot reach stretches straight and is reported in `notes`. `from` defaults to the rig recorded in the clip. Result: {path, scale, mapped, dropped, resampled, planted, compensated: [{bone, degrees}], notes}. Example: {"path":"anim/hero_walk.anim.json","to":"assets/models/guard.rig.glb","out":"anim/guard_walk.anim.json"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `from` | string | no | The rig the clip was made for (default: the rig recorded in the clip). Path the command reads. |
| `to` | string | yes | The rig to carry the clip to. Path the command reads. |
| `out` | string | yes | Where to write the retargeted clip (ending in .anim.json). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `plantFeet` | boolean | no | Solve the legs with a contact again so planted feet stay planted (default true). |
| `matchRest` | boolean | no | Between humanoids, turn the arms and legs that rest in another direction (T-pose against A-pose) so the motion points the same way; false copies the rotations (default true). |
| `scale` | number | no | Factor for root motion, ground speed and feet; 0 (default) = the ratio of the leg lengths. |
| `fps` | number | no | Keys per second of the legs solved again and of the Euler tracks that `matchRest` resamples (default 30). |
| `overwrite` | boolean | no | Replace the file at `out` if it exists. |

## `anim3d.set_clip` (modifies state)

Since 0.16.0.

Set the duration (cut or retime), loop, ground speed or description of a 3D clip.

Capabilities: read, writeProject

Give any of `duration` (seconds; shorter than the last key or event is refused, and sync markers past the new end are dropped: `droppedMarkers`), `loop`, `groundSpeed` (model units per second the planted feet move back at; 0 = in place) and `doc`. With `stretch` true the new duration retimes the clip instead: keys, events, contacts and markers move in proportion and groundSpeed changes the other way. Result: the clip summary plus {undo}. Example: {"path":"anim/hero_walk.anim.json","duration":1.2,"loop":false} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `duration` | number | no | Length of the clip in seconds. |
| `stretch` | boolean | no | Retime the whole clip to `duration` (faster or slower) instead of cutting or extending it. |
| `loop` | boolean | no | true repeats the clip, false stops on its last pose. |
| `groundSpeed` | number | no | Model units per second the ground moves under the planted feet; 0 = in place. |
| `doc` | string | no | What the clip shows. |

## `anim3d.set_event` (modifies state)

Since 0.16.0.

Move, rename or change the data or the game feel actions of an event of a 3D clip.

Capabilities: read, writeProject

`event` is the event's index in the clip's events, or {t, name?} (name needed when two events share the time). Give any of `t` (move it), `name`, `data` (an empty object or null clears it) and `feel` (an action or an array that REPLACES the event's; null or [] removes them). Events stay sorted by t. Result: the clip summary plus {undo}. Example: {"path":"anim/hero_walk.anim.json","event":{"t":0.2,"name":"footstep"},"t":0.25} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `event` | any | yes | The event: its index in the clip's events, or {t, name?}. |
| `t` | number | no | The new time in seconds. |
| `name` | string | no | The new event name. |
| `data` | object | no | The new data (replaces the old). |
| `feel` | any | no | Game feel action(s) to run, each {action: shake\|hitStop\|flash\|knockback\|push\|squash\|spawn\|sound, ...options}; on set_event they replace the old ones, null or [] removes them. |
| `extendDuration` | boolean | no | Lengthen the clip when t is past its end. |

## `anim3d.set_interp` (modifies state)

Since 0.16.0.

Set how selected keys of a 3D clip reach the next key: linear, step, bezier or an easing (the M42 curves).

Capabilities: read, writeProject

`keys` selects keys as [{bone, channel?, target?, t}]; `interp` is linear, step, bezier (smooth tangents through the neighbours) or an easing name (quadIn, quadOut, quadInOut, backOut, elasticOut... as tween()). A quaternion clip takes linear, step or an easing. Result: the clip summary plus {changed, interp, undo}. Example: {"path":"anim/hero_walk.anim.json","keys":[{"bone":"thigh_l","t":0.5}],"interp":"quadInOut"} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `keys` | array | yes | The keys, each {bone, channel (default rotation), target (weights keys), t}. |
| `interp` | string | yes | linear, step, bezier or an easing name. |

## `anim3d.set_keys` (modifies state)

Since 0.16.0.

Add or replace keys of one bone's track in a 3D clip (rotation as euler degrees or quaternion, translation, scale, or the weight of a morph target); a key at the time of an existing one replaces it.

Capabilities: read, writeProject

Edits one track (`bone` + `channel`, made when it does not exist; a `weights` track is `bone` = the node that carries the mesh + `target` = the morph target, each key's `value` one number such as 0.8): each key is {t, value, interp, in, out} as in the file (schemas/anim3d.schema.json). `value` is [x, y, z] (rotation: pitch, yaw, roll degrees; translation: an offset from the rest position in the parent's frame, model units; scale: a multiplier) or [x, y, z, w] for a quaternion clip. `interp` is linear (default), step, bezier or an easing name (quadInOut, backOut...). Keys within 0.1 ms of an existing key replace it; the rest are added; keys end up in time order. `duration` sets the length of the clip (a key later than it is an error). `rig` (optional) checks that the bone exists in that rig (with 'did you mean'). The whole clip is checked with the loader's rules and nothing is written if it is wrong. The file is written in canonical form. Example: {"path":"anim/hero_wave.anim.json","bone":"arm_upper_l","keys":[{"t":0,"value":[0,0,0]},{"t":0.4,"value":[0,0,150],"interp":"quadOut"}]} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `bone` | string | yes | Canonical bone name: role[_index][_side], e.g. "spine_1", "thigh_l", "root". |
| `channel` | string ["rotation","translation","scale","weights"] | no | Which channel of the bone (default rotation). weights drives one morph target (blend shape) of the mesh node `bone`: it needs `target`, and each key's value is one number. |
| `target` | string | no | weights channel only: the morph target the track drives, as MorphWeights.names spells it ("smile"). One track per target; remove_track without it removes every weights track of the node. |
| `keys` | array | yes | [{t, value, interp?, in?, out?}]: seconds from the start and the value (3 numbers, 4 for a quaternion, one number for a weights track). |
| `duration` | number | no | Set the clip's length in seconds (it must reach the last key). |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |

## `anim3d.sync_markers` (modifies state)

Since 0.78.0.

Find or set the sync markers (footL, footR: when each foot lands) that keep the clips of a synced blend in step.

Capabilities: read, writeProject

Marks a 3D clip file, or one animation of a skinned .glb (`clip`). Without `markers` they come from the clip's foot contacts, or are detected from the motion when it has none (or with detect: true). Result: `markerList`, `source` (given, contacts, detected), `confidence` (high, medium, low) with `reasons`, `contactList`, `written`. Docs: docs/animation/ANIMATION_3D_BLEND.md.

Found markers replace only those of `limbs` (default ["foot"]: footL and footR; "hand" gives handL and handR) and keep the others; `markers` replaces the whole list ([] removes it, so the contacts stand for the feet again). Detection sees the feet and the fore legs of a quadruped, with `contactHeight`, `contactSpeed` and `minContactTime` as in anim3d.clean; when it finds nothing, nothing is written. A .glb is never edited: the result has `block`, the {"markers":{clip:[...]}} of a graph file, and with `graph` it is written into that file. dryRun: true only reports. Example: {"path":"anim/hero_walk.anim.json"} The result carries `undo`: {command: "anim3d.restore", args} puts the file back as it was, which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | A 3D clip (.anim.json) or a skinned .glb with `clip`. Project-relative. Path the command reads. |
| `clip` | string | no | The name of the glTF animation (only with a .glb as `path`). |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `markers` | array | no | Markers by hand, [{name, time in seconds}]; [] removes them. |
| `limbs` | array | no | Rig roles to mark (default ["foot"]). |
| `detect` | boolean | no | Ignore the clip's contacts and find the plants in the motion. |
| `contactHeight` | number | no | Model units from its lowest height within which a foot is on the ground (default 0.03). |
| `contactSpeed` | number | no | Fastest a planted foot may move relative to the ground, units per second (default 0.3). |
| `minContactTime` | number | no | Seconds a foot must stay down to count as a contact (default 0.1). |
| `graph` | string | no | With a .glb: the .animgraph.json that gets the markers. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `dryRun` | boolean | no | Report only, write nothing. |

## `ik3d.check`

Since 0.16.0.

Check the `solvers` of an IK3D component against a baked rig: types, keys, number ranges, bone names ('did you mean') and chains (root -> mid -> end).

Capabilities: read

The same check project.validate runs on every IK3D in a scene, available before the scene exists. Each problem has a JSON pointer into `solvers` ("/2/root"), what is wrong and how to fix it. The result also lists the rig's bones. Nothing is written. Example: {"rig":"assets/models/hero.rig.glb","solvers":[{"type":"lookAt","bone":"head","target":"player"},{"type":"foot","thigh":"thigh_l","shin":"shin_l","foot":"foot_l"}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `solvers` | array | yes | The solvers as an IK3D component holds them. |

## `ik3d.key` (modifies state)

Since 0.16.0.

Solve a 3D IK solver (two-bone with pole, or look-at) on a clip's pose at a time and key the bones it moved: the way an IK handle poses a chain.

Capabilities: read, writeProject

Poses the rig with the clip at `time`, runs `solver` (one entry of IK3D.solvers with [x, y, z] targets in the model's space, as ik3d.solve) and writes rotation keys at that time for every bone the solver changed (translation for a foot solver that lowers the pelvis). The keys are ordinary ones: anim3d.set_keys, anim3d.move_keys and the Animation panel edit them. Result: the clip summary plus {time, keyed: [{bone, channel}], solved (as ik3d.solve), undo}. An error says the solver changed nothing when the pose already satisfied it. Example: {"path":"anim/hero_wave.anim.json","time":0.4,"solver":{"type":"twoBone","root":"arm_upper_r","mid":"arm_lower_r","end":"hand_r","target":[-0.4,1.5,0.4],"pole":[-0.5,1.2,-0.5]}} The result carries `undo`: {command: "anim3d.restore", args} puts the whole clip file back as it was (or deletes a file this call created), which is how the editor undoes it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The 3D clip file, project-relative, ending in .anim.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `rig` | string | no | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `time` | number | yes | Seconds into the clip to key. |
| `solver` | object | yes | One IK3D solver with fixed [x, y, z] targets (twoBone, lookAt or foot). |
| `interp` | string | no | Interpolation of the new keys (default: what an existing key has, else linear). |
| `groundHeight` | number | no | Height of the flat ground a foot solver stands on (default 0). |

## `ik3d.solve`

Since 0.16.0.

Run one IK3D solver offline on a baked rig (its rest pose, or a clip's pose at a time) and report whether it reached, the error and where the bones ended up.

Capabilities: read

`solver` is one entry of IK3D.solvers whose targets are positions [x, y, z] in the model's space (an entity target is an error: there is no scene). twoBone moves root, mid and end so the end reaches `target` bending towards `pole`; lookAt aims `bone` within its yaw and pitch limits; foot puts the ankle at the height of a flat ground at `groundHeight` over where it is. Result: for a limb {reached, error, target, bones: [{bone, head}]}, for lookAt {clamped, yaw, pitch, aim}. Use it to find a target the limb can reach and limits that look right. Nothing is written. Example: {"rig":"assets/models/hero.rig.glb","solver":{"type":"twoBone","root":"arm_upper_r","mid":"arm_lower_r","end":"hand_r","target":[-0.4,1.3,0.5]}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rig` | string | yes | The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative. Path the command reads. |
| `solver` | object | yes | One IK3D solver with fixed [x, y, z] targets. |
| `clip` | string | no | A 3D clip to pose the rig with first (default: the rest pose). Path the command reads. |
| `time` | number | no | Seconds into `clip` (default 0). |
| `groundHeight` | number | no | Height of the flat ground a foot solver stands on (default 0). |

## `timeline.add_item` (modifies state)

Since 0.52.0.

Add an item to a track that has items (card, fade, sound, music, event, command, animation).

Capabilities: read, writeProject

`item` is {at, ...} with the keys of the track's kind: card {at, duration, text | words, style?, position?, fadeIn?, fadeOut?}; fade {at, duration, color?, from?, to?}; sound {at, sound, volume?, bus?}; music {at, music, volume?, fadeIn?, fadeOut?, duration?}; event {at, name, data?}; command {at, command, args?} (a command from the allowed list: feel.shake, feel.fade, vfx.play, ui.caption, ...); animation {at, clip, entity?, speed?, loop?}. The items stay sorted by `at`; fades and music of one track may not overlap (use a second track). An item that ends after the duration is refused unless `extendDuration`. Result: {path, track, item (its index after sorting), undo}. Example: timeline.add_item {"path":"assets/timelines/trailer.timeline.json","track":"titles","item":{"at":8,"duration":3,"text":"Find the light"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `item` | object | yes | The item: {at, ...} with the keys of the track's kind. |
| `extendDuration` | boolean | no | Raise the duration when the item ends after it. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.add_track` (modifies state)

Since 0.52.0.

Add a track to a timeline: a property track (keys) or a track of items (cards, fades, sounds...).

Capabilities: read, writeProject

`kind` is property, animation, card, fade, sound, music, event or command. A property track animates ONE field: give `entity` (an entity id, or names below the entity with the Timeline joined with '/'; "" or none = the Timeline's own entity), `component`, `field` ("position", "rotation.z", "orthoSize") and `keys` [{t, value, interp?}]; a camera move is a property track on the camera entity. The other kinds take `items` (see timeline.add_item for the keys of each kind) and an `entity` only for animation tracks. `name` must be unique (default: the kind and its index, "card2"). The track goes at the end, or at `index`; the unnamed tracks that move up keep the name they had (it is written into the file and listed in `pinnedNames`), and an unnamed new track whose kind + index is such a name gets the first free kind + number. Result: {path, track (index), name, pinnedNames, undo}. Example: timeline.add_track {"path":"assets/timelines/trailer.timeline.json","kind":"card","name":"titles","items":[{"at":2,"duration":4,"text":"Coming 2027","fadeIn":1,"fadeOut":1}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string ["property","animation","card","fade","sound","music","event","command"] | yes | What the track holds. |
| `name` | string | no | Unique name; commands and the editor find the track by it. |
| `muted` | boolean | no | A muted track does nothing and stays in the file. |
| `entity` | string | no | property, animation: the entity (id, or names joined with '/' below the entity with the Timeline; "" = the Timeline's own). |
| `component` | string | no | property: the reflected component, e.g. Transform or Camera. |
| `field` | string | no | property: the field with an optional channel: "position", "rotation.z", "color.a". |
| `keys` | array | no | property: [{t, value, interp?, in?, out?}]. |
| `items` | array | no | every other kind: the items [{at, ...}]; see timeline.add_item. |
| `index` | integer | no | Where to put the track among the others (default: the end). Track order is the stacking order of fades. |
| `extendDuration` | boolean | no | Raise the duration to fit the keys and items. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `timeline.check`

Since 0.52.0.

Read a timeline file and list every problem, with its JSON pointer and the fix.

Capabilities: read

Returns {ok, path, duration, tracks: [{index, name, kind, count}], errors: [{pointer, message, fix}], warnings: [...], entities}. The errors are everything the game's parser refuses (a typo with its "did you mean", a command outside the allowed list, overlapping fades or music, an item that ends after the duration), a sound, music or font file that is not in the project, and an entity that does not resolve. Entities are checked in a scene: `scene` (a project path; default the scene that is loaded) and the entity that plays the file: `root` (an entity id), else the first entity whose Timeline.path is this file (compared as project paths, ./ and backslashes ignored, or as the same file on disk). A file that does not exist is refused with a did-you-mean. `ok` says whether the FILE is valid; `entities.checked` says whether the entities were checked at all: with no scene loaded and no `scene`, or no entity that plays the file, `entities` is `{checked:false, reason}` and only the file is checked, so ok:true then does not mean the entities resolve. Read-only. Example: timeline.check {"path":"assets/timelines/trailer.timeline.json","scene":"scenes/main.scene.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project path of the timeline, e.g. "assets/timelines/trailer.timeline.json". Path the command reads. |
| `scene` | string | no | Project path of the scene to check the entities against (default: the loaded scene). Path the command reads. |
| `root` | string | no | Id of the entity that has the Timeline (default: the first Timeline whose path is this file). |

## `timeline.create` (modifies state)

Since 0.52.0.

Write a new timeline file (*.timeline.json).

Capabilities: read, writeProject

Creates the file with `duration` seconds and optionally its `tracks`, `markers` and `doc`, in the format of docs/animation/ANIMATION_TIMELINE.md (schemas/timeline.schema.json). Everything is checked with the game's own parser and nothing is written if it is wrong (errors name the JSON pointer and the fix). It refuses to replace a file unless `overwrite` is true. Result: {path, duration, tracks, undo} where `undo` is {command, args} that puts the file back (or deletes the new file); run it with timeline.restore. Then add tracks with timeline.add_track. Example: timeline.create {"path":"assets/timelines/trailer.timeline.json","duration":30}

| Argument | Type | Required | Description |
|---|---|---|---|
| `duration` | number | yes | Length of the timeline in seconds. |
| `doc` | string | no | What the timeline is and where the game plays it. |
| `tracks` | array | no | Tracks as in the file format; none = an empty timeline to fill with timeline.add_track. |
| `markers` | array | no | Named moments [{t, name}]. |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `timeline.move_keys` (modifies state)

Since 0.52.0.

Move and scale a selection of keys of a property track in time.

Capabilities: read, writeProject

`times` selects keys by their time (default: every key). Each selected key goes to `pivot + (t - pivot) * scale + offset` (scale first, about `pivot`; the default pivot is the earliest selected key, scale 1, offset 0). Keys that are not selected stay. Refused (nothing written) when a key would land on another key, before 0 or after the duration (unless `extendDuration`). Result: {path, track, moved, keys: [{from, to}], undo}. Example: timeline.move_keys {"path":"assets/timelines/trailer.timeline.json","track":"camera","offset":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `times` | array | no | Times of the keys to move (default: all of the track). |
| `offset` | number | no | Seconds added after scaling (negative moves earlier). Default 0. |
| `scale` | number | no | Time scale about the pivot: 2 doubles the spacing, 0.5 halves it. Default 1. |
| `pivot` | number | no | Seconds the scale is about (default: the earliest selected key). |
| `extendDuration` | boolean | no | Raise the duration when a key moves past it. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.remove_item` (modifies state)

Since 0.52.0.

Remove an item from a track.

Capabilities: read, writeProject

`item` is its index in the track's `items` (sorted by `at`). Result: {path, track, removed (the item as it was), undo}. Example: timeline.remove_item {"path":"assets/timelines/trailer.timeline.json","track":"titles","item":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `item` | integer | yes | Index of the item in the track's items. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.remove_keys` (modifies state)

Since 0.52.0.

Remove keys of a property track by time.

Capabilities: read, writeProject

`times` lists the times of the keys to remove (a key within 0.0001 s counts); a time with no key is refused and the keys that exist are listed. A property track must keep at least one key: remove the track instead. Result: {path, track, removed, undo}. Example: timeline.remove_keys {"path":"assets/timelines/trailer.timeline.json","track":"camera","times":[5]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `times` | array | yes | Times (seconds) of the keys to remove. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.remove_track` (modifies state)

Since 0.52.0.

Remove a whole track (all its keys or items) from a timeline.

Capabilities: read, writeProject

`track` is the track's name or index. The unnamed tracks after it keep the name they had (kind + old index): it is written into the file and listed in `pinnedNames`. Result: {path, removed (the track as it was), pinnedNames, undo}. Example: timeline.remove_track {"path":"assets/timelines/trailer.timeline.json","track":"titles"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.restore` (modifies state)

Since 0.52.0.

Put a timeline file back to a whole document, or delete it: the undo and redo of the timeline.* edits.

Capabilities: read, writeProject

Every editing command returns `undo` = {command: "timeline.restore", args: {path, timeline}}; calling it writes `timeline` (the whole previous document, checked like any timeline) or, when `timeline` is null, deletes the file (the undo of timeline.create). Its own result carries the `undo` that goes forward again (redo). Example: timeline.restore {"path":"assets/timelines/trailer.timeline.json","timeline":null}

| Argument | Type | Required | Description |
|---|---|---|---|
| `timeline` | any | yes | The whole timeline document to write, or null to delete the file. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `timeline.set` (modifies state)

Since 0.52.0.

Set the duration, description or markers of a timeline.

Capabilities: read, writeProject

Give any of `duration` (seconds), `doc` and `markers` (the WHOLE list of {t, name}, replacing the old one). A duration shorter than the last key, item, card or fade is refused with the pointer of the one that no longer fits (move it with timeline.move_keys / timeline.set_item first). Result: {path, duration, tracks, undo}. Example: timeline.set {"path":"assets/timelines/trailer.timeline.json","duration":45,"markers":[{"t":12,"name":"drop"}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `duration` | number | no | Length of the timeline in seconds. |
| `doc` | string | no | What the timeline is. |
| `markers` | array | no | The whole list of markers [{t, name}]. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `timeline.set_item` (modifies state)

Since 0.52.0.

Change keys of an item (move it, change its text, volume, fade...).

Capabilities: read, writeProject

`item` is its index in the track's `items` (sorted by `at`), `set` the keys to change: a value replaces the key, null removes it (back to its default). Changing `at` moves the item and re-sorts the track, so the result says its new index. The result is checked like the whole file: refused with the pointer when it would be invalid. Result: {path, track, item (the new index), undo}. Example: timeline.set_item {"path":"assets/timelines/trailer.timeline.json","track":"titles","item":0,"set":{"at":3,"text":"Coming soon"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `item` | integer | yes | Index of the item in the track's items. |
| `set` | object | yes | Keys to change; null removes a key. |
| `extendDuration` | boolean | no | Raise the duration when the item ends after it. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.set_keys` (modifies state)

Since 0.52.0.

Add or replace keys of a property track.

Capabilities: read, writeProject

Each key is {t, value, interp?, in?, out?}: a key at an existing time REPLACES that key, any other time adds one; the keys stay sorted. Numbers, vectors, colours and angles interpolate (`interp`: linear, step, bezier with in/out tangents, or an easing such as quadOut); bool, int, enum, asset and rect fields only step. A key past the duration is refused unless `extendDuration` is true. The track must exist (timeline.add_track) and be a property track. Result: {path, track, added, replaced, undo}. Example: timeline.set_keys {"path":"assets/timelines/trailer.timeline.json","track":"camera","keys":[{"t":0,"value":[0,0,10]},{"t":10,"value":[20,0,10],"interp":"quadOut"}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `keys` | array | yes |  |
| `extendDuration` | boolean | no | Raise the timeline's duration when a key is later than it. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.set_track` (modifies state)

Since 0.52.0.

Rename, mute, unmute or re-aim a track.

Capabilities: read, writeProject

Give any of `name` (must stay unique), `muted`, `entity` (property and animation tracks; "" = the Timeline's own entity), `component` and `field` (property tracks: the keys stay, so the new field must take their values). Result: {path, track, name, undo}. Example: timeline.set_track {"path":"assets/timelines/trailer.timeline.json","track":"titles","muted":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | no | The new name. |
| `muted` | boolean | no | true: the track does nothing but stays in the file. |
| `entity` | string | no | property, animation: the entity; "" = the Timeline's own. |
| `component` | string | no | property: the component. |
| `field` | string | no | property: the field. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `track` | any | yes | The track: its name ("titles") or its index in `tracks` (0). timeline.check and the file show them. |

## `timeline.snap` (modifies state)

Since 0.52.0.

Move cuts, keys and markers onto the beats, bars, half beats or markers of the music.

Capabilities: read, writeProject

Moves the start (`at`) of the items, the time of the property keys and the markers to the nearest point of a grid, keeping every duration. `to` is "beat", "bar" (the first beat of each bar), "half" (every beat and the middle between two) or "marker" (the timeline's own markers). The grid comes from `music` (a .song.json or a sound, through audio.beats), else from the timeline's first music item. `tracks`, `what` and `tolerance` limit what moves; `dryRun` writes nothing. Nothing is written when an item would end past the duration (unless `extendDuration`), two keys would meet, or the parser would refuse the result. Result: {path, to, dryRun, grid, moved, unchanged, farther, snapped: [{track, what, index, from, to}], undo}. Details: docs/animation/ANIMATION_TIMELINE.md, "Cuts on the beat". Example: timeline.snap {"path":"assets/timelines/trailer.timeline.json","to":"bar","tolerance":0.5}

The music starts at `musicAt` seconds on the timeline (default: the `at` of the first music item that plays that file, else 0); `minBpm`, `maxBpm` and `meter` are audio.beats' for a sound. `tracks` names or indexes (default every track except music tracks); `what` is "items", "keys" and/or "markers" (markers move only when `tracks` is not given, and never with `to` "marker"); what is farther than `tolerance` seconds from the grid stays. A point halfway between two grid points goes to the earlier one. Refused (nothing written): an item or key ending past the duration (unless `extendDuration`), two keys of a track on the same time, overlapping fades or music. `undo` is timeline.restore (null on dryRun or when nothing moved). `grid` is {path, source, bpm, meter, beatCount, barCount, points, musicAt, cached} for beat, bar and half, and {markers, points} (the number of markers) for "marker". The beats of one music file are analysed once and kept while the file and the options stay the same, so a `dryRun` followed by the real snap decodes once.

| Argument | Type | Required | Description |
|---|---|---|---|
| `to` | string ["beat","bar","half","marker"] | yes | What to snap to. |
| `music` | string | no | Project path of the music (.song.json or a sound). Default: the file of the timeline's first music item. |
| `musicAt` | number | no | Seconds on the timeline where the music starts (default: the `at` of the music item that plays it, else 0). |
| `minBpm` | number | no | Sounds only: the slowest tempo to look for (audio.beats). |
| `maxBpm` | number | no | Sounds only: the fastest tempo to look for (audio.beats). |
| `meter` | integer | no | Sounds only: beats per bar for `bar` (audio.beats; default 4, 0 guesses). |
| `tracks` | any | no | Array or null. Tracks to snap, by name or index (default: every track except music tracks). |
| `what` | array | no | What to move (default: items, keys and markers). |
| `tolerance` | number | no | Seconds: what is farther than this from the grid stays where it is. |
| `dryRun` | any | no | Boolean or null (false). Report what would move and write nothing. Default false. |
| `extendDuration` | any | no | Boolean or null (false). Raise the duration when something ends past it. Default false. |
| `path` | string | yes | The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

