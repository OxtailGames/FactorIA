# Modeling: levels made of brushes (`*.level.json`)

A level document is a greybox level: a list of BRUSHES, solid shapes (a box, a ramp, a cylinder, stairs, an arch, an extruded
polygon) that either add solid to the level or cut it away, in the order of the list. Every surface has a material slot, so
the same document is a blocked-out level while you design it and a textured one later. The `LevelGeometry` component shows the
document in 3D. The format is `factoria.level/1`; its schema is `schemas/level.schema.json`. Nothing here needs a GPU, a
window or another program, and the same document is the same text on every machine.

> Status: the format is complete. In this version the document is read, checked and written (`fa/scene/level_doc.h`), the names
> of the faces are fixed, the brush kernel makes the meshes (`brush_mesh`, `level_fold`, `level_world_uv` of
> `fa/scene/level_brush.h`), the columns are built (`fa/scene/level_build.h`) and `LevelGeometry` draws, collides and occludes
> them (`fa/runtime/level_geometry_system.h`, "How a level is built and kept live" below). **Coming in this version** (not built
> yet): the `level.*` commands (`level.create`, `level.info`, `level.add_brush`, `level.set_brush`, `level.remove_brush`,
> `level.move`, `level.group`, `level.set_material`, `level.set_materials`, `level.clip`, `level.hollow`, `level.mirror`,
> `level.array`, `level.restore`, then `level.bake`, `level.roles`, `level.texture`, `level.to_model`, `level.kit_fit`,
> `level.check`) and the editor's Level tools. Until then a level is written by hand or by a script.

## The document

```json
{
  "format": "factoria.level/1",
  "cellSize": 16,
  "gridSize": 0.25,
  "texelsPerMetre": 128,
  "materials": {
    "default": {"color": "#b0b0b0"},
    "brick": {"texture": "assets/tex/brick.png", "metresPerTile": 1.5}
  },
  "groups": [{"id": "g1", "name": "Hall"}],
  "brushes": [
    {"id": "b1", "kind": "box", "position": [0, 1.5, 0], "size": [8, 3, 6], "material": "brick", "group": "g1"},
    {"id": "b2", "kind": "box", "mode": "subtract", "position": [0, 1.5, 0], "size": [7, 2.8, 5], "group": "g1"}
  ],
  "guides": {"jumpHeight": 1.2, "reach": 4}
}
```

Only `format` is required: an empty level. The two brushes above are a room: the first adds a solid block, the second cuts the
inside out of what the brushes before it made.

| Key | Meaning |
| --- | --- |
| `cellSize` | Metres, 1 to 1024, default 16. The level is built in columns of `cellSize` x `cellSize` on the XZ plane, full height: an edit rebuilds only the columns it touches. |
| `gridSize` | Metres, 0.001 to 100, default 0.25. The snap step of the editor's tools and the default of the commands. |
| `texelsPerMetre` | 1 to 8192, default 128. The texel density generated textures aim at (a slot's texture is `metresPerTile` x `texelsPerMetre` texels wide). It does not change the UVs. |
| `materials` | The material slots by name (see "Materials"). The slot `default` always exists: a parse adds it when the file has none. |
| `groups` | Folders of brushes, at most 256: `id`, `name`, `parent` (the id of a group listed before it), `visible`, `locked`. |
| `brushes` | The brushes in BUILD ORDER, at most 8192. |
| `guides` | Optional: `jumpHeight` (metres the character jumps up, default 1.2) and `reach` (metres it jumps across, default 4). The editor draws them and `level.check` uses them. |
| `texturing`, `kit` | Reserved objects of later parts of this version (the recipe of `level.texture` and the pieces of `level.kit_fit`). They are kept exactly as they are; nothing reads them yet. |

Numbers are kept to 4 decimals (0.1 mm): a parse rounds every number to that, so the document you read back is the one you wrote
and the file is the same text on every platform. A document held in memory should keep its numbers to 4 decimals as well.

## A brush

| Key | Meaning |
| --- | --- |
| `id` | Required. Unique and stable (1 to 48 characters of `A-Z a-z 0-9 _ - .`): commands and errors name the brush by it. |
| `kind` | Required: `box`, `wedge`, `cylinder`, `stairs`, `arch` or `polygon`. |
| `mode` | `add` (default) or `subtract` (cuts what the brushes before it made). |
| `position` | Metres, the CENTRE of the brush's bounds. Default `[0, 0, 0]`; at most 100000 either way. |
| `rotation` | `[pitch, yaw, roll]` in degrees, applied as Ry * Rx * Rz around the centre (the convention of `Transform`). |
| `size` | Required: the bounds `[x, y, z]` in metres, 0.01 to 10000 each. A polygon's is `[0, height, 0]`. |
| `flip` | A list of local axes (`"x"`, `"y"`, `"z"`) the brush is mirrored along, before the rotation: a mirrored copy keeps the same face names. |
| `params` | The parameters of the kind (below). A box and a wedge have none. |
| `corners` | Box and wedge: move corners off the bounds, `{"+x+y-z": [dx, dy, dz]}`; a wedge has no corner with y + and z + (the slope cuts it away). |
| `clips` | At most 8 planes `{"normal": [x, y, z], "offset": metres}` in the brush's local frame; the part with `dot(normal, p) <= offset` stays. Each makes the face `clip<i>`. |
| `material` | The slot of every face with no entry in `faceMaterials` (default `default`). |
| `faceMaterials` | `{"<face key>": "<slot>"}`: see "Faces". |
| `name`, `group`, `locked`, `tags` | A label (64 characters), the id of a group, a flag the editor respects, and at most 16 words (`room`, `door`) that `level.check` and `level.kit_fit` read. |

A point `p` of the brush is placed in the world at `position + R * flip(p)`, where `R` is the rotation above. The bounds are the
box of `size` centred on `position` BEFORE the rotation (so `size` is the brush's own width, height and depth).

### The kinds

| Kind | Shape | `params` |
| --- | --- | --- |
| `box` | The bounds. | none |
| `wedge` | A ramp: a right triangular prism. The high wall is at `-z` (full height), the slope descends to `+z` at the bottom. | none |
| `cylinder` | An ellipse of semi-axes `size.x / 2` and `size.z / 2` on the XZ plane, `size.y` high. | `sides` (3 to 64, default 16) |
| `stairs` | `steps` steps climbing towards `-Z`: the lowest is at `+Z`. Each is `size.z / steps` deep and `size.y / steps` higher than the one before. | `steps` (1 to 128, default 8) |
| `arch` | A wall of the bounds with a doorway through it along Z, centred in x, from the bottom, its top a half circle. | `segments` (3 to 32, default 12), `openingWidth` (0.01 to `size.x - 0.02`, default 1), `openingHeight` (from the bottom: at least half the width, less than `size.y`; default 1.8) |
| `polygon` | An outline extruded along Y. | `points`: `[[x, z], ...]`, 3 to 64, local metres |

A polygon's outline must be a SIMPLE polygon: no edge crosses or touches another, no two points repeat, it has an area (at
least 1 cm2), and it runs COUNTER-CLOCKWISE seen from above (looking down +Y with +X to the right and +Z towards the bottom of the
picture): `[[0, 0], [0, 3], [4, 3], [4, 0]]` is a 4 x 3 rectangle. A clockwise outline is refused with a hint to reverse it (the
order is never changed for you, because `side<i>` names the i-th edge). A concave outline is fine.

## Faces

A face key is the brush's OWN face, named in its local frame before `flip` and `rotation`: a rotated or mirrored brush keeps its
materials on the same faces. The keys are fixed.

| Kind | Face keys |
| --- | --- |
| `box` | `+x` `-x` `+y` `-y` `+z` `-z` |
| `wedge` | `slope` `-z` (the high wall) `-y` `+x` `-x` (the triangular sides) |
| `cylinder` | `+y` `-y` `side0` .. `side<sides-1>`: vertex `k` is at angle `2*pi*k/sides` from `+X` towards `+Z`, side `i` joins vertex `i` and `i+1` |
| `stairs` | `-y` `-z` (the back wall) `+x` `-x` (the stepped sides) `tread0` .. `riser0` ..: step 0 is the lowest (at `+Z`), `riser0` faces `+Z`, tread `i` is at height `-size.y/2 + (i+1) * size.y/steps` |
| `arch` | `+z` `-z` `+y` `-y` `+x` `-x` `inner` (the whole doorway surface) |
| `polygon` | `+y` `-y` `side0` .. `side<points-1>`: side `i` joins point `i` to point `i+1` (the last wraps) |
| every kind | `clip0` .. one per entry of `clips` |

`faceMaterials` also takes the wildcards `side` (every `side<i>`), `tread`, `riser` and `clip` (every `clip<i>`) for the kinds that
have those faces. A face uses the entry with exactly its key, else the entry of its wildcard, else the brush's `material`. A key
that names no face of the kind is an error that lists the faces.

## Materials

`materials` is a table of slots: the key is the slot's name (1 to 48 characters of `A-Z a-z 0-9 _ - .`), at most 64 slots. The ORDER
of the table is the slot index: the part id of the triangles that use it, so a built level has one submesh per slot.

| Key | Meaning |
| --- | --- |
| `material` | Project path of a `*.material.json`. When set it describes the surface; otherwise the keys below do. |
| `texture`, `color`, `roughness`, `metalness` | A base colour image, a `"#rrggbb"` or `"#rrggbbaa"` colour (default a mid grey `#b0b0b0`), 0 to 1 each (0.8 and 0). |
| `metresPerTile` | Metres of surface per repeat of the texture, 0.01 to 1000 (default 2). |
| `scale` | `[su, sv]` multiplies `metresPerTile` along the texture's u and v; each 0.01 to 100 in size, negative mirrors. |
| `rotation`, `offset` | Degrees (-360 to 360) the texture turns around the face normal, and metres `[u, v]` it slides. |

The texture is laid by a box projection in LEVEL-space metres (the document's own frame; the `LevelGeometry` entity's Transform
moves it together with the geometry) after the shapes are combined, so a texture continues across brushes and columns and an edit
does not make it swim. Per face the dominant axis of the normal picks the plane, giving metres `(a, b)` (`+Z`: `a = x, b = y`;
`-Z`: `-x, y`; `+X`: `-z, y`; `-X`: `z, y`; `+Y`: `x, -z`; `-Y`: `x, z`). With `k = (metresPerTile * scale.u, metresPerTile *
scale.v)`, `c = cos(rotation)` and `s = sin(rotation)` the coordinates are `u = (c*a - s*b + offset.u) / k.u` and
`v = (s*a + c*b + offset.v) / k.v`. Example: `metresPerTile` 2, offset `[1, 0]`: the point x = 3 of a `+Z` face has u = 2.

## Limits and errors

| What | Limit |
| --- | --- |
| Brushes, groups, material slots | 8192, 256, 64 |
| Polygon points, cylinder sides, stairs steps, arch segments | 3 to 64, 3 to 64, 1 to 128, 3 to 32 |
| Clips and tags per brush | 8 and 16 |
| Columns of one level | 4096: the rectangle of `cellSize` columns that holds the bounds of every brush. A level that needs more is split into several documents, each on its own `LevelGeometry` entity. |
| The file | 32 MiB, checked before it is read |

Every limit is checked before the memory it protects is allocated. A document that is wrong is an error of the form
`<file>: <JSON pointer>: <what is wrong>` with a hint that says how to fix it and, for an unknown key, brush kind, mode, slot
or group, a "did you mean". Only the first problem is reported by a parse; `level_doc_issues` (`fa/scene/level_doc.h`) lists up to
64 of a document held in memory. A save writes only a valid document, through a temporary file renamed over the target.

## The `LevelGeometry` component

| Field | Meaning |
| --- | --- |
| `document` | Project path of the `*.level.json`. |
| `enabled` | `false`: nothing is built, drawn or collided. |
| `collision` | `mesh` (default): a static triangle-mesh collider per built column. `none`: the level only shows. |
| `occluders` | `true`: each built column also occludes what is behind it. Default `false`. |
| `castShadows` | Default `true`. |
| `lightmapScale` | 0 to 16, default 1: lightmap density as a multiple of the project's default; 0 = no lightmap. |
| `guideEntity` | The `CharacterController3D` entity whose jump height and reach the editor draws as guides; empty = the first one in the scene. |
| `baked` | The folder written by `level.bake`; empty = the level is built live from the document. |

It needs the Mesh3D feature. The entity's transform moves, turns and scales the whole level. The `baked` folder is not read yet:
the level is always built live from the document.

## How a level is built and kept live

**Columns.** The level is cut in columns of `cellSize` metres on the XZ plane, full height. A column is listed when an additive
brush belongs to it, and it is built from every brush that overlaps it, subtractive ones included: the brushes are folded in
document order (an add and a subtract inside the column act exactly as they do in the whole level), the result is cut to the
column, the faces of the cut are dropped, the triangles are split by material slot (one submesh per slot that is used, named
like the slot, in the order of the table) and every vertex gets world-space texture coordinates, so a texture runs on across
columns. Two boxes that meet at the border of two columns therefore leave no inner face, and a wall that ends exactly on the
border keeps its end face. Each column overlaps its neighbours by 2.7 cm (`kLevelCellOverlap`), so the mesh and the collider have
no seam; the strip is drawn twice in the same colour on the same plane, which an alpha-blended slot shows a little darker. A
slot's `material` (a `*.material.json`) is not applied per column yet: a column uses the slot's colour, texture, roughness and
metalness.

**Entities.** For each built column the `LevelGeometry` entity gets a child (never saved, listed or picked) with a `MeshRenderer`
on a procedural mesh. With `collision` = `mesh` the child also has a static `RigidBody3D` and a `Collider3D` of shape `mesh` over the
SAME mesh id, so the picture and the floor are one mesh and `physics.nav_bake` finds the floor. With `occluders` the child has a
child with an `Occluder` of shape `mesh` over a second mesh that holds only the large flat faces (connected triangles with one
normal and an area of at least 1 m2, of the opaque slots); a column with no large face has none. `enabled` = `false`, removing
the component or destroying the entity removes the children, and their meshes are released once the entities are gone.

**Edits.** The document is read again when the entity is edited (its revision changes), when `document` changes and, in play and
in the editor, about twice a second when the file's size or time changed. Reading the same document again changes nothing. A
changed one rebuilds only the columns that the changed, added and removed brushes overlap, before and after (a brush's name,
tags, group and `locked` are not geometry); a change of `cellSize`, of the material slots or of the order of the brushes rebuilds
every column, and so does switching `collision` or `occluders`. A rebuilt column keeps its entity and its mesh id (the mesh's
version grows, so the renderer and the physics refresh in place), and a column whose new mesh is identical is not written at all.
The first build of a level has no budget (it appears whole); later edits build 16 columns per update, counted and not timed, so a
big edit finishes in the same number of updates on every machine.

**Errors.** A document that cannot be read or is not valid keeps the level as it was and reports the error (with its JSON pointer)
once in the log. A column that cannot be built (a boolean that fails, the scene's mesh budget) keeps its last good mesh, reports
once, and is tried again at the next edit. A level may cover at most 4096 columns and 1 048 576 (brush, column) pairs, checked
before anything is allocated: raise `cellSize` or split the level into several documents, each on its own `LevelGeometry` entity.
The scene as a whole keeps at most 16384 procedural meshes, about 4 million vertices and 24 million indices over all of them
(`MeshStore`); a level uses one mesh per column, two with `occluders`.

## Determinism

The document has no clock and no random numbers: the same text parses to the same document and writes back to the same text on
arm64 and x86. Brushes are combined in list order, never by size or thread.
