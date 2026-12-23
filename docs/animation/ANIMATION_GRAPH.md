# Animation graphs: the state machine, `when` and `*.animgraph.json`

The `Animator`'s state machine ([ANIMATION.md](../ANIMATION.md), "State machine") is one and the same for skinned glTF
models, for 2D `*.anim.json` clips and for the layers of 2D clips. This page has the grammar of `when` and the graph file
that several entities share. "Blend states" covers states that mix several clips by parameters.

## The `when` grammar

A transition's `when` is an expression over the machine's parameters and the triggers of this step:

| Form | Holds when |
| --- | --- |
| `speed` | the parameter is not 0 (booleans count as 1/0), or `trigger("speed")` was called this step |
| `speed > 0.1` | the comparison holds: `>` `>=` `<` `<=` `==` `!=`, each side a parameter, a number, `true` or `false` |
| `!falling` | `falling` does not hold |
| `a && b` | both hold (`&&` binds tighter than `\|\|`) |
| `a \|\| b` | either holds |
| `(a \|\| b) && c` | parentheses group |
| `!(hp > 0)` | a comparison is negated with parentheses: `!hp > 0` is not accepted |

A comparison cannot be chained (`0 < speed < 1`) and a group cannot be compared (`(a && b) == 1`). Write `&&`, `||` and
`!`, not the words `and`, `or`, `not`. A name in a comparison reads the parameter alone: a trigger counts there as 0. A
name that is no parameter counts as 0.

An expression the grammar does not accept still runs: split at `&&`, with every part read as one name, `!name` or one
comparison, so a project that worked before keeps working. It logs one warning per entity with the column, what was
expected and the parameter names, and `validate` reports it as an error with the file, the JSON pointer and the column.

## The graph file

`Animator.graph` names a `*.animgraph.json` file ([schema](../../schemas/animgraph.schema.json)):

```json
{
  "format": "factoria.animgraph/1",
  "params": { "speed": 0, "grounded": true },
  "states": {
    "idle": { "clip": "Idle" },
    "run":  { "clip": "Run", "speed": 1.2, "onEnter": "started_running" },
    "jump": { "clip": "Jump", "loop": false }
  },
  "transitions": [
    { "from": "idle", "to": "run",  "when": "speed > 0.1 && grounded", "fade": 0.15 },
    { "from": "run",  "to": "idle", "when": "speed <= 0.1" },
    { "to": "jump", "when": "jump", "fade": 0.1 },
    { "from": "jump", "to": "idle", "onFinish": true }
  ]
}
```

```json
"Animator": { "graph": "anim/hero.animgraph.json" }
```

The states name clips of the entity that plays them: the glTF's animations and the keys of `Animator.clips` for a skinned
model, the keys of `Animator.clips` for 2D clips. The file holds no clips of its own, and the layers of a 2D Animator
keep their `states` and `transitions` inline. In the file every transition needs a `to`, and a section with nothing in it
is left out (`null` is refused).

### The file and the inline fields

With both set, the file is the base and the Animator's inline `params`, `states` and `transitions` add to it or replace
by name:

- A parameter or a state of the same name is replaced whole: an inline state does not keep the file's `loop` or `speed`.
- Transitions are matched by their `from` and `to`. The inline transitions of a pair take the place of the file's first
  one of that pair (the file's other ones of that pair are dropped); inline transitions of a new pair go after the file's,
  so the file's are tried first.
- The start state is `Animator.state`, else the first state of the file, else the first inline one.

A parameter that is a number in one place and a boolean in the other is a `validate` error.

### While the game runs

The file is read when the Animator starts and looked at again every 15 steps: saving it changes the running machine.

- The state that plays takes its new `clip`, `loop` and `speed`; `onEnter` is not sent again.
- A state that disappears gives way to the start state, with one warning. A machine left with no states at all drops
  `state`, with a warning, and the clip that plays goes on.
- New parameters get their start value; the values the game has set are kept.
- A file that cannot be read is warned once; the last good one stays (the inline fields alone, if there never was one).

Assigning `graph` from a script (`entity.set("Animator", { graph: "..." })`) switches graphs the same way, also on an
Animator that had none: it enters the start state at the next step, while a `state` that already names one of the merged
machine's states (an inline one, say) is kept. `animator.set` takes the new graph's parameters at once. A clip asked for
with `animator.play` in the same frame gives way to a state the machine enters.

## Blend states

A state of a skinned glTF `Animator` has a `clip` or a `blend`, which mixes several clips by one or two parameters:

```json
"states": {
  "move":   { "blend": { "type": "1d", "x": "speed", "sync": true, "points": [
      { "clip": "Idle", "at": 0 }, { "clip": "Walk", "at": 1.4 }, { "clip": "Run", "at": 4 } ] } },
  "strafe": { "blend": { "type": "2d", "x": "side", "y": "forward", "space": "directional", "sync": true, "points": [
      { "clip": "Idle", "at": [0, 0] }, { "clip": "Walk", "at": [0, 1] }, { "clip": "Back", "at": [0, -1] },
      { "clip": "Left", "at": [-1, 0] }, { "clip": "Right", "at": [1, 0] } ] } }
}
```

| Key | Meaning |
| --- | --- |
| `type` | `"1d"` or `"2d"` |
| `x`, `y` | the parameters that give the position (`y`: 2d only). A boolean counts 1/0, a missing or non-finite value 0 |
| `space` | 2d: `"cartesian"` (default) or `"directional"` (angle and length, for movement in every direction) |
| `sync` | `true`: the clips share one phase (default `false`: each runs at its own time) |
| `points` | 1 to 64 of `{ "clip", "at", "speed" }`: `at` is a number (1d) or `[x, y]` (2d), `speed` is 0.01 to 100 |

The weights are never negative, add up to 1, change without jumps and are exactly 1 at a point. 1d mixes the two points
around the position and holds the first or last one beyond the ends; its points are written by ascending `at`. 2d uses
gradient bands, so points can be anywhere, but not all on one line. One point is that clip.

### Phase and sync markers

With `sync`, every clip is at the same place of the cycle and the cycle lasts the weighted length of the clips, so the
feet of a walk and a run do not slide apart. The place is measured between **sync markers**, named moments of a clip:

- a 3D clip file lists them: `"markers": [{ "name": "footL", "time": 0 }, { "name": "footR", "time": 0.5 }]`;
- a graph file gives them to a clip by name, a glTF animation included, and these replace the clip's own:
  `"markers": { "Walk": [{ "name": "footL", "time": 0.1 }] }`;
- a clip file with `contacts` and no `markers` has `footL` and `footR` where each foot lands.

`anim3d.sync_markers` finds and writes them, and `anim3d.blend_space` makes a whole walk/run blend with its graph file
([ANIMATION_3D_BLEND.md](ANIMATION_3D_BLEND.md)).

The markers that count are the names all the marked clips of the blend have, and they must come in the same cyclic
order. A clip without markers, or one that does not fit, follows by normalized time. A state that does not loop goes by
normalized time, and ends when the cycle does.

A transition with `"sync": true` starts its target where the source was: after the same marker and as far to the next
one, else at the same part of the length. It works from and to `clip` states too.

### What the Animator shows

- `clip` and `time` are those of the clip that weighs the most, over all the points that name it, at its heaviest
  point (on a tie, the first one written). Entering a synced blend starts that clip at its beginning.
- `blendWeights` (read only) has the weight of each clip of the state that plays, `{}` outside a blend.
- Setting `clip` or calling `animator.play` leaves the blend, as it leaves any state. Setting `time` moves the heaviest
  clip there and the others with it.
- Events fire from the heaviest clip. An event with `"blend": "all"` (in `Animator.events` or in a 3D clip file) fires
  from every clip of the blend that weighs more than 0.01. A state fading out fires none.
- What fades out, a `clip` or a blend, keeps its own `loop`: a walk goes on walking under a jump that plays once.
- Root motion is the sum of what each clip travels, by weight.

### Saving a blend

`blendState` holds what `clip` and `time` cannot say: the phase, the time of each clip, and the fade in progress with the
`loop` of each side. It is a runtime field like `time`: hashed, not written to scene files, and `{}` when no blend
plays or fades. To restore an `Animator` by hand, write back `state`, `clip`, `time`, `speed`, `loop`, `values`,
`playing` and `blendState` before its first step: the blend goes on from there, and `onEnter` is not sent.

### Limits

- 2D `*.anim.json` clips have no blend spaces: a state with `blend` logs a warning and does not play.
- With a `MotionMatcher` on the same entity, the `MotionMatcher` writes the pose and the blends do not show.

## What `validate` checks

For every Animator with a graph or a state machine, its layers and every `*.animgraph.json`:

- wrong types, and unknown keys (errors in a graph file, warnings in the inline fields);
- a `from`, `to` or `state` that names no state, and a state's `clip` the Animator does not have;
- a transition with neither `when` nor `onFinish`, which never fires;
- in a `blend`: unknown keys, parameters and clips, points out of order, at the same position or (2d) all on one line,
  a blend of 2D clips, and clips that loop mixed with clips that do not (unless the state says `loop`); as a warning,
  a `MotionMatcher` on the same entity;
- as warnings, markers of the graph file after the end of their clip (with or without a `blend`);
- `when` expressions outside the grammar, and names compared that are no parameter;
- a parameter whose type differs between the file and the inline fields;
- as warnings, states no transition leads to from the start state (a script that sets `state` still reaches them) and a
  lone name that looks like a misspelled parameter.

A graph file that no Animator of a scene or prefab names is checked on its own, so it must be complete by itself.

Exports include the graph files like the other project files. `project.graph` counts a `graph` field as a use of its
file, so `rename` and `delete` there list the fields that would break (it changes no file itself). `anim.list` shows the
`graph` of each Animator it lists.
