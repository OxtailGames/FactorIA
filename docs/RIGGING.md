# Skeletons for 3D models: `*.rig.json`

A rig document is the skeleton of a model document (docs/MODELING.md): a **template** (humanoid, quadruped, bird, tail, chain or
generic) plus the hints that fit it to the model, which model parts are which bone and where a joint really is. The document holds
the intent; the joint positions are computed from the model every time, so the same document and model give the same bytes on every
platform. `rig.bake` writes the model again as a skinned `.glb`: the model's mesh, one glTF **skin** whose joints are the bones, and
the inverse bind matrices that make the rest pose draw the model exactly as it was built.

This page is about 3D models. A 2D character made of pictures has its own rig, `rig2d.create` and `rig2d.split` (Bone2D prefabs with IK2D,
spring bones and a `Puppet2D`), and `anim2d.generate` for its clips: [ANIMATION_2D.md](animation/ANIMATION_2D.md), "Rigging from parts".

```json
{
  "format": "factoria.rig/1",
  "model": "assets/models/hero.model.json",
  "template": "humanoid",
  "options": {"spine": 3, "neck": 1, "tail": 0, "toes": true, "pose": "auto"},
  "parts": {"arm_upper_l": ["sleeve_left"]},
  "landmarks": {"head": [0, 1.62, 0.03]},
  "strict": false
}
```

`schemas/rig.schema.json` describes the format (`$schema` may point to it). Make a document with `rig.create`, change what the fit
is told with `rig.fit`, look at the result with `rig.info`.

What exists today, and what does not:

| Done here (M59.1, M59.2, M59.3, M59.4) | Later |
|---|---|
| Templates, the canonical bone names, the fit to a model, the rest pose, the skinned `.glb` | |
| Skin weights: heat diffusion, voxel binding or rigid per part, the `skin` section, `skin3d.*` edits and the weight preview | |
| 3D bone clips, 3D IK, clip generators, retargeting and the filmstrip preview (M59.3, "Clips, IK and retargeting") | |
| The editor's Animation panel in 3D: the posed model, a gizmo and IK handles that key a bone, a dopesheet, the filmstrip and the weights sheet (M59.4, [EDITOR.md](EDITOR.md), "Animation panel", "3D bone clips") | |

The file is complete as a skeleton (the joints, their hierarchy and names, and the inverse bind matrices) and as a skin: every
vertex carries up to four bones (eight with `skin.maxInfluences`) with normalised weights, computed from the document each time (see
"Skin weights").

## Commands

| Command | What it does |
|---|---|
| `rig.templates {}` | The catalog: each template, its options (range and default) and the words in a part name it recognises. |
| `rig.templates {name, options?}` | The bones of one template for those options (name, role, index, side, parent, leaf) and the landmark names a document may use. |
| `rig.create {path, model, template, options?, parts?, landmarks?, strict?, output?, skin?, doc?, overwrite?, bake?}` | Writes a document, fits the template to the model, bakes the `.glb`. A `generic` rig gets one bone per part of the model. |
| `rig.fit {path, parts?, landmarks?, options?, symmetryX?, strict?, skin?, dryRun?, bake?, overwrite?}` | Changes what the fit is told (merged key by key; null removes a key), checks the whole document, writes it, answers with the fit and bakes again. With nothing to change it only shows the fit. `dryRun` shows the fit the changes would give without writing. |
| `rig.info {path, fit?}` | Validity with ALL issues (JSON pointer, what is wrong, fix, "did you mean"), the output, whether the `.glb` is fresh, and the fit. Read-only. |
| `rig.add_chain {path, part, from?, segments?, count?, name?, mirror?, bake?, overwrite?}` | Records a chain of swinging bones along a model part (hair, a cape, a skirt, ears), fits and bakes again; see "Secondary chains". Writes nothing when a name is wrong or the fit fails. |
| `rig.remove_chain {path, name, bake?, overwrite?}` | Takes a chain out of the document, fits and bakes again. |
| `rig.add_socket {path, name, bone, offset?, rotation?, scale?}`, `rig.remove_socket {path, name}` | Named places things are attached to (a grip in a hand): in the document's `sockets`, or in the import settings of a `.glb` or `.gltf` from elsewhere ([Things on bones and sockets](animation/ANIMATION_3D_ATTACH.md#sockets)). |
| `rig.bake {path?, force?, dryRun?, overwrite?, mergeParts?}` | Bakes the documents whose `.glb` is missing or stale (one with `path`; `force` also the fresh ones), with provenance and a recipe in `assets.json`. `mergeParts` welds the parts that share a material into one submesh (see "The `.glb`"). |

The `skin3d.*` commands (below) change the document's `skin` section and look at the weights.

`assets.regenerate` rebuilds a stale `.glb`, `project.validate` lists documents that do not load or fit (an error per issue) or were
never baked (a warning), and `factoria export` bakes the stale ones first. A file at the output that no rig document baked is never
replaced unless `overwrite` is true. A bad `rig.create` or `rig.fit` (a name that is not a bone or a part, a fit that cannot be made)
writes nothing.

## Canonical bones

Every template names its bones `<role>[_<index>][_<side>]`:

- `role` says what the bone is: `root`, `spine`, `neck`, `head`, `clavicle`, `arm_upper`, `arm_lower`, `hand`, `thigh`, `shin`,
  `foot`, `toe`, `tail`, `chain`.
- `index` (1-based) is there only when the template has more than one bone of that role and side: `spine_1..spine_3`,
  `neck_1..neck_2`, `tail_1..tail_4`; a single neck is `neck`.
- `side` is `l` or `r`. The conventions are the engine's: right-handed, +Y up, the character looks towards **+Z**, and
  character-left is **+X**. A bone `_l` sits on the +X side of the symmetry plane.

The top bone of every template is `root` (the hips or pelvis; the base of a chain). **The triple (role, index, side) is the key
retargeting between templates maps** (M59.3): a humanoid `arm_upper_l` and a quadruped `arm_upper_l` are the same role, so a clip
can be carried across. The front leg of a quadruped is its "arm" for that reason. Each joint node in the `.glb` carries the triple
in its `extras` (`{"role": "arm_upper", "side": "l"}`; `index` and `side` are left out when the bone has none) and the skin's
`extras.factoriaRig` says the template (`{"format": "factoria.rig/1", "template": "humanoid"}`).

A bone is its **head**: the position of the joint. Its **tail** is where it ends: the head of its main child, or for a leaf bone
(no children: `head`, `hand_l`, `toe_l`, the last tail bone) a landmark named `<bone>.tail`. All bones rest with identity rotation
and scale, and the local translation of a joint is its head minus its parent's head.

### The templates

| Template | Bones (default options) | Looks for in part names |
|---|---|---|
| `humanoid` | root, spine_1..3, neck, head, and per side clavicle, arm_upper, arm_lower, hand, thigh, shin, foot, toe: 22 | head/skull/face/helmet/hat, neck, torso/body/chest/pelvis/hips, arm/forearm/hand/shoulder, leg/thigh/shin/calf/foot/toe, tail |
| `quadruped` | root, spine_1..3, neck_1..2, head, per side front leg as clavicle, arm_upper, arm_lower, hand, hind leg as thigh, shin, foot, toe, tail_1..4: 27 | head/snout/muzzle, neck, body/torso/barrel, foreleg/front_leg/paw, hindleg/hind_leg/hoof, tail |
| `bird` | root, spine_1..2, neck_1..3, head (its tail is the beak tip), per side wing as clavicle, arm_upper, arm_lower, hand, legs thigh, shin, foot, toe, tail_1..2: 25 | head/beak/bill, neck, body/breast, wing/primaries, leg/claw, tail |
| `tail` | root + tail_1..N along `axis` (a tail, tentacle, antenna, whip) | tail/tentacle/antenna/whip |
| `chain` | root + chain_1..N along `axis` (a rope, cable, chain) | chain/rope/cable/link |
| `generic` | root + the bones you list (a robot arm, a door, a wheeled vehicle) | each bone names its part exactly |

Side words (`l`, `left`, `r`, `right`) and plurals are recognised in any order and case (`arm_l`, `LeftArm`, `legs`). `rig.templates {}`
lists each template's options and exact words; `rig.templates {name}` lists its bones. The options:

- `humanoid`: `spine` 1..5 (3), `neck` 1..3 (1), `tail` 0..12 (0), `toes` (true), `pose` `auto`/`down`/`out` (`auto`: arms out when
  the model is wider than 0.75 of its height).
- `quadruped`: `spine` 1..5 (3), `neck` 1..4 (2), `tail` 0..12 (4).
- `bird`: `spine` 1..3 (2), `neck` 1..6 (3), `tail` 0..6 (2), `pose` `auto`/`folded`/`spread` (`auto`: spread when the model is wider
  than it is long).
- `tail` / `chain`: `segments` 2..32 (5 / 6), `axis` `+x`..`-z` (`-z` / `-y`), the direction the chain grows from its base; the
  base is at the opposite end of the model, and the bones are spaced evenly over the model, or over its `tail` / `chain` part when it
  has one. If the model is longer along another axis the fit warns and names the axis to set.
- `generic`: `bones`, an array of `{name, parent?, role?, part, anchor?, tailAnchor?}`. Parents come before children, a bone with no
  `parent` hangs from `root`, `anchor` is where in the part's bounds the joint is (-1..1 per axis around the centre; `[0,-1,0]` is the
  bottom), and a leaf's tail defaults to the opposite side of the part. `rig.create` with the generic template writes one bone per
  model part; edit the file to give them a hierarchy.

A rig has at most **512 bones**, the limit of one skin in the renderer; a template with more says which option to lower.

## How the fit works

The model is evaluated (the model document with its `gameReady.origin` applied, so the skin sits where the model is drawn; LODs and
the merge by material are not used: the parts are what the fit looks at; `rig.bake {mergeParts}` merges them after the fit), then each landmark, every head and every leaf tail,
comes from the first of these that applies:

| Source | Where it comes from |
|---|---|
| `override` | The document's `landmarks` (`"head": [x,y,z]`, `"hand_l.tail": [x,y,z]`), in the model's space. Always wins. |
| `part` | A model part the fit recognised by its name, or that the document's `parts` named: the joint is at a place along the part's bounds, for instance the shoulder at the end of `arm_l` that is nearer to the body. |
| `geometry` | Measured from the mesh: the extremes of the bounds (the top of the head, the tip of a beak or tail), the height of the underside at the symmetry plane (a humanoid's crotch), the ends of a chain's model. |
| `proportion` | The template's default proportions of the model's bounds: an **estimate**. |

`parts` is `{bone: part or [parts]}`: use it when a part's name does not say which bone it is
(`{"arm_upper_l": ["sleeve_left"]}`). A part named there that the model does not have is an error with "did you mean". The
**symmetry plane** is at `symmetryX` or, left out, the centre of the model's bounds; left and right bones mirror about it. The
answer of `rig.create`, `rig.fit` and `rig.info` lists, for every bone, its head and tail, where each came from, and which model
parts it follows (`matched`, `parts`), plus `landmarks` (how many came from each source), `unusedParts` (parts no bone looked at)
and `warnings`. Warnings say what was noticed and what to do: no named parts at all, a part that covers both sides, a part named
`_l` that sits on the -X side, a part no bone matched, landmarks that were estimated, joints outside the model's bounds.

`strict: true` turns every estimate into an error that lists the landmarks to name or give: use it when a wrong joint would be
worse than no rig. A model with no named parts and no `strict` fits from the bounds and the proportions alone, with the warning.

## The `.glb`

`rig.bake` writes `<name>.rig.glb` next to the document (`output.path` changes it; it must be under `assets/` and end in `.glb`).
It is the mesh exactly as `model.bake` writes it (the same submeshes, materials and, when the model is textured and baked, its
texture) plus:

- one **skin** whose joints are the bones, in the fit's order (parents first), each a node named like the bone with translation
  = head minus the parent's head, identity rotation and scale, and `extras` `{role, index?, side?}`;
- `inverseBindMatrices` = translation by minus the bone's head, so at rest the skin palette is the identity and the mesh draws as
  the model does;
- `JOINTS_0` and `WEIGHTS_0` on every primitive.

It loads like any skinned glTF (`MeshRenderer.mesh: "assets/models/hero.rig.glb"`; `parse_skeleton` returns the joints and the
skin, `skin_palette` of the rest pose is the identity). It has no animation clips of its own; the `*.anim.json` 3D clips (below) animate these joints, and each joint's `extras` also
hold `axis` (the unit vector from the bone's head to its tail at rest) and `length` (head to tail, model units) when the bone is
not zero-length, which the generators and IK read (a leaf bone has no child to measure from).

### Binding

Which bones move each vertex, and how much, is the `skin` section of the document (next chapter). A vertex follows at most four
bones, strongest first, and its weights sum to 1. The weights are never stored: they are computed from the document, the fitted
skeleton and the model every time the `.glb` is baked, deterministically, so the same inputs give the same bytes.

### Face bones

When the model document has a `face` section (docs/MODELING.md, "Face regions"), the rig gets up to three more bones, children of
`head`, added after the template's bones (so every other bone keeps its place in the joint order, its rest position and its weights; a
model with no face section gets none of them):

| Bone | Role | Head | Weights |
|---|---|---|---|
| `jaw` | `jaw` | the `jaw` landmark | vertices within its radius that the template binds mostly to `head` (never the neck's), below the mouth line (the `mouth` landmark's height along `up`; the jaw's own height without a mouth) and not behind the hinge, fading out at the radius |
| `eye_l`, `eye_r` | `eye`, side `l` / `r` | the eye landmarks | vertices within the landmark's radius: full inside 70% of it, fading to the radius |

A landmark with a `part` takes only the vertices of that part within its radius, at full weight (and a jaw with a part needs no mouth
line). The face bones take their share from the bones that moved those vertices, so every vertex still sums to 1; at most four bones
per vertex (eight when `skin.maxInfluences` is over 4). They are found like any role (`Rig3D::find_role("eye", 0, "l")`, canonical names `eye_l` and `eye_r`), which is how an `IK3D` `lookAt` solver can aim them.
Without a `head` bone (tail and chain templates) or when the rig would pass 512 bones, no face bone is added and the rig says why in
its warnings; a bone of the rig already named `jaw`, `eye_l` or `eye_r` stops them too. The bones have no animation of their own:
clips and expression tools drive them.

### Staleness and provenance

`assets.json` records the provenance (provider `factoria rig.bake`, kind `model3d`) and a recipe whose inputs are the rig document,
the model document, every file the model reads and, for a textured model, its baked picture. When any changes the `.glb` is stale:
`rig.info` says so, `project.validate` warns, and `rig.bake` or `assets.regenerate {"stale": true}` builds it again. The same inputs
give the same bytes on every platform (the fit uses `+ - * /` and `sqrt` and ordered iteration only).


**Fewer draw calls: `mergeParts`.** Every part of the model is a submesh, and a skinned submesh is a draw call in each pass, so a character of
8 parts costs 16 calls with a shadow pass. `rig.bake {"path": ..., "mergeParts": true}` joins, after the fit, the submeshes that share a
material into one (in order of first appearance; the part names of a merged submesh are joined with `+`). Only the index list is regrouped: the
vertices, their joints and weights and the bind pose are the same, so a posed frame looks the same. The result lists `submeshesBefore` and
`submeshes`. The choice is kept in the recipe (`args.mergeParts`): a later `rig.bake` that leaves it out, `assets.regenerate` and `factoria
export` repeat it; `"mergeParts": false` turns it off. Without `path`, an explicit `mergeParts` bakes only the fresh documents whose recorded
choice differs (the others would write the same bytes); `force` bakes them all. Parts with different materials stay apart, and a model whose
parts all differ gains nothing (the bake warns). Because `+` joins the names, a part name may not contain `+` (the model document refuses it).
Merging inside a submesh with `blend` (alpha blending) loses the draw order the separate parts had: the triangles are drawn in the order of the
merged index list, so keep parts that must sort against each other apart (a different material) or do not merge that model.

## Skin weights

The `skin` section is optional: left out, every part gets the automatic weights with the defaults below.

```json
"skin": {
  "method": "auto",
  "maxInfluences": 4,
  "smooth": 1,
  "maxHops": 2,
  "locality": 1,
  "parts": {"claw": {"method": "rigid", "bone": "arm_lower_l"}},
  "edits": [
    {"op": "set", "bone": "hand_l", "weight": 1, "part": "glove_l"},
    {"op": "smooth", "iterations": 3, "select": {"by": "box", "min": [0.2, 1.3, -0.2], "max": [0.5, 1.6, 0.2]}},
    {"op": "mirror", "from": "l"}
  ]
}
```

### Methods

`method` is the default for every part, `parts.<part>.method` overrides it for one part (`parts.<part>.bone` names the bone a part
follows or is centred on; a part name the model does not have is an error with a "did you mean").

| Method | What it does | Use it for |
|---|---|---|
| `heat` | Bone heat diffusion on the surface of the mesh: each bone's weight spreads from the vertices nearest to it over a cotangent Laplacian, so the weights are smooth, local and follow the shape. The mesh is welded by position for the solve (the seams of a primitive, the hard edges of a box) and every connected piece is solved on its own, so a model made of several loose parts, or an SDF creature, works. | Organic and smooth models: people, creatures, tails. |
| `voxel` | Distance along a voxelised copy of the surface (a 72-cell grid, the shell thickened by one cell), from the voxels nearest to each bone. It needs no closed, manifold or consistently oriented mesh. It is also what a part falls back to when the heat solve cannot converge (the part's report says so in `note`). | A messy imported mesh; a model that makes the heat solve fail. |
| `rigid` | The whole part follows **one bone with weight 1**: `parts.<part>.bone`, else the part's own bone nearest to the part's centre. | Robots, doors, a character made of parts. |
| `auto` (default) | `heat`, except in a `generic` rig, where the bones were placed on parts and every part is `rigid`. | Most models. |

A vertex may follow only the bones that claim its part in the fit and their neighbours in the hierarchy (a part no bone claims may
follow all of the template's bones; the bones of a document chain, see "Secondary chains", are never anyone's neighbour or choice but
their own part's). A blend never reaches further than `maxHops` bones from the strongest bone of the vertex. Then the weights are
smoothed `smooth` passes over the surface, limited to `maxInfluences` and normalised, and the edits are applied in order. `locality`
(0.05 to 20) shapes the heat solve: higher keeps each bone's weights close to it (short blends at the joints), lower spreads them.

Heat diffusion needs vertices where the skin should bend. A primitive such as a box has vertices only at its corners: give a limb
`segments` (`"segments": [10, 2, 2]` on an arm, `[2, 10, 2]` on a leg) so there is a ring of vertices at each joint to blend, or the
weights of a long box can only change from one end to the other.

### Influences and large rigs

`maxInfluences` is 1 to 8, default 4. Over 4, the `.glb` gets a second set of attributes (`JOINTS_1`, `WEIGHTS_1`) when some vertex
follows a fifth bone, and the engine draws all eight where the quality's `maxSkinInfluences` allows it (the lowest preset keeps the
four strongest; docs/assets/ASSETS_IMPORT.md).

The weights cost bones x vertices. With more than 128 bones a vertex keeps its 32 strongest candidates while they are solved, so the
memory stays bounded. `heat` solves one system per bone and is the slow method on a large rig: with several hundred bones and
100,000 vertices it takes several seconds; `voxel` takes a fraction of that, and `rigid` almost nothing.

### Edits

`skin3d.set`, `add`, `smooth`, `normalize`, `limit` and `mirror` each append one entry to `skin.edits`. An edit works on the
vertices of `part` (one part or a list) and of the faces `select` matches (a face query of the model document: `by` box, sphere,
halfspace, part, normal, top, bottom, and, or, not, grow, shrink; `model.select` tries one), the vertices in both when both are
given and every vertex when neither is. Edits are applied in order after the automatic weights, so they survive a re-bake; the
weights are recomputed with the edit before anything is written, so an unknown bone or part fails and changes nothing.

| Edit | Fields | Effect |
|---|---|---|
| `set` | `bone`, `weight` (0 to 1, default 1) | The bone gets exactly that weight; the other influences share the rest in their proportions. A vertex whose only influence was the bone keeps it at 1. |
| `add` | `bone`, `amount` (-1 to 1) | Adds to the bone's weight (negative takes weight away) and normalises. |
| `smooth` | `iterations` (1 to 50), `strength` (0 to 1, default 0.5) | Moves each selected vertex's weights towards the average of its neighbours on the surface (welded by position); neighbours outside the selection take part, so the border blends in. |
| `normalize` | `threshold` (0 to 0.5, default 0.01) | Drops the influences under the threshold (a vertex keeps at least its strongest) and rescales to sum 1. |
| `limit` | `max` (1 to 8) | Keeps the `max` strongest influences of each vertex. |
| `mirror` | `from` (`l` = +X, `r` = -X) | Copies the weights of one side to the other: each vertex is paired with the vertex nearest to its mirror image across `symmetryX` (preferring a vertex of the mirrored part, `arm_l` <-> `arm_r`), and takes its weights with every bone swapped for its opposite (`arm_upper_l` <-> `arm_upper_r`; bones on the centre line keep themselves). A vertex with no partner within 2% of the model's size keeps its weights and is counted in `mirrorUnmatched`. Strands with no side (a skirt, a cape) pair with the strand whose head is their reflection, within the same 2%: with an odd count the strands with no partner are not copied onto another strand, and the vertices that follow them are counted in `mirrorUnmatched` too. |

### Rig commands

| Command | What it does |
|---|---|
| `skin3d.info {path}` | The effective settings, the edits with their index, the bones and the parts each follows, the `quality` of the weights and whether the `.glb` is fresh. Read-only. |
| `skin3d.auto {path, method?, part?, bone?, maxInfluences?, smooth?, maxHops?, locality?, clearEdits?, dryRun?, bake?}` | Chooses the method for everything or for one part, changes the settings, recomputes and bakes. With `part` and neither `method` nor `bone` it removes that part's override. |
| `skin3d.set / add / smooth / normalize / limit / mirror {path, part?, select?, ..., dryRun?, bake?}` | Appends the edit, shows how many vertices it changed (`verticesChanged`) and the `quality`, and bakes. |
| `skin3d.clear {path, index?}` | Removes one edit, or all of them, and bakes. |
| `skin3d.preview {path, bone?, mode?, pose?, views?, yaw?, pitch?, cell?, out?}` | Draws the weights (below) and returns the PNG as `$image`. Read-only. |

Every command computes the weights before it writes: a failure writes nothing. `bake: false` writes only the document (the `.glb`
is then stale; `rig.bake` bakes it), `dryRun: true` writes nothing.

### Quality measures

`rig.create`, `rig.bake` and every `skin3d.*` answer include a report of the weights (`skin` or `quality`): `vertices`,
`unweighted` (vertices the method gave nothing for: they follow the nearest bone), `maxInfluences` and `meanInfluences`,
`farBlends` (vertices that blend bones more than `maxHops` apart in the hierarchy, relative to their strongest bone),
`editsApplied`, `mirrorUnmatched`, the method that was used per part (with a `note` when it fell back), `boneVertices` (the
vertices each bone leads) and `idleBones` (bones that lead none: usually a part nobody matched, see `rig.fit`), the `heat`
solver's `pieces`, `failed` and `iterations`, and `warnings` that each say what was noticed and what to change. `quality.ok` is
true when there are no unweighted vertices, no far blends and no warnings.

### Looking at the weights

`skin3d.preview` draws the model with the software renderer of `model.preview` (no graphics device, the same pixels everywhere):
`bone` makes a heat map of that bone's weights (blue 0, green 0.5, red 1), without it each vertex has the weighted mix of the
colours of its bones, with a legend. `pose` (`{"arm_lower_l": 70}`, or a list of `{bone, degrees, axis?}`) bends bones about the axis
perpendicular to the bone (a knee or an elbow; `axis` sets another), taking their children along, and adds a second row with the
model deformed by linear blend skinning, the way a game would deform the `.glb`: creases, stretched triangles and parts left behind
are what a bad skin looks like. Fix what the picture shows with `skin3d.smooth` (a crease), `skin3d.set` (a part on the wrong
bone), `skin3d.auto` with `locality` or a method for that part, and `rig.fit` `parts` when a whole part follows the wrong bones.

## Clips, IK and retargeting

The bones of the `.rig.glb` are animated with `*.anim.json` 3D clips (`format` `factoria.anim3d/1`) that an `Animator` plays, and
bent by the `IK3D` component; all of it is described in [ANIMATION.md](ANIMATION.md) ("3D bone clips", "3D IK", "Generators",
"Retargeting", "Previewing a clip"). In short:

- `anim3d.generate {rig, kind}` writes a walk, run, trot, gallop, idle, swing, hit, jump, attack, crouch, death, fall, wave, climb, sit, turn, push, get_up_front or get_up_back clip from the skeleton's proportions.
- `anim3d.retarget {path, to, out}` carries a clip to another rig by the (role, index, side) of its bones, keeping planted feet.
  Between humanoids whose arms or legs rest in another direction (a T-pose and an A-pose) it turns the upper arms, forearms,
  thighs and shins so they point as the source's do (`matchRest`, default true; `compensated` says which and by how much).
- `anim3d.preview {path, rig}` draws a filmstrip of the clip on the model without a window (`yaws` for several angles).
- The editor's Animation panel edits these clips on the posed model: pick a bone, turn it with a gizmo or drag an IK handle, and the result is
  keyed with `anim3d.set_keys` / `ik3d.key` (see [EDITOR.md](EDITOR.md), "3D bone clips"). Its Weights button is `skin3d.preview`.
- Keep the same bone names in a rig that a clip names: re-fitting a rig (`rig.fit`) keeps them, but a different `options` (spine
  count, tail segments) changes which bones exist, and a clip that names one that is gone says so (`anim3d.info {path, rig}`).

## Secondary chains

A chain is a row of bones along one model part that a SpringBones component can swing: hair, a cape, a skirt, ears, a scarf. It is
part of the document (`chains`), so `rig.fit` and `rig.bake` place the bones again whenever the model changes:

```json
"chains": [
  {"part": "hair", "from": "head", "segments": 4},
  {"part": "skirt", "from": "root", "segments": 3, "count": 8},
  {"name": "ear", "part": "ear_l", "from": "head", "segments": 2, "mirror": true}
]
```

`rig.add_chain {path, part, from?, segments?, count?, name?, mirror?}` writes one (and `rig.remove_chain {path, name}` takes it
out); `rig.info` lists the chains with their bones and length.

`model.hair_cards {path, region, guides, rig, ...}` (MODELING_EDITING.md, "Hair cards") grows the hair cards of a model and adds their chain through this command in one call.

- `part` is the model part the chain hangs from; a part the model does not have is an error that lists the parts. `from` is the bone of
  the template the first chain bone hangs from (default `root`; `head` for hair); a bone the template does not have is an error
  with "did you mean".
- The bones run along the part's longest axis (the vertical one when it is at least 0.6 of the longest, so hair, capes and skirts hang
  down), from the end of the part nearest the `from` bone to the far end, in `segments` equal bones (1 to 16). The first one is a child of
  `from`, each next one a child of the one before.
- `count` (1 to 32) puts that many chains side by side across the part's section: a ring for a skirt, a row for a flat part such as a
  cape. `mirror` makes a left and a right set (the left is the +X side of the symmetry plane), `count` per side: it is how ears are made
  from one part.
- The bones are named `<name>_<strand>_<segment>` (`hair_0_2`, `ear_0_1_l`), `name` being the chain's `name` or the part's name.
  Their role is `chain`, `chain` carries the chain's name and `chainIndex` the strand (unique in the chain: the `_r` strands of a
  mirrored chain follow the `_l` ones), both in `rig.info`'s fit and in the baked `.glb`'s node extras (`chain`, `chainIndex`), where
  SpringBones finds them. The part follows only its chain's bones (see the skin paragraph below). A chain bone's `index` is its
  segment and its `side` is `l` or `r` on a mirrored chain, but several strands share them: find a chain bone by `chain` + `chainIndex` +
  `segment`, not by role. A chain cannot be called like the template's own chain (`tail` on a quadruped, a bird, a generic or a `tail` rig;
  `chain` on a `chain` rig): `rig.add_chain` names a chain of the part `tail` `tail_2` there, and a `name` that is taken is an error.
- The skin has at most 512 bones. When the template's bones plus the chains' are more, the error names how many bones each chain uses
  and how many are left: lower `segments` or `count`, drop `mirror`, or lower the template's options.

- The skin of a part with chains does not use `heat`: its report says `method: "chain"`. Each vertex of the part follows only that
  part's chain bones and the `from` bone, never a limb or any other bone. It picks the strand (one chain of `count`) whose segments are
  nearest, and blends along that strand: each bone has full weight in the middle of its segment and fades into the next one over
  one segment, and the `from` bone fades out over the first segment, so the root of the chain is all `from` and the hair stays with the head. No other part ever
  follows a chain bone. `parts.<part>.bone` still binds the part to the bone you name instead, and `skin3d.*` edits (set, add,
  smooth, normalize, limit, mirror, which pairs `_l` and `_r` chain bones and maps a strand with no side, such as one of a skirt, to the strand of the same chain and segment on the other side of the symmetry plane) work on chain bones like any other. A `method` asked for such a part is not used, and the skin report's warnings say so.

The result of `rig.add_chain` ends with the SpringBones component to add to the entity.

## Limits and known gaps

- Skin weights are automatic plus edits: there is no brush. The posed preview of `skin3d.preview` bends bones about one axis; it
  is a check of the weights, not an animation (`anim3d.preview` draws a clip).
- Heat diffusion works on the vertices the mesh has: a long box without `segments` cannot blend along its length (see "Methods").
- The weights follow the bones of the fit: a vertex never follows a bone further than `maxHops` bones from its strongest one, whatever the heat says.
- The skeleton is the rest pose only, every bone with identity rotation: a bone has no roll or twist axis yet. A 3D clip rotates
  a bone in the model's axes, so the same angles bend any bone the same way whatever its direction.
- A textured model's rig uses the picture the model's own bake wrote. If the model is baked for the first time after the rig,
  bake the rig again (`rig.bake {"force": true}`): the rig only learns of the picture once it exists. `rig.bake` warns when a
  textured model has not been baked.
- A model document is the only thing a rig fits (not a `.glb` you imported); merged and LOD results are not used.
- At most 512 bones; the name of a bone of a generic rig is lowercase letters, digits and underscores.
