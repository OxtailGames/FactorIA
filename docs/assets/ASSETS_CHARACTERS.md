# Assets: ready-made characters

Importing a character made in a character creator, with its skeleton, face, spring bones, materials and licence.

## VRM

`assets.import` reads `.vrm` files of both versions, 0.x and 1.0, and a `.glb` that carries the VRM extension. It needs no
other program. **The reader has been tested with files built by its own tests, not yet with files of the programs that
export VRM**: check what came in with `game.screenshot` and the result's `details` and `warnings`, and report a file that
reads wrong.

```
assets.import {"source": "~/art/hero.vrm", "path": "assets/models/"}
scene.spawn   {"prefab": "assets/models/hero.prefab.json"}
```

A VRM is one file: a buffer in a separate file is refused, and nothing next to the source is read. The size limits are the
model importers' (`importLimits`, [ASSETS_IMPORT_LIMITS.md](ASSETS_IMPORT_LIMITS.md)).

### What lands

| File | What it is |
|---|---|
| `<name>.glb` | One model: the nodes, the meshes with their morph targets, one skin, the glTF materials. |
| `<name>_<n>.png` / `.jpg` | The pictures the materials use. |
| `<name>.<material>.material.json` | One per MToon material (see Toon materials below). |
| `shaders/stock_toon.surface.glsl` | The stock toon shader, shared by every toon material. One that is already there is kept as it is, with a warning when it differs. |
| `<name>.thumbnail.png` / `.jpg` | The character's portrait, when the file has one. |
| `<name>.prefab.json` | `MeshRenderer` (with its `materials`), `MorphWeights`, `Face`, `Animator` and `SpringBones`. |

`details` lists `format`, `meshes`, `vertices`, `joints`, `humanoidBones` (VRM bone to node name), `morphTargets`,
`expressions`, `springChains`, `colliders`, `toonMaterials`, `license`, `prefab`, `firstPerson` and `thumbnail`.

### The rest pose

The model that comes out faces +Z (VRM 0.x faces -Z and is turned half around), has its left side on +X, and every node
of it keeps only an offset from its parent: no rest rotations, no scales. To get there the vertices are moved to where the
file's bind pose shows them, and the inverse bind matrices are rebuilt. The picture at rest is the file's, and the skin
weights and morph targets are the file's too. Joints that hang from separate trees of nodes are put under one new node,
`Root`.

That is what lets a clip of another humanoid play on it. The bones carry their roles (`root`, `spine`, `neck`, `head`,
`clavicle`, `arm_upper`, `arm_lower`, `hand`, `thigh`, `shin`, `foot`, `toe`, and `eye` when the file's look-at moves bones),
so `anim3d.retarget` matches them:

```
anim3d.retarget {"path": "anim/walk.anim.json", "to": "assets/models/hero.glb", "out": "anim/hero_walk.anim.json"}
```

The retarget copies rotations, so both rigs should rest alike. A VRM rests in a T-pose: a clip made on a rig that rests with
its arms down keeps that difference in the arms. The jaw and the fingers have no role and do not receive clips.

Animations, cameras and lights inside the file are left out.

### Expressions

Each expression becomes **one morph target** with the expression's name, its morph binds added up with their weights. The
0.x preset names are renamed to the 1.0 ones (`a` `i` `u` `e` `o` to `aa` `ih` `ou` `ee` `oh`, `joy` to `happy`, `sorrow` to
`sad`, `fun` to `relaxed`, `blink_l` to `blinkLeft`...). A 0.x group of no preset whose name is one of these (`Surprised`)
is taken as that one, unless a group already has the preset. So:

- `LipSync` speaks with `aa`, `ih`, `ou`, `ee` and `oh`.
- `Face` blinks with `blink`, `blinkLeft` and `blinkRight`, and looks with `lookLeft`, `lookRight`, `lookUp` and `lookDown`.
- `Face.mood` shows the target of the same name: `happy`, `angry`, `sad`, `relaxed`, `surprised` and any custom one,
  unless the project's moods document defines that mood ([ANIMATION_FACES.md](../animation/ANIMATION_FACES.md),
  "Moods").

A morph target of the file that no expression uses is kept under its own name, with `raw_` in front when the name is one of
the expressions or would drive the same face channel as one. A mesh holds up to 256 targets.

Binds that change material colours or UVs have no equivalent: they are counted in `details.expressions[].materialBinds`
and warned about. A binary expression is an ordinary morph target; set it to 0 or 1. An expression that blocks or
softens blinking, looking or mouth shapes (1.0 `overrideBlink`, `overrideLookAt`, `overrideMouth`) does not do so here:
the targets add up, and the import warns about it. A target an expression uses rests at 0: a weight the file gave it of
its own is warned about and not kept.

### Look-at

The range maps of the file give `Face.lookYawLimit` and `Face.lookPitchLimit`. `Face` moves the eye bones when the file's
look-at is of the bone type, and the `look*` morph targets otherwise. The curves of the range maps are not carried over.

### Spring bones

Each spring (1.0) or bone group (0.x) becomes a chain of `SpringBones`, and its colliders become the component's colliders,
spheres and capsules. The two systems do not compute the same motion, so the numbers are an approximation to start from:

| VRM, averaged over the joints of the chain | `SpringBones` |
|---|---|
| stiffness (a pull of stiffness/60 metres each 1/60 s) | the `stiffness` that moves the same share of the mean bone length each step, 0.02 to 1 |
| drag force | `damping` |
| gravity direction times gravity power | `gravity`, power x 60 m/s^2 |
| hit radius | `radius` |

A chain has one value of each, so joints that differ within one spring are averaged. A spring's `center`, the inside and
plane colliders, and node constraints (roll, aim, rotation) have no equivalent and are warned about: constrained bones stay
at rest unless a clip moves them, so the twist and roll bones of a model that relies on them do not turn with the arm or
leg and the skin pinches more there. A model keeps up to 128 colliders, and every chain of the model tests all of them.

### First person

A mesh marked as first-person only or third-person only keeps the mark in the node's `extras.vrmFirstPerson` and is listed in
`details.firstPerson`. Nothing applies it: the model is drawn as a whole. For a first-person game, keep the body out of the
player's camera with `layers`, and give that camera its own arms.

### Toon materials

An MToon material becomes a material of the stock toon shader (`material.toon` writes the same kind by hand): the shade
colour and picture, the shading shift and toony factors, rim, matcap, outline with its width mask, and alpha mode. The
glTF material stays in the `.glb` for tools that do not read materials of this engine. A VRM 0.x shader that is not
MToon becomes a plain or unlit glTF material. `MeshRenderer.materials` of the prefab assigns each file to its glTF
material by name; a `"` or `\` in a name becomes `_`.

Not carried over, each with a warning when the file uses it: shading shift textures and UV animation; depth writing on
blended parts; a custom draw order (`renderQueue`, `renderQueueOffsetNumber`); the light mixed into a coloured outline;
the offset and scale of the main picture (0.x). A 0.x material without a shade picture shades with its main picture.

### The licence

The file's `meta` goes into the model's provenance in `assets.json`: `author`, `license` (the terms in words), `licenseId`
(`LicenseRef-VRM-1.0`, `LicenseRef-VRM` or a Creative Commons id) and `attribution` when credit is required.
`details.license` answers `redistributionAllowed`, `modificationAllowed` and `commercialUseAllowed` with `true`, `false`
or `"undetermined"`: a 0.x licence of `Other`, or none, grants nothing and is warned about. A `license`
you pass to `assets.import` replaces the file's licence. A model that may not be redistributed, may not be modified or is
for non-commercial use only is warned about on import, and the export's licence check reports it
([EXPORTING.md](../EXPORTING.md)). Importing converts the model: read the author's terms before you use one that forbids
changes.

## MMD

PMX models and VMD motions are not read yet.
