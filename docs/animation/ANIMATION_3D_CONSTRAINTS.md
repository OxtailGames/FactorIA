# Animation: bone constraints

Part of [Animation](../ANIMATION.md): `BoneConstraints`, bones of a skinned model that follow other bones (twist bones, eyes,
helpers). The clips, IK and spring bones are in [ANIMATION_3D.md](ANIMATION_3D.md).

## BoneConstraints

A forearm usually has a twist bone that takes part of the hand's turn, so the sleeve does not collapse; a helper bone keeps a
shoulder pad or a skirt where the leg is; one eye copies the other. No clip keys these bones. The `BoneConstraints` component
goes on the entity that has the `Animator` of the skinned model (one per model), and each entry turns one `bone` after one
`source`:

```json
"BoneConstraints": { "constraints": [
  { "type": "roll", "bone": "forearmTwist_l", "source": "hand_l", "axis": "x", "weight": 0.5 },
  { "type": "aim", "bone": "skirt_l", "source": "shin_l", "axis": "-y" },
  { "type": "rotation", "bone": "eye_r", "source": "eye_l" } ] }
```

The bone names above are an example. `bone` and `source` are node names of the model or its rig names (`hand_l`); `rig.info`
of a `.glb` lists them.

| Type | Keys | What `bone` does |
|---|---|---|
| `roll` | `source`, `axis`, `sourceFrame`? | Takes the part of the source's turn since rest that is a twist about `axis`, and nothing of its bend. |
| `aim` | `source`, `axis` | Turns the shortest way from where the animation leaves it, so that `axis` points at where the source is. A source that sits on the bone leaves it as it is. |
| `rotation` | `source`, `sourceFrame`? | Copies the source's turn since rest. |

- `axis` is a direction of the constrained bone at rest: `"x"`, `"+y"`, `"-z"`... or `[x, y, z]`. For `roll` its sign changes
  nothing.
- `weight` (0 to 1, default 1) blends from the bone's own rotation (0), as the clip or IK left it, to the constrained one (1).
- `sourceFrame` is a quaternion `[x, y, z, w]` that says how the source's turn reads for the constrained bone when the two
  did not rest alike. A constraint written by hand for a rig whose bones rest with no turns leaves it out; the VRM import
  writes it where the file needs it.
- Only the rotation of `bone` changes: its position and scale stay the clip's. A constrained bone's own clip keys are what
  `weight` below 1 blends from.

**The step.** Constraints are solved after `update_ik3d` and the eyes of `Face`, and before `SpringBones`: a twist follows an
arm that IK has solved, and hair hangs from a helper bone where the constraint put it. `BoneAttachment` follows the constrained
bone. They are recomputed from the step's pose and keep nothing from one step to the next, so snapshots and replays need
nothing of them, and a model whose pose was not rebuilt (nothing moved, or `Animator.rateByDistance` skipped the step) costs
a look at its components.

**Order among them.** A constraint that reads what another writes is solved after it, whatever the order of the array: `roll`
and `rotation` read the source's own rotation, `aim` reads where the source and the bone are, which every bone above them
moves. Two constraints that need each other are a circle: the later one in the array is skipped. A bone has one constraint,
a bone cannot follow itself, and an `aim` cannot point at a bone below the one it turns.

**Problems.** An entry that cannot be used (a bone the model lacks, a wrong key, one of the cases above) is skipped, logged
once with its fix, and marked in `status`: one object per entry `{type, bone, source, used, problem?}`. `factoria validate`
reports all of them with their JSON pointers. A component holds up to 512 constraints.

**Turning them off.** `enabled: false` or a deactivated entity gives the model the pose without them at once. Removing the
component does not: the model keeps the last constrained pose until its `Animator` writes the pose again (a clip that plays
does it every step), so set `enabled` to false before removing it from a still model.

**Where they do not run.** They run in the game step (Play and headless runs). The animation panel of the editor and
`anim3d.preview` show a clip without them, and the agents of a `Crowd` play their clips without them.

**VRM.** `assets.import` turns the node constraints of a VRM into this component in the character's prefab
([ASSETS_CHARACTERS.md](../assets/ASSETS_CHARACTERS.md), "Node constraints").

**Cost.** A constraint is a few multiplications (`aim` also walks up the skeleton twice or three times), plus one rebuild of
the model's frames and palettes per step in which its pose changed, like an `IK3D`.
