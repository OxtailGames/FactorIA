[Back to the index](../README.md)

# Commands: scene

## `anim3d.motion_debug`

Since 0.70.0.

What a MotionMatcher is doing: the wanted and matched paths, the clip and frame, the cost, the last jumps.

Capabilities: read

Describes the MotionMatcher of `entity` in the running world (a scene that has not stepped yet answers `ready: false` with a hint). Result: {entity, position, database, footLock, ready, steps, searches, jumps, rowsVisited, cost: {trajectory, feet, hips, total}, rows, playing: {row, clip, clipIndex, frame, time, duration, mirrored, tags}, desired: {velocity, facing, trajectory: [{t, local: [x, z], world: [x, y, z], facing}]}, matched: {trajectory: [...]}, recentJumps: [{step, from, fromClip, to, toClip, cost, stayCost}], feet: [{foot, contact, pinned, weight, target}]} (numbers rounded to 4 decimals; facing in degrees). `desired` is the path the matcher asks the database for (0.2, 0.4 and 0.6 s ahead, in metres and world space); `matched` is the path of the row now playing, in the entity's heading; `cost` is the last search's weighted cost of the row it chose; `recentJumps` lists the last eight changes of row, oldest first, with what staying on the old row would have cost. `error` or `hint` say why `ready` is false. Example: anim3d.motion_debug {"entity": "hero"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with a MotionMatcher component. |

## `animator.create` (modifies state)

Since 0.78.0.

Write a new animation graph file, and give it to an entity's Animator.

Capabilities: read, writeProject

Writes the .animgraph.json `graph` with the sections given (docs/animation/ANIMATION_GRAPH.md), after the checks of `validate`. With `entity`, its Animator (added if missing) gets `graph`, and the clips its states name are checked. Result: {graph, entity?, changed, revision, warnings?, undo}. `undo` is an animator.restore call. Example: animator.create {"graph": "anim/hero.animgraph.json", "entity": "hero", "params": {"speed": 0}, "states": {"idle": {"clip": "idle"}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | yes | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `params` | object | no | Parameters and their defaults. |
| `states` | object | no | States by name; the first is the start state. |
| `transitions` | array | no | Transitions, tried in order. |
| `layers` | array | no | Layers of a glTF Animator. |
| `masks` | object | no | Named bone masks. |
| `markers` | object | no | Sync markers by clip. |
| `overwrite` | boolean | no | Replace an existing file. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.extract` (modifies state)

Since 0.78.0.

Move an Animator's inline machine to a graph file.

Capabilities: read, writeProject

Writes the .animgraph.json `graph` with the Animator's machine (its file, if it has one, with its own fields on top), points Animator.graph at it and empties the inline fields (a 2D Animator keeps its layers). Result: {entity, graph, changed, revision (of the file), undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | yes | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | yes | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `overwrite` | boolean | no | Replace an existing file. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.get`

Since 0.78.0.

Read an animation graph or an Animator's machine: its parts, revision and problems.

Capabilities: read

Result for `graph`: {graph, revision, params, states, transitions, layers, masks, markers, layout, statePaths, stateCount (of every layer), issues: [{severity, pointer, message, hint}]}. For `entity`: {entity, revision, graph (its file, or ""), kind: skeletal|clips, state, clips, params, states, transitions, layers (its own fields), merged: {params, states, transitions, layers, masks} (what runs), statePaths, stateCount, issues}. With `layer`, `states` and `transitions` are that layer's and `settings` its other keys. The position of a transition in `transitions` is the `index` of animator.set_transition; pass `revision` with it. Example: animator.get {"graph": "anim/hero.animgraph.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command reads. |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |

## `animator.inline` (modifies state)

Since 0.78.0.

Move the graph file of an Animator into its own fields.

Capabilities: read, writeProject

Writes the file's machine, with the Animator's fields on top, into the Animator and clears `graph` (the file stays). Named masks are written out in each layer. Sync markers cannot be inline: refused unless `dropMarkers`. Result: {entity, changed, revision, droppedMarkers?, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `dropMarkers` | boolean | no | Leave the sync markers behind. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.move_layer` (modifies state)

Since 0.78.0.

Change the order of the layers.

Capabilities: read, writeProject

Moves the layer to position `toIndex`. Result: {graph|entity, layer, index, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | yes | A layer's name; empty: the base machine. |
| `toIndex` | integer | yes | Its new position. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.move_transition` (modifies state)

Since 0.78.0.

Move a transition to another position (the order they are tried in).

Capabilities: read, writeProject

Moves the transition at `index` to `toIndex`; `revision` as in animator.remove_transition. Result: {graph|entity, layer?, index (the new one), changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `machine` | string | no | Path of the sub-machine; empty: the top level. |
| `index` | integer | yes | Its position. |
| `toIndex` | integer | yes | Where it goes. |
| `revision` | string | yes | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.remove_layer` (modifies state)

Since 0.78.0.

Remove a layer.

Capabilities: read, writeProject

Result: {graph|entity, layer, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | yes | A layer's name; empty: the base machine. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.remove_param` (modifies state)

Since 0.78.0.

Remove a parameter nothing reads.

Capabilities: read, writeProject

Refused, with the list, while a condition, a speed, a blend space or a layer weight reads it. Result: {graph|entity, name, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `name` | string | yes | The parameter. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.remove_state` (modifies state)

Since 0.78.0.

Remove a state (by path).

Capabilities: read, writeProject

Refused, with the list, while a transition, an `entry` or the start state names it; `force` removes those references too. Result: {graph|entity, layer?, state, removedTransitions, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `state` | string | yes | State path. |
| `force` | boolean | no | Remove what names it too. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.remove_transition` (modifies state)

Since 0.78.0.

Remove the transition at a position.

Capabilities: read, writeProject

`index` is its position in the `transitions` of animator.get and `revision` the one it returned: refused if the graph changed since. Result: {graph|entity, layer?, index, removed, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `machine` | string | no | Path of the sub-machine; empty: the top level. |
| `index` | integer | yes | Its position. |
| `revision` | string | yes | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.rename_state` (modifies state)

Since 0.78.0.

Rename a state and every reference to it in the graph.

Capabilities: read, writeProject

Renames the state at `state` to the name `to` (same machine): from, to and onExit of the transitions of every level, `entry`, the start state and the editor's positions follow. Scripts and scenes that name it are not rewritten: `mentions` lists the files a text search finds. Result: {graph|entity, layer?, state (the new path), references, changed, revision, mentions?, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `state` | string | yes | State path. |
| `to` | string | yes | The new name. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.restore` (modifies state)

Since 0.78.0.

Undo or redo an animator.* edit: put graph files and Animator fields back.

Capabilities: read, writeProject

Takes the `undo.args` of an animator.* command: `files` [{path, text, now}] writes each .animgraph.json whole (text null deletes it; with `now`, the SHA-256 of the text the edit left there or null for no file, a file changed since is a `conflict`), `entities` [{entity, fields}] sets those Animator fields, or [{entity, remove: true}] removes the component. All or nothing. Result: {files, entities, undo (the redo)}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `files` | array | no | [{path, text\|null, now?}], up to 16. |
| `entities` | array | no | [{entity, fields} or {entity, remove}], up to 16. |

## `animator.scrub`

Since 0.78.0.

What an Animator would show in a state at a time: evaluated on a copy, the world does not change.

Capabilities: read

Evaluates the Animator of `entity` in the state `state` (default: the one that plays, else the start state) at `time` seconds, with `values` in place of its parameters. No event fires, nothing moves and the scene stays as it was, so it works in edit mode and in a paused game. The layers that weigh something are posed too. Result for a glTF model: {entity, kind: "skeletal", state, clip, time, values, sources, layers, bones: [{bone, position: [x, y, z]}]} (sources and layers as in animator.state; positions in model space). For 2D clips: {entity, kind: "clips", state, clip, time, tracks: [{path, component, field, value}]}. Example: animator.scrub {"entity": "hero", "state": "locomotion", "time": 0.3, "values": {"speed": 2}, "bones": ["hand_r"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with an Animator. |
| `state` | string | no | A state path of its machine; empty: the one that plays. |
| `time` | number | no | Seconds into the state's clip (it wraps when it loops). |
| `values` | object | no | Parameters to evaluate with, e.g. {"speed": 2}. |
| `bones` | array | no | glTF bones whose position to list. |

## `animator.set` (modifies state)

Since 0.78.0.

Set a parameter of an Animator's state machine, or go to a state.

Capabilities: read, state

Writes the value of a parameter (a number or a boolean) the machine reads at its next step. With `name` "state" and a state path, the machine goes there instead, without a transition. Result: {entity, name, value}. Example: animator.set {"entity": "hero", "name": "speed", "value": 3.5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with an Animator. |
| `name` | string | yes | A parameter of the machine, or "state". |
| `value` | any | yes | A number or boolean; a state path with name "state". |

## `animator.set_layer` (modifies state)

Since 0.78.0.

Add or change a layer.

Capabilities: read, writeProject

`fields` are the keys of the layer (name to rename it, clip|blend|states+transitions, state, mask, weight, mode: override|additive, space: local|model, speed, loop, sync, root): each replaces that key, null removes it. A new layer needs something to play. `index` puts it at that position (later layers cover earlier ones). Result: {graph|entity, layer, index, created, changed, revision, warnings?, undo}. Example: animator.set_layer {"graph": "anim/hero.animgraph.json", "layer": "upper", "fields": {"clip": "aim", "mask": "upperBody"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | yes | A layer's name; empty: the base machine. |
| `fields` | object | no | Keys of the layer. |
| `replace` | boolean | no | `fields` is the whole layer. |
| `index` | integer | no | Position among the layers. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.set_layout` (modifies state)

Since 0.78.0.

Positions of the nodes of a graph's diagram (the runtime ignores them).

Capabilities: read, writeProject

Keeps [x, y] per node under `editor` in the graph file; a node is a state path (also "*", "entry", "exit", with the machine's path before them). null removes one, `replace` drops the others. Exports leave them out. The `revision` does not change. Result: {graph, layer?, changed, revision, undo}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | yes | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `positions` | object | yes | {node: [x, y] \| null} |
| `replace` | boolean | no | Forget the nodes not given. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.set_mask` (modifies state)

Since 0.78.0.

Add, change or remove a named bone mask of a graph file.

Capabilities: read, writeProject

`mask` is {bones, without, children, feather, weights, morphs} or a list of bone names; null removes it (refused while a layer uses it). Result: {graph, name, changed, revision, undo}. Example: animator.set_mask {"graph": "anim/hero.animgraph.json", "name": "upperBody", "mask": {"bones": ["spine"]}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | yes | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The mask. |
| `mask` | any | yes | The mask, or null. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.set_param` (modifies state)

Since 0.78.0.

Declare or change a parameter of a graph.

Capabilities: read, writeProject

Sets the default of the parameter `name` (a number or a boolean; its type follows). Result: {graph|entity, name, changed, revision, warnings?, undo}. Example: animator.set_param {"graph": "anim/hero.animgraph.json", "name": "speed", "value": 0}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `name` | string | yes | The parameter. |
| `value` | any | yes | Its default. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.set_state` (modifies state)

Since 0.78.0.

Add or change a state (by path), also one inside a sub-machine.

Capabilities: read, writeProject

`fields` are the keys of the state (clip, loop, speed, onEnter, onExit, blend, states, transitions, entry, history): each replaces that key, null removes it; `replace` makes `fields` the whole state. The parent states of a path must exist; a state with `states` is a machine. `first` makes it the first of its machine (the start state). Result: {graph|entity, layer?, state, created, changed, revision, warnings?, undo}. Example: animator.set_state {"graph": "anim/hero.animgraph.json", "state": "locomotion/run", "fields": {"clip": "run"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `state` | string | yes | State path, e.g. "attack" or "locomotion/run". |
| `fields` | object | no | Keys of the state; null removes one. |
| `replace` | boolean | no | `fields` is the whole state. |
| `first` | boolean | no | Move it first in its machine. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.set_transition` (modifies state)

Since 0.78.0.

Add a transition, or change the one at a position.

Capabilities: read, writeProject

Without `index` appends a transition made of `fields` (from, to, when, onFinish, fade, sync, exitTime, curve, offset, interrupt, onExit). With `index` (and `revision`) each field replaces that key of it, null removes it; `replace` makes `fields` the whole transition. `machine` is the path of a sub-machine whose transitions are meant. Order matters: the first that holds is taken. Result: {graph|entity, layer?, index, changed, revision, warnings?, undo}. Example: animator.set_transition {"graph": "anim/hero.animgraph.json", "fields": {"from": "idle", "to": "walk", "when": "speed > 0.1", "fade": 0.2}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `graph` | string | no | The .animgraph.json to edit (or `entity`). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `entity` | string | no | Id or name of the entity whose Animator's own fields are edited (or `graph`). |
| `layer` | string | no | A layer's name; empty: the base machine. |
| `fields` | object | yes | Keys of the transition. |
| `machine` | string | no | Path of the sub-machine; empty: the top level. |
| `index` | integer | no | Position of the transition to change. |
| `replace` | boolean | no | `fields` is the whole transition. |
| `revision` | string | no | Refused if the graph changed since this `revision` of animator.get. |
| `dryRun` | boolean | no | Check and answer, write nothing. |

## `animator.state`

Since 0.78.0.

What an Animator is doing now: open states, weights, layers, parameters and its last transitions.

Capabilities: read

Describes the Animator of `entity` in the running world. Result: {entity, kind: skeletal|clips, playing, state, clip, time, speed, graph?, open: [{path, name, history?}] (the states `state` goes through, outermost first), cycles (played since the state was entered), values, triggers, sources: [{clip, time, weight, loop?, fade?: {elapsed, duration}, frozen?, blend?: {phase, clips: [{clip, weight, time}]}}] (bottom first), layers: [{name, mode: override|additive, weight, share, playing, state, clip, sources}], transitions: [{step, layer?, from, to, reason}] (the last 32, oldest first; `step` is the world's frame, `reason` the condition, onFinish, exitTime or `direct`), problem?}. Numbers are rounded to 4 decimals. An Animator that has not stepped yet (a scene in edit mode) has no sources. Example: animator.state {"entity": "hero"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with an Animator. |

## `animator.trigger` (modifies state)

Since 0.78.0.

Fire a trigger of an Animator's state machine for its next step.

Capabilities: read, state

Makes `name` true in the `when` conditions of the next step only (a one-shot input such as "attack"). Result: {entity, name}. Example: animator.trigger {"entity": "hero", "name": "attack"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with an Animator. |
| `name` | string | yes | The name the `when` conditions read. |

## `biomes.create` (modifies state)

Since 0.68.0.

Write a new biome set file (*.biomes.json) from a preset.

Capabilities: read, writeProject

Creates the document that a *.worldmap.json names in its `biomes` field (docs/BIG_WORLDS_WORLDMAP.md, "The *.biomes.json document"): an ordered list of biomes, each a box of height, moisture and latitude with a terrain layer, a tilemap terrain and scatter rules; the first biome that holds a cell wins and the last is the fallback. `preset` is default (ocean, beach, snow, tundra, rock, desert, rainforest, forest, grassland; no scatter rules, add your own to a copy). The preset is checked with the game's own parser and nothing is written if it fails. It refuses to replace a file unless `overwrite` is true; with `dryRun` it only reports what it would write. Result: {path, preset, biomes, written, dryRun}. Then edit the file with fs.edit and run project.validate. Example: biomes.create {"path":"assets/maps/island.biomes.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The biome set file (.biomes.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `preset` | string ["default"] | no | The starting biomes: default. Default "default". |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |
| `dryRun` | boolean | no | Only report what would be written; write nothing. Default false. |

## `bones.create` (modifies state)

Since 0.7.0.

Create a chain of Bone2D entities along points, under a parent.

Capabilities: read, state

`points` are [x, y] positions in the PARENT's local space (at least 2); N points make N-1 bones. Bone 1 is a child of `parent`, placed at the first point and turned to face the second; every later bone is a child of the one before, placed at its tip, with the rotation that turns it toward the next point. Each Bone2D.length is the distance between its two points. `names` (N-1) names them, default prefix_1, prefix_2... (`prefix` default "bone"); two bones may not share a name under one parent, since clip paths and skins find them by name. Pose bones through Transform.rotation.z (clips, IK2D). Result: {parent, bones: [{id, name, length}]}. Example: bones.create {"parent":"hero","points":[[0,40],[0,20],[0,0]],"names":["thigh","shin"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `parent` | string | yes | Entity the first bone is a child of (id or name). |
| `points` | array | yes | Joint positions [x, y] in the parent's local space, from the root of the chain to its tip. |
| `names` | array | no | One name per bone (points - 1). |
| `prefix` | string | no | Name prefix when `names` is not given. Default "bone". |

## `crowd.clear` (modifies state)

Since 0.70.0.

Remove every agent of a Crowd.

Capabilities: read, state

Removes all the agents of the Crowd of `entity`. It does not spawn its `count` again (change `count` or call crowd.spawn for that). Result: {entity, removed}. Example: crowd.clear {"entity": "plaza"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with a Crowd component. |

## `crowd.info`

Since 0.70.0.

What a Crowd is doing: agents, how they are drawn, speed, stuck ones, the grid.

Capabilities: read

Describes the Crowd of `entity`. Result: {agents, full, baked, impostor, culled, meanSpeed, stuck, goals, running, started, grid: {columns, rows, cellSize, blocked}}. `full`, `baked`, `impostor` and `culled` count the agents of each draw tier of the last step (docs/NAVIGATION.md, "Crowds"); `meanSpeed` is in m/s; `stuck` counts the agents that want to move and have not for two seconds; `grid` is the navigation grid built from the static colliders (zeros before the first step). Example: crowd.info {"entity": "plaza"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with a Crowd component. |

## `crowd.set_goal` (modifies state)

Since 0.70.0.

Send a Crowd somewhere else: one goal point or several.

Capabilities: read, state

Sets where the agents of the Crowd of `entity` walk: `goal` [x, y, z] (only x and z count) or `goals`, a list of points (at most 32 count): each agent walks to the one its index picks. It writes the Crowd's `goal` and `goals` fields, so the scene saves them. Give exactly one of `goal` and `goals`. `run` true makes the agents run at the Crowd's maxSpeed (an alarm), false walks again; leave it out to keep how they move. Result: {entity, goals, run}. Example: crowd.set_goal {"entity": "plaza", "goal": [12, 0, -4], "run": true}

A goal outside the Crowd's `bounds` is the nearest cell of the grid. Agents that already stand at their goal walk again when the goals change. A goal the agents cannot reach (walled in) leaves them where they are.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with a Crowd component. |
| `goal` | array | no | One point [x, y, z] in world metres. |
| `goals` | array | no | Several points [[x, y, z], ...]: each agent walks to one. |
| `run` | boolean | no | true: run at maxSpeed; false: walk at speed. Default: unchanged. |

## `crowd.spawn` (modifies state)

Since 0.70.0.

Add agents to a Crowd, inside its spawn area or a box you give.

Capabilities: read, state

Adds `count` agents (default 1) to the Crowd of `entity`, at random places of its `spawnArea` (or of `area`, a box {"min": [x, y, z], "max": [x, y, z]}; only x and z count, they walk on the plane of the spawn area). A Crowd that has not started yet spawns its own `count` first. The Crowd keeps at most 100000 agents, fewer on a graphics preset with a lower maxCrowdAgents: the rest are not spawned and the result says so. Result: {entity, spawned, total, capped, cap}. Example: crowd.spawn {"entity": "plaza", "count": 50}

The agents are not entities: they do not appear in scene.list, and a saved scene keeps only the Crowd component (the agents spawn again, from its `count`, when the scene is loaded). Each new agent's place, phase, speed and tint come from the world's random generator and the Crowd's `seed`, so the same calls on the same frames give the same agents. A place that is blocked by a static collider is drawn again up to 8 times; when the eighth is blocked too, the agent stays there and walks out of it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id or name of an entity with a Crowd component. |
| `count` | integer | no | How many agents to add. Default 1. |
| `area` | object | no | Box {"min": [x, y, z], "max": [x, y, z]} in world metres where the new agents appear; default: the Crowd's spawnArea. |

## `daycycle.create` (modifies state)

Since 0.64.0.

Write a new day cycle file (*.daycycle.json) from a preset.

Capabilities: read, writeProject

Creates the document that a TimeOfDay names in its `cycle` field (docs/OUTDOORS.md, "`*.daycycle.json`"): curves over the 24 hours for the sun and moon light, ambient light, fog and stars, and named events. `preset` is temperate (default: a mild day, sunrise about 6, sunset about 19), desert (a hard bright noon, a clear night full of stars), arctic (a low short-lived sun, dense cold fog) or alien (violet sun, green night, coloured fog). The preset is checked with the game's own parser and nothing is written if it fails. It refuses to replace a file unless `overwrite` is true. Result: {path, preset, curves, events}. Then set TimeOfDay.cycle to the path and read what it gives with timeofday.evaluate; edit the curves with fs.edit and run project.validate. Example: daycycle.create {"path":"assets/cycles/forest.daycycle.json","preset":"temperate"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The day cycle file (.daycycle.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `preset` | string ["temperate","desert","arctic","alien"] | no | The starting curves: temperate, desert, arctic or alien. Default "temperate". |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |

## `footprints.list`

Since 0.64.0.

The prints the Footprints components of the scene have made: the live marks of each, and why a mark would not appear now.

Capabilities: read

Lists, for every entity with Footprints (or only `entity`), the live marks that the engine made for it (docs/outdoors/OUTDOORS_WEATHER.md, "Footprints"): position in world units, whether it is a snow or a mud print, its age in seconds and its opacity now. Result: {weather, ground, count, total, entities:[{entity, ground, reason, count, marks:[{x, y, z, kind, age, opacity}]}]}. Every entity with Footprints is listed, with count 0 when it has no marks. `weather` is false when no Weather drives the world (then there are no marks); `ground` is "snow", "mud" or "dry": what the ground is now for the Weather's snowCover and wetness against the thresholds (minSnow, minWetness) of that entity (the top-level one is the first entity listed). `reason` says why the entity leaves nothing now: "no Weather", "disabled", "no step has run yet", "dry ground" or "no ground" (the last ray found none); null when nothing stops it. `total` counts every mark of the world (cap 256). Read-only. Example: footprints.list {"entity": "hero"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity id or name; only its marks. Default: every entity with Footprints. |

## `level.add_brush` (modifies state)

Since 0.73.0.

Add a brush to a level document.

Capabilities: read, writeProject

The brush fields go beside `path` (kind, mode, position, rotation, size, flip, params, corners, clips, material, faceMaterials, group, tags); every one is optional (a 1 m add box at the origin). `index` is where it goes in the build order (default the end: a subtract brush cuts what comes before it). Numbers are kept to 4 decimals. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {id, index}. Example: level.add_brush {"path":"assets/levels/hall.level.json","position":[0,1,0],"size":[8,2,8]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `id` | string | no | The brush id: 1 to 48 characters of A-Z a-z 0-9 _ - . ; default the next free "b<N>". |
| `name` | any | no | A label of at most 64 characters. |
| `kind` | string ["box","wedge","cylinder","stairs","arch","polygon"] | no | The shape (default box). Wedge: a box with the slope on the +y +z edge; cylinder: sides; stairs: steps; arch: a wall with a doorway; polygon: an outline in params.points extruded by size.y. |
| `mode` | string ["add","subtract"] | no | add builds solid; subtract cuts what the brushes before it in the list made (default add). |
| `position` | array | no | The centre of the bounds in metres, each -100000 to 100000 (default [0, 0, 0]). |
| `rotation` | array | no | [pitch, yaw, roll] in degrees (default [0, 0, 0]). |
| `size` | array | no | The bounds' x, y, z in metres, each 0.01 to 10000 (default [1, 1, 1]); a polygon uses [0, height, 0]. |
| `flip` | any | no | Axes the brush is mirrored along, before the rotation. |
| `params` | any | no | The parameters of the kind: sides (cylinder 3..64), steps (stairs 1..128), segments / openingWidth / openingHeight (arch), points ([[x, z], ...] of a polygon, counter-clockwise). |
| `corners` | any | no | Box and wedge: the offset of each corner from the bounds, e.g. {"+x+y-z": [0, -0.5, 0]}. |
| `clips` | any | no | Planes that cut the brush: [{normal: [x, y, z], offset}] in its local frame; level.clip makes one from a world plane. |
| `material` | string | no | The material slot of every face without its own entry (default "default"). |
| `faceMaterials` | any | no | Per face slot: {"+y": "grass"}; level.set_material edits it. |
| `group` | any | no | The group the brush is in ("" or null: none). |
| `locked` | boolean | no | The editor does not edit a locked brush. |
| `tags` | any | no | At most 16 labels such as "room" or "door". |
| `index` | integer | no | Where the brush goes in the list (default the end). |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.array` (modifies state)

Since 0.73.0.

Repeat brushes with a step.

Capabilities: read, writeProject

Adds `count` copies (1 to 256) of the brushes named by `ids` and/or `group`: copy k is each brush moved by k times `translate`, turned by k times `rotate` around `pivot` (one axis only) and scaled by `scale` to the power k. Copies are added at the end with new ids; `intoGroup` puts them in a group (made if needed). The level may not pass 8192 brushes. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {brushes, count}. Example: level.array {"path":"assets/levels/hall.level.json","ids":["b1"],"count":8,"translate":[0,0.2,1]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ids` | array | no | Ids of the brushes to act on (level.info lists them). |
| `group` | string | no | A group id: every brush of the group and of its child groups is acted on. |
| `count` | integer | yes | How many copies. |
| `translate` | array | no | The step's movement in metres per copy. |
| `rotate` | array | no | The step's turn in degrees per copy: [0, 22.5, 0] for a ring. |
| `scale` | any | no | The step's scale per copy (a positive number or [x, y, z]). |
| `pivot` | array | no | The point the step turns around (default [0, 0, 0]). |
| `intoGroup` | string | no | Put the copies in this group; it is made if it does not exist. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.assemble` (modifies state)

Since 0.71.0.

Build a level from your own room, corridor and junction prefabs that join where their Connectors meet.

Capabilities: read, state

Grows a level from a start piece by joining prefab Connectors (type, size, facing), rejects overlaps with each LevelPiece box, optionally closes loops, caps open ends and places keys, locks and abilities, then creates the pieces in the scene. dryRun only returns the level. level.assemble_start does the same a little per frame.

Measures each prefab once (a scratch copy at position 0 and rotation 0, scale kept), grows the level from the start piece by joining Connectors, and creates one instance per piece with its Transform position and rotation replaced by the placement. Nothing is left behind on an error: a prefab that does not load, has no Connector or cannot be measured names itself and creates nothing. Returns {seed, attempt, attemptSeed (a string), dimensions, start, goal, pieces:[{index, kind, entity, position, rotation, bounds, parent, cap}], connections:[{a:{piece,connector}, b, loop, position, facing, size, lock?}], open, items:[{piece, kind, key|ability, consumable}], mainPath, proof:{solvable, criticalPath, backtracking, optionalRooms, unreachable, traps, problems}, stats, warnings?}. position is the root's place; rotation is the Transform field (2d [0,0,z], 3d [0,y,0] in degrees); bounds is the piece's world box. A connection with `lock` is a door the game has to put (lock: {kind:"key", key, consumable}, {kind:"ability", ability} or {kind:"movement", needJumpHeight, needGap}); items say which piece holds the key or ability. The engine creates no door or key entity: the game does, from these. With keys or abilities in `gates` the level is proved solvable and trap free. Example: level.assemble {"pieces":[{"prefab":"prefabs/room.prefab.json","start":true},{"prefab":"prefabs/hall.prefab.json","passage":true,"weight":3}],"count":{"min":6,"max":10},"seed":7}. A script calls it through the API; the level does not depend on the machine, only on the arguments and the seed.

| Argument | Type | Required | Description |
|---|---|---|---|
| `pieces` | array | yes | The kinds of piece the level is built from, one per prefab: rooms, corridors, corners, junctions, caps. Each prefab has a LevelPiece on its root (the box that rejects overlaps) and Connector children (its openings). The prefab's own root position and rotation are replaced by the placement; its scale is kept and counted. |
| `count` | any | no | How many pieces to grow from the start (the start included, caps not counted): {min, max} (defaults 6 and 12) or one number for both. 1..256. |
| `dimensions` | string ["2d","3d","auto"] | no | 2d turns pieces about Z (x right, y up; the result's rotation is [0,0,degrees]); 3d about Y (forward is -Z; rotation is [0,degrees,0]). auto: 3d when any piece has a 3D box. Default "auto". |
| `rotations` | array | no | The turns a piece may take, in whole degrees. Default [0, 90, 180, 270]. Use [0, 180] to keep pieces upright. |
| `anyAngle` | boolean | no | Turn each piece by whatever aligns the two connectors' facings (diagonal corridors), ignoring `rotations`. Angles are rounded to a hundredth of a degree. Default false. |
| `overlapMargin` | number | no | Two pieces may overlap by up to this much on every axis (world units, -1000..1000). Negative keeps a gap between them. Default 0.01. |
| `match` | object | no | When two connectors join: the same type (or a compatible pair), equal size within a tolerance and facing each other. |
| `loops` | object | no | Rings: two open connectors of two placed pieces that coincide and match can be joined. |
| `capOpen` | boolean | no | Close every open connector a cap piece fits (a piece whose LevelPiece tags hold `capTag`, with one connector). A cap is a dead end: no key, ability or goal goes there. Default false. |
| `capTag` | string | no | The LevelPiece tag that marks a cap piece. Default "cap". |
| `maxOpenConnectors` | integer | no | -1 = any. Otherwise a level with more connectors left open (after caps) is thrown away and the next attempt tried. Default -1. |
| `maxAttempts` | integer | no | Levels tried (each with the next derived seed) before giving up with the reason. Default 16. |
| `maxWork` | integer | no | A safety net on the candidates tested over all attempts. The default is far above normal use; it never depends on the speed of the machine. Default 4000000. |
| `gates` | object | no | Put locks, keys and abilities on the level and prove it can be finished: keys + abilities > 0. The result tells where (connections[].lock, items[]); the game places its own doors and pickups. |
| `seed` | integer | no | Picks the level: the same pieces, arguments and seed always give the same level, on every platform. Default 0. |
| `parent` | string | no | Id of an entity to put the pieces under (their positions are then relative to it). Default: the scene root. |
| `dryRun` | boolean | no | Compute and return the level but create no entity. Default false. |

## `level.assemble_cancel` (modifies state)

Since 0.71.0.

Drop an assembly started with level.assemble_start.

Capabilities: read, state

Idempotent: an unknown job (finished, failed, already cancelled, or dropped by a scene load) answers {cancelled:false}. Nothing was created by a job that is cancelled. Example: level.assemble_cancel {"job":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `job` | integer | yes | The job level.assemble_start returned. |

## `level.assemble_start` (modifies state)

Since 0.71.0.

Check the arguments of level.assemble, measure the prefabs and start an assembly you advance with level.assemble_step.

Capabilities: read, state

Takes exactly the arguments of level.assemble and checks them at once (the same errors, nothing created) and measures every prefab in this call (it loads them), so call it at a loading point: a prefab edited while the job is open is not measured again, the last step instantiates the file as it is then. Returns {job, kinds (the number of piece kinds), dimensions, seed}. Then call level.assemble_step {job} until it answers done: its `result` is what level.assemble returns, and the entities are created at that moment, not before. The level does not depend on how the steps are cut. A job belongs to the scene that started it (a scene load drops it); at most 8 run at once. Scripts do not need this: level.assemble(options) in the script API starts a job and advances it every frame.

Any `work` or `budgetMs` of the steps gives the same level and the same stats.work. Example: level.assemble_start {"pieces":[{"prefab":"prefabs/room.prefab.json","start":true}],"count":{"max":8}}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `pieces` | array | yes | The kinds of piece the level is built from, one per prefab: rooms, corridors, corners, junctions, caps. Each prefab has a LevelPiece on its root (the box that rejects overlaps) and Connector children (its openings). The prefab's own root position and rotation are replaced by the placement; its scale is kept and counted. |
| `count` | any | no | How many pieces to grow from the start (the start included, caps not counted): {min, max} (defaults 6 and 12) or one number for both. 1..256. |
| `dimensions` | string ["2d","3d","auto"] | no | 2d turns pieces about Z (x right, y up; the result's rotation is [0,0,degrees]); 3d about Y (forward is -Z; rotation is [0,degrees,0]). auto: 3d when any piece has a 3D box. Default "auto". |
| `rotations` | array | no | The turns a piece may take, in whole degrees. Default [0, 90, 180, 270]. Use [0, 180] to keep pieces upright. |
| `anyAngle` | boolean | no | Turn each piece by whatever aligns the two connectors' facings (diagonal corridors), ignoring `rotations`. Angles are rounded to a hundredth of a degree. Default false. |
| `overlapMargin` | number | no | Two pieces may overlap by up to this much on every axis (world units, -1000..1000). Negative keeps a gap between them. Default 0.01. |
| `match` | object | no | When two connectors join: the same type (or a compatible pair), equal size within a tolerance and facing each other. |
| `loops` | object | no | Rings: two open connectors of two placed pieces that coincide and match can be joined. |
| `capOpen` | boolean | no | Close every open connector a cap piece fits (a piece whose LevelPiece tags hold `capTag`, with one connector). A cap is a dead end: no key, ability or goal goes there. Default false. |
| `capTag` | string | no | The LevelPiece tag that marks a cap piece. Default "cap". |
| `maxOpenConnectors` | integer | no | -1 = any. Otherwise a level with more connectors left open (after caps) is thrown away and the next attempt tried. Default -1. |
| `maxAttempts` | integer | no | Levels tried (each with the next derived seed) before giving up with the reason. Default 16. |
| `maxWork` | integer | no | A safety net on the candidates tested over all attempts. The default is far above normal use; it never depends on the speed of the machine. Default 4000000. |
| `gates` | object | no | Put locks, keys and abilities on the level and prove it can be finished: keys + abilities > 0. The result tells where (connections[].lock, items[]); the game places its own doors and pickups. |
| `seed` | integer | no | Picks the level: the same pieces, arguments and seed always give the same level, on every platform. Default 0. |
| `parent` | string | no | Id of an entity to put the pieces under (their positions are then relative to it). Default: the scene root. |
| `dryRun` | boolean | no | Compute and return the level but create no entity. Default false. |

## `level.assemble_step` (modifies state)

Since 0.71.0.

Advance an assembly started with level.assemble_start by a bounded amount of work.

Capabilities: read, state

Does at most `work` units (default 200000: candidates tested plus placements, the unit of stats.work) or, instead (never both), `budgetMs`: steps until that many milliseconds have passed (at least one step). Returns {done:false, progress, work, pieces} while it runs, and {done:true, progress:1, work, result} when the level is finished: `result` is what level.assemble returns, and the pieces are created in that call. With `preview` a step that is not done also returns `level`: {pieces, connections, open} as the assembler has them now (the attempt in progress; it can restart with fewer pieces), so a loading screen can draw it growing.

Errors (no level in maxAttempts, maxWork, a prefab that fails to instantiate, the parent gone) end the job and create nothing. A job whose scene was unloaded no longer exists. Example: level.assemble_step {"job":1,"work":50000}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `job` | integer | yes | The job level.assemble_start returned. |
| `work` | integer | no | Units of work to do in this call (stats.work counts the same units; default 200000). Not together with `budgetMs`. |
| `budgetMs` | number | no | Instead of `work` (giving both is an error): step until this many milliseconds have passed (at least one step). How far a job gets in a call then depends on the machine, never the level. |
| `preview` | boolean | no | A step that is not done also returns `level`, the partial level (pieces, connections, open). Costs a pass over the pieces. Default false. |

## `level.check`

Since 0.73.0.

Check a level document for leaks, slivers and unreachable or too tight places before anyone plays it.

Capabilities: read

Folds the brushes of a *.level.json in memory (nothing is written) and measures the solid with the character's body: guides.height / radius / stepHeight / slopeLimit (default 1.8, 0.4, 0.3, 45) and guides.jumpHeight / reach, each overridable by an argument. Groups (`kinds`): leaks, slivers, reach. Not part of project.validate: run it yourself. Example: level.check {"path":"levels/hall.level.json","start":[0,0,0]}

GROUPS: `leaks` (a closed room joined to the outside by a gap narrower than the body: an error with the gap's position, width and the brushes to overlap; a doorway or window as wide as the body is an entrance, not a leak), `slivers` (degenerateFace, thinWall: solid thinner than minThickness, thinGap: a crack between two faces) and `reach` (from the start: the `start` argument, else the centre of a brush tagged spawn or start, else the largest floor at the lowest height; unreachable floor areas of at least 1 square metre, tooTight passages the character does not fit through but a body half as wide and 60 percent as tall does, and startNotOnFloor). A room needs a floor brush: the floor is part of the room. Result: {path, ok (no error findings), settings {height, radius, stepHeight, slopeLimit, jumpHeight, reach, minThickness, voxelSize (the grid cell used: the argument, or radius / 2 raised when the level is big)}, errorCount, warningCount, infoCount, countByKind {kind: count}, findings [{kind leak|degenerateFace|thinWall|thinGap|unreachable|tooTight|startNotOnFloor|skipped, severity error|warning|info, message (what and where), hint (how to fix it), brushes (ids nearest to it, at most 3), position [x, y, z], bounds {min, max}, measure (metres: a gap or wall width, a headroom; square metres for unreachable; square millimetres for degenerateFace), count}], findingCount, triangles, columns, voxels, standingPlaces, reachablePlaces, start (reach only)}. `findings` lists at most 2000 entries, errors first; findingCount counts all. A `skipped` finding says a test did not run in full (a limit was reached) and what to change. Only the first leak of each room is reported; gaps thinner than voxelSize are found by `slivers`, not `leaks`. It is not part of project.validate (it takes seconds on a big level): run it yourself. Errors name the argument with its JSON pointer; a level that does not fold is `failed` and names the brush; a level too big for the grid says which voxelSize to use. Docs: docs/modeling/MODELING_LEVELS.md, "Checking a level".

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The level document, a project path ending in .level.json, e.g. "levels/hall.level.json". Path the command reads. |
| `start` | array | no | Where the character starts, [x, y, z] in level space (default: the centre of a brush tagged spawn or start, else the largest floor that fits at the lowest height). The nearest floor within 1 m is used. |
| `height` | number | no | The character's height in metres (default: guides.height, else 1.8). |
| `radius` | number | no | The character's capsule radius in metres (default: guides.radius, else 0.4). |
| `stepHeight` | number | no | The highest step it walks up, metres (default: guides.stepHeight, else 0.3). |
| `slopeLimit` | number | no | The steepest slope it walks up, degrees (default: guides.slopeLimit, else 45). |
| `jumpHeight` | number | no | The highest ledge it jumps onto, metres (default: guides.jumpHeight, 1.2). |
| `reach` | number | no | The widest gap it jumps across, metres (default: guides.reach, 4). |
| `voxelSize` | number | no | The grid cell in metres, 0.01 to 4 (default: radius / 2, raised when the level is too big for the grid limits). Smaller finds narrower gaps and costs memory and time. |
| `minThickness` | number | no | Solid thinner than this, or a gap narrower, is a sliver, in metres. Default 0.05. |
| `kinds` | array | no | The groups to run (default: all three). |

## `level.check_progression`

Since 0.71.0.

Prove that a level made of tiles can be finished: keys, doors and abilities read from the Tilemap's marks.

Capabilities: read

Reads a Tilemap (tiles that block movement + the progress marks in its `logic` layer: start, goal, keys, doors, abilities) back into rooms, doors and items and PROVES it the way level.generate_progression proves its own levels: an exhaustive search over where the player is, what it holds and which consumable keys it spent. Use it on a level you drew by hand, or edited after generating it. Reads only: nothing is changed. Example: level.check_progression {"scene":"scenes/level1.scene.json","entity":"level"}

Returns {source, entity, width, height, solvable (some route reaches the goal), trapFree (the search ended and found no point of no return: a softlock, a consumable key spent on the wrong door), marks (as applied), start {room, cell [column,row], value}, goal, rooms [{id, x, y, w, h, cells, firstCell, tag?}], edges [{id, from, to, value, lock {key}|{ability}, tag, cellCount, cells}] (one per door or gate between two rooms), items [{id, kind key|ability, key|ability, consumable?, room, cell, value}], problems [{kind, severity, message, hint, cells, cellCount, room?, edge?}], proof (the same object level.generate_progression returns: solvable, exhaustive, route, criticalPath, pickups, backtracking, optionalRooms, optionalAreas, optionalItems, unreachable, traps, problems, statesExplored), unneededItems [{item, cell, message, hint}], notes}. `problems` has the proof's (severity error: blocked_door, trap, unreachable_room, not_proven) and the ones found reading the tiles (severity warning: gate_one_side, gate_no_side, gate_many_sides, unknown_mark, goal_not_behind_a_gate: the start and goal are in one area), each with the cells it is about. HOW THE TILES ARE READ. The walkable cells (not a blocking tile, not a door or gate mark) that touch each other are one room; a run of touching cells with the same door mark is one door, an edge between the two rooms next to it, locked with that key (marks.locks) or ability (marks.abilityGates). Rooms joined by walkable cells that no door crosses are ONE room: a lock in a corridor wider than its mark can be walked around, so it is reported (gate_one_side) and its key shows in unneededItems. Mark every cell across the width of a corridor. Items lie in the room of their cell; the start and goal marks need one room each. A walled-off area with no mark and no door is left out (a note says so). WHAT IT CANNOT SEE. Ledge heights and gap widths are not in the tiles, so an ability gate is passable as soon as the ability is held, whatever it does (give the ability opensLocks or not: both open its gate here); one-way drops are not marked, every passage is two-way; a door on a solid tile is still a door. The numbers of `movement` therefore change nothing in the proof of a tile level, and are accepted so the same arguments as level.generate_progression work. A mark value no role uses is ignored and listed as unknown_mark (a Tilemap.rules layer may use it). Cells are [column, row] from the top-left. Errors name the argument with its JSON pointer; a level that cannot be read (no start, no goal, a mark on a wall, more than 256 rooms, 64 items or 1024 doors) is `invalid_level` and says which cells and what to change. The search stops after maxStates states (a work count, never a clock): exhaustive false and trapFree false then say the level was not proven. Docs: docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "Keys, locks and abilities".

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | no | Project scene file with the level, e.g. "scenes/level1.scene.json". Default: the open world. Path the command reads. |
| `entity` | string | no | The Tilemap: an entity id or name. Default: the only entity with a Tilemap (an error lists them when there are several). |
| `marks` | object | no | The logic values of the marks, as in level.generate_progression: {start, goal, keys:{"1":101}, locks:{"1":201}, abilityItems:{"dash":300}, abilityGates:{"dash":400}}, each 1..65535 and all different. Left out: start 1, goal 2, key k 100 + k, its door 200 + k, the ability at index i of `abilities` 300 + i, its gate 400 + i. |
| `keys` | integer | no | How many key ids the level has: only their default values (100 + k, 200 + k) are reserved. Lower it when your start or goal value equals the default of a key you do not use. Default 32. |
| `abilities` | array | no | The abilities of the level, as in level.generate_progression: [{name, addAirJumps?, dashDistance?, jumpSpeed?, opensLocks?}]. An ability whose gate is marked opens it once held. marks.abilityItems / abilityGates use the names. |
| `movement` | object | no | The game's player numbers, as in level.generate_progression: {tileSize, gravity, runSpeed, jumpSpeed, airJumps, dashDistance}. Read from tiles, a level has no ledge or gap to measure: they are checked for range and do not change the proof. |
| `consumableKeys` | boolean | no | true: a key opens one door and is used up (the proof then also finds a key spent on the wrong door). Default false. |
| `blocking` | array | no | Tile indices that block movement (-1 = an empty cell). Default: the Tilemap's solidTiles. |
| `maxStates` | integer | no | The proof stops after this many states (a work count: the result never depends on the machine). Default 200000. |

## `level.clip` (modifies state)

Since 0.73.0.

Cut a brush with a plane.

Capabilities: read, writeProject

The plane is dot(normal, p) = offset in world space (or pass `point` on the plane instead of `offset`); `keep` says which side stays: "below" (dot <= offset, default), "above" or "both" (two brushes). The cut is a clip plane stored on the brush (`clips`, at most 8), exact for every kind of brush, and its face is named clip0, clip1, ... An error says when the plane misses the brush or would cut all of it. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {brushes}. Example: level.clip {"path":"assets/levels/hall.level.json","id":"b1","normal":[1,1,0],"offset":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `id` | string | yes | The brush to cut. |
| `normal` | array | yes | The direction the plane faces (any length). |
| `offset` | number | no | The plane is dot(normal, p) = offset. |
| `point` | array | no | A point on the plane, instead of offset. |
| `keep` | string ["below","above","both"] | no | The side that stays; both makes two brushes. Default "below". |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.create` (modifies state)

Since 0.73.0.

Write a new level document (*.level.json): an empty level with the "default" material slot.

Capabilities: read, writeProject

Creates the file the level.* commands edit (docs/modeling/MODELING_LEVELS.md). `cellSize` is the metres of one column of the built level (1 to 1024, default 16), `gridSize` the snap of the editor (default 0.25), `texelsPerMetre` the density of the lightmap (default 128) and `guides` the jump and reach the level.check tools measure with. It refuses to replace a file unless `overwrite` is true. Result: {path, changed, written, dryRun, restore}; restore deletes the new file or puts the replaced one back. Example: level.create {"path":"assets/levels/hall.level.json","cellSize":16}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `cellSize` | number | no | Metres of one column of the built level. Default 16. |
| `gridSize` | number | no | The editor's snap in metres. Default 0.25. |
| `texelsPerMetre` | number | no | Lightmap texels per metre. Default 128. |
| `guides` | any | no | true for the default guides, or {jumpHeight (0..20 m, default 1.2), reach (0..100 m, default 4), and optional height (default 1.8), radius (0.4), stepHeight (0.3), slopeLimit (45) of the body level.check fits}. |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.generate_progression` (modifies state)

Since 0.71.0.

Generate a level of rooms whose doors need keys and abilities, prove it can be finished, and mark start, goal, keys and locks.

Capabilities: read, state

Makes a rooms layout, puts the start and goal far apart, locks doors of the main path with keys and abilities (a movement ability gates a ledge or gap only its reach covers; opensLocks abilities gate a lock), puts each item in a room the player reaches before the door it opens, PROVES the level (an exhaustive search over where the player is, what it holds and which consumable keys it spent: solvable, no softlock, no door left that cannot open) and tries the next derived seed until it is. Writes the tiles and the marks (start, goal, keys, locks, abilities as integers in the Tilemap `logic` layer) into `into`, or returns glyph rows. Synchronous: no _start/_step, it is bounded by maxAttempts and maxStates. Scripts call it with fa.call. Same seed, same level. Example: level.generate_progression {"seed":7,"keys":2,"abilities":[{"name":"doubleJump","addAirJumps":1}],"legend":{"wall":0,"floor":1}}

Returns {width, height, seed, attempt (layouts tried, the accepted one included), attemptSeed (a string), legend, rows? and markRows? (see `rows`), into?, marks (the logic value of every role, as applied), start {room, cell [x,y], value}, goal, mainPath (room ids), rooms [{id, x, y, w, h, tag?, junction?}] (a junction is the crossing of corridors, never a place), edges [{id, from, to, lock? {key}|{ability}, needJumpHeight?, needGap?, oneWay?, tag?, cells [[x,y]...]}] (cells: the corridor cells that cut the edge), items [{id, kind key|ability, key|ability, consumable?, room, cell, value}], locks [{order (0 = nearest the start), edge, item, key|ability, lock key|ability|ledge|gap, needJumpHeight?, needGap?, cell, cells?, value}] (one per gate: the cell is a door cell of the edge, or a corridor cell when the layout has no doors; cells lists them all when the passage needs a run of cells across it to be closed, e.g. two corridors side by side, and every one carries the value), proof {solvable, exhaustive, statesExplored, route, criticalPath (rooms the player must cross, side rooms for keys included), pickups [{item, room, step}], backtracking, optionalRooms, optionalAreas, optionalItems, unreachable, traps, problems [{kind, room, edge, message, hint}]}, warnings}. Cells are [column, row] from the top-left. Items lie on Floor cells inside their room, never on a doorway; start, goal, items and locks are all different cells. Errors name the argument with its JSON pointer (rooms.min above rooms.max, an unknown ability in marks, two marks with one value). A level that cannot be made (too few rooms, too many gates for the doors the layouts have, a proof that never passes) is `generation_failed` and says what to change. `seed` defaults to 0.

| Argument | Type | Required | Description |
|---|---|---|---|
| `rooms` | object | no | How many rooms the level has: {min, max}. The layout of each attempt must have between min and max rooms or the next derived seed is tried. |
| `width` | integer | no | Width of the level in cells. Default 48. Default 48. |
| `height` | integer | no | Height of the level in cells. Default 32. Default 32. |
| `layout` | object | no | The rooms layout, as the `rooms` option of tilemap.generate method rooms: minRoomSize (2..64, default 6), maxRoomSize (minRoomSize..128, default 12), padding (1..8, default 1), corridorWidth (1..3, default 1: a lock marks as many cells across the corridor as close it), loops (0..1, default 0: above 0 adds corridors that go around a door, so fewer doors can be locked) and doors (default false: true makes the corridor cell where a corridor enters a room a door cell, and a lock goes there when the edge has one). |
| `keys` | integer | no | Doors locked by a key; key ids are 1..keys. Each key lies in a room the player reaches before its door. keys + abilities is at most 32. Default 2. |
| `consumableKeys` | boolean | no | true: a key opens one door and is used up (the proof then also rejects levels where a key can be spent on the wrong door). Default false. |
| `movement` | object | no | The numbers of the game's player, in the units of the game (the engine has no jump component: they are the ones your scripts use). Highest ledge = jumpSpeed^2 / (2 gravity) x (airJumps + 1) cells; widest gap = runSpeed x air time + dashDistance. |
| `abilities` | array | no | Abilities the player finds, each gating one door of the main path: a movement ability (addAirJumps, dashDistance, jumpSpeed) gates a ledge or gap only its reach covers, an ability with opensLocks gates a lock named after it (bombs, a key card). Each needs a name and must change the reach (or have opensLocks). |
| `sideBranchChance` | number | no | Chance that an item is put in a room off the main path (an optional area: the player backtracks). 0: always on the way. Default 0.6. |
| `maxAttempts` | integer | no | Layouts tried (each with the next derived seed) until one fits the room count, can be locked, and is proved solvable and trap free. Default 32. |
| `maxStates` | integer | no | The proof of each level stops after this many states (a work count: the result never depends on the machine). A level it cannot finish is not accepted. Default 200000. |
| `seed` | integer | no | Picks the level (the default is 0, as in tilemap.generate: pass your game's seed). The same arguments and seed give the same level on every machine. Default 0. |
| `legend` | object | no | Which tile each kind of cell becomes, as in the classic methods of tilemap.generate: {wall, floor, corridor?, door?} with a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; corridor and door default to floor. Default {"wall":0,"floor":1}. |
| `marks` | object | no | The Tilemap `logic` values that mark the start, goal, keys, locks and abilities (with `into`; always listed in the result). {start, goal, keys:{"1":101}, locks:{"1":201}, abilityItems:{"dash":300}, abilityGates:{"dash":400}}, each value 1..65535 and all different; what is left out keeps its default: start 1, goal 2, key k 100+k, its door 200+k, the ability at index i of `abilities` 300+i, its gate 400+i. |
| `into` | string | no | The id of an entity with a Tilemap: the tiles are written into it (its tileset, tileSize and solidTiles are kept, its size becomes the level's) and the marks into its `logic` layer, which starts empty. Without it the rows come back. |
| `rows` | boolean | no | Also return `rows` (the level as glyphs, one string per row) and `markRows` (the marks alone: < start, > goal, a-z the key of that id (keys 27..32: 1-6), A-Z its door (27..32: ! @ $ % ^ &), + an ability, = the gate of an ability, . nothing). Default: true without `into`, false with it. |

## `level.group` (modifies state)

Since 0.73.0.

Make, change or dissolve a group of brushes.

Capabilities: read, writeProject

`group` is the group id: it is made if it does not exist. `ids` puts brushes in it, `name`, `parent` (a group listed before it; "" for none), `visible` and `locked` set its fields. With `ungroup` the group is dissolved: its brushes and child groups move up to its parent. To take one brush out of its group use level.set_brush {group: null}. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {group, created, assigned}. Example: level.group {"path":"assets/levels/hall.level.json","group":"tower","ids":["b1","b2"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `group` | string | yes | The group id (1 to 48 characters of A-Z a-z 0-9 _ - .). |
| `ids` | array | no | Brushes to put in the group. |
| `name` | string | no | A label of at most 64 characters. |
| `parent` | any | no | The id of the parent group, listed before this one; "" or null for none. |
| `visible` | boolean | no | The editor draws the group's brushes (the built level always has them all). |
| `locked` | boolean | no | The editor does not edit the group's brushes. |
| `ungroup` | boolean | no | Dissolve the group instead: its brushes and child groups move to its parent. Default false. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.hollow` (modifies state)

Since 0.73.0.

Make a room out of a box or a cylinder.

Capabilities: read, writeProject

Adds one "subtract" brush right after the brush `id`, inset by `thickness` metres on every side (the wall), with the same rotation and group. Because a subtract cuts everything before it in the list, the room is also cut out of earlier brushes under it. `open` lists sides left without a wall ("+y", "-y"; a box also "+x" "-x" "+z" "-z"). Only boxes and cylinders without clips or moved corners: the others are an error that says what to do. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {inner, brush}. Example: level.hollow {"path":"assets/levels/hall.level.json","id":"b1","thickness":0.3,"open":["+y"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `id` | string | yes | The brush to hollow. |
| `thickness` | number | no | Metres of wall. Default 0.25. |
| `open` | array | no | Sides without a wall: +x -x +y -y +z -z. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.info`

Since 0.73.0.

Read a level document: counts, bounds, columns, brushes, slots, groups.

Capabilities: read

Result: {path, cellSize, gridSize, texelsPerMetre, counts: {brushes, add, subtract, groups, materials}, bounds: {min, max} (null for an empty level), cells: {x0, z0, x1, z1, count} (the columns that hold it), materials: [{name, index, uses}], groups: [{id, parent, brushes}], brushes: 200 (`limit`, at most 1000) from `offset` as {id, kind, mode, position, size, material, group} (`group` lists only that group's brushes), brushesMatching, nextOffset (when more follow), issues: the problems level_doc_issues finds, [] for a good document}. Example: level.info {"path":"assets/levels/hall.level.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command reads. |
| `offset` | integer | no | The first brush to list (of those that match `group`). Default 0. |
| `limit` | integer | no | How many brushes to list. Default 200. |
| `group` | string | no | A group id: list only its brushes and those of its child groups. |

## `level.kit_fit` (modifies state)

Since 0.73.0.

Fit a modular kit (a folder of prefabs) to a greybox level: walls, corners, doorways and floor tiles, and report what does not fit.

Capabilities: read, state, writeProject

Reads a *.level.json and a kit, measures the kit's prefabs, finds the level's wall spans, corners, doorways and floors (level.roles) and places pieces: walls tiled along each span from the kit's wall lengths, corner pieces at the joints, door and window pieces in openings of the same size, floor tiles on a grid. Every place that does not fit within `tolerance` is a finding with the gap and how to fix it. apply "none" (default) only reports; "scene" puts the pieces under one group entity named after the level (a second run replaces that group and leaves other entities alone). Example: level.kit_fit {"path":"levels/hall.level.json","kit":"prefabs/kit","apply":"scene"}

KIT: a folder of *.prefab.json (or a list of paths). Each prefab is measured like a level piece (a MeshRenderer, or a LevelPiece box on its root); its root's own position, rotation and scale are replaced by the placement. Its kind is the first of wall, floor, corner, door, window, stair that a LevelPiece tag names ("wall", "wall_2m", "Door-Frame"; "inner" or "outer" in a corner tag limits it to that kind of corner), else it comes from the shape (thin and tall = wall, flat = floor; `kitPieces[].kindSource` says which). CONVENTIONS: walls run along the longer horizontal axis of the prefab, their front is the +z face (-x for a z-long prefab) and goes on the wall's surface, the thickness behind it, the bottom on the span's lowest point; a corner piece goes in the frame of the wall A that ends at the corner and shortens A by its x size and the next wall B by its z size; an INNER corner (a room's) stands on the room side with its back face (min z) on A's surface and its right face (max x) on B's surface; an OUTER corner (a pillar, with `exterior`) stands in the solid with its front-right corner (max x, max z) on the corner; a door or window piece is centred on its opening with its bottom at the opening's bottom; a floor tile has its top on the floor and tiles the rectangle from its lowest corner. A wall on the grid gets yaw 0, 90, 180 or 270; any other wall gets its own yaw and `turned: true`. FIT: each run of wall between joints and openings is covered by the combination of wall pieces (of the wall's height within `tolerance`) whose lengths add up closest to it, fewest pieces first; with `scale` the pieces of a run are stretched along their length to close an error up to `tolerance`. Spans that do not stand on a floor or that face the ground outside are left out unless `exterior`. The wall above and below an opening is not filled. Floors that are not flat rectangles are findings. Result: {path, apply, tolerance, scale, exterior, kitFolder?, kitPieces [{prefab, kind, kindSource, size, used}], notes, placements [{prefab, role wall|corner|door|window|floor, position, yaw, scale, brushes, turned?, span?, region?}] (at most 2000; placementCount and placementsByRole count all), findings [{kind wall_gap|wall_height|corner_missing|corner_position|opening_unfit|floor_gap|floor_shape|floor_missing, where, message, hint, from, to, need {width, height}, closestPiece, misses (metres, positive = short), brushes, span?, region?}], findingCount, fits (no finding), wallRuns {total, fit}, group? {id, name, pieces, replaced} (apply scene), review? {made, sheet?, pictures?, reason?}}. `review: true` draws a ground plan of each finding (at most 12: the walls grey, the gap red) into <level>.kitfit/ and makes one review.sheet of them; when review.sheet is not available it says why. The scene edit is one command call (the editor pushes one scene-snapshot Undo step for it) and the pieces are in the level's own space: pass the LevelGeometry entity as `parent` so they follow its transform. Errors name the argument with its JSON pointer: an empty kit folder, a prefab that does not load or cannot be measured, a kit with no wall piece. Docs: docs/modeling/MODELING_LEVELS.md, "Fitting a kit".

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The level document, a project path ending in .level.json, e.g. "levels/hall.level.json". Path the command reads. |
| `kit` | any | yes | The kit: a project folder of *.prefab.json files (searched recursively), e.g. "prefabs/kit", or a list of prefab paths. |
| `tolerance` | number | no | Metres a fit may be off: a wall run, a doorway size, a wall height, a floor tile count. Default 0.05. |
| `scale` | boolean | no | Stretch the pieces of a run along their length to close an error up to the tolerance (off: they are placed back to back and the error stays as a small gap or overlap). Default false. |
| `exterior` | boolean | no | Also fit wall spans that do not stand on a floor or that face the ground outside (default: only the walls of rooms). Default false. |
| `apply` | string ["none","scene"] | no | none: only report. scene: instantiate the pieces under one group entity named after the level; a second run replaces that group. Default "none". |
| `parent` | string | no | With apply scene: the entity id or name to put the group under (default: the scene root). Positions are in the level's own space: pass the LevelGeometry entity so the pieces follow its transform. |
| `review` | boolean | no | Make a review.sheet with a ground plan of each unfit place (at most 12), the gap in red. Default false. |

## `level.mirror` (modifies state)

Since 0.73.0.

Mirror brushes across a plane of the world.

Capabilities: read, writeProject

Mirrors the brushes named by `ids` and/or `group` across the plane perpendicular to `axis` at coordinate `at` (default 0): their position and rotation are mirrored and their `flip` toggled, so the faces keep their names. With `keepOriginal` (default true) the mirrored brushes are copies added at the end with new ids; otherwise they replace the originals. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {brushes, copies}. Example: level.mirror {"path":"assets/levels/hall.level.json","group":"wing","axis":"x"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ids` | array | no | Ids of the brushes to act on (level.info lists them). |
| `group` | string | no | A group id: every brush of the group and of its child groups is acted on. |
| `axis` | string ["x","y","z"] | yes | The axis the mirror plane is perpendicular to. |
| `at` | number | no | The coordinate of the plane on that axis, metres. Default 0. |
| `keepOriginal` | boolean | no | Add mirrored copies; false moves the brushes. Default true. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.move` (modifies state)

Since 0.73.0.

Move, rotate and scale brushes or a group around a pivot.

Capabilities: read, writeProject

Moves the brushes named by `ids` and/or `group` as one body: they are scaled and turned around `pivot` (default the world origin) and then moved by `translate`. `rotate` is [pitch, yaw, roll] degrees added to each brush's own rotation. `scale` is a positive number, or [x, y, z]: a scale that differs per axis needs brushes turned by multiples of 90 degrees around Y and no rotation in the same call (otherwise the box would shear); use level.mirror to mirror. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {moved, count}. Example: level.move {"path":"assets/levels/hall.level.json","group":"tower","translate":[0,0,8]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ids` | array | no | Ids of the brushes to act on (level.info lists them). |
| `group` | string | no | A group id: every brush of the group and of its child groups is acted on. |
| `translate` | array | no | Metres to move by [x, y, z]. |
| `rotate` | array | no | [pitch, yaw, roll] degrees to turn by around the pivot. |
| `scale` | any | no | A positive number, or [x, y, z] positive numbers: the factor around the pivot. |
| `pivot` | array | no | The point to turn and scale around (default [0, 0, 0]). |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.remove_brush` (modifies state)

Since 0.73.0.

Remove brushes from a level document.

Capabilities: read, writeProject

Removes the brushes named by `ids` and/or `group`. The brushes after them keep their order. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {removed, count}. Example: level.remove_brush {"path":"assets/levels/hall.level.json","ids":["b3"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ids` | array | no | Ids of the brushes to act on (level.info lists them). |
| `group` | string | no | A group id: every brush of the group and of its child groups is acted on. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.restore` (modifies state)

Since 0.73.0.

Put back a level document: run the `restore` another level command returned.

Capabilities: read, writeProject

Pass exactly one of `doc` (the whole document to write; null deletes the file), `text` (the raw text of the file, verbatim: it brings back a file that did not parse byte for byte) or `patch` (the `restore` of an edit of a level of more than 64 brushes carries only the brushes the edit changed, in a `patch`; it fits only the file as that edit left it and otherwise fails and changes nothing). Result: {path, changed, written, dryRun, restore} where `restore` undoes this restore. Example: level.restore {"path":"assets/levels/hall.level.json","doc":null}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `doc` | any | no | The whole document (a factoria.level/1 object) to write, or null to delete the file. |
| `text` | string | no | The raw text to write as the file, verbatim. |
| `patch` | object | no | What a level command returns in `restore` for a big level instead of the whole document: {base, order, brushes, expect}. It fits only the file as that command left it. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.roles`

Since 0.73.0.

Report what every surface of a level document is for: floor, wall, ceiling, step, ground, trim, with wall spans, openings, trim placements and texel-density problems.

Capabilities: read

Folds the brushes of a *.level.json in memory (nothing is written) and classifies every surface of the built level from its normal (the slope limit, 45 degrees like the character controller's) and what it touches. Run it before texturing: it is what level.texture and level.kit_fit read, so you see what they will see. Example: level.roles {"path":"levels/hall.level.json"}

Result: {path, triangles, areaByRole {floor, wall, ceiling, tread, riser, ground, trim: square metres}, slopeLimitDeg, stepMaxHeight, brushes [{id, kind, faces [{key, slot, area, surfaces, role (the role with the most area, or "hidden" when the face is inside another brush or cut away: nothing to texture), areaByRole? (only when the face has more than one role)}]}], surfaces [{index, role, brush, face, slot, area, triangles, normal, bounds, heightAboveFloor (metres above the floor below, null when there is none), nearOpening, span?, region?}] (a surface is one connected, flat piece of one brush face: the unit you address with faceMaterials {brush, face}), wallSpans [{index, facing, along, origin, length, height, area, bounds, reveal (the side of an opening: no skirting, crown or corners), openings [{kind door|window, uMin, uMax, yMin, yMax, width, height}] (u runs along the wall to the right seen from the front, from `origin`; y is the height above origin.y, the span's lowest point), surfaces}] (a span is a straight run of wall: coplanar wall pieces of several brushes are one), regions [{index, role, area, normal, bounds, surfaces}] (floors, ceilings, treads, ground), corners [{kind inner|outer, base, height, spans}], trims [{kind skirting|crown|outerCorner|openingFrame, start, end, length, facing, span, otherSpan?, opening?}] (strips along the floor joints and ceiling joints of walls, on outer vertical corners and around openings: a derived list, the document gets no trim brushes; the sides of an opening get frame strips only, a window also a sill strip), texelsPerMetre (the level's one density: the document's `texelsPerMetre`, or the argument of that name when the document keeps the default 128), densityIssues [{slot, slotIndex, texelsU, texelsV, wanted, suggestedScale, suggestedMetresPerTile, message, hint}] (slots whose texture, metresPerTile and scale give a different density; slots without an image are skipped), notes}. Each list has its count (brushCount, surfaceCount, wallSpanCount, ...) and shows at most 2000 entries. `brushes` limits `brushes` and `surfaces` to those ids (the spans, regions and trims always cover the whole level). ROLES: floor (faces up, slope at most slopeLimitDeg), ceiling (faces down), wall (steeper, also the sides of a doorway), riser (a wall up to stepMaxHeight high between two floors, or a stairs brush's riser<i>), tread (a floor at the top of a riser, or tread<i>), ground (a floor with nothing above its middle: the outside), trim (every surface of a brush tagged "trim"). A door is a notch in a wall span that starts at the floor; a window is a closed hole. A doorway that reaches the ceiling splits the wall into two spans instead. Errors name the argument with its JSON pointer; a level that does not fold (a brush that fails the boolean) is `failed` and names the brush. Docs: docs/modeling/MODELING_LEVELS.md, "Surface roles".

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The level document, a project path ending in .level.json, e.g. "levels/hall.level.json". Path the command reads. |
| `brushes` | array | no | Only report these brush ids (default: every brush). The analysis always covers the whole level. |
| `slopeLimitDeg` | number | no | The steepest slope that still counts as floor, in degrees; steeper is wall. The default is the CharacterController3D slope limit. Default 45. |
| `stepMaxHeight` | number | no | The tallest riser in metres: a low wall between two floors up to this height is a step. Default 0.5. |
| `texelsPerMetre` | number | no | The project's style-guide texel density, used only when the document keeps the default 128 (0 or left out: the default). |

## `level.set_brush` (modifies state)

Since 0.73.0.

Change fields of a brush.

Capabilities: read, writeProject

Each field you pass replaces that field of the brush `id` as a whole; null puts it back to its default (`group: null` takes it out of its group). `newId` renames it. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {id, fields}. Example: level.set_brush {"path":"assets/levels/hall.level.json","id":"b1","size":[8,3,8]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `id` | string | yes | The brush to change (its current id). |
| `name` | any | no | A label of at most 64 characters. |
| `kind` | string ["box","wedge","cylinder","stairs","arch","polygon"] | no | The shape (default box). Wedge: a box with the slope on the +y +z edge; cylinder: sides; stairs: steps; arch: a wall with a doorway; polygon: an outline in params.points extruded by size.y. |
| `mode` | string ["add","subtract"] | no | add builds solid; subtract cuts what the brushes before it in the list made (default add). |
| `position` | array | no | The centre of the bounds in metres, each -100000 to 100000 (default [0, 0, 0]). |
| `rotation` | array | no | [pitch, yaw, roll] in degrees (default [0, 0, 0]). |
| `size` | array | no | The bounds' x, y, z in metres, each 0.01 to 10000 (default [1, 1, 1]); a polygon uses [0, height, 0]. |
| `flip` | any | no | Axes the brush is mirrored along, before the rotation. |
| `params` | any | no | The parameters of the kind: sides (cylinder 3..64), steps (stairs 1..128), segments / openingWidth / openingHeight (arch), points ([[x, z], ...] of a polygon, counter-clockwise). |
| `corners` | any | no | Box and wedge: the offset of each corner from the bounds, e.g. {"+x+y-z": [0, -0.5, 0]}. |
| `clips` | any | no | Planes that cut the brush: [{normal: [x, y, z], offset}] in its local frame; level.clip makes one from a world plane. |
| `material` | string | no | The material slot of every face without its own entry (default "default"). |
| `faceMaterials` | any | no | Per face slot: {"+y": "grass"}; level.set_material edits it. |
| `group` | any | no | The group the brush is in ("" or null: none). |
| `locked` | boolean | no | The editor does not edit a locked brush. |
| `tags` | any | no | At most 16 labels such as "room" or "door". |
| `newId` | string | no | A new id for the brush (not used by another). |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.set_material` (modifies state)

Since 0.73.0.

Set the material slot of a brush or of some of its faces.

Capabilities: read, writeProject

Paints the brushes named by `ids` and/or `group`. Without `faces` the slot becomes the brush's `material` and its face entries are cleared. With `faces` (face keys such as "+y" or "side2", or the wildcards "side", "tread", "riser", "clip") only those faces get it; an empty `slot` removes their entries (they fall back to the brush's material). An unknown face or slot is an error that lists the valid ones. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Also {painted, slot}. Example: level.set_material {"path":"assets/levels/hall.level.json","ids":["b1"],"faces":["+y"],"slot":"grass"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ids` | array | no | Ids of the brushes to act on (level.info lists them). |
| `group` | string | no | A group id: every brush of the group and of its child groups is acted on. |
| `faces` | array | no | Face keys or wildcards of the brushes (default: the whole brush). |
| `slot` | string | yes | The material slot to use; "" removes the entries of `faces`. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.set_materials` (modifies state)

Since 0.73.0.

Edit the material slots of a level document.

Capabilities: read, writeProject

`materials` is {slot: fields}: a slot that exists is changed field by field (null puts a field back to its default), a new one is added at the end of the table (at most 64). The fields are material (a *.material.json), texture, color ("#rrggbb"), roughness, metalness, metresPerTile, offset, rotation and scale. A slot given as null is removed: one that brushes use needs `replaceWith`, and "default" cannot be removed. `rename` is {old: new} and updates the brushes that use the slot. Result: {path, changed, written, dryRun, restore, ...}; `restore` is a {command, args} call of level.restore that puts the file back byte for byte (null on dryRun or when nothing changed). An edit that would make the document invalid changes nothing: the error names the JSON pointer of what is wrong. Example: level.set_materials {"path":"assets/levels/hall.level.json","materials":{"brick":{"color":"#a0522d","metresPerTile":2}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | The level document (*.level.json), inside the project, e.g. assets/levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `materials` | object | no | {slot name: fields or null}: change, add or remove slots. |
| `rename` | object | no | {old name: new name}: rename slots; the brushes that use them follow. |
| `replaceWith` | string | no | The slot the faces of a removed slot use instead. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `level.texture` (modifies state)

Since 0.73.0.

Texture a greybox level by surface role: without `plan` a skeleton for the AI, with `plan` the textures, materials and slots.

Capabilities: read, writeProject

Two calls. 1) {path, brief}: reads the level (never writes) and returns the roles present with faces and area, the slots, the texture presets and their keys, the trim and decal places, a suggested metresPerTile per role and the exact `plan` shape with a filled example. 2) {path, brief, plan}: writes one *.material.json per role (its graph mixes a base and an overlay by world height when the role has lowMask or heightMask), the textures through assets.generate_texture (assets.regenerate remakes them), points the slots of the level at them and records brief, plan and density in the level's `texturing`. The same plan and seed write the same bytes. `options` 2 to 4 makes that many looks per role as one review.sheet picture instead and changes nothing until review.pick. Example: level.texture {"path": "levels/hall.level.json", "brief": "damp brick cellar", "plan": {"roles": {"wall": {"preset": "brick"}}}}.

The command resolves no natural language: the calling AI turns the brief into the plan. Roles: floor, wall, ceiling, tread, riser, ground, trim. A role entry is {preset, color?, accent?, scale?, seed?, metresPerTile?, <any key of assets.generate_texture>, lowMask?|heightMask? {height, blend, preset ...}} or {material: an existing *.material.json}. `height` of a mask is a world y in metres (the overlay is below it for lowMask, above it for heightMask). `trims` takes skirting, crown, outerCorner and openingFrame (a slot `trim_<kind>` and a record of how many places the level has: trims are derived placements, not geometry); `decals` makes one texture each and records where it goes. Texture size comes from the level's ONE texel density (the `texelsPerMetre` argument when given, which is then kept in the level; else the level's own; else 128), clamped to 8..2048 pixels. Files go to <level folder>/<level name>/ when the level is under assets/, else assets/textures/levels/<level name>/. The document is written last; the result's `restore` is the level.restore call that undoes the build. Limits: 7 roles, 4 trims, 8 decals, 128 files and 64 million texels per call, 64 slots per level. Errors name the pointer into `plan` and suggest the nearest name. `dryRun` lists the files and writes nothing.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project path of the level document, e.g. levels/hall.level.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `brief` | string | no | What the level should look like, in words (up to 2000 characters). Kept in the level's texturing section; the command does not interpret it. |
| `plan` | object | no | The look per role: {seed?, roles: {wall: {preset, color?, accent?, scale?, metresPerTile?, lowMask?\|heightMask?}}, trims?, decals?}. Left out: the command returns the skeleton and an example. |
| `options` | integer | no | With a plan: make this many looks per role as swatches of one review.sheet and change nothing until review.pick. |
| `seed` | integer | no | The base seed of the plan when the plan has none (default 1). Each role adds its own offset. |
| `texelsPerMetre` | number | no | The texel density to use and keep in the level (default: the level's own, else 128). |
| `dryRun` | boolean | no | With a plan: check it and list the files and records without writing anything. |

## `load.cancel` (modifies state)

Since 0.19.0.

Stop a background load, or drop the files a finished one read ahead.

Capabilities: read, state

A running load stops: what it decoded is thrown away, an async scene.load does not switch, and a script's handle rejects with "cancelled" in the next frame. A finished load's files read ahead are dropped now, and an async scene.load whose files were ready this frame does not switch at its end. Answers {id, cancelled}. Example: load.cancel {"id":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | integer | yes | The loadId to stop. |

## `load.status`

Since 0.19.0.

Show the background loads: progress, items, bytes, errors.

Capabilities: read

With `id`: that load (from scene.preload, assets.preload, scene.load {async:true}, or a script's handle). Without: {jobs, threaded, warmBytes}, the loads that run and the last 16 that ended. A load is {id, kind, paths, origin (script|tool), state (scanning|loading|done|failed|cancelled), progress (0..1, never goes down), items {done, total} (the scan counts as one), bytes, uploadedBytes, error?, hint?}. `threaded` is false when the job pool has no worker thread: the files are then read on the main thread, a share per frame. Example: load.status {"id":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | integer | no | A loadId. Default: every running and recent load. |

## `postprocess.apply_preset` (modifies state)

Since 0.31.0.

Apply a named look (cinematic, retro, noir...) to the PostProcess of an entity.

Capabilities: read, state

Sets the fields of the preset on the PostProcess of `id` (added when missing). By default the look REPLACES the effects: every effect field the component has goes back to its default first, so the result is exactly the preset (the meta fields of a volume - enabled, shape, size, blendDistance, priority, weight - and the entity fields, such as a depth-of-field focus target, are never touched). With `keep` true only the preset's own fields are written and every other effect stays as it was. `neutral` switches every effect off but the view under a Water, which is on by default (underwaterEnabled). Result: {id, preset, effects, value, drawnChecked, notDrawn, note}. Example: postprocess.apply_preset {"id":"camera","preset":"cinematic"}

`effects` are the effects now on. A preset that names an effect the renderer does not draw yet (render.supports says "planned" or why it is unsupported here) is still applied: its fields are stored and `notDrawn` lists {effect, status} for each such effect, with a `note` saying it will show once drawn; `drawnChecked` is false (and `notDrawn` empty) when there is no renderer to ask (graphics=false). The call is one edit: the editor undoes it in one step. Errors: `not_found` for an unknown entity, `invalid_argument` for an unknown preset (with a did-you-mean).

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Entity id (or name): a camera, or a volume. The PostProcess is added when it has none. |
| `preset` | string | yes | Preset name, as listed by postprocess.presets (neutral, cinematic, retro, noir, dreamy, vivid, horror, 1bit, handheld4). |
| `keep` | boolean | no | true = write only the preset's fields and keep every other effect as it is; false = reset every effect to its default first. Default false. |

## `postprocess.get`

Since 0.31.0.

Read the PostProcess component of an entity, or (resolved) the stack a camera really draws and where each value comes from.

Capabilities: read

The PostProcess component (a camera's own stack, or a volume: an entity with a shape and a size) holds one block of fields per post effect, named `<effect>Enabled` and `<effect>Parameter`: bloomEnabled, bloomIntensity, tonemapMode, vignetteIntensity... and the meta fields enabled, shape (global, box, circle, sphere), size, blendDistance, priority and weight. Result: {id, effects, order, value}; `effects` lists the effects this component switches on, in the order they run; `order` is the order of every effect (the same as render.supports lists them); `value` has every field (or only the names in `fields`). With resolved true the answer is the stack a CAMERA draws: {id, resolved: {camera, position, perspective, layers, effects, count}}. Example: postprocess.get {"id":"camera","fields":["bloomEnabled","bloomIntensity"]}; postprocess.get {"id":"camera","resolved":true}

The resolved stack is the one the renderer draws, computed on the CPU (it works with graphics=false): the camera's own PostProcess, then every volume the camera is inside (or within blendDistance of) by ascending priority, each blended by its weight and how deep the camera is. `layers` lists them: {index, from, kind (own, volume), entity, priority (volumes), weight, influence, strength}; `strength` is weight times influence. `effects` has every effect in the canonical order: {name, enabled, layers (the indexes that write it), fields} where `fields` (only for an effect that runs) maps each parameter to {value, from, strength}: `from` is "own", "volume:<entity id>" or "default" (no layer wrote it). `count` is how many effects run. Without `id` the main camera is used (the camera that draws first: active, primary, not drawing into a `renderTarget`, lowest depth); a scene with no camera answers for the default camera, which only global volumes reach. Errors: `not_found` for an unknown entity, `invalid_argument` for an entity without a PostProcess (add one with postprocess.set), a resolved id that is not a camera, `fields` together with resolved, or a field name that does not exist (with a did-you-mean). The fields are stored and saved with the scene; an effect is drawn only when the renderer supports it (render.supports names which).

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | no | Entity id (or name) that has the PostProcess component; with resolved true, the Camera entity (default: the main camera). |
| `fields` | array | no | Only these fields (names as in api.components, e.g. bloomIntensity). Default: every field. Not with resolved. |
| `resolved` | boolean | no | true = the stack the camera draws (its own PostProcess, plus the volumes it is inside) with the source of every value. Default false. |

## `postprocess.presets`

Since 0.31.0.

List the named post-processing looks that postprocess.apply_preset can apply.

Capabilities: read

A preset is a named set of PostProcess fields (a look). The list is data (engine/runtime/data/postprocess_presets.json): neutral (everything off but the view under a Water), cinematic, retro, noir, dreamy, vivid, horror, 1bit and handheld4, each using only fields that exist. Result: {presets: [{name, doc, effects, fields}]}; `effects` are the effects the preset switches on, in the order they run. Example: postprocess.presets {}

A preset may switch on an effect the renderer does not draw yet: apply_preset still stores its fields and says which effects are not drawn (render.supports lists the effects a renderer draws).

## `postprocess.set` (modifies state)

Since 0.31.0.

Set fields of the PostProcess component of an entity (added when missing).

Capabilities: read, state

Like scene.set_component with component "PostProcess": `fields` is a partial object, the fields you do not name keep their value, a bad field or value changes nothing and the error names the field, the allowed values and the range. Turn an effect on with `<effect>Enabled` and tune it with its parameters in one call. Example: postprocess.set {"id":"camera","fields":{"tonemapEnabled":true,"tonemapMode":"aces","bloomEnabled":true,"bloomIntensity":0.8}}. A volume: an entity without a Camera whose PostProcess has shape box, circle or sphere (size, blendDistance, priority, weight): postprocess.set {"id":"cave","fields":{"shape":"box","size":[10,6,10],"blendDistance":3,"vignetteEnabled":true}}

Result: {id, effects, value} as postprocess.get. `merge` reads `fields` as an RFC 7386 merge-patch like scene.set_component (a null resets a field to its default). The editor undoes the call in one step. The picture changes when the renderer draws the effect (render.supports says which it does); the fields are stored either way. `customPasses` is the list of your own post materials ({material, materialParams, enabled, position}, see docs/shaders/SHADERS_POST.md): the whole array is replaced, so send the list in the order you want to add, reorder or remove a pass; every entry is checked first (a bad one changes nothing and the error carries its JSON pointer) and the result has `customPasses`, the number of entries.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Entity id (or name). The PostProcess is added when it has none. |
| `fields` | object | yes | Field name -> value, e.g. {"bloomEnabled": true, "bloomIntensity": 0.8}. |
| `merge` | boolean | no | true = read `fields` as an RFC 7386 merge-patch: a null resets the field to its default. Default false. |

## `prefab.apply` (modifies state)

Since 0.30.0.

Write an instance's values into its prefab file: one field, one component, or everything; the other instances follow.

Capabilities: read, state, writeProject

`id` is the instance's root or a part of it; `component` and `field` narrow it as in prefab.revert (without them: everything the entity and what is below it overrides, added components and children included; a component the instance lost is deleted from the file). The prefab file keeps its own structure (its nested prefabs and the parts you did not touch stay) but is written back in the engine's own JSON layout, like scene.save: the indentation and line endings of a hand-formatted file are normalized, so the first Apply of such a file shows up as a whole-file diff. Every other instance of the prefab in the open scene gets the same change, except where it overrides that thing itself (a component the instance lost is also removed from an instance that overrides some of its fields: a note says so; the call looks at every instance of the prefab in the scene, so it takes longer with hundreds). Example: prefab.apply {"id":"enemy_1","component":"Sprite","field":"/color"}

Returns {id, root, prefab, applied: [the entries prefab.overrides lists], files: [the prefab file written], updated: [ids of the other instances that were updated], skipped: [{id, reason}] (instances whose differences cannot be listed: left as they are), notes?}. Where the instance stands (the root's Transform.position) is not written unless named, like prefab.save. Refuses, changing nothing, a read-only file (code read_only), a prefab that does not exist, an instance whose differences cannot be listed (not_expressible) and changes the file has no place for (cannot_apply; each entry of prefab.overrides says so in `applyBlocked`). The file is written for good (the editor's Ctrl+Z puts the open scene back, not the file: use version control to go back), and instances of this prefab inside other prefabs are only updated after a scene.reload. The editor does not offer it while the game runs: a call made then writes what the running game holds.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the instance's root or of a part of it. |
| `component` | string | no | Only this component of the entity (e.g. Sprite, Transform, EntityInfo). Without it: everything of the entity and below. |
| `field` | string | no | With `component`: only this field, as a JSON pointer inside the component, e.g. "/color" ("color" works too). |

## `prefab.overrides`

Since 0.30.0.

List what a prefab instance of the open scene overrides: what differs from its prefab.

Capabilities: read

`id` is an entity of a prefab instance, its root or a part of it; the list covers that entity and what is below it (the whole instance for the root). Returns {id, root, prefab, expressible, count, overrides: [{kind, entity, component, field, value, prefabValue}]}: kind "field" (a field of a component, as a JSON pointer: "/position"; name, tags and active are fields of EntityInfo), "component" (one the prefab lacks, with its whole value), "removedComponent" (one the prefab has and the instance lost; prefabValue comes back) or "child" (added under the instance's root). Example: prefab.overrides {"id":"enemy_1"}

`prefabValue` is what prefab.revert puts back; an Entity field gives the id of the instance's own entity. The root's Transform.position is listed with placement: true and not counted: where an instance stands is not an override of the prefab. An entry with `applyBlocked` cannot be written to the prefab file by prefab.apply (it points at an entity outside the prefab, or at a part that a prefab inside the prefab made): the text says why. When the differences cannot be listed (a child of the prefab was removed, a child was added under a part of it) `expressible` is false, `reason` says what to fix and the list is empty. It reads the prefab file and changes nothing.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the instance's root or of a part of it. |

## `prefab.revert` (modifies state)

Since 0.30.0.

Put the prefab's values back into an instance: one field, one component, or everything.

Capabilities: read, state

`id` is the instance's root or a part of it. Without `component` everything the entity and what is below it overrides goes back to the prefab (for the root: the whole instance, added components and children included); with `component`, that component of the entity; with `component` and `field`, that one field (a JSON pointer such as "/position"; name, tags and active are fields of EntityInfo). Changes the open scene only: the prefab file stays as it is. Example: prefab.revert {"id":"enemy_1","component":"Sprite","field":"/color"}

Where the instance stands (the root's Transform.position) is not reverted unless named: {"component": "Transform", "field": "/position"}. A component the prefab lacks is removed, one it lost comes back, a child added under the instance is destroyed. All or nothing: when one change cannot be put back, none is. Returns {id, root, prefab, reverted: [the entries prefab.overrides lists], notes?}. Refuses (code not_expressible) an instance whose differences cannot be listed (a removed child); prefab.overrides says why. The editor calls it through its command undo, so Ctrl+Z puts the values back.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the instance's root or of a part of it. |
| `component` | string | no | Only this component of the entity (e.g. Sprite, Transform, EntityInfo). Without it: everything of the entity and below. |
| `field` | string | no | With `component`: only this field, as a JSON pointer inside the component, e.g. "/color" ("color" works too). |

## `prefab.save` (modifies state)

Save an entity of the running world, with its children, as a prefab file.

Capabilities: read, writeProject

Writes {"format":"factoria.prefab/1","entity":{...}} in the canonical compact layout (the one scene.save and scene.format write), ready to commit and to instantiate with scene.spawn {"prefab":path}, a scene entity {"prefab":path} or a scene.import_ascii legend. `id` is the id (or name) of an entity of the running world; the whole tree below it is saved with every component's non-default serialized fields (runtime state such as velocities and animation time is not). Example: prefab.save {"id":"enemy_3","path":"prefabs/enemy.prefab.json"}

A prefab describes the reusable thing, not this instance, so the file does NOT carry: the ids (every instantiation gets fresh ones; an id stays only where another entity of the saved tree points at it through an Entity field, so those references survive); the root's Transform.position (where the instance happens to stand: the spawn call, the scene entity or the legend places each new instance; children keep their positions relative to the root; rotation and scale are kept); tags starting with 'tilemap:' (scene.import_ascii adds them to the objects it places, and a prefab carrying one would be destroyed when that map is re-imported); Entity fields pointing at an entity outside the saved tree (they would dangle). An entity created from a prefab saves fully expanded (no `prefab` key). To keep the exact position, save the whole world with scene.save instead. `path` is project-relative (or absolute inside the project), must end in .prefab.json and normally lives in prefabs/. An existing file is NOT replaced unless `overwrite` is true. Returns {path, entity (id of the saved entity in the running world), children (number of saved descendants), overwritten, notes?}; `notes` lists what was left out of the file when something noteworthy was. Errors name the id with did-you-mean suggestions or the path rule with a corrected name.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity to save; its children are saved with it. |
| `path` | string | yes | Project-relative output path ending in .prefab.json, e.g. prefabs/enemy.prefab.json. Inside the project; the managed folders (.git, .factoria/ except .factoria/tmp) are refused. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace the file when it already exists. Without it an existing file is an error. Default false. |

## `ragdoll.create` (modifies state)

Since 0.79.0.

Give a character with a skeleton its ragdoll: bodies and joints on its bones.

Capabilities: read, state

Adds one child entity per bone that matters, named ragdoll_<bone>, with RigidBody3D, a capsule or box Collider3D fitted to the vertices the bone moves, a Joint3D to the body above it with the limits of its role (knees and elbows are hinges that do not bend backwards) and a BoneAttachment, so the bodies follow the animation as kinematic hit boxes. They do not collide with each other. The entity also gets a Ragdoll component (one it has keeps its settings), so ragdoll.activate makes it go limp and ragdoll.recover gets it up. A rig.create skeleton is read by its roles; other skeletons by their bone names. Chain bones (hair, a cape, a skirt) get no body unless `bones` asks for one. `bones` overrides by role or bone name: "skip", "box" or "capsule". Without `mass` it comes from the size. A second run needs `replace`, which keeps what you hung from the old bodies (`kept`). The result lists bodies, joints, masses, merged bones and warnings; `undo` holds the calls that take it back. Example: ragdoll.create {"entity": "hero", "mass": 75, "bones": {"hand": "skip"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity (id or name) with a skinned glTF model: its Animator model or MeshRenderer mesh. |
| `mass` | number | no | Mass of the whole body in kg. Default: the volume of the fitted shapes, in world size, as flesh (985 kg/m3). |
| `bones` | object | no | Per role ("hand", "spine") or bone name: "skip" (no body, it goes with its parent), "box" or "capsule". A bone name wins over its role. |
| `replace` | boolean | no | Swap the bodies an earlier ragdoll.create made; other children stay, and what hangs from an old body moves to the new body of its bone (or to the entity) without moving in the world. Default false. |
| `dryRun` | boolean | no | Only say what it would make. |

## `scene.ascii_edit` (modifies state)

Since 0.2.0.

Edit the ASCII map of a level file (a scene.import_ascii args file) with operations instead of rewriting rows, then rebuild the level.

Capabilities: read, state

`file` is a project-relative JSON file holding scene.import_ascii arguments (at least `rows`; its legend is `legend` merged over `legendFrom`). `ops` run in order, all-or-nothing (an error names the op, e.g. ops[2], and nothing is written). Columns and rows are 0-based, row 0 = TOP, like import_ascii. Ops: {op:'fill', rect:[col,row,w,h], glyph}; {op:'replace', from, to, rect?} (whole map without rect); {op:'insertColumns', at, count, glyph?} (without glyph the new columns repeat the column left of `at` (column 0 when at = 0) with every glyph that spawns an object turned into '.', so the ground continues and nothing is duplicated); {op:'deleteColumns', at, count}; {op:'put', col, glyph, row} or {op:'put', col, glyph, above:h} = h rows above the ground of that column (1 = standing on it; ground = the topmost cell whose glyph is a tile in the file's tilemap.solidTiles, else the Tilemap of the scene the file builds). A glyph that is not '.', ' ' or in the legend is refused with suggestions. Example: scene.ascii_edit {"file":"levels/1-1.json","ops":[{"op":"put","col":40,"glyph":"o","above":1},{"op":"insertColumns","at":60,"count":5}]}

The edited `rows` are written back to `file` (one row per line, every other key and the key order kept). With `rebuild` (default true) and a `path` in the file, the level is then rebuilt exactly like `factoria call scene.import_ascii @file` and its result is merged into this one (`spawned` lists id, glyph and cell [col,row] of every object). `dryRun` writes nothing and returns the edited `rows` (and the import's dry run). Returns {file (written unless dryRun), width, height, ops (applied), changedCells (cells whose glyph changed; inserted/deleted columns count all their cells), dryRun, rows? (dryRun)} plus the import result when it ran (its `path` and `saved` name the scene file).

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | yes | Project-relative JSON file with scene.import_ascii arguments (rows, legend/legendFrom, tilemap, path...); the edited rows are written back to it, so it stays inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `ops` | array | yes | Operations applied in order, all-or-nothing. fill {rect:[col,row,w,h], glyph}; replace {from, to, rect?}; insertColumns {at, count, glyph?}; deleteColumns {at, count}; put {col, glyph, row \| above}. 0-based, row 0 = top. |
| `discardUnsaved` | boolean | no | Only the editor looks at this: while the open scene has unsaved changes it refuses to rebuild that scene's file (the level file's `path`) unless true, which drops them. Elsewhere it is ignored. Default false. |
| `rebuild` | boolean | no | Rebuild the level with scene.import_ascii on the edited file when it has a `path`. Default true. |
| `dryRun` | boolean | no | Write nothing; return the edited rows (and the import's dry run). Needs no writeProject: `file` is only read. Default false. |

## `scene.copy_entities`

Since 0.30.0.

Write entities of the running world, with their subtrees, as one JSON text.

Capabilities: read

Returns {text, count, roots}: `text` is self-contained (components, children, links to prefabs), so it can be kept, sent, or given to scene.paste_entities in this scene, another scene or another editor. `ids` are ids or names; an entity whose ancestor is also listed is copied with that ancestor, once. `count` is every entity in the text, `roots` the ids that head it. The world is not changed. Example: scene.copy_entities {"ids":["player","coin_3"]}

The text is {"format":"factoria.entities/1","entities":[{"parent":"<id the root had>"?,"entity":{...}}]}. The entity JSON is the one the editor's undo keeps: every serialized field that differs from its default, the children inline, and the `$prefab` / `$fromPrefab` keys that keep an instance of a prefab linked to it. Runtime state (velocities, animation time) is not copied, and a field an animation drives is copied at its rest value. Entity fields stay as the ids they hold; scene.paste_entities remaps them.

| Argument | Type | Required | Description |
|---|---|---|---|
| `ids` | array | yes | Ids (or names) of the entities to copy; each is copied with all its children. |
| `primary` | string | no | One of the copied entities (or one below them): scene.paste_entities returns the pasted root that holds its copy as `primary`, so the editor can select it last. |

## `scene.destroy` (modifies state)

Destroy an entity and its children.

Capabilities: read, state

Destruction is applied immediately when called outside a frame. With `expectedRevision` (the `revision` scene.get_entity returned) it is refused with code stale_revision when the entity changed since, and the hint carries the entity as it is now. Example: scene.destroy {"id":"coin_3"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff (entities added, removed, changed; field changes as JSON pointers with before and after). Default: no diff. |
| `id` | string | yes | Entity id (or name). |
| `expectedRevision` | integer | no | The entity's `revision` from scene.get_entity. Given and different from its current one: nothing is destroyed and the call fails with stale_revision. Omitted: no check. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.diff`

Since 0.61.0.

See what changed in a scene: entities added, removed and changed, field by field.

Capabilities: read

Three ways. `mark` keeps the running scene under a name; later `since` (that name) lists what changed since: entities added and removed (id, name, path) and, for the changed ones, components added or removed and every field change as a JSON pointer with `before` and `after` (op add, remove or replace). `a` and `b` (scene files) compare two files without touching the running scene; `a` alone compares the file with the running scene. Arrays compare by index. Ordering is by entity id, then field name. `limit` caps the entities listed and `maxChanges` the field changes; `counts` and `omitted` say how many there are. Example: scene.diff {"mark":"before"}, then scene.diff {"since":"before"}

Marks live in memory in the engine, at most 8 (a new one beyond that drops the oldest; the same name replaces itself) and are gone when the engine stops. An entity whose edit revision did not move since the mark is not read (`counts.notRead`, and a `note` says so): `identical` then means no edit moved a revision. Not seen: what physics, animation and script field assignments write every frame, and any code that writes component memory without calling bump_revision; the tilemap, terrain and foliage commands do bump it. `full` true reads every entity and sees all of it. Edits through commands, the editor and undo are seen. Each mark holds a full JSON copy of the scene (8 at most): on a big scene that is memory. Each entity is compared as scene.get_entity shows it, defaults included, without runtime-only values; `parent` is a field of the entity. Comparing a file with the running scene leaves out the entities scripts spawned at runtime. The scene's own settings are not compared. The scene editing commands (scene.spawn, destroy, set_parent, set_component, remove_component) take `diff: true` and return the same shape under `diff`, for the entities they touched.

| Argument | Type | Required | Description |
|---|---|---|---|
| `mark` | string | no | Keep the running scene under this name (max 64 characters) to compare with later. Alone: no other argument. |
| `since` | string | no | Compare the running scene with the mark of this name. |
| `a` | string | no | Scene file (project-relative, e.g. scenes/main.scene.json). Alone: compared with the running scene; with `b`: the 'before' file. |
| `b` | string | no | Second scene file, the 'after' side. Needs `a`. |
| `full` | boolean | no | With `since`: read every entity, not only those whose edit revision moved. Slower; use it when something that writes memory directly (see the details) may have changed the scene. Default false. |
| `limit` | integer | no | Most entities listed in each of added, removed and changed (the rest are counted in `omitted`). Default 100. |
| `maxChanges` | integer | no | Most field changes listed over all changed entities (the rest are counted in `omitted`). Default 200. |

## `scene.export_usd` (modifies state)

Since 0.77.0.

Write the open scene, or a scene or prefab file, as USD (.usda with textures, or .usdz).

Capabilities: read, writeProject

Hierarchy, meshes, materials (as UsdPreviewSurface), skeletons with their clips, blend shapes, cameras and lights, in metres with Y up. What USD text cannot say is listed in `notExpressed`: read it. Same input, same bytes. Example: scene.export_usd {"path":"scenes/main.scene.json","out":"exports/main.usdz"}

Without `path` it exports the open scene, animated fields at their rest values. A .usda writes its textures to <name>_textures/ beside it; a .usdz holds them inside. Nothing is written when any of those files exists (pass overwrite: true), and never onto a file the export reads. Sprites, text, UI, particles, terrain, scripts and physics are not written (docs/assets/ASSETS_USD.md, "Export").

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | A .scene.json or .prefab.json of the project. Omit it for the open scene. Path the command reads. |
| `out` | string | yes | The file to write, ending in .usda or .usdz. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace files that exist (never one the export reads). Default false. |

## `scene.format` (modifies state)

Rewrite scene and prefab files in the canonical compact layout, without loading them.

Capabilities: read, writeProject

Parses every *.scene.json and *.prefab.json file and writes it back exactly as the engine writes scenes (2-space indent, short arrays of numbers and strings on one line, long ones wrapped at about 100 columns, a Tilemap's `tiles` one map row per line). Run it after editing scenes or prefabs by hand so diffs stay small and the maps stay readable. Only whitespace changes: values and key order are kept, and every file is read back and compared with the original data before it is written. Nothing is loaded into the running world, so nothing else changes (files that already have the canonical layout are not touched). `paths` lists files (names ending in .scene.json or .prefab.json) or folders (searched recursively), project-relative; without `paths` the command writes NOTHING and fails (code paths_required) saying how many files would change and the first ones; `all` true formats the whole project (skipping folders that start with '.', node_modules and a top-level build/). With `check` true nothing is written: the files that are not canonical are listed (the whole project when `paths` is absent; use it in CI or to review). Example: scene.format {"paths":["prefabs"],"check":true}

A file that is not valid JSON is reported in `errors` with its file, line and column and skipped; the other files are still processed. Returns {formatted: [paths], unchanged: n, errors: [{file, line?, column?, message, hint?}], notes?}, or with `check`: {notCanonical: [paths], unchanged: n, errors, notes?}. With `check` and `strict` the command FAILS (error code not_canonical, the message lists the files, the hint says to run scene.format without `check`) when any file is not canonical: `factoria call` exits non-zero, so a CI step can gate on it. project.validate lists the non-canonical ones in one informational note (not a warning).

| Argument | Type | Required | Description |
|---|---|---|---|
| `paths` | array | no | Scene/prefab files or folders (recursive), project-relative; without `check` they are written, so they stay inside the project and out of the managed folders (.git, .factoria/ except .factoria/tmp). Needed to write: without it (and without all or check) the command fails and writes nothing. |
| `all` | boolean | no | true = format every *.scene.json and *.prefab.json of the project (instead of paths). Writing the whole project always takes this or paths. Default false. |
| `check` | boolean | no | true = write nothing, only list (notCanonical) the files whose layout differs from the canonical one (the whole project when paths is absent). Default false. |
| `strict` | boolean | no | With check: fail with error code not_canonical when any file is not canonical, instead of only listing it. Ignored without check. Default false. |

## `scene.get_entity`

Get one entity with every component field (including defaults and runtime values) and its revision.

Capabilities: read

Accepts the entity id or its name. `revision` is the entity's edit revision: a number that changes whenever a command, the editor's Inspector, undo or a script adds or removes a component, sets component fields, renames or re-ids it, enables or disables it or moves it in the hierarchy (not the movement that physics, feel and animation write every frame). Pass it as `expectedRevision` to scene.set_component, scene.remove_component, scene.set_parent or scene.destroy to refuse the edit when somebody else changed the entity since you read it. Example: scene.get_entity {"id":"player"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Entity id (or name). |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.import_ascii` (modifies state)

Build a Tilemap level and the objects standing on it (coins, enemies, spawn points) from ASCII rows and a legend.

Capabilities: read, state

Author a tile level as text. `rows` is the map, one string per row, ONE CHARACTER PER TILE, row 0 = the TOP row (all rows the same length). `legend` maps each character to a tile index (integer) or to an object: {"tile"?: int, "prefab"?: "prefabs/x.prefab.json", "id"?: "player", "overrides"?: {component patches}, "offset"?: [dx, dy]}. '.' and ' ' are empty tiles unless the legend defines them. A glyph with a `tile` draws that tile; with a `prefab` it also spawns the prefab at the CENTRE of its cell (a glyph may have both; a prefab-only glyph leaves the tile empty). `overrides` patch the prefab's components per glyph; `offset` shifts the object (world units) from the cell centre. The tilemap is the entity `entity` (default "tilemap"): created when missing, updated when it exists; `tilemap` sets its Tilemap fields (tileset, tileSize, projection, groundHeight, groundOffset, margin, spacing, columns, solidTiles, color, layer; columns is optional: left at 0 it is derived from the tileset width, tileSize.x, margin and spacing).

Its position is the map's TOP-LEFT corner (+Y up, like Tilemap everywhere; an isometric map's position is its TOP corner, and objects stand at the centres of its diamonds); pass `position` (+ `anchor`: top-left, bottom-left or center) to place it, e.g. anchor bottom-left at [0,0] puts the level's floor at y=0. Objects are ordinary top-level entities that save with the scene; ids are `id` from the legend (unique objects such as "player") or generated in row-major order as <prefab name>_<n> (coin_1, coin_2...); every object is tagged "tilemap:<entity>". With `replace` (default true) the objects of earlier imports into the same tilemap are destroyed first, so re-importing an edited map does not duplicate them. `legendFrom` names a JSON file with a legend shared by several maps (e.g. "levels/legend.json"); it is merged under `legend` (the map's own entry wins for a glyph) and its unused entries are not warned about. TWO WAYS TO USE IT. (1) With `path` it edits that scene FILE and nothing else: the file (or `from`, a base scene to start from; a missing `path` without `from` starts as an empty scene) is loaded into a scratch world, the map is imported into it and the result is written to `path` in the canonical layout of scene.save. The running world, audio, physics and scripts are not touched, so it is safe to call from a tool or a one-shot `factoria call` and the file can be rebuilt as often as needed. The file keeps PREFAB REFERENCES instead of expanding prefabs: each legend object is written as {"id", "prefab", "tags", "components": {the legend overrides + Transform.position}} and the prefab entries of the base scene stay as they are, so editing a prefab file changes every level without importing again and level files stay small (a scene loaded into the world still expands them). An entity that `edits` touches is written as its prefab plus the differences (the edit). `dryRun` writes nothing and returns the scene JSON in `scene`. `edits` (file mode only) patches components of that scene's entities right after the map is imported and before the write, e.g. the camera and sky colour of a base scene: {"<entity id>": {"<Component>": {field: value}}}, each entry exactly scene.set_component (a missing component is added, only the given fields change, and a value outside a field's range is refused; Script.props is replaced as a whole unless the edit has "$merge": true next to its fields, e.g. {"level": {"Script": {"$merge": true, "props": {"levelIndex": 3}}}}, which merges the given props into the current ones as an RFC 7386 JSON merge-patch: other props stay, null deletes one); a wrong entity, component or field fails the call naming it, with suggestions, and writes nothing. If the file has load errors the call fails instead of dropping them. (2) Without `path` it changes the RUNNING world (like scene.spawn); `save` then also writes the current scene file like scene.save, so it needs a scene you chose (--scene or scene.load): when the running scene is only the project's mainScene loaded by default, `save` is refused (error unsafe_save) instead of overwriting it. With `path`, `save` is ignored: the file is always written. Nothing is changed when an argument is wrong: errors name the row/column, the glyph, the legend and suggestions. Returns {tilemap, created, width, height, tileCount, spawned:[{id, prefab, glyph, cell:[col,row], position:[x,y]}], removed, tag, warnings, notes?, saved?} plus, with `path`, {path, from (the file it started from, null = empty scene), entityCount, dryRun, scene? (dryRun)}. Example: scene.import_ascii {"rows":["..........","...o..o...",".P......o.","##########"],"legend":{"#":0,"o":{"prefab":"prefabs/coin.prefab.json"},"P":{"prefab":"prefabs/player.prefab.json","id":"player"}},"tilemap":{"tileset":"assets/tiles.png","tileSize":[32,32],"solidTiles":[0]},"anchor":"bottom-left","position":[0,0],"path":"scenes/level1.scene.json","from":"levels/base.scene.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rows` | array | yes | The map: one string per row, one character per tile, row 0 = TOP row, all rows the same length. |
| `legend` | object | no | Glyph -> tile index (integer, -1 = empty) or {tile?: int, rotate?: 0\|90\|180\|270 (clockwise), flipX?: bool, flipY?: bool, prefab?: 'prefabs/x.prefab.json', id?: 'player', overrides?: {Component: {fields}}, offset?: [dx, dy]}. '.' and ' ' mean empty unless defined here. |
| `legendFrom` | string | no | Project-relative JSON file with a SHARED legend (e.g. levels/legend.json: {"#": 0, "o": {"prefab": "prefabs/coin.prefab.json"}}), merged UNDER `legend`: the map's own entries win for the same glyph. Entries only the shared file defines are not warned about when unused. `legend` may then be omitted. |
| `tilemap` | object | no | Tilemap field values (tileset, tileSize, projection, groundHeight, groundOffset, margin, spacing, columns, solidTiles, color, layer) applied to the new or existing tilemap. The grid itself comes from rows/legend. |
| `entity` | string | no | Id of the tilemap entity: created if missing, updated if it exists. Default "tilemap". |
| `replace` | boolean | no | Destroy the objects spawned by earlier imports into this tilemap (tag tilemap:<entity>) first, so re-importing does not duplicate them. false keeps them. Default true. |
| `path` | string | no | File mode: project-relative scene file (e.g. scenes/level1.scene.json) to edit, inside the project (absolute paths need writeAnywhere). It is loaded into a scratch world, the map is imported into it and it is written back; the running world is not touched. Does not exist yet (and no `from`): starts as an empty scene. Writable places only (not .factoria/ except .factoria/tmp/). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `from` | string | no | File mode (needs `path`): scene file to start from instead of `path`, e.g. a base scene with settings, camera and HUD but no map. `path` is then replaced by the result. Must exist. |
| `dryRun` | boolean | no | File mode (needs `path`): write nothing and return the resulting scene JSON in `scene`. Needs no writeProject: `path` is only read. Default false. |
| `edits` | object | no | File mode (needs `path`): {entity id: {Component: {field: value}}} applied to the scene after the map is imported and before it is written, each entry like scene.set_component (e.g. {"camera": {"Camera": {"clearColor": [0.5, 0.7, 0.9, 1]}}}). Add "$merge": true inside a component's entry to MERGE Script.props (RFC 7386: other props stay, null deletes a key) instead of replacing it: {"level": {"Script": {"$merge": true, "props": {"levelIndex": 3}}}}. A wrong entity/component/field fails and nothing is written. |
| `save` | boolean | no | Running-world mode: also write the current scene file (like scene.save). Refused when the running scene is only the default mainScene (no --scene, no scene.load): pass `path` instead. Ignored when `path` is given. Default false. |
| `position` | array | no | [x, y] (or [x, y, z]) world position of the map's anchor point. Default: a new tilemap sits at [0,0] (its top-left corner); an existing one stays where it is. |
| `anchor` | string ["top-left","bottom-left","center"] | no | Which point of the map is placed at `position` (assumes an unrotated map). Default top-left, the Tilemap entity's own origin. |
| `discardUnsaved` | boolean | no | Only the editor looks at this: while the open scene has unsaved changes it refuses to write that scene's file (`path`) unless true, which drops them. Elsewhere it is ignored. Default false. |

## `scene.import_map` (modifies state)

Since 0.56.0.

Import a Tiled (.tmx, .tmj) or LDtk (.ldtk) map into a scene file: Tilemap entities per layer, the objects as entities or prefab instances, collision and animation from the tilesets, LDtk auto-layer rules as Tilemap rules; importing an edited map again keeps what was changed in the engine.

Capabilities: read, state

Reads `file` and writes the scene file `scene` (created when missing; the running world is not touched, so it is safe from a one-shot `factoria call`): a parent entity, one Tilemap child per tile, IntGrid or auto layer and tileset, one group entity per object layer and one entity per object. Staggered and hexagonal maps are refused. Re-importing keeps what changed in the engine (`<scene>.import.json`, `kept`, `force`); `dryRun` writes nothing. Details: docs/assets/ASSETS_IMPORT_MAPS.md, "What becomes what".

Tilemaps get the tileset image (it must be inside the project), tileSize, columns, margin, spacing, the tiles with their flips, the tileset's animations (tileAnimations) and collision (whole-cell rectangles go to solidTiles, other shapes to tileShapes), opacity and tint as color, the layer offset as the entity's position, parallax as a Parallax component; Tilemap.layer counts up from -10, and a layer that uses several tilesets becomes one Tilemap per tileset. An LDtk IntGrid becomes the `logic` layer with `rules.values` from the value names, and the auto-layer rules become `rules` (pattern, tiles, chance, flips, stop, every, everyOffset); LDtk's own computed tiles are kept in `tiles`. A rule that cannot be translated is listed in `untranslatedRules` with the reason; the rules are then checked (check_tile_rules) and the issues returned in `checkIssues`. `mapping` says what each object becomes: {"<type, name or *>": {"prefab"?: "prefabs/x.prefab.json", "components"?: {"Component": {fields}}, "collider"?: true, "skip"?: true}}. The key is tried against the object's type (Tiled class, LDtk entity), then its name, then "*". With a prefab the object is written as a prefab reference ("components" are the overrides); without a mapping an object is a plain entity with a Transform, the type as a tag and no collider. "collider": true adds a static RigidBody2D and a Collider2D from the object's shape (rectangle: box, circle-shaped ellipse: circle, anything else: its bounding box, with a warning). Custom properties go to fields of the mapped components (and of the prefab's components) whose name matches, ignoring case, spaces and underscores; the others are listed in `unplacedProperties` with a did-you-mean (there is no generic key/value component). Object positions: Tiled's y axis points down, the engine's up, so y is negated; the entity stands at the centre of a rectangle or ellipse. An LDtk project with several levels needs `level`. RE-IMPORT: `<scene>.import.json` next to the scene remembers, per imported entity and field, a hash of what the import wrote. Importing again updates a field that is still as the import wrote it, keeps a field changed in the engine and lists it in `kept` (a tile grid is one field: a hand-painted layer is kept whole, with the hint to pass `force`), leaves an entity deleted in the engine deleted (`deletedInEngine`), never touches entities added in the engine, and removes an entity that left the map only if nothing changed on it (`removed`, else `kept`). `force` is a list of layer names, entity ids or "*": what it matches is overwritten with the map's version (and recreated when deleted). `dryRun` does everything but write, so its `kept`, `removed` and `entities` are exactly what the real call would report. Returns {saved?, dryRun, file, scene, lock, root, map, counts, layers, entities:[{id,key,name,action}], kept, removed, deletedInEngine, untranslatedRules, checkIssues, unplacedProperties, warnings (each with the map file and place), notes?}; a list longer than its cap has a `<name>Total`. Limits: 4 Mi tile cells per import, 200 listed items per list. Example: scene.import_map {"file":"maps/level1.tmj","scene":"scenes/level1.scene.json","mapping":{"Coin":{"prefab":"prefabs/coin.prefab.json"},"Wall":{"components":{},"collider":true},"Debug":{"skip":true}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | yes | Project-relative map file: .tmx or .tmj (Tiled, with its .tsx/.tsj/.tx files) or .ldtk (LDtk, with external levels). Path the command reads. |
| `scene` | string | yes | Project-relative scene file to write; created when it does not exist. Its import record is <scene without .scene.json>.import.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `level` | string | no | LDtk: the level to import (its name or iid). Needed when the project has several levels. |
| `into` | string | no | Id and name of the parent entity of the import (default: the map's name). An entity of that id that already exists is used as it is. |
| `mapping` | object | no | What each object becomes, by type, name or "*": {"prefab"?: file, "components"?: {Component: {fields}}, "collider"?: bool, "skip"?: bool}. |
| `rootDir` | string | no | Project-relative folder the map's tilesets and templates may live under (default: the whole project). A reference outside it is refused with a warning. Path the command reads. |
| `force` | array | no | Re-import only: layer names, entity ids or "*" whose fields are overwritten with the map's even where they were changed in the engine, and entities deleted in the engine are created again. |
| `dryRun` | boolean | no | Write nothing; return what the import would do. Needs no writeProject: the scene is only read. Default false. |

## `scene.list_entities`

List entities (id, name, tags, components, revision) with optional filters.

Capabilities: read

Filters: name (substring, case-insensitive), tag (exact), component (name). limit defaults to 100. Each entity carries its `revision` (see scene.get_entity). Use scene.get_entity for full data. Example: scene.list_entities {"tag":"enemy","limit":20}

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | no | Substring of the entity name or id. |
| `tag` | string | no | Only entities having this tag. |
| `component` | string | no | Only entities having this component, e.g. RigidBody2D. |
| `limit` | integer | no | Maximum entities returned. Default 100. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.load` (modifies state)

Replace the running scene with a scene file.

Capabilities: read, state

Loads immediately (outside a frame) or at the end of the current frame. Like scene.reload it first re-reads script modules and factoria.json input actions that changed on disk and clears script errors. Load problems are returned in `messages`. `props` (a JSON object) is handed to the new scene's scripts: game.sceneProps() returns it from their first start(). A reload (scene.reload, hot reload) keeps the props; a scene.load without props gives the scene none. `async`: true reads the scene's files in the background first (docs/PERFORMANCE.md, "Background loading") and answers at once with `loadId`; the switch happens at the end of the frame the files are ready, in the frames the game runs (load.status shows the progress, load.cancel stops it). A later scene.load replaces it. Example: scene.load {"path":"scenes/level2.scene.json","props":{"difficulty":"hard"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative scene path. |
| `props` | object | no | Plain JSON the new scene's scripts read with game.sceneProps() (default: none, {}). |
| `async` | boolean | no | Read the scene's files in the background and switch once they are ready (answers {async, loadId} at once). Default false: load now (or at the end of the frame). Default false. |
| `discardUnsaved` | boolean | no | Only the editor looks at this: while the scene has unsaved changes it refuses this command unless true, which drops them. Elsewhere there is nothing to drop and it is ignored. Default false. |

## `scene.paste_entities` (modifies state)

Since 0.30.0.

Create the entities of a scene.copy_entities text in the running world.

Capabilities: read, state

`text` is what scene.copy_entities returned, from this scene or another. Every pasted entity gets an id that is free here (the copied id when it is free, else the next number: coin_3 -> coin_4). Entity fields that name an entity of the copied set name its new copy; a field that names an entity outside the set keeps it when this scene has an entity with that id and is cleared when it has not (listed in `cleared`). The pasted roots go under `parent` (null or "" = top level), or with keepParents under the parent each had when copied (top level when that parent is gone); without either, at the top level. Returns {ids, count, cleared, primary?, messages?}: `ids` are the new roots in the order of the text; `primary` is the pasted root that is or holds the copy of the entity scene.copy_entities got as `primary`. Nothing is created when anything is wrong. Example: scene.paste_entities {"text":"<what scene.copy_entities returned>","parent":"level"}

`nameSuffix` is appended to the name of every pasted root (an unnamed one becomes "Entity" + suffix): nameSuffix " copy" with keepParents is a duplicate. `parent` and keepParents together are refused. A text that is not an entity clipboard (not JSON, another `format`, another version) is an error that names the JSON pointer of the problem; a text with a "prefab" key, a `$prefab` path outside the project or more than 64 levels of children is refused. Only Entity fields are remapped: an id inside a Json field (Script.props, for example) is copied as it is. `cleared` entries are {entity, component, field, target}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `text` | string | yes | The text scene.copy_entities returned (the system clipboard in the editor). |
| `parent` | any | no | Id of the entity the pasted roots go under; null or "" = top level. Not with keepParents. |
| `keepParents` | boolean | no | Put each pasted root under the parent it had when copied, when that entity exists here. Not with parent. Default false. |
| `nameSuffix` | string | no | Appended to the name of every pasted root, e.g. " copy". |

## `scene.place_ascii` (modifies state)

Since 0.25.0.

Build a Tilemap level and the objects standing on it into the RUNNING world from ASCII rows and a legend; never writes a file.

Capabilities: read, state

Builds an ASCII level in the running world (like scene.spawn): the map and the objects of the legend are created, the scene file is never touched, so scripts of a game may call it (tilemap.generate with `place` does). It takes the arguments of scene.import_ascii (the authoring command of the editor, the CLI and MCP, which can also write a scene file) except `path`, `from`, `edits`, `dryRun` and `save`, which are refused. `rows` is the map, row 0 = the TOP row, one character per tile; `legend` maps a character to a tile index or to an object {tile?, prefab?, id?, overrides?, offset?}; `entity` is the Tilemap entity (default "tilemap"), `tilemap` its fields, `position` + `anchor` where the map goes, `replace` destroys the objects of earlier imports into the same tilemap. Returns {tilemap, created, width, height, tileCount, spawned:[{id, prefab, glyph, cell:[col,row], position:[x,y]}], removed, tag, warnings, notes?}. Example: scene.place_ascii {"rows":["....","#oo#"],"legend":{"#":0,"o":{"prefab":"prefabs/coin.prefab.json"}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `rows` | array | yes | The map: one string per row, one character per tile, row 0 = TOP row, all rows the same length. |
| `legend` | object | no | Glyph -> tile index (integer, -1 = empty) or {tile?: int, rotate?: 0\|90\|180\|270 (clockwise), flipX?: bool, flipY?: bool, prefab?: 'prefabs/x.prefab.json', id?: 'player', overrides?: {Component: {fields}}, offset?: [dx, dy]}. '.' and ' ' mean empty unless defined here. |
| `legendFrom` | string | no | Project-relative JSON file with a SHARED legend (e.g. levels/legend.json: {"#": 0, "o": {"prefab": "prefabs/coin.prefab.json"}}), merged UNDER `legend`: the map's own entries win for the same glyph. Entries only the shared file defines are not warned about when unused. `legend` may then be omitted. |
| `tilemap` | object | no | Tilemap field values (tileset, tileSize, projection, groundHeight, groundOffset, margin, spacing, columns, solidTiles, color, layer) applied to the new or existing tilemap. The grid itself comes from rows/legend. |
| `entity` | string | no | Id of the tilemap entity: created if missing, updated if it exists. Default "tilemap". |
| `replace` | boolean | no | Destroy the objects spawned by earlier imports into this tilemap (tag tilemap:<entity>) first, so re-importing does not duplicate them. false keeps them. Default true. |
| `position` | array | no | [x, y] (or [x, y, z]) world position of the map's anchor point. Default: a new tilemap sits at [0,0] (its top-left corner); an existing one stays where it is. |
| `anchor` | string ["top-left","bottom-left","center"] | no | Which point of the map is placed at `position` (assumes an unrotated map). Default top-left, the Tilemap entity's own origin. |

## `scene.preload` (modifies state)

Since 0.19.0.

Read a scene's files in the background, so a later scene.load waits for nothing.

Capabilities: read, state

Starts a background load of the scene file and everything it uses (prefabs, materials, scripts, models, textures, fonts, sounds): the IO thread reads them and jobs decode them while frames run; each frame the main thread uploads a share to the GPU (docs/PERFORMANCE.md, "Background loading"). Answers at once with `loadId` and the load's status; it advances in the frames the game runs (game.step, play.auto, a running window). The files stay ready until the second scene load after the preload finished (load.cancel drops them earlier). A missing scene is an error with "did you mean". Example: scene.preload {"path":"scenes/level2.scene.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative scene path, e.g. scenes/level2.scene.json. |

## `scene.reload` (modifies state)

Reload the current scene from disk (discards runtime changes).

Capabilities: read, state

Resets the world to the saved scene file. Also re-reads what changed on disk: script modules (and the modules importing them), factoria.json input actions, fixedHz, deadzone and ui.scale; script errors are cleared. Example: scene.reload {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `discardUnsaved` | boolean | no | Only the editor looks at this: while the scene has unsaved changes it refuses this command unless true, which drops them. Elsewhere there is nothing to drop and it is ignored. Default false. |

## `scene.remove_component` (modifies state)

Remove a component from an entity.

Capabilities: read, state

Transform and EntityInfo cannot be removed. With `expectedRevision` (the `revision` scene.get_entity returned) it is refused with code stale_revision when the entity changed since, and the hint carries the component as it is now. Example: scene.remove_component {"id":"player","component":"Script"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff (entities added, removed, changed; field changes as JSON pointers with before and after). Default: no diff. |
| `id` | string | yes | Entity id (or name). |
| `component` | string | yes | Component name, e.g. Script. |
| `expectedRevision` | integer | no | The entity's `revision` from scene.get_entity. Given and different from its current one: nothing is removed and the call fails with stale_revision. Omitted: no check. |

## `scene.save` (modifies state)

Save the running world to a scene file (current scene path by default).

Capabilities: read, writeProject

Writes canonical scene JSON (only non-default fields, except settings.gravity2D and settings.gravity3D, which are always written so the file shows the gravity the level uses). Files inside .factoria/ belong to the engine and its tools: only the scratch folder .factoria/tmp/ may be written there (the same rule as fs.write and fs.delete). To change a scene FILE without touching the running world use scene.import_ascii (CLI, editor, MCP) with `path`. Example: scene.save {"path":"scenes/snapshot.scene.json"}. Entities a script created at runtime (world.spawn, world.spawnPrefab) and their children are NOT written: the script builds them again when the scene loads, so saving them would duplicate them. The result lists them under `skippedSpawned` (count, first ids) with a hint; pass includeSpawned:true only to bake them into the file on purpose (then the script must not spawn them again). Entities made with scene.spawn, the editor or other authoring commands are always saved. An entity made from a prefab (a scene entry {"prefab": ...}, scene.spawn with `prefab`) is written as {"id", "prefab", only the fields that differ from the prefab} so later changes of the prefab file still reach the scene; the rare instance whose differences that form cannot express (a part of the prefab removed, a child added under a part of it) is written inline and listed under `expandedPrefabs` with the reason.

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | Project-relative output path, inside the project (absolute paths need writeAnywhere, the managed folders are refused). Default: the current scene. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `includeSpawned` | boolean | no | Also write the entities scripts spawned at runtime (world.spawn / world.spawnPrefab) and their children. Default false: they are left out, because the script spawns them again on load. Default false. |

## `scene.set_component` (modifies state)

Add a component to an entity (if missing) and set the given fields.

Capabilities: read, state

`fields` is a partial object; unspecified fields keep their value. A value outside a field's range (see api.components) is refused, and a bad field changes nothing: errors name the field, the allowed values and the range. A field with free-form JSON content (Script.props) is REPLACED as a whole by default; with `merge` true `fields` is an RFC 7386 JSON merge-patch instead: an object for such a field is merged into the current one recursively (keys you do not mention stay, a null value deletes the key), and a null for any other field resets it to its default. Example: scene.set_component {"id":"player","component":"Sprite","fields":{"color":"red"}}; change one prop and keep the rest: scene.set_component {"id":"level","component":"Script","fields":{"props":{"levelIndex":3,"oldProp":null}},"merge":true}. The scene's own settings are the component "SceneSettings", written with NO `id`: scene.set_component {"component":"SceneSettings","fields":{"skyMaterial":"materials/dusk.material.json"}}. To not overwrite somebody else's change (another chat, the editor), read the entity first and pass its `revision` as `expectedRevision`: when the entity changed since, the call fails with code stale_revision, changes nothing and the hint carries the component as it is now; the result carries the new `revision`. Without it nothing is checked.

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff (entities added, removed, changed; field changes as JSON pointers with before and after). Default: no diff. |
| `id` | string | no | Entity id (or name). Required for every component except SceneSettings, which belongs to the scene: leave it out. |
| `component` | string | yes | Component name, e.g. Transform, Sprite, RigidBody2D. |
| `fields` | object | no | Field name -> value. |
| `merge` | boolean | no | true = read `fields` as an RFC 7386 JSON merge-patch: objects (Script.props) merge into the current value recursively, null deletes a key (or resets a plain field to its default). false = every given field is replaced as a whole. Default false. |
| `expectedRevision` | integer | no | The entity's `revision` from scene.get_entity. Given and different from its current one: nothing is written and the call fails with stale_revision (the hint has the current component). Omitted: no check. Not for SceneSettings. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.set_components` (modifies state)

Since 0.84.0.

Set fields of one component on several entities at once, all of them or none.

Capabilities: read, state

What scene.set_component does to one entity, done to each of `entities` in one call: each has its own `fields` (a partial object, as there) and, when you read it before, its `expectedRevision`. The component is added where it is missing. Everything is checked as scene.set_component checks it; one entity that is not there, is listed twice, changed since you read it or refuses a value fails the call with its place in the list (/entities/3) and nothing is written. In the editor the call is one undo step. Not for SceneSettings. Example: scene.set_components {"component":"Transform","entities":[{"id":"a","fields":{"position":[1,0,0]}},{"id":"b","fields":{"position":[2,0,0]}}]}. The result has `count` and the new `revisions`, in the order of the list.

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff. Default: no diff. |
| `component` | string | yes | Component name, e.g. Transform, Sprite. |
| `entities` | array | yes | The entities to write, each once. |
| `merge` | boolean | no | true = read every `fields` as an RFC 7386 JSON merge-patch, as scene.set_component does. Default false. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.set_element` (modifies state)

Since 0.84.0.

Set one element of an array field of a component.

Capabilities: read, state

For a long array (Tilemap tiles, MorphWeights weights, a list of points) this writes the one element where it is, where scene.set_component takes the whole array again. The value is checked as scene.set_component checks it, the array keeps its size (an index past the end is refused) and a bad value changes nothing. Example: scene.set_element {"id":"level","component":"Tilemap","field":"tiles","index":12,"value":3}. The result has the `value` now there, the `previous` one and the new `revision`.

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff. Default: no diff. |
| `id` | string | yes | Entity id (or name). |
| `component` | string | yes | Component name, e.g. Tilemap. |
| `field` | string | yes | An array field of it, or a field that holds a JSON list. |
| `index` | integer | yes | The element, from 0. |
| `value` | any | yes | Its new value: a number for a number array, any JSON for a JSON list. |
| `expectedRevision` | integer | no | The entity's `revision` from scene.get_entity. Given and different from its current one: nothing is written and the call fails with stale_revision. Omitted: no check. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `scene.set_parent` (modifies state)

Since 0.2.0.

Move an entity under another entity, or to the top level of the scene.

Capabilities: read, state

`parent` null or "" makes it a root. By default (`keepWorldTransform` true) the entity stays where it is on screen: its local Transform is recomputed for the new parent; with false the local Transform is kept, so the entity moves with the new parent. Into a parent that lays its children out (a Panel with a `layout`, a ScrollList) a widget's Transform.position becomes [0, 0] and the result says `positionReset` true. The entity becomes the LAST child unless `index` says where; moving under the SAME parent changes only the order. A cycle is refused. Example: scene.set_parent {"id":"coin_3","parent":"chest"}

The exception (with `keepWorldTransform` true, into a DIFFERENT parent that lays its children out) applies to a widget and to a screen-space Text, Sprite or Shape2D: the position goes to its slot, as the layout would have put it, rotation and scale are kept. That decision looks only at the child's component type and space (ui_layout_places): the layout skips an inactive child, and a Text with no text or a Sprite with no size, which therefore also get position [0, 0] without being placed. `index` counts the new parent's other children (0 = first; index 0 on the last child makes it first); an index below 0 or above the number of other children is refused, and `index` needs a parent (top-level order is creation order). Scene files keep the order. A parent that is the entity itself or one of its children is refused (a cycle), and so is an entity being destroyed this frame or a new parent being destroyed. With `expectedRevision` (the `revision` scene.get_entity returned for the moved entity) the move is refused with code stale_revision when that entity changed since; the hint carries the entity as it is now, and the result carries its new `revision`.

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff (entities added, removed, changed; field changes as JSON pointers with before and after). Default: no diff. |
| `id` | string | yes | Entity id (or name) to move. |
| `parent` | any | no | New parent's id (or name); null or empty = top level. |
| `keepWorldTransform` | boolean | no | true = keep the world position, rotation and scale (the local Transform changes); false = keep the local Transform. Default true. |
| `index` | integer | no | Place among the new parent's other children (0 = first). Omitted = last. Needs a parent. |
| `expectedRevision` | integer | no | The moved entity's `revision` from scene.get_entity. Given and different from its current one: nothing moves and the call fails with stale_revision. Omitted: no check. |

## `scene.spawn` (modifies state)

Create an entity from entity JSON, or instantiate a prefab at a position.

Capabilities: read, state

Either pass entity JSON ({name, id?, tags?, components:{...}}) or {prefab, position?}. Optional parent id. Returns the created entity (with defaults) plus load messages. Example: scene.spawn {"name":"Coin","components":{"Transform":{"position":[100,50,0]},"Shape2D":{"shape":"circle","size":[20,20],"color":"gold"}}}  or  scene.spawn {"prefab":"prefabs/enemy.prefab.json","position":[300,0]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `diff` | boolean | no | true = the result also carries `diff`: what this call changed, in the shape of scene.diff (entities added, removed, changed; field changes as JSON pointers with before and after). Default: no diff. |
| `prefab` | string | no | Project-relative prefab path to instantiate. |
| `position` | array | no | [x, y] or [x, y, z] world position (Transform.position). |
| `entity` | object | no | Entity JSON; alternatively put its fields (name, components...) at top level. |
| `parent` | string | no | Parent entity id. |
| `index` | integer | no | Place among the parent's children (0 = first, up to their count). Omitted = last. Needs parent. |
| `overrides` | object | no | With prefab: patches for the prefab's children, keyed by child id, name or path (see docs/MENUS.md). |
| `name` | string | no |  |
| `id` | string | no |  |
| `tags` | array | no |  |
| `components` | object | no | Component name -> field object. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `skin.auto_weights` (modifies state)

Since 0.7.0.

Write the skin's automatic weights out as explicit ones, to paint over with skin.set_weights.

Capabilities: read, state

Computes what SpriteSkin.weights "auto" would give every vertex of the full mesh grid (each vertex follows its nearest bones, up to 4) and stores it in SpriteSkin.weights as [boneIndex, weight, ...] per vertex, row-major from the top row (vertex = row * (columns + 1) + column). The picture does not change. The skin must be bound (skin.bind). Result: {entity, vertices, columns, rows, bones}. Example: skin.auto_weights {"entity":"leg"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The skinned Sprite entity (id or name). |

## `skin.bind` (modifies state)

Since 0.7.0.

Skin a Sprite to bones: add the SpriteSkin, name its bones and bind it at the pose they have now.

Capabilities: read, state

Adds a SpriteSkin to the Sprite entity `entity` if it has none, sets its bones and records the bind pose (skin_bind): the sprite looks the same until a bone moves from where it is now. Name the bones with `bones` (ids or names, the order is the weight order) or give `root`, a bone: it and every Bone2D below it, depth first. `mesh` [columns, rows] sets Sprite.meshColumns / meshRows (a skin needs a mesh grid, or SpriteSkin.outline). The weights stay as they are ("auto" by default; skin.auto_weights writes them out to paint). Result: {entity, bones: [ids], mesh: [columns, rows] | null, note?}. Example: skin.bind {"entity":"leg","root":"thigh","mesh":[4,8]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The Sprite entity to skin (id or name). |
| `bones` | array | no | Bone ids or names, in weight order. |
| `root` | string | no | A bone: use it and all the Bone2D entities below it. |
| `mesh` | array | no | [columns, rows] of the Sprite's mesh grid. |

## `skin.set_weights` (modifies state)

Since 0.7.0.

Paint the bone weights of chosen vertices: set, add or smooth.

Capabilities: read, state

`vertices` are grid vertex numbers (row * (columns + 1) + column, row 0 on top), "all", or {"rect": [x0, y0, x1, y1]} (every vertex inside that rectangle of the sprite's local space, +Y up). `bone` is a bone index in SpriteSkin.bones or its name. Modes: `set` gives the bone `weight` (0..1) and scales the vertex's other bones to fill the rest; `add` adds `weight` (negative removes) to the bone's weight; `smooth` moves every weight `weight` (default 0.5, 0..1) of the way toward the average of the vertex's grid neighbours (`bone` is not needed). Afterwards each vertex keeps its 4 heaviest bones, weights under 0.001 dropped, summing to 1. Automatic weights are written out first when the skin still says "auto". Result: {entity, changed, mode}. Example: skin.set_weights {"entity":"leg","vertices":{"rect":[-8,0,8,12]},"bone":"thigh","weight":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The skinned Sprite entity (id or name). |
| `vertices` | any | yes | Array of vertex numbers, "all", or {"rect": [x0, y0, x1, y1]} in the sprite's local space. |
| `bone` | any | no | Bone index in SpriteSkin.bones, or the bone's name or id. Not needed for smooth. |
| `weight` | number | no | set: the new weight 0..1. add: the amount to add (may be negative). smooth: how far toward the neighbours' average, 0..1 (default 0.5). |
| `mode` | string ["set","add","smooth"] | no | How the weight is applied. Default "set". |

## `softbody.outline_from_sprite` (modifies state)

Since 0.75.0.

Trace a SoftBody2D outline around the opaque pixels of the entity's Sprite.

Capabilities: read, state

Writes SoftBody2D.points (shape polygon) from the alpha of what the Sprite shows (its region or animator frame, with flipX / flipY, size and pivot), adding a SoftBody2D (preset jelly) when the entity has none. The outline covers every pixel with alpha >= `alpha`, holes filled, with `points` points spread along it. The entity moves to the centre of the outline and Sprite.pivot and the children are moved back, so nothing moves on screen; dents are cleared. An empty picture or one in several separate parts is an error. Result: {entity, points, centre: [x, y] (where the new origin was in the old local space), added?}. Example: softbody.outline_from_sprite {"entity":"blob","points":20}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The Sprite entity (id or name). |
| `points` | integer | no | Points of the outline. Default 24. |
| `alpha` | integer | no | A pixel belongs to the body when its alpha (0..255) is at least this. Default 128. |

## `spline.connect` (modifies state)

Since 0.65.0.

Join the ends of 2 to 6 splines at one point and add the junction that fills the gap.

Capabilities: read, state

Moves one end of each named spline (the first or the last point) to one point, creates an entity with a SplineJunction that names them (the engine then builds the rounded surface and cuts every SplineMesh on those splines back, docs/modeling/MODELING_SPLINES.md, "Junctions"). `splines`: a list of ids or names, or of {"spline", "end": "start"|"end"|"auto"}. `end` auto (default) takes the end nearest to `point`; without `point` every end must be named, and the point is the mean of the named ends. A spline end that is more than `maxMove` metres (default 20) from the point is refused, so a wrong name does not drag a road across the map. Result: {junction, point, arms:[{spline, end, moved}]}. Example: spline.connect {"splines": [{"spline": "north", "end": "end"}, {"spline": "east", "end": "start"}, "south"], "point": [0, 0, 0], "cornerRadius": 3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `splines` | array | yes | 2 to 6 roads: ids or names of entities with a Spline, or {"spline": id, "end": "start"\|"end"\|"auto"}. |
| `point` | array | no | [x, y, z] world position of the junction. Default: the mean of the named ends (every end must then be named). |
| `maxMove` | number | no | The farthest, in metres, an end may be moved. Default 20. |
| `cornerRadius` | number | no | Radius of the rounded corners, metres. Default 2. |
| `id` | string | no | Id of the junction entity. Default: Junction, Junction2, ... |

## `spline.info`

Since 0.65.0.

The length, shape and bounds of the Spline on an entity.

Capabilities: read

Returns {entity, length, closed, space ("3d" or "2d"), points (how many are used), bounds {min, max}} for the Spline component of `entity`. `length` is in the spline's own metres (a scaled entity is longer or shorter in the world); `bounds` is the box around the centreline, in `space` "local" (default) or "world" (the box of the world-space curve's corners: a rotated spline gets a looser box). Use it before spline.sample to know the range of `distance`. Example: spline.info {"entity":"road"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id (or name) of the entity that has the Spline. |
| `space` | string ["local","world"] | no | The space of bounds. Default "local". |

## `spline.nearest`

Since 0.65.0.

The point of a Spline nearest to a point.

Capabilities: read

Returns {entity, distance, position, squaredDistance} for the point of the curve nearest to `point` ([x, y, z], or [x, y] with z = 0; a 2d spline ignores z): `distance` along the curve, `position` on it and the squared metres between them, all in `space` "local" (default) or "world" (the point is given in the world and the Transform of the entity applied; `distance` stays in the spline's own metres). `from` and `to` (distances) look only at that part of the curve. Cheap: about log(table) steps, so call it per texel or per frame. Example: spline.nearest {"entity":"road","point":[3,0,4],"space":"world"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id (or name) of the entity that has the Spline. |
| `point` | array | yes | The query point [x, y, z]. |
| `space` | string ["local","world"] | no | The space of point and results. Default "local". |
| `from` | number | no | Look only at the curve from this distance on (metres). |
| `to` | number | no | Look only at the curve up to this distance (metres). |

## `spline.sample`

Since 0.65.0.

Places and frames along a Spline: by distance, a list of distances, or every `step` metres.

Capabilities: read

Give exactly one of `distance` (a number), `distances` (a list) or `step` (metres between samples, from 0 to the end). Returns {entity, length, closed, space, samples: [{distance, position, tangent, up, right, roll, width}]}: the place, the unit direction of travel, the frame (`up` has the roll of the points applied, `right` is cross(tangent, up); in a 2d spline `up` is +Z) and the width there. A distance past the end of an open spline clamps to it, on a closed one wraps. `space` "local" (default) is the spline's own space; "world" applies the entity's Transform (the distance stays in the spline's own metres). At most 5000 samples a call. Errors name the entity that has no Spline. Example: spline.sample {"entity":"road","distance":12.5,"space":"world"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id (or name) of the entity that has the Spline. |
| `distance` | number | no | One distance along the curve, metres. |
| `distances` | array | no | Several distances, metres. |
| `step` | number | no | Samples every step metres from 0 (an open curve also at its end). |
| `space` | string ["local","world"] | no | The space of the results. Default "local". |

## `tilemap.apply_rules` (modifies state)

Since 0.56.0.

Dress a Tilemap from its logic layer: evaluate Tilemap.rules over the whole map or a rectangle.

Capabilities: read, state

Evaluates the rules (Tilemap.rules, docs/ai-guide/AI_GUIDE_TILEMAPS.md "Rule layers") of the Tilemap on entity `id` over its logic layer (Tilemap.logic) and writes the tiles they choose into the output layers: the Tilemap itself (rules with no `target`) and the child or sibling Tilemap entities the rules name by `target`. Every cell of `rect` ({col, row, w, h}, clipped to the map; default the whole map) on each output layer is rewritten, so a cell no rule writes becomes empty (-1): hand-painted tiles on an output layer last only until the next evaluation around them. The result is deterministic: the same logic and rules give the same tiles on every run. With `auto` rules the engine does this by itself around every logic edit (each fixed step, before physics, and in the editor); call this to dress a map once, to re-dress it after changing the rules with auto off, or from a script. Refuses a Tilemap whose tiles or logic are not width x height cells, rules that do not parse (the message starts with the JSON pointer) and a `target` that is no child or sibling Tilemap (with did-you-mean); nothing is written then. Example: tilemap.apply_rules {"id":"map","rect":{"col":0,"row":0,"w":8,"h":8}}

Changes the RUNNING world only (scene.save keeps it). Returns {id, region: {col, row, w, h}, changed, outputs: [{target, id, changed, previous: [{col, row, tile}], changes: [{col, row, from, to}] (the first 200), changesTruncated}]}: one output per layer the rules write, `previous` holds the OLD tile of every cell that changed in the shape tilemap.set_tiles takes as `cells`, so calling it with the layer's `id` restores that layer exactly. Script form: `entity.tilemap.applyRules(rect?)`.

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap with the rules. |
| `rect` | object | no | The cells to evaluate, clipped to the map. Default: the whole map. |

## `tilemap.cell_at`

Since 0.3.0.

The cell of a Tilemap under a world point (orthogonal squares or isometric diamonds).

Capabilities: read

Returns {id, col, row, inside, tile} for the Tilemap on entity `id`: the cell that contains the world point (`x`, `y`), by the entity's world transform (position, rotation, scale) and the map's `projection`. `inside` is false when the cell lies outside the map (col and row are then still the cell numbers the point falls in, so negative or past the edge) and `tile` is -1. Pair it with `camera.screenToWorld` to pick the cell under the mouse; the script form is `entity.tilemap.cellAt(point)`. Example: tilemap.cell_at {"id":"ground","x":120,"y":-80}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `x` | number | yes | World x. |
| `y` | number | yes | World y (+Y up). |

## `tilemap.cell_to_world`

Since 0.3.0.

The world position of the centre of a Tilemap cell (orthogonal squares or isometric diamonds).

Capabilities: read

Returns {id, col, row, x, y} for the Tilemap on entity `id`: the world position of the centre of cell (`col`, `row`) (0-based, row 0 = TOP row), by the entity's world transform and the map's `projection`. The cell may lie outside the map. It is the inverse of tilemap.cell_at for the cell's centre; the script form is `entity.tilemap.cellToWorld(col, row)`. Example: tilemap.cell_to_world {"id":"ground","col":3,"row":4}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `col` | integer | yes | Tile column, 0 = leftmost. |
| `row` | integer | yes | Tile row, 0 = TOP row. |

## `tilemap.check_rules`

Since 0.56.0.

Check the rules of a Tilemap: what is wrong in them and what they never do.

Capabilities: read

Reads Tilemap.rules of the entity `id` and lists every problem as {severity, pointer, rule, message, hint}: the shape problems parsing finds (an unknown key or value name with did-you-mean, a pattern that is not N x N, a weight count that does not match the tiles, ...), then, when the rules parse, what only the map shows: a `target` that is no child or sibling Tilemap (error, with did-you-mean), a tile outside the tileset (error), a stamp anchor outside the stamp (error), a pattern that asks for a value no cell of the logic layer holds (warning), a rule an earlier `stop` rule hides (warning) and a rule that matches no cell of the current map (warning, a hint: edit the logic and it may). `pointer` is relative to the component ("/rules/rules/3/pattern/1") and `rule` is the rule's name. Read only: it writes nothing. Returns {id, ok (no errors), errors, warnings, issues}; `semantic` is false when only the shape checks ran because the rules do not parse or the map's tiles or logic are not width x height cells (an issue says which). Script form: `entity.tilemap.checkRules()`. Example: tilemap.check_rules {"id":"map"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap with the rules. |

## `tilemap.copy`

Since 0.56.0.

Read a rectangle of a Tilemap as a block that tilemap.stamp can write elsewhere.

Capabilities: read

Returns {id, layer, block: {w, h, tiles}} for the cells of `rect` ({col, row, w, h}, w*h at most 1,048,576) of the Tilemap on entity `id`: `tiles` has w*h values, row 0 first, with the tile flip bits kept. Cells outside the map read as -1 (tiles) or 0 (logic). `layer` is "tiles" (default) or "logic". Read only. Note that a -1 in a block is left alone when stamped, so a copied empty cell does not clear its target. Script form: `entity.tilemap.copy(rect)`. Example: tilemap.copy {"id":"map","rect":{"col":0,"row":0,"w":3,"h":3}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `layer` | string ["tiles","logic"] | no | "tiles" (default) or "logic". |
| `rect` | object | yes | The rectangle to read. |

## `tilemap.fill` (modifies state)

Since 0.56.0.

Fill a rectangle, or the connected region around a cell, of a Tilemap with a tile or logic value.

Capabilities: read, state

Sets cells of the Tilemap on entity `id` to `value` (at most 1,048,576 cells are edited at once): either every cell of `rect` ({col, row, w, h}, clipped to the map; the cells outside are counted in `outside`) or, with `flood` ({col, row, diagonal?}), the region of cells that hold the same value as that start cell, connected by edges (or also by corners with `diagonal`). Give `rect` or `flood`, not both. `layer` is "tiles" (default; value = tileset index plus optional flip bits, -1 = empty) or "logic" (0..65535). A flood over 1,048,576 cells is refused and writes nothing. Returns {id, layer, changed, outside, previous}; `previous` is the list tilemap.set_tiles takes as `cells` to undo it. RUNNING world only. Script form: `entity.tilemap.fill(value, {rect})` / `fill(value, {flood})`. Example: tilemap.fill {"id":"map","value":3,"flood":{"col":4,"row":4}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `layer` | string ["tiles","logic"] | no | "tiles" (default) or "logic". |
| `value` | integer | yes | Tile index plus optional flip bits (-1 = empty), or the logic value 0..65535. |
| `rect` | object | no | The rectangle to fill, clipped to the map. |
| `flood` | object | no | Flood fill from this cell. |

## `tilemap.fov` (modifies state)

Since 0.71.0.

Field of view on a Tilemap: which cells a viewer sees, with walls that block, and optional fog-of-war memory.

Capabilities: read, state

Symmetric shadowcasting from the cell `from`, up to `radius` cells (measured by `metric`), walls = `blocking` (default the Tilemap's solidTiles). With `memory` (an entity with TileMemory) the cells in sight are also marked explored. Example: {"tilemap":"ground","from":[12,7],"radius":8,"memory":"player"}. Returns {from, radius, metric, window:{col,row,width,height}, count, rows, memory?}.

Read-only unless `memory` is given. Sight treats the cells as a square grid, also on an isometric Tilemap. The viewer always sees its own cell, even when that cell blocks; cells outside the map are never seen. Blocking cells (walls) are themselves seen when any part of them is reached. Sight is symmetric: two open cells within the radius see each other or neither does. `blocking` is a list of tile numbers (flip flags are not part of them); left out, the Tilemap's `solidTiles` block, which are also the tiles that stop Light2D shadows when `occludesLight` is on, so a lit game and its fog agree. RESULT: `window` is the box of cells that was looked at (the radius clipped to the map); `rows` is that box as strings ('#' in sight), left out with `rowsOmitted: true` when it is over 16384 cells (use `cells` or a smaller radius); `count` is the number of cells in sight, also when `rows` is left out; `cells` (when asked) lists them, at most 4096. With `memory`: `memory: {entity, newlyExplored, explored, total, reset}`, where `reset` is true when the memory belonged to another map size and started over. Writing the memory decodes and encodes the whole map (width * height cells), so on a big map call it once per move, not per frame.

| Argument | Type | Required | Description |
|---|---|---|---|
| `tilemap` | string | yes | Id or name of the entity with the Tilemap. |
| `from` | array | yes | The viewer's cell [col, row], 0-based, row 0 = the TOP row. It must be inside the map. |
| `radius` | integer | no | How far the viewer sees, in cells, measured by `metric` (0 = only its own cell). Default: no limit (the whole map). |
| `metric` | string ["euclidean","chebyshev","manhattan"] | no | How the radius measures distance: euclidean = a disc (dx*dx + dy*dy <= radius*radius), chebyshev = a square, manhattan = a diamond. Default "euclidean". |
| `blocking` | array | no | Tile numbers that block sight; -1 means the empty cells. Default: the Tilemap's solidTiles. |
| `memory` | string | no | Id or name of an entity with a TileMemory component: the cells in sight are marked as explored there (the memory starts over when the map's size changed). Without it nothing is written. |
| `cells` | boolean | no | Also list the cells in sight as [[col,row],...] in row-major order (at most 4096; `cellsTruncated` says when more were left out). Default false. |
| `rows` | boolean | no | Return the window of cells as `rows`: one string per row, '#' = in sight, '.' = not. Left out automatically (rowsOmitted) when the window is over 16384 cells. Default true. |

## `tilemap.from_map` (modifies state)

Since 0.68.0.

Fill a Tilemap with a 2D overworld made from a painted map: a biome per cell, painted as autotile terrains.

Capabilities: read, state

Reads a painted elevation PNG (a `*.worldmap.json` `map`, or `elevation` directly, plus optional `rainfall` and `biomes`), resamples it to `width` x `height` cells, dries the rainfall behind the mountains, classifies every cell into a biome (the same rules as terrain.from_map) and writes the terrain the biome's `tilemapTerrain` names into the Tilemap on `entity`, starting at cell `origin` ([column, row], default [0, 0]). The grid's row 0 (north, the top of the picture) is the Tilemap's row `origin[1]`, its top. The terrains must be in Tilemap.terrains (tilemap.set_terrains). The transitions between terrains are re-tiled with their autotile rules. A biome with no `tilemapTerrain` leaves its cells as they are. One write, one undo: run the lines of `undo` in order. `dryRun` computes and reports without writing. Result: {entity, width, height, origin, cells, filled, outside, changed, terrains {name: cells}, biomes {name: cells}, untouchedBiomes {name: cells}, dryRun, undo}. Example: tilemap.from_map {"entity":"map","map":"assets/maps/island.worldmap.json","width":128,"height":128}

Give `map` or `elevation`, not both. With `map` the document supplies the seed, size, sea level, latitudes, wind and the biomes file; `rainfall`, `biomes` and `seed` given here replace the document's. `width` and `height` default to the size of the elevation picture (2 to 4096 each, 1,048,576 cells in all); the Tilemap does not have to be that size: cells that fall outside it are skipped and counted in `outside`. The elevation is sampled so that the first and last pixel sit on the edges of the region. `changed` counts every cell whose tile is now different, which includes the neighbours the retiling touched. Without `biomes` the built-in default set is used (docs BIG_WORLDS_WORLDMAP.md). An unknown terrain name in a biome is an error that names the terrain and the cell of the grid, and suggests the terrains the Tilemap has. Terrains are placed with their first tile and then re-tiled over the whole map: terrain cells outside the region can be re-tiled too if they touch it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Id (or name) of the entity that has the Tilemap to fill. |
| `map` | string | no | Project path of a *.worldmap.json: the elevation, rainfall, biomes, seed, size, latitude and wind come from it. Give this or `elevation`. Path the command reads. |
| `elevation` | string | no | Project path of the painted elevation PNG (gray, 8 or 16 bit; white = highest). Give this or `map`. Path the command reads. |
| `rainfall` | string | no | Project path of the painted rainfall PNG (white = wettest). Replaces the map's. Without any, moisture is uniform 0.5. Path the command reads. |
| `biomes` | string | no | Project path of a *.biomes.json. Replaces the map's. Without any, the built-in default set is used. Path the command reads. |
| `seed` | integer | no | World seed handed to the map algorithms (replaces the map's). The result is deterministic for a seed. |
| `width` | integer | no | Cells of the region across (default: the width of the elevation picture). |
| `height` | integer | no | Cells of the region down (default: the height of the elevation picture). |
| `origin` | array | no | [column, row] of the Tilemap cell that gets the top-left cell of the region. Default [0, 0]. |
| `dryRun` | boolean | no | Report what would be written (counts per terrain and biome) and change nothing. |

## `tilemap.generate` (modifies state)

Since 0.17.0.

Generate a level from an example with Wave Function Collapse: a grid that only contains the patterns of the sample.

Capabilities: read, state

Learns from a small example level and makes a new, bigger one that looks like it, the same on every machine for the same arguments. `sample` is the example: the id of an entity with a Tilemap, ASCII rows (an array of strings, or a string with line breaks) with a `legend` in the format of scene.place_ascii (glyph -> tile index or {tile?, prefab?...}; '.' and ' ' are empty), an object {rows, legend?, legendFrom?}, or the path of a JSON file holding one. `size` is the output in cells ([width, height], {width, height} or one number). MODELS: `overlapping` (default) learns every n x n window of the sample (n 2..5, default 3) and fills the output cell by cell, always the one with the fewest options left, so every n x n window of the result also exists in the sample (with `symmetry` also in its rotations and mirrors); a bigger n copies larger pieces, a smaller n mixes more freely. Example: tilemap.generate {"sample":["........","..##....","..##..#.","......#.","..#.....","........"],"legend":{"#":0},"size":[32,20],"seed":7,"n":3,"symmetry":8,"constraints":{"border":{"tile":"#"},"fixed":[{"at":[1,1],"tile":"."}]},"reachability":{"from":[1,1],"allConnected":true,"solidTiles":[0]}}

`tiled` ignores n and symmetry (they are not even checked) and reads which tiles may touch from the autotile rules (Tilemap.terrains, tilemap.set_terrains, image.tileset.build) of the sample's Tilemap, of `into`, or from `terrains`; the sample only sets how often each tile is picked, and blob47 corners are fixed afterwards like tilemap.retile. Without rules it fails and says how to add them. `symmetry` 1 (default) uses the sample as drawn, 2 adds its mirror image, 4 its three turns, 8 turns and mirrors (use it for floors and walls, not for tiles that point somewhere). `periodic` true makes the output wrap around its edges (a tileable level) and, unless `periodicInput` says otherwise, also lets the sample wrap. `seed` (default 0) picks the level: same sample, seed and arguments, same level, on every platform. A dead end (a cell with no pattern left) restarts with the next derived seed, up to `maxAttempts` (default 10, 50 with `constraints` or `reachability`); when all fail the error says where, and what to try (a bigger or more varied sample, a smaller n, symmetry, periodic). Output: with `into` (the id of an entity with a Tilemap) the grid is written there (tileset, tileSize and solidTiles stay) in the RUNNING world; without it the grid comes back as `rows` + `legend`, ready for scene.place_ascii, and with `rows` true it comes back as well when `into` is given. Glyphs of an ASCII sample that spawn prefabs come back as the same glyph in `rows`; `into` writes only their tiles, so build objects with scene.place_ascii. A Tilemap sample is printed with generated glyphs ('.' = empty). CONSTRAINTS (`constraints`, checked before generating; each problem names its JSON pointer): `fixed` [{at:[x,y] | rect:[x,y,w,h], tile}] pins cells (an entrance, an exit), `border` {tile, thickness?} walls in the edge, `forbidden` [tile] never appear, `required` [tile] appear at least once, `counts` [{tile, min?, max?}], `place` [{tile, count?, where?, from?, on?}]. A `tile` is a glyph of an ASCII sample, a tile number (-1 = empty) or, for the tiled model, a terrain name; a list of them means any of them. A tile the sample never shows cannot be fixed, counted or forbidden. A missing minimum is repaired on the next attempt by pinning cells (positions drawn from the seed; `constraints.repair` false turns that off). A MAXIMUM STEERS THE SOLVER: once that many cells are decided to hold the tile, it is taken out of every cell still open, so a tile the sample draws once (an entrance '@', an exit '>') does not turn up two to four times and refuse attempt after attempt; a grid that is over a maximum anyway is refused and restarted, and so is any other miss. PLACE puts markers in the FINISHED level: {tile:'>', where:'farthest', from:'@', on:['.']} writes the exit on the floor cell with the longest WALKING distance from the entrance (`where`: farthest, nearest or random; `count` cells; the walk is the one `reachability` describes, so farthest / nearest need it). Entries run in order, so "entrance anywhere, exit farthest from it" is two entries (the second names the first's tile in `from`). The tile may be a legend glyph the sample rows never draw (then the solver never produces it and only `place` can: the usual way to get exactly one entrance and one exit); `on` says which tiles a marker may replace (left out: any walkable cell, never a fixed cell or an earlier marker). Every choice (random cells, ties) comes from the level's seed. An entry that finds too few cells refuses the attempt and the next seed is tried; the result's constraints.placed lists the cells (and distances). The counts and the reachability check judge the grid AFTER it is placed, so a marker that blocks the way is caught. (Not the script API's top-level `place`, which places the objects of the sample.) REACHABILITY (`reachability`): {from:[x,y], to:[x,y] | [[x,y]...], toTiles:[tile] (every cell holding one is a goal), allConnected:true (all walkable cells form one area), solidTiles:[tile numbers that block] (default: those of `into` or of the sample), costs:{tile: cost|null}, diagonals}. It uses the rules of nav.find_tile_path, on the finished level (`solidTiles` and `costs` are the final tile numbers, after the tiled model's blob47 corners are fixed; `counts` and `toTiles` look at the cells as the generator decided them, before that re-tiling); a grid that fails restarts with the next derived seed, so the level you get is playable. The report lists walkable cells, the cells and areas that were cut off (a few rects) and the path length to each goal. Everything derives from `seed`, never the clock. LIMITS: `maxWork` (default 600000000 units of work over all attempts, counted the same on every machine: it is what decides whether a level is too big) and `maxSeconds` (default 1800, a pure safety net far above the work cap: CPU seconds of the whole process counting every thread; on the web build wall-clock seconds) stop a level that cannot be solved with a teaching error. Returns {model, width, height, seed, rows?, legend, counts: {glyph: cells}, into?, warnings?, sample: {source, width, height}, constraints?: {fixedCells, forbiddenTiles, counts: [{tile, found, min?, max?}], pinnedCells, placed?: [{tile, where, count, at:[[x,y]...], distances?, from?}]}, reachability?, stats: {attempts, contradictions, rejected, cutOff (of the rejected, those refused for areas cut off by allConnected), patterns, cells, observations, propagations, work, pinned, ms, memoryBytes, peakBytes}}. The level and the counters (attempts, work...) are the same on every machine; stats.ms (the time it took), memoryBytes and peakBytes (bytes: they depend on the compiler and standard library) are not part of the determinism promise. Limits: output sides up to 2048, sample up to 262144 cells, 20000 patterns, about 256 MB of solver memory (checked first, before anything is built for the constraints; the error says what to shrink), 65536 fixed cells. An argument name that is not listed is refused with the valid ones (`place` belongs to the script API's tilemap.generate, which places the objects of the sample; with this command call scene.place_ascii on the returned rows and legend). CLASSIC METHODS: `method` "rooms", "caves", "walk" or "maze" (default "wfc", all of the above) makes the level with a classic generator instead of a sample: no `sample`, `model`, `n`, `symmetry`, `periodic` or `terrains` (refused with the pointer unless equal to their default), but a `legend` {wall, floor, corridor?, door?} that says which tile each kind of cell becomes (a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; corridor and door default to floor). The options of the method are in the object named like it (`rooms`: minRoomSize, maxRoomSize, padding, corridorWidth, loops, doors; `caves`: fill, steps, birth, survive, minRegion, connect; `walk`: walkers, coverage, turnChance, maxSteps, roomChance, roomMin, roomMax; `maze`: algorithm, corridorWidth, wallWidth, braid; defaults and ranges in the schema, a wrong one is refused with its JSON pointer). Size 5..2048 per side, but memory limits it first (about 1600 x 1600 without checks, less with `reachability` or `constraints.place`). The same seed gives the same level on every machine; each attempt uses a seed derived from `seed` and its number. `constraints` and `reachability` are the ones above, judged on the finished level: a level that breaks one is refused and the next derived seed is tried, up to `maxAttempts` (10, or 50 with either), and the final error says why the last level was refused (`constraints.fixed` and `border` are checked, not pinned: the outer ring of every classic level is wall; rooms, caves and walk keep no particular floor cell, so a fixed `from` of `reachability` that lands on a wall refuses every attempt: use maze, whose cell (1, 1) is floor, or `constraints.place`). Besides everything above the result has method (instead of model), options (as applied), attempt (1-based: the attempt that made the level), rooms [{id, x, y, w, h, cells}], doors [{x, y, roomA, roomB}], links [{roomA, roomB, loop}] and deadEnds [{x, y}], in the cell coordinates of the level (column x, row y from the top-left: use tilemap.cell_to_world for world positions), and stats {attempts, rejected, cells, work, memoryBytes}. Example: tilemap.generate {"method":"rooms","size":[48,32],"seed":5,"legend":{"wall":0,"floor":1,"door":2},"rooms":{"doors":true,"loops":0.3}}.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sample` | any | no | The example to learn from: the id of an entity with a Tilemap; ASCII rows (array of strings, or one string with line breaks) with `legend`; an object {rows, legend?, legendFrom?} (scene.place_ascii arguments); or a project-relative .json file with such an object. Required for model overlapping; for tiled it only sets the tile frequencies. With a classic `method` it is optional and must be ASCII rows: only its glyphs are used (a kind in `legend` or a `constraints` tile may name one). |
| `legend` | object | no | Glyph -> tile index or {tile?, rotate?, flipX?, flipY?, prefab?...}, as in scene.place_ascii; for ASCII rows given as an array or text. '.' and ' ' are empty unless defined here. With a classic `method` it also holds the four kinds of cell: wall (required), floor (required), corridor and door (default floor), each a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; the other keys are glyphs `constraints` may name (a marker '@' for `place`). |
| `legendFrom` | string | no | Project-relative JSON file with a shared legend (see scene.place_ascii), merged under `legend`. |
| `size` | any | yes | Output size in cells: [width, height], {width, height} or one number for a square. Each side 1..2048 (and at least n for overlapping; 5..2048 for a classic method, at most 4194304 cells, in practice about 1600 x 1600 before the memory limit). |
| `seed` | integer | no | Picks the level. The same sample, seed and arguments always give the same level. Each restart after a dead end uses the next derived seed. Default 0. |
| `method` | string ["wfc","rooms","caves","walk","maze"] | no | How the level is made. wfc (default): Wave Function Collapse from `sample` (model, n, symmetry, periodic, terrains). The classic generators need no sample, only a `legend` that says which tile a wall, floor, corridor and door cell is: rooms (binary space partition: rooms joined by corridors, optional doors and loops), caves (cellular automaton), walk (drunkard's walk with several walkers) and maze. Each has its options in the object named like it and returns rooms, doors, links and deadEnds. `constraints` and `reachability` work with every method; a level that breaks one is refused and the next derived seed is tried. Default "wfc". |
| `rooms` | object | no | method rooms only. Options: minRoomSize (2..64, default 4) and maxRoomSize (minRoomSize..128, default 10) are the sides of a room in cells; padding (1..8, default 1) is the wall kept around a room inside its partition; corridorWidth (1..3, default 1); loops (0..1, default 0) is the chance per partition of an extra link beyond the tree of rooms (up to 4 tries, so it is not an exact fraction of the rooms); doors (boolean, default false) makes the corridor cell where a corridor enters a room a `door` cell. |
| `caves` | object | no | method caves only. Options: fill (0..1, default 0.45) the fraction of the inside that starts as wall; steps (0..20, default 4) smoothing passes; birth (0..8, default 5) and survive (0..8, default 4) the wall-neighbour counts (of 8) at which a floor cell becomes wall and a wall cell stays wall; minRegion (default 16) fills smaller regions with wall; connect "join" (default: tunnels join every region) or "largest" (only the largest region stays). |
| `walk` | object | no | method walk only. Options: walkers (1..64, default 3) take turns, one step each; coverage (0.01..0.9, default 0.4) the fraction of the inside that ends as floor; turnChance (0..1, default 0.25) per step; maxSteps (0 = 20 times the cells inside, default) ends the walk early; roomChance (0..1, default 0) per step to drop a room of roomMin..roomMax (2..15, defaults 3 and 5) cells per side. |
| `maze` | object | no | method maze only. Options: algorithm "backtracker" (default, long winding corridors) or "growingTree" (shorter, branchier); corridorWidth (1..3, default 1) and wallWidth (1..3, default 1) in cells (when the size is not a multiple of their sum the right and bottom walls are thicker); braid (0..1, default 0) the chance that a dead end is opened into a loop. |
| `preview` | boolean | no | Classic methods, tilemap.generate_start: every tilemap.generate_step result that is not done also carries `rows`, the level as the generator has it now (the same glyphs as the final rows; a step that ends between two attempts has none), so a loading screen or an editor can draw it growing. Costs one pass over the cells per step. Refused with the wfc method. Default false. |
| `model` | string ["overlapping","tiled"] | no | overlapping: learn the n x n patterns of the sample. tiled: tile adjacency from the autotile rules (Tilemap.terrains). Default "overlapping". |
| `n` | integer | no | Overlapping model: side of the learned windows, 2..5 (checked only for the overlapping model). Bigger copies larger pieces of the sample; smaller mixes more. Ignored by tiled (not even checked). Default 3. |
| `symmetry` | integer | no | One of 1, 2, 4, 8 (checked only for the overlapping model). 1 = the sample as drawn, 2 = also mirrored left-right, 4 = also turned 90/180/270 degrees, 8 = turned and mirrored. Only for tiles that look the same turned (floor, wall); overlapping model; ignored by tiled. Default 1. |
| `periodic` | boolean | no | The output wraps around its edges (a tileable level). Also lets the sample wrap unless periodicInput is given. Default false. |
| `periodicInput` | boolean | no | The sample wraps around its edges (patterns cross them). Default: the value of `periodic`. |
| `maxAttempts` | integer | no | Attempts before giving up: a dead end (or a grid that breaks a constraint or is not reachable) restarts with the next derived seed. Default 10, or 50 when `constraints` or `reachability` is given and this is left out, because those refuse many grids. |
| `maxWork` | integer | no | Cap on the work (stats.work of an earlier run shows what a level needs: pattern removals and the adjacency they touch, cells observed, the fixed cells and the reachability check) over all attempts. It counts the same on every machine, so a level either always fits or never does. Hit it and the call fails with how to shrink the level or raise the cap. Default 600000000. |
| `maxSeconds` | number | no | Pure safety net on the CPU seconds the process may spend on this call (all threads count; the web build counts wall-clock seconds), about a hundred times what the default maxWork takes. The cap a result depends on is maxWork: this one only stops a machine that is stuck or far slower than any expected. Default 1800. |
| `constraints` | object | no | Rules the level must follow. A tile is a glyph of an ASCII sample, a tile number (-1 = empty) or a terrain name (tiled); a list = any of them. Contradictions are reported before generating, with the JSON pointer. |
| `reachability` | object | no | The level must be playable. Same walking rules as nav.find_tile_path (the rules are the same code): 4-way, or 8-way without cutting corners, entering a tile costs its cost. A grid that fails restarts with the next derived seed. The result's `reachability` reports unreachable cells and areas and the path lengths. |
| `into` | string | no | Id of an entity with a Tilemap to write the result into (its tiles, width and height are replaced; tileset, tileSize and solidTiles stay). RUNNING world only. |
| `rows` | boolean | no | Return the level as ASCII `rows`. Default: true without `into`, false with it. |
| `terrains` | array | no | Tiled model: autotile rules to use instead of the Tilemap's own (same objects as Tilemap.terrains). |

## `tilemap.generate_cancel` (modifies state)

Since 0.17.0.

Drop a generation started with tilemap.generate_start and free its memory.

Capabilities: read, state

Idempotent: an unknown job (finished, failed, already cancelled, or dropped by a scene load) answers {cancelled:false}. Example: tilemap.generate_cancel {"job":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `job` | integer | yes | The job tilemap.generate_start returned. |

## `tilemap.generate_start` (modifies state)

Since 0.17.0.

Check the arguments of tilemap.generate and start a generation that you advance yourself with tilemap.generate_step.

Capabilities: read, state

Takes exactly the arguments of tilemap.generate, checks them at once (the same errors, before anything is generated) and returns {job, width, height, seed, cells, patterns, memoryBytes} without generating. The sample is read and its pattern model is BUILT in this call (the cost of the sample, not of the level), so call it at a loading point or from a tool, not in the middle of a busy frame; everything after it, the solve included, is paced by tilemap.generate_step. Then call tilemap.generate_step {job} until it answers done: its `result` is what tilemap.generate returns, and `into` is written at that moment, not before. The level does not depend on how the steps are cut: any `work` or `budgetMs` gives the same level and the same stats.work for the same arguments. A job belongs to the scene that started it (a scene load drops it) and holds its solver memory until it finishes, fails or is cancelled; at most 8 run at once and their memory adds up under the same 256 MB limit. Scripts do not need this: `tilemap.generate(...)` in a Behaviour starts the job, advances it every frame within a budget and places the objects of the sample. Example: tilemap.generate_start {"sample":["#####","#...#","#####"],"legend":{"#":0},"size":[16,12],"seed":3}. A classic `method` reads no sample; `preview` adds `rows` to each step.

| Argument | Type | Required | Description |
|---|---|---|---|
| `sample` | any | no | The example to learn from: the id of an entity with a Tilemap; ASCII rows (array of strings, or one string with line breaks) with `legend`; an object {rows, legend?, legendFrom?} (scene.place_ascii arguments); or a project-relative .json file with such an object. Required for model overlapping; for tiled it only sets the tile frequencies. With a classic `method` it is optional and must be ASCII rows: only its glyphs are used (a kind in `legend` or a `constraints` tile may name one). |
| `legend` | object | no | Glyph -> tile index or {tile?, rotate?, flipX?, flipY?, prefab?...}, as in scene.place_ascii; for ASCII rows given as an array or text. '.' and ' ' are empty unless defined here. With a classic `method` it also holds the four kinds of cell: wall (required), floor (required), corridor and door (default floor), each a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; the other keys are glyphs `constraints` may name (a marker '@' for `place`). |
| `legendFrom` | string | no | Project-relative JSON file with a shared legend (see scene.place_ascii), merged under `legend`. |
| `size` | any | yes | Output size in cells: [width, height], {width, height} or one number for a square. Each side 1..2048 (and at least n for overlapping; 5..2048 for a classic method, at most 4194304 cells, in practice about 1600 x 1600 before the memory limit). |
| `seed` | integer | no | Picks the level. The same sample, seed and arguments always give the same level. Each restart after a dead end uses the next derived seed. Default 0. |
| `method` | string ["wfc","rooms","caves","walk","maze"] | no | How the level is made. wfc (default): Wave Function Collapse from `sample` (model, n, symmetry, periodic, terrains). The classic generators need no sample, only a `legend` that says which tile a wall, floor, corridor and door cell is: rooms (binary space partition: rooms joined by corridors, optional doors and loops), caves (cellular automaton), walk (drunkard's walk with several walkers) and maze. Each has its options in the object named like it and returns rooms, doors, links and deadEnds. `constraints` and `reachability` work with every method; a level that breaks one is refused and the next derived seed is tried. Default "wfc". |
| `rooms` | object | no | method rooms only. Options: minRoomSize (2..64, default 4) and maxRoomSize (minRoomSize..128, default 10) are the sides of a room in cells; padding (1..8, default 1) is the wall kept around a room inside its partition; corridorWidth (1..3, default 1); loops (0..1, default 0) is the chance per partition of an extra link beyond the tree of rooms (up to 4 tries, so it is not an exact fraction of the rooms); doors (boolean, default false) makes the corridor cell where a corridor enters a room a `door` cell. |
| `caves` | object | no | method caves only. Options: fill (0..1, default 0.45) the fraction of the inside that starts as wall; steps (0..20, default 4) smoothing passes; birth (0..8, default 5) and survive (0..8, default 4) the wall-neighbour counts (of 8) at which a floor cell becomes wall and a wall cell stays wall; minRegion (default 16) fills smaller regions with wall; connect "join" (default: tunnels join every region) or "largest" (only the largest region stays). |
| `walk` | object | no | method walk only. Options: walkers (1..64, default 3) take turns, one step each; coverage (0.01..0.9, default 0.4) the fraction of the inside that ends as floor; turnChance (0..1, default 0.25) per step; maxSteps (0 = 20 times the cells inside, default) ends the walk early; roomChance (0..1, default 0) per step to drop a room of roomMin..roomMax (2..15, defaults 3 and 5) cells per side. |
| `maze` | object | no | method maze only. Options: algorithm "backtracker" (default, long winding corridors) or "growingTree" (shorter, branchier); corridorWidth (1..3, default 1) and wallWidth (1..3, default 1) in cells (when the size is not a multiple of their sum the right and bottom walls are thicker); braid (0..1, default 0) the chance that a dead end is opened into a loop. |
| `preview` | boolean | no | Classic methods, tilemap.generate_start: every tilemap.generate_step result that is not done also carries `rows`, the level as the generator has it now (the same glyphs as the final rows; a step that ends between two attempts has none), so a loading screen or an editor can draw it growing. Costs one pass over the cells per step. Refused with the wfc method. Default false. |
| `model` | string ["overlapping","tiled"] | no | overlapping: learn the n x n patterns of the sample. tiled: tile adjacency from the autotile rules (Tilemap.terrains). Default "overlapping". |
| `n` | integer | no | Overlapping model: side of the learned windows, 2..5 (checked only for the overlapping model). Bigger copies larger pieces of the sample; smaller mixes more. Ignored by tiled (not even checked). Default 3. |
| `symmetry` | integer | no | One of 1, 2, 4, 8 (checked only for the overlapping model). 1 = the sample as drawn, 2 = also mirrored left-right, 4 = also turned 90/180/270 degrees, 8 = turned and mirrored. Only for tiles that look the same turned (floor, wall); overlapping model; ignored by tiled. Default 1. |
| `periodic` | boolean | no | The output wraps around its edges (a tileable level). Also lets the sample wrap unless periodicInput is given. Default false. |
| `periodicInput` | boolean | no | The sample wraps around its edges (patterns cross them). Default: the value of `periodic`. |
| `maxAttempts` | integer | no | Attempts before giving up: a dead end (or a grid that breaks a constraint or is not reachable) restarts with the next derived seed. Default 10, or 50 when `constraints` or `reachability` is given and this is left out, because those refuse many grids. |
| `maxWork` | integer | no | Cap on the work (stats.work of an earlier run shows what a level needs: pattern removals and the adjacency they touch, cells observed, the fixed cells and the reachability check) over all attempts. It counts the same on every machine, so a level either always fits or never does. Hit it and the call fails with how to shrink the level or raise the cap. Default 600000000. |
| `maxSeconds` | number | no | Pure safety net on the CPU seconds the process may spend on this call (all threads count; the web build counts wall-clock seconds), about a hundred times what the default maxWork takes. The cap a result depends on is maxWork: this one only stops a machine that is stuck or far slower than any expected. Default 1800. |
| `constraints` | object | no | Rules the level must follow. A tile is a glyph of an ASCII sample, a tile number (-1 = empty) or a terrain name (tiled); a list = any of them. Contradictions are reported before generating, with the JSON pointer. |
| `reachability` | object | no | The level must be playable. Same walking rules as nav.find_tile_path (the rules are the same code): 4-way, or 8-way without cutting corners, entering a tile costs its cost. A grid that fails restarts with the next derived seed. The result's `reachability` reports unreachable cells and areas and the path lengths. |
| `into` | string | no | Id of an entity with a Tilemap to write the result into (its tiles, width and height are replaced; tileset, tileSize and solidTiles stay). RUNNING world only. |
| `rows` | boolean | no | Return the level as ASCII `rows`. Default: true without `into`, false with it. |
| `terrains` | array | no | Tiled model: autotile rules to use instead of the Tilemap's own (same objects as Tilemap.terrains). |

## `tilemap.generate_step` (modifies state)

Since 0.17.0.

Advance a generation started with tilemap.generate_start by a bounded amount of work.

Capabilities: read, state

Does at most `work` units of work (default 500000, about 10 ms of a Debug build; the same unit as stats.work) or, with `budgetMs`, steps until that many milliseconds have passed (at least one step). Returns {done:false, progress, attempts, work, contradictions, rejected} while it runs (progress 0..1 follows the solver: inside an attempt it is the share of cells decided, scaled into that attempt's part of the bar (the first attempt covers 0 to 0.8, each retry a quarter of what is left), so it moves while the solver works and never goes down when an attempt restarts; it is 1 only when done; a classic method follows its generator the same way, `contradictions` is 0 and, when the job was started with `preview`, a step that is not done also returns `rows`) and {done:true, progress:1, result} when the level is finished, `result` being what tilemap.generate returns. A step can overshoot its budget by one unit of the algorithm: an attempt (its reset, the solve, the output, the counts and the reachability check) advances in chunks of about 16384 units, so a step stays near its budget. Example: tilemap.generate_step {"job":1,"work":200000}

Three pieces are not cut and run to their end inside one step: the rebuild of the entropy heap when it is at its allowance (a pass over at most 4 entries per cell), the re-tiling of a terrain (Tiled) level by the reachability check (one pass over the grid) and each path search of the reachability check (one A* bounded by the grid, at most 16 per attempt). Errors (the generation failed, hit `maxWork`, the entity of `into` is gone) end the job. A job whose scene was unloaded no longer exists.

| Argument | Type | Required | Description |
|---|---|---|---|
| `job` | integer | yes | The job tilemap.generate_start returned. |
| `work` | integer | no | Units of work to do in this call (stats.work counts the same units). Default 500000. |
| `budgetMs` | number | no | Instead of `work`: step until this many milliseconds have passed (at least one step). How far a job gets in a call then depends on the machine, never the level. |

## `tilemap.line_of_sight`

Since 0.71.0.

Can one cell of a Tilemap see another? Returns visible, the cells on the line and the first cell in the way.

Capabilities: read

The same test as tilemap.fov asked about one cell, so `visible` is true exactly when `to` is in the field of view of `from` (same radius, metric and blocking). Example: {"tilemap":"ground","from":[2,3],"to":[9,3]}. Returns {from, to, visible, distance, cells, blocker}.

Read-only. Sight treats the cells as a square grid, also on an isometric Tilemap. The viewer always sees its own cell, even when that cell blocks; cells outside the map are never seen. Blocking cells (walls) are themselves seen when any part of them is reached. Sight is symmetric: two open cells within the radius see each other or neither does. `blocking` is a list of tile numbers (flip flags are not part of them); left out, the Tilemap's `solidTiles` block, which are also the tiles that stop Light2D shadows when `occludesLight` is on, so a lit game and its fog agree. RESULT: `visible` is the answer. `cells` are the cells of the straight line from `from` to `to` (Bresenham, both ends included, at most 4096; `cellsTruncated` when longer), the same line in both directions; `blocker` is the first blocking cell of that line after `from`, or null. The line is a different test from the shadowcasting that decides `visible`: at a corner they can disagree (a seen cell with a blocker on the line, or a hidden cell with none), so use `visible` to decide and `cells`/`blocker` to show what is in the way. `distance` is the Chebyshev distance in cells (steps of a king).

| Argument | Type | Required | Description |
|---|---|---|---|
| `tilemap` | string | yes | Id or name of the entity with the Tilemap. |
| `from` | array | yes | The viewer's cell [col, row], 0-based, row 0 = the TOP row. |
| `to` | array | yes | The cell looked at [col, row]. |
| `radius` | integer | no | Optional limit, in cells measured by `metric`: a target farther away is not visible. Default: no limit. |
| `metric` | string ["euclidean","chebyshev","manhattan"] | no | How the radius measures distance. Default "euclidean". |
| `blocking` | array | no | Tile numbers that block sight; -1 means the empty cells. Default: the Tilemap's solidTiles. |

## `tilemap.paint_terrain` (modifies state)

Since 0.16.0.

Paint (or erase) a terrain on a Tilemap's cells and re-tile the cells around them with its autotile rules.

Capabilities: read, state

Sets the cells to the terrain `terrain` of the Tilemap on entity `id` (rules in Tilemap.terrains) and re-tiles them and the 8 cells around each one, so the edge, corner and inside tiles line up: paint a lake and the shore appears. Name the cells with `cells` ([[col, row], ...], row 0 = TOP row) and/or `rect` ({col, row, width, height}). `erase` true empties the cells instead (-1) and re-tiles what was next to them. Cells outside the map are skipped and counted in `outside`. Only cells that already belong to a terrain are re-tiled: tiles you placed by hand stay. A terrain cell's tile is picked from the terrain's variations by column, row and seed, so the same painting always looks the same. Changes the RUNNING world only (scene.save keeps it); the script form is `entity.tilemap.paintTerrain(terrain, cells)`. Returns {id, painted, outside, changed, changes: [{col, row, from, to}] (the first 200), changesTruncated}. Example: tilemap.paint_terrain {"id":"map","terrain":"grass","rect":{"col":2,"row":2,"width":5,"height":3}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `terrain` | string | yes | Name of a terrain in Tilemap.terrains. |
| `cells` | array | no | Cells to paint: [col, row] pairs (or {col, row} objects), row 0 = TOP row. |
| `rect` | object | no | A block of cells to paint: {col, row, width, height}. |
| `erase` | boolean | no | Empty the cells (-1) instead of painting the terrain, and re-tile their neighbours. Default false. |

## `tilemap.retile` (modifies state)

Since 0.16.0.

Re-tile every terrain cell of a Tilemap from its neighbours.

Capabilities: read, state

Recomputes the tile of every cell that belongs to a terrain of the Tilemap on entity `id` from the cells around it, with the terrain's rules (Tilemap.terrains). Use it after writing `tiles` by hand, after tilemap.set_terrains with new rules, or after resizing the map. Cells that belong to no terrain are not touched. Changes the RUNNING world only. Returns {id, changed, changes (the first 200), changesTruncated}. Example: tilemap.retile {"id":"map"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |

## `tilemap.rewrite` (modifies state)

Since 0.71.0.

Rewrite a grid of logic values with the rules of a rewrite document (a cave smoothed, a river grown, a dungeon dressed).

Capabilities: read, state

Runs a factoria.rewrite/1 document (`rules` inline, or `file`, a *.rewrite.json of the project) over a grid and returns the result. A rule is a pattern `from` and what it becomes `to` (both written as rows of space-separated tokens: a value name or number, "." empty, "*" any, "!x" not x; in `to`, "*" keeps the cell); a rule may rotate or mirror. The `program` says in which order: `apply` (times, or until no match with a max), `applyAll` (every match once), `sequence`, `loop`, `choice`. Every choice comes from `seed`, never the clock, so the same rules, grid and seed give the same result on every machine. The GRID is `grid` (ASCII rows + `legend` {glyph: value or value name}; '.' and ' ' are 0) or `from` (the id of an entity: its Tilemap logic layer, whose rules.values name values for the document). With `into` the result is written into the logic layer of that Tilemap in the RUNNING world (same size as the grid; the tiles are re-dressed by tilemap.apply_rules or its `auto`); without it the rows come back. Docs: docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "Rewrite rules".

Example: tilemap.rewrite {"rules": {"rules": {"grow": {"from": ["water ."], "to": ["water water"], "rotate": true}}, "program": [{"apply": "grow", "times": 10}]}, "grid": ["......", "..~...", "......"], "legend": {"~": 1}, "seed": 7}. Errors name the JSON pointer: into the arguments for inline `rules` ("/rules/program/0/max"), into the file otherwise, with a did-you-mean for a misspelled key or name. `frames` (2 to 64) also returns a filmstrip. `maxWork` (default 536870912 units, one unit tests one pattern cell against one grid cell) is the cap that stops a program that does too much, as a budget_exceeded error naming the step and rule; it counts work, not time. The grid is at most 1048576 cells. Returns {width, height, seed, rows?, legend: {glyph: value} (the glyph of every value the rows hold, and of the values of your `legend`: the first glyph you gave for each), counts: {glyph: cells}, values: {name: value}, rewrites, ruleRewrites: {rule: n}, work, finished, notes: [{pointer, message, times}] (a step that found nothing, an `until` that stopped at max), warnings?: [{pointer, message, hint}] (a rule that can never match the start grid, with the missing value), frames?: [{rewrite, rows}], into?, cellsChanged?}. The stepped form of tilemap.generate has no counterpart here: a rewrite runs in one call (use `maxWork` to bound it). An argument name that is not listed is refused with the valid ones.

| Argument | Type | Required | Description |
|---|---|---|---|
| `rules` | object | no | The rewrite document itself (format factoria.rewrite/1): {values?, rules: {name: {from, to, weight?, rotate?, mirror?}}, program: [steps]}. Give `rules` OR `file`. |
| `file` | string | no | Project path of a *.rewrite.json file holding the document. Give `file` OR `rules`. |
| `seed` | integer | no | Required. Picks every random choice: the same rules, grid and seed give the same result on every machine. From a script pass the game's random generator. |
| `grid` | any | no | The grid to rewrite as ASCII rows (an array of strings or one string with line breaks, every row the same length), glyphs named by `legend`. Give `grid` OR `from`. |
| `legend` | object | no | Glyph (one character) -> a value 0..65535 or the name of a value of the document. '.' and ' ' are 0 unless defined. With `from` it only chooses the glyphs of the answer. |
| `from` | string | no | Id of an entity with a Tilemap: its logic layer is the grid to rewrite (its rules.values name values for the document). Give `from` OR `grid`. |
| `into` | string | no | Id of an entity with a Tilemap to write the result into: its logic layer (same size as the grid), RUNNING world only. The tiles are not touched: run tilemap.apply_rules afterwards, or let `auto` do it. |
| `rows` | boolean | no | Return the result as ASCII `rows`. Default: true without `into`, false with it. |
| `frames` | integer | no | 2 to 64: also return `frames`, that many snapshots of the run as rows (the first is the start, the last the result, the others evenly spaced in rewrites), a filmstrip. 0: none. Their cells together are capped, the error says how many frames fit. Default 0. |
| `maxWork` | integer | no | Cap of work units (one unit tests one pattern cell against one grid cell, so it bounds the time); the same input stops at the same place on every machine. Default 536870912. |

## `tilemap.set_terrains` (modifies state)

Since 0.16.0.

Set a Tilemap's autotile rules from a list or a rules file (as image.tileset.build writes them).

Capabilities: read, state

Replaces Tilemap.terrains of the entity `id` with `terrains` (an array of terrain objects) or with the `terrains` of the rules file `path` (a JSON file {"format": "factoria.terrains/1", "terrains": [...]}, such as the .terrains.json that image.tileset.build writes next to the tileset). The rules are checked first: a bad rule changes nothing and the error names its JSON pointer and the fix. `retile` true also re-tiles the map with the new rules. Changes the RUNNING world only (scene.save keeps it). Returns {id, terrains: [names], retiled}. Example: tilemap.set_terrains {"id":"map","path":"assets/art/ground.terrains.json","retile":true}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `terrains` | array | no | Terrain objects: {name, mode: basic16\|blob47, first \| tiles, seed?, joins?, outside?}. See the Tilemap component's `terrains` field. |
| `path` | string | no | Project-relative path of a rules file ({format, terrains}). Instead of `terrains`. |
| `retile` | boolean | no | Re-tile every terrain cell with the new rules. Default false. |

## `tilemap.set_tile` (modifies state)

Since 0.3.0.

Change one tile of a Tilemap in the running scene, in place.

Capabilities: read, state

Writes tile `tile` (a tileset index plus optional flip flags, or -1 for empty) at column `col`, row `row` of the Tilemap on entity `id` (0-based, row 0 = TOP row). Only that element of `tiles` changes: the array is not rewritten, the renderer reads it directly and 2D physics rebuilds only the colliders of the changed tiles on the next step. This is the command form of `entity.tilemap.setTile(col, row, tile)` in scripts. It changes the RUNNING world only (not the scene file; use scene.save to keep it, scene.import_ascii (CLI, editor, MCP) to rebuild a level file). A cell outside the map or a value that is not a tile is refused and nothing changes. Returns {id, col, row, tile, previous}. Example: tilemap.set_tile {"id":"map","col":12,"row":7,"tile":-1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `col` | integer | yes | Tile column, 0 = leftmost. |
| `row` | integer | yes | Tile row, 0 = TOP row. |
| `tile` | integer | yes | Tileset index (plus optional flip flags, see Tilemap.tiles), or -1 to empty the cell. |

## `tilemap.set_tiles` (modifies state)

Since 0.56.0.

Write a list of cells of a Tilemap in one step (a brush stroke): tiles or logic values.

Capabilities: read, state

Writes every {col, row, tile} of `cells` (at most 1,048,576 of them) into the Tilemap on entity `id` (0-based, row 0 = TOP row) in the order given, in place, through the same write as tilemap.set_tile, so 2D physics, navigation and the tile rules see it. `layer` is "tiles" (default; `tile` is a tileset index plus optional flip bits, or -1 for empty) or "logic" (`tile` is the logic value 0..65535). Cells outside the map are skipped and counted in `outside`; a value that is not valid writes nothing. Returns {id, layer, changed, outside, previous}: `previous` lists {col, row, tile} with the OLD value of every cell that changed, so tilemap.set_tiles with `cells` = `previous` (same layer) restores them exactly. It changes the RUNNING world only (scene.save keeps it). Script form: `entity.tilemap.setTiles(cells)`. Example: tilemap.set_tiles {"id":"map","cells":[{"col":1,"row":2,"tile":5},{"col":2,"row":2,"tile":5}]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `layer` | string ["tiles","logic"] | no | What the cells hold: "tiles" (default) or "logic" (the logic layer, values 0..65535). |
| `cells` | array | yes | The cells to write, in order. |

## `tilemap.stamp` (modifies state)

Since 0.56.0.

Write a block of tiles (or logic values) into a Tilemap, optionally flipped or rotated.

Capabilities: read, state

Writes `block` ({w, h, tiles: [w*h values, row 0 first], w*h at most 1,048,576}) with its top-left corner at (`col`, `row`) of the Tilemap on entity `id`. A -1 in the block leaves that cell as it is (as in a rule stamp). The block is first turned `rotate` degrees clockwise (0, 90, 180, 270) and then mirrored by `flipX` / `flipY`; on the tiles layer each tile's own flip bits are turned with it (a 90 degree turn is transpose + flip), so a rotated stamp looks like the same picture turned. The stamped block is h x w for 90 and 270. Cells outside the map are clipped and counted in `outside`. `layer` is "tiles" (default) or "logic" (the block then holds logic values 0..65535; only its layout is turned). Returns {id, layer, changed, outside, previous} like tilemap.set_tiles. tilemap.copy returns the `block` shape. RUNNING world only. Script form: `entity.tilemap.stamp(col, row, block, options)`. Example: tilemap.stamp {"id":"map","col":3,"row":2,"block":{"w":2,"h":1,"tiles":[7,8]},"rotate":90}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |
| `layer` | string ["tiles","logic"] | no | "tiles" (default) or "logic". |
| `col` | integer | yes | Column of the block's top-left cell. |
| `row` | integer | yes | Row of the block's top-left cell. |
| `block` | object | yes | The block to write (the shape tilemap.copy returns). |
| `flipX` | boolean | no | Mirror the block left-right after turning it. |
| `flipY` | boolean | no | Mirror the block top-bottom after turning it. |
| `rotate` | integer [0,90,180,270] | no | Clockwise turn of the block in degrees (default 0). |

## `tilemap.terrains`

Since 0.16.0.

The autotile rules of a Tilemap: its terrains, their slots and how many cells belong to each.

Capabilities: read

Reads Tilemap.terrains of the entity `id` and returns {id, valid, issues, terrains: [{name, mode, seed, tiles (the count), slots: [{slot, mask, tiles}], cells (how many map cells belong to it)}]}. `mask` is the neighbour mask the slot draws (N=1 NE=2 E=4 SE=8 S=16 SW=32 W=64 NW=128). `issues` lists every problem of the rules with its JSON pointer and the fix. Example: tilemap.terrains {"id":"map"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `id` | string | yes | Id (or name) of the entity that has the Tilemap. |

## `timeofday.evaluate`

Since 0.64.0.

What the TimeOfDay gives at an hour: sun and moon, light colours, ambient, fog, stars.

Capabilities: read

Evaluates the sky of the scene's TimeOfDay (or of `entity`) at `time` (hour 0..24; default the component's current time) with its latitude, dayOfYear, north and `cycle` document, the same function the game uses every step, and changes nothing. Result: {entity, time, dayOfYear, cycle, sunDirection, sunElevation, moonDirection, moonElevation, moonPhase (0 new .. 1 full), moonAge, stars (0..1), sunColor, sunIntensity, moonColor, moonIntensity, ambientLight, fogColor, and fogDensity, skyExposure, cloudCoverage when the cycle draws them}. Directions are unit vectors from the ground towards the body; colours are [r,g,b]. The sun and moon intensities start from the directional Light of the `sun` and `moon` entities (their value at full day / full moon); an entity without a directional Light is ignored, as in the game. Use it to check a *.daycycle.json: call it at 0, 6, 12, 18 and 21. A cycle file that does not load is an error with the JSON pointer. Example: timeofday.evaluate {"time": 18.5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | The entity (id or name) with the TimeOfDay component. Without it: the first one of the scene. |
| `time` | number | no | Hour of the day, 0 to 24 (6.5 is half past six). Default: the component's current time. |

## `vehicle.apply_preset` (modifies state)

Since 0.80.0.

Tune a vehicle with a preset and a feel.

Capabilities: read, state

Sets the fields presets own on the Vehicle and its Wheels (engine, gearbox, drive, steering, air, suspension, brakes, tyres), scaled to the vehicle's mass and wheel size. Mass, sizes, places, visuals, input actions and which wheels steer or drive by hand stay. `keep` names fields to leave as they are; `overwritten` lists the ones it changed that differed from the preset applied before (your own edits). Example: vehicle.apply_preset {"entity": "car", "feel": "simulation", "keep": ["gears"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | Entity (id or name) with a Vehicle. |
| `preset` | string | no | cityCar, sportsCar, offRoad, van, lorry, motorbike, kart, tank or excavator. Default: the one applied before. |
| `feel` | string | no | arcade, balanced or simulation. Default: the one applied before. |
| `keep` | array | no | Fields to leave as they are: "tyreGrip", or "Vehicle.gears" / "Wheel.antiRoll". |
| `dryRun` | boolean | no | Only say what it would change. |

## `vehicle.create` (modifies state)

Since 0.80.0.

Make a car, boat or aircraft out of a model, out of an entity's parts or out of simple shapes.

Capabilities: read, state, writeProject

With `model` (a .glb/.gltf in the project) or an `entity` that shows one, the wheels are found by name and by shape, the model is split into a body and one file per wheel (in `dir`) and the entity gets RigidBody3D, a box Collider3D that leaves the wheels free, Vehicle, one Wheel child per wheel and the visuals. With an `entity` whose children are the parts, no model is written: the wheel parts move under pivots. With neither, it builds a car (or lorry, motorbike...) out of simple shapes. The entity ends up facing -z. `replace` keeps the `scale`, `forward` and folder of before unless given; files of another vehicle are never written over. It also gets VehicleEffects (skid marks, dust, rumble) and its sounds (`sounds`). The result says what was found, `guessed` (and which argument changes it), `ignored` and the `undo` calls (the files stay). A boat preset (rowingBoat, motorboat, ship, sailingBoat, jetSki) makes a hull that floats instead: a box Collider3D of the model's (or the entity's meshes') size, Buoyancy that sets its draught, Vehicle kind boat and one child per Propeller and Sail; nothing is written to disk, `model` faces +z unless `forward` says else, and `feel`, `wheels`, `dir`, `replace` and `sounds` are refused. Example: vehicle.create {"model": "assets/car.glb", "preset": "sportsCar", "feel": "arcade", "position": [0, 0, 0]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | no | Entity (id or name) to make a vehicle of: it shows a glTF model, or its children are the parts, or it is empty (simple shapes). Leave out to make a new one. |
| `model` | string | no | A .glb/.gltf of the project with the wheels as objects of their own. It is read, never changed. |
| `preset` | string | no | cityCar (default), sportsCar, offRoad, van, lorry, motorbike or kart; tracked: tank or excavator; a boat: rowingBoat, motorboat, ship, sailingBoat or jetSki; hovercraft (made as a boat is, with a HoverCushion); or an aircraft (wings or rotors, no file written): lightPlane, jet, glider, helicopter or drone. |
| `feel` | string | no | arcade, balanced (default) or simulation. |
| `wheels` | array | no | Names of the parts (model nodes or child entities) that are wheels, instead of finding them. |
| `forward` | string ["+x","-x","+z","-z"] | no | The side of the model its front looks to, instead of guessing it from names (with `replace`, default: the side it had). The wheels' axles must run across it. |
| `scale` | number | no | Factor on the model (or on the simple shapes) to get metres, 0.01 for a model in centimetres. Default: 1, or with `replace` what the vehicle was made with. |
| `mass` | number | no | Mass of the vehicle in kg. Default: the preset's, scaled by the volume of the model. |
| `name` | string | no | Name of the new entity (not with `entity`). Default: the model's file name, else the preset. |
| `position` | array | no | [x, y, z] of the ground under the middle of the new vehicle (not with `entity`). |
| `dir` | string | no | Project folder for the split files; refused if it holds another vehicle's. Default: the vehicle's own, else assets/vehicles/<name> (<name>_2, _3... when another vehicle has that one). |
| `replace` | boolean | no | Make again a vehicle this command made (or give one without wheels its wheels), and write over the files it wrote. Default false. |
| `sounds` | boolean | no | Default true: a vehicle without VehicleEffects gets one with synthesized engine loops, tyre squeal, gravel, wind, gear and impact sounds in assets/audio/vehicles/ (WAV; one already there is kept, never written over). |
| `dryRun` | boolean | no | Only say what it would find and make; writes nothing. |

## `voxel.add_frame` (modifies state)

Since 0.72.0.

Add an animation frame to a voxel document: empty, or a copy of another frame.

Capabilities: read, state

`copyFrom` copies the cells of that frame; `at` the position (default last); `duration` seconds. Result: {path, frame, changed, written, dryRun, restore}. Example: voxel.add_frame {"path":"assets/voxels/tree.voxel.json","copyFrom":0,"duration":0.2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `copyFrom` | integer | no | A frame to copy. Omit for an empty frame. |
| `at` | integer | no | Position of the new frame. Default last. |
| `duration` | number | no | Seconds the frame shows, 0.001 to 3600. Default 0.1. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.add_layer` (modifies state)

Since 0.72.0.

Add an empty layer to a voxel document (in every frame).

Capabilities: read, state

`name` (unique; default "Layer N"), `at` the position (default last; later layers draw over earlier ones). Result: {path, layer, name, changed, written, dryRun, restore}. Example: voxel.add_layer {"path":"assets/voxels/tree.voxel.json","name":"leaves"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | no | The layer's name, unique in the document. |
| `at` | integer | no | Position of the new layer. Default last. |
| `visible` | boolean | no | Whether the layer shows. Default true. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.boolean` (modifies state)

Since 0.72.0.

Combine another voxel document into a layer: union, subtract or intersect.

Capabilities: read, state

The other document's frame (its visible layers flattened) is placed with its cell (0,0,0) at `offset`. union: its filled cells overwrite; subtract: they empty the cells; intersect: only the cells under its filled ones stay. Palette indices are copied as they are, so use the same palette. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.boolean {"path":"assets/voxels/tree.voxel.json","other":"assets/voxels/leaf.voxel.json","offset":[4,10,4]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `other` | string | yes | The other voxel document (*.voxel.json). Path the command reads. |
| `otherFrame` | integer | no | Which frame of the other document. Default 0. |
| `offset` | array | no | Where its cell (0,0,0) lands in this document. Default [0,0,0]. |
| `mode` | string ["union","subtract","intersect"] | no | How the two combine. Default "union". |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.box` (modifies state)

Since 0.72.0.

Fill the box between two cells (both inclusive) with a colour.

Capabilities: read, state

Corners in any order; the part outside the grid is skipped. Color 0 erases the box. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.box {"path":"assets/voxels/tree.voxel.json","from":[0,0,0],"to":[15,0,15],"color":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `from` | array | yes | One corner cell [x, y, z]. |
| `to` | array | yes | The opposite corner cell [x, y, z]. |
| `color` | integer | yes | The palette index to write: 1 to 255 is the colour palette[index], 0 empties the cells. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.check`

Since 0.72.0.

Check a voxel document and list its problems with the fix.

Capabilities: read

Result: {ok, path, errors: [{pointer, message, fix}], warnings}. Errors are what the game's parser refuses; warnings are cells that use a palette index with no colour, empty layers and an empty document. Example: voxel.check {"path":"assets/voxels/tree.voxel.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command reads. |

## `voxel.create` (modifies state)

Since 0.72.0.

Write a new voxel document (*.voxel.json): an empty grid, one layer and one frame.

Capabilities: read, state

Creates the model file the voxel commands edit (docs/modeling/MODELING_VOXELS.md): `size` cells x, y, z (each 1 to 1024, at most 16777216 in all; +Y is up), `voxelSize` world units per cell (default 0.1), `pivot` in cells (default the middle of the base) and an optional `palette` of colours for the indices 1, 2, ... It refuses to replace a file unless `overwrite` is true. Result: {path, size, changed, written, dryRun, restore}; restore deletes the new file or puts the replaced document back. Example: voxel.create {"path":"assets/voxels/tree.voxel.json","size":[16,24,16],"palette":["#5d4037","#2e7d32"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `size` | array | no | Cells along x, y, z. Each 1 to 1024 and at most 16777216 cells in all. Default [16,16,16]. |
| `voxelSize` | number | no | World units of one cell side, 0.0001 to 1000. Default 0.1. |
| `pivot` | array | no | Where the model's origin sits, in cells. Default the middle of the base [sx/2, 0, sz/2]. |
| `palette` | array | no | Colours of the palette indices 1, 2, ...: "#rrggbb" or "#rrggbbaa". |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |
| `dryRun` | boolean | no | Only report what would be written. Default false. |

## `voxel.extrude_face` (modifies state)

Since 0.72.0.

Push out or cut in the connected face of a filled cell (the face tool).

Capabilities: read, state

`cell` must be filled with its `face` exposed. The region is the connected cells of that face (same colour only with sameColorOnly, the default). layers > 0 adds that many layers outwards, layers < 0 removes the region and |layers| - 1 layers behind it. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.extrude_face {"path":"assets/voxels/tree.voxel.json","cell":[4,2,4],"face":"+y","layers":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `cell` | array | yes | A filled cell [x, y, z] on the face. |
| `face` | string ["+x","-x","+y","-y","+z","-z"] | no | Which face of the cell: its outward direction. +y is up. Default "+y". |
| `layers` | integer | no | Layers to add (positive) or to cut (negative); 0 does nothing. Default 1. |
| `sameColorOnly` | boolean | no | Only the connected cells of the same colour; false takes any colour. Default true. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.fill` (modifies state)

Since 0.72.0.

Flood fill: recolour the connected cells that hold the same value as the start cell.

Capabilities: read, state

The region is the cells 6-connected to `at` with the same value (empty cells count), bounded by the grid. Nothing changes when the colour is already that value. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.fill {"path":"assets/voxels/tree.voxel.json","at":[4,0,4],"color":5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `at` | array | yes | The start cell [x, y, z], inside the grid. |
| `color` | integer | yes | The palette index to write: 1 to 255 is the colour palette[index], 0 empties the cells. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.from_heightmap` (modifies state)

Since 0.72.0.

Raise columns from a picture: brighter pixels make taller columns.

Capabilities: read, state

Pixel (x, y) is the column x, z = y (the top row of the picture is z = 0). Height = luminance / 255 x maxHeight cells; the covered columns are replaced. `color` is a palette index, or "nearest" for the palette colour closest to the pixel. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.from_heightmap {"path":"assets/voxels/hill.voxel.json","image":"assets/maps/hill.png","maxHeight":12,"color":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `image` | string | yes | The picture (png, jpg, tga, bmp), a project path. Path the command reads. |
| `maxHeight` | integer | no | Cells of a white pixel. Default the grid's height. |
| `color` | any | no | A palette index 1 to 255 (default 1), or "nearest" for the palette colour nearest to each pixel. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.from_model` (modifies state)

Since 0.72.0.

Voxelise a glTF model into a new voxel document, with its colours.

Capabilities: read, state

Reads a .glb or .gltf (vertex colours, material colours and base textures), fills the cells its triangles touch and, with `solid`, its inside; colours are reduced to at most `maxColors` palette entries. Pass exactly one of `resolution` (cells along the longest side) and `voxelSize` (a cell in the model's units). The document gets one layer and one frame and its pivot at the middle of the base. Refuses to replace a file unless `overwrite`. Result: {path, model, size, voxelSize, changed (filled cells), triangles, colorsUsed, written, dryRun, restore, warnings (optional: textures that did not load, whose cells take the material's base colour)}. Example: voxel.from_model {"path":"assets/voxels/crate.voxel.json","model":"assets/models/crate.glb","resolution":32}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `model` | string | yes | The model to voxelise (.glb or .gltf), a project path. Path the command reads. |
| `resolution` | integer | no | Cells along the model's longest side. Give this or voxelSize. |
| `voxelSize` | number | no | Size of one cell in the model's units. Give this or resolution. |
| `solid` | boolean | no | Fill the inside too (a model with holes leaks); false keeps the shell. Default true. |
| `maxColors` | integer | no | At most this many palette colours. Default 255. |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |
| `dryRun` | boolean | no | Voxelise and report; write nothing. Default false. |

## `voxel.info`

Since 0.72.0.

Read a voxel document: size, palette, layers, frames and how many cells use each colour.

Capabilities: read

Result: {path, size, voxelSize, pivot, palette, layers: [{index, name, visible, filledCells}], frames: [{index, duration}], cellsPerPaletteIndex}. Example: voxel.info {"path":"assets/voxels/tree.voxel.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command reads. |

## `voxel.mirror` (modifies state)

Since 0.72.0.

Mirror a layer along an axis: copy one half onto the other, or flip it.

Capabilities: read, state

`mode` low_to_high copies the low coordinates onto the high ones (the middle plane of an odd side stays), high_to_low the other way, flip swaps the halves. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.mirror {"path":"assets/voxels/tree.voxel.json","axis":"x"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `axis` | string ["x","y","z"] | yes | The axis to mirror along. |
| `mode` | string ["low_to_high","high_to_low","flip"] | no | Which half is copied, or flip. Default "low_to_high". |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.paint` (modifies state)

Since 0.72.0.

Recolour filled cells (never adds a cell) inside a box, a sphere or a list of cells.

Capabilities: read, state

`shape` box (from, to), sphere (center, radius) or cells (cells). `onlyIndex` limits it to the cells that hold that palette index. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.paint {"path":"assets/voxels/tree.voxel.json","shape":"sphere","center":[8,16,8],"radius":6,"color":4,"onlyIndex":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `shape` | string ["box","sphere","cells"] | yes | Where to paint. |
| `from` | array | no | box: one corner [x, y, z]. |
| `to` | array | no | box: the opposite corner. |
| `center` | array | no | sphere: the centre cell. |
| `radius` | integer | no | sphere: radius in cells. Default 1. |
| `cells` | array | no | cells: [[x, y, z], ...]. |
| `color` | integer | yes | The palette index to paint. |
| `onlyIndex` | integer | no | Paint only the cells holding this index; 0 = every filled cell. Default 0. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.remove_frame` (modifies state)

Since 0.72.0.

Remove an animation frame (with its cells in every layer) from a voxel document.

Capabilities: read, state

`frame` is the index. The last frame cannot be removed. Result: {path, frame, changed, written, dryRun, restore}; restore holds the whole previous document ({doc}), so undoing brings the frame back with its cells and position. Example: voxel.remove_frame {"path":"assets/voxels/tree.voxel.json","frame":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `frame` | integer | yes | The frame's index. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.remove_layer` (modifies state)

Since 0.72.0.

Remove a layer (with its cells in every frame) from a voxel document.

Capabilities: read, state

`layer` is an index or a name. The last layer cannot be removed. Result: {path, layer, name, changed, written, dryRun, restore}; restore holds the whole previous document ({doc}), so undoing brings the layer back with its cells and position. Example: voxel.remove_layer {"path":"assets/voxels/tree.voxel.json","layer":"fruit"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `layer` | any | yes | The layer's index or name. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.replace_color` (modifies state)

Since 0.72.0.

Change every cell of one palette index to another index (0 removes them).

Capabilities: read, state

Every cell of the layer and frame holding `from` gets `to`. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.replace_color {"path":"assets/voxels/tree.voxel.json","from":2,"to":5}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `from` | integer | yes | The palette index to replace. |
| `to` | integer | yes | The palette index to write; 0 removes the cells. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.resize` (modifies state)

Since 0.72.0.

Change the size of a voxel document: cut or pad every layer and frame, keeping the cells on a side.

Capabilities: read, state

`size` is the new [x, y, z] in cells (each 1 to 1024, at most 16777216 in all; the whole document at most 67108864 cells). `anchor` says which side keeps its cells: "min" (default; the cells stay at the low end, the new space is added or cut at the high end), "center" or "max", for all three axes or per axis {"y":"max"}. A cell that falls outside the new grid is dropped (counted in droppedCells). The pivot moves by the same shift as the cells, so the model keeps its place around its origin. Applies to every layer and frame. Result: {path, oldSize, size, shift, changed (1, or 0 when the size is the same), droppedCells, written, dryRun, restore}; restore holds the whole previous document ({doc}). Example: voxel.resize {"path":"assets/voxels/tree.voxel.json","size":[16,32,16],"anchor":{"y":"min","x":"center","z":"center"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `size` | array | yes | The new size in cells [x, y, z]. Each 1 to 1024 and at most 16777216 cells in all. |
| `anchor` | any | no | Which side keeps its cells: "min" (default), "center" or "max", for all axes, or an object {"x":..., "y":..., "z":...} with the axes to change from min. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.restore` (modifies state)

Since 0.72.0.

Put back a voxel document edit: run the `restore` another voxel command returned.

Capabilities: read, state

Pass exactly one of: `doc` (the whole document to write; null deletes the file), `text` (the raw bytes of the file, kept when an overwrite replaced a file that did not parse), `cells` ([[x, y, z, color], ...] with `layer` and `frame`), `colors` / `materials` (palette entries as voxel.set_palette takes them), `removeLayer` or `removeFrame` (an index). The file is written in its canonical form: a hand-written file comes back with the same cells and settings, re-serialized, not byte for byte. Result: {path, changed, written, dryRun, restore} where `restore` undoes this restore. Example: voxel.restore {"path":"assets/voxels/tree.voxel.json","cells":[[3,0,2,0]]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `text` | string | no | The raw text to write as the file, verbatim. |
| `doc` | any | no | The whole document (a factoria.voxel/1 object) to write, or null to delete the file. |
| `cells` | array | no | Cells to put back: [[x, y, z, color], ...]. |
| `colors` | object | no | Palette colours to put back (index as text -> colour). |
| `materials` | object | no | Palette material properties to put back (index as text -> properties). |
| `removeLayer` | integer | no | Remove this layer (undo of voxel.add_layer). |
| `removeFrame` | integer | no | Remove this frame (undo of voxel.add_frame). |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.set` (modifies state)

Since 0.72.0.

Write a list of cells of a voxel document.

Capabilities: read, state

Each cell is [x, y, z, color]: color 1 to 255 sets the palette index, 0 removes the cell. A cell outside the grid is skipped; a cell listed twice ends with the last value. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.set {"path":"assets/voxels/tree.voxel.json","cells":[[3,0,2,1],[3,1,2,1]]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `cells` | array | yes | The cells to write: [[x, y, z, color], ...]. Color 0 removes the cell. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.set_frame` (modifies state)

Since 0.72.0.

Change the duration of an animation frame of a voxel document.

Capabilities: read, state

`frame` is the index, `duration` the seconds it shows (above 0, up to 3600). Result: {path, frame, duration, changed, written, dryRun, restore}; restore is {command: "voxel.set_frame", args} with the previous duration. Example: voxel.set_frame {"path":"assets/voxels/tree.voxel.json","frame":1,"duration":0.2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `frame` | integer | yes | The frame's index. |
| `duration` | number | yes | Seconds the frame shows, above 0 to 3600. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.set_info` (modifies state)

Since 0.72.0.

Change the voxel size or the pivot of a voxel document.

Capabilities: read, state

`voxelSize` is the world units of one cell side (0.0001 to 1000); `pivot` is where the model's origin sits, in cells [x, y, z] (numbers, not only whole). The cells do not move. One of them is needed. Result: {path, voxelSize, pivot, changed, written, dryRun, restore}; restore is {command: "voxel.set_info", args} with the previous voxelSize and pivot. Example: voxel.set_info {"path":"assets/voxels/tree.voxel.json","voxelSize":0.05,"pivot":[8,0,8]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `voxelSize` | number | no | World units of one cell side, 0.0001 to 1000. |
| `pivot` | array | no | Where the model's origin sits, in cells [x, y, z]. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.set_layer` (modifies state)

Since 0.72.0.

Rename a layer of a voxel document or show or hide it.

Capabilities: read, state

`layer` is an index or a name; `name` (unique, not empty) and `visible` are each optional but one is needed. Result: {path, layer, name, visible, changed, written, dryRun, restore}; restore is a light one: {command: "voxel.set_layer", args} with the previous name and visibility. Example: voxel.set_layer {"path":"assets/voxels/tree.voxel.json","layer":"leaves","visible":false}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `layer` | any | yes | The layer's index or name. |
| `name` | string | no | The new name, unique in the document. |
| `visible` | boolean | no | Whether the layer shows. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.set_palette` (modifies state)

Since 0.72.0.

Set palette colours and colour properties (emissive, roughness, metalness, transparency).

Capabilities: read, state

`colors` maps a palette index (text "1" to "255") to "#rrggbb" or "#rrggbbaa"; `materials` maps an index to the properties to change (0 to 1 each). Result: {path, changed (entries that differ now), written, dryRun, palette, restore}; restore holds the previous values of the entries named. Example: voxel.set_palette {"path":"assets/voxels/tree.voxel.json","colors":{"1":"#5d4037"},"materials":{"2":{"emissive":0.6}}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `colors` | object | no | Palette index (as text) -> colour "#rrggbb" or "#rrggbbaa". |
| `materials` | object | no | Palette index (as text) -> {emissive, roughness, metalness, transparency}, each 0 to 1; only the keys given change. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `voxel.sphere` (modifies state)

Since 0.72.0.

Fill the cells within a radius of a centre cell with a colour.

Capabilities: read, state

A cell is in when its squared distance from the centre is at most radius squared; radius 0 is the centre cell. Result: {path, layer, frame, changed (cells that changed), written, dryRun, restore}; `restore` is a {command, args} call of voxel.restore with the previous value of every changed cell (null on dryRun or when nothing changed); an edit of more than 100000 cells returns the previous document instead ({doc}, run-length coded and compact). Example: voxel.sphere {"path":"assets/voxels/tree.voxel.json","center":[8,16,8],"radius":5,"color":3}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The voxel document (*.voxel.json), inside the project, e.g. assets/voxels/tree.voxel.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `center` | array | yes | The centre cell [x, y, z]. |
| `radius` | integer | no | Radius in cells. Default 1. |
| `color` | integer | yes | The palette index to write: 1 to 255 is the colour palette[index], 0 empties the cells. |
| `layer` | any | no | The layer to edit: its index or its name. Default 0 (the first). A layer that does not exist is an error; add one with voxel.add_layer. |
| `frame` | integer | no | The animation frame to edit, default 0. A frame that does not exist is an error; add one with voxel.add_frame. Default 0. |
| `dryRun` | boolean | no | Compute and report what would change; write nothing and return no restore. Default false. |

## `water.add_lake` (modifies state)

Since 0.66.0.

Make a lake or pond: a rectangle of water at a height.

Capabilities: read, state, writeProject

Creates an entity with a Water of shape plane centred on `position` ([x, z] or [x, y, z], metres) at height `level` (or position y; default 0), `size` [x, z] metres (default 100 x 100), optional `yaw` degrees. Passing `id` of a lake that exists moves and resizes it instead of adding another (with position [x, z] and no `level` it keeps its height). Result: {water, created, updated, level, size, note, undo}: `undo` is command lines to run in order (destroy a new lake; put an updated one's old fields back). Example: water.add_lake {"position":[40,-12],"size":[60,40],"level":3.5}

The lake is a flat rectangle: it does not dig. Shape the ground yourself so the basin below `level` holds the water (terrain.sculpt, or terrain.apply_spline mode carve), and put `level` just under the rim. The waves are Water.waveHeight, waveLength, waveDirection, choppiness (a lake is calm by default: waveHeight 0.4); `water` is an object of any other Water fields. water.sample over the lake answers the surface height and depth. Undo: run the lines of `undo` (they destroy a new lake and put an updated one's old fields and Transform back).

| Argument | Type | Required | Description |
|---|---|---|---|
| `position` | array | yes | Centre [x, z] or [x, y, z] in world metres. |
| `size` | array | no | Extent [x, z] in metres (default [100, 100]). |
| `level` | number | no | World height of the surface (default: position y, else 0). Must agree with position y when both are given. |
| `yaw` | number | no | Rotation about the vertical axis, degrees. |
| `id` | string | no | Id for the new lake (default "lake"); the id of an existing lake updates it. |
| `name` | string | no | Display name of a new lake. |
| `waveHeight` | number | no | Water.waveHeight, metres. |
| `waveLength` | number | no | Water.waveLength, metres. |
| `waveDirection` | number | no | Water.waveDirection, degrees. |
| `choppiness` | number | no | Water.choppiness, 0..1. |
| `waveCount` | integer | no | Water.waveCount, 1..8. |
| `seed` | integer | no | Water.seed. |
| `flowSpeed` | number | no | Current in m/s along waveDirection. |
| `water` | object | no | Any other Water fields. |

## `water.add_ocean` (modifies state)

Since 0.66.0.

Make the ocean: one infinite sea per scene, driven by the wind.

Capabilities: read, state, writeProject

Creates the scene's ocean (a Water of shape ocean, id "ocean") at height `level` (default 0); a second call updates it instead of adding another. `windSpeed` m/s and `windDirection` degrees drive the waves (a negative value reads the scene's wind), `fetch` km, `swellHeight`, `swellDirection`, `swellLength`, `whitecaps` 0..1 and `oceanWaveCount` 4..32 shape them; `water` takes any other Water fields. Result: {water, created, updated, level, windSpeed, oceanWaveCount, undo (command lines: destroy a new ocean, restore an updated one's old fields)}. Example: water.add_ocean {"level":0,"windSpeed":14,"swellHeight":1.5}

The ocean covers every point of the world (water.sample says covered everywhere), so land is whatever stands above `level`: put a Terrain or meshes there. Lakes and rivers are separate Waters; where several cover a point the lowest surface above it wins. Only the fields you pass change on an update. Undo: run the lines of `undo` (they destroy a new ocean and put an updated one's old fields and height back).

| Argument | Type | Required | Description |
|---|---|---|---|
| `level` | number | no | World height of the still sea (default 0). |
| `windSpeed` | number | no | m/s; negative = the scene wind (default 10). |
| `windDirection` | number | no | Degrees from +X towards +Z; negative = the scene wind direction. |
| `fetch` | number | no | Kilometres of open water the wind blows over. |
| `swellHeight` | number | no | Metres, crest to trough, of the long swell (default 0). |
| `swellDirection` | number | no | Degrees. |
| `swellLength` | number | no | Metres. |
| `whitecaps` | number | no | Amount of whitecaps 0..1. |
| `oceanWaveCount` | integer | no | Waves in the set, 4..32. |
| `seed` | integer | no | Water.seed. |
| `water` | object | no | Any other Water fields. |

## `water.add_river` (modifies state)

Since 0.66.0.

Make a river along a Spline: a Water bound to it and, on a Terrain, a carved bed.

Capabilities: read, state, writeProject

Binds a Water (shape spline) to the entity `spline` and, when the scene has a Terrain and `carve` is not false, carves the bed with terrain.apply_spline (mode carve), so the bed stays a modifier that follows the spline. The river is as wide as the Spline (Spline.width, points[i].width); `width` overrides it. Calling it again on the same spline updates the river and the carve. Example: water.add_river {"spline":"river","depth":2,"flowSpeed":1.5}

The Water entity is a SIBLING of the spline (same parent, identity Transform), id "<spline>_water"; the surface sits at the height of the curve, so draw the curve at the water level, just under the banks: the carve digs `depth` metres below it and never raises the ground, and the falloff blends the banks back to the original ground. `width` also sets the carved band; Water.widthScale = width / Spline.width. `layer` (0..7) paints that Terrain layer along the bed (a muddy bed). The current is `flowSpeed` m/s along the curve (what water.sample reports as `flow` and a Buoyancy follows). `water` is an object of any other Water fields (waveHeight, shallowColor, clarity, ...; the command owns shape and spline). With no Terrain in the scene, or `carve` false, only the Water is made. The carve is checked first (a dry run), so a refusal changes nothing. A call on a river that exists changes only what it names: width, depth and falloff you leave out keep the river's own (the width from Water.widthScale * Spline.width, depth and falloff from the bed's modifier); a width of 0 counts as left out. The bed also keeps `clearFoliage` and clears only the Foliage entities the old modifier took instances from (the modifier keeps no list of its own; one that cleared nothing is no longer named, so a repeat that finds none clears every Foliage with a file). `width` must be 0.01 to 100 times Spline.width (error at /width, with the range in metres). `save` writes the terrain files now. Result: {water, spline, created, updated, carved, terrain?, carve? {changedSamples, paintedTexels, modifiers}, warnings? (height samples cut by the terrain's range), createdFiles? (splat maps made for `layer`), saved? (files written), unsavedTerrain? (true while the changed terrain files are not on disk), note? (no Terrain: nothing carved), widthScale, flowSpeed, surface (a reminder where the water surface is: the height of the curve), undo}. `undo` is a list of command lines to run in order: a new river is destroyed and its new bed modifier removed; an update puts the old Water fields back and gives the previous bed modifier back (a modifier that existed before the call is restored, never removed; foliage it had cleared is not brought back). With `save` true the undo restores the terrain in memory only, not on disk: run terrain.save (or save the scene) after it.

| Argument | Type | Required | Description |
|---|---|---|---|
| `spline` | string | yes | Entity id of the Spline (the river centreline) the water follows. |
| `terrain` | string | no | Entity id of the Terrain to carve (default: the only Terrain of the scene). |
| `width` | number | no | River width in metres, 0.01 to 100 times Spline.width (0 or left out = keep the river's width; a new river uses the Spline's own). |
| `save` | boolean | no | Also write the changed terrain files now (atomic), so the bed reaches the disk. Default false. |
| `depth` | number | no | Metres of bed below the curve (default 1.5; on a river that already has a bed, the depth it has). |
| `carve` | boolean | no | false = only the Water, leave the Terrain alone. Default true. |
| `falloff` | number | no | Metres of bank blended back to the original ground (default 6; on a river that already has a bed, the falloff it has). |
| `layer` | integer | no | Terrain layer to paint along the bed (default: none). |
| `flowSpeed` | number | no | Current in m/s along the curve (Water.flowSpeed). |
| `waveHeight` | number | no | Water.waveHeight, metres. |
| `waveLength` | number | no | Water.waveLength, metres. |
| `waveDirection` | number | no | Water.waveDirection, degrees. |
| `choppiness` | number | no | Water.choppiness, 0..1. |
| `waveCount` | integer | no | Water.waveCount, 1..8. |
| `seed` | integer | no | Water.seed. |
| `water` | object | no | Any other Water fields, such as {"clarity":12,"shallowColor":"#2a8"}. |

## `water.ripple` (modifies state)

Since 0.66.0.

Make a ripple on a 3D Water at a world point: a dropped stone, a drop, a fish, an oar. Visual only.

Capabilities: read, state

Asks the water renderer for a ripple at `position` ([x, z] or [x, y, z] in metres) of the Water that covers it (or of `entity`): a bump of `radius` metres and `strength` 0..1 (0.3 = a stone dropped from a few metres, 1 = the strongest a ripple gets) that spreads out as rings, in the next frame the camera draws that Water. It is only a picture: water.sample, Buoyancy and the physics do not see it. Result: {queued, visible, water, position, radius, strength, reason?, note}. `queued` is false (with a `reason`) when no Water covers the point, the Water has `ripples` off or 64 requests already wait. `visible` is false when this run cannot draw ripples: headless, or the graphics preset has no waterDepth (low); a GPU that cannot sample RGBA32F draws none either (the engine warns once). Example: water.ripple {"position": [4, 0, -2], "radius": 0.8, "strength": 0.4}

The ripples live in a field of 128 x 128 cells of 25 cm (a 32 m square) around the camera: a request outside it is ignored when the frame is drawn. The renderer takes the requests of a frame at the point where it makes the splashes of the bodies; a request that waits more than half a second of the engine clock for a frame (nothing drew) is dropped. The push is strength * 0.08 m of velocity per step over the cells within `radius`, the same scale as the splash of a body (ripple_splash_amount). The same calls on the same frames give the same field (a request is applied on the frame that draws it, so another frame rate moves it by a step). Not an error: no covering Water, `ripples` false, a full queue (the result says it).

| Argument | Type | Required | Description |
|---|---|---|---|
| `position` | array | yes | World point [x, z] or [x, y, z] in metres. With y, the Water that covers the point is chosen like water.sample does; without it, the highest Water that covers [x, z]. |
| `radius` | number | no | Metres: the size of the bump. 0.1..6. Default 0.5. |
| `strength` | number | no | 0..1: how hard it pushes the surface; 1 is the most a ripple gets (the splash of a body falling in at about 25 m/s), 0.3 a stone dropped from a few metres. Default 0.3. |
| `entity` | string | no | Entity (id or name) of a Water: it takes the ripple whether or not it covers `position`. Default: the Water that covers the point. |

## `water.sample`

Since 0.66.0.

Where is the water surface at a world point? Height, depth, normal and current of the Water components, waves included.

Capabilities: read

Asks the Water components (docs/OUTDOORS.md, "Water") about the world point `position` [x, y, z] in metres, at the engine clock: the same deterministic waves the water renderer draws and a Buoyancy floats on. Result: {covered, height, depth, normal, flow, water}. `covered` is false when no active Water covers the point (then the other fields are null). `height` is the world y of the surface there, waves included; `depth` is height minus position y (positive = the point is under water); `normal` is the unit surface normal; `flow` is the current [x, z] in m/s; `water` is the id of the entity of the Water. When several Water cover the point, the lowest surface above it wins (the water it is in), else the highest below it. A river covers a strip as wide as its Spline, a plane its rectangle, an ocean everything. Example: water.sample {"position": [4, 1.5, -2]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `position` | array | yes | World point [x, y, z] in metres. |

## `weather.covered`

Since 0.64.0.

Is a world point under a roof? Read from the cover map of the weather's precipitation.

Capabilities: read

Asks the cover map (docs/outdoors/OUTDOORS_WEATHER.md, "Precipitation") about the world point (x, y, z) in metres. The map is a 32 x 32 grid of 1 m cells around the active perspective camera, rebuilt a few cells a step with rays cast straight up from the camera's height (12 m long, static colliders only). Result: {covered, known, roofY}. `known` is false when the map cannot say: no Weather drives the world, `precipitationParticles` is off, nothing is falling or wet yet, the camera is orthographic (the map is 3D only), the point is more than 16 m from the camera or its cell has not been measured yet; `covered` is then false. `covered` is true when the cell has a roof above the camera's height and the point is below it; `roofY` is the height of that roof (null when there is none). A roof lower than the camera does not count. Example: weather.covered {"x": 4, "y": 1.5, "z": -2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `x` | number | yes | World x in metres. |
| `y` | number | yes | World y (up) in metres. |
| `z` | number | yes | World z in metres. |

## `weather.create` (modifies state)

Since 0.64.0.

Write a new weather state file (*.weather.json) that starts from a built-in state.

Capabilities: read, writeProject

Creates the document that Weather.state (or a schedule or pool entry) names (docs/OUTDOORS.md, "Weather"): targets for cloud cover, fog, wind, sun dimming, precipitation, wetness, snow, puddles and lightning. `preset` is the built-in state to start from: rain (default), clear, cloudy, storm, snow, fog or sandstorm. The document is checked with the game's own parser and nothing is written if it fails. It refuses to replace a file unless `overwrite` is true. Result: {path, preset, keys}. Then edit the values with fs.edit (an `ambience` clip, `ambienceVolume` and `thunder` clips can be added), set Weather.state to the path and run project.validate. Example: weather.create {"path":"assets/weather/monsoon.weather.json","preset":"storm"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The weather state file (.weather.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `preset` | string ["clear","cloudy","rain","storm","snow","fog","sandstorm"] | no | The built-in state whose values the file starts with. Default "rain". |
| `overwrite` | boolean | no | Replace the file if it exists. Default false. |

## `worldmap.create` (modifies state)

Since 0.68.0.

Write a new world map file (*.worldmap.json) and, without `elevation`, a blank elevation picture.

Capabilities: read, writeProject

Creates the document that terrain.from_map reads (docs/BIG_WORLDS_WORLDMAP.md, "The *.worldmap.json document"): the painted elevation picture (and optionally a rainfall picture), the seed, the size in metres, the height of a white pixel and the biome set. When `elevation` is not given it writes a gentle island as a 16-bit grayscale PNG of `resolution` x `resolution` pixels (default 129) next to the document (same name, .png) and names it, so the World Map section has something to paint on; an existing picture is only replaced with `overwrite`. A given `elevation`, `rainfall` or `biomes` path is written as is (project.validate checks it; it need not exist yet). The document is checked with the game's own parser before anything is written; with `dryRun` nothing is written and the result says what would be. Result: {path, elevation, elevationWritten, resolution (only for a blank picture), written, dryRun}. Example: worldmap.create {"path":"assets/maps/island.worldmap.json","size":4096,"seed":7}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | The world map file (.worldmap.json), inside the project (absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `elevation` | string | no | Project path of the elevation PNG (white = heightScale metres). Omit to get a blank gentle island written next to the document. |
| `rainfall` | string | no | Project path of the rainfall PNG (white = wettest). Omit for uniform moisture. |
| `size` | number | no | Metres of the terrain side, 1 to 1e6. Default 2048. |
| `heightScale` | number | no | Metres of a white pixel, 0.001 to 1e5. Default 400. |
| `seed` | integer | no | Seeds the detail noise and the erosion: the same seed and pictures give the same world. Default 0. |
| `biomes` | string | no | Project path of a *.biomes.json (see biomes.create). Omit for the built-in default set. |
| `resolution` | integer | no | Pixels per side of the blank elevation picture; only used when `elevation` is omitted. Default 129. |
| `overwrite` | boolean | no | Replace the document and the blank picture if they exist. Default false. |
| `dryRun` | boolean | no | Only report what would be written; write nothing. Default false. |

