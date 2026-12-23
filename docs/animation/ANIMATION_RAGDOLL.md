# Animation: ragdolls (`ragdoll.create`)

Part of [Animation](../ANIMATION.md): the bodies and joints of a character, to hit it and to let it fall.

`ragdoll.create` gives a character with a skeleton its ragdoll: one body per bone that matters, joined with the limits of
a body, as ordinary entities you can see and edit.

```
ragdoll.create {"entity": "hero"}
ragdoll.create {"entity": "hero", "mass": 75, "bones": {"hand": "skip", "head": "box"}}
ragdoll.create {"entity": "hero", "dryRun": true}
```

`entity` needs a skinned glTF model (its `Animator` model or `MeshRenderer` mesh). A `rig.create` character
([RIGGING.md](../RIGGING.md)) is read by the roles of its bones. Any other skeleton is read by its bone names
(`mixamorig:LeftForeArm`, `Bip01 R Calf`, `spine_02`).

## What it makes

A child of the character per body, named `ragdoll_<bone>`, with:

| Component | What the command writes |
|---|---|
| `Transform` | The place of the bone in the rest pose. |
| `RigidBody3D` | Dynamic, its share of the mass, `chainDrag` 0. |
| `Collider3D` | A capsule or a box fitted to the vertices the bone moves most. `noCollideGroup` is `ragdoll:<character id>`, so the bodies of one character do not collide with each other. |
| `Joint3D` | To the body above it (every body but the first, usually the pelvis). Knees and elbows are hinges; the rest are ball joints with swing and twist limits. |
| `BoneAttachment` | Holds the body on its bone ([ANIMATION_3D_ATTACH.md](ANIMATION_3D_ATTACH.md)). |

While attached, the bodies follow the animation as kinematic hit boxes: they push things, and raycasts and overlaps find
them. A body whose `BoneAttachment` is switched off is simulated, and keeps the velocity of its bone. A detached entity
goes where its `Transform` says (the rest pose), so to let a character drop from where it is, do both in one callback:

```js
for (const body of this.entity.children) {
    if (!body.name.startsWith("ragdoll_")) continue;
    body.get("BoneAttachment").enabled = false;
    body.setParent(this.entity, true);   // writes its Transform from where it hangs
}
```

The command makes the bodies only. It adds no behaviour that switches between animation and physics, and the animated
mesh does not follow bodies that have been let go.

## Shapes and size

- Hands and feet are boxes. The pelvis and the spine are boxes when they are clearly wider than they are deep, or wider
  than they are long. Everything else is a capsule.
- Small bones (collar bones, toes, fingers, face, twist and helper bones) get no body: their vertices and their mass go
  to the body above them. `merged` in the result lists them.
- Bodies that no joint holds together are trimmed until they do not overlap in the rest pose. When that is not enough,
  `warnings` names the pair.
- Without `mass`, the character weighs the volume of its shapes, in world size, as flesh (985 kg/m3), at least 0.1 kg.
  The mass is shared by role, as in a person (the trunk about half).
- Shapes follow `Transform.scale`. A model made in centimetres and scaled by 0.01 is a character of normal size. A
  character whose bodies are under 4 mm thick in the world gets a warning: the physics solver lets bodies sink 1 mm, so it
  cannot hold the limits of one that small.

## Joint limits

Angles are in degrees. A hinge goes from straight (or from the bend the model was made with) towards one side only.

| Role | Joint |
|---|---|
| pelvis (`root`), `spine` | ball, swing 20 (spine 20 by 15), twist 15 |
| `neck` | ball, swing 35 by 30, twist 35 |
| `head` | ball, swing 35 by 30, twist 45 |
| `arm_upper` | ball, swing 80, twist 60 |
| `arm_lower` | hinge, up to 145, hand forward |
| `hand` | ball, swing 60 by 30, twist 20; quadruped and bird: hinge, up to 90, back |
| `thigh` | ball, swing 70 by 35, twist 30 |
| `shin` | hinge, up to 140, foot back |
| `foot` | ball, swing 30 by 15, twist 10; quadruped and bird: hinge, up to 100, forward |
| `tail`, `chain` | ball, swing 30, twist 10 (chain 15) |
| any other | ball, swing 30, twist 20 |

A limb the model draws visibly bent (over 15 degrees) keeps the plane and the direction of that bend, so a reverse knee
stays a reverse knee.

The limits the command writes describe the rest pose. The engine measures a joint from the pose its bodies have when it
is first simulated (`Joint3D.reference`), so a ragdoll first let go in a strongly bent pose measures its limits from that
pose.

## Choosing bones

`bones` maps a role (`hand`, `spine`) or a bone name to `"skip"` (no body), `"box"` or `"capsule"`. A role applies to
every bone of that role, and a bone's own name wins over its role. A box or a capsule can be given to any bone of the
skin, a small one included.

When a skeleton without rig roles has names that say nothing (fewer than three bodies can be told), the command changes
nothing and the error lists the bones it could not place (`data.unplaced`). Name the bones that get a body:

```
ragdoll.create {"entity": "hero", "bones": {"Node_1": "capsule", "Node_2": "capsule", "Node_3": "capsule"}}
```

## Running it again, and taking it back

A second run is refused unless it has `"replace": true`, which swaps the bodies an earlier run made and leaves every
other child (a sword on a bone) alone. The result has `undo`: the calls, in order, that remove what was made and bring back
what was replaced. In the editor it is one Undo step like any command.

A body belongs to the ragdoll while it is a direct child with `BoneAttachment`, `RigidBody3D` and a `noCollideGroup`
starting with `ragdoll:`. Copies of a character (duplicates, instances of one prefab) keep the group of the original, so
their bodies do not collide with each other either.

A `CharacterController3D` on the character collides with these bodies. Put them on a `Collider3D.layer` that its mask
leaves out (the result warns about it).

## The result

`{entity, model, dryRun, bodies: [{name, bone, role, side, shape, mass, radius and height or size, id}], joints: [{name,
connected, type, axis, connectedAnchor, limits}], totalMass, merged: {bone: [bones]}, warnings, replaced: [ids],
undo: [{command, args}]}`. With `dryRun` nothing changes, there are no ids and no `undo`.
