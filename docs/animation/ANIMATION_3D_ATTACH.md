# Animation: things on bones (BoneAttachment) and sockets

Part of [Animation](../ANIMATION.md): a sword in a hand, a hat on a head, a lantern on a belt, a collider on a fist.

## A sword in the hand

Make the sword a child of the character (the entity with the `Animator`) and give it a `BoneAttachment`:

```
scene.set_parent {"id": "sword", "parent": "hero"}
scene.set_component {"id": "sword", "component": "BoneAttachment", "fields": {"bone": "hand_r"}}
```

`bone` takes a bone name of the model, a rig role with its side (`hand_r`, `spine_2`, `head`: `role[_index][_side]`,
[RIGGING.md](../RIGGING.md)) or a socket (below). `rig.info {"path": "assets/models/hero.glb"}` lists all three. Then
put the sword where it belongs in the hand with `offset`, `rotation` and `scale`, in the frame of the bone; in the editor,
drag it with the gizmo. `scale` takes the place of `Transform.scale`: copy it over if the thing was not at size 1 (the
editor's "Attach to bone..." does).

| Field | What it is |
|---|---|
| `target` | The entity whose model it hangs from. Empty (the default): the nearest ancestor with an `Animator`. |
| `bone` | Bone name, rig role or socket. Empty: nothing happens. |
| `offset` | Position from that place, in its frame. |
| `rotation` | Degrees, as `Transform.rotation`. |
| `scale` | Scale. |
| `inheritScale` | `true` (default): the scale of the model and its bones reaches the thing. `false`: it keeps its own size, at the same place. |
| `enabled` | `false`: it goes back to being an ordinary child of its parent, where its `Transform` says (to drop it where it is, see below). |

## How it behaves

- **`Transform` is left alone.** While attached, the entity's world matrix is the bone's, with `offset`, `rotation` and
  `scale`; its `Transform` is not written, not used and not saved over. Scripts that set `position` or `worldPosition` on an
  attached entity write a `Transform` that shows only after it is detached: move it with `offset` and `rotation`.
  Everything that asks where the entity is (rendering, lights, cameras, sounds, particles, raycasts, picking,
  `worldPosition`) gets the attached place, and the entity's children follow it.
- **The same step.** The place is taken after the clips, root motion, IK3D, the eyes of a `Face` and `SpringBones`, so a
  thing on a hand moved by IK is where the hand is drawn.
- **When it takes.** The places are taken at the start of every fixed step, before the physics, and again after the poses.
  What a script or an event handler attaches, lets go or spawns is in place for the physics that follows, the same at any
  frame rate.
- **A disabled character** takes what hangs from it with it, as a disabled parent does its children, also when `target`
  names it and it is not the parent: while the target (or an ancestor of it) is disabled, the attached entity is not active
  in the hierarchy (not drawn, not colliding, its scripts paused). Its own `active` is not written.
- **Chains.** A thing attached to something that is attached (a charm on a sword with its own skeleton) resolves in the same
  step. A loop (A on B, B on A) is one warning, and the one that would close it stays at its parent.
- **Problems are warnings, once.** No such bone or socket (with the closest names), no model to hang from, a `target` that
  was destroyed: the entity stays at its parent.
- **Every step, whatever `rateByDistance` says.** A character with something attached to it builds its pose every fixed
  step, so what the thing touches does not depend on where the camera is, and a run with no graphics gets the same state.
- **A model written again while the game runs** (hot reload): an `Animator` keeps the skeleton it loaded until the scene is
  loaded again, and what is attached stays on what is drawn. A socket added to the file is picked up.
- **Prefabs.** Entity ids in `target` are kept as written, not remapped per instance. For a character and its sword in one
  prefab, leave `target` empty: each sword then hangs from its own character.

## Colliders, triggers and bodies

Physics runs **before** the animation in a step, so a collider or trigger on an attached entity is where the bone was posed in
the **previous** step (1/60 s behind the picture). A `Raycast` sees the same. For a hit box on a fist that is what you want;
do not expect contact to the millimetre with a fast swing (use a sweep from the last place to the new one).

A dynamic `RigidBody3D` or `RigidBody2D` on an attached entity is driven by the bone (kinematic) while attached: it pushes
others, nothing pushes it. Detach it and it falls.

A `RigidBody3D` on an attached entity also has the bone's linear and angular velocity, taken from the last two poses. A fist
or a kicking foot pushes with the speed of the swing, and a dynamic body released from the attachment keeps that velocity
(write its `Transform` from where it hangs first, see below; only a dynamic one shows it in `RigidBody3D.velocity` and
`angularVelocity`). It counts as no movement, so the velocity is zero, on:

- the first step attached, and the first after steps with `time.scale` 0;
- the step after `entity.teleport()`, a clip change or stop with no fade, or a written `Animator.time` more than 0.1 s away
  (the shorter way round a clip that loops; a script that moves `time` by hand every step keeps the velocity);
- a change of the attachment's `bone`, `offset` or `rotation`;
- a jump: above 50 m/s or 15 turns a second and not close to the speed of the step before. A character on a fast vehicle
  or in a long fall keeps its velocity, from the second step at that speed.

A collider with no `RigidBody3D` has no velocity. A character standing on the body of a bone is carried by it, but its view
(`Transform.rotation`) is not turned by the bone's swing.

`ragdoll.create` makes all the bodies of a character this way ([ANIMATION_RAGDOLL.md](ANIMATION_RAGDOLL.md)).
For a ragdoll made by hand, give the hit boxes of one character the same `Collider3D.noCollideGroup` (for example the character's id):
they overlap at the joints and then do not push each other apart. Other bodies, raycasts and overlaps still find them.

An `IK3D` target, a `SpringBones` collider or a `Face` look target that is itself attached to a bone is read where it was in
the previous step.

## Dropping what is held

```js
sword.get("BoneAttachment").enabled = false;
sword.setParent(null, true);     // stays where it is: the same place, turn and size in the world
```

Both lines in the same callback. `setParent` with `true` (keep the world), on an entity whose attachment was just disabled
or removed, writes its `Transform` from where it hangs (also when the parent does not change: `target` attachments).
Picking it up again is `setParent(hero)` and `enabled = true`; `offset`, `rotation` and `scale` are still there.

## In the editor

Outside Play a thing hangs where the model is drawn: its rest pose, since the edit view does not play skinned clips (the
Animation panel's 3D preview is a view of its own), or the pose that stepped frames left (`game.step`).

- **Hierarchy**, right-click an entity, **Attach to bone...**: pick the character and the bone, role or socket. It makes
  the entity a child of the character and adds the component, as one undo step.
- **Gizmo**: Move and Rotate on an attached entity write `offset` and `rotation`, Scale writes `scale`; `Transform` stays
  as it is. One undo step per drag.
- **Inspector**: `bone` is a list, with a filter, of the sockets, bones and rig roles of the target. The `Transform`
  section of an attached entity says it is not used.

## Sockets

A socket is a named place on a model: a `bone` and an `offset`, `rotation`, `scale` from it ("grip" a little past the wrist,
turned the way a handle goes). Things name it instead of a bone, so every weapon sits right in every character that has a
`grip`, and one edit moves them all.

```
rig.add_socket {"path": "assets/models/hero.rig.json", "name": "grip", "bone": "hand_r", "offset": [0, -0.05, 0]}
rig.add_socket {"path": "assets/models/knight.glb", "name": "back", "bone": "spine_2", "offset": [0, 0, -0.2]}
rig.remove_socket {"path": "assets/models/hero.rig.json", "name": "grip"}
```

- **A rig document** (`*.rig.json`): the socket goes into its `sockets` list (at most 64) and the rig is baked again: the
  `.glb` has it as a node under the bone, with no joint and the extras `{"socket": true}`.
- **A model from elsewhere** (`.glb`, `.gltf`): the socket goes into the file's import settings in `assets.json`
  (`"import": {"sockets": [...]}`); the file is not written. These win over a node of the same name (the name of a joint is refused).
- **Nodes of the file** work too: any node of a glTF can be named in `bone`, so sockets made in a modelling tool (empty
  nodes under a bone) need nothing else.

## From scripts

`entity.animator.boneTransform("hand_r")` gives `{position, rotation, scale}` of a bone, role or socket in the world, for a
muzzle flash or a footprint where no entity is wanted. On a character with `IK3D`, the first call answers with the pose
before IK, and so does the first step of a new attachment; from the next step on both see the solved pose.

## Related

`SpriteSkin` characters and `Bone2D` rigs need no attachment: make the thing a child of the `Bone2D` entity. A small player
without 3D meshes (`Feature::Mesh3D` left out) does not carry `BoneAttachment`.
