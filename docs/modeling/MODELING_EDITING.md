# Modeling: editing, UVs and texturing

[Modeling](../MODELING.md) > Modeling: editing, UVs and texturing

## Selections and edits

Some edits work on PART of a surface: push a panel out of a wall, sink a recess, round the rim of a lid, open the top of a box,
move the top faces into another part. For these the document does not name triangles (`face 17`): triangle numbers change as
soon as a box gets more segments or a primitive changes size, and an index that meant "the top" yesterday means "a corner"
today. A **selection is a query by meaning**, written in the node and evaluated on the mesh that reaches it every time the
document is built:

- `extrude_faces`, `inset_faces`, `delete_faces` and `assign_faces` take `faces`, a **face query**;
- `bevel_edges` takes `edges`, an **edge query**;
- `loop_cut` needs no selection: it cuts a ring at a height.

Like a modifier, an edit node WRAPS its `children` (the mesh it works on is the merged mesh of the children), has the common
fields (`id`, `part`, `position`...), and is edited by id. `model.info {}` lists every query with its fields under `selections`;
`model.select` tries one and says what it matched (below). Every query below is checked when the document is read: a wrong
field, an unknown `by`, a box with `min` above `max` or a zero direction is an error with its JSON pointer and a fix, with "did
you mean" for names.

### Face queries

A query is an object with `by` and the fields that `by` takes.

| `by` | Chooses | Fields (default) |
|---|---|---|
| `normal` | faces pointing in a direction | `direction` (`top`, `bottom`, `front`, `back`, `left`, `right`, or `[x, y, z]`), `tolerance` (30 degrees), `space` |
| `part` | faces of a part (`""`: nodes with no part) | `part`, or `parts` (a list) |
| `top` / `bottom` | the highest / lowest faces along an axis | `axis` (`y`), `within` (0.01% of the extent), `of` (look only among the faces this query chooses), `space` |
| `box` | faces inside an axis-aligned box | `min`, `max`, `contain` (`center`; `all`, `any`), `space` |
| `sphere` | faces inside a ball | `center`, `radius`, `contain`, `space` |
| `halfspace` | faces on one side of a plane | `point`, `normal` (the side that is chosen), `contain`, `space` |
| `all` | every face | |
| `and` / `or` | faces that all / any of the queries in `of` choose | `of` (a list) |
| `not` | every face that `of` does not choose | `of` |
| `grow` / `shrink` | the faces plus (minus) the ring of neighbours that share an edge | `of`, `steps` (1) |

Directions and distances are in the space of the edit node's children (before the node's own `position`, `rotation` and `scale`):
a box 1 m wide is [-0.5, 0.5] whatever the node does. `"space": "model"` measures in the model's space instead, through the
transforms of this node and of the groups above it (a `normal` query with `"direction": "top"` and `"space": "model"` picks the
faces that point up in the finished model even when the group they are in is tilted). `top` / `bottom` choose by the position of the
faces, not by where they point, so they find the cap of a cylinder and the top row of a wall; `normal` finds every face that points
that way.

### Edge queries

| `by` | Chooses | Fields (default) |
|---|---|---|
| `border` | the edges around a group of faces (a chosen face on one side only) | `faces` (a face query) |
| `sharp` | edges where the two faces turn by more than an angle | `angle` (30), `faces` (only edges that touch these faces) |
| `between_parts` | the seam where one part meets another | `a`, `b` (both: that seam; one: every seam of that part; none: all seams) |
| `loop` | the edges in the plane perpendicular to an axis at a height | `axis` (`y`), `at` (a coordinate) or `ratio` (0 to 1 of the extent along the axis; 0.5), `tolerance`, `space` |
| `all`, `and`, `or`, `not` | as for faces | |

### The edits

| Op | What it does | Fields (default) |
|---|---|---|
| `extrude_faces` | Pushes the chosen faces out of the surface and joins them with walls. | `faces`, `distance` (0.1; negative sinks them), `direction` (the average of the faces' normals around each vertex), `newPart`, `newMaterial` |
| `inset_faces` | Shrinks the chosen faces inside their border and fills the gap with a ring of faces; with a `depth` the ring slopes up or down to the inner faces. | `faces`, `thickness` (0.05), `depth` (0; raises or sinks the inner faces), `newPart`, `newMaterial` |
| `loop_cut` | Splits every face the plane crosses along a ring of edges; the shape does not change. | `axis` (`y`), `at` or `ratio` or `count` (evenly spaced cuts, 1 to 64) |
| `bevel_edges` | Rounds or chamfers only the chosen edges (like `bevel`, which does every sharp edge). | `edges`, `width` (0.05), `segments` (2), `roundness` (1) |
| `delete_faces` | Removes the chosen faces; the hole is left open. | `faces` |
| `assign_faces` | Moves the chosen faces to another part and/or material without changing the shape. | `faces`, `toPart`, `toMaterial` (at least one) |
| `hair_cards` | Grows hair cards over the chosen faces (see "Hair cards" below); the children stay. | `region` (a face query), `guides`, `density` (200), `width` (0.02), `widthTip` (0.005), `segments` (4), `clump` (0.3), `jitter` (0.3), `seed`, `newPart` (`hair`), `newMaterial` |

**Parts are kept.** Every face keeps the part of the face it came from. The walls of an extrusion and the ring of an inset
are new faces: they take `newPart` / `newMaterial` (a part name of your choice, or a key of `materials`) or, left out, the
part of the face they grew from. An extrusion gives its moved faces and its walls the same new part (the thing that was pushed
out), an inset gives only the ring. `loop_cut` splits a face and both halves keep its part. `assign_faces` is how an existing
surface changes part, and it is what lets `between_parts` find a seam.

**Stable when the model changes.** The query, not the result, is stored. With a `box` of `segments` [1, 1, 1] or [8, 8, 8],
`{"by": "normal", "direction": "top"}` chooses the faces of the top (2 or 128 triangles) and the extrusion moves exactly those;
change the box's `size` and `loop_cut` with `ratio` stays at the same fraction of the height. Nothing refers to triangle numbers,
and the result depends only on the geometry, so building twice gives the same bytes.

**Empty selections teach.** A query that matches nothing does not fail the build (a parametric model should survive a tweak
upstream): the edit leaves the mesh as it is and a warning says why: which part names exist and the closest one ("did you mean"),
how many degrees the closest face is from the direction, the bounds the mesh spans when a box or sphere missed, the nearest height
for a `loop`. An edit that cannot be built is an error that says how to fix it: an inset wider than the faces ("the most these faces
allow is about 0.21"), a result with more than a million triangles.

### Trying a selection: `model.select`

`model.select {path, node, faces | edges}` evaluates the document up to the node (its id or JSON pointer) and runs the query on
the mesh that node receives: the merged children of a group or modifier, or the mesh a primitive made. It answers how many faces
(or edges) matched out of how many, their area (or length), their bounds and how many belong to each part, or the warning above.
Without `faces` / `edges` it uses the node's own selection, so it tells what an edit node will edit. `model.info` lists the same
numbers for every edit node under `measurements.edits`.

```
factoria call model.select '{"path":"assets/models/crate.model.json","node":"body","faces":{"by":"normal","direction":"top"}}'
{"select": "faces", "matched": 2, "total": 12, "area": 1.0, "bounds": {"min": [-0.5, 0.5, -0.5], "max": [0.5, 0.5, 0.5], ...},
 "parts": [{"part": "body", "count": 2}]}
```

### Examples

A raised button on the top of a crate. The inset frames the top (its ring is the part `frame`, the inner faces stay `body`),
then only the inner top faces, the ones that point up and are still `body`, are pushed out as the part `button`:

```json
{
  "format": "factoria.model/1",
  "doc": "A crate with a button raised from its top.",
  "nodes": [
    {"op": "extrude_faces", "id": "button", "distance": 0.1, "newPart": "button",
     "faces": {"by": "and", "of": [{"by": "normal", "direction": "top"}, {"by": "part", "part": "body"}]},
     "children": [
       {"op": "inset_faces", "id": "frame", "thickness": 0.15, "newPart": "frame",
        "faces": {"by": "normal", "direction": "top"},
        "children": [{"op": "box", "id": "crate", "size": [1, 0.4, 1], "part": "body"}]}]}
  ]
}
```

A lid with a rounded rim. The top faces move to the part `lid`; the seam between the lid and the body is found by meaning and
only it is bevelled:

```json
{
  "format": "factoria.model/1",
  "doc": "A box whose lid has a bevelled rim.",
  "nodes": [
    {"op": "bevel_edges", "id": "rim", "width": 0.04, "edges": {"by": "between_parts", "a": "lid", "b": "body"},
     "children": [
       {"op": "assign_faces", "id": "lid", "toPart": "lid", "faces": {"by": "normal", "direction": "top"},
        "children": [{"op": "box", "size": [1, 0.5, 1], "part": "body"}]}]}
  ]
}
```

A belt round a barrel. `loop_cut` makes two rings at a third and two thirds of the height; the faces between them are chosen by
a box and pushed out along their normals:

```json
{
  "format": "factoria.model/1",
  "doc": "A drum with a raised belt.",
  "nodes": [
    {"op": "extrude_faces", "id": "belt", "distance": 0.04, "newPart": "belt",
     "faces": {"by": "box", "min": [-1, -0.17, -1], "max": [1, 0.17, 1], "contain": "all"},
     "children": [{"op": "loop_cut", "id": "rings", "count": 2, "children": [{"op": "cylinder", "radius": 0.4, "height": 1, "part": "drum"}]}]}
  ]
}
```

A recess in a panel. `inset_faces` with a negative `depth` sinks the inner faces; the ring between the border and them slopes
down to the new depth, so it is a tray with sloped sides (the ring takes the part `recess`):

```json
{
  "format": "factoria.model/1",
  "doc": "A panel with a recess.",
  "nodes": [
    {"op": "inset_faces", "id": "recess", "thickness": 0.1, "depth": -0.05, "newPart": "recess",
     "faces": {"by": "and", "of": [{"by": "normal", "direction": "front"}, {"by": "box", "min": [-1, -1, 0], "max": [1, 1, 1], "contain": "all"}]},
     "children": [{"op": "box", "size": [1, 1, 0.1], "part": "panel"}]}
  ]
}
```

Limits: an edit works on the triangles it is given, so a selection can only be as fine as the mesh (give the primitive more
`segments`, or `loop_cut`, to get a face of the size you want). `extrude_faces` moves the vertices along the average of the
selected normals, so on a curved selection the walls are not exactly `distance` thick; a negative `distance` on the whole outer
surface of a solid (every top face of a box, with no inset first) leaves the old side faces in place and gives a surface that
overlaps itself: sink a region with `inset_faces` first (a rim stays). `bevel_edges` leaves flat, open or shared edges alone and says so.

## UVs

The primitives' own UVs (see "UV coordinates") are fine for a texture that repeats on a box, but they overlap between parts and
differ in scale from one primitive to the next. A `uv` section on the document gives the WHOLE model new UVs, made after every node
(modifiers, booleans and `sdf` included; an `sdf` result gets them in place of its default box projection):

```json
{"format": "factoria.model/1",
 "uv": {"method": "unwrap", "texelsPerUnit": 256, "parts": {"wheel": {"method": "cylinder", "axis": "x"}}},
 "nodes": [...]}
```

`factoria call model.uv '{"path":"assets/models/cart.model.json","set":{"method":"unwrap"}}'` writes the section, bakes the `.glb`,
measures the result and returns a picture of the layout (the texture square with every triangle at its UVs, a colour per part,
mirrored triangles red). `model.uv {path}` alone only measures (a document with no `uv` section is measured on its primitives' own
UVs). `set` merges into the section (a field set to null is removed, `parts` merges part by part), `replace: true` puts `set` in
place of the section, `clear: true` removes it. The whole document is checked first; a mistake returns every issue with its JSON
pointer and writes nothing.

| Field | Meaning |
|---|---|
| `layout` | `"atlas"` (default): every piece is packed into one 0..1 square, a texture painted for this model. `"tile"`: world-scale UVs that continue across the whole model and repeat (a seamless texture); nothing is cut or packed, the default method is `box`, and `unwrap` and `hidden` are errors. |
| `method` | `"unwrap"` (atlas default), `"hidden"` (seams where they are seen least), `"box"` (tile default), `"cylinder"`, `"sphere"` or `"planar"`. See below. |
| `axis` | `"x"`, `"y"` (default) or `"z"`: the axis of a cylinder or sphere, the direction a `planar` projection looks along. |
| `texelsPerUnit` | Texels per metre of surface. Left out: the project's `assets.json` `style.texelsPerUnit`, else 128. 1 to 16384. |
| `textureSize` | Side of the square texture in texels, 16 to 4096. 0 (default): the smallest power of two the pieces fit in. A fixed size they do not fit at the density lowers the density for the whole model, and the report says so. For `tile` it is the size of the texture that repeats (0: 1024); one repeat is `textureSize / texelsPerUnit` metres. |
| `padding` | Empty texels kept around each piece of an atlas, 0 to 32 (default 2), so filtering and mipmaps do not bleed one piece into the next. |
| `seams` | `unwrap` only: `"few"` cuts the surface into fewer, bigger pieces (fewer seams, more risk of stretch), `"many"` into more, smaller ones; `"balanced"` (default) is in between. It does not promise less stretch: read `stretch` in the report. |
| `rotate` | Atlas: the packer may turn pieces by 90 degrees to fill the texture. Default: true when every part is unwrapped, false when a part is projected, so a texture drawn on a projected part stays upright. A turned piece also reads mirrored in the picture: bakes and layers are not affected, but lettering drawn there by hand in an image editor reads backwards. Set `false` to keep every piece readable. Not used when a part is `hidden`: nothing is turned by the packer then (if it is set to true, a warning names those parts). |
| `parts` | `{part name: {method, axis, texelsPerUnit}}`: override those three for one part. The part `""` is the nodes that name no part. A name that is not a part of the model is a warning with "did you mean". |
| `cuts` | `hidden` only: a list of edge queries (see "Selections") that must be cut, e.g. `[{"by": "sharp", "angle": 60}]`. At most 64. |
| `keep` | `hidden` only: a list of edge queries to leave whole. The method avoids them, but where a piece has to be split to lie flat the split may still take some, and a warning says how many. An edge chosen by both `cuts` and `keep` is an error. |

**Methods.** `unwrap` is xatlas (vendored, MIT): it cuts the surface into charts that flatten with little stretch and packs
them. A part is unwrapped on its own, so a seam never crosses from one part to another.

`hidden` is the engine's own, for a model whose seams matter. It prefers to cut along the edges that are seen least (the
visibility of "Seam in sight" below) and along folds and inner corners, and it prefers cuts on faces that look down. It
flattens each piece itself and cuts again where a piece stretches too much. A piece that unfolds (the faces of a box, the
side of a cylinder) comes out without stretch. Triangles that make a quad are not cut across their diagonal unless `cuts`
asks for it, and a piece that is a regular grid of quads is laid out straight. It leaves no mirrored triangle and no piece
lying over itself or another. A cut that does not separate anything in a piece that already lies flat leaves both sides
together, so it is not a seam.

A flat piece longer than the side of the texture the model is expected to take is cut in two when it is a thin strip or
leaves much of its box empty (never across an edge of `keep`), so one long piece does not double the texture: a box of one
metre at 128 texels per metre comes out as two pieces in a 512 texture, not as its 4 m net in a 1024 one.

`hidden` takes meshes of up to 250,000 triangles; a bigger one, or a part that takes too many tries to flatten, is unwrapped
with `unwrap` instead and a warning says so. The command that runs it waits for it: in a release build on a laptop about half
a second for 5,000 triangles, up to 2 s for 50,000 and 3 s for 200,000 on clean surfaces; rough, folded ones take longer, and a debug build several times that. It does not
change `unwrap`, which is still the default, or the lightmap UVs.

The projections give a texture that reads upright and not mirrored when the surface is seen from outside:

- `box`: each face goes on the axis plane it looks at most. One piece per run of connected faces on the same plane. Faces that look up or down put -Z at the top of the image.
- `cylinder`: around `axis`, `u` is the distance along the circle at the part's mean radius (the radius of the sides, not of the caps), `v` the height. The seam is on the -e1 side (-Z for `y`, -Y for `x`, -X for `z`). Faces that look along the axis (the caps) are projected flat.
- `sphere`: longitude and latitude around `axis`, `v` from the +axis pole (0) to the opposite one. A triangle that contains a pole can come out mirrored (it is a pole: the whole top row of the texture is one point); the report counts them in `flippedTriangles`.
- `planar`: everything along `axis`. On a closed shape the near and far side overlap, and the report warns about it. Use it for a flat panel or a decal.

**Density.** Every piece is scaled so that a metre of surface is `texelsPerUnit` texels (per part when a part gives its own), so a
texture has the same detail on the door and on the roof. The report measures it: `texelsPerMeter` (mean, min, max, also per part).
An `unwrap` keeps the metric; a projection stretches only where the shape departs from its projection.

**What the report says.** `model.uv` returns, and `model.info`/`model.create`/`model.edit` carry under `measurements.uv`:
`layout`, `textureSize`, `texelsPerUnit` (asked) and `texelsPerUnitUsed` (reached), `triangles`, `charts`, `seams` (`edges` and
`length` in metres), `seamInSight` (how much of those seams is seen, below), `surfaceArea`, `texelsPerMeter`, `stretch` (the ratio of the largest to the smallest scale of the map, 1 =
none, 2 = twice as long one way: mean by area and worst triangle), `flippedTriangles` (mirrored against the rest of their chart:
a texture reads backwards there), `utilization` (share of the texture covered), `overlap` (share of the covered texels that two
triangles share; a texture painted there shows on both), `outsideTriangles`, `parts` and `warnings`. `project.validate` repeats the
warnings of a document with a `uv` section, so a model that smears is found without asking.

**Seam in sight.** A seam under a paw or inside a crevice matters less than one across a face. `seamInSight` weighs each seam
edge by how much of it can be seen from outside the model: from just above each side of the edge, rays go towards a fixed set of
128 directions, and the side's visibility is the share of them that leave the model (those that look straight out of the surface
weigh more than grazing ones). `length` is the sum of each edge's length times its visibility, in metres, `share` is that divided
by `seams.length` (0 to 1; 0 with no seams) and `directions` is how many were used: fewer, down to 16, when there are so many
seam edges that 128 would take more than 2 million rays. Only the model itself hides a seam (not the floor it stands on or
another model), in the shape the document gives it; a surface is seen from the side it faces (a `doubleSided` material does not
count), so the inside of a closed room is not seen. It is ray casting on one core: on a recent laptop about 0.02 s for 5,000
triangles with 240 seam edges, 0.1 s for 50,000 with 840 and 0.4 s for 200,000 with 1,500; more seam edges cost more. Past
about 125,000 seam edges the 16 directions are the least it uses, and the rays grow with the seams (about 16 per edge).

**Style and staleness.** When the section gives no `texelsPerUnit` the project's `style.texelsPerUnit` is used, and the recipe
records it: change the style and the `.glb` is stale (`assets.regenerate` builds it again). The `uv` section is part of the
document, so changing it makes the `.glb` stale like any other edit.

**For code.** `fa/scene/model_uv.h` (`model_uv_apply`, `model_uv_measure`) works on any `ModelMesh` and the part of each triangle,
not only on documents. The result is the same triangles in the same order with vertices split along the seams. It is single
threaded and deterministic: the same mesh and settings give the same UVs on every platform.

## Parts, materials and vertex colours

A **part** is a labelled piece of the model. A node with `part` gives that name to itself and to every node below it that
does not name another one. The baked mesh has one submesh (one glTF primitive) per part and material pair, in the order they
are first used, and the primitive carries the part name in its `extras.part`, so a game finds "the door" and "the knob" in
the `.glb`. `model.info` and `model.bake` list the parts with their triangles and bounding boxes. A node with no part belongs
to the part named `""`.

`material` names an entry of the document's `materials`; a node without one (and none above it) uses the default material. A
reference to a name that is not in `materials` is an error that lists the names that are.

`color` writes vertex colours (`COLOR_0`), which a viewer multiplies with the material's colour. When only some nodes have a
colour, the vertices of the others are white. A `vertexColors` section colours whole parts from a palette instead, and a `texturing` section bakes the colours, textures and wear into a texture: see "Texturing".

## Texturing

A model can carry its colour in three ways, and a document may use them together:

- **Vertex colours from a palette** (`vertexColors`): no texture at all, a low-poly look. Colours are written into the mesh while the document is evaluated.
- **A baked texture** (`texturing`): the CPU paints the model's colour into the UV atlas of the `uv` section: material colours and tiling textures (projected triplanar), the vertex colours, baked ambient occlusion, wear, dirt, dust and drips generated from masks of the model, and decals. The result is a layered image document (`*.image.json`, see docs/IMAGES.md) next to the model that you can open and paint on, and its PNG is the model's texture in the `.glb` and in every LOD.
- **A texture through the primitives' uvs** (`material.texture` with the default `mapping: "uv"`, no `texturing` section): the `.glb` references the image and the game draws it. Nothing is baked.

Everything in this section is CPU, deterministic (a fixed low-discrepancy sequence for the rays, a hash of the position for the noise; no clock, no `rand()`) and needs no program besides FactorIA. `model.texture`, `model.decal`, `model.palette` and `model.bake_maps` are the commands.

### Materials with a tiling texture

A material takes the usual `color`, `texture` (a project image, for instance an `assets.generate_texture` output) and these fields for a baked texture:

| Field | Meaning |
|---|---|
| `mapping` | `"triplanar"`: the texture is projected along the three axes and blended by the surface normal, and baked into the atlas. `"uv"`: it goes through the model's uvs and the `.glb` references the image. Default: `"triplanar"` when the document has a `texturing` section, else `"uv"`. A document with `texturing` refuses `"uv"` on a material with a texture (the atlas would have two textures); remove `texturing` or use triplanar. |
| `textureScale` | Metres one repeat of the texture covers (0.001 to 1000, default 1). A texture of bricks that should be 20 cm wide gets `0.2`. Scale is in metres, so the same texture has the same size on a small part and a large one. |
| `textureOffset` | `[x, y, z]` metres the texture is shifted by. |
| `sharpness` | 1 (soft) to 16 (almost a hard edge), default 4: how fast the three projections hand over to each other where the surface turns. |
| `tint` | A colour multiplying the texture and the material colour in the bake. |
| `textureRect` | Mapping `"uv"`: `[x, y, w, h]`, the part of `texture` (an atlas) the material uses, as fractions of the picture from its top-left. The bake maps the uvs of the material's submeshes into it. `foliage.pack_atlas` writes it. Not used with a `texturing` section. |

A material with no texture bakes its `color`. A triplanar texture has no seams on the model (the projection is in model space) and does not need the surface to be unwrapped well; the atlas only decides where it is stored.

### Vertex colours: `vertexColors`

```json
{"format": "factoria.model/1",
 "vertexColors": {"palette": ["#8c5a3c", "#d9c7a0", "#3f6b3a"], "flat": true, "variation": 0.06, "seed": 7,
                  "color": 1,
                  "parts": {"roof": {"color": 0}, "bush": {"gradient": {"from": 2, "to": "#a8d070", "axis": "y"}}}},
 "nodes": [ ... ]}
```

| Field | Meaning |
|---|---|
| `palette` | `"style"` (the `style.palette` of the project's `assets.json`) or a list of colours (`"#rrggbb"`, `"#rrggbbaa"` or `[r, g, b, a]` from 0 to 1). |
| `snap` | With a palette every colour moves to the nearest colour of the palette (default true). |
| `color` | The colour of the parts that have no entry: a colour, or the position (an integer) of a palette colour. |
| `parts` | By part name (`""` for nodes with no part): `color` or a `gradient` `{axis, from, to, via?, range?}` along a model axis (`range` in metres; default the part's own extent), and its own `variation`. A name that is not a part of the model is a warning. |
| `flat` | One colour per triangle: vertices are split so colours do not blend (the faceted low-poly look). The triangles keep their order and parts. |
| `variation`, `seed` | Brightness changes by up to this much (0 to 0.5) either way per triangle (flat) or vertex, chosen by a hash of the triangle and the seed. |

The colours multiply the colours the nodes already have and the material colour. They go into the `.glb` as `COLOR_0` unless the document also has a `texturing` section with `vertexColors: "bake"` (the default), when they are painted into the texture and left out of the mesh; `"keep"` leaves them on the mesh too. With `palette: "style"` the recipe records the palette, so a bake is stale when the style's palette changes. `model.palette` edits the section and returns the report (triangles coloured, distinct colours, vertices before and after) and a picture of the palette.

### The `texturing` section

```json
{"format": "factoria.model/1",
 "materials": {"wood": {"color": "#ffffff", "texture": "assets/textures/wood.png", "textureScale": 0.5}},
 "uv": {"method": "unwrap", "textureSize": 1024},
 "texturing": {"ao": true,
               "maps": {"write": ["curvature"]},
               "fills": [{"name": "moss", "material": "assets/materials/moss.material.json",
                          "channels": ["base", "roughness"], "mask": {"mask": "up", "noise": 0.5}}],
               "wear": [{"mask": "edges", "color": "#d9d2c0"}, {"mask": "cavity", "color": "#2a2018", "amount": 0.6},
                        {"preset": "dust", "seed": 3}],
               "layerMasks": [{"layer": "paint", "mask": "position", "range": [0, 0.3], "invert": true}],
               "decals": [{"name": "label", "image": "assets/textures/label.png", "position": [0, 0.2, 0.5], "normal": "front", "size": [0.4, 0.25]}]},
 "nodes": [ ... ]}
```

The section needs a `uv` section with layout `atlas` (`model.texture` adds `{"method": "unwrap"}` when there is none and reports `uvAdded`). The whole model is stored in one atlas.

| Field | Meaning |
|---|---|
| `size` | Side of the texture, 16 to 4096. 0 (default): the size the `uv` section made the atlas for. |
| `bleed` | Texels the colours are spread beyond each piece, against seams in mipmaps (0 to 32; default the uv `padding`). |
| `vertexColors` | `"bake"` (default) or `"keep"`, see above. |
| `background` | The colour of the texels no triangle covers (default mid grey). |
| `document` | The image document the layers are written to (default `<model>.texture.image.json` next to the model). |
| `ao` | `true` or `{strength, parts}`: bake ambient occlusion and multiply it in (`strength` 0 to 1, default 0.7; `parts` darkens only those). |
| `maps` | How the maps are measured: `samples` (rays per texel, 4 to 256, default 16), `distance` (metres an occluder may be away; 0 = 15% of the model's diagonal), `thicknessDistance` (0 = 50%), `edgeAngle` (degrees, default 20), `edgeWidth` (metres of the band along an edge; 0 = 3% of the diagonal) and `write`: the maps also kept as PNGs next to the model (`<name>.ao.png`, `.curvature.png`, `.thickness.png`, `.position.png`, `.normal.png`). |
| `fills` | A list of node graph materials painted over the surface (below). |
| `wear` | A list of generators (below). |
| `layerMasks` | A list of masks over painted layers (below). |
| `decals` | A list of decals (below). |

**The maps** are pictures the size of the atlas. `ao`: 1 (white) is open, lower is occluded by the rest of the model. `curvature`: 0.5 is flat, lighter is a convex edge, darker a concave corner (an edge counts when the surface turns by at least `edgeAngle`). `thickness`: the distance from the surface to the inside of the opposite surface, up to `thicknessDistance`; darker is thinner, an open surface is white. `position` holds x, y and z in red, green and blue, each from 0 to 1 over the model's bounds, and `normal` the direction the surface faces as `n * 0.5 + 0.5`. `model.bake_maps` measures them without writing anything, so you can choose thresholds first (ao, curvature and thickness unless `maps` names others); its `bounds` are the metres a position reads against.

**Masks** say where something goes. `mask` is one of:

| `mask` | High where | Its own fields |
|---|---|---|
| `edges` (default) | Along convex sharp edges, for chipped paint. | `width` |
| `cavity` | Concave corners and occluded places, for dirt. | `width` |
| `ao` | Wherever there is occlusion. | |
| `thickness` | The shell is thin. | |
| `position` | A gradient along an axis of the model: 0 at one end, 1 at the other. | `axis` (`x`, `y` or `z`; default `y`), `range` (`[from, to]` in metres, where the mask is 0 and 1; default the model's bounds, low to high; `[1, 0]` is strongest at the bottom) |
| `up` | The surface faces `direction`, the more the closer. | `direction` (`[x, y, z]`, default `[0, 1, 0]`) |
| `drips` | Streaks that run down: seeds spread by area over the steep surfaces walk down the mesh from triangle to triangle, up to `length`, and stop sooner where the surface is flat, faces down, ends or turns up again. | `count` (1 to 128, default 24), `length` (metres of the longest, default 35% of the model's height and at least 5% of its diagonal; each is half to all of it), `width` (metres, default 2% of the diagonal, at most 10%) |

Every mask also takes `threshold` (the mask below this is nothing, 0.1), `noise` and `noiseScale` (how much noise, 0 to 1, breaks the mask up and how big its features are in metres), `seed` (the noise pattern, and where the drips start), `upBias` (-1 to 1: more on surfaces that look up, or down), `amount`, `parts` and a `name` for the report. The model's y is up, for `up`, `drips` and `upBias`.

**Wear** (`wear`) is a list of generators: each paints a `color` over the base colour where its mask is high (`amount` is the opacity at the strongest, 0.8; the default colour is light for `edges`, `thickness` and `up`, dark for the others). With `roughness`, `metal` or `height` (0 to 1) it paints that value on the channel too, as `model.paint` would (see "Painting"): `height` 0.5 is flat, less is a dent, more is a layer on top. A colour with alpha 0 (`"#00000000"`) leaves the colour alone and only drives the channels. Entries are composited in order.

A `preset` fills in the mask and what it paints; the entry's own fields win over it:

| `preset` | Mask and look | Channels |
|---|---|---|
| `edge_wear` | `edges`, pale chips broken by fine noise. | `roughness` 0.4, `height` 0.45 (add `"metal": 1` for bare steel) |
| `dust` | `up`, a warm grey film on what faces up. | `roughness` 0.95, `metal` 0, `height` 0.55 |
| `cavity_dirt` | `cavity`, dark grime in corners. | `roughness` 0.9, `metal` 0 |
| `drips` | `drips`, brown streaks. | `roughness` 0.3, `metal` 0, `height` 0.55 |

**Layer masks** (`layerMasks`) put one of these masks on a layer you painted: `{"layer": "rust", "mask": "up"}` shows the layer `rust` only on top, on the base colour and on every channel it is painted on. `invert` shows it everywhere else; `amount` is 1 by default; `parts` limits where it shows. A `preset` gives its mask settings only. The mask is measured again at every bake, so it follows a change of shape, and the pixels you painted are not touched. The bake writes `<name>.mask_1.png`, `.mask_2.png`, ... (white shows) and adds each to the layer as an image-document mask, beside any mask of your own. A layer that is not there yet is a warning, and gets its mask when it is added.

**Fill layers** (`fills`, at most 8) paint a material made of nodes (docs/SHADERS.md, "Node graphs") over the surface, under the wear and the decals, later entries over earlier ones. `material` is a project `.material.json` of kind `mesh` with a `graph`; `params` sets its params (`{"amount": 0.7, "tint": "#3d5a20"}`); `name` (default `fill1`, `fill2`, ...) names the layer `model: fill <name>`; `channels` says what it paints: `base` (default, from `albedo`), `roughness`, `metal` and `emission`, each on that channel of "Painting" (the graph has to set the output field of every channel listed, or the bake stops; a field it sets and `channels` leaves out is a warning). The graph's `alpha` is the opacity of the layer at each texel, times `opacity`. `parts` limits it to some parts, and `mask` takes the fields of a layer mask (`{"mask": "up"}`, a `preset`, `invert`); without it the fill covers everything. The bake writes `<name>.fill_1_base.png`, `.fill_1_roughness.png`, ...

The graph is computed on the processor, for every texel at every bake: `uv` is the atlas uv (tile it with the node's `tiling`), `position.world` and `normal.world` are the model's own space (metres, y up), and `vertex.color` is the mesh's. So the noise looks like the noise of the shader, it is not equal to it bit for bit. The values go into the picture as the graph computes them, which is what the material looks like in a scene with `colorSpace` `"gamma"` (the default); in a `"linear"` scene the shader reads its numbers as linear light (docs/SHADERS.md, "Color space"), so the painted colours come out darker than the material there. A picture holds 0 to 1: a stronger emission or colour is cut to 1, with a warning. Nodes that need the camera, the clock, a sprite or a post pass (`time`, `position.view`, `view.dir`, `parallax`, `sprite.*`, `post.*`) stop the bake with an error that names the node; `flow` and `fresnel` work when their `time` or `view` input is given a value. The output fields `normal`, `tangentNormal`, `occlusion` and `vertexOffset` are not painted, and the bake says so (there is no `height` channel to fill: use a wear entry or `model.paint`). The material file and the textures its graph reads are inputs of the bake: change one and the model is stale.

**Decals** are pictures projected on the model: `image` (a project PNG or JPG, for instance the PNG of an image document), `position` (the centre, in model space), `normal` (the way the surface it sits on faces: `[x, y, z]`, or `top`, `bottom`, `front`, `back`, `left`, `right`; the picture is projected along the opposite), `size` (metres, `[w, h]` or one number), `rotation` (degrees around the normal), `opacity`, `tint`, `depth` (how far from the plane through `position` the projection reaches, each way; 0: the smaller side of the decal), `maxAngle` (surfaces turned more than this away from `normal` are left alone, 75), `parts` and `faces` (a selection query, see "Selections and edits") to limit where it lands. Transparent pixels of the image stay transparent. `model.decal` adds, replaces and removes them one at a time. The report counts the texels each decal painted: 0 means it missed the surface.

### The texture is an image document

A bake writes the pictures next to the model and composes them in the image document (default `assets/models/crate.texture.image.json` for `crate.model.json`), bottom first:

| Layer | Content |
|---|---|
| `model: base` | The material colours, textures and (with `vertexColors: "bake"`) the vertex colours. |
| `model: fill <name>` | One per fill, in the order of `fills` (also in the document of each other channel the fill paints). |
| `model: decals` | The decals (only when there are some). |
| `model: wear` | The colour the generators paint (only when there are some). |
| `model: occlusion` | The baked occlusion, blend mode `multiply` (only with `ao`). |
| `model: uv` | The edges of the triangles, a colour per part. Hidden. Turn it on to see where to paint. |
| `paint` | A blank layer made by the first bake, yours. |

The PNG of the document (`crate.texture.png`) is what the `.glb` uses as the base colour texture (the material colour becomes white, so the texture is not tinted twice), and so do `crate.lod1.glb` and the other LODs: the uvs of an LOD are the model's, so one picture serves all of them. The document opens in the Image panel and every `image.*` command works on it: `image.info`, `image.layer.add`, `image.paint`, `image.bake`.

**What a re-bake keeps and what it rewrites.** Every model bake rewrites the pictures of the layers named `model: ...` (their files, listed in the recipe as extras of the model) and nothing else. It keeps: every other layer, in its place, with its pixels; the `paint` layer and its `crate.paint.png`; and the settings you gave any layer, including the `model: ...` ones (opacity, blend mode, visibility, masks, position among the layers), because only the `source` of those is renewed. A layer named `model: ...` that this bake does not make (the wear removed from the document) is removed from the document. A generator's `roughness`, `metal` and `height` are a layer `model: wear` at the bottom of that channel's image document (see "Painting"), with its picture `<name>.wear_<channel>.png`; the bake makes the document when there is none. Anything you want to keep, paint on `paint` or on a layer of your own; do not paint on a `model: ...` layer, the next bake replaces its picture.

The pixels you painted are stored at the atlas positions of the moment you painted them. If a later bake changes the layout (another `uv` method, a changed density or size) they keep their pixels and no longer line up with the model; the bake warns ("The uv layout changed since the last bake..." or "The texture is NxN now...") when a layer with content is there. Settle the unwrap before you paint. Changing colours, textures, fills, wear, layer masks, decals or `ao` leaves the layout alone, so what you painted stays aligned.

`model.texture {clear: true}` removes the section. The next bake deletes the layer pictures it made (`.base.png`, `.decals.png`, ... they are extras of the model, removed with it), takes its `model: ...` layers and masks off the image documents and draws them again, and the `.glb` goes back to the material colours. The image documents, your layers and their masks, the PNGs they bake to and `paint.png` stay in the project: they may hold your work. A `model: ...` layer goes whole, with any mask or setting you gave it (the picture of the mask stays on disk): put work you want to keep on layers of your own. Delete them by hand if you do not want them. A picture that one of your layers or masks still uses is kept, with a warning.

A bake never writes over a file that is not the model's. When a file it would make (`crate.normal.png`, a layer picture, a derived map, a LOD) is there and `assets.json` does not say a bake of this model made it, the bake writes nothing and names the file: move or rename it, or pass `overwrite: true`. A `paint.png` that is not blank is never rewritten; a new texture document takes `paint_2.png` instead.

**Staleness.** The recipe of the model records the image document (its hash and the layers it reads), the decal images and the textures of the materials, and the style palette for `vertexColors.palette: "style"`. A change to any of them, or an image document whose picture is not current, makes the model stale for `model.info`, `project.validate` and `assets.regenerate`; the bake then renews the texture and the `.glb`.

**Cost and limits.** The occlusion and thickness maps trace `samples` rays per texel of the atlas, so the time grows with `size` squared times `samples`. A fill evaluates its graph once per texel: `size` squared times the cost of the nodes (a math node 1, a texture or a noise 4 to 6, `noise.fbm` 5 per octave, voronoi and triplanar 12), at most 400 per texel, 256 nodes and 8 fills. At 2048 texels a side on a 10-core laptop, eight fills of a graph at that limit added about 9 s to a bake, and one fill that paints four channels about 4 s, most of it writing its pictures. Use `model.bake_maps` with a small `size` to try values, and bake at the final size once (a model is baked again whenever anything it depends on changes). The atlas holds the whole model in one picture: a model with several textures per part, or a texture per instance, is not possible. Texels that two triangles share (the `overlap` of the report, from projected parts such as `planar`) show what is painted on both. Rays see the model as built: nothing else of the scene occludes it.

## Painting

`model.paint.stroke` paints on the surface of a model: you give points in model space (metres, the space of the document and of `model.info`'s bounds; a `gameReady` origin moves only the `.glb`) and a radius, and every texel whose own point on the surface is that close to the path through them is painted. A stroke therefore crosses the seams of the unwrap without a gap, whatever way the atlas is cut.

```jsonc
{"path": "assets/models/crate.model.json",
 "points": [[-0.3, 0.2, 0.5], [0.3, 0.2, 0.5]], "radius": 0.05, "hardness": 0.8,
 "paint": {"base": "#c03020", "roughness": 0.3, "metal": 1, "height": 0.8, "emission": "#000000"}}
```

| Field | Meaning |
|---|---|
| `paint` | What goes on each channel: `base` and `emission` take a colour, `roughness`, `metal` and `height` a number from 0 to 1 (`height` 0.5 is flat). Name only the channels you want touched. |
| `erase` | Channels to erase on the layer instead: `["base", "height"]`. |
| `points`, `radius` | The path (up to 4096 points) and the brush radius in metres (default 0.05). One point is a dab. |
| `hardness`, `opacity` | The part of the radius at full strength (0 to 1, default 0.5; the edge is always smoothed over a texel) and the strength of the stroke. Each stroke paints over what is there, so two at 0.5 add up. |
| `maxAngle`, `normals` | Faces turned more than `maxAngle` degrees (default 100) from the surface under the path are left alone, so a stroke does not go through a thin wall. `normals`, one per point, replaces the surface read under the path. |
| `mirror` | `"x"`, `"y"`, `"z"` or a list: the reflections through the model's origin are painted too. |
| `stencil` | `{image, position, normal, size, rotation, depth, maxAngle}`: a picture of the project projected like a decal (`normal` defaults to `front`, `depth` to the smaller side of `size`, `maxAngle` to 75). With `points` it shows where the brush passes; with none, all of it is stamped. The colours in `paint` tint it (on the grey channels its brightness is used); with no `paint`, the picture itself goes on `base`. Its transparent pixels paint nothing. |
| `parts`, `faces` | Limit the paint to parts, or to a face query (see "Selections and edits"). |
| `layer` | The layer painted on (default `paint`). |

**Where it is stored.** A model that has no `texturing` section gets one (and `uv` `{"method": "unwrap"}`), as `model.texture` does, and the document is rewritten. The base colour is painted on a layer of the texture's image document (the picture `paint.png`, or `layer_<name>.png`). Every other channel has its own image document, `<name>.roughness.image.json`, `.metal`, `.height` and `.emission`, made the first time you paint on it, with the same size and the same layer names; its pictures are `<name>.<channel>_<layer>.png` and it composes to `<name>.<channel>.png`. They are ordinary image documents: the `image.*` commands work on them, and `model.bake` then brings the `.glb` up to date. A transparent pixel means "the material's own value". A channel's document says `"paintChannel": "<channel>"`: a file of that name that does not is yours, and no model uses, changes or resizes it (painting that channel fails until you move it; `model.paint.info` marks it `foreign`). Only `.png` pictures are painted on: a layer whose `source` is something else is refused.

**What the bake makes of it.** Roughness and metal are packed into `<name>.baked_metalrough.png` (where nothing is painted it keeps each material's `roughness` and `metallic`), the height becomes the normal map `<name>.baked_normal.png` (from black to white is 2% of the model's diagonal) and the emission, over each material's `emissive`, `<name>.baked_emissive.png`. The `.glb` and every LOD draw them. What the generators of `texturing.wear` paint on a channel is in these documents too, under your layers, so what you paint goes over it. A channel with nothing painted on it adds no map, and a model that was never painted on those channels has the same `.glb` bytes as `model.texture` alone makes. One painted and then erased draws the same, but its document stays among the inputs of the recipe the `.glb` carries, so the bytes differ by that. The stroke bakes by itself; a stroke that only changes the base colour of a model that already has its layer rewrites the pictures and leaves the `.glb` as it is, since it references them.

**Layers.** `model.paint.layer {path, op, layer}` with `op` `add` (`index?`, `opacity?`, `blend?`), `remove` (the layer's pictures stay on disk and are listed in `kept`), `order` (`index`, 0 is the bottom of your layers), `opacity`, `blend` (both for every channel, or with `channel` for one the model has something on) or `fill` (`paint` or `erase` over the whole model, or `parts` / `faces`). A layer is one name in every channel, at most 32 of them. `model.paint.info` lists them, the channels, their documents and whether anything is painted.

**What to know.** The answer of a command lists every file it wrote (`files`), and a command that fails puts back what it had changed. Strokes are not stored: what you painted is the pixels. Painted pixels keep their place in the atlas, so settle `uv` and `texturing.size` before painting; a later change of either leaves them out of line with the model, and the bake warns for each channel. No pixel is lost by it: the atlas is the top-left corner of each picture, so a picture larger than the atlas keeps the rest when you paint on it (the command says so) and shows it again with the larger size. A stroke that reaches too much of the model too many times is refused (2,000,000,000 texel visits): use a smaller radius, send it in pieces or use `fill`. A command evaluates the model, and with `uv.method` `unwrap` that unwraps it: on a model with many triangles this is most of the time a first stroke takes. The process (the editor, the MCP server) keeps the last meshes it evaluated (up to 256 MB of them, each source of a model's `morphs` one of them), so the next stroke does not do it again while the document, its knob values, the project's settings and every file the evaluation reads are the same. `factoria call` starts a process per command; a model that reads a `.gltf` or a `.glb` with external buffers is evaluated every time.

## Hair cards

`hair_cards` wraps the scalp (or the fur skin) like the other edits: its `children` are kept as they are and the cards are
added as their own part (`newPart`, default `hair`, so `rig.add_chain` can weight it to a chain of bones). `region` is a face
query on the merged children; the cards grow only on those faces.

- **Where.** `round(area x density)` roots are spread over the region's area (a bigger face gets more) with `seed`; the same
  seed gives the same bytes. The area is measured in the model's space, so `density` is cards per square metre of the finished
  model: the same scalp under a node with `scale` 2 has four times the area and gets four times the cards (`width` and the guides stay in the
  scalp's space and are scaled with it). A count that would not fit the triangle and vertex limits of a model fails and says how low
  `density` can go; a region with no faces gives a warning and no cards.
- **Shape.** `guides` are curves from the root to the tip, in the space of the children. A card bends like the blend of its
  three nearest guides; the shape of a guide is measured from its first point and turned from the surface normal under
  that point to the normal at the card's root. `clump` pulls the card towards the nearest guide alone (more at the tip),
  `jitter` varies its length (up to 25 %), lean and twist.
- **Strip.** `segments` quads from the root to the tip, `width` to `widthTip` wide, facing away from the surface (a strand
  that leaves the surface straight up takes a seeded facing). The normal a guide is turned from is the surface normal at the point
  of the region nearest the guide's root (the vertex normals blended there), so a root on a big face next to a wall takes the face's normal. uv u runs across the card and v from the root (0) to the tip (1).
  The tangent the mesh computes from the uvs runs across the card, not along the strand: use `hairFlowMap` with the generated texture, or `anisotropyRotation` 90 without a flow
  map. A card has one side, so its material needs `doubleSided: true`.
- **Texture.** `make_hair_strand_texture` (fa/scene/hair_strand_texture.h) draws a matching picture: A = strand alpha (strands
  thin and fade towards the tip), RG = the flow direction as `0.5 + 0.5 d` in the shader's frame (x = along the mesh tangent, across the card; y = along the
  bitangent, which points to the root, so towards the tip is y < 0), B = a tone per strand and per clump. Use it as the normal map with
  `hairFlowMap`; `make_hair_strand_color_texture` gives the base colour (grey tone, same alpha), since the strand picture itself would tint the hair.

**What the picture costs.** A strand picture is `textureSize` x `textureSize` x 4 bytes in memory: 256 (the command's default) is
256 KB, 1024 is 4 MB, 2048 (the command's limit) is 16 MB. The command holds two of them at once (the strand picture and the
colour one drawn from it) besides the encoded `.png` files, and the game loads each `.png` as a texture of the same size. The C++
`make_hair_strand_texture` allows 4096 (64 MB a picture). The strands of a card are thin: if they show at a few hundred pixels on
screen, 256 to 512 is enough.

### The command: `model.hair_cards`

`model.hair_cards {path, region, guides, ...}` does the whole recipe in one call, with the same node and fields as above:

On a node that exists, what the call does not give stays as it was: the part, the material name, the material's colour, roughness and
hair factors.

1. It adds the `hair_cards` node (the `scalp` node's id, or everything in the document, becomes its children) or, when a node
   with the id `name` (default `hair`) is already there, changes its fields; `region` and `guides` are required for a new one.
2. It draws the strand pictures with `make_hair_strand_texture` (`strands`, `clumps`, `wobble`, `textureSize`, `seed`) and
   writes the base-colour one as `<model>.<name>.png`, tinted by `color`. The same arguments give the same bytes. A picture
   that exists is replaced only when the material `material` already uses it as its texture (an earlier call made it); any
   other file there, and a `.glb` no model document baked, needs `overwrite: true`.
3. It adds the material `material` (default `name`) to the document: the texture as base colour and alpha, `alphaMode` clip,
   `doubleSided`, and `hair: {strength: 1, rotation: 90}` (the strands of a card run along v). With `flowMap: true` it also
   writes `<model>.<name>_flow.png` and the material says `hair: {flowMap: true}`; the glb carries no normal map, so set the
   MeshRenderer's `normalMap` to that picture; until then the highlight runs across the strands. A later call without `flowMap` keeps
   the mode the material has, and with `flowMap: false` the material stops using the old flow picture and the file stays (a MeshRenderer's `normalMap` or another material may use it; `nextSteps` says it can be deleted). The document is checked and evaluated as
   a whole (a one-point or degenerate guide, `segments` out of range, a region the evaluator refuses, `chains`, `chainSegments`,
   a `from` that is not a bone of the rig) before any file is written.
4. It bakes the model and returns the number of cards, the material and a picture of the cards (`picture: false` skips it).
5. With `rig` (the rig document of this model) it adds a chain of bones for the part with `rig.add_chain` (`chains`, default one per guide
   up to 6, `chainSegments` bones each, from the bone `from`, default `head`), so the part is weighted to those bones and
   the cards follow the guides when a `SpringBones` component runs. A chain of that name the rig already has is kept and baked again.

A material's `hair` object takes `strength`, `shift`, `secondaryShift`, `secondaryColor`, `wrap`, `flowMap` (true: the strand
direction picture is the MeshRenderer's normal map) and `rotation` (degrees, turns the highlight direction).
