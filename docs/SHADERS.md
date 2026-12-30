# Custom shaders (materials)

A **material** gives some meshes their own look: a pulsing gem, dissolving armor, water, grass in the wind, a rim glow.
You write a small GLSL **snippet** and a **material file** that names it and declares its parameters. The engine injects
the snippet into its own mesh shader, so instancing, skinning, lights, shadows, fog and sky reflections keep working.
You never write a vertex shader, a fragment shader or a `main`, unless you ask for it with a
[full shader](#full-shaders-and-passes).

The loop for an AI (or a person):

1. Write `materials/<name>.material.json` and `shaders/<name>.surface.glsl`.
2. `shader.compile` (MCP `shader_compile`) with `{"material": "materials/<name>.material.json"}`; fix every error it
   lists and call it again until `ok` is `true`. `material.info` describes a material (params, textures, ranges, docs).
3. Put `"material": "materials/<name>.material.json"` on a `MeshRenderer` and look at the result with
   `factoria run --headless --frames 60 --screenshot-at 59` (MCP `game_screenshot`).
4. `factoria validate` checks and compiles every material for every platform.

`MeshRenderer.material` and `MeshRenderer.materialParams` are in `docs.components`; the file format is
`schemas/material.schema.json`.

## The material file

`materials/<name>.material.json` (format `factoria.material/1`):

| Key | Meaning |
|---|---|
| `format` | Always `"factoria.material/1"`. Required. |
| `shader` | Project-relative path of the snippet, e.g. `"shaders/pulse.surface.glsl"`. Required. |
| `doc` | What the material looks like and is for. Shown by `material.info`. |
| `kind` | What the material is for: `"mesh"` (default; the surface of a `MeshRenderer`, what this page describes), or `"sprite"` (a 2D item: `Sprite`, `Shape2D`, `Tilemap`, `Text`, particles; [below](#materials-on-sprites-shapes-tiles-text-and-particles)), or `"sky"` (the background of a 3D scene; [below](#sky-materials)), or `"compute"` (a program that runs on the GPU over storage buffers; [Compute materials](#compute-materials)), or `"post"` (one full-screen pass of the post-processing stack; [below](#post-process-materials)). Every kind compiles. |
| `lighting` | `"pbr"` (default): the engine's lighting, fog and sky reflection. `"unlit"`: the surface albedo is drawn as it is, plus emission and fog. `"custom"` (mesh materials only): your snippet defines `light()` (and optionally `ambient()`), which the engine's light loop calls once per light instead of its own shading, or `lighting()`, your own loop (see "Custom lighting" below); shadows, attenuation, emission and fog stay the engine's. |
| `alphaMode` | `"opaque"` (default): alpha is ignored. `"clip"`: fragments with `alpha` below `alphaCutoff` are discarded, also in the shadow pass. `"blend"`: drawn with the blended meshes, far to near. |
| `doubleSided` | `true` draws back faces too. Default `false`. |
| `outline` | `"world"` or `"screen"`: draws an outline around the mesh (see [Outline](#outline) below). Default none. |
| `params` | Typed parameters the snippet reads (below). |
| `textures` | Textures the snippet samples (below). |
| `vertexAttributes` | Extra mesh channels `vertex()` reads: `["uv1"]` (glTF `TEXCOORD_1`), `["color1"]` (glTF `COLOR_1`) or both (see "Per-instance params and vertex channels" below). Default none. |
| `mode` | `"snippet"` (default) or `"full"`: the file holds your own vertex and fragment stages and `passes`, `shadow` and `prepass` apply ([Full shaders and passes](#full-shaders-and-passes)). |
| `graph` | Optional [node graph](#node-graphs) the snippet is generated from. |
| `graphHash` | Written by `material.graph.generate`: the hash of the snippet it generated. Do not write it by hand. |

**Params.** Each key is a variable of your snippet (`"strength"` becomes `strength`). Every param needs `type`, `default`
and a `doc` saying what it does and its unit (AIs read these through `material.info`).

| `type` | `default` | In GLSL |
|---|---|---|
| `float` | `1.5` | `float` |
| `vec2`, `vec3`, `vec4` | `[0.1, 0.2]` (2, 3 or 4 numbers) | `vec2`, `vec3`, `vec4` |
| `color` | `[1, 0.5, 0, 1]` (always 4 numbers) | `vec4` |

`min` and `max` are optional; they document the range (`material.info` lists them) and are checked against the default.
`"instanced": true` (optional, default `false`) gives every entity its own value inside one draw call (below). At most **16
params** (each takes a `vec4` of a 256-byte block), counting the implicit `alphaCutoff`; the instanced params do not count
for it (they have their own limit, 3 vec4).

**Textures.** Each key `waves` gives you the GLSL names `waves` (the texture) and `waves_smp` (its sampler). Fields:
`default` (project-relative image used when an entity gives none), `sampler` (`linear` default, `linearRepeat`,
`nearest`, `nearestRepeat`; use a `Repeat` one when you scroll or tile), `data` (see below) and a required `doc`
(channels, color space). At most **4 textures**; pack masks into the channels of one image. A texture can be read in `surface()`, in `light()`
and in `vertex()` (see "Textures in `vertex()`" below).

**Data textures.** A normal map, roughness, metalness, occlusion, a mask or a height holds numbers, not colour: declare it
`"data": true` and the snippet reads the values of the file as they are in every scene, gamma or linear, with mips
averaged on those values (a KTX2 twin too). Without it, the texture is colour: in a linear scene the GPU decodes it from
sRGB, so a flat normal map (128, 128, 255) reads as a tilted one. It holds for the default and for the file an entity
gives in `materialParams`. One file may be declared twice, as colour and as data; in a linear scene that keeps two images
in memory, in a gamma scene one. A scene load prepares the data textures a material names as `default`; one that only an
entity's `materialParams` names is loaded as data at its first draw. A texture of `render.textureFromPNG` is made as a colour (it has no data form; the log
says so), and a render target or compute image gives what it holds.

```json
"textures": {"normalTex": {"default": "textures/brick_normal.png", "data": true, "doc": "Tangent-space normal."}}
```

**Names.** Params and textures share one namespace. A name is a GLSL identifier, must not start with `fa_` (the engine's
prefix), must not be a GLSL keyword or one of `main`, `surface`, `vertex`, `Surface`, `SurfaceInput`, `VertexData`,
`LightSample` (and, in a `"custom"` material, `light` and `ambient`), and a texture `x` also takes `x_smp`.

**`alphaCutoff`.** `"alphaMode": "clip"` adds the float param `alphaCutoff` (default 0.5, range 0..1) by itself: the
engine runs `surface()` and discards the fragment when `s.alpha < alphaCutoff`. Declare `alphaCutoff` yourself (as a
`float`) only to change its default, range or doc.

## The snippet

A plain GLSL 450 file (Vulkan style, what sokol-shdc reads), with no `@` tags and no `main`. It defines:

- `void surface(in SurfaceInput i, inout Surface s)` (**required**), run per fragment.
- `void vertex(inout VertexData v)` (optional), run per vertex.

Both may be preceded by your own helper functions (they compile in both stages). `surface()` arrives with `s` already
filled with what a plain `MeshRenderer` would draw (texture times color times vertex color, normal map, metallic/roughness/occlusion maps,
emissive), so change only what you need: a pulse is two lines and keeps working with the entity's `color`, `texture`
and glTF materials.

```glsl
struct SurfaceInput {        // read-only, per fragment
    vec3 world_pos;
    vec3 world_normal;       // interpolated geometric normal, normalized, flipped on back faces
    vec4 world_tangent;      // xyz tangent, w handedness
    vec2 uv;                 // after MeshRenderer.uvScale
    vec4 vertex_color;       // the interpolated vertex color (glTF COLOR_0 or the `colors` of a procedural mesh); white without.
                             // Already multiplied into the s.albedo and s.alpha that surface() starts from
    vec3 view_dir;           // surface -> camera, normalized
    bool front_facing;
};
struct Surface {             // what the lighting reads
    vec3 albedo;
    float alpha;
    vec3 normal;             // world space; the engine normalizes it after surface()
    float metallic;
    float roughness;         // the engine clamps it to 0.05..1
    float occlusion;
    vec3 emission;
    // + clearcoat, sheen_color, anisotropy...: SHADERS_LIGHTING.md
};
struct VertexData {          // vertex(): world space, after instancing and skinning
    vec3 world_pos;
    vec3 world_normal;
    vec4 world_tangent;
    vec2 uv;
    vec4 color;              // the vertex color (white without); what you write here is what `surface()` reads as i.vertex_color
    vec3 object_pos;         // the model-space position; read it, do not write it
};
```

**Engine values.** Everything the engine owns starts with `fa_`; you may read these and nothing else of that prefix:

| Name | Where | Meaning |
|---|---|---|
| `fa_time` | `surface()` and `vertex()` | `vec4`; `fa_time.x` is the seconds of simulated time since the scene started, the engine clock that also steps `SpriteAnimator` and particles. It is deterministic: headless runs and screenshots repeat. A `float` loses sub-millisecond precision after hours of play, so prefer periodic functions (`sin(fa_time.x * 6.2831853 * cyclesPerSecond)`). |
| `fa_weather` | `surface()` and `vertex()` (also the sprite, sky and post snippets) | `vec4` with the `Weather` of the scene as the CPU reads it (`weather_output`; all 0 with no `Weather`): `x` = wetness 0..1 (how wet the surfaces are), `y` = snow cover 0..1, `z` = lightning flash 0..1 (the envelope of the flash now: 1 at a strike, 0 a quarter of a second later, 0 between flashes), `w` = puddles 0..1 (how many stand; the engine's own lit shader draws them on flat ground, see [Outdoors](outdoors/OUTDOORS_WEATHER.md#the-weather-look)). In a mesh material's `surface()` (the fragment stage) `x`, `y` and `w` are already multiplied by the mesh's `weatherResponse`; `vertex()` and the other programs see them as they are. The engine's own lit shader applies the wet and snowy look to every lit mesh by itself ([Outdoors](outdoors/OUTDOORS_WEATHER.md#the-weather-look)): read `fa_weather` for what it does not do, such as a custom wet shine or a `full` shader (which draws its own look). A roof spares the surface only inside the engine's own look (the cover map, [Outdoors](outdoors/OUTDOORS_WEATHER.md#the-weather-look)): the `fa_weather` values a `surface()` snippet or a full shader reads are the scene's, not reduced under a roof, so a custom look that must stay dry indoors sets `weatherResponse` to 0 or checks for itself. |
| `fa_weather2` | `surface()` and `vertex()` (also the sprite, sky and post snippets) | `vec4` with what falls and blows, as the CPU reads it (`weather_output`; all 0 with no `Weather`): `x` = rain rate 0..1 (`precipitation` while `precipitationKind` is `rain`, else 0), `y` = snow rate 0..1 (`precipitation` while it is `snow`, else 0; dust counts in neither), `z` and `w` = the steady wind's x and z in m/s (`SceneSettings.wind` without the gusts). The values are the same in every stage and are not scaled by `weatherResponse`; the engine's lit shader makes the ripples of the puddles from `x` (and only where `fa_weather.w`, which is scaled, shows a puddle). |
| `fa_camera_pos` | `surface()` only | `vec4`; `.xyz` is the camera position in world space. |
| `fa_instance_index` | `vertex()` | `int`: the instance of a mesh drawn from compute buffers ([how](shaders/SHADERS_COMPUTE.md#drawing-from-a-compute-buffer)). Use it, not `gl_InstanceIndex`, which counts two instances per object in a headset's one pass (`factoria validate` warns). |
| `fa_tangent_normal(i, n)` | `surface()` | A tangent-space normal `n` (-1..1, e.g. a normal-map texel times 2 minus 1) turned into a world-space normal. Assign it to `s.normal`. |
| `fa_mip_bias` | `surface()` only | `float`: the frame's texture level-of-detail bias, 0 or negative (below 0 only while the temporal upscaler or the temporal antialiasing accumulates frames, docs/UPSCALING.md "Texture mip bias"). Read a texture with it, `texture(sampler2D(t, t_smp), i.uv, fa_mip_bias)`, to keep the detail of the output size; without it the texture is read as the render size picks. |
| `fa_param_color(c)` | `surface()` and lighting | A `color` param's `.rgb` in the space the scene shades in: converted to linear light in a linear scene, unchanged in a gamma one. |

Params are globals named like the JSON keys (`strength`, `tint.rgb`). Textures are sampled with the **separate** texture
and sampler form: `texture(sampler2D(waves, waves_smp), uv)`; `texture(waves, uv)` is an error with that hint.

**Rules to know before you write:**

- Do not declare a name that starts with `fa_`, define `main`, or write `@` tags: the compile error names the rule.
- `vertex()` runs in the vertex stage: it has no `fa_camera_pos` (a helper that reads it can only be called from
  `surface()` and `light()`) and `texture()` there always reads mip 0 (below).
- `discard` works in `surface()`, but only `"alphaMode": "clip"` also cuts the shadow: use it for holes.
- Gradients (`texture()` derivatives) inside loops or branches are fine in GLSL and refused by HLSL (Windows); use
  `textureLod(sampler2D(t, t_smp), uv, 0.0)` there. `factoria validate` compiles every platform's dialect, so it finds this.
- `vertex()` moves the vertices before lighting and also in the shadow pass, so waves cast the shadow of the waves.
  When the snippet has `vertex()` or the material is `"clip"`, the material also gets its own shadow programs.
- `vertex()` and `surface()` also run in the depth and normal prepass of the effects that read the depth (docs/RENDERING.md, "Depth and
  normals"): a displaced vertex is displaced there, `s.normal` is the normal it stores and, for `"clip"`, the holes are the same.
  Nothing to write for it; the material gets its `prepass` programs when it is compiled.

## Textures in `vertex()`

A texture the material declares can be sampled in `vertex()` as well as in `surface()`: a height map that displaces the
vertices, a flow map that bends grass. Write it the same way, `texture(sampler2D(height, height_smp), v.uv)`; the
engine declares the texture once for each stage and the snippet uses one name for both. Two things differ from the
fragment stage:

- The vertex stage has no derivatives, so `texture()` there reads **mip level 0** (the engine rewrites it to
  `textureLod(..., 0.0)`). Textures with mips (`linear`, `linearRepeat` samplers) still show their sharpest level; use
  `nearest` or `nearestRepeat` when you want exact texels.
- The same `vertex()` runs in the main pass, the shadow pass and the depth and normal prepass, with the same textures, so
  a displaced mesh casts the shadow of its displaced shape and the depth effects see it where it is.

The normal is not recomputed: `v.world_normal` stays the mesh's own. Displace along it and lighting keeps the old
facing, or recompute it from neighbouring samples when the relief is steep. The four-texture limit counts a texture once
even when both stages read it. Example 9 below displaces a plane with a height map.

## Per-instance params and vertex channels

**A value per entity in one draw.** Mark a param `"instanced": true` and entities that differ only in that param still
share one instanced draw call: a thousand grass blades each with their own tint, a crowd with a color each. `instanced`
works in **mesh** and **sprite** materials (a sprite's values are per quad, see "Materials on sprites, shapes, tiles, text
and particles"); `vertexAttributes` is for mesh materials only. A sky or compute material with an `instanced` param, or a
sprite with `vertexAttributes`, is refused (`/params/<name>/instanced`, `/vertexAttributes`) rather than reading 0.

```json
"params": {
  "tint":  { "type": "color", "default": [1, 1, 1, 1], "instanced": true, "doc": "Emission color of this entity." },
  "raise": { "type": "float", "default": 0, "instanced": true, "doc": "Lift of this entity's vertices in meters." }
}
```

The snippet reads `tint` and `raise` by their names in both `vertex()` and `surface()` (also in the shadow and depth
prepass programs, so a vertex lifted by `raise` casts its shadow lifted). An entity sets its value like any param, in
`materialParams` (`{ "tint": [1, 0, 0, 1] }`); without a key it gets the default. Limits:

- At most **3 vec4 (12 floats)** of instanced params per material. A float, a vec2 or a vec3 shares a vec4 with others
  (first fit, alphabetical: a vec3 and a float fit in one vec4); a vec4 or color takes a whole one. More is an error on
  `/params` that lists them; make the least varied ones non-instanced.
- A param that is **not** instanced still splits batches: entities whose non-instanced values differ are drawn in separate
  calls, as before. Instanced params are not in the uniform block, so they do not count for the 16-param limit.
- Textures are not params and are bound per draw: entities with different textures in `materialParams` still split.

**Mesh channels.** `vertex()` can read the mesh's second UV set and second vertex-color set. List them in the material:

```json
"vertexAttributes": ["uv1", "color1"]
```

and `vertex()` sees two read-only globals, `vec2 vertex_uv1` and `vec4 vertex_color1`; copy what you need into the
`VertexData` (`v.uv = vertex_uv1; v.color = vertex_color1;`) so `surface()` receives it as `i.uv` / `i.vertex_color`.
`surface()` cannot read them directly. The channels exist only in **glTF meshes** that have `TEXCOORD_1` / `COLOR_1`
(a `COLOR_1` of 3 or 4 components); procedural meshes and the built-in primitives (`cube`, `plane`...) have neither. A mesh part without a declared
channel is drawn **magenta** (the error material) and the log says, once per material and mesh, which material, mesh,
part and glTF attribute are missing (for a built-in primitive it says so and suggests a glTF that has the channel): add
the channel to the model or remove it from `vertexAttributes`. A material that
declares none gets the attributes it always had.

The renderer's test fixtures `materials/inst.material.json` (per-entity `tint` and `raise`, a per-draw `boost`) and
`materials/chan.material.json` (`vertex()` copying both channels), in `engine/render/tests/data/materials`, are small
complete examples.

## Custom lighting

`"lighting": "custom"` hands the shading of every light to your snippet. The engine still chooses the lights, applies
their attenuation and the shadow (the shadow map of the first directional light), adds `s.emission` and the fog; it
calls your function once per light of its list (a point light beyond its radius too, `l.color` 0) and adds the results:

```glsl
vec3 light(in SurfaceInput i, in Surface s, in LightSample l);        // required: the light that reaches the surface
vec3 ambient(in SurfaceInput i, in Surface s, vec3 ambientColor);     // optional: the ambient term, added once
```

`surface()` runs first, as always, and fills `s` (`s.normal` is the normalized world-space normal it left). Then, per light,
`light()` gets that `s` and a `LightSample`:

```glsl
struct LightSample {
    vec3 direction;     // surface -> light, normalized (for a directional light, the direction its light comes from)
    vec3 color;         // the light's color times intensity times attenuation times shadow: what reaches the surface
    float attenuation;  // 1 for a directional light; for a point or spot light the range falloff (times the spot cone)
    float shadow;       // 1 lit, 0 in shadow (a shadow map of the first directional light only; 1 for every other light)
    float distance;     // surface -> light distance in world units; 0 for a directional light
    int type;           // 0 directional, 1 point, 2 spot
};
```

`l.color` already holds attenuation and shadow, so `s.albedo * l.color * ndl` is a complete Lambert light that is
correctly dark in shadow; `l.attenuation` and `l.shadow` are there for a look that treats them apart (a shadow drawn
as a flat band whatever the light's color). Without `ambient()` the ambient term is the scene's `ambientLight` times
`s.albedo * s.occlusion`; with it, whatever you return (`ambientColor` is `SceneSettings.ambientLight`).

What changes against `"pbr"`: the Cook-Torrance term and the sky reflection are gone, unless `light()` or `ambient()` calls
`fa_sky_light(i, s)` (`s.metallic` and `s.roughness` are still filled, for you to use or ignore), and so is the engine's
specular. To write the whole loop (the lights you pick, the shadow, the sky), define `lighting(i, s)` instead of
`light()`: [Your own light loop](shaders/SHADERS_LIGHTING.md) (`factoria docs read shaders-lighting`). What stays:
`s.emission`, fog, `"clip"`, `"blend"`, instancing, skinning, shadows and the depth and normal prepass. A `light()` that returns `vec3(0.0)`
leaves only the ambient term.

- The material needs `light()` or `lighting()`; without one `shader.compile` stops before the compiler runs, with an error that names the
  material file, shows the signature and says how to go back to `"pbr"`. `light` and `ambient` are entry points only in a
  `"custom"` material (in any other they are ordinary names), and `LightSample` is reserved in all of them.
- `light()` runs once for each light, in the fragment stage, inside a loop. A texture read there needs
  `textureLod(sampler2D(t, t_smp), uv, 0.0)`: a gradient (`texture()`) inside a loop is refused by HLSL (Windows).
  `factoria validate` compiles every platform, so it finds it.
- `gl_FragCoord` is available in `light()` (example 8 uses it). Where its y axis starts (top or bottom of the
  picture) is the graphics API's choice, so a pattern built from it may be mirrored from one platform to another: use
  patterns that look the same mirrored (hatching strokes at 45 degrees in both directions) when that matters.

## Outline

`"outline": "world"` or `"screen"` draws each mesh that uses the material a second time as an inverted hull (front faces
culled, vertices pushed out along their normals), in one flat colour. It costs one more draw call per mesh part, and one
more in the depth prepass when the frame has one (fog, SSAO, depth of field, TAA...), so those effects see the line at the
depth of its model; its motion vector is that of the surface under it. A model mirrored by a negative scale is handled. A
part drawn blended (material colour alpha, transmission) has no line while it is, and in a LOD cross-fade the line of a
`"clip"` material fades with its part.

The keys a `.material.json` adds for it:

```json
{
  "outline": "screen",
  "params": {
    "outlineColor": { "type": "color", "default": [0.1, 0.05, 0.05, 1], "doc": "Colour of the line." }
  },
  "textures": { "outlineMask": { "doc": "Grey: how wide the line is, per texel (green channel).", "data": true } }
}
```

- `outlineWidth` is in metres with `"world"` (default `0.005`) and a fraction of the picture's height with `"screen"`
  (default `0.003`, about 3 pixels at 1080p), so a screen outline keeps its thickness at any distance.
- `outlineColor` (default black) is not lit; fog applies to it.
- Both are ordinary params: `MeshRenderer.materialParams` changes them per entity, and declaring one in `params` sets
  its own default and range.
- A texture declared as `outlineMask` multiplies the width by its green channel (a grey mask works): black removes the
  line there.
- The hull follows skinning, morph targets, wind and `vertex()`.
- A hull splits where the mesh has hard edges (vertices split with different normals): use it on smooth meshes.
- Only mesh materials with `alphaMode` `"opaque"` or `"clip"` have one. A `"full"` material adds its own pass with
  `"cull": "front"` instead ([Full shaders and passes](#full-shaders-and-passes)).

## Toon

The engine ships a toon material: a snippet with two tones per light, a rim, a matcap and the outline above. Write it
into the project with `material.toon`, then give it to a `MeshRenderer` like any material:

```json
{ "path": "materials/hero.material.json", "outline": "screen",
  "params": { "shadingToony": 0.95, "shadeColor": [0.7, 0.55, 0.65, 1] },
  "textures": { "shadeTex": "assets/hero_shade.png" } }
```

It writes `materials/hero.material.json` and, unless it is there, `shaders/stock_toon.surface.glsl`, which every toon
material of the project shares and which is yours to edit. Base colour, normal map and emission come from the model and
the `MeshRenderer` as usual; `alphaMode` and `doubleSided` work as in any material. Lights, their shadows, fog,
skinning and morph targets apply; the metallic and roughness of the surface are not used.

| Param | Default | What it does |
|---|---|---|
| `shadeColor` | `[0.72, 0.66, 0.76, 1]` | Colour of the side a light does not reach. A shadow gives the same tone. |
| `shadeFromBase` | `1` | `1`: `shadeColor` tints the surface's colour. `0`: it is the shaded colour itself. |
| `shadingShift` | `0` | Moves the edge between the tones; above 0 more is lit. |
| `shadingToony` | `0.9` | `1` a hard edge, `0` a soft gradient. |
| `ambientFlat` | `0.9` | `1`: the same ambient light all around the model; `0`: it follows the normal. |
| `rimColor`, `rimPower`, `rimLift` | black, `5`, `0` | Light on the silhouette: its colour, how thin it is, how far it reaches in. |
| `matcapColor` | black | Multiplies `matcapTex`, a picture of a lit sphere added by the view-space normal. |
| `rimLighting` | `1` | How much the rim and the matcap follow the light on the surface. |

Textures: `shadeTex` (the shaded side's colour), `matcapTex`, `rimTex` (multiplies rim and matcap) and `outlineMask`.
Each directional light has its own shaded side, so two of them add two tones; a point or spot light only adds light
where it reaches.

## Putting a material on an entity

```json
{
  "id": "gem",
  "components": {
    "Transform": { "position": [0, 1, 0] },
    "MeshRenderer": {
      "mesh": "sphere",
      "material": "materials/pulse.material.json",
      "materialParams": { "glow": [1, 0.4, 0.1, 1], "strength": 2.0 }
    }
  }
}
```

`materialParams` overrides the material's defaults for this entity only: a number for a `float`, an array for vectors
and colors, a project-relative image path for a texture. A name the material does not declare, or a value of the wrong
type, logs a warning that lists the right names and the default stays. Edit it like any field: `scene.set_component`
(saved with the scene, undoable in the editor) or, from a script, `entity.get("MeshRenderer").materialParams =
{ strength: 3 }` (a JSON field: assign a whole object, changing a key of the copy you read does nothing).

`color`, `texture`, `normalMap`, `metallic`, `roughness`, `emissive` and `uvScale` still feed the standard surface the
snippet starts from. `unlit: true` forces the unlit lighting. The material's `alphaMode` wins over `color.a < 1`.

**Cost.** Entities with the same mesh and the same material and no overrides are drawn with one instanced draw call. Every
**distinct** value of a param that is not `"instanced"` is a batch of its own, so 100 gems that each get a different
`strength` are 100 draw calls; vary the Transform instead, give a few groups the same value, or mark the param
`"instanced": true` ("Per-instance params and vertex channels" above), which keeps them one draw call. `play.report` (`factoria run --json`) shows
`materials` (custom materials drawn) and `materialFallbacks` (materials that failed and are drawn magenta; the error log,
`game.logs`, says why). A test checks the same with `game.screenshot(path)` (tests draw nothing until asked) and then
`game.state().renderStats`; `material.info` says in `compile.toolFound` whether this computer can compile materials.

A glTF model with several materials can take one file per part: `MeshRenderer.materials` maps the model's material names
to `.material.json` files, and the parts it does not name keep `material`.

```json
"MeshRenderer": { "mesh": "assets/hero.glb", "materials": { "Hair": "materials/hero_hair.material.json" } }
```

`materialParams` applies to all of them, each file is a draw of its own, and an entity that uses `materials` is not
lightmapped. The keys of `materials` and `materialColors` are the names as they read: a name the model's JSON writes with
escapes (`\u9854`, `a\/b`) is matched by its characters, and a key with the escape itself matches nothing.

## Color space

With `SceneSettings.colorSpace` `"linear"` ([RENDERING.md](RENDERING.md), "Color space") the shader works in linear light:
the colour `surface()` starts from (`albedo`: the tint and the texture) arrives already converted, and what `surface()`
returns (`albedo`, `emission`) is taken as linear light, so a number you type in the snippet is not an sRGB value. A colour
**param** is passed as you wrote it in the material file or in `materialParams` (sRGB, like every colour you pick): in a
mesh snippet `fa_param_color(c.rgb)` gives it in the space the scene shades in (fragment stage). A texture you sample yourself gives what the GPU
holds: linear light when it was first loaded in a linear scene, the file's own numbers otherwise. In a gamma scene nothing
changes. A texture declared `"data": true` ("The material file") is never converted.

## Physical values

`material.presets {kind?, query?}` lists real surfaces (metals, wood, stone, brick, concrete, soil, sand, snow, ice,
water, glass, plastics, rubber, fabrics, skin, paper, paint, asphalt, foliage...) with their base color (the middle of a
range, in sRGB and in linear light), roughness range, metalness and, for non-metals, ior; and lights (candle, fire,
bulbs, tubes, street lamp, the sun at several heights, sky, shade, moon, screens) with a color temperature, the color a
black body of that temperature has, and an intensity. The numbers are typical ones, to start from.

A `Light` has no unit: its `intensity` is relative. The presets use `noon_sun` = 1, the default `Light.intensity`, and
the range between them is compressed (a candle is 0.25, the full moon 0.08), so that a scene reads without changing its
exposure. They are not lux or lumen.

`material.check` takes one of `{material}` (`.material.json`, `.model.json`, `.glb`, `.gltf`), `{entity}` (of the open
scene) or `{scene}` and warns, per value, what no real surface has, with the value, the plausible range, why and the
nearest preset. The three brightness warnings give the `luminanceLinear` they measured and a `range` of
`minLuminanceLinear` and `maxLuminanceLinear`. A `{scene}` check gives one warning per distinct finding, with the number of
`entities` and the first `entityIds`.

| Code | When |
|---|---|
| `too_dark`, `too_bright` | a non-metal's base color under 1.5% or over 92% of linear luminance (exactly white, the untouched default, is left alone) |
| `metal_too_dark` | a metal reflecting under 15% |
| `partial_metalness` | `metallic` between 0.05 and 0.95 over a whole surface, with no metal map |
| `value_out_of_range` | `metallic` or `roughness` outside 0..1 |
| `ior_out_of_range`, `ior_on_metal` | an `ior` under 1.3 or over 2.5; any `ior` but the default 1.5 on a metal |
| `coloured_reflectance` | a tinted `specularColor` on a non-metal |

They are warnings only, and nothing acts on them. A stylised game keeps the values it chose and passes the codes it does
not want to see: `{"scene": "scenes/main.scene.json", "ignore": ["too_bright", "too_dark"]}`. Brightness is not judged
where a texture multiplies the color, on unlit, custom-lit or see-through surfaces (a blend material, a
`MeshRenderer.color` alpha under 1 where there is no material, `transmission`), and an emissive one is never `too_dark`.
For a model file the file's own materials are checked, not the `MeshRenderer.color` that tints them; a color that
`MeshRenderer.materialColors` puts in place of one is judged instead of the file's. A glTF color factor is linear light,
as the format defines it, and is judged as such. In a `.material.json` the params named `color`, `baseColor`, `albedo`,
`metallic`, `roughness` and `ior` are read; what an entity's material has no param for is checked on its `MeshRenderer`,
although `surface()` may override it. Lights are not checked.

In the editor, **Physical value...** under a `MeshRenderer` or a `Light` in the Inspector writes a preset's values
([EDITOR.md](EDITOR.md)).

## The retro 3D look

A mesh material is drawn with the retro look of its `MeshRenderer` and scene (vertex snapping, affine texture mapping, nearest filtering, colour depth
and dither, linear fog; [Rendering: the retro 3D look](rendering/RENDERING_RETRO3D.md)) like the engine's own shader: the snap is applied to the
position `vertex()` leaves, `fa_smp` is the nearest sampler where `filter` is `nearest`, and the colour depth quantises what `lighting()` and the fog
leave. A full shader writes its own stages and is not affected.

## Node graphs

A material can be built from nodes instead of GLSL. Add a `"graph"` to the `.material.json` and `material.graph.generate`
writes the snippet named by `shader` from it, so a graph and the code stay one document: the generated GLSL is plain, readable
text (one line per node, with a comment naming the node id) that compiles through the same path as a hand-written snippet
(`shader.compile`, `factoria validate`, hot reload, export). A graph needs no editor: an AI or a person writes the JSON, and
the editor's Graph panel (Panels > Graph, [EDITOR.md](EDITOR.md)) edits the same JSON with the same commands.

```json
"graph": {
  "nodes": [
    { "id": "noise",  "type": "noise.fbm", "pos": [0, 0],     "inputs": { "scale": 6.0 } },
    { "id": "amount", "type": "param",     "pos": [0, 120],   "param": "dissolve" },
    { "id": "burn",   "type": "dissolve",  "pos": [220, 60],  "inputs": { "edgeWidth": 0.06, "edgeColor": [1.0, 0.4, 0.1] } },
    { "id": "out",    "type": "output",    "pos": [440, 60],  "inputs": { "albedo": [0.6, 0.6, 0.65], "roughness": 0.7 } }
  ],
  "links": [
    { "from": "noise.value", "to": "burn.noise" },
    { "from": "amount.value", "to": "burn.threshold" },
    { "from": "burn.alpha", "to": "out.alpha" },
    { "from": "burn.emission", "to": "out.emission" }
  ]
}
```

(in a material with `"alphaMode": "clip"` and a float param `dissolve`; `material.graph.nodes` has a full example.)

- **Nodes.** `id` (unique; a letter, then letters, digits and single `_`), `type`, `pos` (`[x, y]`, where the editor draws
  it; the snippet does not depend on it), `inputs` (constants for inputs without a link: a number, or an array of 2 to 4
  numbers) and, for the nodes that need one, `param` or `texture` (the name of one of the material's own `params` or
  `textures`: they stay normal params and textures, so `material.info`, `MeshRenderer.materialParams` and the inspector
  work as for any material). An input with neither a link nor a constant reads its default (`material.graph.nodes` lists
  it; `$uv` means the mesh's uv). One node of type `output` sets the fields of the surface: `albedo`, `alpha`, `emission`,
  `metallic`, `roughness`, `occlusion`, `normal` or `tangentNormal` (a normal map; not both) and `vertexOffset` (world-space
  offset written into `vertex()`). A field that is neither linked nor set keeps what the MeshRenderer gave.
- **Links.** `"from": "nodeId.output"`, `"to": "nodeId.input"`; an input takes one link. Types are `float`, `vec2`, `vec3`,
  `vec4`: a float widens to any size by itself, anything else needs `math.split` and `math.combine`. Math nodes take a float or
  a vector (the size their linked inputs agree on).
- **`editor` and `version`.** The graph takes an optional `"version"` (the format; 1 today, anything else is refused) and the
  graph and each node an optional `"editor"` object, where the Graph panel keeps what only it needs (the view's zoom and
  pan, comments), which only has to be an object. The generator never reads `editor` (the snippet and hash do not change) and
  the commands keep it as written.
- **Library** (`material.graph.nodes` has every input, output and doc): constants (`const.float`, `const.vec2`, `const.vec3`,
  `const.vec4`, `const.color`), `param`, `uv`, `time`, `vertex.color`, `position.world`, `position.view`, `normal.world`,
  `view.dir`, `texture`, `texture.normal`, `triplanar`, `parallax` (occlusion mapping), math (`add`, `sub`, `mul`, `div`, `min`,
  `max`, `pow`, `lerp`, `clamp`, `saturate`, `smoothstep`, `step`, `abs`, `fract`, `sin`, `oneminus`, `dot`, `length`,
  `normalize`, `split`, `combine`), noise (`noise.value`, `noise.gradient`, `noise.voronoi`, `noise.fbm`), effects (`dissolve`,
  `flow`, `fresnel`) and `output`; `sprite.*` and `post.*` nodes belong to their kind. Noise helpers are plain GLSL functions named `gn_...`, pasted into the snippet only when a
  node uses them.
- **Where a node can go.** Nodes that sample a texture or read the view direction (`texture`, `texture.normal`, `triplanar`,
  `parallax`, `view.dir`, `position.view`, `fresnel`) run in the fragment function only: they may not feed `vertexOffset`
  (no textures in the vertex stage). Each node lists the kinds it works in (`mesh`, `sprite`, `post`); another kind's node is refused and the error says what to use ([post graphs](shaders/SHADERS_POST.md)).
- **Data textures.** `texture.normal` and `parallax` read numbers: `material.graph.generate` adds `"data": true` to their
  texture when it has no `data` key (`markedData` in the result; a graph made before needs one more `generate`). A
  `texture` or `triplanar` node on the same texture then reads the stored values too, with a warning: if it reads a colour,
  declare a second texture with the same file. For roughness, metalness or a mask that a `texture` node reads, write
  `"data": true` yourself (`material.texture.create` takes `data`).
- **Commands.** `material.graph.nodes` (the library), `material.graph.validate {material}` (every problem with its JSON
  pointer, what is wrong and the fix: unknown node type with a "did you mean", a link to a node or port that does not exist,
  a type mismatch, a cycle, a missing output, a node used in the vertex path that needs the fragment stage), and
  `material.graph.generate {material, force?, dryRun?}`, which writes the snippet and `graphHash`. Run `shader.compile`
  afterwards. Both also take `graph` in place of the file's, to check a graph not saved yet or to store and generate it in one
  call (the Graph panel's problems list and Save). A param or texture name that starts with `gn_`
  is refused: the generator keeps that prefix for its GLSL helper functions. The editor paints a compiler error on the node
  that wrote the line (the generator keeps each line's node id).
  `material.param.set_default {material, param, value}` writes one param's `default`
  (checked like the file; nothing else changes, no snippet is generated).

**The hand-edit rule.** `graphHash` is the SHA-256 of the snippet the generator wrote (line endings ignored). When you
generate again, the command first compares the snippet on disk with it: if they differ, someone edited the generated code
by hand (or the file was never generated), and the command refuses and changes nothing, because the edit would be lost. Then
either pass `force: true` to overwrite the snippet with the graph's code, or delete `graph` and `graphHash` from the
material to keep the hand-written code as a normal snippet. A snippet that is still what the previous graph made is simply
updated. The generator also rewrites the material file (2-space JSON) to store the hash; the graph itself is kept as written.

**A graph painted into a model.** `texturing.fills` of a model document evaluates the graph of a `mesh` material on the
processor, texel by texel, into the model's texture (docs/modeling/MODELING_EDITING.md, "Texturing"). It reads the graph, not
the snippet, so a snippet edited by hand changes nothing there; nodes that need the camera, the clock, a sprite or a post
pass stop the bake with an error that names them.

## `surface()` at a ray hit

With ray traced reflections or per-pixel GI ([RAY_TRACING.md](RAY_TRACING.md)) and `surfaces: "full"`, the same `surface()` (hand-written
or from a graph) runs where the rays hit, so the material looks in a mirror like on screen. It runs in a compute shader there, one per
material, built by itself from your snippet; `render.rayTracing.maxCustomMaterials` (default 8, the nearest to the camera first) says how
many of them a scene may run. A material that entities use with other textures (overrides) takes one for each set of textures. In a game
or editor window they compile in the background, and hits show the constants until then. Only `mesh` materials: a `full` shader and a
material with buffers keep their constants.

| what | at a hit |
|---|---|
| `i.world_pos`, `uv`, normals, tangent, `vertex_color`, `view_dir` (towards where the ray came from), `front_facing` | of the point hit, from the mesh as it is: **what `vertex()` moves or writes is not there** |
| `fa_time`, `fa_camera_pos`, params, instance params, textures | as on screen |
| `fa_weather`, `fa_weather2` | the scene's values, **not** multiplied by `weatherResponse` |
| `texture(s, uv)` and with a bias | the mip level comes from the width of the ray's cone; `textureLod`, `textureGrad` and `texelFetch` as written |
| `dFdx`, `dFdy`, `fwidth` | **the size of the cone's footprint in UV units, whatever their argument** (right for anti-aliasing something drawn over `uv`) |
| `discard`, `alphaMode: "clip"` | the hit is transparent and the ray goes on. The lines after `discard` still run |
| `lighting: "custom"` | `light()` and `ambient()` do not run: the hit is lit by the engine's standard lighting. Decals and the weather's wet and snowy look are not applied |
| screen things: `gl_FragCoord`, scene colour and depth, other fragment built-ins | **not there**: the material gets one warning with its file and line and keeps its constants in hits |

The path tracer, the refraction through glass, the GI probes and Direct3D 12 show custom materials with their constants. A ray's alpha test
of a cutout reads the material's first texture, as before; shadows and ambient occlusion do not run `surface()`. `game.render_stats`
counts `rtCustomMaterials`, `rtCustomMaterialsDropped` (over the limit) and `rtCustomMaterialsFailed` (cannot run there).

## Errors you will see

Every error says where, what is wrong and how to fix it.

- **The material file:** a JSON pointer, e.g. `/params/strength/default: expected a number, got "2"`. Unknown keys and
  enum values get "did you mean". More than 4 textures, more than 16 params, a `fa_` name, a missing `doc`, a missing
  snippet file: each error states the rule and the fix.
- **The snippet:** `shaders/pulse.surface.glsl:7:12` with the line quoted, mapped from the compiler's message to your
  file, once per mistake. Frequent mistakes have a hint: `s.colour` says `did you mean albedo?` and lists the fields; a
  param written with a typo says `did you mean strength?` and lists the material's names; `texture(waves, uv)` shows the
  `sampler2D(waves, waves_smp)` form; a missing `surface()` shows the signature, and so does a missing `light()` in a
  `"custom"` material (the error names the material file); a field written without its struct says `write s.albedo`
  (`l.colour` in `light()` says `did you mean color?` and lists the fields of `LightSample`).
- **At run time** a material that does not compile is drawn with the **error material**: unlit magenta, so a screenshot
  shows at once which mesh is wrong, and the log says why. After a hot reload with a broken edit the previous version
  stays in use and the error is logged once.

## Compiler, hot reload, validate and export

- **sokol-shdc** is the compiler (a pinned build). The factoria downloads carry it next to `factoria`, so there is
  nothing to install. It is looked up in `$SOKOL_SHDC`, next to the `factoria` executable, then in `~/.factoria/tools`,
  where `factoria setup shaders` installs it (about 11 MB) for a factoria built from source or when the copy next to
  `factoria` is gone; `factoria setup` says which one is used. On Windows, Windows Defender may quarantine
  `sokol-shdc.exe` as a false positive (`Trojan:Win32/Bearfoos.B!ml`): restore it from Windows Security > Protection
  history, run `factoria setup shaders`, or point `SOKOL_SHDC` at a copy you trust ([EXPORTING.md](exporting/EXPORTING_SETUP.md#setting-up-this-computer)).
  Without it, `factoria validate` checks the files (a missing or unreadable snippet is an error), warns of a graph changed
  since its snippet and that snippets were not compiled.
- **Running** (`factoria run`, MCP sessions) compiles the material for this computer's graphics API the first time it is
  drawn and caches the result in `.factoria/shader-cache`, so an unchanged material starts no process.
- **Hot reload:** saving the material, its snippet or a texture gives the new look in a moment, in `factoria run`, MCP
  sessions and the editor (while editing and while playing, [EDITOR.md](EDITOR.md)).
- **`factoria validate`** compiles every material for every platform (Windows, Linux, macOS, iOS, Android, web): some
  mistakes exist in one platform's dialect only.
- **`factoria export`** compiles the platform's dialects and ships them next to the material as
  `materials/<name>.material.json.<dialect>.shader`; the `.glsl` snippet is not shipped and the game contains no compiler.
  A material that does not compile stops the export with the same errors. See [EXPORTING.md](EXPORTING.md).
  For [ray hits](#surface-at-a-ray-hit) each `mesh` material also ships as `<name>.material.json.<dialect>.rt.shader`
  (Metal and Vulkan) when `render.rayTracing.enabled` is true, or when something that ships can turn ray tracing on: a
  `.js` or `.json` file that names `ray_tracing` (a settings menu, a scene, a UI screen) or a native plugin.
  `"export": {"rayTracingShaders": "on"}` in factoria.json ships them regardless, `"off"` never (a game that traces rays
  then shows those materials' constants at hits). The export's report gives their number and size (`rayShaders`).

## Worked examples

Nine mesh materials, each a material file plus a snippet, and the test suite compiles them all: a pulsing emission
(`fa_time`), a dissolve with `"clip"`, scrolling water, wind on grass (`vertex()`), a rim light, a two-band toon
(`"custom"` lighting), cel bands from a ramp texture, screen-space hatching and a height-map displacement. They are on the
page [Worked examples](shaders/SHADERS_EXAMPLES.md) (`factoria docs read shaders-examples`).

## Materials on sprites, shapes, tiles, text and particles

`"kind": "sprite"` makes a material for the 2D quad pipeline: everything the engine draws as textured or shaded quads
(`Sprite`, `Shape2D`, `Tilemap`, `Text` glyphs, particles and trails, UI images). The file, the params, the textures, the
compiler, the cache, `factoria validate` and `factoria export` are the ones described above; the snippet and what it can
read, the `Sprite` fields, batching, the other 2D components, a texture of your own and example 10 (a dissolve and a hit
flash on a sprite) are on the page [Materials on sprites, shapes, tiles, text and particles](shaders/SHADERS_SPRITES.md)
(`factoria docs read shaders-sprites`).

## Sky materials

`"kind": "sky"` makes a material that draws the background of a 3D scene instead of the engine's two-colour gradient.
You name it in the scene's settings, not on an entity: `SceneSettings.skyMaterial` is the path of a `*.material.json`
and `SceneSettings.skyMaterialParams` holds its param overrides (the same `{ "name": value }` object as
`MeshRenderer.materialParams`). The file, the params, the textures, the compiler, the cache, `factoria validate` and
`factoria export` are the ones on that page.

```
scene.set_component {"component": "SceneSettings", "fields": {"skyMaterial": "materials/sky-dusk.material.json"}}
scene.set_component {"component": "SceneSettings", "fields": {"skyMaterialParams": {"sunGlow": 0.6}}, "merge": true}
```

`SceneSettings` has no entity, so the command takes no `id`. In the editor, the Scene settings of the level (Panels > Scene settings) do the same: it lists
the settings, a sky material's params appear typed by `material.info` with a Reset each, and every change is one undo
step.

**The snippet** defines one entry point, `void sky(in SkyInput i, inout SkySurface s)` (**required**), run for every
pixel of the sky. There is no `vertex()`: the sky is one full-screen triangle.

```glsl
struct SkyInput {               // read-only, per sky fragment
    vec3 dir;                   // view direction in world space, normalized (y = up)
    vec3 sun_dir;               // direction towards the sun, normalized: the directional light of slot 0, (0, 1, 0) with none
    float time;                 // seconds of game time since the scene started (the same as fa_time.x)
};
struct SkySurface { vec3 color; };   // linear RGB radiance in the scene's colour space
```

`sky()` arrives with `s.color` holding the engine's gradient (`SceneSettings.skyColor` at the top, `horizonColor` at the
horizon), so an empty `sky()` draws exactly the built-in sky and a snippet changes only what it needs. The result is
drawn opaque. `fa_scene_rgb(c)` takes an sRGB colour of yours (a param of type `color`, or a constant) to the scene's
colour space, `fa_time` is the game clock and `fa_weather` the weather (`x` wetness, `y` snow cover, `z` lightning flash, `w` puddles; [the meaning](#the-snippet)), `fa_weather2` the rain, the snow and the wind (`x` rain rate, `y` snow rate, `zw` wind x and z). Both are 0 while the sky is baked into the environment the meshes read (the bake is the sky as it is without weather; the meshes' own shader adds the flash to it), so a snippet that draws a rain streak or a flash from them shows it in the sky behind the scene and not in the light and the reflections the meshes get from it. The names of the engine's own sky program (`pos`, `ray_dir`, `frag_color`,
`sky_color`, `horizon_color`, `fa_sun`, `fa_cspace`...) are the engine's: a param or texture that takes one is refused with
a rename suggestion (error at `/params/<name>` or `/textures/<name>`), and your snippet's own globals must avoid them too.

**What the material changes.** The background behind the scene, and the ambient and reflection light of the meshes: the
sky is baked into small cube images the meshes read (when, what it costs, the web fallback:
[the sky lights the meshes](shaders/SHADERS_LIGHTING.md#the-sky-material-lights-the-meshes)). A scene with no sky material
draws exactly what it drew before.

**Textures** work as for a mesh material (`texture(sampler2D(map, map_smp), uv)`, at most 4); the sky program binds no
texture of its own, so a sky material's textures are views and samplers 0 and up (you never write the numbers).
`alphaMode` (`"clip"`, `"blend"`) and `"lighting": "custom"` are errors on a sky (a sky is opaque and not lit);
`"pbr"`, `"unlit"` and `doubleSided` are ignored. A sky has no instances and no vertices of its own, so `instanced` params
and `vertexAttributes` do not apply (refused).

**What the renderer does.** A material that is not of kind `"sky"`, does not exist or did not build draws the built-in
sky: the reason is logged once, the build error with the file when it did not build, and the editor shows it under the
`skyMaterial` field. A sky material is drawn where the gradient is: by a perspective camera that clears the target (not by an orthographic
camera). The compiled twin carries
`programs.sky` and `"kind": "sky"`; its `template` is the hash of the sky template, so a change of it recompiles sky
materials only.

### 11. A dusk sky with a sun

A gradient from a warm horizon to a deep zenith, and a glow around the sun that follows the scene's directional light
(`i.sun_dir`), so turning that light turns the sunset. `sunGlow` 0 leaves just the gradient.

File `materials/sky-dusk.material.json`:

```json
{
  "format": "factoria.material/1",
  "kind": "sky",
  "doc": "A dusk sky: warm horizon, deep zenith and a glow around the sun (the directional light of slot 0).",
  "shader": "shaders/sky-dusk.sky.glsl",
  "params": {
    "horizon": { "type": "color", "default": [0.95, 0.55, 0.35, 1.0], "doc": "Color at the horizon." },
    "zenith": { "type": "color", "default": [0.08, 0.1, 0.3, 1.0], "doc": "Color straight up." },
    "sunGlow": { "type": "float", "default": 1.0, "min": 0.0, "max": 3.0, "doc": "Strength of the glow around the sun: 0 none." }
  }
}
```

File `shaders/sky-dusk.sky.glsl`:

```glsl
void sky(in SkyInput i, inout SkySurface s) {
    float up = clamp(i.dir.y, 0.0, 1.0);
    vec3 col = mix(fa_scene_rgb(horizon.rgb), fa_scene_rgb(zenith.rgb), pow(up, 0.5));
    float toward = max(dot(i.dir, i.sun_dir), 0.0);
    float glow = pow(toward, 64.0) + 0.25 * pow(toward, 6.0);
    s.color = col + fa_scene_rgb(vec3(1.0, 0.7, 0.4)) * glow * sunGlow;
}
```

Put `"skyMaterial": "materials/sky-dusk.material.json"` in the scene's settings (the command above, or Panels > Scene
settings in the editor) and look with `factoria run --headless --frames 60 --screenshot-at 59` (the camera must be a
perspective one).

## Post-process materials

`"kind": "post"` makes a material that is one full-screen pass of a camera's post-processing stack (a vignette of your
own, an underwater tint, a heat haze, a depth-based fog, an outline from the normals). It is listed in
`PostProcess.customPasses` next to the built-in effects, at a position you name (`"before:tonemap"` by default). Its
snippet defines `void post(in PostInput i, inout PostSurface s)` and reads the picture, optionally the depth and the
normals (of mesh geometry only: a sprite writes neither, it has no depth or normal to give). The snippet contract, the
helpers, the positions, the commands and what happens when a pass cannot be drawn are on the page [Post-process materials](shaders/SHADERS_POST.md).

## Compute materials

`"kind": "compute"` makes a program that runs on the GPU over storage buffers and draws nothing (particle simulations, flocking,
flow fields). You run it with the `compute.*` commands. The snippet contract, the buffers and their std430 layout, the commands
and where it runs (not Android or the web, whose GPU API has no compute; the page gives the CPU path) are on the page
[Compute materials](shaders/SHADERS_COMPUTE.md), which also shows meshes and sprites drawn from them.

## Full shaders and passes

When a snippet cannot say it (a second pass, your own `main`), a mesh material can be a **full
shader**: `"mode": "full"`, a file with a `@vertex` and a `@fragment` section, and `"passes"` (up to four, each with its
own `cull`, depth test and write, and `blend`, drawn in array order). Skinning and instancing keep working. The names the
engine gives you, the shadow and SSAO rules and worked examples (an inked outline, an x-ray, a custom light loop) are on
the page [Full shaders and passes](shaders/SHADERS_FULL.md) (`factoria docs read shaders-full`).
