# Modeling: shapes

[Modeling](../MODELING.md) > Modeling: shapes

## Primitives

Sizes are in metres. The ranges below are checked: a value out of range is an error with its JSON pointer and the allowed
range. `model.info {}` lists them all with their doc strings and defaults.

| Op | What it makes | Fields (default) |
|---|---|---|
| `box` | A box centred on its origin: X width, Y height, Z depth. | `size` (1: a number or `[x, y, z]`), `segments` (1: subdivisions per axis, a number or `[x, y, z]`) |
| `rounded_box` | A box with rounded edges and corners. | `size`, `radius` (0.1: cut down to half the smallest side), `segments` (4: quads per corner arc; 1 is a bevel) |
| `cylinder` | An upright cylinder (a frustum with `radiusTop`) with flat caps, axis along Y. | `radius` (0.5), `radiusTop` (left out: same as `radius`), `height` (1), `segments` (24), `heightSegments` (1), `capBottom`, `capTop` (true) |
| `cone` | A cone, point up (a frustum when `radiusTop` is above 0). | `radius` (0.5), `radiusTop` (0), `height` (1), `segments` (24), `heightSegments` (1), `cap` (true: the base disc) |
| `sphere` | A UV sphere, poles on Y. | `radius` (0.5), `segments` (24: meridians), `rings` (left out: `segments / 2`) |
| `capsule` | A cylinder with a hemisphere at each end, upright; `height` is tip to tip. | `radius` (0.5), `height` (2, at least twice the radius), `segments` (24), `rings` (8: per hemisphere), `heightSegments` (1) |
| `torus` | A ring lying flat in XZ, its hole along Y. | `radius` (0.5: centre to the middle of the tube), `tube` (0.15, at most `radius`), `segments` (32), `sides` (16) |
| `grid` | A flat rectangle in XZ facing +Y: a floor, water, a cloth. One-sided. | `width` (1, X), `depth` (1, Z), `segments` (1: cells along X and Z, a number or `[x, z]`) |
| `stairs` | A solid staircase. It climbs towards -Z: the lowest step is at +Z. | `steps` (6), `width` (1, X), `height` (1), `depth` (1.5, Z) |
| `arch` | A wall with an arched doorway through it (round top); the doorway goes through along Z. | `width` (2, X), `height` (2.5, Y), `depth` (0.4, Z), `openingWidth` (1, less than `width`), `openingHeight` (1.8, from the bottom edge to the top of the arch, at least half of `openingWidth`, less than `height`), `segments` (12: in the half circle) |
| `pipe` | A tube: a cylinder with a round hole through it, open at both ends. | `radius` (0.5), `innerRadius` (0.4, less than `radius`), `height` (1), `segments` (24) |
| `text` | Text as a solid, from the engine's own font data. The letters stand in the XY plane, readable from +Z; thickness along Z centred on 0; the baseline of the first line at y = 0. Holes (the inside of an O) are cut out. | `text` (required, up to 200 characters, `\n` for lines), `font` (`""` = DejaVu Sans; `builtin:serif`, `builtin:hand`, `builtin:display`, `builtin:blackletter`, `builtin:pixel`; or a project `.ttf`/`.otf`), `size` (1: metres per em), `depth` (0.2), `curveSegments` (6), `anchor` (`middle`; `start`, `end`: where the text sits against the origin along X), `letterSpacing` (0, ems), `lineSpacing` (1) |
| `lathe` | A profile turned about the Y axis (a vase, a chess piece, a column). See "Shapes from a profile". | `profile` (required), `segments` (24), `angle` (360), `cap` (true), `creaseAngle` (40) |
| `sweep` | A closed profile moved along a path (a pipe, a rail, a handle). | `profile`, `path` (required), `smooth`, `pathSegments` (8), `closed`, `scaleStart`, `scaleEnd`, `twist`, `cap`, `creaseAngle` (50) |
| `loft` | A skin through several cross-sections (a hull, a bottle). | `sections` (required), `closed` (true), `smooth` (true), `steps` (4), `cap`, `creaseAngle` (50) |
| `mesh` | A triangle mesh read from a project `.glb`/`.gltf` (`source`): how an imported or generated mesh joins a document so modifiers, selections, `uv` and `gameReady` apply to it. The file is an input of the bake (changing it makes the `.glb` stale). `model.import_clean` writes this node. See "Cleaning an imported mesh". | `source` (required) |
| `group` | No geometry of its own: its `children` (a list of nodes) are placed by the group's transform. | `children` |

Segment and resolution fields trade smoothness for triangles. A model above 200,000 triangles gets a warning (it is heavy
for a game asset); more than the mesh store allows is an error.

### UV coordinates

(0, 0) is the top-left of the image and `v` grows downwards (glTF).

- `box`, `rounded_box`: every face covers the whole 0..1 square; seen from outside, `u` runs left to right and `v` top to bottom.
- `cylinder`, `cone`, `sphere`, `capsule`, `torus`, `pipe`: `u` runs 0 to 1 around the Y axis (the seam is at +Z, `u` grows towards +X); `v` runs along the profile (1 at the bottom, 0 at the top; around the tube for `torus`). The flat caps use a top-down projection of the disc into the 0..1 square.
- `grid`: 0..1 over the whole rectangle; `u` grows along +X and `v` towards -Z.
- `outline`: see "Outlines" below.
- `lathe`: `u` runs 0 to 1 around the Y axis (seam at +Z, `u` grows towards +X); `v` is 1 at the first profile point and 0 at the last, by length along the outline. `sweep`: `u` along the profile, `v` along the path, 0 to 1. `loft`: `u` along the points of a section, `v` along the sections. The caps of all three use the planar projection of their outline.
- `stairs`, `arch`, `text`: the front and back faces use the planar projection of the outline onto its bounding box; the side walls use (distance along the contour / its length, position along Z).

## Shapes from a profile: `lathe`, `sweep`, `loft`

These are primitives (they take `align`) that build a surface from a list of points written in the document.

```json
{"op": "lathe", "id": "vase", "align": "bottom", "segments": 32,
 "profile": [[0, 0], [0.3, 0], [0.4, 0.3], [0.25, 0.7], [0.15, 0.9], [0.2, 1.0]]}
```

- `lathe`: `profile` is `[radius, height]` points (2 to 256, radius 0 or more), walked either way round. It turns through `angle`
  degrees from +Z towards +X. A point at radius 0 is one vertex on the axis. With `cap` true (the default) an end of the outline
  that is off the axis is joined to the axis, so the turned shape is a solid; `cap: false` leaves the ends open (a bowl's rim, a
  pipe). If the last point equals the first the outline is a loop and is turned as it is: that makes a tube with a hole through it.
  A partial `angle` is closed with a flat wall at each end. Corners sharper than `creaseAngle` stay sharp.
- `sweep`: `profile` is a closed `[x, y]` outline (3 to 256 points) drawn in the plane perpendicular to the path, `x` to the right of
  the direction of travel and `y` up. `path` is `[x, y, z]` points (2 to 256). With `smooth` the path is a Catmull-Rom curve
  with `pathSegments` pieces between points, otherwise straight pieces with mitred joints. The frame is rotation-minimising: a path
  with no twist of its own gives a surface with none. `scaleStart`/`scaleEnd` grow or shrink the profile along the path, `twist`
  turns it by that many degrees from end to end, `closed: true` makes the path a loop (3 or more points; the twist is spread so
  the ends meet), `cap` closes an open path with the profile at both ends.
- `loft`: `sections` is a list of cross-sections (2 to 64), each a list of `[x, y, z]` points (2 to 256) with the same number in
  every section: point i of one is joined to point i of the next. `closed` true treats each section as a ring (3 points or more); `smooth` passes a curve through three or more
  sections with `steps` rows between each pair; `cap` closes the first and last section of ring sections.

## Outlines: `outline` and `model.from_outline`

`outline` is a primitive that makes a drawing solid: a closed polygon in the XY plane, with holes, whose surface rises with the
distance from the border. The front faces +Z. A disc becomes an ellipsoid, a star a puffy star; with other profiles it makes
emblems, coins, leaves, blades, cookies and signs.

```json
{"op": "outline", "id": "badge", "thickness": 0.2, "profile": "smooth", "width": 0.08, "back": "flat",
 "points": [[-0.5, 0], [0.5, 0], [0.5, 0.6], [0, 1], [-0.5, 0.6]],
 "holes": [[[-0.1, 0.25], [0.1, 0.25], [0, 0.45]]]}
```

| Field | What it is |
|---|---|
| `points` | `[x, y]` in metres, 3 or more, in order (either way round). The last one joins the first. |
| `holes` | Loops like `points`, inside the outline, not touching it or each other. |
| `thickness` | Front to back where the profile is highest (0.2). With `back: "flat"` all of it is in front of z = 0, else half on each side. |
| `profile` | The height of the front over the distance from the border: `"round"` (default), `"cone"` (straight slopes), `"smooth"` (eases in and out), `"flat"` (a slab with upright sides) or a curve `[[t, h], ...]` of 2 to 16 points, `t` rising from 0 (the border) to 1, `h` from 0 to 1 of the depth. A curve that starts above 0 leaves an upright wall around the border. |
| `back` | `"mirror"` (default), `"flat"` (a plane at z = 0), or a profile of its own: `"round"`, `"cone"`, `"smooth"` or a curve. |
| `width` | The distance from the border at which the profile reaches `t` = 1: a bevel with a level top. Left out, it is the largest distance inside the outline, so the middle is the highest point. |
| `resolution` | Cells along the longest side, 4 to 384 (64). Triangles grow with its square. |

- The corners of the drawing stay sharp and the border lies on the polygon. The mesh is closed and manifold; if parts that
  nearly touch leave a triangle too thin for a model check, the node gets a warning that says so. Front and back use the same
  planar uvs, `u` to the right and `v` down, 0 to 1 along the longest side; a wall uses (distance along the loop, depth) on
  the same scale.
- Limits: 4096 points and 256 holes, a longest side from 1 mm to 1000 m, a thickness of at least a ten-thousandth of it, and at
  most 40,000 points along the border once the edges are cut to the resolution (the error says which `resolution` fits). Edges
  that cross or touch, repeated points and holes that leave the outline are errors that say where. A node may make at most
  1,000,000 triangles, which takes a high resolution with a very long border and a many-point curve: lower `resolution` then.
- No point may be further from (0, 0) than 10 m or 100 times the longest side, whichever is more: draw around the origin and
  place the node with `position`.

A person draws and edits the same node by hand with **Draw** in the editor's Model panel
([Drawing an outline](../editor/EDITOR_MODELING.md#drawing-an-outline)).

`model.from_outline` writes a document with this operation and bakes it. It takes `path`, the node's fields (`profile`, `back`,
`thickness`, `width`, `resolution`), and the outline as `points` (and `holes`) or as `image`, a project picture:

```json
{"path": "assets/models/star.model.json", "image": "assets/art/star.png", "size": 2, "thickness": 0.5}
```

- The picture is traced once; the document keeps the points, so editing the picture later changes nothing until the command
  runs again (with `overwrite: true`).
- The shape is the pixels whose alpha is at least `alphaThreshold` (128). In a picture with no transparency it is the pixels
  that differ from the colour of most of its corners.
- `size` (1, at most 1000) is the metres of the shape's longest side. It is centred in x and stands on y = 0.
- `tolerance` (1) is how far, in pixels, the stored points may lie from the traced edge: raise it for fewer points.
- `shapes: "largest"` (default) takes the biggest separate shape; `"all"` makes one node per shape, up to 64, leaving out
  those thinner than the tolerance or too small at this `size` (under 1 mm, or tiny next to their distance from the middle). The result's
  `trace` says how many were found, used and left out, and `warnings` names a shape that touches the border of the picture.
- `dryRun: true` returns the nodes and writes nothing.

## Buildings: `building`

A primitive (it takes `align`, which only moves it up or down: the footprint keeps its own x and z) that builds a whole building
from its outline seen from above: walls of real thickness with the window and door openings cut through them (with reveals), a
glass pane recessed in every window, a door leaf, window sills, ceilings and a roof. Put the numbers in knobs and the building
re-evaluates when they change; `model.variants` draws other buildings from them. `building.generate` writes such a document for
you (below).

```json
{"op": "building", "id": "house", "footprint": [[0, 0], [10, 0], [10, 6], [0, 6]], "floors": 2, "floorHeight": 3,
 "roof": "gabled", "roofPitch": 35, "windowSpacing": 2.6, "door": 0, "seed": 4}
```

- `footprint`: 3 to 64 `[x, z]` points in metres on the ground (y = 0), in order round the building, clockwise or anticlockwise.
  It must be a simple polygon: an edge that crosses or touches another, a repeated point or a point that doubles back is an error
  at `/footprint` that names the edges. Edge k runs from point k to point k + 1 (the last to the first), numbered as you wrote the
  points whatever the direction. Keep points of 180 degrees (a corner that is not one) out: they give thin triangles in the caps.
- `floors` (1 to 64), `floorHeight` (2.2 to 8 m, floor to floor), `wallThickness` (0.05 to 2 m: too thick for the footprint is an
  error). The ground floor starts with a 0.2 m slab and 0.2 m of ceiling closes the top storey, so the walls are `floors *
  floorHeight` high. `floorSlabs: true` adds a 15 cm slab at every upper floor as a separate closed solid.
- Windows: `windowWidth` (0 for none), `windowHeight`, `sillHeight` above the floor of their storey, `windowSpacing` between centres
  (at least `windowWidth` + 0.2). On every wall the windows form one group centred on it, with 0.3 m of wall left at each corner; a
  wall too short for one has none. The window must fit under the ceiling with 0.25 m to spare: `/windowHeight` gives the window's top and the room there is. A window has a sill (part `trim`). `blindChance` (0 to 1) turns that share of the windows into plain wall with only the
  sill; `seed` picks which ones, from a hash of the seed, the wall and the window, so the same document gives the same building.
- `door`: the footprint edge with the door on the ground floor (default 0; -1 for none), `doorWidth`, `doorHeight` (it starts on a
  5 cm threshold). It is centred on the wall; a window that would touch it is left out. A wall too short for the door is an error.
- `roof`: `flat`, `gabled`, `shed` or `hipped`.
  - `flat`: a slab at the top of the walls with a `parapet` (height in metres, 0 for none) whose coping is part `trim`.
  - `gabled`: two slopes of `roofPitch` degrees (1 to 75) meeting at a ridge over the middle of the longer side. The ridge stands
    `(short side / 2 + roofOverhang) * tan(roofPitch)` above the walls. `roofOverhang` reaches past the walls on every side.
  - `shed`: one slope of `roofPitch` that falls towards the first of the longest walls and rises `2 * (short side / 2 + roofOverhang)
    * tan(roofPitch)` across the building.
  - `hipped`: every wall has its own slope of `roofPitch`; the slopes meet at ridges and hips. It takes ANY footprint (an L, a U, a
    T, a plus, a polygon with notches): the roof is the straight skeleton of the eave outline (the edges move inwards at one speed;
    each slope is the region its edge sweeps), so every slope has the same pitch, a corner that points into the building (a reflex
    corner) makes a valley, and the highest point stands over the widest part of the building. On a rectangle the ridge runs along the
    longer side; a square is a pyramid. `roofOverhang` moves the eave outline outwards on every side, and is an error when it is large
    enough to make the outline fold over itself (the message says to lower it or set it to 0). Two edges that face each other and are
    almost, but not exactly, parallel have no reliable skeleton: the node is refused with a message
    that names the edge, so make them parallel or clearly apart. The skeleton itself is `straight_skeleton` in
    `fa/scene/model_modifiers.h`.
  - Gabled and shed roofs need a rectangle: four square corners, turned any way. Any other footprint (an L, a polygon with more
    corners) gets a flat roof and a warning in the model's `warnings` that says so and suggests `hipped`. Another kind of roof is one
    more function (`roof_flat`, `roof_gabled`, `roof_shed`, `roof_hipped` are the four now) in
    `engine/scene/src/model_building.cpp`, chosen by `BuildingRoof`.
- Parts and material slots: `wall`, `roof`, `window` (the recessed pane), `door` and `trim`. When the node has a `part`, the slots
  are named `<part>_wall` and so on. `material` and `color` on the node apply to all of them; `wallMaterial`, `roofMaterial`,
  `windowMaterial`, `doorMaterial` and `trimMaterial` (keys of `materials`) override one slot.
- UVs are in metres: a wall runs along its own length and down, a floor or a roof along its slope, so a tiling texture keeps its
  scale whatever the size of the building.
- The body (walls, ceilings, a flat roof) is one closed surface, and every pane, the door leaf, sills, floor slabs and a sloped roof
  are closed solids of their own on or in it (`model.info` reports `closed`). Limits: at most 4096 windows (counting blind ones) and the
  model's triangle limit; both are errors that say what to change.

`building.generate {"path": "assets/models/house.model.json", "footprint": [[0,0],[10,0],[10,6],[0,6]], "floors": 2, "roof":
"gabled"}` writes a document with one `building` node and the knobs `floors`, `floorHeight`, `roof`, `roofPitch`, `windowSpacing`
and `seed` (the node refers to them with `{"$knob": ...}`); the other fields and the five `*Material` keys are put on the node, `materials`
works as in `model.create`, and it checks and bakes like it. Then `model.variants {"path": ..., "vary": ["floors", "roof", "seed"]}`
draws a street of different buildings from it.

## Trees: `tree`

A primitive that grows a tree, bush, palm or tuft of grass from a few numbers. The grower is the engine's own, recursive and
deterministic: every random choice comes from a hash of `seed` and the path of the branch (child 3 of child 1 of the trunk), so the
same fields give the same mesh bit for bit on every platform, and changing one branch's count does not shuffle the others.

```json
{"format": "factoria.model/1",
 "materials": {"bark": {"texture": "assets/textures/bark.png"},
               "leaf": {"texture": "assets/textures/leaf.png", "alphaMode": "mask", "doubleSided": true}},
 "nodes": [{"op": "tree", "preset": "oak", "seed": 12, "height": 8, "leaves": {"size": 0.35, "density": 10}}]}
```

`assets.generate_texture` has the `bark` and `leaf` presets (and `grass`) for those two materials.
`tree.create` writes such a document, with knobs, textures, a lower level and a trunk collider, and bakes it (docs/MODELING.md, "Trees").

### What it makes

- **Parts.** `trunk`, `branches` (every level and the twigs), `leaves` and `roots`, after the node's own `part` and an underscore when it
  has one (`oak_trunk`). The bark parts take the material `barkMaterial` names (`""` is the same as leaving it out), else the document's `bark`, else the node's own; the
  leaves take `leaves.material` (`""` too), else `leaf`, else the node's own. A part with no triangles (a bush has no trunk) makes no submesh.
- **Colours.** Every vertex has a colour: bark tinted brown with a little variation per branch (roots darker), leaves green with
  variation per leaf and darker at the attached edge. The vertex colour multiplies the texture.
- **UVs.** Bark: `u` goes round the branch in whole turns, `v` along its length, scaled so a square texture is square at the base of
  every branch. Leaves: the whole `leaf` texture on each card, `v` = 1 at the attached
  edge and 0 at the tip; a frond or a blade maps the texture along its length.
- **Wind data** (`windData` on, the default): `r` grows with the height above the ground (0 at the foot, 1 at the highest vertex,
  smoothly), `g` runs from the base of each branch to its tip and goes on from the weight where the parent was (the trunk's is 0),
  `b` is 0 on wood and on leaves 0.25 at the attached edge of a card (0.2 at the base of a frond or blade) and 1 at the free edge, `a` is a phase from 0 to 1 per branch, shared by its leaves.
  Roots have all four at 0 (the part under the ground does not move). See [Wind data](../MODELING.md#wind-data).
- **Counts.** `evaluate_model` returns, in `ModelBuild.trees`, the branches, twigs, roots, leaves and triangles of every enabled `tree`
  node. `fa::model_tree_estimate` gives the same numbers from the fields alone, without growing anything.

### The growth

The trunk is a tube along a curve: `segments` pieces, `sides` sides round, tapering from `trunkRadius` to `trunkRadius * (1 -
trunkTaper)`, with a flare at the foot and a little random bend (and a constant lean for the palm). A branch of level 0 starts on the
trunk, a branch of level 1 on a branch of level 0 and so on (up to 4 levels, then the `children` twigs). For each level:

| Field | What it does |
|---|---|
| `count` | Branches of this level on each parent. The trunk's branches are spread along the part of it the preset gives, in a spiral (the golden angle), so none line up. |
| `angle` | Degrees from the direction of the parent at the place it forks (a little random per branch). |
| `length` | Fraction of the parent's length. On the trunk it also follows the crown: round for an oak (short at both ends), conical for a conifer (long at the bottom). |
| `radius` | Fraction of the parent's radius where the branch starts. |
| `curl` | Degrees of random bend at every piece. |
| `gravity` | -1 to 1. At every piece the direction is pulled towards down (or up when negative), more towards the tip: a branch droops in proportion to its length. |
| `lightPull` | 0 to 1. The same towards +Y (the sky): the branch turns up as it grows. |
| `children` | Twigs that fork near the tip of each branch of the level. They are the thin branches that carry the leaves. |

A branch gets about as many pieces as `segments` allows by level (6/8, 4/8, 3/8, 3/8 of `segments`, at least 2) and fewer sides than the trunk
(`sides` minus 2 per level, at least 3); twigs have 2 pieces and 3 sides. Roots (`rootCount`) are short branches that leave the foot of the
trunk sideways and bend down (`gravity` 0.9) over `rootSpread` metres; they are the part `roots` and lie partly below y = 0.

### Leaves

`leaves.mode` `cards` makes quads for the `leaf` texture: two crossed quads per leaf (`cross` true, 8 vertices, 4 triangles) or one
(`cross` false, 4 vertices, 2 triangles: give the leaf material `doubleSided: true`). `mesh` makes a small folded leaf (5 vertices, 4
triangles, the whole texture mapped on it). `none` makes no leaves. `size` is the side of a card or the length of a leaf mesh in metres.

Leaves grow on the twigs of every level that has `children`, else on the branches of the LAST level (a tree with `levels` of 3 and no
`children` has its leaves on the level 2 branches). A thin branch gets `ceil(density * its length)` leaves (at least 1), the last at its tip.
That number uses the length the level's fractions give, not the final length of a bent, random branch, so the count is known before
anything is grown. `leaves.count` above 0 keeps at most that many leaves in all, evenly over every branch (the others are left out
deterministically). A tree with `levels` empty has no leaves.

`leaves.cut` is RESERVED: `{"budget": 8, "alpha": 0.5}` is what the command that cuts the cards to the outline of the leaf texture's alpha
(`budget` vertices at most per card, `alpha` the threshold) will read. Here it is only checked (`budget` 4 to 64, `alpha` 0 to 1) and kept
in the document; the mesh does not change.

### Presets

| `preset` | Height | Shape |
|---|---|---|
| `oak` | 6 m | A broad trunk with a flare and 5 roots; 7 branches on the trunk that spread at 55 degrees (rounded crown), 5 on each of those, 4 on each of those, with 3 twigs on each of the last that carry the leaves (cards, 12 per metre). About 18000 triangles. |
| `conifer` | 9 m | An excurrent trunk (it reaches the top) that tapers to a point. Whorls: 14 rings of 5 branches each at 80 degrees that droop (`gravity` 0.45), the lower ones longest (a cone), 3 short drooping branches on each carrying the needle cards (5 per metre). About 19000 triangles. `levels[0].count` is the branches PER WHORL; the whorls (1.6 per metre of `height`) are the preset's. |
| `palm` | 7 m | A bare trunk leaning 30 degrees, with a ring scar every 0.35 m (the radius alternates) and 14 fronds: arched ribbons 2.4 m long that leave the top and droop. `levels` and `roots` do not apply (`rootCount` still can); `leaves.size` is the frond's length and `leaves.density * 0.6` the fronds (so 24 gives 14). About 800 triangles. |
| `bush` | 1.2 m | No trunk: `levels[0]` are the stems that start at the ground within a small disc (10 of them, 30 degrees from vertical, `length` is a fraction of `height`), `levels[1]` the branches on them; 3 twigs on each of those carry the leaves. About 6900 triangles. |
| `dead` | 5 m | The oak's skeleton without leaves: a trunk broken off at 88% of its height, and about 45% of the branches broken short with a slanted splinter at the end. 3 levels. The default `leaves.mode` is `none`; give another to add leaves anyway. About 3200 triangles. |
| `grass` | 0.5 m | A tuft of 36 curved blades (`leaves.density`), each a ribbon of 4 pieces that leans out and bends over, 0.55 to 1 times `height` long and `leaves.size` (0.04 m) wide at the base, darker at the root. No trunk, branches or roots, so `levels` and `rootCount` do not apply, and `leaves.mode` `none` is an error. About 250 triangles. |

A field you give wins over the preset's; `model.info {}` lists every field with its range and default.

### Limits and problems

The numbers are checked from the fields alone, before anything is grown, and a document that would pass a limit is refused with the field
to lower, at its JSON pointer: more than 50000 leaves (`/nodes/0/leaves/density`), more than 20000 branches, twigs and roots together (the
`count` of the level that passes it, `/nodes/0/levels/2/count`: the branches multiply from level to level) and a mesh over 1048576 vertices
(`/nodes/0/leaves/count` or `/nodes/0/segments`). Also reported: a `leaves.material` or `barkMaterial` that is not in `materials`, a `leaves.cut`
out of range and every wrong nested field (`/nodes/0/levels/1/angle`). Knobs work in every field, nested ones too
(`"angle": {"$knob": "spread"}`), so `model.variants` makes a forest from one document.

LODs: `model.generate_lods` decimates triangles and does that badly to cards. Bake a tree's lower levels from the same document with a knob that
lowers `leaves.density` (or `leaves.count`) and `segments`, and with `leaves.mode` `none` for the farthest one, instead of decimating.

## Mesh along a spline: `spline`

A primitive that makes what a `SplineMesh` component makes (a profile swept along a curve, a piece repeated along it, or cables) from the
points and settings it holds, so a model can ship the mesh without the live component. `spline.bake_mesh` writes it from an entity of a
scene; the fields, the local space and the options are in [Modeling: meshes along a spline](MODELING_SPLINES.md), "Baking".

`building.street` makes the street itself: it takes the lots that `building_lots` lays along a Spline (docs/SPLINES.md, "A street of
buildings"), draws the variants, writes and bakes one document per variant and puts one entity per lot in the scene.

## Modifiers

A modifier is a node that takes the mesh of its `children`, changes it and passes the result up, with the node's own transform
applied last. Modifiers WRAP their children rather than stacking on a node: to bevel then mirror a box you write
`mirror > bevel > box`, which reads in the order the work is done, a modifier can wrap a group or another modifier, `model.edit`
addresses every step by id, and a node's `enabled: false` switches the whole step off. (A modifier stack as a list on the node would
need a second kind of ordering next to the tree.) The children are merged into one mesh first, in document order, with their own
transforms, parts, materials and colours; the modifier keeps those (see "Modifiers and parts"). `align` is for primitives only.

Every modifier is a catalogue entry: `model.info {}` lists its fields with range, default and doc string, the schema knows them,
and a wrong value is an error with the JSON pointer and a fix. A modifier with nothing to work on gives a warning, not an error.

| Op | What it does | Fields (default) |
|---|---|---|
| `boolean` | Union, difference or intersection of closed solids. | `mode` (`union`; `difference`, `intersection`) |
| `mirror` | Adds the mirror image across a plane. | `axis` (`x`), `offset` (0), `merge` (true), `mergeDistance` (0.001) |
| `array` | Repeats the children along a step. | `count` (2, up to 4096), `offset` ([1,0,0]), `relative` (false), `stepRotation`, `stepScale`, `merge` (false), `mergeDistance` |
| `radial_array` | Repeats the children round an axis. | `count` (6, up to 1024), `axis` (`y`), `angle` (360), `center`, `faceCenter` (true), `merge`, `mergeDistance` |
| `bevel` | Rounds or chamfers sharp edges. | `width` (0.05), `segments` (2, 1 to 16), `angle` (30), `roundness` (1) |
| `subdivide` | Catmull-Clark subdivision. | `levels` (1 to 4), `creaseAngle` (180) |
| `solidify` | Gives a surface thickness, or hollows a solid. | `thickness` (0.05), `offset` (-1), `even` (true) |
| `bend` | Bends along an axis into an arc. | `axis` (`y`), `angle` (90), `direction` (0), `from`, `to` |
| `twist` | Twists about an axis. | `axis`, `angle` (90), `from`, `to` |
| `taper` | Scales the cross-section along an axis. | `axis`, `startScale` (1), `endScale` (0.5), `from`, `to` |
| `noise` | Roughens with seeded value noise. | `amplitude` (0.05), `frequency` (3), `octaves` (1 to 6), `seed` (0), `alongNormal` (true) |
| `smooth` | Laplacian or Taubin smoothing. | `iterations` (4), `factor` (0.5), `taubin` (true), `lockBoundary` (true), `sharpAngle` (180) |
| `weld` | Joins vertices closer than a distance. | `distance` (0.001) |
| `shade` | Flat, smooth or angle-based shading. | `mode` (`auto`; `flat`, `smooth`), `angle` (30) |

One small example of each (the children are written short; any nodes will do):

```json
{"op": "mirror", "axis": "x", "children": [{"op": "box", "size": [1, 1, 1], "position": [0.8, 0, 0]}]}
```
Two boxes, one each side of x = 0. With `merge` the vertices within `mergeDistance` of the plane lie exactly on it and are joined to
their copy, so a half face with a seam at the plane becomes one surface. The mirrored copy is turned so its faces still point out.

```json
{"op": "array", "count": 5, "offset": [1.2, 0, 0], "children": [{"op": "box", "size": [1, 1, 1]}]}
```
Five boxes in a row. `relative: true` takes `offset` in sizes of the children's bounding box (`[1, 0, 0]` puts them edge to edge);
`stepRotation` and `stepScale` are applied per copy, so `{"stepRotation": [0, 15, 0], "offset": [0, 0.2, 0]}` is a spiral staircase.

```json
{"op": "radial_array", "count": 8, "axis": "y", "children": [{"op": "box", "size": [0.1, 0.1, 1], "position": [0, 0, 0.5]}]}
```
Eight spokes round Y. `angle` below 360 spreads them over an arc (the first at 0, the last at `angle`); `faceCenter: false` moves the copies
without turning them.

```json
{"op": "bevel", "width": 0.04, "segments": 3, "children": [{"op": "box", "size": [1, 0.5, 1]}]}
```
Every edge whose faces turn by more than `angle` degrees becomes a strip of `segments` rows; big faces stay flat, the strips are shaded
smooth (`roundness` 0: straight rows, flat). A `width` too big for the faces is an error that says how wide it can be. An edge that ends
inside a smooth surface, or at a vertex that is not a clean manifold corner, is left sharp.

```json
{"op": "subdivide", "levels": 2, "creaseAngle": 60, "children": [{"op": "box", "size": [1, 1, 1]}]}
```
Catmull-Clark: each level multiplies the faces by 4 and rounds the shape. Edges whose faces turn by more than `creaseAngle` (and open
borders) are kept sharp (180: nothing is). Two triangles that make a flat quad are treated as that quad.

```json
{"op": "solidify", "thickness": 0.04, "children": [{"op": "grid", "width": 2, "depth": 2, "segments": 8}]}
```
A slab with walls along the open edges. On a closed solid it adds an inverted inner surface, making a hollow shell. `offset` -1 grows
the wall against the normals, 1 along them, 0 centred.

```json
{"op": "boolean", "mode": "difference", "children": [
  {"op": "box", "size": [2, 2, 2], "part": "block"},
  {"op": "cylinder", "radius": 0.5, "height": 3, "rotation": [90, 0, 0], "part": "hole"}]}
```
A block with a round hole through it. `union` joins all the children, `difference` takes the first enabled child and removes all the
others, `intersection` keeps what all share. Each child (a group counts as one) is an operand with its own transform, and every
operand must be a closed solid with its faces out: an open one (a `grid`, a `cone` without `cap`) is an error that names the operand by
JSON pointer and says how to fix it. Touching and coplanar faces work. The faces a difference cuts inside the first operand take the part
and material of the operand that cut them. Booleans use the vendored Manifold library (external/manifold, Apache-2.0), run on one
thread and give the same result every time; the operands together may have at most 400000 triangles.

```json
{"op": "bend", "axis": "y", "angle": 90, "children": [{"op": "box", "size": [0.3, 2, 0.3], "segments": [1, 16, 1]}]}
```
The part between `from` and `to` (default: the model's own extent along the axis) curves through `angle` degrees about a centre
on the side of `direction` (0 degrees bends towards +Z for `axis` y, towards +Y for x, towards +X for z; 90 degrees towards the next axis in that cycle). Beyond `from` and `to` the model continues straight. A box with one segment along the axis only tilts:
split it with `segments`.

```json
{"op": "twist", "axis": "y", "angle": 180, "children": [{"op": "box", "size": [0.4, 2, 0.4], "segments": [1, 24, 1]}]}
```
Turns each slice about the axis by a share of `angle` that grows from `from` to `to`.

```json
{"op": "taper", "axis": "y", "startScale": 1, "endScale": 0.2, "children": [{"op": "box", "size": [1, 3, 1], "segments": [1, 8, 1]}]}
```
Scales the cross-section from `startScale` at `from` to `endScale` at `to` (a tower that narrows; `endScale` 0 pinches to a point).

```json
{"op": "noise", "amplitude": 0.06, "frequency": 4, "octaves": 3, "seed": 7, "children": [{"op": "sphere", "radius": 0.5, "segments": 48}]}
```
Rock. A vertex moves along its normal by value noise of its own position, so a seam moves the same way on both sides and the surface
stays closed. The same `seed` always gives the same rock; the noise is made with integer hashes, not `rand()`.

```json
{"op": "smooth", "iterations": 6, "children": [{"op": "noise", "children": [{"op": "sphere", "segments": 48}]}]}
```
Moves each vertex towards the average of its neighbours; with `taubin` a second, opposite step keeps the shape from shrinking (it
may still move the extremes slightly past the original bounds). `sharpAngle` 60 keeps the corners of a box in place;
`lockBoundary` keeps the vertices of an open edge.

```json
{"op": "weld", "distance": 0.002, "children": [{"op": "box", "position": [-0.5005, 0, 0]}, {"op": "box", "position": [0.5005, 0, 0]}]}
```
Moves vertices closer than `distance` to their common centre and joins them; triangles that collapse are dropped. It closes
hairline gaps between pieces made to touch (two boxes welded face to face stay two shells that share a seam; use `boolean` `union` to fuse solids).

```json
{"op": "shade", "mode": "auto", "angle": 40, "children": [{"op": "rounded_box", "size": [1, 1, 1], "radius": 0.2}]}
```
`flat`: every face has its own normal (cut gem, low poly). `smooth`: normals are averaged over shared vertices (a ball). `auto`:
corners join only where the faces turn by less than `angle`, so a box stays sharp and a rounded edge is smooth. It changes normals only.
The modifiers that move vertices recompute the normals of the result in the same spirit (hard edges stay hard).

### Modifiers and parts

Parts, materials, colours and UVs follow the triangles through a modifier: a triangle made from a source triangle keeps its part,
material, colour and (interpolated) UV, so a later edit by meaning ("everything of part `handle`") still finds it after a mirror,
bevel or subdivision. The exceptions are the faces that did not exist before: the walls `solidify` adds take the part of the surface
they grow from, each half of the strip a `bevel` adds takes the part of the face it is next to, and a boolean's cut faces take the part of the cutter
(above). `part`, `material` and `color` given on the modifier node itself are inherited by the children that name none, like on a group.

### Limits of modifiers

- A node's result may have at most 1,000,000 triangles (400,000 across the operands of one boolean). Every modifier that can grow the
  mesh (`array`, `radial_array`, `mirror`, `subdivide`, `bevel`, `solidify`, `boolean`) checks before it builds and the error says
  what to lower (`count`, `levels`, `segments` of the children).
- Booleans refuse open surfaces and inside-out solids (a node with a negative `scale` on one axis is mirrored, which turns a solid inside
  out for a boolean: use `mirror`), and name the operand.
- Everything is deterministic: no `rand()`, no wall clock, noise from integer hashes, trigonometry from `fa::det`, booleans single-threaded. The
  same document gives the same mesh bytes.

## Organic shapes: `sdf`

Booleans and modifiers work on triangles; a creature, a rock or a tree is easier to say as a SOLID: "a body, a head melted into it, an
ear cut out". An `sdf` node says exactly that. Its `children` are signed-distance shapes, joined in order, and the engine turns
the solid into a triangle mesh. The result is an ordinary mesh node: `align` and the transform place it, a modifier can wrap it
(`mirror`, `subdivide`, `bend`...) and a `boolean` can take it as an operand.

| Node | What it is |
|---|---|
| `sdf` | The mesh of its children. `quality` or `voxelSize`, `targetTriangles` or `maxError`, the noise fields and `strata`. |
| `sdf_sphere` | `radius`. |
| `sdf_capsule` | `radius`, `radiusTop` (left out: the same, a capsule; otherwise a round cone), `height` tip to tip, along Y. |
| `sdf_ellipsoid` | `radii` [x, y, z]. |
| `sdf_box` | `size`, `round` (radius of the rounded edges). |
| `sdf_cylinder` | `radius`, `height`, `round`. |
| `sdf_cone` | `radius` (base), `radiusTop` (0: a point), `height`; point up. |
| `sdf_torus` | `radius` of the ring, `tube`; the hole is along Y. |
| `sdf_group` | Several of the above treated as one (they can hold more groups), with `mirror`. |

Every shape and group has the common fields (`position`, `rotation`, `scale`, `part`, `material`, `color`, `enabled`, `id`) and two
that say how it joins the shapes BEFORE it in the same list: `blend` (`union`, the default; `subtract`, cut it out of what is there;
`intersect`, keep what both have) and `smooth` (metres, 0 is a hard edge). The first shape of a list starts the solid and its `blend`
is ignored. A group is placed by its own transform, evaluates its children in order as a solid of their own and then joins the
shapes before it as one more shape: put a cut inside a group to cut only that group (the mushroom's cap below), or in the `sdf` to cut
everything before it. `mirror` (`x`, `y` or `z`) repeats the group on the other side of the plane through its origin: model the left
side, write the right for free (the shapes should sit on the positive side: what is on the negative side of the plane is left out and
replaced by the mirror image of the positive side). A shape or group is only valid inside an `sdf`, and an `sdf` holds nothing else: to mix a triangle primitive with an sdf,
put both under a `boolean` or a `group` outside it.

`smooth` is the quadratic smooth minimum: two surfaces closer than `smooth` melt into each other, a union fills the crease between a body and a leg, a
subtraction rounds the rim of the cut. It lowers the distance by at most a quarter of `smooth`, which is how far a smooth union can bulge past the hard one.

### What decides a triangle's part and colour

The meshed surface keeps what the shapes said. A triangle belongs to the `part` and `material` of the shape that OWNS its centre: far from any
join that is the nearest shape; inside a smooth blend it is the one with the larger share of the blend (the nearer one, by the same
numbers the blend uses); on the walls of a subtraction it is the CUTTER (the same rule as `boolean`'s `difference`: the cut faces take
the part of the cutter). A vertex takes the `color` at its position and melts it across a blend by the same shares, so a head
blended into a body fades from the head's colour to the body's. Shapes without a `color` give white to a model that has
coloured shapes elsewhere in the same `sdf`. The decimation keeps the borders between parts where they are, so a part never loses its edge
(`model.info` lists the triangles of every part).

### Meshing, resolution and cost

The field is sampled on a regular grid; `voxelSize` is the size of a cell in metres, and when it is left out `quality` picks the
number of cells along the longest side of the shape: `draft` 40, `normal` 96 (default), `fine` 160, `ultra` 200. A feature thinner
than a cell can vanish, and a shape with nothing left (everything subtracted away) gives a warning and no triangles.

The grid is cut into tetrahedra (marching tetrahedra) and every vertex is placed on the zero of the field along a cell edge. This is the
choice of method: surface nets and dual contouring put one vertex per cell and need rules for the cells where two opposite corners
are inside; a thin part or a tight blend through such a cell leaves a pinched vertex or an edge with four triangles, and a later
`boolean` or `bevel` refuses the mesh. Marching tetrahedra has no ambiguous case, so the surface is a closed manifold whatever the shapes do, and
nothing downstream has to repair it. Sharp edges of a box are rounded to about a cell, which suits organic shapes (a box wanted sharp is
a `box` primitive). It makes many thin triangles; the decimation below removes them.

Decimation (`targetTriangles`, `maxError`) is a quadric error metric: it collapses the edge whose collapse changes the surface least, and
keeps the surface closed and manifold (it refuses a collapse that would open it, flip a triangle or merge two parts' borders).
`targetTriangles` stops at about that many triangles; `maxError` (metres, the root mean square distance of the new vertex from the planes
it replaced) stops when the cheapest collapse costs more. With neither, the limit is a quarter of a cell; with only `targetTriangles` there is no error limit,
so ask for what the shape needs. `maxError` 0 with no `targetTriangles` turns decimation off (the creature below then has about 98,000 triangles instead of 3,000).

A request that would sample more than 12 million points, or evaluate more than 300 million (points x shapes), is refused before it runs, with the
voxel size that fits. The cost grows with the cube of the resolution: halving `voxelSize` is 8 times the samples.

`noiseAmplitude` (metres), `noiseFrequency` (features per metre), `noiseOctaves` and `noiseSeed` add seeded value noise to the field: the
surface moves along its normal by up to about the amplitude. It is for rock, bark and hide; the same seed gives the same rock on every
platform. Normals are the gradient of the whole field, noise included, so the result is smooth without a `shade` node. UV coordinates are a box
projection, one unit per metre, with vertices split where the projection changes axis.

### Strata

`strata` makes a rock out of layers. It is a list of layers from the bottom up; each is an object with `height` (the top of the layer in
metres, in the sdf's own space, every top above the one before; the last layer goes on upwards), `color` (default white), `hardness` (0 to 1,
default 0.5) and `erosion` (0 to 1, default 0.5). `strataAxis` (`y` by default, or `x`, `z`) says which way the layers stack and
`strataDepth` (metres, default 0.08) how far a fully soft layer is worn back.

A layer is worn back by `erosion * (1 - hardness) * strataDepth`: a soft layer between two hard ones retreats and the hard layer above it
overhangs as a ledge, the way sandstone weathers. The layer colour goes into the vertex colours (multiplying the colours of the shapes), so a
material with a white `color` shows the bands. The wear is added to the field as a function of the height alone, with a smooth step over a band centred on the boundary where two
layers meet, a fifth of the thinner layer wide (a tenth on each side; 0.1 m wide when both are open ended), so the mesh is as closed and as deterministic as without strata; a 2 to 6 layers rock needs no more cells
than the same rock without them. The pointer of a problem is the layer's own, for example `/nodes/0/strata/2/height` ("not above the layer before
it") or `/nodes/0/strata/1/hardnes` (with "did you mean").

### Rocks and rock sets

`rock.create_set {path, kinds?, count?, seed?, sizes?, weights?, texture?, bake?, dryRun?, overwrite?}` writes a family of rocks for a `Foliage`.
`kinds` are `boulder` (1 to 2.2 m, 1500 triangles, strata), `stone` (0.3 to 0.7 m, 600 triangles, strata) and `gravel` (5 to 15 cm, 160 triangles, the
`pebbles` texture of `assets.generate_texture`, written once to `<path>/pebbles.png`). Each kind is one kit (an `sdf` of two or three lumps with
noise): width, height, depth, roughness, noise seed and wear are knobs, and the `count` rocks of the kind are knob values drawn from `seed` with
the logic of `model.variants` (the same seed, the same rocks). It writes `<path>/<kind>_<n>.model.json`, bakes `<kind>_<n>.glb` and
`<kind>_<n>.lod1.glb` (the LOD1 name a `Foliage` draws beyond `lodDistance`), with the origin at the middle of the base. The result lists the
rocks and `meshes`: `[{mesh, weight}]`, the list of a `ScatterRule` (at most 16 rocks in all; weights boulder 1, stone 3, gravel 6 unless `weights`
says otherwise). `sizes` is `{kind: [min, max]}`, the longest side in metres; `sizes` and `weights` may only name kinds that `kinds`
lists (another is an error at `/sizes/<kind>` or `/weights/<kind>`). The bake also writes `<kind>_<n>.prefab.json` for each rock (a MeshRenderer with
the LODs and the collider; named in the result). Without `overwrite` a leftover `.model.json`, `.glb`, `.lod1.glb` or `.prefab.json` is an error before
anything is written; with it they are replaced and so is `<path>/pebbles.png` (`textureWritten` says whether it was made now), so keep a picture you painted
there under another name. `texture: false` leaves the gravel plain and writes no `pebbles.png`. The documents are ordinary kits: change a knob or a layer with `model.edit`.

```json
{"path": "assets/models/rocks", "kinds": ["boulder", "stone", "gravel"], "count": 3, "seed": 5}
```

### Cliffs

`cliff` is a generator (like `spline`) that builds a wall of rock along a polyline: `points` (2 to 64 points, `[x, y, z]`), `height` (6 m), `depth` (2 m) and
`sink` (0.5 m, how far the wall goes below the line). It is one `sdf` box per segment, each tilted to follow the slope of its segment, joined with
`smooth` (0.5) and rounded by `round` (0.3), so `noiseAmplitude`, `noiseFrequency`, `noiseOctaves`, `noiseSeed`, `voxelSize` (0.25 m),
`targetTriangles`, `maxError` and the strata fields `strata`, `strataAxis` and `strataDepth` work as in `sdf` ("Strata", "Meshing, resolution
and cost"). The heights of the layers count from the lowest point of the wall along the strata axis, so the same layers cover a wall that climbs.
The mesh is closed and the same bytes come out of the same document.

The mesher's limits (12 million sample points, 300 million evaluations) are checked when the document is read: a long, high wall with a small
`voxelSize` is a problem at `/nodes/N/voxelSize` that says how many points it would sample and which `voxelSize` fits. Other problems name their
own pointer: `/points/K` (two points in the same place), `/round` (more than half the depth, or of the height with the sink), `/strata/K/height`.

`rock.cliff {scene, path, spline | terrain, edge?, inset?, height?, depth?, step?, seed?, strata?, entity?, collider?, voxelSize?, bake?, place?, dryRun?, overwrite?}`
reads the line from the scene: the `Spline` entity named by `spline` (in world space, one point every `step` metres, 4 by default) or the border of
the `Terrain3D` named by `terrain` (`edge` is `north`, `east`, `south`, `west` or `all`, `inset` metres inside, `height` is the wall's height above
the terrain). More than 64 points raise `step` and say so in `warnings`. It writes the `.model.json` (material `rock`, five layers of strata
unless `strata` is false, a `gameReady` LOD1), bakes it and adds an entity at the first point with a `MeshRenderer`, a static `RigidBody3D` and a
mesh `Collider3D` (`collider: false` leaves the collider out, `place: false` leaves the scene alone and returns `position` for `scene.*`).

```json
{"scene": "scenes/main.scene.json", "path": "assets/models/ridge.model.json", "spline": "Ridge", "height": 8, "depth": 3}
```

### Examples

Each was checked with `model.info` (all `valid`, `closed` with no boundary or non-manifold edge, no warnings). The numbers are what the
current engine returns; the times are CPU seconds of `factoria call model.info` in a Release build on an Apple M-series laptop,
process start (0.07 s) included.

**A small creature** (7 shapes in 6 parts, 2212 vertices, 3000 triangles, 0.3 s). The ears, legs and eyes are groups with `mirror: "z"`: only the
shapes on the +Z side are written.

```json
{
  "format": "factoria.model/1",
  "doc": "A small round creature: body, head, mirrored ears, legs and eyes, and a tail.",
  "materials": {
    "fur": {"color": [0.78, 0.55, 0.35, 1], "roughness": 0.9},
    "eye": {"color": [0.04, 0.04, 0.06, 1], "roughness": 0.2}
  },
  "nodes": [
    {"op": "sdf", "id": "creature", "align": "bottom", "targetTriangles": 3000, "children": [
      {"op": "sdf_ellipsoid", "id": "body", "radii": [0.45, 0.38, 0.38], "position": [0, 0.5, 0], "part": "body", "material": "fur"},
      {"op": "sdf_sphere", "id": "head", "radius": 0.26, "position": [0.42, 0.78, 0], "smooth": 0.15, "part": "head", "material": "fur"},
      {"op": "sdf_group", "id": "ears", "mirror": "z", "smooth": 0.06, "part": "ears", "material": "fur", "children": [
        {"op": "sdf_capsule", "radius": 0.06, "height": 0.34, "position": [0.4, 1.06, 0.14], "rotation": [-12, 0, 0]}]},
      {"op": "sdf_group", "id": "legs", "mirror": "z", "smooth": 0.1, "part": "legs", "material": "fur", "children": [
        {"op": "sdf_capsule", "radius": 0.09, "radiusTop": 0.07, "height": 0.42, "position": [0.25, 0.21, 0.2]},
        {"op": "sdf_capsule", "radius": 0.09, "radiusTop": 0.07, "height": 0.42, "position": [-0.25, 0.21, 0.2]}]},
      {"op": "sdf_capsule", "id": "tail", "radius": 0.08, "radiusTop": 0.04, "height": 0.5, "position": [-0.58, 0.68, 0], "rotation": [0, 0, 55],
       "smooth": 0.12, "part": "tail", "material": "fur"},
      {"op": "sdf_group", "id": "eyes", "mirror": "z", "part": "eyes", "material": "eye", "children": [
        {"op": "sdf_sphere", "radius": 0.045, "position": [0.62, 0.84, 0.1]}]}]}
  ]
}
```

**A rock** (997 vertices, 1500 triangles, 0.3 s). Two ellipsoids melted together, a pit cut out of one side, rough from seeded noise. Change `noiseSeed` for another rock.

```json
{
  "format": "factoria.model/1",
  "doc": "A boulder: two lumps melted together, a pit cut into one side, rough by seeded noise.",
  "materials": {"stone": {"color": [0.5, 0.49, 0.46, 1], "roughness": 1}},
  "nodes": [
    {"op": "sdf", "id": "rock", "align": "bottom", "material": "stone", "part": "rock", "noiseAmplitude": 0.05, "noiseFrequency": 3,
     "noiseOctaves": 3, "noiseSeed": 7, "targetTriangles": 1500, "children": [
      {"op": "sdf_ellipsoid", "id": "base", "radii": [0.8, 0.5, 0.6]},
      {"op": "sdf_ellipsoid", "id": "lump", "radii": [0.5, 0.4, 0.45], "position": [0.3, 0.2, 0.1], "rotation": [0, 30, 0], "smooth": 0.1},
      {"op": "sdf_sphere", "id": "pit", "radius": 0.22, "position": [0.55, 0.15, 0.4], "blend": "subtract", "smooth": 0.08}]}
  ]
}
```

**Rock with strata.** The same kind of shape with four layers: a hard base, a soft band that wears back, a hard cap and a soft top. `strataDepth` 0.12 sets how far the soft band retreats.

```json
{
  "format": "factoria.model/1",
  "doc": "A layered boulder: hard and soft bands, the soft ones worn back under the hard ledges.",
  "materials": {"stone": {"color": [1, 1, 1, 1], "roughness": 1}},
  "nodes": [
    {"op": "sdf", "id": "layered", "align": "bottom", "material": "stone", "part": "rock", "noiseAmplitude": 0.03, "noiseFrequency": 3,
     "noiseOctaves": 3, "noiseSeed": 4, "targetTriangles": 2500, "strataDepth": 0.12,
     "strata": [
       {"height": -0.3, "color": "#8d8374", "hardness": 0.9, "erosion": 0.3},
       {"height": -0.05, "color": "#6d6558", "hardness": 0.2, "erosion": 0.9},
       {"height": 0.25, "color": "#a39a88", "hardness": 0.85, "erosion": 0.4},
       {"height": 0.6, "color": "#7a7164", "hardness": 0.35, "erosion": 0.8}],
     "children": [
       {"op": "sdf_ellipsoid", "id": "base", "radii": [0.8, 0.6, 0.7]},
       {"op": "sdf_ellipsoid", "id": "lump", "radii": [0.5, 0.45, 0.45], "position": [0.3, 0.2, 0.1], "smooth": 0.1}]}
  ]
}
```

**A tree** (479 vertices, 560 triangles, 0.23 s, `trunk` and `leaves` parts). No `targetTriangles`: the default error limit does the decimation.

```json
{
  "format": "factoria.model/1",
  "doc": "A tree: a trunk that flares into roots and a canopy of three blobs, bark and leaves as separate parts.",
  "materials": {"bark": {"color": [0.4, 0.28, 0.18, 1], "roughness": 1}, "leaves": {"color": [0.25, 0.55, 0.22, 1], "roughness": 0.8}},
  "nodes": [
    {"op": "sdf", "id": "tree", "align": "bottom", "noiseAmplitude": 0.03, "noiseFrequency": 4, "noiseSeed": 2, "children": [
      {"op": "sdf_cone", "id": "trunk", "radius": 0.22, "radiusTop": 0.1, "height": 1.8, "position": [0, 0.9, 0], "part": "trunk", "material": "bark"},
      {"op": "sdf_group", "id": "roots", "mirror": "x", "smooth": 0.15, "part": "trunk", "material": "bark", "children": [
        {"op": "sdf_capsule", "radius": 0.07, "height": 0.7, "position": [0.2, 0.06, 0], "rotation": [0, 0, 70]}]},
      {"op": "sdf_sphere", "id": "crown", "radius": 0.75, "position": [0, 2.2, 0], "smooth": 0.3, "part": "leaves", "material": "leaves"},
      {"op": "sdf_sphere", "id": "left", "radius": 0.5, "position": [-0.55, 1.95, 0.15], "smooth": 0.3, "part": "leaves", "material": "leaves"},
      {"op": "sdf_sphere", "id": "right", "radius": 0.55, "position": [0.5, 2.0, -0.1], "smooth": 0.3, "part": "leaves", "material": "leaves"}]}
  ]
}
```

**A mushroom** (2028 vertices, 2500 triangles, 0.46 s). The cap is a group that cuts its own underside flat; the spots are another part with another material.

```json
{
  "format": "factoria.model/1",
  "doc": "A mushroom: a stem, a cap cut flat underneath and white spots, each its own part.",
  "materials": {"stem": {"color": [0.92, 0.88, 0.78, 1]}, "cap": {"color": [0.75, 0.15, 0.12, 1], "roughness": 0.5}, "spots": {"color": [0.96, 0.95, 0.9, 1]}},
  "nodes": [
    {"op": "sdf", "id": "mushroom", "align": "bottom", "targetTriangles": 2500, "children": [
      {"op": "sdf_cylinder", "id": "stem", "radius": 0.12, "height": 0.5, "round": 0.04, "position": [0, 0.25, 0], "part": "stem", "material": "stem"},
      {"op": "sdf_group", "id": "cap", "smooth": 0.05, "part": "cap", "material": "cap", "position": [0, 0.5, 0], "children": [
        {"op": "sdf_ellipsoid", "radii": [0.4, 0.28, 0.4]},
        {"op": "sdf_box", "size": [1.2, 0.6, 1.2], "position": [0, -0.3, 0], "blend": "subtract", "smooth": 0.02}]},
      {"op": "sdf_group", "id": "spots", "part": "spots", "material": "spots", "children": [
        {"op": "sdf_sphere", "radius": 0.06, "position": [0.12, 0.77, 0.08]},
        {"op": "sdf_sphere", "radius": 0.05, "position": [-0.14, 0.74, 0.14]},
        {"op": "sdf_sphere", "radius": 0.045, "position": [0.0, 0.79, -0.15]}]}]}
  ]
}
```

Edit by id like any model: `model.edit {"path": "assets/models/rock.model.json", "op": "set", "target": "pit", "values": {"radius": 0.3}}`; to add a
shape to an `sdf`, `{"op": "add", "parent": "rock", "node": {"op": "sdf_sphere", ...}}`.
