# Soft bodies in 2D (`SoftBody2D`)

A `SoftBody2D` is a closed outline of points that behaves as jelly, slime, a balloon or a tyre: it falls, squashes,
pushes rigid bodies and is pushed by them, rests on colliders and tilemaps, and collides with other soft bodies. It works
as scenery, as an enemy or as the body of a player. It runs inside the fixed step of the 2D physics, so pause, time
scale, replays and `game.state_hash` treat it like a rigid body.

This page is about the physics: the component draws nothing by itself.

```json
{"id": "blob", "components": {
    "Transform": {"position": [0, 120, 0]},
    "SoftBody2D": {"preset": "slime", "shape": "circle", "radius": 40}
}}
```

The entity must not have a `RigidBody2D`, a `Collider2D` or a `Joint2D`: the soft body is its own body and collider.
`project.validate` reports each of the three with the component to remove.

## Shape

| `shape` | Fields | Outline |
|---|---|---|
| `circle` (default) | `radius`, `pointCount` | A regular ring of points. |
| `box` | `size`, `pointCount` | A rectangle with points spread along its sides. |
| `capsule` | `size`, `pointCount` | A vertical capsule. |
| `polygon` | `points` `[x0, y0, x1, y1, ...]` | 3 to 64 points in order around the outline, in local space. |

- `pointCount` is 8 to 64 (default 24). More points bend more finely and cost more.
- A polygon is centred on the mean of its points. Put points along long sides: a side between two points stays straight.
- An outline without area is an error; one that crosses itself is a warning.
- `Transform.scale` scales the outline. Changing the scale or a shape field while the game runs builds the outline again
  where the body is (the wobble is lost, the dents stay if the number of points is the same).

## Material

`preset` picks a material. A material field written with 0 or more wins over the preset's value; below 0 (the default)
means "the preset's".

| Field | jelly | slime | balloon | tyre | What it does |
|---|---|---|---|---|---|
| `stiffness` | 0.5 | 0.25 | 0.35 | 0.9 | The sides keep their length (0..1). |
| `shapeStiffness` | 0.35 | 0.12 | 0.05 | 0.75 | The body pulls back to its shape (0..1). |
| `pressure` | 0.5 | 0.6 | 0.9 | 0.8 | The body keeps its area (0..1). |
| `inflation` | 1 | 1 | 1.1 | 1 | The area it keeps, as a multiple of the outline's (0.25..3). |
| `damping` | 3 | 9 | 1 | 5 | How fast the wobble dies out, per second (0..30). |
| `plasticity` | 0 | 0.35 | 0 | 0 | How much of a deep deformation stays as a dent (0..1). |
| `friction` | 0.5 | 0.9 | 0.3 | 1.1 | Surface friction (0..10). |
| `bounciness` | 0.2 | 0 | 0.6 | 0.35 | Bounce of a hit (0..1). |

Other fields: `density` (mass = density x outline area, as `Collider2D.density`), `gravityScale`, `linearDamping` (air
resistance), `fixedRotation` (the body deforms but does not roll: a player character), `allowSleep`, `layer` and `mask`
(as `Collider2D`), `velocity` of the centre, `enabled`.

**Dents.** With `plasticity` above 0, a deformation deeper than a tolerance stays. `dentLimit` (share of the body's mean
radius, default 0.35) bounds how far a point moves from the authored outline. The dents are in the field `dents`
`[dx0, dy0, ...]`, which scenes and saves keep; write `[]` to repair the body. With `plasticity` 0 the shape always
comes back. Dents move points around the body's centre, never the body: what they add up to is taken out (one point
pushed in moves every other point a little the other way).

**Mirroring.** A negative scale (its own or a parent's) mirrors the outline and its dents. Turning it over while the
game runs keeps the body's velocity and drops the wobble of that moment.

## What it collides with

- Every `Collider2D` shape on static, kinematic and dynamic bodies, and tilemaps (the body slides over tile seams).
- One-way platforms: the body lands on one it was wholly above, and passes through from below.
- Sensors (`isTrigger`): events only, no push.
- Other soft bodies.
- `layer` and `mask` filter in both directions, as between colliders.

A dynamic rigid body and a soft body, or two soft bodies, trade momentum: what one gains the other loses, according to
their masses. A soft body is light (a circle of radius 32 with `density` 1 weighs about 0.3 kg), so give it more
`density` when it has to carry or stop heavy things: a much heavier body squashes it.

The world comes first:

- A rigid body that rests against a floor or a wall (static or kinematic, or through other rigid bodies that do) does not
  give further that way. The soft body treats it as part of the wall, and the speed a hit gives it into the wall is lost
  there.
- Of two soft bodies, a light one with the ground or a wall behind it gives way as if it weighed at least a quarter of
  the other, so a much heavier one does not pass through it. The ground takes the difference.
- A soft body never pushes a rigid body into static or kinematic geometry. It moves it out of its own outline by at
  most a few units a step (4 at 100 units per metre), and a rigid body with a joint only through its velocity.
  The `velocity` read on such a body while it carries a soft one includes that push, which its joints cancel in the
  next step: a bridge plank under a resting jelly shows a speed and stays where it is.

A kinematic body goes where its script puts it, and the soft body gets out of its way.

## From scripts

- The `Transform` follows the body: position = the centre of the points, rotation = how far the outline has turned
  (unless `fixedRotation`). Setting the position or rotation teleports the body with its current deformation.
- `applyImpulse`, `applyForce`, `setVelocity` and writing `velocity` move the whole body and keep the wobble. A force at
  a point acts at the centre; a torque does nothing, as on other 2D bodies. `feel` knockback works too. A velocity
  above 20000 units per second, or a force that accelerates the body by more than a million units per second squared,
  is cut to that limit (one warning).
- `isGrounded()` works on the soft body, and on a rigid body that rests on one.
- `raycast`, `raycastAll`, shape casts and overlaps find soft bodies by their outline (a cast that starts inside one
  skips it, as with a collider).
- `onCollisionEnter` / `onCollisionExit` and `onTriggerEnter` / `onTriggerExit` fire on both sides, with point, normal
  and impulse on enter. There is no event for a contact that stays; a contact ends after 3 steps without a touch.

```js
import { Behaviour, input, physics, vec2 } from "factoria";

export default class Blob extends Behaviour {
    onUpdate() {
        if (input.pressed("jump") && this.entity.isGrounded()) physics.applyImpulse(this.entity, vec2(0, 300));
    }
}
```

## Sleeping

A body that barely moves for half a second, and touches no moving dynamic body, falls asleep and costs almost nothing.
A still rigid body on or under it goes to sleep with it when that body has no joint and touches no other dynamic body (a
single crate on a jelly sleeps, a stack of crates keeps it awake). It wakes when something moves into it or an awake
dynamic body presses on it however slowly, when a force, an impulse, a velocity or a teleport reaches it, when what is
around it changes (its support goes away, a soft one too), when it is switched on again, or when gravity or its material
change. Sensors report it asleep or awake. `allowSleep: false` keeps it awake.

## Limits and cost

- At most 64 points an outline. A fast body does not pass through a thin wall: each step is solved in substeps of at
  most 1/480 s.
- A body that turns inside out, is flattened to nothing or stays tangled is put back into its shape where it is, on the
  same side of the floors and walls.
- A kinematic body that closes on a floor or a wall crushes what is between them, and can push it through.
- In heavy piles of bodies with very different masses, light ones can shiver, and a hit can now and then add a little
  speed.
- The cost grows with the number of awake bodies and their points, and with how many shapes are around each. Scenes
  without soft bodies pay nothing.
- Joints to a soft body are not supported: move the other end from a script to the body's position.
