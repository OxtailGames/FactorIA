# Animation graphs: editing and watching them with commands

`animator.*` builds and changes a state machine without writing JSON by hand, and shows what it does while the game
runs. The format itself is in [Animation graphs](ANIMATION_GRAPH.md) and [Layers and bone masks](ANIMATION_3D_LAYERS.md).
The authoring commands are in the editor, `factoria call` and MCP only; `animator.state`, `.set`, `.trigger` and
`.scrub` are part of the runtime. `engine.describe_command` gives every command's arguments, and so does the
[command reference](../reference/README.md) (repository only, not in the binary).

## What a command edits

- `graph` (a `*.animgraph.json` path) edits the file. `entity` edits the Animator's own `params`, `states`,
  `transitions` and `layers`, which are laid over its graph file. Give exactly one.
- `layer` names a layer; without it the base machine is edited. A state is a path: `move/run`.
- Every edit is checked like `validate` checks it before anything is written. An edit that would add an error writes
  nothing and says where; errors the graph already had do not stop it. New warnings come back in `warnings`.
- Every edit takes `dryRun` and returns `changed`, the graph's `revision` and, when it wrote something, `undo`: the
  call that takes it back (`animator.restore`). Edits are taken back last one first: when the file changed after the
  edit, `animator.restore` answers `conflict` and leaves it. An edit of a file that breaks the own fields of an Animator
  over it, in the open scenes, says so in `warnings`. Key order and the fields the engine does not know are kept.
- Transitions are tried in order, so they are changed by their place in the list (`index`, from `animator.get`). Changing,
  removing or moving one needs the `revision` you read: if the graph changed meanwhile the call is refused with
  `conflict`. The other edits of an existing machine take `revision` too.
- A graph file has no clips of its own: only an edit with `entity` can check that a state's `clip` exists.

| Command | Does |
| --- | --- |
| `animator.create` | a new graph file, and gives it to `entity`'s Animator |
| `animator.get` | the machine as written: parameters, states, transitions, layers, `revision`, state paths, what `validate` says |
| `animator.set_param`, `remove_param` | a parameter (not removed while something reads it) |
| `animator.set_state`, `remove_state`, `rename_state` | a state; renaming follows every `from`, `to`, `entry`, `onExit` and start state |
| `animator.set_transition`, `remove_transition`, `move_transition` | a transition of a level (`machine` = the path of a sub-machine) |
| `animator.set_layer`, `remove_layer`, `move_layer`, `set_mask` | layers and named masks |
| `animator.set_layout` | where the nodes are drawn, kept under `editor` in the file |
| `animator.extract`, `inline` | the Animator's machine to a graph file, and back |

`remove_state` is refused while something names the state; `force: true` removes those transitions with it, and a
machine that loses its `entry` starts at its first remaining state. `rename_state` does not edit scripts: its result
lists the files that quote the old name in `mentions`. A game ignores `editor`, and exports leave it out of the graph
files.

## Watching it run

`animator.state {entity}` answers with the state that plays and the machines around it (`open`), the clips that sound and
their weights (`sources`, with the fade and the blend phase), each layer, the parameters and the last 32 transitions,
each with the step it happened in and why (`when speed > 0.1`, `finished`). `animator.set` and `animator.trigger` drive
it. `animator.scrub` evaluates a state at a time, with the `values` you give, and returns the pose (`bones`) without
moving the game: no events, no root motion, and nothing in the world changes, so it can be asked at any time (editing,
playing or paused).

## `anim.check`

`anim.check {entity}` or `{graph}` reports, besides the clip findings: what `validate` says, states nothing leads to,
parameters no file sets (a text search of the project), clips of another skeleton, a blend space with a gap in its
directions or whose points are far from their clips' ground speed, a mask that touches no bone, and synced clips with no
marker in common. Where a command can mend a finding, `fix` is that command and its arguments. A clip fix in a blend
with a gap has a placeholder for the clip to add. Skeleton, clip and mask checks need `entity`.

## Recipe: locomotion and combat with commands only

It starts from a rigged humanoid at `assets/models/hero.rig.glb` ([Rigging](../RIGGING.md)). The base machine walks and
runs by `speed`, leaves for a two-blow heavy attack (a machine of its own) and for a hit reaction; a layer attacks with
the upper body while the legs go on, when `armed` is 1. The list below is run by the engine's tests: each entry is one
command and its arguments.

<!-- recipe: locomotion-combat -->
```json
[
  ["anim3d.generate", {"rig": "assets/models/hero.rig.glb", "kind": "idle", "out": "anim/hero_idle.anim.json"}],
  ["anim3d.generate", {"rig": "assets/models/hero.rig.glb", "kind": "walk", "out": "anim/hero_walk.anim.json"}],
  ["anim3d.generate", {"rig": "assets/models/hero.rig.glb", "kind": "run", "out": "anim/hero_run.anim.json"}],
  ["anim3d.clean", {"path": "anim/hero_run.anim.json", "out": "anim/hero_run.anim.json", "lockFeet": true,
    "overwrite": true}],
  ["anim3d.generate", {"rig": "assets/models/hero.rig.glb", "kind": "attack", "out": "anim/hero_attack.anim.json"}],
  ["anim3d.generate", {"rig": "assets/models/hero.rig.glb", "kind": "hit", "out": "anim/hero_hit.anim.json"}],
  ["scene.spawn", {"id": "hero", "name": "hero", "components": {
    "MeshRenderer": {"mesh": "assets/models/hero.rig.glb"},
    "Animator": {"clips": {"idle": "anim/hero_idle.anim.json", "walk": "anim/hero_walk.anim.json",
      "run": "anim/hero_run.anim.json", "attack": "anim/hero_attack.anim.json", "hit": "anim/hero_hit.anim.json"}}}}],

  ["animator.create", {"graph": "anim/hero.animgraph.json", "entity": "hero", "params": {"speed": 0, "armed": 0}}],
  ["animator.set_state", {"graph": "anim/hero.animgraph.json", "state": "locomotion", "fields": {"blend": {
    "type": "1d", "x": "speed", "sync": true, "points": [
      {"clip": "idle", "at": 0}, {"clip": "walk", "at": 1.03}, {"clip": "run", "at": 3.5}]}}}],
  ["animator.set_state", {"graph": "anim/hero.animgraph.json", "state": "combat", "fields": {
    "entry": "first",
    "states": {"first": {"clip": "attack", "loop": false}, "second": {"clip": "attack", "loop": false, "speed": 1.3}},
    "transitions": [{"from": "first", "to": "second", "when": "heavy", "exitTime": 0.5},
                    {"to": "exit", "onFinish": true}]}}],
  ["animator.set_state", {"graph": "anim/hero.animgraph.json", "state": "hit",
    "fields": {"clip": "hit", "loop": false}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json",
    "fields": {"from": "locomotion", "to": "combat", "when": "heavy", "fade": 0.1}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json",
    "fields": {"onExit": "combat", "to": "locomotion", "fade": 0.2}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json",
    "fields": {"to": "hit", "when": "hurt", "fade": 0.05}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json",
    "fields": {"from": "hit", "to": "locomotion", "onFinish": true}}],

  ["animator.set_mask", {"graph": "anim/hero.animgraph.json", "name": "upper", "mask": {"bones": ["role:spine"]}}],
  ["animator.set_layer", {"graph": "anim/hero.animgraph.json", "layer": "upper",
    "fields": {"mask": "upper", "weight": "armed"}}],
  ["animator.set_state", {"graph": "anim/hero.animgraph.json", "layer": "upper", "state": "guard",
    "fields": {"clip": "idle"}}],
  ["animator.set_state", {"graph": "anim/hero.animgraph.json", "layer": "upper", "state": "slash",
    "fields": {"clip": "attack", "loop": false}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json", "layer": "upper",
    "fields": {"from": "guard", "to": "slash", "when": "attack", "fade": 0.1}}],
  ["animator.set_transition", {"graph": "anim/hero.animgraph.json", "layer": "upper",
    "fields": {"from": "slash", "to": "guard", "onFinish": true, "fade": 0.15}}],

  ["animator.set", {"entity": "hero", "name": "speed", "value": 1.03}],
  ["animator.set", {"entity": "hero", "name": "armed", "value": 1}],
  ["game.step", {"frames": 60}],
  ["animator.trigger", {"entity": "hero", "name": "attack"}],
  ["game.step", {"frames": 6}],
  ["animator.state", {"entity": "hero"}],
  ["animator.trigger", {"entity": "hero", "name": "heavy"}],
  ["game.step", {"frames": 6}],
  ["animator.state", {"entity": "hero"}],
  ["animator.scrub", {"entity": "hero", "state": "locomotion", "values": {"speed": 3.5}, "time": 0.25,
    "bones": ["foot_l", "foot_r"]}],
  ["anim3d.preview", {"path": "anim/hero_attack.anim.json", "frames": 4, "cell": 128}],
  ["anim.check", {"entity": "hero"}]
]
```

What to look for:

- The first `animator.state`: `state` is `locomotion`, `sources[0].blend.clips` weighs `walk`, and the layer `upper` is
  in `slash`.
- The second: `state` is `combat/first` and `transitions` ends with `when heavy`.
- `anim3d.preview` draws the attack as a strip of poses; look at it (`path` in the result) and draw the other clips the
  same way.
- `anim.check` comes back with no findings. A blend point far from its clip's ground speed (here `walk` travels 1.03
  units per second) would show there with the `animator.set_state` that moves it, and a foot that slides in a generated
  clip as `foot_skate`, which `anim3d.clean` mends (the second step).

A script then only feeds the parameters: `self.entity.animator.set("speed", v)`,
`animator.trigger("attack")`.
