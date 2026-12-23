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
(`mixamorig:LeftForeArm`, `Bip01 R Calf`, `spine_02`). A sided `Hip` is the thigh, unless another thigh bone hangs below it. A sided `Shoulder` is the upper
arm, or the collar bone when another bone of that side is the upper arm with a lower arm below it.

Each bone that gets a body needs a name its `BoneAttachment` finds it by. A bone with no name, or whose name a socket or
an earlier node of the model also has, is refused. So is a mirrored character (a negative scale, its own or a parent's):
physics bodies cannot be mirrored.

## What it makes

A child of the character per body, named `ragdoll_<bone>`, with:

| Component | What the command writes |
|---|---|
| `Transform` | The place of the bone in the rest pose. |
| `RigidBody3D` | Dynamic, its share of the mass, `chainDrag` 0. |
| `Collider3D` | A capsule or a box fitted to the vertices the bone moves most. `noCollideGroup` is `ragdoll:<character id>`, so the bodies of one character do not collide with each other. |
| `Joint3D` | To the body above it (every body but the first, usually the pelvis), as `connected` and `referenceBody`. Knees and elbows are hinges; the rest are ball joints with swing and twist limits. `reference` holds the pose they are measured from. |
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
- Chain bones (role `chain`: hair, a cape, a skirt) get no body either and go with the bone they hang from. `skipped` in
  the result lists them; `"bones": {"chain": "capsule"}` gives them bodies, each with a small share of the mass. A model
  that is nothing but a chain (a rope) gets a body per bone.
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

The command writes `Joint3D.reference` from the rest pose, so the limits mean the same whatever clip the character is in
when it is spawned or let go. The shoulders and thighs of a person are the exception: the middle of their range is not
the rest pose but a neutral one (the arm down, out and ahead; the thigh 30 degrees ahead), the same for a model drawn
with its arms out as for one drawn with them down.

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
other child (a sword on a bone) alone. What you hung from an old body (a weapon, an effect) is kept where it is in the
world: it moves to the new body of the same bone, or to the character when that bone has none. `kept` in the result
lists it. The result has `undo`: the calls, in order, that remove what was made and bring back what was replaced. In the
editor it is one Undo step like any command.

A body belongs to the ragdoll while it is a direct child with `BoneAttachment`, `RigidBody3D` and a `noCollideGroup`
starting with `ragdoll:`. Copies of a character (duplicates, instances of one prefab) keep the group of the original, so
their bodies do not collide with each other either.

A `CharacterController3D` on the character collides with these bodies. Put them on a `Collider3D.layer` that its mask
leaves out (the result warns about it).

## The result

`{entity, model, dryRun, bodies, joints, totalMass, merged: {bone: [bones]}, warnings, replaced: [ids]}`, with:

| Key | What it holds |
|---|---|
| `bodies` | One per body: `name`, `bone`, `role`, `side`, `shape`, `mass`, `radius` and `height` or `size`, and `id`. |
| `joints` | One per joint: `name`, `connected`, `type`, `connectedAnchor`, `axis`; a hinge `useLimits`, `lowerLimit`, `upperLimit`; a ball `swingAxis`, `swingLimit`, `swingLimit2`, `twistLowerLimit`, `twistUpperLimit`. |
| `skipped` | Chain bones left without a body. Only when there are some. |
| `kept` | `[{id, parent}]`: what hung from a replaced body and where it is now. Only when something did. |
| `undo` | `[{command, args}]`, see above. |

With `dryRun` nothing changes, there are no ids and no `undo`.
