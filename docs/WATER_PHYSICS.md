# Floating on water

A body floats when its entity has a `RigidBody3D` (dynamic), a `Buoyancy` and, where the water is, a `Water`
(docs/OUTDOORS.md, "Water"). The engine floats it by itself: once per fixed step, right before the physics step, it reads
the water under the body and applies forces. Nothing to script. The code is `fa/runtime/buoyancy.h`.

## What it does each step

1. **Float points.** `Buoyancy.points` (local offsets, at most 64; they turn and scale with the entity) or, when it is
   empty, points taken from the `Collider3D`:
   - box and capsule: the four bottom corners of its bounding box (a box 2 x 1 x 2 gets four points at its bottom face);
   - convex and mesh: the four bottom corners of the model's bounding box (read once from the model file; a model that
     cannot be read gives no points, so give `points` and `volume`);
   - sphere: its bottom pole, always straight under the centre (a rolling sphere does not turn its point);
   - a heightfield or a body with no collider has no default points: it needs `points` and `volume`.
2. **Volume.** `Buoyancy.volume`, or when 0 the volume of the collider (box, sphere and capsule exactly; convex and mesh:
   their bounding box, which is more than the model, so give `volume` for a hull). Scale counts. It is shared evenly by
   the points.
3. **Water under each point.** `water_sample_at`: the same deterministic waves the renderer draws, at the engine clock.
   With `Buoyancy.water` set, only that `Water` holds the body up (where another water is the one found at the point, the
   point is dry). A point under no water, or above the surface, gives nothing.
4. **Lift.** Per submerged point an upward force `waterDensity * g * volume / points * fraction * buoyancyScale` at the
   point, with `g` the length of the scene's gravity (no gravity, no lift) and `fraction` = depth under the surface /
   draft, at most 1 (fully submerged: the force stops growing). The draft is the height of the collider's bounding box
   (with `points` and no collider, the cube root of the volume). Because the force is applied at the point, a body that
   tilts gets more lift on the low side and rights itself, and it rolls with the waves. A body of density D floats with the
   share D / waterDensity of its height under water (a box of density 500 in fresh water: half). The lift of a body never
   passes 50 times its weight, so a tiny body in a dense sea cannot explode the solver.
5. **Drag.** Only while a point is submerged, scaled by the share of the points that are: a force against the body's
   velocity relative to the water (the current of the `Water` under the points times `flowForce`), `linearDrag` per second
   of mass * velocity, and a torque against its spin, `angularDrag` per second, using the inertia of the collider's bounding
   box. A river's current is the flow of the water (`flowSpeed` along the curve; a lake: along `waveDirection`), so a body
   in a river drifts at the speed of the current. The waves' own motion (the orbit of the water under a crest) is not
   added: the body follows the surface through the lift. A drag never removes more than 90% of the relative speed in one
   step, so large values stay stable.

   **A hull.** `hullDrag` `[side, up, long]` multiplies `linearDrag` along the body's own x, y and z (each 0 to 100): high
   to the side is a keel. `[1, 1, 1]`, the default, is the drag above. With anything else the side and long parts still
   act through the centre of mass and the up part acts at the wet float points, so it also damps pitching and rolling
   (less than asked when the points are far out, so that it never turns a spin round).
6. **Planing.** With `planingLift` above 0 (square metres), a hull that goes ahead (along its -Z) faster than 1 m/s and
   is upright gets a lift of `waterDensity / 2 * planingLift * speed^2`, at most a quarter of its weight, ahead of its
   centre: it rides higher and bow up, to about 6 degrees.

## What it does not do

- A body in the air (no point under water) gets nothing and can fall asleep; a floating body is kept awake by its forces.
- `buoyancyScale` 0 turns the lift and the drag off. A `Buoyancy` on an inactive entity, one that is not dynamic, a
  zero mass or no `Water` does nothing.
- 2D bodies are not floated. The new `Physics::apply_force_at_point` (a force through the centre in 2D) and
  `Physics::apply_torque` (3D only) are in `fa/physics/physics.h` for gameplay code.
- A body that cannot turn (`lockRotation`, a sphere with `rollWithMotion`) floats with the lift and drag but is not righted.
- The surface slope is not used: the lift is always up.

## Determinism

The system takes the entities in id order, reads only the components, the engine clock and the bodies' state, and uses
`fa::det` maths in the wave model: the same scene gives the same positions bit for bit (a test runs one twice).
`water.sample` uses the same cache and model bounds, so it reports the area the bodies float on.
