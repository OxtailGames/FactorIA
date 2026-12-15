# Splines

A `Spline` is a smooth curve through points. It is the base of roads, rivers, fences, rails and paths, and a
`SplineFollower` moves an entity along one: a train on a loop, a moving platform, a patrolling guard, a camera on a rail.
The maths lives in `fa/scene/spline.h`; everything is deterministic (no clock, no random numbers), so the same points
give the same bits on every platform and a replay stays in sync. The meshes built along a spline (roads, fences, cables,
repeated pieces) are in [modeling/MODELING_SPLINES.md](modeling/MODELING_SPLINES.md).

## The `Spline` component

| Field | Meaning |
|---|---|
| `points` | The points, in order (below). At most 1024. Default: two points 10 m apart along +X. |
| `closed` | The last point joins the first (a ring road, a lake shore). Needs at least 3 points to enclose anything. |
| `space` | `3d` (default), or `2d`: the z of every point is ignored and the curve stays in the XY plane. |
| `width` | Metres: the width of a point that has none of its own. Default 4. |
| `up` | 3D only: the reference up of the frames of the curve. Default `[0, 1, 0]`. |

The points are in the entity's local space, so the entity's Transform moves, turns and scales the whole curve.
`points` is a list of objects; only `position` is required:

```json
{
  "id": "road",
  "components": {
    "Transform": { "position": [0, 0, 0] },
    "Spline": {
      "closed": false,
      "width": 6,
      "points": [
        { "position": [0, 0, 0] },
        { "position": [30, 2, 10], "roll": 8, "width": 8 },
        { "position": [60, 2, 40], "mode": "corner" },
        { "position": [90, 0, 40], "mode": "bezier", "tangentIn": [-10, 0, 0], "tangentOut": [10, 0, 5] }
      ]
    }
  }
}
```

| Point key | Meaning |
|---|---|
| `position` | `[x, y, z]` metres (`[x, y]` is z = 0). Required. |
| `mode` | `smooth` (default): a gentle curve through the point (centripetal Catmull-Rom: no loops or overshoot where points are unevenly spaced). `corner`: a sharp angle; between two corners the curve is an exactly straight segment. `bezier`: uses `tangentIn` and `tangentOut`. |
| `tangentIn`, `tangentOut` | Handle offsets from the position (mode `bezier`): where the curve arrives from and leaves towards. |
| `roll` | Degrees that tilt the frame about the curve (a banked road), interpolated linearly in distance between the points. |
| `width` | Metres, interpolated linearly in distance (default: `Spline.width`). |

A wrong point in a scene file is reported with the JSON pointer of the value (`/points/3/mode`), with "did you mean"
for keys and modes. Change `points` with `scene.set_component` or `entity.set` (or in the editor): that is what makes the
engine's cached curve be built again (a script that writes the field in place does not).

### Distance and frames

Everything on a spline is measured in metres of arc length from the first point: `distance` 0 is the start,
`spline.info` tells the length. Beyond the ends of an open curve a distance clamps; on a closed curve it wraps. Each
place has a frame: `tangent` (the direction of travel), `up` and `right` (3D: `right` = cross(tangent, up)). The frame is
carried along the curve with minimal twisting, so a road stays level on hills and a rail does not flip over a loop; `roll`
turns it on top, positive roll turns `up` towards `right`. In a 2D spline `right` is the in-plane normal on the right of
the travel direction, `up` is +Z and roll does not apply.

Lengths are sums of small chords in double precision: within 0.3 mm on a 100 m span of radius 50 m, and about 2.5e-5 of the
length on a span that turns a full circle. Keep a span that bends sharply short by adding a point.

### Editing in the editor

With a spline selected, the Inspector's "Edit points in the viewport" box (or P with the pointer over the viewport) lets you
drag its points and tangent handles in the scene view; the transform gizmos stay off while it is on (untick it, or press P,
W, E, R or Q, to move the whole entity). A Spline whose `points` has an entry with no usable position, or more than 1024
entries, is not edited there: fix it in the Inspector. Ctrl+click on the curve inserts a point. Between two corners the new
point is a corner, and between two smooth points it is a smooth point on the curve (its neighbours refit, by a few
millimetres at most). In every other case (a corner next to a smooth point, or a bezier point on either side) keeping the
neighbour's mode would bend the curve, so the span is split exactly instead: the new point and both neighbours become
**bezier** points, with handles written so that the shape does not change. A neighbour that was a corner or smooth keeps
the handle of its far side as it was drawn, but it is no longer a corner or smooth point: press M on it to change its
mode back. The full list of inputs is in [editor/EDITOR_PANELS_WORLD.md](editor/EDITOR_PANELS_WORLD.md).

## `SplineFollower`

Add a `SplineFollower` to the entity that moves, and set `spline` to the id of the entity that has the `Spline`:

| Field | Meaning |
|---|---|
| `spline` | The entity with the Spline (not the follower itself). |
| `speed` | Metres per second along the curve; negative goes backwards. Scripts change it to accelerate or stop. |
| `mode` | `once` (default): stop at the end and set `playing` to false (a follower with speed 0 stands and stays `playing`, so a script that raises `speed` later starts it). `loop`: start again (round and round on a closed spline; an open one jumps back to its start). `pingPong`: turn back at each end, keeping the distance it went past. |
| `orient` | `none` (default) keeps the rotation. `tangent`: the entity faces along the curve (its forward, -Z, along the travel direction) with the level frame. `tangentAndRoll`: the same, banked by the roll of the points. On a 2D spline `tangent` turns the entity about Z so its +X points along the curve. |
| `offset` | Metres in the frame of the curve: x right, y up, z along. A lane is `[1.8, 0, 0]`. On a 2D spline y is ignored and the entity keeps its own z (its layer). |
| `startDistance` | Where it starts. |
| `playing` | false: it stands still (and `distance` is kept). |
| `distance`, `direction` | Runtime state, not saved, part of the state hash. Writing `distance` moves the follower there. |

How it runs. Every fixed step, before physics, `distance` grows by `speed * direction * dt`; the end is handled by `mode`;
then the entity is put at the place, the spline entity's own Transform included (a spline on a moving parent carries its
followers). The first step a follower runs (a new entity, or any follower after a scene load, a reload or a hot reload) it
takes `startDistance` and is written there with its Transform, a teleport. `distance` and `direction` are not saved in a
scene file, so a follower never keeps its place across a load: it starts again from `startDistance`. A follower whose `spline` is missing logs one warning and does nothing. The engine keeps the built curve of every spline in use (up to 64 curves and 256 MB of tables; a curve of 1024 points is about 23 MB; the ones idle for 10 s or asked for longest ago go first, and one used in the last two steps never does, so more splines in use than that are all kept). A
spline whose points change (revision) is followed on the new curve from the same `distance`.

A follower with a kinematic `RigidBody3D` (or `RigidBody2D`) is moved through the body's `velocity` and `angularVelocity`
(the velocity that reaches the next place in one step), not by writing the Transform, so what stands on it is carried.
Any other entity (a mesh, a camera, a light, a sprite) has its Transform written.

### Recipes

A train on a loop: a closed spline, a follower on the train mesh, constant speed.

```json
{ "id": "train", "components": { "Transform": {}, "MeshRenderer": { "mesh": "models/train.model.json" },
  "SplineFollower": { "spline": "track", "speed": 12, "mode": "loop", "orient": "tangentAndRoll" } } }
```

A moving platform: the platform has a kinematic body and a collider; a dynamic body on top is carried.

```json
{ "id": "lift", "components": { "Transform": {}, "RigidBody3D": { "type": "kinematic" },
  "Collider3D": { "shape": "box", "size": [4, 0.5, 4] },
  "SplineFollower": { "spline": "liftPath", "speed": 2, "mode": "pingPong" } } }
```

A patrol: `pingPong` between the two ends of an open spline, facing the way it walks.

```json
{ "id": "guard", "components": { "Transform": {}, "SplineFollower": { "spline": "patrol", "speed": 1.5, "mode": "pingPong", "orient": "tangent" } } }
```

A camera on a rail: a follower on the camera entity, `orient` `tangent`, a `Spline` with `roll` for banking, and a script
that changes `speed` (or `playing`) as the cutscene needs.

```json
{ "id": "railCam", "components": { "Transform": {}, "Camera": { "projection": "perspective" },
  "SplineFollower": { "spline": "dolly", "speed": 3, "mode": "once", "orient": "tangent", "offset": [0, 1.7, 0] } } }
```

## Commands

Read commands a game can call with `fa.call`, the editor, the CLI and MCP (they never change the scene). `entity` is an
id or a name. `space` is `local` (default: the spline's own space) or `world` (through the entity's Transform);
distances stay in the spline's own metres.

- `spline.info {entity, space?}`: `{length, closed, space, points, bounds {min, max}}`.
- `spline.sample {entity, distance | distances | step, space?}`: `samples` of `{distance, position, tangent, up, right,
  roll, width}`. At most 5000 per call. Example: `spline.sample {"entity":"road","distance":12.5,"space":"world"}`.
- `spline.nearest {entity, point, space?, from?, to?}`: `{distance, position, squaredDistance}` for the point of the curve
  nearest to `point`, optionally only between the distances `from` and `to`. Fast enough to call for every texel of a map
  or every frame.

Errors name the entity that has no Spline, with the entities that do.

A spline can also shape the terrain: `terrain.apply_spline` flattens it for a road or carves a river bed, clears the
foliage and paints a layer along the band, and `terrain.remove_spline` gives the ground back
([Terrain under a spline](BIG_WORLDS_TERRAIN.md#terrain-under-a-spline)).
