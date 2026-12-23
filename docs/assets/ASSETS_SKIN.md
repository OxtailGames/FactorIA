# Assets: what a skin costs, and making it cost less

[Assets](../ASSETS.md) > Assets: what a skin costs

A skinned model costs by its joints (each character has a palette of 48 bytes per joint, built every frame), by the
joints each vertex follows (the vertex shader adds them up, and more than four take a wider vertex), by its skinned
vertices, by its morph targets and by its skins (a draw call and a palette each). The engine draws up to 512 joints
and 8 influences ([2D and skeletal animation](../animation/ANIMATION_2D.md), "How it is drawn"); what a given device can afford is less.

## Budgets per platform

`assets.validate_model` compares a model with the budgets of the desktop (`windows`, `macos`, `linux`), mobile
(`ios`, `android`) and web platforms, and says which platforms it passes, with the number, the limit, what it costs and
what to do. Over a budget is a finding, never an error: the model loads and draws.

| Finding | What is counted | Key of `budgets` | Desktop | Mobile | Web |
| --- | --- | --- | --- | --- | --- |
| `skin_joints_heavy` | joints of the largest skin | `skinJoints` | 256 | 64 | 128 |
| `skin_influences_heavy` | joints the busiest vertex follows | `vertexInfluences` | 8 | 4 | 4 |
| `skinned_vertices_heavy` | skinned vertices of the file, once per node that draws them | `skinnedVertices` | 100000 | 30000 | 50000 |
| `morph_targets_heavy` | morph targets of the richest primitive | `morphTargets` | 128 | 52 | 52 |
| `skin_palettes_heavy` | skins of the file | `skinPalettes` | 16 | 4 | 8 |

A project sets its own limits in `factoria.json`, a number for every platform or one per platform
([Performance budgets](../performance/PERFORMANCE_BUDGETS.md)):

```json
"budgets": {
  "skinJoints": { "default": 200, "android": 75 },
  "vertexInfluences": { "android": 4 }
}
```

The same findings, and `skin_joints` (over 512 joints: drawn in the bind pose), are warnings of `project.validate`
for the models the game ships. `factoria export` for Android and iOS lists those of its platform, and `assets.import`
adds them to the warnings of the model it writes.

## Making a skin cheaper: `assets.optimize_skin`

```
factoria call assets.optimize_skin '{"path":"assets/models/robot.glb","maxInfluences":4,"pruneJoints":true,"dryRun":true}'
factoria call assets.optimize_skin '{"path":"assets/models/robot.glb","maxInfluences":4,"out":"assets/models/robot.mobile.glb"}'
```

It rewrites a `.glb` or `.gltf` of the project. Replacing a file needs `"overwrite": true`, `out` writes another file
of the same kind, and `dryRun` only reports.

- `maxInfluences` (1 to 8) keeps the heaviest joints of each vertex and makes their weights add up to 1 again. The
  second `JOINTS` / `WEIGHTS` set goes when nothing needs it. `verticesReduced` and `largestWeightDropped` (the largest
  share of weight one vertex lost) say how much the shape can differ.
- `pruneJoints` takes out of each skin the joints that no vertex follows, that have no joint to keep below them and
  that nothing names. The node stays in the file, so clips and hierarchy are untouched. Each skin lists `removed`, and
  `keptWithoutWeight` with the reason.

A joint without weight stays when:

- its name is a string anywhere in a `.json` of the project (an attachment or socket, an IK or spring field, a clip
  track, a chain; the bone list of a `.rig.json` does not count), or a string literal of a script (`.js`, `.mjs`);
- a clip of the file moves it;
- it has a role or belongs to a chain, as the bones `rig.bake` writes do (3D clips and IK find bones by role: to drop
  bones of a generated rig, change its rig document instead);
- the VRM data names it, or it is the skin's skeleton root.

A name that a script puts together at run time (`'finger_' + i`) is not seen: check the `removed` list, or keep the
original with `out`. A mesh drawn with several skins keeps all their joints. Files with compressed geometry
(EXT_meshopt_compression, KHR_draco_mesh_compression) or with extensions the rewrite does not know are refused;
`factoria export` compresses after. A `.gltf` gets its data in a new file next to it, `<name>.skin.bin`
(`<name>.skin2.bin` when that one exists, and so on); the old buffers are left where they are. An `out` copy keeps the
provenance of the model in `assets.json`. Importing the model again brings the whole skin back, unless the import does
the reduction (below).

## At import

`assets.import` takes the same two options as `skin`, for a model it writes as `.glb` or `.gltf`:

```
factoria call assets.import '{"source":"/path/robot.fbx","skin":{"maxInfluences":4,"pruneJoints":true}}'
```

It records them as the import setting `skin` of the asset (`assets.json`), so importing the file again does the same.
`defaults.model.skin` sets it for every model imported. A mistake in the setting is a warning of the import, never a
reason to refuse the model; one in the `skin` of the call is an error.
