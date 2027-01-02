[Back to the index](../README.md)

# Commands: material

## `material.check`

Since 0.74.0.

Warn about values no real surface has, in a material, an entity or a scene, naming the nearest preset.

Capabilities: read

Give one of material (.material.json, .model.json, .glb, .gltf), entity (an id of the open scene) or scene (a scene file). Returns {count, warnings: [{code, material|entity, field, value, range, why, preset}], skipped?, note}; a scene groups equal ones: entities, entityIds. Warnings, never errors; `ignore` hides codes a stylised game keeps. Example: {"scene": "scenes/main.scene.json"}

Codes: too_dark (darker than charcoal), too_bright (brighter than fresh snow), metal_too_dark, A brightness warning adds luminanceLinear and its range is {minLuminanceLinear, maxLuminanceLinear}. partial_metalness (between 0 and 1 over a whole surface), value_out_of_range, ior_out_of_range (under 1.3 or over 2.5), ior_on_metal, coloured_reflectance (a tinted specularColor on a non-metal), displacement_ignored (a displacementMap that builds no relief: material with vertex(), a skinned, morph, animated or blended mesh, no UVs, or two sides on the same points). A color that a texture multiplies, an exactly white color, unlit and custom-lit materials and see-through surfaces (blend, color alpha, transmission) are not judged for brightness. A model file's materials are checked, not the MeshRenderer color that tints them; a materialColors entry is judged in place of the file's color. In a .material.json the params named color, baseColor, albedo, metallic, roughness and ior are read; what an entity's material has no param for is checked on its MeshRenderer, though surface() may override it. Lights are not checked. At most 200 warnings are listed (notListed counts the rest).

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | no | Project-relative .material.json, .model.json, .glb or .gltf to check. Path the command reads. |
| `entity` | string | no | Id of an entity of the open scene; its MeshRenderer is checked. |
| `scene` | string | no | Project-relative scene file; every MeshRenderer in it is checked. Path the command reads. |
| `ignore` | array | no | Warning codes to leave out, for values you keep on purpose. |

## `material.graph.generate` (modifies state)

Since 0.32.0.

Generate the GLSL snippet of a material from its node graph and record its hash in the material file.

Capabilities: read, writeProject

Checks the "graph" of the material (as material.graph.validate), generates the snippet (readable GLSL, one line per node with a comment naming the node id; the same graph gives the same bytes) into the file named by "shader" and writes "graphHash" (SHA-256 of the snippet) into the material file. With `graph` the command checks, stores and generates that graph instead of the one in the file (the node editor saves through it, so the snippet and the hash have one writer). A snippet that does not match the recorded hash was edited by hand (or was written without a graph): the command refuses and changes nothing, because the edit would be lost. Then either pass force true to overwrite it, or delete "graph" from the material to keep the hand-written code. A texture that a texture.normal or parallax node reads gets "data": true when it says nothing about it (`markedData` names them). With dryRun true nothing is written. The material file is rewritten (2-space JSON, same key order; hand formatting is lost). Returns {material, shader, state, written, hash, usedNodes, markedData, warnings}; state is the one material.graph.validate reports before the write. Run shader.compile afterwards. Example: {"material":"materials/dissolve.material.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `force` | boolean | no | Overwrite a snippet that was edited by hand (or never generated). Default false. |
| `graph` | object | no | A graph to store in the material and generate the snippet from, instead of the one the file holds (the node editor saves this way). |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.graph.nodes`

Since 0.32.0.

List the node types of the material graph library, with their inputs, outputs and the kinds they work in.

Capabilities: read

Returns {format, kinds, categories, nodes: [{type, category, doc, kinds, stage, needs?, inputs: [{name, type, default?, doc}], outputs: [{name, type, doc}]}], example}. `format` says how the "graph" of a *.material.json is written; `example` is a complete material of the asked kind (a dissolve for mesh and sprite, a wobbly vignette for post, passing clouds for light) whose graph passes material.graph.validate. An input type "gen" is a float or a vector; a float widens by itself. `stage` is "fragment" for nodes that sample textures or read the view direction (not allowed in the path of the output's vertexOffset). `kinds` of a node are the material kinds it works in ("mesh", "sprite", "post", "light"; the output node has one entry per kind, with that kind's fields); a node used in another kind is an error that says what to use. Filters: `kind` ("mesh", "sprite", "post" or "light"; the example is of that kind), `category`, `type`. Example: {"kind":"post","category":"input"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string | no | Only nodes that work in this material kind ("mesh", "sprite", "post" or "light"). |
| `category` | string | no | Only this category: constant, input, texture, math, noise, effect or output. |
| `type` | string | no | Only this node type, e.g. "noise.fbm". |

## `material.graph.validate`

Since 0.32.0.

Check the node graph of a material and say whether its snippet is in sync with it.

Capabilities: read

Checks the "graph" of a *.material.json: node ids and types, constants, the params and textures nodes name, links (unknown node or port, a second link into an input, type mismatches), cycles, the output node, nodes that need the fragment stage on the path of vertexOffset and the material kind. Every error has a JSON pointer into the material file, what is wrong and how to fix it. Returns {material, ok, errors: [{pointer, message, hint}], warnings, snippet: {path, state}}. state: "in_sync", "graph_changed" (the snippet is what the previous graph made: generate updates it), "hand_edited" (the snippet no longer matches graphHash: generate refuses without force), "unmanaged" (a snippet that no generator wrote), "hash_missing", "missing" (no file), "unreadable" (a file or folder is there and cannot be read: `snippet.error` says why) or "unchecked" (the graph has errors). With `graph` (an object like the one in the file) that graph is checked instead of the file's: the editor's canvas validates the graph it holds in memory this way, against the params, textures and kind of the saved material. Example: {"material":"materials/dissolve.material.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command reads. |
| `graph` | object | no | A graph to check instead of the one in the file (same format as "graph" of the material). Pointers still start at /graph. |

## `material.info`

Since 0.2.0.

Describe a custom material: lighting, alpha mode, params with types, defaults, ranges and docs, textures, programs and compile state.

Capabilities: read

Reads a *.material.json (schemas/material.schema.json) and returns {material, doc, kind, mode, shader, lighting, alphaMode, doubleSided, params: [{name, type, default, min?, max?, doc, implicit?, instanced?}], textures: [{name, default, sampler, doc, data?}], vertexAttributes?, instanceLayout?, programs, compile: {state, dialect, toolFound, hint?}}. `kind` is "mesh" (default), "sprite", "sky", "post", "compute" or "light". params are listed in the order of the uniform block (alphabetical); `implicit` marks alphaCutoff, which alphaMode "clip" adds by itself. compile.state is "compiled" when the cache holds this exact material for this machine's dialect, else "not_compiled" (run shader.compile); nothing is compiled by this command. A material file with errors returns them (JSON pointer, message, fix). Example: {"material": "materials/water.material.json"}

`lighting` is "pbr", "unlit" or "custom" (the snippet defines light(), the engine's light loop calls it once per light, or lighting(), your own loop). `programs` are the shader programs the material makes: mesh, mesh_skin, prepass and prepass_skin, plus shadow and shadow_skin when the snippet defines vertex() or the alpha mode is clip, then the variants that blend morph targets (mesh_morph, mesh_skin_morph, [shadow_morph, shadow_skin_morph,] prepass_morph, prepass_skin_morph); a sprite material makes quad and quad_plain, a sky material one program, sky, a post material one, post, a light function one, light_function. `mode` is "snippet" or "full". A full-shader material (the file holds your own vertex and fragment stages, docs/shaders/SHADERS_FULL.md) has no lighting, alphaMode or doubleSided; it returns shadow ("depth", "custom" or "none"), prepass and passes [{name, cull, depthTest, depthWrite, blend, program, programSkin}], and its `programs` list one program and one skinned program per pass (mesh, mesh_skin, pass1, pass1_skin, ...), then shadow and shadow_skin for "custom", then prepass and prepass_skin. A compute material also returns workgroupSize [x, y, z] and buffers [{name, binding, access, stride, doc, fields: [{name, type, offset, doc}]}] (std430 layout) and images [{name, binding, format, access, width, height, doc}]; `runsOn` and `notOn` list the platforms the kind has shaders for (compute: not android or web). `instanced` marks a mesh or sprite param whose value every entity (sprite: every quad) gives itself inside ONE draw (it travels in the instance data instead of the uniform block); `instanceLayout` {vec4, slots: [{name, vec4, offset, components}]} says where; `vertexAttributes` lists the extra mesh channels (uv1, color1) vertex() reads as vertex_uv1 and vertex_color1 (docs/SHADERS.md, "The material file").

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/water.material.json. |

## `material.param.create` (modifies state)

Since 0.32.0.

Add a param to a material file (the Graph panel's "+").

Capabilities: read, writeProject

Adds the param `name` to "params" of the material file and changes nothing else. `type` is float, vec2, vec3, vec4 or color; without `default` the value is 0 in every component (1 for a color), moved into min..max when they are given. Without `doc` a placeholder is written (the file format requires one: AIs read it through material.info), so write one. The result is checked as the file is: a name that is taken (params and textures share one namespace), starts with gn_ or fa_, is a GLSL word or a name of the snippet contract is refused with the fix, and nothing is written. With dryRun true nothing is written. The file is rewritten (2-space JSON, same key order; hand formatting is lost). `index` inserts the param at that position of "params" (default: the end; the order of textures decides their slots). Returns {material, kind, name, entry, index, written, snippet, warnings}; `entry` is what was added. material.param.delete takes it back: call this with its `entry` and `index`. Example: {"material":"materials/dissolve.material.json","name":"glow","type":"float","min":0,"max":1}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The new param's name: a GLSL identifier (it is a variable of the snippet), unique among the params and textures, without the prefix gn_ or fa_. |
| `type` | string | yes | float, vec2, vec3, vec4, or color (a vec4 the editor shows as a color picker). |
| `default` | any | no | A number for float, an array of 2, 3 or 4 numbers for the others. Default: zeros (a color: white). |
| `min` | number | no | Smallest sensible value (the editor slider's start); the default is checked against it. |
| `max` | number | no | Largest sensible value (the editor slider's end); the default is checked against it. |
| `index` | integer | no | Position in "params" to insert at (0 = first; past the end = last). Default: the end. material.param.delete returns it: pass it to put a deleted param back where it was. |
| `instanced` | boolean | no | true: every entity's value travels in the instance data (docs/SHADERS.md, params). |
| `doc` | string | no | What it holds or does, with its unit. Default: a placeholder to replace. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.param.delete` (modifies state)

Since 0.32.0.

Remove a param from a material file; refused while graph nodes read it unless forced.

Capabilities: read, writeProject

Removes the param `name` from "params" of the material file. When nodes of the graph read it (the file's, and `graph` when passed) the call is refused with error code in_use and the node ids in data.nodes: point or delete those nodes first, or pass force true, which removes those nodes and the links that touch them too (the nodes' own inputs fall back to their defaults). `graph` is the graph the editor holds in memory: it, not the file's graph, says which nodes read the param; the result's `graph` is that graph changed, and it is never written. When the shader snippet is the one the graph generated (state in_sync) it is generated again (`snippet.regenerated`); any other snippet is left alone, and `warnings` says when it still uses the name. Scenes and prefabs that set the name in MeshRenderer.materialParams are NOT changed. With dryRun true nothing is written; the file is rewritten (2-space JSON, hand formatting is lost); the last param leaves "params" as an empty object where it was. Returns {material, kind, name, entry, index, removedNodes, written, snippet, warnings[, graph]}; `entry` is the definition removed and `index` its position: material.param.create with both takes it back. Example: {"material":"materials/dissolve.material.json","name":"glow"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The param to remove. |
| `force` | boolean | no | Also remove the nodes that read it (and their links). Default false. |
| `graph` | object | no | The graph the editor holds in memory (same format as "graph" of the material). The nodes in it that read the name are followed as well, and the result's `graph` is that graph changed; it is never written. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.param.rename` (modifies state)

Since 0.32.0.

Rename a param of a material file and the graph nodes that read it.

Capabilities: read, writeProject

Renames the param `name` to `newName` in "params" of the material file and points every node of the file's graph that reads it at the new name (`renamedNodes`). With `graph` the nodes of that graph are followed too (the Graph panel passes the graph it holds, unsaved edits included) and the result's `graph` is that graph changed; it is never written. The new name is checked as a new one is (taken, gn_ or fa_ prefix, GLSL words...): refused with the fix, nothing is written. When the shader snippet is the one the graph generated (state in_sync) it is generated again, so the file and its snippet stay in step (`snippet.regenerated`); any other snippet is left alone, and `warnings` says when it still uses the old name. Scenes and prefabs that set the old name in MeshRenderer.materialParams are NOT changed. With dryRun true nothing is written; the file is rewritten (2-space JSON, hand formatting is lost). Returns {material, kind, name, newName, renamedNodes, written, snippet, warnings[, graph]}: call it again with the names swapped to take it back. Example: {"material":"materials/dissolve.material.json","name":"glow","newName":"glow2"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The param to rename (material.info lists them). |
| `newName` | string | yes | Its new name, a GLSL identifier unique among the params and textures, without the prefix gn_ or fa_. |
| `graph` | object | no | The graph the editor holds in memory (same format as "graph" of the material). The nodes in it that read the name are followed as well, and the result's `graph` is that graph changed; it is never written. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.param.set_default` (modifies state)

Since 0.32.0.

Set the default value of one param of a material file (the Graph panel's "Set as default").

Capabilities: read, writeProject

Writes `value` as the "default" of the param `param` in the material file and changes nothing else (the shader snippet and the graph stay as they are: a default is read at run time, so no snippet needs to be generated again). The value is checked as the file is: a float param takes a number, vec2, vec3, vec4 and color take an array of 2, 3 or 4 numbers, and the value must be inside min and max when the param has them. Nothing is written when the value is already the default. With dryRun true nothing is written. The file is rewritten (2-space JSON, same key order; hand formatting is lost). Returns {material, param, previous, value, written}: call it again with `previous` to take the change back. Example: {"material":"materials/dissolve.material.json","param":"dissolve","value":0.4}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `param` | string | yes | The name of a param written in the material file's "params" (material.info lists them). |
| `value` | any | yes | The new default: a number for a float param, an array of 2 to 4 numbers for the others. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.presets`

Since 0.74.0.

Physical values of real surfaces and lights by name: base color, roughness, metalness, ior; color temperature and relative intensity.

Capabilities: read

Returns {materials: [{name, kind, doc, color: {srgb, linear}, colorRange, roughness: [min, max], metallic, ior?, transmission?}], lights: [{name, kind, doc, temperature, color, intensity}], note}. Example: {"kind": "metal"}

Metals have measured reflectances and no ior. `color` is the middle of colorRange. Light `intensity` is relative (noon_sun = 1, the default Light.intensity), not a photometric unit, and `color` comes from the temperature (black body). docs/SHADERS.md, "Physical values".

| Argument | Type | Required | Description |
|---|---|---|---|
| `kind` | string | no | A family such as metal, wood, stone, plastic, sun or screen, or 'material' or 'light' for one whole table. |
| `query` | string | no | Words that must all appear in the name, kind or description. |

## `material.texture.create` (modifies state)

Since 0.32.0.

Add a texture to a material file (the Graph panel's "+").

Capabilities: read, writeProject

Adds the texture `name` to "textures" of the material file and changes nothing else. `default` is the project-relative texture used when an entity gives none; `sampler` is linear, linearRepeat, nearest or nearestRepeat. Without `doc` a placeholder is written (the file format requires one: AIs read it through material.info), so write one. The result is checked as the file is: a name that is taken (params and textures share one namespace), starts with gn_ or fa_, is a GLSL word or a name of the snippet contract is refused with the fix, and nothing is written. With dryRun true nothing is written. The file is rewritten (2-space JSON, same key order; hand formatting is lost). `index` inserts the texture at that position of "textures" (default: the end; the order of textures decides their slots). Returns {material, kind, name, entry, index, written, snippet, warnings}; `entry` is what was added. material.texture.delete takes it back: call this with its `entry` and `index`. Example: {"material":"materials/dissolve.material.json","name":"maskMap","sampler":"linearRepeat"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The new texture's name: a GLSL identifier (it is a variable of the snippet), unique among the params and textures, without the prefix gn_ or fa_. |
| `default` | string | no | Project-relative texture used when an entity gives none. |
| `index` | integer | no | Position in "textures" to insert at (0 = first; past the end = last): the order decides the texture slots. Default: the end. material.texture.delete returns it: pass it to put a deleted texture back in its slot. |
| `data` | boolean | no | true for a texture that is not colour (a normal map, roughness, a mask, a height): read as the file holds it in every scene. |
| `sampler` | string | no | linear (default), linearRepeat, nearest or nearestRepeat: filtering and wrapping of the sampler. |
| `doc` | string | no | What it holds or does, with its unit. Default: a placeholder to replace. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.texture.delete` (modifies state)

Since 0.32.0.

Remove a texture from a material file; refused while graph nodes read it unless forced.

Capabilities: read, writeProject

Removes the texture `name` from "textures" of the material file. When nodes of the graph read it (the file's, and `graph` when passed) the call is refused with error code in_use and the node ids in data.nodes: point or delete those nodes first, or pass force true, which removes those nodes and the links that touch them too (the nodes' own inputs fall back to their defaults). `graph` is the graph the editor holds in memory: it, not the file's graph, says which nodes read the texture; the result's `graph` is that graph changed, and it is never written. When the shader snippet is the one the graph generated (state in_sync) it is generated again (`snippet.regenerated`); any other snippet is left alone, and `warnings` says when it still uses the name. Scenes and prefabs that set the name in MeshRenderer.materialParams are NOT changed. With dryRun true nothing is written; the file is rewritten (2-space JSON, hand formatting is lost); the last texture leaves "textures" as an empty object where it was. Returns {material, kind, name, entry, index, removedNodes, written, snippet, warnings[, graph]}; `entry` is the definition removed and `index` its position: material.texture.create with both takes it back. Example: {"material":"materials/dissolve.material.json","name":"maskMap"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The texture to remove. |
| `force` | boolean | no | Also remove the nodes that read it (and their links). Default false. |
| `graph` | object | no | The graph the editor holds in memory (same format as "graph" of the material). The nodes in it that read the name are followed as well, and the result's `graph` is that graph changed; it is never written. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.texture.rename` (modifies state)

Since 0.32.0.

Rename a texture of a material file and the graph nodes that read it.

Capabilities: read, writeProject

Renames the texture `name` to `newName` in "textures" of the material file and points every node of the file's graph that reads it at the new name (`renamedNodes`). With `graph` the nodes of that graph are followed too (the Graph panel passes the graph it holds, unsaved edits included) and the result's `graph` is that graph changed; it is never written. The new name is checked as a new one is (taken, gn_ or fa_ prefix, GLSL words...): refused with the fix, nothing is written. When the shader snippet is the one the graph generated (state in_sync) it is generated again, so the file and its snippet stay in step (`snippet.regenerated`); any other snippet is left alone, and `warnings` says when it still uses the old name. Scenes and prefabs that set the old name in MeshRenderer.materialParams are NOT changed. With dryRun true nothing is written; the file is rewritten (2-space JSON, hand formatting is lost). Returns {material, kind, name, newName, renamedNodes, written, snippet, warnings[, graph]}: call it again with the names swapped to take it back. Example: {"material":"materials/dissolve.material.json","name":"maskMap","newName":"maskMap2"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/dissolve.material.json. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `name` | string | yes | The texture to rename (material.info lists them). |
| `newName` | string | yes | Its new name, a GLSL identifier unique among the params and textures, without the prefix gn_ or fa_. |
| `graph` | object | no | The graph the editor holds in memory (same format as "graph" of the material). The nodes in it that read the name are followed as well, and the result's `graph` is that graph changed; it is never written. |
| `dryRun` | boolean | no | Check and report what would be written, and write nothing. Default false. |

## `material.toon` (modifies state)

Since 0.77.0.

Write a toon material (two tones, rim, matcap, outline) with FactorIA's stock toon shader.

Capabilities: read, writeProject

Writes `path` (.material.json) and, unless it is there, the snippet `shader`. The surface colour, normal map and emission come from the model and the MeshRenderer as with any material. Returns {path, shader, written, warnings?, nextSteps}. Example: {"path": "materials/hero.material.json", "outline": "screen", "params": {"shadingToony": 0.95}}

`params`: shadeColor, shadeFromBase, shadingShift, shadingToony, ambientFlat, rimColor, rimPower, rimLift, rimLighting, matcapColor, alphaCutoff (alphaMode clip), outlineWidth and outlineColor (with an outline). `textures`: shadeTex, matcapTex, rimTex, outlineMask. docs/SHADERS.md, "Toon".

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | yes | Project-relative .material.json to write. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `outline` | string ["none","world","screen"] | no | Outline: width in metres (world) or as a fraction of the picture's height (screen). Default "none". |
| `params` | object | no | Values of the toon params, stored as the material's defaults. |
| `textures` | object | no | Project-relative images for shadeTex, matcapTex, rimTex or outlineMask. |
| `alphaMode` | string ["opaque","clip","blend"] | no | How the base color's alpha is used. Default "opaque". |
| `doubleSided` | boolean | no | Draw back faces too. Default false. |
| `doc` | string | no | What the material is for. |
| `shader` | string | no | Where the snippet is (or is written). Default "shaders/stock_toon.surface.glsl". Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |
| `overwrite` | boolean | no | Replace the material file if it exists. Default false. |

