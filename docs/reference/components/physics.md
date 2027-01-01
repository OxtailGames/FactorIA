[Back to the index](../README.md)

# Components: Physics

## CharacterController3D

Since 0.2.0.

A walking character: a kinematic capsule that moves and slides. Move it with physics.moveCharacter(entity, [dx, dy, dz]) (Unity-style: you add gravity and jumping to the move yourself, using isGrounded) or set `velocity`. It slides along walls and ceilings, climbs steps up to stepOffset, will not climb slopes steeper than slopeLimit (it slides down them), stays on the ground going down ramps, is carried by the kinematic platform it stands on (carriedByPlatforms), weighs on the dynamic body below it (applyWeight, mass: a seesaw tips) and pushes the free dynamic bodies it walks into (pushStrength). Other bodies treat it as a kinematic capsule. The entity origin is the capsule centre (plus `center`). Do not add RigidBody3D or Collider3D to the same entity.

| Field | Type | Default | Description |
|---|---|---|---|
| `radius` | float | `0.4` | Capsule radius in meters (scaled by Transform.scale). Range 0.01..100.0. |
| `height` | float | `1.8` | Capsule height in meters from tip to tip (never less than 2 * radius). Range 0.02..1000.0. |
| `center` | vec3 | `[0.0,0.0,0.0]` | Capsule centre [x, y, z] from the entity origin, in meters. |
| `stepOffset` | float | `0.3` | Highest step in meters the character walks up (and the distance it snaps down to stay on the ground). Range 0.0..10.0. |
| `slopeLimit` | float | `45.0` | Steepest slope in degrees the character can walk up; steeper surfaces count as walls. Range 0.0..89.0. |
| `skin` | float | `0.02` | Gap in meters kept between the capsule and the surfaces it touches; avoids jitter and tunnelling. Range 0.001..1.0. |
| `layer` | int | `0` | Collision category of the character, 0..31. Range 0..31. |
| `mask` | int | `-1` | Bitmask of layers the character collides with. -1 = all layers. |
| `velocity` | vec3 | `[0.0,0.0,0.0]` | Velocity in meters/second [x, y, z]: when not zero the character moves by velocity * dt every physics step (no gravity is added). Use it or moveCharacter, not both for the same motion. |
| `carriedByPlatforms` | bool | `true` | When true (default) a kinematic RigidBody3D the character stands on carries it: every physics step it moves with the platform's displacement (velocity, or a teleport by script) and turns about the platform's centre with its angularVelocity (the character also yaws with it). Set false and it stays where it is, so a moving platform slides out from under it and the script must carry it. (since 0.3.0) |
| `applyWeight` | bool | `true` | When true (default) a character standing on a dynamic RigidBody3D presses on it with mass * gravity at its feet, every physics step: a seesaw tips towards the side it stands on, a bridge plank or a crate feels the load. Set false for a character that weighs nothing. (since 0.3.0) |
| `mass` | float | `70.0` | Weight in kilograms pressed on the dynamic body below when applyWeight is on (see applyWeight). Range 0.0..100000.0. (since 0.3.0) |
| `pushStrength` | float | `1.0` | How hard the character shoves the free dynamic bodies it walks into: 1 (default) gives them its own speed, 0.5 half of it, 0 none (they block it like a wall). A body held by a Joint3D (a seesaw on its pivot, a bridge plank, a door) is never shoved whatever the value. Range 0.0..10.0. (since 0.3.0) |
| `isGrounded` | bool | `false` | Runtime: true when the last move ended standing on walkable ground (slope up to slopeLimit). Read-only. Runtime-only (not saved). |
| `groundNormal` | vec3 | `[0.0,1.0,0.0]` | Runtime: the normal of the ground under the character after the last move (up when airborne). Read-only. Runtime-only (not saved). |

## Collider2D

Collision shape for 2D physics. Without a RigidBody2D the collider acts as a static obstacle. Colliders collide when each one's layer is included in the other's mask.

| Field | Type | Default | Description |
|---|---|---|---|
| `shape` | enum: box \| circle \| capsule | `"box"` | Shape type; uses size (box, capsule) or radius (circle). |
| `size` | vec2 | `[32.0,32.0]` | box/capsule: [width, height] in world units (capsule is vertical). |
| `radius` | float | `16.0` | circle: radius in world units. |
| `offset` | vec2 | `[0.0,0.0]` | Shape center offset [x, y] from the entity origin, in world units. |
| `enabled` | bool | `true` | false = the collider is switched off: raycasts and overlap queries pass through it, it makes no contacts or trigger events, but the component and its settings stay. Writable at run time (a door that opened stops blocking, closing it turns the collider back on). (since 0.3.0) |
| `isTrigger` | bool | `false` | true = sensor: reports overlaps (onTriggerEnter/Exit) but does not block movement. |
| `friction` | float | `0.4` | Surface friction; 0 = ice, 1 = grippy. Range 0.0..10.0. |
| `restitution` | float | `0.0` | Bounciness: 0 = no bounce, 1 = perfectly elastic. Range 0.0..1.0. |
| `density` | float | `1.0` | Mass per area; mass = density * shape area. Range 0.0..10000.0. |
| `layer` | int | `0` | Collision category of this collider, 0..31. Range 0..31. |
| `mask` | int | `-1` | Bitmask of layers this collider collides with. -1 = all layers (bit i = layer i). |
| `oneWay` | bool | `false` | One-way platform: only blocks bodies landing on it from above (the entity's +Y side); bodies can jump up through it from below and pass sideways. |

## Collider3D

Collision shape for 3D physics: box, sphere, capsule, convex hull, triangle mesh or heightfield (terrain). Boxes, capsules and meshes are ORIENTED: they follow the entity's world rotation (parents included), so a box rotated 45 degrees blocks at its rotated edge. Scaled by the Transform scale. A `mesh` collider is for level geometry and needs a static body (no RigidBody3D, or type static): a dynamic or kinematic body with one is reported as an error and ignored. The same holds for a `heightfield`, whose grid of heights is the Heightfield3D on the same entity.

| Field | Type | Default | Description |
|---|---|---|---|
| `shape` | enum: box \| sphere \| capsule \| convex \| mesh \| heightfield | `"box"` | box: uses size. sphere: uses radius. capsule: uses radius and height, along the entity's local Y. convex: the convex hull of the vertices of `mesh` (any dynamic body, fast). mesh: the triangles of `mesh` (static level geometry only; concave shapes, ramps). heightfield: the grid of heights of the Heightfield3D component on the same entity (static terrain only; much cheaper than a mesh, a body only tests the cells under it, the ground is solid up to 8 m below the surface (see Heightfield3D), and editing the heights updates only what changed). |
| `size` | vec3 | `[1.0,1.0,1.0]` | box: full extents [x, y, z] in meters along the entity's own (rotated) axes, before Transform scale. |
| `radius` | float | `0.5` | sphere and capsule: radius in meters. |
| `height` | float | `2.0` | capsule: full height in meters from tip to tip along the entity's local Y (so the straight part is height - 2 * radius; never less than 2 * radius). Range 0.002..100000.0. (since 0.2.0) |
| `mesh` | string | `""` | convex / mesh shapes: a built-in primitive name ("cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad", the same sizes as MeshRenderer) or a project-relative path to a .gltf/.glb model (every mesh node of the file, with its node transform), or the `id` ("mesh:3") of a procedural mesh made with mesh.create() (the collider is rebuilt whenever the mesh is updated). Use the same value as the MeshRenderer so the collider matches what is drawn. (since 0.2.0) |
| `meshError` | float | `0.0` | convex / mesh shapes of a .gltf/.glb model: 0 (default) collides with the source mesh. Above 0, with a coarser mesh no further than this from it (metres of the model, before Transform scale), cut from its mesh clusters: the same bytes on every platform. A project makes the model's cluster file when the collider loads and the cache has none, whatever the import settings. Exports pack it for the models that scenes and prefabs give a meshError; one set only by a script has it in a desktop export with render.meshClusters true. When the cut cannot be made the source mesh collides and a warning says why. Range 0.0..1000.0. (since 0.86.0) |
| `displaced` | bool | `false` | convex / mesh shapes: true collides with what the displacementMap of the entity's MeshRenderer draws, the same on every platform and within meshError of that geometry. meshError 0 takes a quarter of displacementScale, from 0.005 to 0.05, and at most 200000 triangles. A `mesh` given here that is not the MeshRenderer's wins, with a warning. false (default) collides with the mesh without the relief. When the geometry cannot be made the plain mesh collides and a warning says why. (since 0.86.0) |
| `offset` | vec3 | `[0.0,0.0,0.0]` | Shape center offset [x, y, z] from the entity origin, scaled and rotated with the entity (for convex and mesh: where the model's own origin sits). |
| `enabled` | bool | `true` | false = the collider is switched off: raycasts, shape casts and overlap queries pass through it, it makes no contacts or trigger events and the NavMesh bake leaves it out, but the component and its settings stay. Writable at run time (a door that opened stops blocking, closing it turns the collider back on). (since 0.3.0) |
| `isTrigger` | bool | `false` | true = sensor: reports overlaps but does not block movement. |
| `friction` | float | `0.4` | Surface friction; 0 = ice, 1 = grippy. Range 0.0..10.0. |
| `restitution` | float | `0.0` | Bounciness: 0 = none, 1 = perfectly elastic. Range 0.0..1.0. |
| `layer` | int | `0` | Collision category of this collider, 0..31. Range 0..31. |
| `mask` | int | `-1` | Bitmask of layers this collider collides with. -1 = all layers. |
| `noCollideGroup` | string | `""` | Colliders with the same non-empty value do not collide with each other: no contacts, no trigger events between them, whatever their layer and mask say (the bones of one ragdoll, the parts of one machine). Raycasts, shape casts and overlap queries still find them. A CharacterController3D has no group: keep it off its own bone colliders with layer and mask. Empty = no group. (since 0.79.0) |
| `surface` | string | `""` | The ground a wheel meets on this collider: asphalt, dirt, grass, sand, gravel, snow, ice, their wet forms (wetAsphalt...) or one of "surfaces" in factoria.json (docs/VEHICLES.md). It sets grip, rolling resistance, dust and marks; it is not derived from friction and does not change how bodies slide. Empty = asphalt. (since 0.80.0) |
| `navObstacle` | bool | `false` | true = a NavMesh3D does not bake this collider into the ground (a crate, a gate, a door that moves): it blocks the navigation cells it covers, plus the agent's radius, wherever it is NOW, and the affected cells are marked again each time it moves, so nav.findPath goes around it. Use it on anything that moves or is removed during play; static level geometry needs nothing. (since 0.3.0) |
| `navWalkable` | bool | `false` | true = a NavMesh3D does not bake this collider either, but its TOP surface is walkable wherever it is NOW: put it on a kinematic body or a body held by a joint that characters stand on (a rope-bridge plank, a seesaw, a moving platform, a lift). The cells it covers are added to the navigation mesh and marked again each time it moves (only the cells it left and entered), and they join the ground around them within stepHeight, so nav.findPath crosses a bridge, rides a platform that is docked and says `disconnected` while it is away. The ground under it is blocked meanwhile. Surfaces steeper than maxSlope are not walkable. Wins over navObstacle when both are set. (since 0.3.0) |

## Heightfield3D

Since 0.27.0.

The grid of heights of a terrain collider: put it with a Collider3D whose shape is "heightfield" on a static entity (no RigidBody3D, or type static). Spheres, capsules, boxes and convex bodies, raycasts, shape casts, overlap queries and CharacterController3D collide with it; each grid cell is two triangles and a body only tests the cells under it. Sample (row r, column c) is heights[r * columns + c], at x = (c - (columns - 1) / 2) * cellSize.x and z = (r - (rows - 1) / 2) * cellSize.y from the entity origin (the grid is centred on it; Transform scale and rotation apply, Collider3D.offset moves it) and at y = heights[i] * heightScale + heightOffset. Cell (r, c) joins the samples (r, c), (r + 1, c), (r, c + 1), (r + 1, c + 1) and is split along the diagonal from (r, c) to (r + 1, c + 1). The ground is solid down to 8 m below its lowest sample: a body that is under the surface of a solid cell, whether the terrain was raised under it in one edit or it was put there, is pushed back up along the normal of the triangle over its centre, as long as the cell under the centre of the body is not a hole, the centre is inside the grid's x and z extent and the body's lowest point is at most 8 m below the surface there. A body under a hole cell, outside the grid or deeper than 8 m is not pushed: it keeps falling (so does one that fell through a hole and then slid sideways under solid ground deeper than that). Edit the grid at run time (a brush stroke, a crater: assign the changed array from a script, or `heights.set(i, v)` in C++): physics reads only the span between the first and last sample that changed, recomputes the bounds incrementally and wakes only the sleeping bodies near them; replacing the whole array or changing rows, columns, cellSize, heightScale or heightOffset rebuilds the field and wakes every body on it. A mistake (a wrong array length, a NaN, fewer than 2 rows or columns) is reported once, with what to change, and the collider is ignored.

| Field | Type | Default | Description |
|---|---|---|---|
| `rows` | int | `2` | Number of samples along z (>= 2, at most 4096). The field has rows - 1 cells in that direction. heights must hold rows * columns numbers. Range 2..4096. |
| `columns` | int | `2` | Number of samples along x (>= 2, at most 4096). The field has columns - 1 cells in that direction. Range 2..4096. |
| `cellSize` | vec2 | `[1.0,1.0]` | Distance in meters between neighbouring samples [x, z] (both > 0), before Transform.scale. The field is (columns - 1) * cellSize.x wide and (rows - 1) * cellSize.y deep. |
| `heightScale` | float | `1.0` | Meters of height per unit of `heights` (world y = heights[i] * heightScale + heightOffset). Changing it rebuilds the whole field; edit `heights` for local changes. |
| `heightOffset` | float | `0.0` | Meters added to every scaled height. |
| `heights` | arrayF32 | `[0.0,0.0,0.0,0.0]` | rows * columns finite numbers, row by row (sample (r, c) at index r * columns + c; row 0 is the most negative z, column 0 the most negative x). A flat array of numbers on disk and in commands, a Float32Array in scripts. Writing single elements is cheap: physics reads only the ones that changed. A length other than rows * columns, or a NaN or infinite value, makes the collider be ignored with a message naming the fix. |
| `holes` | arrayU8 | `[]` | Cells without collision (a cave mouth, a pit): (rows - 1) * (columns - 1) numbers, row by row, 1 = hole, 0 = solid (cell (r, c) at index r * (columns - 1) + c). Empty (default) = no holes; any other length is an error. A body falls through a hole and is held by the cells around it. |

## Joint2D

Since 0.2.0.

A Box2D joint on this entity's body: revolute (a hinge / pendulum / wheel axle), distance (a rope or spring of fixed length), prismatic (a slider along an axis) or weld (glue two bodies together). Both this entity and `connected` need a RigidBody2D (or a Collider2D, which makes a static body); leave `connected` empty to pin to the world. Lengths and anchors are world units (pixels), angles degrees; created when the entity is, destroyed with either body or when the component is removed. Changing type, connected, anchors, axis or collideConnected rebuilds the joint; limits, motor, spring and length apply live, so scripts can toggle a motor. Positive angle, motor speed and translation move THIS entity counter-clockwise / along +axis relative to `connected` (the axis is in the connected body's frame, the world's when empty). Reaction force, angle and translation are read-only runtime fields.

| Field | Type | Default | Description |
|---|---|---|---|
| `type` | enum: revolute \| distance \| prismatic \| weld | `"revolute"` | revolute: the bodies share the anchor point and may turn around it. distance: the anchors stay `length` apart (a spring when enableSpring). prismatic: the anchor slides along `axis` and the bodies cannot turn relative to each other. weld: the bodies stay rigidly together (soft with springHertz > 0). |
| `connected` | entity |  | Id of the other entity (it needs a body). Empty (leave it out, null or "") = the joint is fixed to the world and connectedAnchor is a world position. |
| `anchor` | vec2 | `[0.0,0.0]` | Joint point [x, y] in THIS entity's local space (scaled by Transform.scale), world units from its origin. |
| `connectedAnchor` | vec2 | `[0.0,0.0]` | Joint point [x, y] in the connected entity's local space; a world position when `connected` is empty. For a hinge both anchors name the same spot in the world when the joint is created. |
| `axis` | vec2 | `[1.0,0.0]` | Prismatic only: slide direction [x, y] in this entity's local space; normalised. [1, 0] slides along local x. |
| `collideConnected` | bool | `false` | true: the two joined bodies still collide with each other (default false). |
| `length` | float | `0.0` | Distance only: rest length in world units. 0 = the distance between the anchors when the joint is created. Range 0.0..1000000.0. |
| `enableLimit` | bool | `false` | Limit the motion: revolute angle, prismatic translation, or distance length (needs enableSpring to stretch). |
| `lowerLimit` | float | `0.0` | Lower limit: revolute degrees (between -178 and 178, 0 = the pose at creation), prismatic translation in world units (0 = anchors coincide), distance minimum length in world units. |
| `upperLimit` | float | `0.0` | Upper limit, same units as lowerLimit. |
| `enableMotor` | bool | `false` | Drive the joint at motorSpeed with at most maxMotorTorque. Revolute and prismatic; a distance joint motor works only with enableSpring. |
| `motorSpeed` | float | `0.0` | Target speed: revolute degrees per second (positive = counter-clockwise), prismatic / distance world units per second. |
| `maxMotorTorque` | float | `0.0` | Strongest push the motor may apply: a torque for a revolute joint, a force for prismatic and distance joints (the same units as physics.applyForce). 0 = the motor does nothing. Range 0.0..999999995904.0. |
| `enableSpring` | bool | `false` | Revolute, prismatic, distance: make the free motion springy, pulling towards the rest pose (angle 0, translation 0, `length`). |
| `springHertz` | float | `0.0` | Spring stiffness in cycles per second (about 1 = a slow bounce, 5 = stiff). Weld joints: 0 = rigid, above 0 = a soft weld (no enableSpring needed). Range 0.0..1000.0. |
| `dampingRatio` | float | `0.0` | Spring damping: 0 = bounces on, 1 = settles without overshoot. Range 0.0..100.0. |
| `reactionForce` | vec2 | `[0.0,0.0]` | Runtime: the force [x, y] the joint applied last step to hold the bodies (same units as physics.applyForce). Compare it with a limit to break a rope. Read-only. Runtime-only (not saved). |
| `reactionTorque` | float | `0.0` | Runtime: the torque the joint applied last step. Read-only. Runtime-only (not saved). |
| `angle` | float | `0.0` | Runtime: revolute and weld: the current joint angle in degrees (0 = the pose at creation). Read-only. Runtime-only (not saved). |
| `translation` | float | `0.0` | Runtime: prismatic: the current slide position; distance: the current length, in world units. Read-only. Runtime-only (not saved). |

## Joint3D

Since 0.2.0.

Joins this entity's RigidBody3D to another body or to the world: a hinge (door, pendulum, wheel), a ball joint (rope link, ragdoll shoulder, with a swing cone and a twist range), a fixed joint (welds the two bodies), a slider (piston, drawer, lift), a distance joint (rod, rope, spring) or a sixDof joint (each of three translations and three rotations locked, free or limited). Solved together with the contacts. Put it on the body that moves; set `connected` to the other entity (empty = the world). A jointed dynamic body is always a rotating rigid body. Bodies joined together fall asleep together once the whole chain is at rest (a speed motor keeps its bodies awake), so a settled rope bridge costs nothing. With breakForce or breakTorque it breaks under load. A chain of three or more jointed bodies is solved with extra iterations, so planks of any width hang still without heavy damping, and jointed bodies of very different masses with more still. A body held by a joint moves no faster than 1000 m/s and turns no faster than 1000 rad/s. The joint holds the pose the bodies have when it is first simulated (autoAnchor); limits are measured from that pose, which is saved in `reference`, so a scene saved with a door half open loads with the same limits.

| Field | Type | Default | Description |
|---|---|---|---|
| `type` | enum: hinge \| ball \| fixed \| slider \| distance \| sixDof | `"hinge"` | hinge: rotation about `axis` only. ball: free rotation about the anchor point (swingLimit and the twist limits bound it). fixed: no relative movement at all. slider: movement along `axis` only, no rotation. distance: the two anchor points are kept a length apart (rigid, between limits, or on a spring); the bodies turn freely. sixDof: each translation (linearX, linearY, linearZ) and rotation (angularX, angularY, angularZ) about the joint's own axes is locked, free or limited, each with an optional motor and spring. Its axes: Z is `axis`, X is `swingAxis`, Y = Z x X (with the defaults, this entity's local axes). |
| `connected` | entity |  | The other body's entity id. Empty (leave it out, null or "") = the world: the anchor point stays where it is. The entity needs a RigidBody3D (any type) or a Collider3D. |
| `anchor` | vec3 | `[0.0,0.0,0.0]` | Joint point [x, y, z] in THIS entity's local space (scaled and rotated with it): the pendulum's pivot, the door's hinge edge. |
| `connectedAnchor` | vec3 | `[0.0,0.0,0.0]` | Joint point in the connected entity's local space, or a world position when `connected` is empty. Ignored while autoAnchor is true, except by a distance joint, which always uses it. |
| `autoAnchor` | bool | `true` | true (default): connectedAnchor is computed from `anchor` when the joint is created, so the bodies stay joined exactly where they are. false: use connectedAnchor as given (the bodies are pulled together). A distance joint ignores it (its two points are apart by design). |
| `axis` | vec3 | `[0.0,0.0,1.0]` | [x, y, z] in THIS entity's local space (normalized): the hinge's rotation axis, the slider's direction of movement, the ball joint's twist axis and the centre of its swing cone, a sixDof joint's Z axis (its twist axis). |
| `useLimits` | bool | `false` | hinge, slider, distance: keep the value between lowerLimit and upperLimit. A ball joint has its own swing and twist limits and ignores this. |
| `lowerLimit` | float | `-45.0` | hinge: lowest angle in degrees, relative to the reference pose (0 there). slider: lowest position in meters along `axis` (0 in the reference pose, or at connectedAnchor when autoAnchor is false). distance: shortest length in meters (below 0 counts as 0). Range -100000.0..100000.0. |
| `upperLimit` | float | `45.0` | hinge: highest angle in degrees. slider: highest position in meters. distance: longest length in meters. Range -100000.0..100000.0. |
| `swingLimit` | float | `180.0` | ball: the most `axis` may lean away from where it pointed in the reference pose, in degrees: a cone. Turning about `swingAxis` when swingLimit2 differs. 180 (default) = free; other values go up to 179. Range 0.0..180.0. (since 0.79.0) |
| `swingLimit2` | float | `0.0` | ball: the cone's half angle for turning about axis x swingAxis, making it elliptical (a shoulder or hip goes further one way than the other). 0 (default) = the same as swingLimit. Range 0.0..180.0. (since 0.79.0) |
| `swingAxis` | vec3 | `[0.0,0.0,0.0]` | ball, elliptical cone: the direction [x, y, z] in THIS entity's local space that swingLimit turns about; only its part perpendicular to `axis` counts. [0, 0, 0] (default) = the engine picks one, so set it when swingLimit2 differs from swingLimit. sixDof: the joint's X axis ([0, 0, 0] = this entity's +X when `axis` is [0, 0, 1]). (since 0.79.0) |
| `twistLowerLimit` | float | `-180.0` | ball: lowest twist about `axis` in degrees from the reference pose. -180 (default) = no lower limit. Range -180.0..180.0. (since 0.79.0) |
| `twistUpperLimit` | float | `180.0` | ball: highest twist about `axis` in degrees from the reference pose. 180 (default) = no upper limit. Range -180.0..180.0. (since 0.79.0) |
| `length` | float | `0.0` | distance: the rest length in meters between the two anchor points. 0 (default) = the length they are apart when the joint is first simulated. Without a spring and with useLimits on, only the limits count (a rope). Range 0.0..100000.0. (since 0.79.0) |
| `enableSpring` | bool | `false` | distance: hold `length` with a spring (springHertz, dampingRatio) instead of rigidly; useLimits still bounds how far it stretches. (since 0.79.0) |
| `springHertz` | float | `0.0` | distance spring: stiffness in cycles per second (1 = one bounce a second, whatever the mass; 4..8 is a stiff suspension). 0 = the spring does nothing. Range 0.0..1000.0. (since 0.79.0) |
| `dampingRatio` | float | `0.0` | distance spring: 0 = bounces forever, 1 = returns without overshooting; 0.2..0.7 suits a vehicle. Range 0.0..1000.0. (since 0.79.0) |
| `useMotor` | bool | `false` | hinge, slider: drive the joint at motorSpeed (a wheel, an opening door, a lift). |
| `motorSpeed` | float | `0.0` | Motor target speed of this body relative to the connected one, about or along `axis`: degrees/second for a hinge, meters/second for a slider. |
| `maxMotorTorque` | float | `10.0` | The most the motor may apply: newton-meters for a hinge, newtons for a slider (more than mass * 9.81 to lift a body), newton-meters for the orientation motor of a ball or sixDof joint (motorHertz); 0 = no motor. Range 0.0..1000000.0. |
| `collideConnected` | bool | `false` | false (default): the two joined bodies do not collide with each other. true: they do. |
| `damping` | float | `0.0` | Resistance to the two bodies turning relative to each other, per second: each physics sub-step the relative angular velocity (about the axis for a hinge, every axis for a ball, distance or sixDof joint) is divided by 1 + damping * dt. 0 (default) = free; 1 takes the swing out of a door in a few seconds; 2..5 stops a rope-bridge plank ringing. A chain of 3+ bodies already settles without it. Range 0.0..1000.0. (since 0.3.0) |
| `reference` | arrayF32 | `[]` | Written by the engine the first time the joint is simulated: the pose limits and angles are measured from (18 numbers, not meant to be edited). It is saved with the scene. Changing type, connected, axis, anchor or autoAnchor takes it again from the pose then, as does connectedAnchor when it names a point of the `connected` body (autoAnchor false, or a distance joint); set it to [] to do that yourself after moving or turning a body by hand, also for a duplicated or pasted copy of a joint to the world, which keeps the original's. The slider position and the distance length in it follow the entity's scale (an instance twice as big has them doubled; lowerLimit, upperLimit and length stay in meters). A prefab made from an entity leaves it out for a joint to the world or to a body outside the prefab, so each instance takes its own, and prefab.overrides, prefab.apply and prefab.revert do not count it as a difference. (since 0.79.0) |
| `referenceBody` | entity |  | Written by the engine: the `connected` entity `reference` was taken against. (since 0.79.0) |
| `angle` | float | `0.0` | Runtime: the current hinge angle in degrees, relative to the reference pose; a sixDof joint's twist about its Z axis (about X or Y when that is the only axis it turns about). 0 for the other types. Read-only. Runtime-only (not saved). |
| `translation` | float | `0.0` | Runtime, read only: a slider's position along `axis` in meters (the value the limits bound), or a distance joint's current length. 0 for the other types. Read-only. Runtime-only (not saved). (since 0.79.0) |
| `stalled` | bool | `false` | Runtime, read only: true while a motor (useMotor with a non-zero motorSpeed) cannot move the joint: the relative speed stayed below a tenth of motorSpeed for a quarter of a second, e.g. a gate pushing against a wall, or a maxMotorTorque too low for the load. False when the joint simply reached its limit. Scripts read it to open another way or raise the torque. hinge and slider only. Read-only. Runtime-only (not saved). (since 0.3.0) |
| `linearX` | enum: locked \| free \| limited | `"locked"` | sixDof: movement along the joint's X axis. locked (default), free, or limited to linearLower.x .. linearUpper.x. (since 0.79.0) |
| `linearY` | enum: locked \| free \| limited | `"locked"` | sixDof: movement along the joint's Y axis: locked, free, or limited to the y of linearLower and linearUpper. (since 0.79.0) |
| `linearZ` | enum: locked \| free \| limited | `"locked"` | sixDof: movement along the joint's Z axis (`axis`): locked, free, or limited to the z of linearLower and linearUpper. (since 0.79.0) |
| `angularX` | enum: locked \| free \| limited | `"locked"` | sixDof: swing about the joint's X axis: locked, free, or limited to angularLower.x .. angularUpper.x degrees. With angularY and angularZ locked it turns as a hinge does, full turns included; with another one unlocked a swing stays within 180 degrees. (since 0.79.0) |
| `angularY` | enum: locked \| free \| limited | `"locked"` | sixDof: swing about the joint's Y axis: locked, free, or limited to the y of angularLower and angularUpper. Alone, as angularX, it turns as a hinge does. (since 0.79.0) |
| `angularZ` | enum: locked \| free \| limited | `"locked"` | sixDof: twist about the joint's Z axis (`axis`): locked, free, or limited to the z of angularLower and angularUpper. (since 0.79.0) |
| `linearLower` | vec3 | `[-0.5,-0.5,-0.5]` | sixDof: lowest position in meters of each limited translation [x, y, z], from the reference pose. (since 0.79.0) |
| `linearUpper` | vec3 | `[0.5,0.5,0.5]` | sixDof: highest position in meters of each limited translation [x, y, z]. (since 0.79.0) |
| `angularLower` | vec3 | `[-45.0,-45.0,-45.0]` | sixDof: lowest angle in degrees of each limited rotation [x, y, z], from the reference pose (-179 to 179). X and Y are the two components of the swing of the Z axis, Z is the twist about it. (since 0.79.0) |
| `angularUpper` | vec3 | `[45.0,45.0,45.0]` | sixDof: highest angle in degrees of each limited rotation [x, y, z] (-179 to 179). (since 0.79.0) |
| `linearMotorSpeed` | vec3 | `[0.0,0.0,0.0]` | sixDof: target speed in meters/second of this body along each joint axis [x, y, z]. Only the axes with a linearMotorForce have a motor. (since 0.79.0) |
| `linearMotorForce` | vec3 | `[0.0,0.0,0.0]` | sixDof: the most force in newtons each translation motor [x, y, z] may apply; 0 (default) = no motor on that axis. A speed of 0 with a force is a brake. (since 0.79.0) |
| `angularMotorSpeed` | vec3 | `[0.0,0.0,0.0]` | sixDof: target speed in degrees/second of this body about each joint axis [x, y, z]. Only the axes with an angularMotorTorque have a motor. (since 0.79.0) |
| `angularMotorTorque` | vec3 | `[0.0,0.0,0.0]` | sixDof: the most torque in newton-meters each rotation motor [x, y, z] may apply; 0 (default) = no motor on that axis. A speed of 0 with a torque is a brake. (since 0.79.0) |
| `linearSpringHertz` | vec3 | `[0.0,0.0,0.0]` | sixDof: stiffness in cycles per second of the spring of each translation [x, y, z] towards linearSpringRest, whatever the mass; 0 (default) = no spring on that axis. (since 0.79.0) |
| `linearSpringDamping` | vec3 | `[1.0,1.0,1.0]` | sixDof: damping ratio of each translation spring [x, y, z]: 0 = bounces on, 1 (default) = returns without overshooting. (since 0.79.0) |
| `linearSpringRest` | vec3 | `[0.0,0.0,0.0]` | sixDof: the position in meters each translation spring [x, y, z] pulls towards. (since 0.79.0) |
| `angularSpringHertz` | vec3 | `[0.0,0.0,0.0]` | sixDof: stiffness in cycles per second of the spring of each rotation [x, y, z] towards angularSpringRest, whatever the inertia; 0 (default) = no spring on that axis. (since 0.79.0) |
| `angularSpringDamping` | vec3 | `[1.0,1.0,1.0]` | sixDof: damping ratio of each rotation spring [x, y, z]: 0 = swings on, 1 (default) = returns without overshooting. (since 0.79.0) |
| `angularSpringRest` | vec3 | `[0.0,0.0,0.0]` | sixDof: the angle in degrees each rotation spring [x, y, z] pulls towards. (since 0.79.0) |
| `targetRotation` | vec3 | `[0.0,0.0,0.0]` | ball, sixDof: the orientation motor's target as euler degrees [x, y, z] in this entity's local axes: its rotation relative to the connected body, counted from the reference pose ([0, 0, 0] = that pose). Needs motorHertz and maxMotorTorque. It may be written every step. (since 0.79.0) |
| `motorHertz` | float | `0.0` | hinge, ball, sixDof: stiffness of the orientation motor in cycles per second towards targetRotation, whatever the inertia; 0 (default) = no motor. 2..8 suits a limb. A hinge only turns about its axis, so only that part of targetRotation counts. Range 0.0..1000.0. (since 0.79.0) |
| `motorDampingRatio` | float | `1.0` | hinge, ball, sixDof: damping ratio of the orientation motor: 1 (default) = reaches the target without overshooting, below 1 = springy. Range 0.0..1000.0. (since 0.79.0) |
| `breakForce` | float | `0.0` | The joint breaks when the force it applies, in newtons averaged over one physics step, goes over this: `broken` becomes true and the event "joint.broken" is sent. 0 (default) = never. A hanging mass pulls with mass * 9.81. The push that brings drifted anchors back together is not counted. A joint just made or loaded (or made again by broken = false) does not break in its first 0.2 s of simulation, neither by breakForce nor by breakTorque, while the solver finds its load; changing its fields does not start that time again. Range 0.0..1000000000.0. (since 0.79.0) |
| `breakTorque` | float | `0.0` | The joint breaks when the torque it applies about the joint point (locked and limited rotations, motors, springs, damping), in newton-meters averaged over one physics step, goes over this; 0 (default) = never. Range 0.0..1000000000.0. (since 0.79.0) |
| `broken` | bool | `false` | true = the joint does nothing and the two bodies collide with each other again. Set by the engine when breakForce or breakTorque is passed (saved with the scene); a script may set it to let go without the event. Back to false the joint is made again as when the scene loads: with autoAnchor at the point where the bodies are now, with angles still counted from `reference` (set reference to [] to join them as they are now). (since 0.79.0) |
| `reactionForce` | vec3 | `[0.0,0.0,0.0]` | Runtime: the force [x, y, z] in newtons (world axes) the joint applied to this body, averaged over the last physics step; kept while the bodies sleep, 0 once broken. Read-only. Runtime-only (not saved). (since 0.79.0) |
| `reactionTorque` | vec3 | `[0.0,0.0,0.0]` | Runtime: the torque [x, y, z] in newton-meters (world axes, about the joint point) the joint applied to this body, averaged over the last physics step. Read-only. Runtime-only (not saved). (since 0.79.0) |

## NavLink3D

Since 0.3.0.

An off-mesh link of the NavMesh3D: a jump across a gap, a climb up a ladder, a drop off a ledge. The walkable cells do not join the two places, so this joins them: the link runs from this entity's world position to `end` (both are moved onto the nearest walkable cell). nav.findPath may take it, and its result lists where in `links` (the index of the point where the link starts and the link's entity), so a script makes the character jump or climb there; the next point is where it ends. See docs/NAVIGATION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `end` | vec3 | `[0.0,0.0,0.0]` | World position [x, y, z] where the link ends. The entity's own world position is where it starts. Both ends must be within the NavMesh3D box and near walkable ground (agentRadius + two cells horizontally, about stepHeight up and agentHeight down); a link whose end is not is ignored, and nav.info says so. |
| `bidirectional` | bool | `true` | true (default): the path may also go from `end` to the entity. false: one way only, from the entity to `end` (a drop, a jump that cannot be climbed back). |
| `cost` | float | `0.0` | Extra path length in meters added to the straight distance between the two ends. 0 = as long as the straight line; raise it so a path prefers walking around when that is not much longer. Range 0.0..1000.0. |

## NavMesh3D

Since 0.3.0.

A navigation mesh for path finding on 3D ground. It is baked from the STATIC colliders (no RigidBody3D, or a static one) inside a box around this entity, when the scene loads (autoBake) or with the nav.bake command: the box is cut into cells of cellSize; a cell is walkable where the ground is not steeper than maxSlope, has agentHeight of free space above it and lies at least agentRadius from a wall or a drop; neighbouring cells connect when their heights differ by at most stepHeight. Then nav.findPath(from, to) in scripts (the nav.find_path command) returns the points of a path over it. A collider with Collider3D.navObstacle is not baked: it blocks the cells it covers while it is there; one with Collider3D.navWalkable (a bridge, a lift) adds its top surface while it is there, and NavLink3D entities add off-mesh links. The mesh is deterministic: the same colliders always give the same cells. See docs/NAVIGATION.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `size` | vec3 | `[40.0,10.0,40.0]` | Size [x, y, z] in meters of the baked box, centred on the entity's world position; rotation and scale are ignored. Cover the whole level: ground outside is not walkable and the box edge counts as a drop. y must reach from below the lowest floor to above the highest head. |
| `cellSize` | float | `0.25` | Width of one cell on the ground plane, meters. Smaller = finer paths, more memory and a slower bake (cells = x/cellSize * z/cellSize, at most 4 million). Walls thinner than half a cell can be missed. Range 0.05..10.0. |
| `cellHeight` | float | `0.05` | Heights are rounded to a multiple of this, meters; a path is up to half of it above or below the true surface. Keep it at most stepHeight / 4. Range 0.01..5.0. |
| `agentRadius` | float | `0.3` | Radius in meters of the walker the mesh is made for: walkable cells stay this far from walls and drops, so a body of that radius never touches them. findPath with a bigger radius is an error (bake another NavMesh3D for the bigger agent). Range 0.0..10.0. |
| `agentHeight` | float | `1.8` | Height in meters of the walker; ground with less free space above it (under a low ceiling or table) is not walkable. Range 0.1..50.0. |
| `stepHeight` | float | `0.4` | Highest step in meters the walker climbs; a higher ledge is a wall. Match CharacterController3D.stepOffset. Range 0.0..10.0. |
| `maxSlope` | float | `45.0` | Steepest walkable ground in degrees; steeper ground is a wall. Match CharacterController3D.slopeLimit. Range 0.0..89.0. |
| `autoBake` | bool | `true` | true (default): bake when the scene loads and again when a static collider is added, moved or removed. false: only the nav.bake command bakes (and a scene without a bake has no paths). |
| `enabled` | bool | `true` | false = nav.findPath ignores this mesh (and it is not baked). |
| `walkableCells` | int | `0` | Runtime: how many cells can be walked on after the last bake (read only). Read-only. Runtime-only (not saved). |
| `regions` | int | `0` | Runtime: how many separate walkable areas the last bake found; two points in different areas have no path (read only). Read-only. Runtime-only (not saved). |

## Ragdoll

Since 0.79.0.

A character physics can take over: it falls, is hit, lies and gets up again (docs/animation/ANIMATION_RAGDOLL.md). `ragdoll.create` adds it, together with the bodies: the direct children with a BoneAttachment, a RigidBody3D and a Collider3D. Set `state` to "ragdoll" (or call ragdoll.activate) and each body leaves its bone with the pose and speed it has; the bones then follow the bodies and the entity follows the pelvis, while root motion, IK3D and the character controller of the character stop. Set `state` to "gettingUp" (or call ragdoll.recover) to stand up again: it picks the get-up clip nearest to how the body lies, stands there and blends back to the animation. The event `ragdoll.state` {id, state, previous, clip?, blocked?} tells of every change.

| Field | Type | Default | Description |
|---|---|---|---|
| `state` | enum: animated \| ragdoll \| gettingUp | `"animated"` | animated: the bodies are kinematic and follow the bones. ragdoll: physics has them. gettingUp: coming back; written while physical it asks to get up, which waits until there is ground under the pelvis and room to stand (the field reads ragdoll meanwhile). Writing animated snaps back at once, with no blend; writing ragdoll while getting up lets go again. |
| `rootBone` | string | `""` | The pelvis: the bone the entity follows and that settling and getting up look at. Empty = the bone of the topmost body. |
| `selfCollision` | bool | `false` | true: the bodies of this character also collide with each other (those a joint ties never do). Other ragdolls, copies of this one included, always collide with it. |
| `getUpClips` | json | `[]` | Names of the clips it gets up with, each starting as the body lies: ["get_up_front", "get_up_back"]. Empty = those two names, the ones the model or its Animator has. With none it blends to the present animation. |
| `resumeState` | string | `""` | Animator.state written when getting up ends, so the state machine goes on from there. Empty = the state is left as it is. ragdoll.create fills it with the state the Animator has. |
| `autoGetUp` | bool | `false` | true: it gets up by itself once it has settled. |
| `settleSpeed` | float | `0.15` | m/s: the pelvis counts as slow under this speed. Range 0.0..100.0. |
| `settleTime` | float | `1.0` | Seconds the pelvis has to stay slow to be settled (counted in fixed steps). Range 0.0..60.0. |
| `blendTime` | float | `0.5` | Seconds of the blend from the lying pose into the get-up clip, and of the one from the clip back to the animation. Range 0.0..10.0. |
| `impulse` | vec3 | `[0.0,0.0,0.0]` | N*s given to the bodies at the next step they are physical, then set back to 0: what ragdoll.activate takes as `impulse`. All of the body gets the same change of speed (impulse / total mass), or only `impulseBone` does. |
| `impulseBone` | string | `""` | The bone `impulse` hits, by its name or its rig role with side ("head", "hand_r"). Empty = the whole body. Set back to empty with `impulse`. |
| `settled` | bool | `false` | Runtime: physical and slow for settleTime. Do not write it. |
| `progress` | json | `{}` | Engine state saved with the scene. Do not write it. |
| `fromPose` | arrayF32 | `[]` | Engine state: the pose a get-up started from. Do not write it. |
| `anchor` | arrayF32 | `[]` | Engine state: where the character was when the bodies were placed. |
| `power` | float | `0.0` | Muscles, 0..1: how hard the joints of the physical bodies (all of them when `state` is ragdoll, else those of `physicalFrom`) pull towards the animation's pose. 0 (default) = limp, 1 = holds the animation. The torque follows the mass and length each joint carries, so the same number suits a child and a giant. It is written to Joint3D.targetRotation, motorHertz and maxMotorTorque, which are given back when the muscles let go. Range 0.0..1.0. |
| `strengths` | json | `{}` | Factor of `power` per bone, for that bone and everything below it (the nearest one wins): {"spine_2": 1, "arm_upper_l": 0.3}. Bone names or rig roles; 0..4, 1 where nothing is said. |
| `balance` | float | `0.0` | 0..1: how hard a physical pelvis is pulled to where the animation has it, weight included, so a powered body can stand and walk. 0 (default) = no pull, it falls. Range 0.0..1.0. |
| `physicalFrom` | json | `[]` | Partial ragdoll: bone names or rig roles. While `state` is animated, the bodies of these bones and of everything below are physical, moved by `power`; the rest stay on their bones and the character goes on walking. ["arm_upper_l", "arm_upper_r"] = the arms, ["spine_1"] = above the hips, ["root"] (the pelvis) = all of it. Empty (default) = none. |
| `fallImpulse` | float | `0.0` | N*s: a ragdoll.hit with at least this impulse makes the whole character go limp. 0 (default) = no hit does. Range 0.0..1000000000.0. |
| `reactions` | json | `{}` | Engine state saved with the scene: the hits and grabs in flight and what the muscles replaced. Do not write it. |

## RigidBody2D

Puts the entity under 2D physics (Box2D). Pair it with a Collider2D. Positions are simulated in world units; gravity comes from the scene settings (gravity2D).

| Field | Type | Default | Description |
|---|---|---|---|
| `type` | enum: static \| dynamic \| kinematic | `"dynamic"` | static: never moves (walls, floors). dynamic: moved by forces and collisions. kinematic: moved only by setting velocity or the Transform; pushes dynamic bodies but is not pushed back. |
| `gravityScale` | float | `1.0` | Multiplier on world gravity. 0 = floats, negative = falls upwards. |
| `linearDamping` | float | `0.0` | Air resistance for movement; 0 = none, higher slows faster. Range 0.0..1000.0. |
| `angularDamping` | float | `0.05` | Air resistance for spinning. Range 0.0..1000.0. |
| `fixedRotation` | bool | `false` | true = never rotates from collisions (platformer characters). |
| `bullet` | bool | `false` | true = continuous collision detection, for fast small objects that would tunnel through walls. |
| `velocity` | vec2 | `[0.0,0.0]` | Linear velocity [x, y] in world units per second. Read/write: writes apply before the next physics step. |
| `angularVelocity` | float | `0.0` | Spin in degrees per second (counter-clockwise positive). |

## RigidBody3D

Simple 3D physics body for arcade games (spheres, oriented boxes, capsules and convex hulls; a triangle-mesh collider is for static level geometry only). Pair it with a Collider3D; add a Joint3D to hinge it to the world or to another body. A capsule body with lockRotation is a simple physics character (for a controller that slides, climbs steps and checks slopes use CharacterController3D instead). Gravity comes from scene settings (gravity3D). Fast bodies are swept against every solid collider (continuous collision, automatic). A dynamic BOX is a rigid body: collisions and friction apply torque at the contact points (inertia from its size and mass), so it tips over a ledge, tumbles and settles on a face; set lockRotation for a character or an upright crate. A sphere is an arcade rolling ball by default (rollWithMotion = true: spun to match its motion, contacts never turn it); with rollWithMotion = false it is a rigid body too: friction at the contact point spins it, so it rolls down slopes and a glancing hit spins it. A tumbling box precesses like a real one. A dynamic body whose fastest point stays under 5 cm/s for half a second falls asleep together with the bodies it touches (no cost, no events); in a pile of 64 or more bodies up to one in 64 may still creep, slower than 0.3 m/s, and the pile sleeps anyway. It wakes when touched by something moving, when gameplay writes its position, rotation or velocity, applies a force, places a static or kinematic body on it, or when what it rests on goes away. A slow rotating body pressed against another dynamic body loses speed (1/s below 0.5 m/s), so a capsule rolling on a pile comes to rest; a body alone on the ground keeps its motion.

| Field | Type | Default | Description |
|---|---|---|---|
| `type` | enum: static \| dynamic \| kinematic | `"dynamic"` | static: never moves. dynamic: moved by gravity and collisions. kinematic: moved only by velocity/Transform. |
| `mass` | float | `1.0` | Mass in kilograms (affects collision responses between dynamic bodies). Range 0.0001..1000000.0. |
| `gravityScale` | float | `1.0` | Multiplier on world gravity. |
| `linearDamping` | float | `0.0` | Air resistance; 0 = none. Range 0.0..1000.0. |
| `velocity` | vec3 | `[0.0,0.0,0.0]` | Linear velocity [x, y, z] in meters per second. Read/write. |
| `angularVelocity` | vec3 | `[0.0,0.0,0.0]` | Rotation speed in degrees/second around x, y, z; integrated into Transform.rotation each step. Read/write (writing it wakes a sleeping body). A box spinning about a non-principal axis keeps its angular momentum, so this vector wanders (precession) while it tumbles. |
| `rollWithMotion` | bool | `true` | Sphere colliders only. true (default, arcade ball): while it touches the ground the sphere is spun to match its rolling motion (sets angularVelocity from the horizontal velocity) and uses rolling resistance (rollingFriction) instead of sliding friction; contacts never turn it, so setting velocity every frame steers it exactly. false: the sphere is a rigid body (solid-sphere inertia 2/5 m r^2): friction at the contact point spins it, so on a slope it rolls (spin = speed / radius) and a glancing hit makes it spin; on flat ground it keeps rolling until angularDamping / linearDamping or an obstacle stops it. Add lockRotation for a ball that slides and is never spun by contacts. |
| `rollingFriction` | float | `0.02` | Rolling resistance of a dynamic sphere with rollWithMotion = true: friction cap = rollingFriction * normal force, replacing the sliding friction of its contacts, so on flat ground its speed decays by about rollingFriction * gravity per second (default 0.02 rolls about 23 m from 3 m/s; 0 never slows down). Ignored when rollWithMotion is false (then Collider3D.friction acts at the contact point of the rigid sphere) and for boxes. Range 0.0..10.0. |
| `angularDamping` | float | `0.0` | Rotation drag of a dynamic body: angularVelocity is divided by (1 + dt * angularDamping) every step, so 0 = a spinning body keeps spinning in the air, larger values slow it down faster. Range 0.0..1000.0. |
| `lockRotation` | bool | `false` | true = collisions and friction never turn this body (a dynamic box, or a sphere with rollWithMotion = false): it stays upright and slides, as boxes did before rotation dynamics. Use it for characters and upright crates. angularVelocity and Transform.rotation written by gameplay still turn it. A rollWithMotion sphere is never turned by contacts either way. |
| `chainDrag` | float | `1.0` | Extra damping (1/s, linear and angular) of a dynamic body that is part of a chain of three or more jointed dynamic bodies, so that a rope bridge settles. Such a body falls and swings slower than a free one (at about 10 m/s at most with 1). 0 turns it off: use it for ragdolls and chains that must swing or fall at full speed. Default 1; no effect outside such a chain. Range 0.0..1000.0. (since 0.79.0) |
| `centerOfMass` | vec3 | `[0.0,0.0,0.0]` | Where the centre of mass is, as an offset from the centre of the Collider3D on the entity's own axes, multiplied by Transform.scale (like the collider's offset). 0,0,0 (default) is the centre of the collider. A dynamic body turns about it: forces, contacts and joints act around it. Lower it to keep a vehicle from rolling over. linearVelocity is the velocity of this point. No effect on a body physics does not turn (kinematic, static, a character, lockRotation without joints, a rollWithMotion sphere). (since 0.80.0) |
| `inertiaScale` | vec3 | `[1.0,1.0,1.0]` | Multiplies the inertia about each of the body's own axes (x, y, z), which the collider and the mass give: 2 takes twice the torque to spin up about that axis. Default 1,1,1; each is limited to 0.001..1000. (since 0.80.0) |

## SoftBody2D

Since 0.75.0.

A soft 2D body: a closed outline of points that falls, squashes, pushes rigid bodies and is pushed by them, rests on colliders and tilemaps and collides with other soft bodies (jelly, slime, a balloon, a tyre). It is simulated in the 2D physics step; do not add a RigidBody2D or a Collider2D to the same entity. The Transform follows the centre of the points and the outline's rotation. See docs/SOFT_BODIES_2D.md.

| Field | Type | Default | Description |
|---|---|---|---|
| `enabled` | bool | `true` | false = not simulated, not found by queries, no contacts; the component and its shape stay. |
| `preset` | enum: jelly \| slime \| balloon \| tyre | `"jelly"` | The material: jelly (wobbles and springs back), slime (soft, sticky, keeps dents), balloon (round, bouncy, holds its area) or tyre (firm, keeps its shape, grippy). A material field written with 0 or more wins over the preset's value. |
| `shape` | enum: circle \| box \| capsule \| polygon | `"circle"` | The outline: circle (radius), box (size), capsule (size, vertical) or polygon (points). |
| `radius` | float | `32.0` | circle: radius in world units. |
| `size` | vec2 | `[64.0,64.0]` | box/capsule: [width, height] in world units (capsule is vertical). |
| `pointCount` | int | `24` | circle/box/capsule: how many points the outline has. More points bend more finely and cost more. Range 8..64. |
| `points` | arrayF32 | `[]` | polygon: [x0, y0, x1, y1, ...] in the entity's local space, in order around the outline, 3 to 64 points. The outline is centred on the entity: only its shape matters. Put points along long sides. |
| `stiffness` | float | `-1.0` | How strongly the outline keeps the length of its sides, 0..1. Below 0 = the preset's value. Range -1.0..1.0. |
| `shapeStiffness` | float | `-1.0` | How strongly the body pulls back to its shape, 0..1; 0 = only sides and area hold it. Below 0 = the preset's value. Range -1.0..1.0. |
| `pressure` | float | `-1.0` | How strongly the body keeps its area, 0..1; 0 = it can be flattened freely. Below 0 = the preset's value. Range -1.0..1.0. |
| `inflation` | float | `-1.0` | The area the pressure holds, as a multiple of the outline's area: above 1 = blown up like a balloon, 0.25..3. Below 0 = the preset's value. Range -1.0..3.0. |
| `damping` | float | `-1.0` | How fast the wobble dies out, per second; it does not slow the body as a whole. Below 0 = the preset's value. Range -1.0..30.0. |
| `plasticity` | float | `-1.0` | How much of a deep deformation stays as a dent, 0..1; 0 = it springs back. Below 0 = the preset's value. Range -1.0..1.0. |
| `dentLimit` | float | `0.35` | The furthest a dent moves a point from the authored outline, as a share of the body's mean radius. Range 0.0..1.0. |
| `friction` | float | `-1.0` | Surface friction; 0 = ice, 1 = grippy. Below 0 = the preset's value. Range -1.0..10.0. |
| `bounciness` | float | `-1.0` | Bounce of a hit, as Collider2D.restitution: 0 = none, 1 = all. Below 0 = the preset's value. Range -1.0..1.0. |
| `density` | float | `1.0` | Mass per area, as Collider2D.density; mass = density * outline area. A dynamic rigid body and this one trade momentum by their masses: raise it to carry or stop heavy things. Range 0.01..10000.0. |
| `gravityScale` | float | `1.0` | Multiplier on world gravity. 0 = floats, negative = falls upwards. Range -100.0..100.0. |
| `linearDamping` | float | `0.0` | Air resistance for movement; 0 = none, higher slows faster. Range 0.0..1000.0. |
| `fixedRotation` | bool | `false` | true = the body keeps the Transform's rotation: it deforms but does not roll (a player character). |
| `allowSleep` | bool | `true` | true = a body at rest stops being simulated until something touches it, moves it or takes its support. |
| `layer` | int | `0` | Collision category of this body, 0..31 (as Collider2D.layer). Range 0..31. |
| `mask` | int | `-1` | Bitmask of layers this body collides with. -1 = all layers (bit i = layer i). |
| `velocity` | vec2 | `[0.0,0.0]` | Velocity of the centre [x, y] in world units per second. Read/write: a write changes the speed of every point before the next physics step and keeps the wobble. |
| `dents` | arrayF32 | `[]` | Written by the simulation when plasticity bends the outline: [dx0, dy0, ...] per point, empty without dents. Their mean is taken out (dents never move the body). Saved with the scene; write [] to repair the body. |

