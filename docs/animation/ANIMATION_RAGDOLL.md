# Animation: ragdolls (`Ragdoll`)

Part of [Animation](../ANIMATION.md): a character that physics can take over. It is hit, falls, lies where it falls and
gets up again; a part of it can give while the rest goes on walking, its joints can hold the animation like muscles, and
it can be grabbed and dragged.

`ragdoll.create` gives a character with a skeleton its ragdoll: one body per bone that matters, joined with the limits of
a body, as ordinary entities you can see and edit.

```
ragdoll.create {"entity": "hero"}
ragdoll.activate {"entity": "hero", "impulse": [0, 60, -150], "bone": "spine_2"}
ragdoll.recover {"entity": "hero"}
ragdoll.hit {"entity": "hero", "bone": "head", "impulse": [0, 0, -20]}
ragdoll.grab {"entity": "hero", "bone": "hand_r", "to": [0, 1.5, 0]}
ragdoll.release {"entity": "hero"}
```

```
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

The `Ragdoll` component on the character (one it already has keeps its settings; `resumeState` starts as the
`Animator.state` it had), and a child of the character per body, named `ragdoll_<bone>`, with:

| Component | What the command writes |
|---|---|
| `Transform` | The place of the bone in the rest pose. |
| `RigidBody3D` | Dynamic, its share of the mass, `chainDrag` 0. |
| `Collider3D` | A capsule or a box fitted to the vertices the bone moves most. `noCollideGroup` is `ragdoll:<character id>`, so the bodies of one character do not collide with each other. |
| `Joint3D` | To the body above it (every body but the first, usually the pelvis), as `connected` and `referenceBody`. Knees and elbows are hinges; the rest are ball joints with swing and twist limits. `reference` holds the pose they are measured from. |
| `BoneAttachment` | Holds the body on its bone ([ANIMATION_3D_ATTACH.md](ANIMATION_3D_ATTACH.md)). |

While attached, the bodies follow the animation as kinematic hit boxes: they push things, and raycasts and overlaps find
them. The `Ragdoll` component is what lets them go and brings them back.

## Going limp

```js
ragdoll.activate(this.entity);
ragdoll.activate("guard", { impulse: [0, 60, -150], bone: "head" });
```

Call `ragdoll.activate` (a command and a script function) or write `Ragdoll.state = "ragdoll"`. In the next fixed step
each body leaves its bone with the pose and the velocity it has, so the picture does not jump. `impulse` (N*s, world
axes) is shared by the bodies as one change of speed; with `bone` only the body on that bone takes it (on the nearest
bone above it that has a body, when it has none).

While the state is `ragdoll`:

- Every bone with a body is where its body is. The others (fingers, twist bones) keep the pose of the animation.
- The character's entity follows the pelvis (`Ragdoll.rootBone`, by default the bone of the topmost body) without
  turning, so that cameras, sounds, culling bounds and scripts find it. It is kept the same height under the pelvis as
  when it went limp, never below the ground there. With a `CharacterController3D` on the character or above it, that
  entity is the one that moves.
- Moving or turning the character (a script, a moving parent) does not move its bodies, and the entity goes back to the
  pelvis. To move a limp character, move its bodies.
- Stopped: animated root motion and IK3D (until it has got up), and the capsule of the `CharacterController3D` or the
  `Collider3D` of the character's own entity (triggers stay). A script that goes on calling `moveCharacter` gets an answer
  with no movement (`moved` is zero, `isGrounded` is false).
- Going on: the `Animator` (state machine and clip events), scripts, face, spring bones and what hangs from the bones.

A ragdoll's bodies never collide with other colliders of the same character (what it holds in its hand, its capsule).
With `Ragdoll.selfCollision` they collide with each other too, except those a joint ties. Bodies of different characters
always collide, copies of one prefab included.

## Getting up

```js
world.on("ragdoll.state", (d, character) => {});   // {id, state, previous, clip?, blocked?}
ragdoll.recover(this.entity);
```

Call `ragdoll.recover` (or write `Ragdoll.state = "gettingUp"`), or set `autoGetUp` to get up once the pelvis has been
slower than `settleSpeed` for `settleTime` (`Ragdoll.settled` reads true then). In the next fixed step the engine
compares how the body lies with the first pose of each clip of `getUpClips` (empty: `get_up_front` and `get_up_back`,
those the `Animator` has; `anim3d.generate` makes them, [ANIMATION_3D.md](ANIMATION_3D.md)), by the places of the bones
that have a body, heavier ones counting more. It places and turns the character as it lies, and blends over `blendTime`
from the lying pose into the nearest clip, plays it, and blends over `blendTime` into the animation again, writing
`resumeState` to `Animator.state` as that last blend starts. With no get-up clip it blends straight into the animation.

It needs ground under the pelvis and room to stand above it. Without them it stays limp (`state` reads `ragdoll`), tries
again every `settleTime`, and the event `ragdoll.state` says why (`blocked: "air"` or `"room"`).

A joint that breaks (`Joint3D.breakForce` or `breakTorque`; the command sets neither) stays
`broken`, which is saved: getting up puts the bodies back on their bones, and the next fall comes apart there again. To
mend it, set `Joint3D.broken` to false while the character is animated.

The blend goes between bone rotations, so a limb far from where the clip starts can pass through the floor for a moment.
Play get-up clips with `Animator.rootMotion` off. `Ragdoll.state = "animated"` snaps back at once, with no blend.

## Muscles

`Ragdoll.power` (0 to 1; 0, the default, is limp) makes the joints of the physical bodies pull towards the pose the
animation has at that step: the whole character while it is limp, else the bones of `physicalFrom` and what a hit or a
grab let go. A powered character that is knocked down keeps its shape as it falls, or writhes when its clip does.

```js
const r = this.entity.get("Ragdoll");
r.power = 0.7;
r.strengths = { spine_2: 1, arm_upper_l: 0.2 };   // the left arm hangs, the rest of the trunk holds
```

- `strengths` multiplies `power` for a bone and everything below it (the nearest one wins; 0 to 4). Names are bone names
  or rig roles; an unknown one is warned about once.
- The torque of each joint follows the mass it carries, the length of that limb and the gravity of the scene, so one
  number works for a child and for a giant.
- While they pull, the engine writes `Joint3D.targetRotation`, `motorHertz`, `motorDampingRatio` and `maxMotorTorque`,
  and gives back what was there when the muscles let go. Hinges (knees, elbows) pull about their axis; the limits of a
  joint win over its muscle.
- A limb that hangs from a held bone also has its weight carried (`RigidBody3D.gravityScale`, down to 0 at full
  strength), so it does not droop. A character that is falling keeps its weight.
- Muscles turn joints: they do not hold the character up. `balance` (0 to 1) pulls a physical pelvis towards the place
  the animation has for it, weight included, and every physical body with it. At 0 it falls.
- At rest a powered body sleeps as any other, and wakes when its clip moves it.
- Past a broken joint (`Joint3D.broken`) nothing holds a part up: the joint that broke has no muscle, no weight beyond it
  is carried and the balance leaves it out, so it falls at any `power`. Its other joints still pull towards the clip.

## Partial ragdolls

`physicalFrom` lists bones: while the character is animated, their bodies and those below are physical and the others stay
on their bones, so the legs of a character with `["spine_1"]` walk exactly as before. `["arm_upper_l", "arm_upper_r"]`
is a pair of loose arms, `["root"]` (the pelvis) all of it. The free part hangs from the held one and goes with the
character; a move of a meter or more in one step takes it along instead of dragging it. Only the distance the
character's origin moves counts: a turn on the spot, however sharp, drags the free part round. The picture is the bodies
for the physical bones and the animation for the rest. Emptying the list blends back over `blendTime`.

Root motion, IK3D, the capsule of a `CharacterController3D` and `moveCharacter` go on working, and the bodies of a
character do not collide with it.

## Hits

```js
const hit = physics3d.raycast(origin, direction, 100);
if (hit) ragdoll.hit(hit.entity, { point: hit.point, impulse: direction.mul(30) });
ragdoll.hit(this.entity, { bone: "head", impulse: [0, 0, -20], duration: 1.0 });
```

The struck bone and everything below it goes physical in the next fixed step, takes `impulse` (N*s, world axes) as one
change of speed, spinning too when `point` is given, and keeps `strength` (0.1) of its muscles. Over `duration` (0.6 s)
the muscles come back along a smooth curve, then the bones blend into the animation for a quarter of a second and the
bodies are held again. A hit does this at `power` 0 too: it recovers with its full `strengths`. `entity` may be the
character or one of its bodies (what a raycast finds); the bone is that body's unless `bone` says otherwise, and with
only a `point` it is the body nearest to it. Hits overlap, the weakest muscle winning; a character keeps the last 32.
A hit on the pelvis (or on anything above it, which is the whole character) staggers it: the balance gives and comes
back with the muscles, and pulls during that time even at `balance` 0. A hit elsewhere leaves the balance as it is.

A hit of at least `Ragdoll.fallImpulse` (0: never) knocks the whole character down instead, with that impulse shared by
all the bodies. While it gets up, lighter hits are ignored (the result says `ignored`).

## Grabbing

```js
ragdoll.grab(body, { to: hookPosition });                       // hold
ragdoll.grab(body, { to: handPosition });                       // again: the hold moves, so this drags
ragdoll.grab(this.entity, { bone: "hand_r", to: crate, breakForce: 900 });
ragdoll.release(body);
```

A ball joint from the bone to a world point or to another entity. The held bone and everything below goes physical; held
by the pelvis (or while getting up) the character goes limp. `strength` (0) is what is left of the held part's muscles.

- A dynamic body with a collider and no `Joint3D` of its own (a crate, a hook) is tied both ways: the joint is put on it,
  and pulls the bone towards its position.
- Anything else (a point, a hand bone, a kinematic marker, a body that already has a joint) is followed by a small
  kinematic entity `grab <bone>`, a child of the character: the held character feels it, it does not feel the character.
  It moves at 10 m/s at most.
- `breakForce` (newtons; 0: never) lets go over it, as does losing what it holds on to. A joint does not break in its
  first 0.2 s.
- Every end of a hold sends `ragdoll.released` `{id, bone, broken}`: `release`, `recover`, `breakForce`, the loss of
  what it holds, the character going back to the animation or getting up, and the character going away. A new grab of
  the same part moves the hold and sends nothing.
- A limp character does not get up while it is held, and a get-up that is waiting for room does not try again.
  `ragdoll.recover` lets go of every hold as soon as it is asked, also when there then turns out to be no room.
- A character that is destroyed, made inactive or loses its `Ragdoll` lets go first: every hold ends, the joints and
  the weight the muscles changed are given back and the free parts of a partial ragdoll are held again.
- A duplicate or a prefab instance of a character takes none of the original's holds and leaves their joints alone, as
  it does with a joint of the game's own on an entity that happens to have the name of the original's. It sends no
  `ragdoll.released` for them. Its own joints go back to the values the original's had before its muscles.
- A hold whose joint is not there when the character is loaded is forgotten without an event. Undoing a `scene.destroy`
  in the editor brings the holds back with their joints.

What is in flight (hits, holds, the joints' own values) is in `Ragdoll.reactions`, saved with the scene and hashed. It is
the engine's to write: an entry it cannot read is dropped.

## Many ragdolls

A ragdoll whose bodies all stay where they are for `settleTime` (at least 30 steps) goes to sleep, also when a light
limb still trembles (not in a world without gravity). Asleep it costs next to nothing, and wakes as any sleeping body
does: something hits it, it gets an impulse, or what it lies on changes.

The scene setting `ragdollBudget` (16; 0 = no limit) is how many may keep simulating. Beyond it the ones that went limp
first and are at rest (slow pelvis, no body faster than 0.5 m/s) are put to sleep at once. A falling one is never
frozen, and neither the camera nor the clock takes part. Only limp ragdolls count: an animated character with
`physicalFrom`, or one being hit or held, is never frozen and takes none of the budget.

What to expect (Apple M5, Release, ragdolls of 18 bodies on a flat floor, time per physics step of the whole engine
without graphics): 20 simulating ones cost 5 to 6 ms on one thread and 3 to 4 ms with the job threads (each ragdoll is
solved apart from the others), 50 about 14 to 16 ms and 7 to 10 ms. Asleep, 20 cost about 0.5 ms, and 20 animated ones
(bodies that only follow the animation) about 1.2 ms. `fa_bench --filter ragdoll` measures the simulating cases.

The state, the velocities and the step a get-up is at are saved with the scene and hashed. `Ragdoll` belongs to the 3D
physics feature: a player built without it says so when it loads one.

## By hand, without the component

A body whose `BoneAttachment` is switched off is simulated, and keeps the velocity of its bone. A detached entity goes
where its `Transform` says (the rest pose), so to let one drop from where it is, do both in one callback:

```js
body.get("BoneAttachment").enabled = false;
body.setParent(this.entity, true);   // writes its Transform from where it hangs
```

The animated mesh does not follow bodies let go this way.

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

A body belongs to the ragdoll while it is a direct child with `BoneAttachment`, `RigidBody3D` and a `Collider3D` whose
`noCollideGroup` starts with `ragdoll:`, so bodies made by hand need such a group. Copies of a character (duplicates,
instances of one prefab) each have their own bodies and joints. The command is refused with `replace` while the character
is limp or getting up.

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
