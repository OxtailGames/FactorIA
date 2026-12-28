# Modeling: levels made of brushes (`*.level.json`)

A level document is a greybox level: a list of BRUSHES, solid shapes (a box, a ramp, a cylinder, stairs, an arch, an extruded
polygon) that either add solid to the level or cut it away, in the order of the list. Every surface has a material slot, so
the same document is a blocked-out level while you design it and a textured one later. The `LevelGeometry` component shows the
document in 3D. The format is `factoria.level/1`; its schema is `schemas/level.schema.json`. Nothing here needs a GPU, a
window or another program, and the same document is the same text on every machine.

> Status: everything this page covers is built. The document is read, checked and written (`fa/scene/level_doc.h`), the names of
> the faces are fixed, the brush kernel makes the meshes (`brush_mesh`, `level_fold`, `level_world_uv` of
> `fa/scene/level_brush.h`), the columns are built (`fa/scene/level_build.h`), `LevelGeometry` draws, collides and occludes
> them (`fa/runtime/level_geometry_system.h`, "How a level is built and kept live" below) and the `level.*` commands edit, dress,
> check, bake, fit a kit to and convert the file (`level.kit_fit` is "Fitting a kit"). The editor's Blockout panel, Level tool,
> character guides, Check and Play from here are in [EDITOR_MODELING.md](../editor/EDITOR_MODELING.md), not here.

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
  "guides": {"jumpHeight": 1.2, "reach": 4, "height": 1.8, "radius": 0.4}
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
| `guides` | Optional: `jumpHeight` (metres the character jumps up, default 1.2) and `reach` (metres it jumps across, default 4), and the body `level.check` fits the level to: `height` (default 1.8), `radius` (0.4), `stepHeight` (0.3) and `slopeLimit` (degrees, 45), the `CharacterController3D` defaults. The four body keys are written only when set. The editor draws the jump and `level.check` uses all six. |
| `texturing` | The recipe `level.texture` keeps: `version`, `brief`, `seed`, `texelsPerMetre`, `folder`, the `plan` as it was given, a record per role (`slot`, `material`, `texture`, `metresPerTile`, `size`, `faces`, `area`), per trim kind and per decal, and the `files` it wrote. Any other writer keeps it as it is. |
| `kit` | Reserved object: no command reads or writes it (`level.kit_fit` keeps its result out of the document). A parse keeps it exactly as it is. |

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

## Editing a level

The editor's **Blockout panel** (Panels > Blockout) runs these commands from buttons, one Undo step per edit: [Blockout panel](../editor/EDITOR_MODELING.md#blockout-panel).

Every edit is a command on the file (`factoria call level.add_brush '{...}'`, or the MCP tool of the same name). All of them take
`path` (the `*.level.json`, project-relative) and share these rules:

- The result is `{path, changed, written, dryRun, restore, ...}`. `restore` is a `{command, args}` call of `level.restore` that puts
  the file back byte for byte, one undo step per command (`null` on `dryRun` or when nothing changed).
- `dryRun: true` does everything but write: the result and every error are the same, the file is not touched.
- An edit that would make the document invalid changes nothing. The error names the JSON pointer of what is wrong
  (`/size/1: ...` for a brush's argument, `/brushes/3/size/1: ...` for a rule of the document), says how to fix it and lists the
  valid names (`did you mean`).
- A file that does not parse is never overwritten by an edit: fix it, or bring a copy back with `level.restore {text}`.
- Every editing command declares that it writes the project, `dryRun` included (a dry run is the same call that does not write).
  A byte order mark at the start of the file is kept by `level.restore {text}`; a `$schema` line of the document is kept by every edit.
- Numbers are kept to 4 decimals. The file is written through a temporary file and a rename.
- `ids` and `group` choose brushes (`ids` a list of brush ids, `group` the id of a group, with its child groups); both can be given.

| Command | What it does |
| --- | --- |
| `level.create {path, cellSize?, gridSize?, texelsPerMetre?, guides?, overwrite?}` | A new empty level (the `default` slot only). Refuses to replace a file unless `overwrite`. |
| `level.info {path, offset?, limit?, group?}` | Read only: counts, bounds, the columns (`cells`) that hold the level, brushes, slots with their use counts, groups, and the document's `issues`. `offset` and `limit` page the brushes (the first 200 by default), `group` lists one group's brushes; `nextOffset` says where the next page starts; `issues` (at most 20) is always there. |
| `level.add_brush {path, id?, kind?, mode?, position?, rotation?, size?, flip?, params?, corners?, clips?, material?, faceMaterials?, group?, tags?, name?, index?}` | Adds a brush. Without `kind` it is a `box`, without `size` 1 m. `id` defaults to the next free `b<n>`; `index` is the place in the build order (default the end). |
| `level.set_brush {path, id, <the same fields>, newId?}` | Replaces each field you pass; `null` puts it back to its default (`group: null` takes the brush out of its group). `newId` renames it. |
| `level.remove_brush {path, ids?, group?}` | Removes the brushes; the others keep their order. |
| `level.move {path, ids?, group?, translate?, rotate?, scale?, pivot?}` | Moves, turns and scales the brushes as one body: scale and turn around `pivot` (default the origin), then `translate`. `rotate` is `[pitch, yaw, roll]` degrees added to each brush's rotation. A `scale` that differs per axis needs axis-aligned brushes (turned by multiples of 90 degrees around Y): otherwise a box would shear, and the error says so. |
| `level.group {path, group, ids?, name?, parent?, visible?, locked?, ungroup?}` | Makes a group (if it does not exist) and puts `ids` in it, or sets its fields; `ungroup` dissolves it, its brushes and child groups move up to its parent. |
| `level.set_material {path, ids?, group?, slot, faces?}` | Sets the brush's `material` (and clears its `faceMaterials`), or, with `faces` (keys or the wildcards of "Faces"), only those faces; an empty `slot` removes their entries. |
| `level.set_materials {path, materials?, rename?, replaceWith?}` | `materials` is `{slot: fields}`: change, add (at most 64) or, with `null`, remove a slot (`replaceWith` names the slot its faces move to; `default` cannot go). `rename` is `{old: new}` and the brushes follow. |
| `level.clip {path, id, normal, offset? or point?, keep?}` | Cuts a brush with a world-space plane `dot(normal, p) = offset`; `keep` is `below` (default), `above` or `both` (two brushes). |
| `level.hollow {path, id, thickness?, open?}` | Makes a room out of a `box` or `cylinder`. The clips of the brush stay and are moved in by the wall; the inner brush takes the outer one's `material` (not its `faceMaterials`). A wall so thick that nothing is left is an error at `/thickness`. |
| `level.mirror {path, ids?, group?, axis, at?, keepOriginal?}` | Mirrors across the plane perpendicular to `axis` at coordinate `at` (default 0); copies by default. |
| `level.array {path, ids?, group?, count, translate?, rotate?, scale?, pivot?, intoGroup?}` | Adds `count` (1 to 256) copies, each one more step than the last. |
| `level.restore {path, doc? or text? or patch?}` | Writes the whole document (`doc`, `null` deletes the file), the raw text of the file, or `patch`: the brushes and fields that changed (what an edit of a document of more than 64 brushes returns as its `restore`, so the call stays small). Returns its own `restore`. |
| `level.bake {path, out?, dryRun?, overwrite?}` | Bakes the level into one `.glb` per column with lightmap UVs and a manifest (not an edit of the document: "Baking a level"). |

### What the geometry commands choose

- **Clip.** The cut is a plane stored on the brush (`clips`, at most 8; the face it makes is `clip<i>`), so it is exact for every
  kind and never converts the brush: the plane is turned into the brush's local frame and kept as `normal` and `offset`. `both`
  keeps the original with the plane and adds a copy with the plane turned round. A plane that misses the brush or leaves nothing of it
  is an error.
- **Hollow.** One new `subtract` brush is inserted right after the brush: the same kind, rotation and group, inset by `thickness` on
  every side (a side listed in `open` is not inset, so it has no wall). It cuts everything before it in the list, so the room is also
  cut out of the earlier brushes under it. The wall is not a set of boxes, so the document keeps one brush for the room and one
  for the shell, and removing the subtract brush gives the solid back. Only a plain `box` or `cylinder` (no `clips`, no moved
  `corners`): other kinds are an error that says to subtract a brush by hand. `open` takes `+y`, `-y` and, for a box, `+x -x +z -z`.
- **Mirror.** The position and rotation are mirrored across the plane and the brush's `flip` toggled along `axis`, so the faces keep
  their names and their materials. Without `keepOriginal` the brushes are replaced in place; with it the mirrored copies are added at
  the end of the list with new ids.
- **Array.** Copy `k` of a brush is the brush moved by `k * translate`, turned by `k * rotate` around `pivot` and scaled by
  `scale^k`; the turn is a single axis. The copies are added at the end of the list (in order, copies of every selected brush for
  step 1, then step 2...), with new ids; `intoGroup` puts them in a group. A level may not pass 8192 brushes.
- **Move.** Groups only select brushes; moving a group moves every brush in it and in its child groups, in list order.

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

## Surface roles (`level.roles`)

`level.roles {path, brushes?, slopeLimitDeg?, stepMaxHeight?}` reads a level and says what every surface is for, without writing
anything. It is the analysis that `level.texture` and `level.kit_fit` build on (`fa/scene/level_roles.h`: `level_surface_roles`,
`level_face_roles`), so run it to see what they will see. The level is folded in memory with a face id on every triangle, then:

| Role | What it is |
| --- | --- |
| `floor` | Faces up and is walkable: the slope is at most `slopeLimitDeg` (default 45, the `CharacterController3D` default). A ramp up to 45 degrees is a floor; a steeper wedge is a wall. |
| `ceiling` | Faces down at least as much. |
| `wall` | Anything steeper, including the sides of a doorway. |
| `riser`, `tread` | A wall up to `stepMaxHeight` (0.5 m) high whose bottom edge meets a floor and whose top edge meets a floor is a riser; the floor at its top is a tread. The faces `riser<i>` and `tread<i>` of a stairs brush are risers and treads. |
| `ground` | A floor with nothing of the level above its middle: the outside. |
| `trim` | Every surface of a brush tagged `trim`. |

A SURFACE is one connected, flat piece of one brush face (a wall face with a door cut out of it is one surface): `brush` + `face`
address it in `faceMaterials`. A face that is not in the built level (inside another brush, or cut away) has the role `hidden` and
area 0: there is nothing to texture. A wall SPAN is a straight run of wall (coplanar wall pieces of several brushes are one) with
its `length`, `height`, facing and `openings`: a `door` is a notch that starts at the floor, a `window` a closed hole, each with its
rectangle in the span's frame (`u` along the wall to the right seen from the front, from `origin`). A doorway that reaches the
ceiling splits the wall into two spans instead of making an opening. `regions` list the floors, ceilings, treads and ground, and
`corners` the inner and outer vertical corners between spans. Each surface also has `heightAboveFloor` and `nearOpening`.

**One texel density.** The level has ONE density in texels per metre: `texelsPerMetre` of the document (default 128). `level.texture`
takes a `texelsPerMetre` argument too (the project's style-guide value: the command cannot read the style guide itself): when it is
given it wins over the document's and is written into the document by a build. A slot with a
texture needs `texture width / (metresPerTile * scale.u)` equal to it (and the same for v); `densityIssues` lists the slots that are more
than 10 % off, with the `scale` or `metresPerTile` that fixes each. Slots without an image are skipped.

**Trims.** `trims` is a list of placements, not geometry: `skirting` along the joint of a wall and a floor (split where a door
interrupts it), `crown` along a wall and a ceiling, `outerCorner` on each outer vertical corner of the walls, and `openingFrame`
along the edges of each opening: the two jambs and the lintel of a door, the two jambs, the sill AND the lintel of a window
(each side is one straight strip, whatever triangle the outline starts at). Each carries start, end, length and facing, and the frame
strips the span and opening they belong to. The sides of an opening (jamb, sill, lintel: spans with `reveal` true) get only the
frame strips: no skirting at the foot of a jamb, no crown under a lintel, and no `corners` or `outerCorner` where the frame already runs.
A face is a side of the opening only when it reaches exactly from the front edge of the frame to the back one: a door right against a
corner, whose jamb is flush with a larger wall of the other direction, leaves that wall an ordinary span (`reveal` false), with its
skirting and corners.
The document gets no trim brushes: a trim is derived from the brushes every time, so re-texturing a level never piles strips up in
the file. `level.texture` records the placements it dressed in `texturing` and makes the trim slots; the engine makes no trim geometry and no Decal entities: the placements say where they would go.

**Heights and cover.** `yMin` and `yMax` of an opening are metres above the span's `origin.y` (its lowest point), `uMin` and `uMax`
along from `origin`: a door that starts at the floor has `yMin` 0. A floor is `ground` when nothing that faces down (a ceiling, or the
underside of a roof steeper than the slope limit) is over its middle, so a greybox room with no ceiling brush is textured as outdoors:
add a ceiling (or a roof) if it should count as inside.

## Dressing a level (`level.texture`)

`level.texture {path, brief, plan?, options?, seed?, texelsPerMetre?, dryRun?}` textures a level by surface role. It never
reads the brief itself: the calling AI does, in two calls.

1. `level.texture {"path": "levels/hall.level.json", "brief": "a damp brick cellar"}` writes nothing and returns the skeleton: the
   roles the level has (faces, area, the slots they use now, a suggested `metresPerTile` and texture size), the slots, the texture
   `presets` and the `presetKeys` they take (read from `assets.generate_texture`, so a preset added there shows up here), the trim
   and decal places (`skirting`, `crown`, `outerCorner`, `openingFrame` with count and length, then wall, floor and ceiling), the
   shape of a plan and a filled `example`.
2. The AI writes the plan and calls again with it:

```json
{"path": "levels/hall.level.json", "brief": "a damp brick cellar", "plan": {
  "seed": 3,
  "roles": {
    "wall":  {"preset": "brick", "color": "#a05030", "lowMask": {"height": 0.9, "blend": 0.3, "preset": "concrete"}},
    "floor": {"preset": "tiles", "pattern": "hex"},
    "ceiling": {"material": "assets/materials/ceiling.material.json"}
  },
  "trims": {"skirting": {"preset": "concrete", "height": 0.15}},
  "decals": [{"name": "stain", "on": "wall", "preset": "dirt", "size": [1, 0.6]}]
}}
```

A role entry is `{preset, color?, accent?, scale?, seed?, metresPerTile?, <any key of assets.generate_texture>}` or
`{material: <an existing *.material.json>}`. `lowMask` puts a second texture BELOW a world height (rising damp, a stone footing),
`heightMask` above it (moss on a roof): `height` is a world y in metres, `blend` the metres of the soft edge. The material's graph
mixes the two textures by `position.world.y` (`math.smoothstep`, `math.lerp`), so the blend follows the world, not a face.

What the build does:

- One `*.material.json` per role (and per trim kind), its snippet, and the textures through `assets.generate_texture`, so
  `assets.json` records each recipe and `assets.regenerate` paints it again. The files go to a folder next to the level's name:
  `<level folder>/<level name>/` when the level is under `assets/`, else `assets/textures/levels/<level name>/`. Two levels that
  would keep their textures in the same folder (the same file name in two folders, or names that differ only in case) are refused
  once one of them has been textured there: rename one.
- ONE texel density (the `texelsPerMetre` argument when given, which a build also writes into the level, else the level's own, 128 by
  default): a texture is `metresPerTile * density` pixels wide,
  clamped to 8..2048, and the slot's `metresPerTile` is the exact value the clamped size gives, so `level.roles` finds no
  `densityIssues`.
- The slots of the level (`wall`, `floor`, ..., `trim_skirting`) point at those materials and every face of that role uses its slot.
  A slot of the same name is replaced; the level holds 64 at most, and a plan that would pass it is refused before any file is written.
- The document's `texturing` keeps the brief, the plan, the density and a record per role, trim and decal. A later call with a plan
  of other roles adds to it (the same role, trim kind or decal name is replaced; the rest stays). A trim or a decal is
  a placement and a texture: the document gets no trim brushes and no decal entities (a trim slot and the count of places are
  recorded, so you or an AI can put the strips and the Decal entities where the placements say).
- The same plan and seed write the same bytes. The level is written last, so a failure leaves files the same plan writes again and a
  level that did not change. The result's `restore` is the `level.restore` call that puts the old document back.

`dryRun: true` checks the plan and lists the files and records without writing. Limits: 7 roles, 4 trims, 8 decals, 128 files and
64 million texels per call. Errors name the pointer into `plan` (`/plan/roles/wal`), suggest the nearest role, preset or key, and
tell you to call without `plan` to see the shape.

**Looks to choose from.** With `options: 3` (2 to 4) every role with a `preset` gets that many looks (the first is the plan as written,
the others change the seed and the brightness of `#rrggbb` colours), written under `options/` and shown as ONE `review.sheet`
picture. The level does not change. Show the picture, ask the person for a number and call `review.pick {sheet, n}`: the slot of that
role in the level now uses the chosen look, its faces are assigned and `texturing.roles.<role>` says which variant it is (one pick, one
role; make the sheet again for another role). A pick that fails changes nothing.

## Checking a level (`level.check`)

`level.check {path, start?, height?, radius?, stepHeight?, slopeLimit?, jumpHeight?, reach?, voxelSize?, minThickness?, kinds?}`
folds the level in memory (it writes nothing) and measures the solid with the character's body: `guides.height`, `radius`,
`stepHeight` and `slopeLimit` (defaults 1.8, 0.4, 0.3, 45) and `guides.jumpHeight`, `reach`, each overridden by the argument of
that name. **`project.validate` does not run it**: it measures the folded solid, which takes seconds on a big level, so call it
yourself before you play or texture. Every finding has a `kind`, a `severity` (`error`, `warning`, `info`), a `message` (what and
where), a `hint` (how to fix it), the `brushes` nearest to it, a `position`, `bounds`, a `measure` and a `count`; findings come
errors first, in a fixed order, at most 2000 in the answer (`findingCount` counts all; a list longer than the engine's 5000 ends with a `skipped` info that says how many were dropped). `kinds` picks groups from `leaks`,
`slivers` and `reach` (default: all).

| Group | Findings |
| --- | --- |
| `leaks` | `leak` (error): a closed room (it has floor and roof) joined to the open air by a gap narrower than the body. The message gives the gap's position, its width and the brushes around it; the fix is to overlap those brushes. A doorway or window the body fits through (about `2 x radius + voxelSize` wide, whatever the wall's thickness) is an entrance and is **not** a leak, and neither is a room that is open to a roofless courtyard through one. A start (the argument, else the first brush tagged `spawn` or `start`) that reaches the outside is a `leak` warning. |
| `slivers` | `degenerateFace` (a face of under 1 mm2), `thinWall` (solid thinner than `minThickness`, default 5 cm: it lets light and bodies through) and `thinGap` (a crack narrower than that between two faces), each grouped per pair of brushes with a count. |
| `reach` | `unreachable` (a warning for each piece of floor of at least 1 m2 the character cannot get to from the start by walking steps up to `stepHeight`, slopes up to `slopeLimit`, or jumping up `jumpHeight` across `reach`), `tooTight` (a passage the character does not fit but a body half as wide and 60 % as tall does: the message gives the headroom or the width and how much to change) and `startNotOnFloor` (an error: no floor the character fits on near the start). The start is the `start` argument, else the centre of a brush tagged `spawn` or `start`, else the largest piece of floor the character fits on at the lowest height (so the roof of a block is not taken for the start of the room inside it; tag a brush `spawn` to choose). |

**Limits.** The check works on a grid of `voxelSize` metres (default half the radius; it is raised, with a `skipped` info
finding, when the level would not fit the grid limits of about a million columns and four million voxels; an explicit
`voxelSize` that is too small is an error that says the size to use). A level whose surface crosses the grid columns more than 8 million times is an error too (raise `voxelSize`). A leak is found when its gap is at least one voxel wide
(`slivers` finds thinner ones from `minThickness`, 5 cm: a gap between the two needs a `voxelSize` no larger than the gap; the
`skipped` finding of an explicit size that does not fit says the limit), only the widest leak of each room is reported, a room that also has a wide opening to the outside is
not checked for cracks, and a room needs a floor brush. Walls, roofs and tops of walls count as floor when they are flat enough and
wide enough: read `unreachable` findings with that in mind. A finding of the top of a roof or a wall (open to the sky, more than a step and a jump above everything around it) is `info`, not a warning. A passage of 0.8 to 1.0 m is judged on the grid, so its verdict can change with `voxelSize` (the width and the `reach` are measured to the nearest voxel); use a finer `voxelSize` to settle a case near the limit. A `voxelSize` of 0.01 is accepted. A test that hits a work limit says so with a `skipped` finding and the
setting to change. The result does not depend on the machine: it is the same list on every run.

## Fitting a kit (`level.kit_fit`)

`level.kit_fit {path, kit, tolerance?, scale?, exterior?, apply?, parent?, review?}` replaces the greybox walls, corners, doorways
and floors with the pieces of a modular kit and tells you where the kit does not fit. A kit is no new file format: it is a folder
of prefabs (`"kit": "prefabs/kit"`, searched recursively) or a list of prefab paths. Each prefab is measured like a `level.assemble`
piece: a `MeshRenderer`, or a `LevelPiece` on its root with `autoBounds` off and `boundsMin` / `boundsMax`. Its root's own position
and rotation (and scale) are replaced by the placement.

**The kind of a piece** is the first of `wall`, `floor`, `corner`, `door`, `window`, `stair` that a `LevelPiece` tag names (case
and separators do not matter: `Wall-2m` is a wall; `inner` or `outer` in a corner tag limits it to that kind of corner). A piece
with no kind tag is a wall when it is thin and tall and a floor tile when it is flat; `kitPieces[].kindSource` says `tag` or
`shape` for each one, and the notes name every piece that is not used.

**Conventions.** A wall piece runs along its longer horizontal axis, its front is the +z face (-x for a prefab that is longer in
z) and goes on the wall's surface, with the thickness behind it and the bottom on the span's lowest point. A corner piece goes in the frame of the wall A that ends at the corner and shortens A by its x
size and the next wall B by its z size. An INNER corner (every corner of a room) stands on the room side: its back face (min z) on
A's surface and its right face (max x) on B's surface. An OUTER corner (a pillar or the outside of a block, with `exterior: true`)
stands in the solid with its front-right corner (max x, max z) on the level's corner. A door or window piece is centred on its opening with its bottom at the opening's bottom,
and must have its width and height within `tolerance`; the wall above or below it is not filled. A floor tile has its top on the
floor and tiles each rectangular floor from its lowest corner (a doorway's sill is skipped). A wall on the 90-degree grid gets
yaw 0, 90, 180 or 270; any other wall gets its own yaw and `turned: true`.

**Tall walls are not stacked.** A wall piece must match the wall's height within `tolerance`: a two-storey wall (6 m) against 3 m
pieces is one `wall_height` finding for the span, not two pieces one on the other. Make the storeys separate brushes of the
height of the kit's wall, or add a taller piece to the kit.

**The fit.** Each run of wall between corners and openings is covered by the wall pieces whose lengths add up closest to it, fewest
pieces first; `scale: true` stretches the pieces of a run along their length to close an error up to `tolerance` (metres,
default 0.05). Walls that do not stand on a floor or that face the ground are left out unless `exterior: true`. Every place that
does not fit is a finding (`wall_gap`, `wall_height`, `corner_missing`, `corner_position`, `opening_unfit`, `floor_gap`,
`floor_shape`, `floor_missing`) with where it is (`from`, `to`), what is needed (`need`), the closest piece, by how much it
misses and a hint such as "add a door piece 1.00 m wide and 2.00 m high". Errors teach: a kit folder with no prefab, a prefab that
does not load or cannot be measured, and a kit with no wall piece are refused before anything changes. A fit of more than 20000
pieces (a floor of 20000 tiles, say) is refused whole, with no partial result: use bigger pieces or fit a smaller level.

`apply` is `"none"` (default: only report) or `"scene"`: the pieces are instantiated under one group entity named after the level
(`hall kit`; under `parent` when given). A second run replaces that group, tagged with the level path, and touches no other entity;
if a piece cannot be created, everything made is destroyed and the earlier group stays. It changes the open scene only, in one command call: the
editor's Undo takes it back as one scene step (the editor pushes that step only for `apply: "scene"`: a report with `apply: "none"` is no Undo step). The
pieces are placed in the level's own space, so pass the `LevelGeometry` entity as `parent` and they follow its transform. `review: true` draws a ground plan of each unfit place (at most 12) into
`<level>.kitfit/gap<N>.png` (the `gap<N>.png` files of an earlier run are removed first) and makes one `review.sheet`, labelled `<kind> #<N>` with the full places in its `meta`; where `review.sheet` is not available the answer says so.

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
| `lightmapScale` | 0 to 16, default 1. Stored on the component; nothing reads it in this version. |
| `guideEntity` | The `CharacterController3D` entity whose jump height and reach the editor draws as guides; empty = the first one in the scene. |
| `baked` | The folder written by `level.bake` (`assets/levels/<name>`); empty = the level is built live from the document. While that bake is fresh the columns are drawn from its files; the collider and the occluders are always built live ("Baking a level"). |

It needs the Mesh3D feature. The entity's transform moves, turns and scales the whole level.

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

**Edits.** The document is read again when `document` changes, when the entity is edited (its revision changes) and `collision`,
`occluders`, `baked` or the file's size or time differ from what was built (dragging the level in the editor changes the revision
every frame and reads nothing), and, in play and in the editor, about twice a second when the file's size or time changed.
Reading the same document again changes nothing. A
changed one rebuilds only the columns that the changed, added and removed brushes overlap, before and after (a brush's name,
tags, group and `locked` are not geometry); a change of `cellSize`, of the material slots or of the order of the brushes rebuilds
every column, and so does switching `collision` or `occluders`. A rebuilt column keeps its entity and its mesh id (the mesh's
version grows, so the renderer and the physics refresh in place), and a column whose new mesh is identical is not written at all.
The first build of a level, and the build after a new `cellSize` or `materials` table, takes up to 256 columns per call (a bigger level appears over several calls, its colliders with its last column); later edits build 16 columns per fixed step, counted and not timed, so
a big edit finishes in the same number of steps on every machine whatever the frame rate (in the editor's edit view, where nothing
steps, every frame builds them).

**Errors.** A document that cannot be read or is not valid keeps the level as it was and reports the error (with its JSON pointer)
once in the log. A column that cannot be built (a boolean that fails, the scene's mesh budget) keeps its last good mesh, reports
once, and is tried again at the next edit. A level may cover at most 4096 columns and 1 048 576 (brush, column) pairs, checked
before anything is allocated: raise `cellSize` or split the level into several documents, each on its own `LevelGeometry` entity.
The scene as a whole keeps at most 16384 procedural meshes, about 4 million vertices and 24 million indices over all of them
(`MeshStore`); a level uses one mesh per column, two with `occluders`.

## Baking a level

`level.bake {"path": "assets/levels/town.level.json"}` builds every column the way `LevelGeometry` builds it live and writes, in
`assets/levels/town/` (`out` chooses another folder under `assets/`):

- `cell_<x>_<z>.glb`, one per column that has geometry (`cell_-1_0.glb` for a negative coordinate): POSITION, NORMAL, `TEXCOORD_0`
  (the level's own texture coordinates), `TEXCOORD_1` (a lightmap unwrap, every vertex inside 0..1) and one primitive per material
  slot, with the slot's colour, roughness, metalness and texture. The files are ordinary models: `lightmap.bake` takes them like
  any `.glb` (it reads the unwrap from `TEXCOORD_1`).
- `town.levelbake.json`, the manifest (`factoria.levelbake/1`): the document, the versions of the meshing and of the unwrap, and
  for each column its file, size, SHA-256, bounds and the hash of the part of the document it was made from. Names, tags, groups
  and a brush's lock are not part of that hash.

The same document always gives the same bytes. A bake builds only the columns whose hash changed, does not rewrite a file whose
bytes are the same, writes `assets.json` (the provenance of each file and the recipe on the manifest, so `assets.regenerate`
and `project.validate` know when it is stale) and the manifest LAST, and deletes the files of columns the document lost (only
ones the old manifest lists; a file that cannot be deleted stays, with a warning and its `assets.json` entry). A bake that stops half-way (a file open elsewhere on Windows) leaves the old manifest, with the columns it had already written changed: run it again. A file in the folder that no bake of this level made is never replaced unless `overwrite`.
`dryRun` builds and reports without writing anything. A column of more than 250000 triangles is an error that says to use a
smaller `cellSize`.

**Using it.** Put the folder in `LevelGeometry.baked`. A bake is **fresh** when the manifest lists every column of the document
with the hash the document gives now, each file has the size the manifest says, and the versions match (the tools, `level.bake`,
`project.validate` and `factoria export`, also compare each file's SHA-256); then each column's
`MeshRenderer` draws its file. It is **stale** when a hash or a size differs and **missing** when the manifest or a file is gone;
the level is then built live from the document and the log gets ONE warning that says why and the command to run
(`factoria call level.bake ...`). A running game compares sizes, not contents (it must not read every file at each poll): a file edited by hand to the same size is not noticed there, and a corrupt `.glb` of the right size leaves its column invisible while its live collider stays. `project.validate` catches it (the hash differs), and `level.bake` writes it again.
The bake is looked at again when the document, the manifest or `baked` changes.

**The collider and the occluders are always built live** from the document, never from the baked files: a level with
`collision` = `mesh` or `occluders` on keeps its live mesh next to the picture, and one with neither builds nothing live while
the bake is fresh. `project.validate` warns about a `LevelGeometry` whose `baked` is stale or missing, and `factoria export`
bakes again the levels that were baked before and are stale (a level never baked is left alone; a bake record outside `assets/` is skipped with a warning).

**Limit: a slot's `material`.** A `MeshRenderer` draws a mesh with one material, so a slot that names a `*.material.json`
is not applied per face, live or baked: every slot draws with its own colour, texture, roughness and metalness. The manifest lists
those slots (`slotsWithMaterialFile`) and the result of `level.bake` warns about them.

## From greybox to a model (`level.to_model`)

A blockout that turns out to be the final shape of a prop or a building does not have to be rebuilt by hand:
`level.to_model {path, out}` writes an editable `*.model.json` (`out` under `assets/`) from the level, then bakes it like
`model.bake` (the `.glb` and its recipe in `assets.json`, so `assets.regenerate` keeps it current).

| What the model has | How |
|---|---|
| One node per brush, in list order | A `mesh` node reading the brush's closed solid, written next to the document in `<out without .model.json>.brushes/0000.glb`..., with the level's world-space uvs and one submesh per material slot. With `primitives: true` a plain box (no clips, corners or face materials) is a `box` node instead (size and position editable; its uvs are the model's own). |
| The same solid | `boolean` nodes in the order the level builds: a run of add brushes is one `union` with what is built so far, a run of subtract brushes is one `difference` (everything before minus the run). A subtract before the first add cuts nothing and is left out (a note says so). |
| Parts = material slots | Each slot a brush uses is a part and a material of the model (colour, texture, roughness, metalness of the slot). A slot that names a `*.material.json` loses that file: the note says which. |
| A bevel | A `bevel` modifier over everything: `bevel: {width: 0.03, angle: 35, segments: 2}` by default, `bevel: false` for the level's sharp edges. |
| A wear pass | A `uv` atlas and `texturing.wear` (worn `edges`, dirt in the `cavity` corners, `dust` on what looks up), `wear: {edges, cavity, dust, amount, seed}`; `wear: false` adds none. Wear is painted into a texture, so a model with wear has a new unwrap: its uvs are not the level's tiled ones. With `wear: false` the level's uvs are kept. |

Brushes whose bounds touch (chains of them, in the level's order) form a cluster, and each cluster is its own chain of booleans
under one top `union`, so a level of many separate rooms stays shallow; inside a cluster every change between add and subtract
runs is one level of nesting, and the bevel is one more (`bevel: false` saves it). `group` restricts it to one group of the
level (and the groups below it); brushes of other groups that cut it are not applied. A
level too big for one model document (2048 nodes, 400000 triangles in a boolean, 16 levels of nesting) fails with a message that names `group`. The result gives the node and part counts, the baked output, and the
volume and triangle count of the model beside the level's own solid (`levelSolid`, `model`, `model.volumeDifference`: about 0 with
`bevel: false`); `notes` lists everything the model cannot say exactly. An existing model document is replaced only with
`overwrite: true` (a file that is not a model document never is, whatever the flags); `dryRun` writes nothing and `bake: false`
writes the document without the `.glb`. A `.glb` or a brush file that exists and was not made by a model document (the `.glb` baked by `model.bake`, a brush file the
document that is there reads) is never replaced either: the command stops before it writes anything. Brush files of an earlier run
that the new run does not write stay where they are. The `.glb` must have been baked from this same document, and paths are
compared as written once normalised (`./`, back slashes, and case where the file system ignores it). A run that stops while it
writes (a full disk) can leave brush files without the document: the next run refuses with the folder to delete. The nodes of the
document are not in the order of the level's brushes: a hollowed room is folded as one chain.

```json
{"command": "level.to_model", "args": {"path": "assets/levels/hut.level.json", "out": "assets/models/hut.model.json",
                                         "bevel": {"width": 0.02}, "wear": {"dust": false}}}
```

Use `level.to_model` for a prop or building that is finished as a model (a texture painted by hand, a LOD chain, `model.edit`);
keep the level document and `level.bake` for a level that is played as it is. The model is a copy: editing the level afterwards
does not change it until `level.to_model` runs again with `overwrite: true`.

## Determinism

The document has no clock and no random numbers: the same text parses to the same document and writes back to the same text on
arm64 and x86. Brushes are combined in list order, never by size or thread.
