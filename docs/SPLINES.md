# Splines

A `Spline` is a smooth curve through points. It is the base of roads, rivers, fences, rails and paths, and a
`SplineFollower` moves an entity along one: a train on a loop, a moving platform, a patrolling guard, a camera on a rail.
The maths lives in `fa/scene/spline.h`; everything is deterministic (no clock, no random numbers), so the same points
give the same bits on every platform and a replay stays in sync. The meshes built along a spline (roads, fences, cables,
repeated pieces) are in [modeling/MODELING_SPLINES.md](modeling/MODELING_SPLINES.md).

In the small player of a playable ad (`factoria export --platform playable`) the `Spline` and the `SplineFollower` work as
here (a path in a 2D game), and `spline.info`, `spline.sample` and `spline.nearest` too. The 3D parts are not in it: the
`SplineMesh` and the `SplineJunction` (roads, fences, cables, junctions), `spline.connect`, the buildings and the model
operations behind them, and a Spline that shapes a `Terrain`. The export warns about the components and commands of a project
that use them; the full web player (`--platform web`) has them all.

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

### `spline.connect`

Changes the scene (the rest of this list does not): `spline.connect {splines, point?, maxMove?, cornerRadius?, id?}` moves one end of each of
2 to 6 splines to one point and adds an entity with a `SplineJunction` that names them; the engine then builds the surface and cuts the roads back
(docs/modeling/MODELING_SPLINES.md, "Junctions"). `splines` is a list of ids or names, or of `{"spline", "end": "start" | "end" | "auto"}`;
`auto` (default) takes the end nearest to `point`. Without `point` every end must be named and the point is their mean. An end that is farther
than `maxMove` metres (default 20) from the point is refused, as is a closed spline, one without points, the same end twice, and an end that
already meets another junction; each error says which entry (a JSON pointer), why and what to do, and a wrong name gets "did you mean". Nothing is
changed when a call is refused. Result: `{junction, point, arms: [{spline, end, moved}]}`. Example:
`spline.connect {"splines":[{"spline":"north","end":"end"},"east","west"],"point":[0,0,0]}`. A cable's sag and a collider for every N metres
are options of `SplineMesh` (`cableShape`, `sag`, `collider: "segments"`).

A spline can also shape the terrain: `terrain.apply_spline` flattens it for a road or carves a river bed, clears the
foliage and paints a layer along the band, and `terrain.remove_spline` gives the ground back
([Terrain under a spline](BIG_WORLDS_TERRAIN.md#terrain-under-a-spline)).

### A river

`water.add_river {"spline":"river","depth":2,"flowSpeed":1.5}` makes the whole river from one Spline: a `Water` of shape
`spline` (a sibling entity `river_water`, same parent as the spline) and, when the scene has a Terrain, the bed, carved by
the same code as `terrain.apply_spline` with `mode: "carve"` (so it stays a modifier that follows the spline). The water
surface is at the height of the curve: draw the curve just under the banks. The bed is `depth` metres below it, `falloff`
metres of bank blend into the ground, `layer` paints a Terrain layer along the bed, `width` overrides the spline's width
and `carve: false` makes only the water; `save: true` writes the terrain files. `width` is 0.01 to 100 times the spline's
width (a wrong one is refused at `/width` with the range in metres). Calling it again on the same spline updates the river
and the carve instead of adding a second one, and what you leave out keeps its value: the width (`Water.widthScale` times
`Spline.width`), the depth and the falloff of the bed. `water.sample` over the curve answers `covered` with the current.
The result's `undo` is a list of command lines to run in order: for a new river `scene.destroy` and
`terrain.remove_spline`; for an update the old Water fields and the old bed come back (a bed the spline had before the
call is restored, never removed). See docs.read `outdoors`, "Water".

## A street of buildings

`building.street` lines a Spline with buildings, the way a road gets its houses. Unlike the read commands above it WRITES: model
documents under `assets/models/<parent>/` (baked to `.glb` files) and the scene file you name. Run it once, look at the scene, and run
it again with other numbers: the lots of the earlier run are replaced, never piled up.

`building.street {"scene": "scenes/main.scene.json", "spline": "road", "side": "both", "lotWidth": 12, "lotDepth": 16, "setback": 2,
"gap": 1, "floors": [2, 4], "roofs": ["gabled", "hipped"], "variants": 4, "seed": 7}`

- The lots. Along each `side` (`left`, `right` or `both`, looking in the direction the spline runs) the curve is cut into cells of
  `lotWidth + gap` metres, and a rectangle of `lotWidth` x `lotDepth` metres is centred in each cell, so a spline of length L gets
  `floor(L / (lotWidth + gap))` lots per side. The rectangle lies across the curve at the centre of its cell and starts `setback` metres
  beyond the road's edge, which is half the Spline's `width` there (the widest under the lot, so a road that widens keeps its lots
  clear). `minLength` above 0 adds one narrower lot in the stretch left at the end of an open spline when that stretch is at least that
  long; a closed spline has no such end. The spline must be a 3D one: the lots lie in its x, z plane at the height of the curve.
- Bends. A rectangle is straight, so on the inside of a tight bend neighbouring lots would run into each other, or into the road. A lot
  that overlaps (by more than 2 cm) a lot placed before it, or whose corner, centre or middle of an edge is nearer to the curve (in the x, z
  plane) than 95 % of half the road's width,
  is left out and counted in the result (`lots.skippedOverlap`, `lots.skippedRoad`). The street keeps its rhythm: nothing moves to fill
  the gap. The order is the left side first, each side along the curve, so on a bend the first lot stays and the ones it covers go.
- The buildings. `variants` building documents (1 to 24) are drawn from `seed` like `model.variants` does: `floors` (a number or
  [min, max]), `roofs` (kinds of roof; default gabled and hipped), `roofPitch` ([min, max] degrees) and the blind windows. Each lot takes
  the variant its own seed picks. A building is `margin` metres (default 1) smaller than its lot on every side, with its door on the
  wall that faces the road. `building` holds the settings of `building.generate` that every building shares (`wallThickness`,
  `windowWidth`, `materials`, `wallMaterial`...). The narrower last lot has its own documents (`<parent>_end_v1`...).
- The scene. The entities go under the entity named `parent` (default `<spline name>_street`, also when `parent` is empty): a new one
  placed right after the spline's entity with a copy of its Transform at that moment, so the street is posed where the spline was when
  the command ran; the copy is static, and moving the parent afterwards moves all the lots. Or the existing one, where only the
  children named `<parent id>_l<n>` and `_r<n>` (the lots of an earlier run) are replaced: any other child, such as the contents of a
  level, stays and is listed in `warnings`; its own Transform and components stay too. Each lot is an entity with a Transform (position,
  yaw) and a MeshRenderer of its building's `.glb`; ids are `<parent id>_l<n>` and `_r<n>`. Running the command again with the same
  arguments gives the same scene file; a different `seed`, size or side gives another street under the same parent.
- The files. Each document says which street wrote it (`<scene>#<parent id>`, in its `doc` text). A document of the folder that another
  street wrote, or that building.street did not write, is an error that suggests `folder` (so "Main Road" and "main-road", which share a
  folder name, do not overwrite each other); `overwrite: true` replaces it. When a later run makes fewer documents (fewer `variants`, no
  end lot), the documents of the earlier run stay where they are and the result lists them in `stale` (with their `.glb`): delete them
  by hand if you do not need them.
- Checks. Every argument is checked before anything is written (errors carry a JSON pointer such as `/lotWidth`, and a misspelt spline
  or scene gets "did you mean"); `dryRun: true` reports what would be written and writes nothing. The documents are written first, then
  baked, and the scene last, so a failed bake leaves the scene as it was. The rules about files that already exist (another street's
  documents, a `.glb` that no model document made, without `overwrite`) are checked first and `dryRun` reports them too.
  `seed` is a whole number, and the Spline's `closed` a true or false. `bake: false` skips the bake (the lots then show no mesh until
  `model.bake` runs).

The lots themselves are the pure function `building_lots` (`fa/scene/model_modifiers.h`): the same spline and parameters always give
the same rectangles, each with its centre, yaw (degrees about +Y: the lot's local +Z, the door side, points at the road) and corners.
