# Assets: USD files

[Assets](../ASSETS.md) > [Assets: bringing files in](ASSETS_IMPORT.md) > Assets: USD files

Reading ([below](#options)) and writing ([Export](#export)) USD.

`assets.import` reads Universal Scene Description files itself, with no other program: `.usda` (text), `.usdc` (binary),
`.usd` (either of the two) and `.usdz` (the package of one scene and its textures). **The reader has been tested with
files written by its own tests, not yet with files of the programs that export USD**: check what came in with
`game.screenshot` and the result's `details` and `warnings`, and report a file that reads wrong.

```
assets.import {"source": "~/art/robot.usdz", "path": "assets/models/", "license": "CC0"}
assets.import {"source": "~/art/car.usda", "variants": {"color": "red"}}
```

What lands is the same as for [FBX](ASSETS_IMPORT.md#fbx):

- **One `.glb`** with the node tree, meshes, materials, skeletons, blend shapes and animation, in the engine's axes and
  unit (+Y up, metres).
- **Its textures** next to it.
- **`<name>.prefab.json`** when the stage has cameras or lights: the model with them as children. None of its cameras is
  the primary one.

`details` count what came in (nodes, meshes, vertices, materials, joints, clips, instances...), and say the `encoding`,
`upAxis`, `frontAxis`, `metersPerUnit`, `frameRate`, the `variants` of the file and the `missingTextures`.

## Options

| Option | What it does |
|---|---|
| `variants` | Which variant of a variant set to take: `{"<set>": "<variant>"}` for every set of that name, `{"/Prim{<set>}": "<variant>"}` for one prim. Without it, the file's own selection. `details.variants` lists each set with its choices and the one taken. A name that does not exist is an error that says which do. |
| `scale` | Multiplies the stage's `metersPerUnit` (which is 0.01, centimetres, when the file says nothing). |
| `upAxis`, `frontAxis` | `"x"`, `"-x"`, `"y"`, `"-y"`, `"z"`, `"-z"`: replace the stage's up axis (`y` when it says nothing) and the axis the model faces (`z`, or `-y` when up is `z`). |
| `skip` | Parts to leave out: `meshes`, `materials`, `skins`, `blendShapes`, `animations`, `cameras`, `lights`. |

## Composition

Sublayers, references, payloads (always loaded), inherits, specializes and variant sets are composed with the strength
order of USD; `def`, `over` and `class` mean what they mean there. What is written under an `instanceable` prim beside
its arcs is ignored. A layer with another `timeCodesPerSecond` is re-timed to the source's.

- **Only files inside the folder of the source** (or inside its `.usdz`) are read. A remote address, an absolute path, a
  path that climbs out or a link that leads out is refused: in a sublayer, reference or payload it is an error, for a
  texture a warning.
- A file that a sublayer, reference or payload names and that is not there is a warning.
- A composition cycle is an error that names the chain. What the arcs expand to is counted against
  `importLimits.maxNodes` while it is composed.

## What is read

- **Nodes**: the prims that are defined, active and visible. Transforms follow `xformOpOrder` (translate, scale, every
  rotate op, orient, matrix, pivots and `!invert!` ops, `!resetXformStack!`); a shear is replaced by the closest rotation
  and scale, with a warning. A prim without a type, or a `Scope`, is a node only when something under it is shown.
- **Meshes**: faces of any number of sides (`holeIndices`, `leftHanded` orientation), normals and texture coordinates
  with every interpolation, indexed or not, `displayColor` and `displayOpacity`, `doubleSided`. `GeomSubset`s of faces
  bound to materials become material slots. A subdivision surface (`catmullClark` is USD's default) is imported as its
  cage, with a warning. Animated points are not imported.
- **Materials**: `UsdPreviewSurface` (color, opacity and its threshold, metallic, roughness, normal, occlusion,
  emission, clearcoat, ior) with `UsdUVTexture` and `UsdTransform2d`. Separate maps are packed into the ones glTF has.
  Textures repeat; a clamp or mirror is reported. Pictures are taken from the folder or the `.usdz`: PNG and JPEG as
  they are, other formats converted to PNG, UDIM tiles not read. A texture that is not found is listed in
  `details.missingTextures`. A material without a preview surface shows the mesh's `displayColor`.
- **Skeletons** (`Skeleton`, `SkelAnimation`, `BlendShape`): a skinned mesh gets a root node of its own. A vertex keeps
  its 4 strongest joints, with a warning when it had more; a skin or a mesh over what the renderer draws (joints, morph
  targets) is imported whole and reported.
- **Animation**: one clip, named after the file, with the animated transforms (sampled at every whole time code between
  their first and last key), the skeletons' `translations`, `rotations` and `scales` and the blend shape weights. Its
  seconds count from `startTimeCode`, or from the first key when that is earlier or there is none.
- **Cameras** (perspective and orthographic) and **lights**: `DistantLight` is directional, `SphereLight` a point light
  (a spot when it has a cone under 90 degrees), rect, disk and cylinder lights become point lights with a warning.
  Intensities are `intensity x 2^exposure`, copied as they are: check them.
- **Point instancers** become copies of their prototypes that share the meshes, counted against the node limit first.

Not imported, each with one warning: curves, points, volumes, NURBS and tetrahedral meshes, implicit shapes (`Cube`,
`Sphere`...), dome, portal and geometry lights, guide and proxy prims, invisible prims, in-between blend shapes,
displacement, collection-based material bindings, `relocates`, value clips, animation splines and animated visibility,
camera lenses or point instancers.

## Limits

The source and each file it names are checked against `importLimits` before they are read
([import limits](ASSETS_IMPORT_LIMITS.md)); nesting depth, the number of layers and the depth of composition arcs have
fixed limits of their own. An error in a `.usda` names the line and the column.

## Export

`scene.export_usd` writes the open scene, or a scene or prefab file, as a `.usda` (text) with its textures in
`<name>_textures/` beside it, or as one `.usdz`. **What it writes has been read back by the engine's own reader, not yet
opened in other programs**: open it where you need it, and report what comes out wrong.

```
scene.export_usd {"out": "exports/level.usdz"}
scene.export_usd {"path": "prefabs/robot.prefab.json", "out": "exports/robot.usda", "overwrite": true}
```

| Argument | What it does |
|---|---|
| `out` | The file to write: `.usda` or `.usdz`. |
| `path` | A `.scene.json` or `.prefab.json` of the project. Without it, the open scene, animated fields at their rest values. |
| `overwrite` | Replace files that exist. Without it nothing is written when the scene file or one of its textures is already there. A file the export reads is never written over. |

What is written, in metres with Y up, time codes at 30 per second:

- **Entities** as `Xform` prims in their tree, with position, rotation and scale; an inactive one is invisible. An entity
  with nothing but one mesh, camera or light and no children is that prim itself. A name USD cannot spell is made valid
  and unique, and the entity's own name is kept as `displayName` (which `assets.import` reads back).
- **Meshes** of `MeshRenderer`: the built-in primitives and `.gltf`/`.glb` models with their node tree, normals, both
  UV sets, vertex colours and blend shapes; material slots are `GeomSubset`s.
- **Materials** as `UsdPreviewSurface`: the color (with `color`, `tint` and `materialColors` applied), opacity (opaque,
  mask or blend), metallic, roughness, emission, the normal, occlusion, metallic-roughness and emissive textures,
  clearcoat, ior and `uvScale`. Textures are PNG or JPEG (other formats are converted to PNG).
- **Skeletons** and the model's clips as `SkelAnimation`s. The one that plays is the `Animator.clip`, or the model's
  first; the transforms of unskinned animated nodes are sampled from that clip only.
- **Cameras** (the project's design size gives the aspect) and **lights**: directional as `DistantLight`, point and spot
  as `SphereLight` (with a cone), area as `RectLight`, `DiskLight` or `CylinderLight`. Colours are linear; intensities
  are the engine's numbers, copied.

Everything else (sprites, text, UI, particles, terrain, scripts, physics, custom shaders and material layers...) is not
written. **`notExpressed` in the result says what was left out**: read it. The same input gives the same bytes.

Reading an export back with `assets.import` gives the model again, not the scene's components, and only what
[What is read](#what-is-read) says: one clip, no second UV set, and no vertex colours on a mesh that has a material.

