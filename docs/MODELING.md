# 3D models as data: `*.model.json`

A model document is a small JSON file that is the SOURCE of a 3D model: a tree of operations (parametric primitives, shapes
turned or swept from a profile, modifiers that change the mesh of their children, groups, and a transform on any node) with
named parts, materials and vertex colours. The `.glb` a `MeshRenderer` draws is BAKED from
it next to the document (`door.model.json` -> `door.glb`), the way the other offline makers write their files
([ASSETS.md](ASSETS.md)). You change the model by changing the document and baking again; nothing needs a GPU, a window,
Blender or any other program, and the same document gives the same bytes.

```json
{
  "format": "factoria.model/1",
  "doc": "A wooden door with a brass knob.",
  "materials": {
    "wood": {"color": [0.55, 0.35, 0.2, 1], "roughness": 0.8},
    "brass": {"color": [0.8, 0.65, 0.3, 1], "metallic": 1, "roughness": 0.3}
  },
  "nodes": [
    {"op": "box", "id": "panel", "size": [1, 2, 0.08], "align": "bottom", "part": "door", "material": "wood"},
    {"op": "sphere", "id": "knob", "radius": 0.05, "position": [0.4, 1, 0.07], "part": "knob", "material": "brass"}
  ]
}
```

`factoria call model.bake '{"path":"assets/models/door.model.json"}'` builds it and writes `assets/models/door.glb`.
`factoria call model.create '{"path":"assets/models/door.model.json","nodes":[...]}'` writes the document (checking it first)
and bakes it. The schema is `schemas/model.schema.json`; `$schema` may point at it for editor completion. `model.info {}`
returns the same catalog this page describes, with every field, range and default.

## Pages

- [Modeling: shapes](modeling/MODELING_SHAPES.md): Primitives, profile shapes, drawn outlines, buildings from a footprint, trees, modifiers and sdf.
- [Modeling: editing, UVs and texturing](modeling/MODELING_EDITING.md): Selections and edits, UVs, parts, materials and texturing.
- [Modeling: game-ready models and tools](modeling/MODELING_GAME.md): Game-ready models, preview and check, the Model panel and cleaning an imported mesh.
- [Modeling: meshes along a spline](modeling/MODELING_SPLINES.md): Roads, rails, walls, fences, pipes, repeated models and cables that follow a `Spline`, with colliders, made again when the spline is edited.
- [Modeling: levels made of brushes](modeling/MODELING_LEVELS.md): Greybox levels (`*.level.json`): the format, the brush kinds with the names of their faces, material slots, limits and the `LevelGeometry` component.
- [Modeling: voxel documents](modeling/MODELING_VOXELS.md): Models made of cubes (`*.voxel.json`): the format, the `voxel.*` commands with their undo, voxelising a glTF model, and the `VoxelVolume` and `SpriteStack` components.

## The document

| Field | Meaning |
|---|---|
| `format` | `"factoria.model/1"`. Required. |
| `doc` | A sentence for people and AIs; unused by the evaluation. |
| `output` | `{"path": "assets/..../name.glb"}`: where to bake. Default: the document's name with `.model.json` replaced by `.glb`. `model.bake` refuses a path outside `assets/`. |
| `knobs` | `{name: {default, min?, max?, step?, choices?, doc}}`: named values that nodes and materials refer to with `{"$knob": name}`, so one document is a kit of models (below, "Knobs"). Left out: no knobs, and the document reads as it always did. |
| `materials` | `{name: {color, texture, metallic, roughness, emissive, doubleSided, blend, alphaMode, alphaCutoff}}`, the materials nodes refer to by name. The fields are those of a `mesh.save` material (docs/SCRIPTING.md, "Procedural meshes"); `texture` is a project file. A model material can also carry the other maps of a glTF material, as project files: `metalRoughTexture`, `normalTexture` (`normalScale`), `occlusionTexture` (`occlusionStrength`) and `emissiveTexture`; a procedural mesh takes none of them, they cannot be combined with `textureRect`, and a `texturing` section leaves them out of the `.glb` with a warning (its atlas replaces the uvs they were made for). |
| `uv` | How the model gets its UVs (below, "UVs"). Left out: every primitive keeps its own UVs (the list in "UV coordinates"). |
| `nodes` | The tree, in order. Required, at least one node that makes a triangle. At most 2048 nodes (groups and modifiers included) and 16 levels of nested groups and modifiers. |

### Nodes

Every node is an object with an `op` and these fields (a field that is left out has its default):

| Field | Meaning |
|---|---|
| `op` | The operation: a primitive, a modifier or `group`. |
| `id` | A name for the node, unique in the document (letters, digits, `_`, `.`, `-`, up to 64). `model.edit` finds a node by it, and it stays when the tree changes. `model.create` and `model.edit add` give a node without one an id such as `box_1`. |
| `note` | A sentence about the node; unused by the evaluation. |
| `enabled` | `false` skips the node and everything below it, without deleting it. Default `true`. |
| `part` | The name of the part this node and the nodes below it belong to (see "Parts"). |
| `material` | A key of the document's `materials`. Inherited by the nodes below. |
| `color` | Vertex colours: `[r, g, b]` or `[r, g, b, a]` in 0..1, or `"#rrggbb"` / `"#rrggbbaa"`. Inherited by the nodes below. |
| `position`, `rotation`, `scale` | The node's transform, relative to its parent. `position` in metres. `rotation` in degrees, `[x, y, z]` (pitch, yaw, roll), applied roll first, then pitch, then yaw. `scale` is a number or `[x, y, z]`; a negative entry mirrors the node (the triangles are turned so they still face out). |
| `align` | Primitives only (`lathe`, `sweep` and `loft` included; not modifiers or groups): `"center"` (default: the primitive's bounding box is centred on its origin), `"bottom"` (it stands on y = 0) or `"top"` (it hangs from y = 0), along Y, before `position` moves it. |

The transform is scale, then rotation, then position, so a rotated node turns about its own origin. A group's transform
applies to everything inside it.

### Coordinates, winding and normals

Metres, right-handed, +Y up, as everywhere in the engine. Triangles are counter-clockwise seen from outside and every
normal points out of the solid. A mirrored node keeps that. Every primitive is built centred on its origin (`text` starts at its
baseline); use `align` and `position` to place it.

## Wind data

A mesh can carry four wind weights per vertex, for a vertex shader that moves trees and plants (`ModelMesh.windData`,
`MeshData.windData`). A baked `.glb` writes them as `COLOR_1` (the second vertex colour, RGBA floats), and `read_gltf_mesh` reads them
back, so a custom material that lists `"color1"` in its `vertexAttributes` (docs/SHADERS.md) sees them in `vertex()`:

| Channel | Meaning |
|---|---|
| `r` | Trunk bend: 0 at the foot of the trunk, 1 at the top. The whole tree leans with it. |
| `g` | Branch weight: 0 where a branch starts, 1 at its tip. |
| `b` | Leaf flutter: 0 on wood, up to 1 on a leaf. |
| `a` | Phase from 0 to 1, one value per branch, so neighbouring branches do not move together. |

A mesh with no wind data has no `COLOR_1` at all. The `tree` node makes the channel when its `windData` is on. The model kernel keeps it
through `append` (a mesh that has none gives zeros), the modifiers that work on the welded surface (`bevel`, `subdivide`, the edits),
`weld`, `gameReady` merging and the LODs (a reduction weighs it like the vertex colours, so a surviving vertex keeps data that follows
the surface), and `mesh.update` keeps it when the new data gives none. `boolean` does not carry it: do not cut a tree.

Wind data comes only from the `tree` node and from `.glb` files that carry `COLOR_1`. The run-time mesh commands do not take or
report it: `mesh.create` and `mesh.update` read no `windData` field (a mesh made from JSON arrays has none, and `mesh.update` keeps
what the mesh already had), and the info of `mesh.info` has no `hasWindData`. To get wind weights, bake a model document
(`tree.create`, `model.bake`); a `.glb` that carries `COLOR_1` keeps it when it is loaded as a model.

## Knobs

A document can declare KNOBS: named values (a number, a choice, a colour, a switch) that nodes and materials refer to
instead of a literal. The document then describes a kit, a whole family of models, and one bake picks a member of it by
giving other values for the knobs. A document with no `knobs` section reads, bakes and measures exactly as before.

```json
{
  "format": "factoria.model/1",
  "doc": "A small house kit: width, roof slope, how worn the walls are and which wall material.",
  "knobs": {
    "width": {"default": 4, "min": 2, "max": 8, "step": 0.5, "doc": "Width of the house in metres."},
    "roofPitch": {"default": 30, "min": 10, "max": 45, "step": 5, "doc": "Slope of each roof slab in degrees."},
    "wear": {"default": 0.3, "min": 0, "max": 1, "doc": "0 is new (smooth walls), 1 is weathered (rough walls)."},
    "palette": {"default": "stone", "choices": ["stone", "timber", "plaster"], "doc": "The material of the walls."}
  },
  "materials": {
    "stone": {"color": [0.5, 0.5, 0.5, 1], "roughness": {"$knob": "wear", "scale": 0.5, "offset": 0.5}},
    "timber": {"color": [0.45, 0.28, 0.12, 1], "roughness": {"$knob": "wear", "scale": 0.4, "offset": 0.6}},
    "plaster": {"color": [0.9, 0.85, 0.75, 1], "roughness": {"$knob": "wear", "scale": 0.3, "offset": 0.7}},
    "tile": {"color": [0.6, 0.2, 0.1, 1], "roughness": 0.7}
  },
  "nodes": [
    {"op": "box", "id": "walls", "size": [{"$knob": "width"}, 2.4, 3], "align": "bottom", "part": "walls",
     "material": {"$knob": "palette"}},
    {"op": "group", "id": "roof", "part": "roof", "material": "tile", "position": [0, 2.4, 0], "children": [
      {"op": "box", "id": "roofLeft", "size": [{"$knob": "width", "scale": 0.6}, 0.15, 3.4],
       "position": [{"$knob": "width", "scale": -0.22}, 0.5, 0], "rotation": [0, 0, {"$knob": "roofPitch"}]},
      {"op": "box", "id": "roofRight", "size": [{"$knob": "width", "scale": 0.6}, 0.15, 3.4],
       "position": [{"$knob": "width", "scale": 0.22}, 0.5, 0], "rotation": [0, 0, {"$knob": "roofPitch", "scale": -1}]}
    ]}
  ]
}
```

- **Declaring.** `knobs` is an object whose keys are the knob names (letters, digits and `_`, starting with a letter, up
  to 64 characters; at most 256 knobs). Each knob has a `default` and a `doc` (both required; the doc is the sentence
  people and AIs read in `model.info` to know what the knob changes). The type of a knob is the type of its default:
  `number`, `string`, `boolean` or `color` (a `[r, g, b]` or `[r, g, b, a]` list, or a `"#rrggbb"` text). A number knob
  may have `min`, `max` and `step` (above 0; a hint for a slider, not enforced); a number, text or colour knob may have
  `choices`, a list of the values it may take (the default must be one of them). Fields other than these are errors.
- **Using.** Anywhere in the document (a node, a material, `uv`, `texturing`, `vertexColors`, `gameReady`) a value may
  be `{"$knob": "width"}`. It is replaced by the knob's value BEFORE the document is checked, so every range and every
  default of the field it stands in applies to the resolved value, and the evaluator sees an ordinary document. For a
  number knob, `{"$knob": "width", "scale": 0.6, "offset": 0.1}` gives `value * scale + offset` (`scale` 1 and `offset`
  0 when left out). A reference may stand for a whole value (`"material"`, `"size"`) or one entry of a list
  (`"position": [{"$knob": "width"}, 0, 0]`). `schemas/model.schema.json` allows a reference in every node field and in
  every material value.
- **Overriding.** `model.bake`, `model.preview` and `model.info` take `knobs: {name: value}`: the values replace the
  defaults for that one call. A value is checked like a default (type, `min`, `max`, `choices`). The file is not
  changed; to change a default write it: `model.edit {path, op: "knob", knob: "width", values: {default: 5}}`.
  `fa::parse_model_doc` and `fa::load_model_doc` take the same overrides as a `ModelKnobValues` map.
- **Mistakes** are reported with the JSON pointer of the reference, for example `/nodes/0/size/0`: an unknown knob
  (with "did you mean" over the declared names), a value of the wrong type, a value below `min`, above `max` or
  outside `choices`, and `scale` or `offset` on a knob that is not a number. A problem that the resolved value causes
  in its field names the knob and the value that gave it. An override for a knob the document does not declare is
  reported at `/knobs/<name>`. A knob that nothing refers to is a WARNING, not an error: `knobWarnings` in
  `model.info` and `model.edit`, and a warning in `project.validate`.
- **Example: a tree you can vary.** A `tree` node reads knobs in every field, nested ones too, so one document is a whole forest:

  ```json
  {"format": "factoria.model/1",
   "knobs": {"seed": {"default": 1, "min": 0, "max": 999, "step": 1, "doc": "Which tree: each seed grows a different one."},
             "height": {"default": 6, "min": 3, "max": 14, "doc": "Height of the trunk in metres."},
             "spread": {"default": 55, "min": 20, "max": 90, "doc": "Angle in degrees of the main branches from the trunk."}},
   "materials": {"bark": {"color": [0.45, 0.35, 0.27, 1]}, "leaf": {"color": [0.3, 0.55, 0.2, 1], "doubleSided": true}},
   "nodes": [{"op": "tree", "preset": "oak", "seed": {"$knob": "seed"}, "height": {"$knob": "height"},
              "levels": [{"count": 7, "angle": {"$knob": "spread"}, "length": 0.5, "gravity": 0.1}]}]}
  ```

  `model.bake {path, knobs: {seed: 7, height: 9}}` writes that tree; `model.variants` bakes a row of them. The `tree` node is described in
  [Modeling: shapes](modeling/MODELING_SHAPES.md#trees-tree).
- **Baking.** `model.bake {path, knobs}` writes the `.glb` of that member of the kit and records the overrides in the
  recipe in `assets.json`, so `assets.regenerate` and `factoria export` rebuild the same member when the document
  changes (if the recorded values no longer fit the document, the bake uses the defaults and says so in a warning).
  `knobs` needs a `path`: it belongs to one document. `model.bake {path}` with no `knobs` keeps the values the last
  bake of that document recorded; `knobs: {}` goes back to the defaults. Staleness compares the document, not the
  knob values.
- **Editing.** `model.edit` has three more ops. `knob` adds the knob named by `knob` (with `values`: its fields) or
  merges `values` into an existing one (a null value removes a field). `remove_knob` removes `knob`; it is refused, and
  nothing is written, while a node still refers to it. `bind` points a field of the node `target` at a knob:
  `{path, op: "bind", target: "roofLeft", param: "rotation/2", knob: "roofPitch", scale?, offset?}`, where `param` is
  a field name, or a field name and an index of a list the node already has (`size/0`). The whole document is checked
  before anything is written.

## Variants

`model.variants {path, count?, vary?, ranges?, seed?, out?, preview?, dryRun?, overwrite?}` draws `count` (1 to 24, default 4)
distinct sets of knob values from `seed` and writes each as its own small document, `<name>.v<k>.model.json` next to the source (or in
`out`), with its knob defaults set to the drawn values, plus a preview picture `<name>.v<k>.preview.png` (the model.preview turntable;
`preview: false` skips it). The same document and seed give the same variants on every machine.

- **What varies.** By default every number, choice and colour knob; name knobs in `vary` to vary only those (a boolean varies only when
  named). A number is drawn between `min` and `max` and snapped to the knob's `step` (a knob with whole-number default, min and max and no
  `step` moves by 1); `ranges: {knob: [min, max]}` narrows the declared range of a number knob, never widens it (a range on a knob whose values are not numbers, such as a text choice, a colour or a boolean, is an error that says so). A choice is drawn among its `choices`, a
  colour among its choices, or as a small hue, saturation and value change of its default.
- **Duplicates.** A set that was already drawn is skipped. When the knobs allow fewer distinct sets than `count`, fewer come back and
  `warnings` says so.
- **Files.** Nothing is overwritten unless `overwrite: true` (a variant you kept may have been edited; a preview picture left by a run that
  stopped before its document is drawn again, it does not count as a file in the way); `dryRun` returns the knob values
  and paths and writes nothing. A document with no knobs is refused, and the error says how to add one with `model.edit` (`op: "knob"`).
- **Choosing.** The result carries `reviewSheet`, the `items` of a `review.sheet` call: one `model` item per variant, marked
  `candidate: true`, drawn through the model.preview code with its knob values in the label. The person answers with one number;
  `review.pick` bakes the kept variant (`model.bake` with its knobs, so the recipe in `assets.json` records them) and moves the
  other variant documents to the review drop folder. The variant documents are ordinary `*.model.json` files: `factoria export` bakes
  every one still in the project, so delete the ones you do not want.

## Trees

`tree.create {path, preset, seed?, height?, impostor?, overwrite?, dryRun?}` makes a plant ready for a game in one call: `preset` is
`oak`, `conifer`, `palm`, `bush`, `dead` or `grass`. It writes `<name>.model.json` with one `tree` node, the textures `<name>_bark.png` and
`<name>_leaf.png` (`assets.generate_texture` with the presets `bark`, `leaf` and `grass`), and bakes it. The document has:

- knobs `seed`, `height`, `trunkRadius` (not for bush and grass), `detail` (the pieces of the trunk and branches), `leafSize` and
  `leafDensity` (not for dead), each with `min`, `max` and `step`, so the editor's sliders, `model.edit` and `model.variants` work on it
  (`model.variants` on it draws a forest). The number of branch levels is a list in the node, not a knob: edit the node's `levels`.
- the materials `bark` and `leaf`. The leaf is `doubleSided`, `alphaMode` `clip` and has `leaf: {transmission: 0.6, falloff: 2}`, the light
  through leaves (docs/rendering/RENDERING_LIGHTING.md, "The light through leaves").
- `gameReady`: the foot of the trunk is at the origin (the grower puts it at y = 0, so `origin` stays `keep`), `merge`, ONE lower level
  (`<name>.lod1.glb`, 30% of the triangles, from 6 times the height away) and, except for bush and grass, a capsule collider of the
  `trunk` part only, so the crown does not block. The decimation of leaf cards is rough: for a cleaner far level, bake a second document
  with a lower `leafDensity` (docs/modeling/MODELING_SHAPES.md, "Trees").

With `impostor: true` it also bakes the impostor atlas of the model (`model.bake_impostor`: 12 views, hemiOctahedral; from the lower
level when the model has too many triangles). The result lists the files that exist (`files`), the counts of the tree (`trees`, also in
`model.info`'s measurements) and `warnings`; it refuses to replace files without `overwrite`, and `dryRun` writes nothing. To plant it,
put the `.glb` in a `Foliage`'s `meshes`: docs/BIG_WORLDS_TERRAIN.md, "Foliage". The `tree` node and its fields:
[Modeling: shapes](modeling/MODELING_SHAPES.md#trees-tree).

## Determinism

The same document gives the same mesh and the same `.glb` bytes on every platform. The kernel builds with `+ - * /`, `sqrt`
and the engine's own `fa::det` trigonometry, nodes are evaluated in document order, and the only outside input is the font of
a `text` node: an engine font is data the binary ships; a project `.ttf` is a file the recipe records.

## Commands

| Command | What it does |
|---|---|
| `model.info {}` | The catalog: operations with their fields (type, range, default, doc), and the fields every node takes. |
| `model.info {path, knobs?}` (or `{document}`) | Checks a document, returns the tree (pointer, op, id, part, material), its knobs (name, type, default, value, range, choices, doc, where used; see "Knobs"), where it bakes to, whether the `.glb` is fresh, and (unless `evaluate` is false) measurements: vertices, triangles, bounds and size, closed surface, volume, and the triangles and bounds of each part. A document with mistakes returns `valid: false` and ALL its issues. |
| `model.select {path, node, faces? | edges?}` | Tries a face or edge selection chosen by meaning on the mesh a node receives and reports how many matched, their area or length, bounds and parts, with a teaching warning when nothing matched. |
| `tree.create {path, preset, seed?, height?, impostor?, overwrite?, dryRun?}` | A tree, palm, bush, dead tree or grass tuft: document with knobs, textures, LOD and trunk collider, baked (see "Trees"). |
| `model.create {path, nodes?, materials?, knobs?, uv?, texturing?, vertexColors?, output?, doc?, overwrite?, bake?}` | Writes a document (default: one box), gives the nodes ids, bakes it. |
| `assets.bake_directions {model, out, size, directions?, angle?, projection?, clips?, fps?, pixelSize?, palette?, knobs?, variants?}` | Draws the model from 1, 2, 4, 8 or 16 compass directions into a sprite sheet (a sheet per variant of its knobs, every clip of a glTF) for 2D, top-down and isometric games (docs/assets/ASSETS_BAKE_DIRECTIONS.md). |
| `rock.cliff {scene, path, spline \| terrain, edge?, inset?, height?, depth?, step?, seed?, strata?, entity?, collider?, voxelSize?, bake?, place?, dryRun?, overwrite?}` | Writes a `cliff` model (a wall of rock with strata and noise) along a `Spline` of the scene or the edge of a `Terrain3D`, bakes it with its LOD1 and places an entity with a mesh collider (`place: false` returns `position` only). See [Modeling: shapes](modeling/MODELING_SHAPES.md#cliffs). |
| `rock.create_set {path, kinds?, count?, seed?, sizes?, weights?, texture?, bake?, dryRun?, overwrite?}` | Writes `count` rocks of each kind (`boulder`, `stone`, `gravel`: `sdf` kits with noise and `strata`, knobs drawn from `seed` like `model.variants`), bakes each `.glb` with its `.lod1.glb` and returns `meshes: [{mesh, weight}]` for a `ScatterRule`. See [Modeling: shapes](modeling/MODELING_SHAPES.md#rocks-and-rock-sets). |
| `model.from_outline {path, points \| image, holes?, profile?, back?, thickness?, width?, resolution?, size?, tolerance?, alphaThreshold?, shapes?, overwrite?, bake?, dryRun?}` | Writes a document with an `outline` node from a list of points or from the shape of a picture, and bakes it. See [Modeling: shapes](modeling/MODELING_SHAPES.md#outlines-outline-and-modelfrom_outline). |
| `model.edit {path, op, ...}` | `add` (`node`, `parent?`, `index?`), `set` (`target`, `values`; a null value removes a field), `remove` (`target`), `move` (`target`, `parent?`, `index?`), `document` (`doc`, `output`, `materials`, `knobs`, `uv`, `texturing`, `vertexColors`, `gameReady`; each replaces the whole field, null removes it), `knob` (`knob`, `values`), `remove_knob` (`knob`) and `bind` (`target`, `param`, `knob`, `scale?`, `offset?`; see "Knobs"). `target`  and `parent` are a node id or a JSON pointer such as `/nodes/1/children/0`. The whole document is checked before anything is written. Then it bakes again (with `bake: false` the result carries a `warnings` entry when a morph of the document no longer evaluates after the edit). |
| `model.uv {path, set?, replace?, clear?, bake?, overwrite?, picture?}` | Gives the model UVs: merges `set` into the document's `uv` section (or replaces or clears it), checks the whole document, bakes the `.glb` again and returns the measurements and the layout picture. With neither `set` nor `clear` it only measures. See "UVs". |
| `model.paint.stroke {path, points?, radius?, paint?, erase?, stencil?, mirror?, parts?, faces?, layer?, ...}` | Paints on the surface: 3D points and a radius in metres paint base colour, roughness, metal, height or emission across uv seams, then bakes. See [Modeling: editing](modeling/MODELING_EDITING.md#painting). |
| `model.paint.layer {path, op, layer, ...}` | The painted layers: `add`, `remove`, `order`, `opacity`, `blend` and `fill`. See [Modeling: editing](modeling/MODELING_EDITING.md#painting). |
| `model.paint.info {path}` | The painted layers and channels of a model, with their image documents and pictures. |
| `model.face {path, detect?, replace?, set?, remove?, bake?}` | Sets the document's `face` section (eyes, mouth, jaw hinge, brows, nose): `detect` finds them from the parts named like them or from a head part's front, `set` and `remove` change single landmarks by hand. Reports `source` and `confidence` per landmark. The document changes, so an existing .glb is baked again (`bake: false` leaves it stale until `model.bake`). See "Face regions". |
| `model.morph.add {path, name, from, defaultWeight?, bake?}` | Adds a morph target to the document's `morphs` section. `from` is one source: `{knobs}`, `{doc}`, `{mesh}`, `{ops}` or `{generator}`. It evaluates the model and the source before writing, so a failure writes nothing, and reports the moved vertices and the largest move. An existing .glb is baked again (`bake: false` leaves it stale). See "Morph targets". |
| `model.morph.list {path}` | The targets with source kind, moved vertices, largest move and default weight, and whether their count fits each graphics preset's active morph targets. |
| `model.morph.face {path, set?, strength?, replace?, bake?, dryRun?}` | Makes the face shapes (blinks, brows, jaw, smile, looks, the 14 visemes) from the face landmarks as `generator: face` morphs, keeping your own. See "Face morph targets". |
| `model.morph.remove {path, names}` | Removes targets by name (the section goes when the last one does) and bakes again. |
| `model.texture {path, set?, replace?, clear?, bake?, overwrite?, picture?}` | Edits the `texturing` section (triplanar material textures, ambient occlusion, fill layers of graph materials, wear and other generators, layer masks, decals, maps) the way `model.uv` edits `uv`, checks the whole document, bakes the model and its texture (an image document you can paint on) and returns the measurements and the texture picture. See "Texturing". |
| `model.decal {path, add?, remove?, clear?, bake?, overwrite?, picture?}` | Adds, replaces, removes or lists the decals of the `texturing` section; reports the texels each one painted. |
| `model.palette {path, set?, replace?, clear?, bake?, overwrite?, picture?}` | Edits the `vertexColors` section (style palette or your colours, a colour or gradient per part, flat low-poly faces, variation) and returns the report and the palette swatches. |
| `model.bake_maps {path, maps?, size?, samples?, distance?, thicknessDistance?, edgeAngle?, edgeWidth?, picture?}` | Measures the occlusion, curvature and thickness maps (and position and normal, on request) that texturing masks are built from and returns them as a picture. Writes nothing; keep a map with `texturing.maps.write`. |
| `model.import_clean {source, out?, height? | reference? | scale?, platform?, triangles?, remesh?, ...}` | Cleans a `.glb`, `.gltf` or `.obj` (weld, floating pieces, scale, ground-centre origin, optional remesh, decimation to the platform budget, unwrap) into a baked model document with a `mesh` node, and reports what it did. See "Cleaning an imported mesh". |
| `model.retopo {path, faces, symmetry?, keepHard?, out?, bake?, uv?, overwrite?}` | Remakes a dense mesh or model document as a light quad mesh with uvs in a new document, and bakes the original's normal, occlusion, colour, metal-rough and emissive maps onto it. See "New topology with the original's detail". |
| `model.game_ready {path, origin?, merge?, lods?, lodChain?, collider?, platforms?, clear?, bake?}` | Sets the game-ready settings of a document (each value given replaces that setting; null removes it; `clear` removes all), then bakes the `.glb`, LODs, collider and prefab. With no setting it only reports the budget check. See Game-ready models. |
| `model.generate_lods {model, levels?, ratios?, errors?, maxError?, screenSizes?, minTriangles?, lockBorder?, normalWeight?, uvWeight?, dryRun?, bake?, overwrite?}` | Turns on `gameReady.lodChain`, an automatic chain of simplified LODs drawn by screen size, bakes it and reports triangles, error and screen size per level. See docs/BIG_WORLDS_LOD.md, "Automatic LOD chain". |
| `model.bake {path?, knobs?, force?, dryRun?, overwrite?}` | Builds the documents whose `.glb` is missing or stale (one with `path`; `force` also the fresh ones). `knobs: {name: value}` (needs `path`) bakes that member of a kit and records the values in the recipe. Writes the `.glb` the way `mesh.save` writes a mesh, with provenance and a recipe in `assets.json`. |
| `voxel.bake {path, frame?, layers?, smooth?, smoothing?, ambientOcclusion?, lods?, voxelSize?, dryRun?, overwrite?}` | Bakes a `*.voxel.json` document into `<name>.glb` (one material per palette colour that differs, the document's pivot cell at the model origin), `<name>.palette.png` and, with `lods`, `<name>.lodN.glb` (each level halves the cells). Returns the measurements, a `meshRenderer.lods` hint, the box cover as a `collider` hint (`boxes`) and a recipe in `assets.json`, so a changed document makes it stale like a model. Emissive palette entries are not baked (one warning lists them). `factoria export` bakes again the documents that were baked before and are stale; a document never baked (one a `VoxelVolume` meshes at run time) is left alone, and `project.validate` warns about a lost bake file or an unrecorded `.glb`. |
| `model.variants {path, count?, vary?, ranges?, seed?, out?, preview?, dryRun?, overwrite?}` | Draws `count` distinct knob sets from `seed` and writes each as `<name>.v<k>.model.json` with a preview picture; the result carries the `review.sheet` items to choose one. See "Variants". |
| `model.hair_cards {path, region, guides, density?, rig?, ...}` | Grows hair cards in one call: the `hair_cards` node (or changes it, by `name`), the strand picture next to the model, a hair material (alpha clip, double sided), the bake, and with `rig` the chain of bones the cards follow when SpringBones runs; returns the counts and a picture. See "Hair cards" in MODELING_EDITING.md. |
| `model.preview {path \| document, knobs?, views?, yaw?, pitch?, cell?, mode?, figure?, ground?, part?, out?, overwrite?}` | A turntable sheet PNG (4 to 8 views, shaded and/or wireframe) beside a 1.8 m figure, with the triangle count and size; returns the picture and `stats`. Read-only. See "Looking at a model". |
| `assets.validate_model {path, ignore?, samples?}` | Checks a `.glb` / `.gltf` (accessors, indices, NaN, normals, joints and weights, UVs, units, up axis, unused data) and reports each fault with where and the fix, even when the importer would refuse the file. Read-only. |
| `level.to_model {path, out, group?, bevel?, wear?, bake?, primitives?}` | Writes a greybox level (or one group of it) as an editable model document: a node per brush, `boolean` nodes in the level's order, parts per material slot, a `bevel` and a wear pass; then bakes it. See `docs/modeling/MODELING_LEVELS.md`, "From greybox to a model". |
| `model.check {path \| document, expectedHeight?, tolerance?, platforms?, ignore?, samples?}` | Scale, origin, flipped and inconsistent triangles, open and non-manifold edges, degenerate triangles, the platform budgets (triangles, submeshes, morph targets and morphed vertices; morph findings for a `mesh` node whose glTF has targets), each finding with where, what and how to fix. Read-only; with no document it returns the catalog. With the path of a `.glb` or `.gltf` it only reports the model's [mesh clusters](assets/ASSETS_MESH_CLUSTERS.md). |
| `model.compare_reference {path \| document, image, view?, regions?, knobs?, out?, overwrite?}` | Draws the model from the side the reference picture shows and measures the silhouettes: overlap, outline distance and, per band of the height, overlap and outline direction, with a difference picture (orange model only, blue reference only). Several numbers, never one score. Read-only. See "Compare with a reference picture". |

`assets.regenerate` rebuilds a stale model, `project.validate` lists documents that do not load (an error per issue) or were
never baked (a warning), and `factoria export` bakes the stale ones first. A file at the output that no model document
baked is never replaced unless `overwrite` is true.

### Staleness

The recipe in `assets.json` records the hash of the document and of every file it reads (a project font, a material
texture). When any of them changes the `.glb` is stale: `model.info` says so, `project.validate` warns, and `model.bake` or
`assets.regenerate {"stale": true}` builds it again.

## Morph targets

A document can carry `morphs`: whole-mesh shapes (a smile, a wider body) that the baked `.glb` writes as glTF morph targets, so the
`MorphWeights` component and weight tracks of a clip drive them (docs/animation/ANIMATION_3D.md, "Morph targets"). Each entry is
`{name, from, defaultWeight?}` (name unique, 1 to 64 characters, `defaultWeight` 0 to 1, at most 256 entries, the targets the renderer keeps of a mesh; one draw blends at most 64 of them, those with the
largest weights). `from` has exactly one source:

- `{"knobs": {"width": 2}}`: the model evaluated with those knob values over the document's own.
- `{"doc": "assets/models/other.model.json"}`: another model document of the project, evaluated with its defaults.
- `{"mesh": "assets/models/sculpted.glb"}`: a .glb or .gltf of the project, read in the model's own coordinates (a file this engine baked is). It takes a single-part model baked with `gameReady.origin` `keep`: another origin or several parts change the vertex order or place.
- `{"ops": [{"op": "bend", "angle": 40}]}`: modifier ops wrapped around the whole document, the first one innermost.
- `{"generator": "name"}`: a generator that fills the target from the model (the face morph generator registers the face shapes); an unknown
  name is an error that lists the registered ones.

The rule: a source must give the same vertices in the same order as the model, only moved. When the model has a `uv` section
(any `method`), it runs once, on the model: a `knobs`, `ops` or `doc` source
is evaluated without it and takes the model's cut and uvs (a `doc` source's own `uv` section is not used), keeping its own
positions, normals and tangents. Its vertices and triangles are then compared with the model's before that cut. A `mesh` source is a finished
file, compared with the finished model. A source that changes the vertex count (a knob
that sets the rows, a `subdivide` op) fails with the pointer of the source and, for `ops`, the op that changes the count. A `doc` that
is the document itself, or a path outside the project, is an error. The sources are inputs of the bake recipe, so a changed source
makes the .glb stale and `assets.regenerate` rebuilds the same bytes. A target that moves no vertex is an error. A model baked with
`gameReady.merge` cannot carry morphs, because welding changes the vertex count (`origin` is fine): `model.morph.add` and `model.morph.face` refuse such a document before writing anything (set `merge: false` or run `model.morph.remove`). A rigged model (`rig.bake`) carries
the same targets. `model.check` reports `morph_invalid` when the section no longer evaluates or the document has both `merge` and morphs (it evaluates the morphs with the same `knobs` as the model), and `morph_budget` (a warning) when the face targets that a speaking face shows at once exceed a graphics preset's `maxActiveMorphTargets`.

The renderer keeps the strongest `maxActiveMorphTargets` of the graphics preset (4 low, 8 medium, 16 high, 64 ultra);
`model.morph.list` says per preset whether the targets fit. The commands change the document without an explicit undo, like `model.face`:
the file is the record.

### Face morph targets

`model.morph.face {path, set?, strength?, replace?, bake?, dryRun?}` makes the whole set of face shapes from the `face` landmarks
(`model.face {detect: true}` makes them), as `{"generator": "face", "shape": ..., "strength"?}` entries of `morphs`. `set` is `"all"`
(default), `"expressions"`, `"visemes"`, `"eyes"` or a list of names. It writes once, after evaluating every target, and bakes again. It
keeps your own morphs: a face target of the same name is skipped unless `replace`, and a hand-made morph of that name is an error (so is
any shape whose landmark is missing when you named it; `all` skips it and says why). It returns, per target, the moved vertices and the
largest move, the shapes it skipped, and the budget: the targets, an estimate of how many are active at once while speaking (up to
3 visemes, every channel shape, 2 eye looks) and whether that fits each preset. The names are the ones `LipSync` and `Face` find
(docs/animation/ANIMATION_FACES.md, "Names of the targets"), so a face made this way speaks with no table.

| Shapes | Landmarks | What moves |
|---|---|---|
| `blinkL`, `blinkR` | `eyeL` / `eyeR` | the upper lid region closes; with an `eyeL.part` eyeball part, that part is squashed to its middle line instead (the result says which) |
| `squintL`, `squintR` | `eyeL` / `eyeR` | the region around the eye narrows |
| `lookLeft`, `lookRight`, `lookUp`, `lookDown` | `eyeL.part` and `eyeR.part` | the eyeball parts turn; skipped (with a note) when the eyes are not separate parts |
| `browUpL`, `browUpR`, `browDown`, `browInnerUp` | `browL`, `browR` | the brow regions |
| `jawOpen` | `jaw` | the head's vertices below the mouth line turn about the jaw hinge, with full weight up to 0.7 of the jaw radius (the chin turns the whole angle); a neck that is its own part never moves, one fused into the head mesh may |
| `smile`, `frown`, `mouthWide`, `mouthRound`, `cheekPuff` | `mouth` | the mouth corners, lips and cheeks |
| `sneer` | `nose` | the nose and upper lip region |
| `viseme_pp`, `viseme_ff`, ... (14, `sil` is the rest shape) | those of the channels it blends | the blend of `jawOpen`, `mouthRound`, `mouthWide`, `smile` and `cheekPuff` that `viseme_channel_weights` gives it |

The head the shapes may move is every part with a whole word of head, face, skull, jaw, chin, mandible, mouth, lip, tooth, teeth, tongue,
brow, nose, eye, pupil, iris or cheek in its name (so `clip` or `headphones` are not); a model with no such part is all head. A body in one
part plus parts named `eye_l` and `eye_r` has only the eyes as head: name the head part `head`, `face` or `skull` so the brows, mouth and
jaw find their vertices. `strength` is greater than 0 and at most 4. A viseme is the exact linear sum of its channel targets, as `LipSync`
blends them at run time.

A missing landmark is an error that names it and says `model.face {detect: true}`. The shapes are mirror images left to right, rounded to
1e-5, and the same document gives the same bytes. The full set is 33 targets; the estimate is 20 at once, so it fits `ultra` only
and `model.check` warns with `morph_budget` for the lower presets: make a smaller set (`set: "visemes"`) for a low-end target.

## Face regions

A character's face is a `face` section of the document: landmarks of the model's own space (+Y up, the face looks towards +Z,
character-left is +X), each `{at: [x, y, z], radius, part?}`. `radius` is how far the region reaches around `at`, in metres, and `part`
(optional) names a part of the document that IS the region (an eyeball), so only that part's vertices belong to it.

| Landmark | Is | Used by |
|---|---|---|
| `eyeL`, `eyeR` | the centre of the eye | the rig's `eye_l` and `eye_r` bones |
| `mouth` | the centre of the mouth opening | the line below which the jaw moves |
| `jaw` | the pivot (the hinge, near the ear) and how far the jaw reaches | the rig's `jaw` bone |
| `browL`, `browR` | the brows; both eyes must be given too | expression tools |
| `nose` | the tip of the nose, optional | expression tools |

`forward` (default `[0, 0, 1]`) and `up` (default `[0, 1, 0]`) say where the face looks and where the top of the head is; they are
normalised and must differ. A document with no `face` section is exactly what it was: nothing else reads the section, and every
command that edits the document keeps it.

`model.face {path, detect: true}` fills it. Detection reads the part names as words (`eye_L`, `EyeBall`, `left-eye`: eye, eyes, eyeball,
pupil, iris; brow, eyebrow; mouth, lips; jaw, chin; nose; head, face, skull). `l`/`left` is +X, `r`/`right` is -X; a side-less part
goes to the side its centre is on, and one part that spans the head's plane is split at it. What no part gives comes from the head
part's front, when a part named head, face or skull exists: eyes at 60% of the head's height and 20% of its width off the centre,
brows at 72%, nose at 45%, mouth at 30%, the jaw hinge at 40% of the height in the middle of its depth, each on the front surface of
the head. A landmark reports `source` (`part`, `geometry` or `manual`) and `confidence`: `high` is named parts on both sides, `medium`
inferred sides, `low` the head's geometry, an estimate (a head that is not a box, or a character that looks along another axis, needs
`set` to correct it). The jaw bone of a landmark with no `part` only takes vertices the template binds mostly to the head, below the mouth line and
within its radius, so the neck never follows the jaw; give the jaw a `part` to choose its vertices exactly. A landmark the document already has is kept (and reported as
`manual`) unless `replace: true`. `set` merges fields (`{"mouth": {"radius": 0.04}}`; null removes a field or a landmark) and `remove`
lists landmarks to drop; the document is checked as a whole and a mistake writes nothing. The document's hash is part of the .glb's recipe, so a .glb that exists is baked again unless `bake: false` (then it is stale until `model.bake`). There is no picture: `model.preview` shows the model.

The rig reads the section: with landmarks, `rig.create` and `rig.fit` add the bones `jaw`, `eye_l` and `eye_r` (docs/RIGGING.md, "Face bones").

## Errors

Every problem of a document is reported at once, each with its JSON pointer, what is wrong and how to fix it, with "did you
mean" for operation names, fields, ids and materials:

```json
{"valid": false, "issues": [
  {"pointer": "/nodes/0/sise", "message": "\"sise\" is not a field of box nodes",
   "hint": "Did you mean 'size'? Valid: op, id, note, enabled, part, material, color, position, rotation, scale, align, size, ... (1 more)."},
  {"pointer": "/nodes/1/radius", "message": "radius must be from 0.001 to 1000, got -1", "hint": "Radius in metres."}]}
```

A bad `model.edit` writes nothing.

## Compressed and quantised glTF files

A `.glb` or `.gltf` written with `EXT_meshopt_compression` or `KHR_meshopt_compression` (what gltfpack writes) or with
`KHR_mesh_quantization` loads like a plain one, wherever the engine reads a glTF: the renderer, mesh geometry for physics and
occlusion, surfaces, skeletons and animation, the model `mesh` node and `assets.import`. The compressed buffer views are decoded
when the file is read (vertex and index streams with the octahedral, quaternion, exponential and color filters).

- Normals and tangents stored as four normalised bytes or shorts (`VEC4`) are read as xyz. Normalised 8 and 16 bit positions and
  UVs are read as numbers in the range their type means; the node's scale and translation put a quantised position back where it
  was. The transform of a skinned mesh is ignored, as in every glTF, so quantised positions of a skinned mesh are read as encoded.
- The decoded bytes of all the views count against `importLimits.maxDecompressedBytes`. A stream that is damaged or cut short, a
  `count` that does not match the `byteLength` of its view, a view that claims to decode to more than 1024 times the size of its
  stream (the most a stream of zeros can reach), and an index that names a vertex the primitive does not have are refused before the
  memory is asked for, with the file and the JSON pointer of the view in the error.
- `factoria export` writes such files itself (docs/exporting/EXPORTING_CONTENTS.md, "Meshes"): `compress` is lossless, `quantize`
  is not. The error bounds: a static position is within half of `extent / 65535` on every axis (extent: the size of the mesh's
  LARGEST axis, one scale serves the three so the normals keep their direction; 0.00003 of a 2 m model, under a tenth of a
  millimetre), a normal or tangent within about half a degree when `compress` stores it as 8 bit octahedral (int16 normalised,
  with a smaller error, with `quantize` alone), a UV
  inside 0..1 within 1/65535 (0.07 texel on a 4096 texture), a colour or skin weight within 1/255. Skinned, morphed and instanced
  meshes keep float positions. A collider or an occlusion mesh built from an exported model reads the quantised positions. A file
  that already uses either extension is never encoded twice.
- A picture cannot live in a compressed view (those hold vertex and index streams): the material keeps its colour only and says why.

## Limits and known gaps

- A model's only region tags are its parts and the `face` section (eyes, mouth, jaw, brows, nose; "Face regions"). A group with negative `scale` mirrors its children.
- `sdf`: no sharp features (a box is rounded to about a cell; use the `box` primitive for a crisp one), a feature thinner than a cell can vanish, and The distance of an ellipsoid and of a shape with a non-uniform `scale` is an approximation, exact on the surface, so a `smooth` next to one is a little wider or narrower than its number. An `sdf` node is meshed on its own: two `sdf` nodes do not blend into each other (put both in one).
- `bevel` leaves an edge sharp where it ends inside a smooth surface or meets other bevelled edges in a way it cannot join cleanly, and `subdivide` merges triangle pairs into quads only when they are coplanar. `smooth` with `taubin` can move the extremes of a shape a little outside its original bounds. A `bend` keeps the model straight beyond `from` and `to`.
- `text`: overlapping contours of a glyph are not merged (holes are found by nesting), and the ear-clipping triangulation may drop a sliver of almost no area; a glyph the font does not have is left out with a warning.
- Texturing: the whole model shares one atlas (one texture per model, not per part), the maps see only the model itself, the pixels you paint on the texture do not follow a changed UV layout, and a large `size` with many `samples` is slow (CPU only). See "Texturing", "Cost and limits".
- A baked `.glb` is a static mesh: no skeleton or animation.
