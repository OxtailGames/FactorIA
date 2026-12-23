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
| `<name>.prefab.json` | `MeshRenderer` (with its `materials`), `MorphWeights`, `Face`, `Animator`, `SpringBones` and `BoneConstraints`. |

`details` lists `format`, `meshes`, `vertices`, `joints`, `humanoidBones` (VRM bone to node name), `morphTargets`,
`expressions`, `constraints`, `springChains`, `colliders`, `toonMaterials`, `license`, `prefab`, `firstPerson` and `thumbnail`.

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

A VRM rests in a T-pose. A clip made on a rig whose arms or legs rest in another direction (arms down, an A-pose) is
turned to match: `anim3d.retarget` points the upper arms, forearms, thighs and shins of the VRM where the source's point,
so a raised or swung arm ends up in the same direction, and lists what it turned in `compensated` (`matchRest`: false
copies the rotations instead; [ANIMATION_3D.md](../animation/ANIMATION_3D.md), "Retargeting"). The jaw and the fingers
have no role: they take a clip's tracks only from bones of exactly the same name (two models of one program), and the
rest are listed in `dropped`.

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
plane colliders have no equivalent and are warned about. A model keeps up to 128 colliders, and every chain of the model tests all of them.

### Node constraints

The `roll`, `aim` and `rotation` constraints of the file's nodes (`VRMC_node_constraint`) become the prefab's
`BoneConstraints` ([ANIMATION_3D_CONSTRAINTS.md](../animation/ANIMATION_3D_CONSTRAINTS.md)), and the constrained bones and
their sources are joints of the model. Their axes are turned with the rest pose (an `axis` of the prefab is a direction of
the model, and `sourceFrame` holds what the two rest rotations had between them), so a twist bone turns as the file's
formulas turn it. Two differences: `weight` blends from the bone's own rotation and `aim` starts from it, where the format
starts from the rest; they are the same while no clip moves the constrained bone. A constraint that cannot be used (not
exactly one of the three, a source that is not a node or is the node itself, a wrong axis or weight, a circle, an `aim` at
a bone below it) is warned about and left out. `details.constraints` counts the ones kept.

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

`assets.import` reads MikuMikuDance models, `.pmx` (2.0 and 2.1) and `.pmd` (1.0), and `.vmd` motions, with names in
code page 932, UTF-16 or UTF-8. It needs no other program. **The readers have been tested with files built by their own
tests, not yet with files of the programs that write these formats**: check what came in with `game.screenshot` and the
result's `details` and `warnings`, and report a file that reads wrong.

```
assets.import {"source": "~/art/hero/hero.pmx", "path": "assets/models/"}
assets.import {"source": "~/art/dance.vmd", "model": "assets/models/hero.glb"}
scene.spawn   {"prefab": "assets/models/hero.prefab.json"}
```

Without `path`, the file takes the source's name. These names are mostly Japanese and each such character becomes `_`,
so a name with characters outside ASCII also gets eight hexadecimal digits of a hash of it, which keep two files apart.
`scale` is above 0, up to 1000000, and `model` is only for a `.vmd`. An export warns about a `.pmx`, `.pmd` or `.vmd` left
in the project (source art: the game loads the `.glb` and the clip).

**Licence.** The formats state none, so `assets.json` records it as `undetermined`, with a warning; a `license` you pass to
`assets.import` replaces that. Many models may not be redistributed, edited or used commercially, and say so in a text
file next to them: the `.txt` files of the model's folder are named in `details.readmeFiles` (up to 20). Read them, and
the terms of a motion's author, before you publish.

### The model

| File | What it is |
|---|---|
| `<name>.glb` | The nodes (one per bone), one mesh with its morph targets and one skin. |
| `<name>_<n>.png` / `.jpg` | The pictures the materials use (BMP and TGA are written as PNG). |
| `<name>.<material>.material.json` | One toon material per material. |
| `shaders/stock_toon.surface.glsl` | The stock toon shader, shared (as with VRM). |
| `<name>.prefab.json` | `MeshRenderer` (with its `materials`), `MorphWeights`, `Face`, `Animator` and `SpringBones`. |

The `.glb` faces +Z and is scaled by `scale`, metres per unit of the file (default 0.08). Textures are read only from
inside the model's folder, whatever the case of their names on disk; one that is missing or in another format (DDS) is
listed in `details.missingTextures`.

**Bones and morphs.** The usual Japanese names become ASCII ones (`センター` to `center`, `左ひざ` to `knee_l`); another
bone or morph takes the model's English name when that is plain ASCII, else its own name when that is, else `bone_<n>` or
`morph_<n>`. `details.originalNames` maps the node names back. The mouth shapes, blinks and three moods take the names
`LipSync` and `Face` drive (`aa`, `ih`, `ou`, `ee`, `oh`, `blink`, `blinkLeft`, `blinkRight`, `angry`, `sad`,
`surprised`). Vertex and group morphs become morph targets, up to 256; bone morphs are kept for motions; UV, material,
flip and impulse morphs are left out. A skin holds up to 512 joints: past that the bones with the least weight hand it to
their parents, and if the `SpringBones` chains alone do not fit, the chains with the least weight are left still. Vertices with spherical or dual quaternion blending blend linearly.

**Retargeting.** When the upper body and both legs carry their usual names, the bones get the humanoid roles that
`anim3d.retarget` matches. These models rest with their arms down, in an A pose: a clip made on a rig that rests in a
T-pose is turned to match (the upper arms, forearms, thighs and shins point where the source's point; `compensated` lists
them, `matchRest`: false copies the rotations instead; [ANIMATION_3D.md](../animation/ANIMATION_3D.md), "Retargeting").

**Materials.** The lit colour is the ambient plus 0.6 of the diffuse; the shade colour comes from the bottom of the
model's own toon ramp (a fixed shade for the program's shared ramps); an added sphere map becomes the matcap; the edge
becomes a screen-space outline. Partly transparent materials blend, cut-outs clip. Multiplied sphere maps, second textures
and the per-vertex outline width are left out, with warnings.

**Physics is approximated.** The program simulates rigid bodies held by joints. Here what hangs from a bone by dynamic
bodies (hair, a skirt, a tail) becomes `SpringBones` chains, and the bodies that follow bones become their sphere and
capsule colliders (a box becomes a sphere of its thinnest side). Collision groups, mass, friction and joint limits have no
equivalent, and stiffness, damping and gravity are this importer's own choice from the joints' ranges, springs and the
bodies' damping: tune `SpringBones` in the prefab. A bone that sits where its parent does starts a chain of its own (a
chain has no direction there). Up to 128 chains and 128 colliders; soft bodies are not read. The raw
bodies and joints stay in the mesh node's `extras.factoriaMmdPhysics`.

### Motions

A `.vmd` with keys of bones or morphs needs `model`: the `.glb` that `assets.import` wrote for the model it moves. The
result is a `factoria.anim3d/1` clip, `assets/anim/<name>.anim.json` by default. The motion is evaluated against that
model at 30 frames a second (each key's Bezier curves, bone morphs, IK chains with their angle limits and on/off
switches, appended transforms, the bones' layers) and baked, so the clip needs no IK to play. A key is dropped when its
neighbours give it within 0.05 degrees, 0.5 mm or 0.002 of a morph weight (`details.tolerance`); at least one is kept
every 10 seconds. Set `Animator.clips` to the clip, and `loop` if it should repeat. An IK chain is solved only when the
motion moves it or a bone above it, so a motion of the face alone leaves the legs free for another clip.

- Keys find their bone or morph by the model's own name. The file cuts names at 15 bytes: a cut name takes the first
  longer one that starts with it. What the model lacks is listed in `details.missingBones` and `missingMorphs`; when
  nothing matches, the import fails.
- IK is this engine's implementation of the program's method, not compared with the program: a pose can differ, most
  in a limb that is almost straight.
- The clip holds no simulation: hair and skirts move by `SpringBones` while it plays.
- Keys past 20 minutes are left out. Light and self shadow keys are counted and not imported.

A `.vmd` of the **camera** alone needs no model. It becomes a `factoria.anim/1` clip of `Transform` and `Camera.fov`, its
cuts kept as steps, and a `<name>.prefab.json` with a `Camera` (not primary) that plays it: instantiate it and set
`Camera.primary`. Give it the `scale` of the model it films.
