# Modeling: meshes along a spline

[Modeling](../MODELING.md) > Modeling: meshes along a spline

## Meshes along a spline

A `SplineMesh` component turns a `Spline` into geometry that lives in the scene: a road, a path, a rail, a wall, a fence, a pipe, a row of
posts, a hanging cable. The mesh is made when the scene runs (in the game and in the editor) and again whenever the spline or the component
is edited, so moving a point in the editor moves the road with its collider. The scene file keeps the spline and the settings, not the
vertices. `SplineMesh` is a 3D mesh component: a player built without 3D meshes (the playable profile) refuses a scene that names it, and without 3D
physics a `collider` is ignored and only the mesh is made.

```json
{"id": "road", "components": {
  "Spline": {"points": [{"position": [0, 0, 0], "mode": "smooth"}, {"position": [40, 0, 10], "mode": "smooth"}], "width": 6},
  "SplineMesh": {"profile": "road", "material": "assets/road.material.json", "vScale": 0.25, "collider": "mesh"}}}
```

Put it on the entity with the `Spline`, or set `spline` to the entity that has it. The mesh is a child of the spline's entity, in the
spline's local space, so moving, turning or scaling that entity carries it. The child is derived data: it is not saved, it is not in the
Hierarchy and it cannot be picked; `scene.save` writes the component only.

### What it makes (`kind`)

| `kind` | What it is | Main fields |
|---|---|---|
| `extrude` (default) | A cross-section swept along the curve. | `profile` (a preset) or `profilePoints`, `closedProfile`, `useWidth`, `caps`, `flipFaces` |
| `repeat` | A model tiled along the curve. | `piece`, `axis`, `repeatMode` (`bend` or `place`), `fit`, `spacing`, `centered`, `seed`, `jitter*` |
| `cable` | Tubes hanging between anchors. | `sag`, `sagIsRatio`, `radius`, `sides`, `segments`, `everyMetres`, `cableShape` |

Every field has a doc string: `factoria call api.components '{}'` lists them with their ranges and defaults.

**Presets of `profile`.** Points are `[x, y]` in metres, x towards the right of the direction of the curve and y up.

| Preset | Shape |
|---|---|
| `road` | A flat ribbon 4 m wide. Follows the spline's width. |
| `path` | A ribbon 2 m wide with soft edges. Follows the spline's width. |
| `rail` | One steel rail, 7 cm wide and 16 cm tall. Two splines 1.435 m apart make a track. |
| `wall` | A solid 40 cm thick and 2.4 m tall. |
| `fence` | A solid board 8 cm thick and 1.2 m tall. |
| `barrier` | A concrete barrier, 60 cm at the foot and 80 cm tall. |
| `kerb` | 20 cm wide and 15 cm tall. |
| `pipe` | A 12-sided tube 30 cm across, lying on the ground. |

`profilePoints` replaces the preset: `[[-2, 0.1], [-1.9, 0], [1.9, 0], [2, 0.1]]` is a road with raised edges. A ribbon (`closedProfile`
false) shows its face on the left of the direction its points are listed, so list a road from left to right. A closed profile is a solid whose
faces look outwards, closed at both ends of an open curve by `caps`. `useWidth` `auto` scales the profile's x by the spline's width at each
point (divided by `referenceWidth`, 4 by default) for `road` and `path`, so a point with its own `width` widens the road there; the height is
never scaled.

**Rings.** `sampling` `adaptive` (default) puts a ring at least every `maxStep` metres and another wherever the curve turns more than
`maxAngleDeg` between two rings; `fixed` puts one every `step` metres. The rings depend only on the curve and these settings, never on the
profile, so a road and its kerb made with the same settings are cut at the same places. A road that would need more than a million vertices is
an error that tells you what to raise or lower. `rangeStart` and `rangeEnd` make only a stretch of the spline (a road between two junctions).

**Repeat.** `piece` is a project-relative `.glb`/`.gltf`, a `*.model.json` or the id of a mesh a script made (`"mesh:3"`). Its length along
`axis` is the length of one piece. `bend` bends every vertex along the curve (rails, walls; give the piece vertices along its length);
`place` puts whole copies at spots (posts, lamps). `fit` `stretch` fills the range with whole pieces; `keepSize` keeps their size and leaves
the rest as a gap (`centered` splits it between the ends). `seed` and the `jitter` fields vary each piece; the same seed gives the same mesh
on every machine, and `jitterYaw` and `jitterScale` need `place`. The piece needs normals, uvs and tangents; a model document and a glTF file
have them.

**Cable.** Each cable hangs between two anchors, the spline's points or one every `everyMetres`. `sag` is how far the lowest point hangs
below the straight line in metres, or a fraction of the span with `sagIsRatio`. `cableShape` is `catenary` (a hanging chain) or `parabola`: the middle of the span hangs exactly `sag` below the chord in both (for a level span that is the lowest point; the catenary is scaled to hang that far). The curves use only `+ - * /`, `sqrt` and the engine's deterministic `cosh`, so two builds are byte-identical.

### Colliders (`collider`)

| Value | What the engine makes |
|---|---|
| `none` (default) | No physics. |
| `mesh` | A static body with a mesh collider of the whole mesh: exact, and a static body only. |
| `pieces` | One static body with a convex collider for each `pieceLength` metres of the spline, as children of the mesh. |
| `segments` | One static body with an exact (concave) mesh collider for each `pieceLength` metres of the spline, as children of the mesh: a road with kerbs, a bridge, a cable. |

At most 64 convex pieces are made: a longer spline gets longer pieces (`pieceLength` is raised). A piece is cut by the distance along the
spline of each triangle's vertices, so a hairpin whose two legs lie close together is cut leg by leg. A repeat or an extrusion gives the
distances exactly; a cable falls back to a search for the nearest point of the curve, which is slower on a long cable and can pick the wrong
leg where the curve doubles back.

`segments` makes at most 128 bodies (a longer spline gets longer segments). Every triangle goes to the segment of the mean distance of its
three vertices, so a triangle is in exactly one. A segment whose triangles did not change in an edit keeps its mesh and is not rebuilt (the
mesh version of the others grows), so editing the end of a long road leaves the rest alone. The physics only looks at the bodies near a
moving body, so many small bodies cost less than one huge mesh. A cable gets its segments the same way (distances by the nearest-point
search, as for `pieces`). There is one collider per N metres (`pieceLength`); one per span of a cable is `pieceLength` set to the span.
Changing `collider` between `pieces` and `segments` removes the bodies of the old kind first.

A scene holds at most 16384 procedural meshes, and at most about 4 million vertices and 24 million indices over all of them: one mesh per `SplineMesh`, two with `mesh`, and one for each convex piece or segment. The error says which of the limits was reached.

### When it is made again

The system looks at every `SplineMesh` each frame and at the start of each fixed step. It makes the mesh again when the entity of the
component or the entity of the spline was edited (`scene.set_component`, `entity.set`, the editor, a script) and the data of the `Spline` or
the `SplineMesh` really differs from the last build: moving the entity or editing another component costs nothing, and a world that does not
change does no work. A C++ caller that writes a `Spline` through a reference calls `World::bump_revision` as for any edit.

The same mesh id is updated (its version grows), so nothing that holds the id breaks and physics keeps its bodies. A build that fails (a
spline with no length, a `piece` that cannot be read, too many vertices) keeps the last good mesh, logs the message once and is not run again
until the entity or the spline is edited. The one exception: when `piece` is a `"mesh:N"` that is not in the store yet (a script makes it
after the scene loaded), the build is tried again as soon as that mesh exists. A `piece` file that changed on disk is read again at the next
rebuild; a change of the file alone does not start one, so touch a field.

**In the editor.** While you drag a point the render mesh follows every change; the colliders are rebuilt at most about five times a second
(every 12 frames, counted in frames, not read from a clock) and once more as soon as the edits stop. In the game the colliders are made with
the mesh.

Removing the component, switching `enabled` off or destroying the spline entity removes the child and its colliders, and the meshes are
released once the entities are gone. Loading another scene removes everything with it.

### Speed

The kernels are plain C++ over the spline's table. A 2 km road (about 2000 vertices, with a mesh collider) is rebuilt in about a
millisecond on a laptop; the runtime test "a loop, a range and a 2 km road" prints the measure for it and for a 2 km wall with convex pieces.

### Baking

A `SplineMesh` is rebuilt every time the scene loads. To ship it as a file (a model with LODs and a collider that no longer depends on
the spline), bake it: the model operation `spline` holds the points of a `Spline` and the settings of a `SplineMesh`, and runs the same
kernels as the live component, so the document gives the live mesh vertex for vertex (a test compares positions, uvs and indices).

```json
{"op": "spline", "id": "road", "points": [{"position": [0, 0, 0], "mode": "smooth"}, {"position": [40, 0, 10], "mode": "smooth"}],
 "width": 6, "profile": "road", "vScale": 0.25}
```

The fields are named like the components' (`points`, `closed`, `space`, `width`, `up` of the `Spline`; `kind`, `profile`, `profilePoints`,
`closedProfile`, `useWidth`, `referenceWidth`, `caps`, `flipFaces`, `piece`, `axis`, `repeatMode`, `fit`, `spacing`, `centered`, `seed`,
`jitter*`, `sag`, `sagIsRatio`, `radius`, `sides`, `segments`, `everyMetres`, `cableShape`, `uScale`, `vScale`, `sampling`, `maxStep`,
`maxAngleDeg`, `step`, `rangeStart`, `rangeEnd` of the `SplineMesh`), and a bad value is reported with its pointer inside the node
(`/nodes/0/profile`) and a "did you mean". `piece` must be a `.glb`, `.gltf` or `*.model.json` file (a `mesh:N` id of a running scene does
not exist in a file). `material`, `texture`, `color`, `castShadows` and `collider` are not in the document: they belong to the
`MeshRenderer` and the collider of the entity.

`spline.bake_mesh {"scene": "scenes/main.scene.json", "entity": "road", "output": "assets/models/road.model.json"}` reads the entity (its id or
name) from the scene file, writes the document and bakes it to `road.glb`. The mesh is in the LOCAL space of the entity with the `Spline`,
because the live mesh is a child of that entity: its own Transform keeps placing it, so the baked model draws where the live one did and
serves a copy of the entity too. An entity with no `SplineMesh`, or whose `Spline` is missing, is an error that says which component to add;
an entity name that is not in the scene suggests the closest one.

- `lods`: 1 to 8 lower-detail levels, made like `model.generate_lods` (`road.lod1.glb`, ... and `road.prefab.json`). A mesh with too few
  triangles makes none, and the result says so.
- `replace`: the entity in the scene file loses its `SplineMesh` and gets a `MeshRenderer` of the `.glb` with the `material`, `texture`,
  `color` and `castShadows` of the `SplineMesh` (and `lods` and `lodMode` when `lods` was asked). It keeps its `Spline`. The scene is
  written last: when the bake fails nothing in the scene changes. A second run finds the entity already drawing the model and changes
  nothing (`alreadyReplaced`). A `SplineMesh` whose `spline` names another entity is not replaced (the mesh is in the space of that
  entity), and a prefab instance is not edited (bake the entity in the prefab). An entity that already has a `MeshRenderer` of another mesh
  is refused (`existing_mesh_renderer`) before anything is written, and a road that a `SplineJunction` trims is refused too
  (`junction_trim`, with the pointer of the arm): the junction would stop trimming the baked model, so bake without `replace` or remove
  the junction first.
- Junctions: without `replace`, a road end that an enabled `SplineJunction` of the same scene file trims is baked trimmed, exactly as the
  live mesh (`rangeStart` and `rangeEnd` of the node carry the trim). A junction inside a prefab instance is not seen.
- `collider`: `"mesh"` (with `replace`) adds a static `RigidBody3D` and a `Collider3D` with shape `mesh` on the baked `.glb`; one the entity
  already has is kept. Without `collider`, a `SplineMesh` whose collider was `mesh` or `segments` gets `mesh` (the result has a note), and
  one whose collider is lost (`pieces`, or `"none"` asked) gets a warning; a body that is not static gets a warning too, since a mesh
  collider only works on a static body. Convex `pieces` colliders are not baked: fit one to the model with `model.game_ready`.
- `dryRun`: checks the document, builds it and returns the vertex and triangle counts; nothing is written, not the document, the `.glb` or
  the scene. `overwrite` replaces an existing document and `.glb`.

### Junctions (`SplineJunction`)

A road that ends where other roads end needs a surface where they meet. A `SplineJunction` is a component on its own entity that names 2 to 6
road ends in `arms`, a JSON array of `{"spline": "<id or name>", "end": "start" | "end", "width": metres?}`. The engine

- builds one flat surface (a mesh under the junction's entity, never saved, in the junction's space) with a rounded corner (`cornerRadius`,
  default 2 m, `cornerSegments` per corner) between each pair of neighbouring roads;
- cuts every `SplineMesh` on the named splines back so it ends where the corner starts, for a road of half width `h` meeting another at the angle
  `phi` this is `h` plus `R / tan(phi / 2)` for a right angle (a T of 6 m roads and radius 2: 5 m), at least `minTrim`; the mesh the road makes
  and its colliders stop there, and a kerb on the same spline is cut too.

The half width of a road is the `width` of the arm, or else the widest of the profiles of every extrude `SplineMesh` on the spline (a kerb
beside a road does not narrow it), or else half the spline width. It is read where the road is cut, not at its end (the junction is
built once with the width at the end, then once more with the width at the cut, so a road that narrows gets a mouth as wide as it is
there). The mouth is symmetric about the spline: a profile that reaches farther to one side gets that larger side on both. The edge
points of the cut end are the same points as the junction's mouth, so the junction and the roads share vertices (at 1e-4
m) and there is no crack. Two roads only make a bend: the inside is rounded and the outside corner is a straight chamfer between the
two mouths (a corner of 180 degrees or more is never rounded). An end belongs to one junction: a second `SplineJunction` that names it
fails and says which junction has it. The ends must be within `maxGap` metres (default 0.5) of one another: `spline.connect` puts them there. Two roads that
leave in the same direction, a road shorter than its cut, or a surface that would have no area are reported with the field to change, and then
the junction has no surface and the roads are not cut. Turn `enabled` off or destroy the junction and the roads are whole again.

`material` and `texture` default to those of the first road's `SplineMesh`; `collider` adds a static mesh collider of the surface. The
junction is made again when a member spline, a member `SplineMesh` or the junction changes. The maths uses `+ - * / sqrt` and the engine's
deterministic trigonometry, so the same input gives the same bytes.

`spline.connect` ("Commands" in [SPLINES.md](../SPLINES.md)) moves the ends to one point and adds the component.
