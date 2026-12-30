Part of [SHADERS.md](../SHADERS.md): materials on sprites, shapes, tiles, text and particles (`"kind": "sprite"`), with a worked example. The material file, the params and the compiler are the ones that page describes.

# Materials on sprites, shapes, tiles, text and particles

`"kind": "sprite"` makes a material for the 2D quad pipeline: everything the engine draws as textured or shaded quads
(`Sprite`, `Shape2D`, `Tilemap`, `Text` glyphs, particles and trails, UI images). The file, the params, the textures, the
compiler, the cache, `factoria validate` and `factoria export` are the ones described on [SHADERS.md](../SHADERS.md); the snippet and what it
starts from differ.

**Which components take a material.** `Sprite`, `Shape2D`, `Tilemap`, `Text`, `ParticleEmitter` and every UI widget
(`UiBox`: Panel, Button, Toggle, Slider, TextField, ScrollList, TouchStick, TouchButton, Captions, Chart, CameraView, Video)
have the fields `material` and `materialParams`. What each one covers:

| Component | The material draws | One material per | Stays on the built-in shader |
|---|---|---|---|
| `Sprite` | the sprite's quad (a sprite mesh or a skin included) | sprite | |
| `Shape2D` | the shape (`i.mode` 7 for the rounded rectangle, circle, outline and gradient, 1 and 2 for the others) | shape | |
| `Tilemap` | every tile | Tilemap: all its tiles draw as one batch; a second layer with another material is another Tilemap | |
| `Text` | the glyph quads (`i.mode` 4); the glyph atlas is the main texture, so `fa_sample_main(uv)` returns glyph coverage | Text | the pictures of a rich text (`[icon:name]`) |
| `ParticleEmitter` | every particle and its trail (a sub-emitter group uses its own emitter's material) | emitter: all its particles batch together | |
| UI widgets | the **background** only: `texture` as a 9-slice, or the solid `color` rectangle | widget | the label of a Button, Toggle or TextField, the Button icon, the Slider knob and fill, the Toggle mark, the caret and focus ring, the bars and lines of a Chart, the picture of a Video or CameraView, the Captions text, a TouchStick or TouchButton disc and knob (its background only when it has a `texture`), the tooltip |

UI text is drawn through the same glyph quads as `Text`, but only the `Text` component has `material` for them.

An emitter of a `*.vfx.json` accepts `material` and `materialParams` like any `ParticleEmitter`.

Check a material on any of these with `shader.compile` and `factoria validate`; `material.info` lists its params.

**What the renderer does with a sprite material.** Sprites with the same material and equal param values share a draw call;
a different value of a param that is not `"instanced"`, another material or a sprite without one starts a new batch (the
draw order is the same as without materials). Params marked `"instanced": true` ("Per-instance params and vertex
channels") travel with each quad instead, so sprites, shapes, tiles, glyphs and particles of one material with a hundred
different instanced values are still one batch. `fa_time` is the engine clock, `fa_weather` the weather as a `vec4` (`x` wetness, `y` snow cover, `z` lightning flash, `w` puddles, all 0..1 and 0 with no `Weather`; see "Engine values" in [Shaders](../SHADERS.md)), `fa_weather2` the rain and the wind (`x` rain rate, `y` snow rate, `zw` wind x and z in m/s) and `fa_target` the size of the render
target (the image the pass draws into, which is the camera's rectangle, not the whole screen, in the coverage pass of
the sprite outline effect), in both programs. The 2D quads of a frame look their material up once per distinct
material and set of `materialParams` values, not once per component, quad or particle (`materialResolves` in the
render stats and in `game.render_stats` counts the lookups). A material whose params name a render target
(`"mask": "target:page"`) is looked up again for the camera that renders into that target, which gets the
missing-texture checker instead of the image it is writing, and its items are not copied between cameras. A material
that did not build, or that is not of kind `"sprite"`, draws the sprite in magenta (its alpha stays) with the
engine's own shader and logs the compile error once; the error log (`game.logs`) says why, `materialFallbacks` in
the render stats names it, and the previous version of a material stays in use when a hot reload of its shader
fails.

**The snippet** is plain GLSL 450 like the mesh one, with these entry points:

- `void fragment(in QuadInput i, inout QuadSurface s)` (**required**), run per fragment.
- `void vertex(inout QuadVertex v)` (optional), run per vertex, before the transform to the screen.

```glsl
struct QuadInput {              // read-only, per fragment
    vec2 uv;                    // texture coordinates (atlas coordinates for a sprite of a sheet); modes 1, 2, 3, 7: the position in the shape's box, [-1,1] covers it
    vec4 color;                 // the tint (vertex colour: linear in a linear scene)
    vec2 world_pos;             // world position (x, y) of the fragment
    vec2 screen_uv;             // position in the render target, 0..1, y running DOWN on every backend
    float time;                 // seconds of game time (the same as fa_time.x)
    float mode;                 // what is drawn: 0 texture, 1 circle, 2 ring, 3 soft particle, 4 glyph, 5/6 lit, 7 SDF shape
    vec4 custom;                // reserved: zero (per-sprite values are the material's instanced params, read by name)
    float life;                 // particles: 0 at birth to 1 at the end of the life; 0 for everything else
};
struct QuadSurface { vec4 color; };                      // straight (not premultiplied) RGBA
struct QuadVertex { vec3 world_pos; vec2 uv; vec4 color; };
```

**What `s.color` holds.** `fragment()` arrives with `s.color` already holding what the engine would draw for the item,
so an empty `fragment()` draws exactly the engine's own pixels, and a snippet changes only what it needs:

| `i.mode` | `s.color` on arrival |
|---|---|
| 0 | the main texture times the tint |
| 1, 2, 3 | the circle, the ring or the soft particle: tint colour, the alpha holding the coverage |
| 4 | a glyph: the tint, the alpha holding the glyph's coverage |
| 5, 6 (and the `+16` modes of lit items) | the picture already shaded by the 2D lights (plus the rim light of a lit sprite) |
| any mode | plus the item's emission (`Sprite.emissive`, `Tilemap.emissive`), added to the colour after the lighting |
| 7 | the rounded rectangle, circle, outline or gradient of a `Shape2D` (its coverage, gradient and dithering included) |

What `fragment()` leaves in `s.color` goes through the engine's last steps: the `flash` of [GAME_FEEL.md](../GAME_FEEL.md),
the conversion of a `multiply` blend and the fog. `fa_sample_main(uv)` samples the item's main texture in the colour space
of the scene (fragment stage only: not in `vertex()`; to look the picture up somewhere else); `fa_scene_rgb(c)` takes an
sRGB colour of yours (a param of type `color`) to the scene's colour space, in both stages. `fa_time` and the names of the engine's own 2D program are the
engine's: a sprite material is refused (error at `/params/<name>` or `/textures/<name>`, with a rename suggestion) when a
param or texture takes one of them. That is every unprefixed name of `quad_common.glsl`, `color_space.glsl` and
`light_shadow.glsl`: the vertex inputs and varyings (`position`, `color`, `uv`, `params`, `xform`...), the textures and
samplers (`tex`, `smp`, `normal_tex`, `light_tex`...), the uniform blocks and their members (`lit`, `ambient`,
`light_pos`...) and the helper functions (`tex_color`, `shape_color`, `scene_rgb`, `light_shadow`...), plus `fragment`,
`QuadInput`, `QuadSurface` and `QuadVertex`. (A mesh material may have a `color` param; the sprite program already has
one.) A snippet's own variables and functions must avoid them too: the compiler's hint then says the name is taken by
the engine's 2D program.

**The scene colour (M74.4).** `fa_scene_color(vec2 uv)` (fragment stage only) returns the picture the camera has drawn so far, straight RGBA in the
scene's colour space, at the screen position `uv` (0..1 over the render target, y running down: the same space as `i.screen_uv`, so
`fa_scene_color(i.screen_uv + vec2(0.01, 0.0))` is the picture a hundredth of the width to the right of the pixel). A `uv` outside the camera's rectangle
reads the nearest edge pixel. `fa_world_to_uv(vec3 world)` turns a world position into that same `uv`, to read the picture somewhere else in the world (the
mirror image of the pixel in water: `fa_world_to_uv(vec3(i.world_pos.x, 2.0 * surfaceY - i.world_pos.y, 0.0))`). Two things to know:

- The picture is what was drawn **before** the item: lower layers and earlier items, never the item itself or what draws after it. Put the material on a
  layer above what it should show.
- Nothing is copied unless a material of the frame calls `fa_scene_color` (the compiled program says so). When one does, the renderer copies the camera's
  rectangle before the first such draw and again only where something that does not read it was drawn in between: **items that read the picture and
  follow each other share one copy and do not see each other**, and at most 8 copies are made per camera and frame (the later items read the last
  copy; the log says so once). `render.stats` has `sceneCopies`. A frame without such a material has no copy, no extra image and no extra pass. Where
  no copy exists (a pass that is not the camera's main pass) `fa_scene_color` returns `vec4(0.0)`.

```glsl
// A frosted pane: the picture behind it, shifted a little by a wave, mixed with the pane's own colour.
void fragment(in QuadInput i, inout QuadSurface s) {
    vec2 wobble = vec2(sin(i.world_pos.y * 0.2 + i.time), 0.0) * 0.004;
    vec3 behind = fa_scene_color(i.screen_uv + wobble).rgb;
    s.color = vec4(mix(behind, s.color.rgb, 0.25), s.color.a);
}
```

`Water2D.material` and `DistortionZone2D.material` are sprite materials of this kind that the renderer draws for those components, with their fields as
params: [Rendering: 2D water](../rendering/RENDERING_2D_WATER.md).

**The lean program.** The renderer draws a batch of plain textured quads (no lights, no multiply, nothing but mode 0)
with a lean program, `quad_plain`; every other batch uses `quad`. Both compile from your snippet, so `fragment()` must
not depend on anything the lean program has not: `i.mode` is 0 in it.

**Slots.** The engine's own bindings come first, so a material's textures start after them: sampler and texture views
0 to 3 (`tex`, `normal_tex`, `light_tex`, `shadow_tex`) and samplers 0 to 2 are the engine's; your textures are views 4
to 7 and samplers 3 to 6 (at most 4 textures, as for a mesh; the vertex stage reads them at views 8 to 11 and samplers 7
to 10), the params block is binding 5 (4 in the vertex stage). Views 12 to 15 are the engine's too (M74): the emissive map of an item,
the atlas of the 2D light cookies, the irradiance of the 2D global illumination and the picture of `fa_scene_color` (`fx_emissive_tex`, `fx_cookie_tex`, `fx_gi_tex`, and view 15, `fa_scene_tex`, declared only by
a program whose snippet calls it; it shares the sampler `light_smp`); a material never uses them, they sit after its eight. The
fragment block `quad_fs_params` also holds the emission (`fx_emit`, `fx_emit_uv`), the rim light (`fx_rim`, `fx_rim_uv`) and the lights'
cookies (`light_cookie`, `light_cookie_xf`), which are names of the engine's program like the rest (a param or a texture cannot take
them). `s.color` on arrival already includes the item's emission (`Sprite.emissive`, in the scene's HDR range) and the rim light of a
lit sprite: they are added before `fragment()` runs, so it can keep, tint or drop them. A
mesh material starts at view 6 and sampler 2: the numbers are not interchangeable, but `kind` decides them and you never
write them. The slots are listed in `engine/render/src/render_internal.h` (`kMaterialSpriteFirstView`).

**What is different from a mesh material.**

- `alphaMode: "clip"` is an error: a sprite is always blended by the engine. Write `if (s.color.a < 0.5) discard;` where
  you want a cut-out. `lighting` `"pbr"` and `"unlit"` and `doubleSided` mean nothing here and are ignored; `"custom"` is an
  error (there is no `light()` hook in the 2D pipeline).
- `vertexAttributes` does not apply (a quad has no second UV or colour set): refused.
- A sprite material admits a `graph` (kind `sprite`, "Node graphs" on [SHADERS.md](../SHADERS.md#node-graphs)).
- `vertex()` samples the material's textures as a mesh material's does ("Textures in `vertex()`": mip 0, the same names).
- An `instanced` param is a per-quad value (at most 3 vec4, same rules as a mesh); the snippet reads it by name in
  `fragment()` and `vertex()`. A particle's instanced values are its emitter's `materialParams`, and `i.life` is the
  particle's age over its lifetime (0 in a trail). Each quad carries its own copy (up to 192 bytes at 3 vec4) in a second vertex buffer.
- The compiled twin carries `programs.quad` and `programs.quad_plain` and the key `"kind": "sprite"`; its `template` is
  the hash of the sprite template (a change of the template recompiles sprite materials only).
- Errors name `fragment()` and `QuadInput`: `i.colour` says `did you mean color?` and lists the fields.

## 10. Dissolve and hit flash on a sprite

A noise dissolve that glows along its edge (`amount`: 0 whole, 1 gone) and a flash to white (`flash`: 0 none, 1 white),
both driven from a script as the game wants. The snippet starts from what the sprite would draw, so the picture, the
tint and the lights of the sprite keep working.

File `materials/sprite-dissolve.material.json`:

```json
{
  "format": "factoria.material/1",
  "kind": "sprite",
  "doc": "A sprite that burns away along a noise pattern, with a flash to white for hits.",
  "shader": "shaders/sprite-dissolve.fragment.glsl",
  "params": {
    "amount": { "type": "float", "default": 0.0, "min": 0.0, "max": 1.0, "doc": "How much is gone: 0 whole, 1 nothing left." },
    "edgeColor": { "type": "color", "default": [1.0, 0.5, 0.1, 1.0], "doc": "Color of the glowing edge." },
    "edgeWidth": { "type": "float", "default": 0.08, "min": 0.0, "max": 0.5, "doc": "Width of the glowing edge, in noise units (0..1)." },
    "flash": { "type": "float", "default": 0.0, "min": 0.0, "max": 1.0, "doc": "Hit flash: 0 none, 1 the whole sprite white." },
    "scale": { "type": "float", "default": 8.0, "min": 1.0, "max": 60.0, "doc": "Size of the noise: noise cells per UV unit." }
  }
}
```

File `shaders/sprite-dissolve.fragment.glsl`:

```glsl
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float value_noise(vec2 p) {
    vec2 c = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(c), hash(c + vec2(1.0, 0.0)), f.x),
               mix(hash(c + vec2(0.0, 1.0)), hash(c + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment(in QuadInput i, inout QuadSurface s) {
    float n = value_noise(i.uv * scale);
    if (n < amount) discard;
    float edge = 1.0 - smoothstep(0.0, max(edgeWidth, 0.001), n - amount);
    s.color.rgb = mix(s.color.rgb, fa_scene_rgb(edgeColor.rgb), edge * step(0.001, amount));
    s.color.rgb = mix(s.color.rgb, vec3(1.0), flash);
}
```

A texture works as for a mesh material, sampled with `texture(sampler2D(mask, mask_smp), i.uv)`; name it anything but
a name of the engine's program (`tex`, `smp`, `normal_tex`... are refused).


## 11. A frosted pane and a magnifier (the scene colour)

A sprite that shows the picture behind it: frosted when `frost` is above 0 (the picture is read through a small wobble and mixed with the pane's own
colour), a lens when `zoom` is above 1 (the picture is read closer to the world point `focus`, which a script sets to the sprite's position). Put it on a layer above what it should show.

File `materials/sprite-pane.material.json`:

```json
{
  "format": "factoria.material/1",
  "kind": "sprite",
  "doc": "Shows the picture drawn behind the sprite: a frosted pane, or a magnifier.",
  "shader": "shaders/sprite-pane.fragment.glsl",
  "params": {
    "frost": { "type": "float", "default": 0.3, "min": 0.0, "max": 1.0, "doc": "How much of the pane's own colour is mixed into the picture behind it." },
    "wobble": { "type": "float", "default": 6.0, "min": 0.0, "max": 100.0, "doc": "How far, in pixels, the picture behind is pushed about." },
    "zoom": { "type": "float", "default": 1.0, "min": 1.0, "max": 8.0, "doc": "1 = the picture as it is; above 1 = enlarged around `focus`." },
    "focus": { "type": "vec2", "default": [0.0, 0.0], "doc": "World position the lens enlarges around (its middle: the sprite's own position)." }
  }
}
```

File `shaders/sprite-pane.fragment.glsl`:

```glsl
void fragment(in QuadInput i, inout QuadSurface s) {
    // The lens looks at the screen position of the world point `focus` (fa_world_to_uv turns a world position into a screen uv).
    vec2 centre = fa_world_to_uv(vec3(focus, 0.0));
    vec2 uv = i.screen_uv;
    uv = centre + (uv - centre) / zoom;
    uv += vec2(sin(i.world_pos.y * 0.2 + i.time), cos(i.world_pos.x * 0.2 + i.time)) * wobble * fa_target.xy;
    vec3 behind = fa_scene_color(uv).rgb;
    s.color = vec4(mix(behind, s.color.rgb, frost), s.color.a);
}
```

`fa_target.xy` is one pixel in `screen_uv` units. The pane draws only where the sprite has alpha, so a round `texture` makes a round lens. A camera that moves needs no care: `fa_world_to_uv` follows it.

## Built-in effects (SpriteFx)

Common effects need no material: add the `SpriteFx` component to an entity with a `Sprite` (or a `Tilemap`) and set the ones you
want. Every effect is off at its default (an amount or a width of 0, a shadow colour with alpha 0), the effects stack, and an entity
with none active costs nothing: sprites with different `SpriteFx` values still draw in the same batches and draw calls, because the
values go to a table the shader reads, not into the batch key. Every field is a plain number, colour or vector, so a script, a clip
or a tween can animate it (a clip track on `SpriteFx.dissolveAmount`, for one).

```json
{ "Sprite": { "texture": "hero.png", "size": [32, 32] },
  "SpriteFx": { "outlineWidth": 1, "outlineColor": [0, 0, 0, 1], "shineProgress": 0.4 } }
```

| Effect | Fields | What it does |
|---|---|---|
| Outline | `outlineWidth`, `outlineColor` | A line around the silhouette, `outlineWidth` texture pixels wide (the first ring is always at 1 pixel, so a width of 1.5 or 2 draws a line next to the edge). Outside the picture: the quad grows to hold it. |
| Inner outline | `innerOutlineWidth`, `innerOutlineColor` | A line inside the silhouette along its edge (and along the edge of the frame). |
| Hit flash | `flashAmount`, `flashColor` | Mixes the colour towards `flashColor`, keeping the alpha. It stacks with `feel.flash` (GAME_FEEL.md), which stays as it is. |
| Shine | `shineProgress`, `shineWidth`, `shineAngle`, `shineColor` | A band across the picture at `shineAngle` degrees; `shineProgress` 0..1 sweeps it from one side to the other (off at 0 and at 1). |
| Glow | `glowAmount`, `glowColor`, `glowRadius` | A halo of `glowRadius` pixels around the silhouette, drawn under the picture. |
| Dissolve | `dissolveAmount`, `dissolveEdgeWidth`, `dissolveEdgeColor`, `noiseScale` | The picture is eaten away by a noise; `dissolveAmount` 0 whole, 1 gone, with an edge of `dissolveEdgeColor`. |
| Burn | `burnAmount`, `burnAngle`, `burnEdgeWidth`, `burnEdgeColor`, `burnCharColor`, `noiseScale` | A ragged front travelling along `burnAngle`, an edge colour on it and a char colour behind it. |
| Drop shadow | `shadowColor`, `shadowOffset`, `shadowSoftness` | The silhouette in `shadowColor` moved by `shadowOffset` pixels (y up), under the picture and any outline or glow. |
| Glitch | `glitchAmount`, `glitchShift`, `glitchBandHeight`, `glitchSpeed` | Horizontal bands of `glitchBandHeight` pixels jump sideways by up to `glitchShift` pixels; `glitchAmount` 0..1 is the share of bands torn, and they change `glitchSpeed` times a second. |
| Colour split | `colorSplitAmount`, `colorSplitAngle` | Red and blue are read `colorSplitAmount` pixels apart along `colorSplitAngle` degrees (0 = red to the right, blue to the left); the fringes show outside the silhouette. |
| Wave | `waveAmplitude`, `waveLength`, `waveSpeed` | The picture ripples: `waveAmplitude.x` moves rows sideways, `.y` moves columns up and down (pixels), a wave `waveLength` pixels long travelling `waveSpeed` waves a second. |
| Wobble | `wobbleAmount`, `wobbleSpeed` | Squash and stretch about the middle of the frame, up to `wobbleAmount` (0..0.5) of each side, `wobbleSpeed` times a second; the area is kept. |
| Pixelate | `pixelateSize` | The picture is read one texel per block of `pixelateSize` texture pixels (off below 2). Applied after the other distortions; the fringes of a colour split are read from the pixelated picture but are not pixelated again. The blocks start at the min-uv corner of the frame (the top-left of an unflipped sprite). |
| Hue shift | `hueShift` | Turns the texture's colours by this many degrees about the grey axis (red to green at +120), before the tint and the lights. The average of r, g and b is kept; a channel the turn would take under 0 is set to 0, so a saturated colour at 45 or 60 degrees comes out a little darker. |
| Palette swap | `paletteAmount`, `paletteTolerance`, `paletteFrom0..3`, `paletteTo0..3` | Up to four pairs: the texture colours within `paletteTolerance` (0..1, sRGB distance, edges soft) of `paletteFromN` become `paletteToN` (`paletteToN.a` scales that pair), `paletteAmount` 0..1 mixes the result in. A pair whose From or To has alpha 0 is unused; each pixel is compared with its original colour, so pairs never chain. |
| Hologram | `hologramAmount`, `hologramColor`, `hologramLineSize`, `hologramFlicker`, `hologramScroll` | The picture becomes a tinted projection: brightness in `hologramColor`, dark scanlines `hologramLineSize` pixels tall, a flicker of up to `hologramFlicker` and lines crawling `hologramScroll` lines a second. |
| Gradient fill | `gradientAmount`, `gradientColorA`, `gradientColorB`, `gradientAngle` | The colour is mixed towards a ramp from A to B across the picture along `gradientAngle` degrees (90 = B at the top); alpha is untouched. |
| Wind sway | `windStrength`, `windSpeed`, `windLean` | The top of the sprite bends sideways by `windLean` pixels plus up to `windStrength` swaying `windSpeed` times a second, in proportion to the square of the height over the base (the bottom stays); positive is towards +x. The phase adds 0.02 of a sway per unit of x (25 units apart sway in opposite phases), so a row of plants sways as a wave. The x is: for a sprite or tilemap, the x of the entity's origin in world units; for a UI widget, the x of its rectangle in UI units (its label too); for a Text component, the x of its matrix after the pixel snapping (none under a perspective camera; the same for every glyph). With the scene's wind (`SceneSettings.wind`, docs/OUTDOORS.md "Wind") and `sceneWind` above 0 (default 1), the horizontal wind adds 0.5 pixels of `windLean` and 0.25 pixels of `windStrength` for every m/s (a UI widget and a Text do not read it; with Reduce Motion the gusts are left out). Whatever moves in x also changes its sway frequency: moving at `v` of those units a second adds `0.02 * v` sways a second to `windSpeed` (a Text moves in the steps of the snapping). |

Lengths (widths, radius, offsets, `noiseScale`) are in **texture pixels**: a sprite drawn at twice its texture size has an outline twice
as thick on the screen, and a 1 pixel outline of pixel art is one texel wide at any zoom. The effects look only inside the sprite's
frame (the `Sprite.region`, the tile of a `Tilemap`), so the neighbours of an atlas never bleed into an outline. The noise of the
dissolve and the burn is the same every frame and practically the same on every machine (a hash of the pixel, no texture; the last digit of a float can differ between GPUs).

- **On a custom material.** The effects stack on a sprite with `material`: the material's `fragment()` runs first and the effects work
  on what it left in `s.color`, before the item's `flash`, the multiply conversion and the fog. A material needs no change.
- **What grows.** The outer effects (outline, glow, shadow) need room around the picture: a plain sprite rectangle grows by their reach
  (the quad only, the `Sprite.size` and the collider are untouched). A 9-slice sprite (`slice`), a mesh sprite (`meshColumns`), a skinned
  sprite, a sprite drawn from buffers (`instances`) and the tiles of a `Tilemap` keep their quad (a sprite with an effect also keeps
  the quad when it has `cutBudget`, docs/rendering/RENDERING_PASSES.md "Sprites cut to the silhouette"), so their outline, glow and shadow are
  clipped at its edge: the other effects work as everywhere.
- **Tilemap.** The effects work per tile (the whole map shares the values), never past the tile's own edge.
- **Distortions.** Glitch, colour split, wave, wobble, wind and pixelate move where the picture is read, and everything after them follows:
  the outline, glow and shadow wrap the moved silhouette, the lights and the normal map are read there, and a material's `fragment()`
  receives the moved `uv`. The quad of a plain sprite grows by the largest the distortions can move a pixel (glitch shift, colour split,
  wave amplitude, wind strength + lean, the growth of the wobble), up to 160 pixels in all, so the silhouette is not cut at the old edge; in
  the other shapes and in a `Tilemap` the picture is clipped at the frame. The order is wobble, wind, wave, glitch, pixelate. Recolours
  (colour split, palette swap, hue shift) change the texture colour before the lights; gradient fill, hologram, inner outline, flash and
  shine change the lit colour, in that order.
- **Time.** The moving effects (glitch, wave, wobble, wind, the hologram's flicker and scroll) run on the game clock (`World.time`, so the
  same frame has the same picture and a paused game holds still). The clock is a double on the CPU: each effect gets its own phase
  (the fraction of its cycles, `rate x time` reduced in double) in its row, so the pictures at 10 hours of play and at the start of the
  game are as sharp and as smooth as each other (the shader never sees the time as a float). The glitch and the hologram's flicker are
  steps counted the same way (the step number modulo 1024). A material's `fa_time` is not involved. In the editor's edit view the world clock does not run, so the editor
  feeds these effects a clock of its own (`Renderer::set_fx_clock`, View button > Animate effects in edit view, on by default) and they move
  while you edit; with the toggle off they stand at time 0, and Play always uses the game clock.
- **Reduce motion** (`feel.reduceMotion`, the system setting): the glitch is not drawn, the hologram has no flicker and its lines do not
  crawl, and the clocks of the wave and the wobble stand at 0: the wave keeps its first ripple and the wobble is undeformed. The wind has no
  sway at all (its strength counts as 0, also for the room around the quad); only `windLean` stays.
- **Cost.** An outline reads the texture 8 to 24 times a pixel (one to three rings by its width), a glow 16 to 48 (a ring about every
  1.5 pixels of radius), a shadow 1 to 9, a colour split 3 and a palette swap, a hue shift, a dissolve and a burn none: keep the glow radius
  small on many sprites. At most about 4 MiB of effect rows are made a frame (tens of thousands of sprites with
  two or three effects each); the sprites past the cap are drawn without effects, with one warning in the log.
- The outline, glow and shadow are multiplied by the alpha of `Sprite.color` and fade out as `dissolveAmount` or `burnAmount` reaches 1.
- `Sprite`, `Tilemap`, `Text` and the UI widgets read the component; see "Text and UI" below.

## Text and UI

**Text** (world and screen). A `SpriteFx` on the Text entity applies to its glyphs. Every glyph is its own picture: its frame is the
glyph's box in the font atlas, so an outline, glow or shadow never reads the neighbouring glyph of the atlas, and the effects that use the
frame run **per glyph**, not over the whole line: a gradient goes from A to B inside each letter (for one colour change along the line use
the markup's colours), a shine band, a burn front, the lines of a hologram, the bands of a glitch and the cell grid of the noise are per
letter, and the dissolve noise differs from letter to letter. Lengths are in pixels of the font atlas, about screen pixels at the Text's
`fontSize` (a glyph raster is made at its screen size). The quad of every glyph grows by the reach of the distortions and of the outer
effects, so an outline is not cut and a wave or a wobble can move a letter. The per-glyph effects of the markup (colour, offset, rotation,
shake, see [TEXT_EFFECTS.md](../text/TEXT_EFFECTS.md)) and the reveal combine with the component: they place and colour the glyph, the
component then draws it. A default Text is white, so the hue shift has nothing to turn (it turns the colour of the markup's runs and of
`Text.color`); a palette swap compares the Text's colour with its From colours. A Text with an outline, glow or shadow draws each glyph twice
(the layers under all the glyphs first, then the glyphs), so the outline of a letter never covers the one before it; the draw calls do not
change: a Text with `SpriteFx` batches with the others of its layer and texture, whatever their values.

The pictures of a rich text (its inline icons) do not get the Text's effect: they are drawn as they always were, only the glyphs take it.

**UI.** A `SpriteFx` on a UI entity applies to its own **background and image** (`UiBox`, `Panel`, `Button`, the back of a meter ...,
colour, texture and 9-slice) and to its **label** (the Button's text and every other widget's text), each with its own frame (the box,
the label's glyphs). On a `UiMeter` it applies to the **bar** (back, fill, trail and segments) as one picture, so a gradient or a shine
runs along the whole bar. The other widgets take it on the parts they draw as a background or a label, and only on those: a `Chart`
on its background and its axis labels (not the rules, bars and lines of the plot), a `Video` and a `CameraView` on their background (not
the picture), `Captions` on their background and every line (speaker and text), a `TouchStick` or `TouchButton` on its textured
background (a control with no texture is a plain disc: no effect) and on the label of the button (not the knob of the stick). It does
**not** apply to: the box of a `Toggle`, the track and the knob of a `Slider`, the icon of a `Button` and the focus ring. **Children do not inherit it**: a `SpriteFx` on a
`Panel` does not touch the widgets inside it, put the component on each one (a clip or a tween can drive them together). The outer
effects need room: a plain (not 9-slice) background grows by their reach; a 9-slice background, a meter bar and the pictures drawn with
a custom quad have no margin, so the outline, glow and shadow are clipped at their edge there.

Time, reduce motion and determinism are as for sprites: the clock is the game time, `feel.reduceMotion` stops the moving effects, and the
rows travel with the quads (no extra draw call): 24 Texts with 24 different `SpriteFx` draw in the same calls as without.

The design (repository only, not in the binary): [ARCHITECTURE_RENDERING_SPRITEFX.md](../design/ARCHITECTURE_RENDERING_SPRITEFX.md).
