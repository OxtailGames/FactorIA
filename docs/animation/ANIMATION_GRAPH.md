# Animation graphs: the state machine, `when` and `*.animgraph.json`

The `Animator`'s state machine ([ANIMATION.md](../ANIMATION.md), "State machine") is one and the same for skinned glTF
models, for 2D `*.anim.json` clips and for the layers of 2D clips. This page has the grammar of `when` and the graph file
that several entities share.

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

## What `validate` checks

For every Animator with a graph or a state machine, its layers and every `*.animgraph.json`:

- wrong types, and unknown keys (errors in a graph file, warnings in the inline fields);
- a `from`, `to` or `state` that names no state, and a state's `clip` the Animator does not have;
- a transition with neither `when` nor `onFinish`, which never fires;
- `when` expressions outside the grammar, and names compared that are no parameter;
- a parameter whose type differs between the file and the inline fields;
- as warnings, states no transition leads to from the start state (a script that sets `state` still reaches them) and a
  lone name that looks like a misspelled parameter.

A graph file that no Animator of a scene or prefab names is checked on its own, so it must be complete by itself.

Exports include the graph files like the other project files. `project.graph` counts a `graph` field as a use of its
file, so `rename` and `delete` there list the fields that would break (it changes no file itself). `anim.list` shows the
`graph` of each Animator it lists.
