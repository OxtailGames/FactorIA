Part of [RENDERING.md](../RENDERING.md) and [Lighting (M73)](RENDERING_LIGHTING.md): the retro 3D look of the meshes, the vertex snapping, affine texture
mapping, nearest filtering, low colour depth with a dither and the linear draw-distance fog of the early 3D consoles.

# Rendering: the retro 3D look (M80.4)

Five effects change how a mesh is drawn, each one a field of the `MeshRenderer` and a whole-game default in `SceneSettings`. All are off by default: a
scene that sets none of them is drawn exactly as before, with no extra pass.

| Effect | `MeshRenderer` field | `SceneSettings` default | What it does |
|---|---|---|---|
| Vertex snapping | `vertexSnap`: -1 (inherit, default), 0 (off), 1..4096 | `retro3dVertexSnap`: 0 (off), 1..4096 | Snaps every vertex to a grid of screen pixels, so a slowly moving model wobbles. The value is the grid's height in pixels (240 = the pixels of a 240-line picture); the width follows the camera's aspect. |
| Affine texture mapping | `affine`: `inherit` (default), `off`, `on` | `retro3dAffine`: false | The texture coordinates are interpolated linearly across the screen instead of across the surface, so a texture swims and bends on a large polygon seen at an angle. More triangles hide it. |
| Texture filter | `filter`: `inherit` (default), `linear`, `nearest` | `retro3dFilter`: `linear`, `nearest` | `nearest` samples the textures of the standard mesh surface (base colour, normal, metallic-roughness, occlusion, emissive) as hard pixels, `linear` smoothly (the look of every older scene). |
| Colour depth | `colorDepth`: -1 (inherit, default), 0 (off), 1..8 | `retro3dColorDepth`: 0 (off), 1..8 | Quantises the lit colour to this many bits per channel (5 = the 15-bit colour of early consoles). |
| Colour dither | `colorDither`: `inherit` (default), `off`, `on` | `retro3dColorDither`: false | A 4x4 ordered (Bayer) dither added before the quantising, in screen pixels, so the steps of a gradient break into a pattern instead of bands. Only matters where `colorDepth` is above 0. |

A `MeshRenderer` value other than inherit replaces the scene's default for that mesh; `vertexSnap` 0 turns the scene's snapping off for it. The editor's
inspector shows the fields like any other: they are reflected, with doc strings.

The linear fog is a scene setting only:

| `SceneSettings` field | Values | What it does |
|---|---|---|
| `fogMode` | `exp2` (default), `linear` | `exp2` is the exponential fog of `fogDensity`. `linear` ignores `fogDensity`: no fog before `fogStart`, the full `fogColor` from `fogEnd`, a straight ramp between them. |
| `fogStart`, `fogEnd` | metres, 0..100000 (defaults 0 and 100) | The ramp of the linear fog. `fogEnd` not above `fogStart` means no fog. |

```json
"settings": {
  "retro3dVertexSnap": 240, "retro3dAffine": true, "retro3dFilter": "nearest",
  "retro3dColorDepth": 5, "retro3dColorDither": true,
  "fogMode": "linear", "fogStart": 8, "fogEnd": 40, "fogColor": [0.56, 0.63, 0.72, 1]
}
```

The goldens `retro3d_*` of `engine/render/tests` show each effect on a textured, lit and fogged scene.

## How each one is done

- **Vertex snapping.** The vertex stage snaps the clip-space position, after the camera's matrices and after the `vertex()` of a custom mesh material:
  `x`, `y` are divided by `w`, rounded to the grid (`height` pixels tall, `height * aspect` wide) and multiplied by `w` again. A vertex behind the camera
  is left alone. The depth prepass snaps the same way, so the depth matches the colour pass. The shadow maps are not snapped: a shadow can sit a pixel
  or two off the snapped mesh. With a temporal antialiasing or upscaler jitter the camera's sub-pixel jitter is quantised by the snap, so the
  jitter does not smooth a snapped edge; motion vectors are made from the unsnapped positions.
- **Affine mapping.** Without `noperspective` (GLSL ES 3.00 and WebGL2 have none), so every backend runs the same trick: the vertex stage outputs
  `uv * w`, the fragment stage multiplies the interpolated value by `gl_FragCoord.w` (`1 / w`), which is the screen-space linear interpolation of the
  coordinates. No extra interpolant. The mapping is chosen per draw, so affine and perspective-correct meshes can share a frame.
- **Nearest filtering.** The standard surface textures are read through the engine's repeating nearest sampler instead of the repeating linear one
  (`fa_smp` of a custom mesh material too).
- **Colour depth.** The last step of the main pass: the lit and fogged colour is clamped to 0..1, encoded to sRGB when the scene is linear
  (`colorSpace` linear), rounded to the levels `2^bits - 1` (with the dither, `floor(c * levels + bayer)` with the 4x4 matrix at the pixel instead
  of the half), and decoded again. A colour above 1 (HDR) is clamped before the quantising, so a mesh with `colorDepth` loses its overbright part.
  It happens at the end of the main mesh pass, before tonemap, exposure and bloom: with PostProcess on, the steps of the final image are not
  exactly `2^bits` (the tonemap and exposure move them), and the overbright part is already gone when the bloom looks for it. For exact steps
  on the final image use the `posterize` post effect.
- **Linear fog.** The mesh fragment stage measures the distance from the camera to the pixel and mixes `fogColor` by
  `clamp((distance - fogStart) / (fogEnd - fogStart), 0, 1)`. The fog is the scene's own, applied by the mesh shaders: the sky is not fogged by it
  (draw the sky with a horizon colour near `fogColor`).

## What it costs, and where it does not apply

- **Free when off.** The values are uniforms of the engine's mesh programs and of custom mesh materials: the same programs and the same passes draw a
  scene with and without the look, and a frame that sets nothing is byte for byte the frame it was. Two meshes with different overrides are two draws
  (an instanced batch has one set of values); meshes that override nothing batch as before.
- **Every backend.** The effects use plain arithmetic in the mesh programs (no extension, no compute), so the row `retro3d` of `renderer.supports` is
  listed for every GPU backend (see "Backends" below).
- **Custom mesh materials** (`kind` `mesh`) are drawn with the look too: the snap, the affine mapping, the filter, the colour depth and the fog are in
  the template their programs are built from, and the fixtures' twins were regenerated with it. A **full-shader** material (`"mode": "full"`) writes its
  own vertex and fragment stages and is not affected; the sprites, the UI and the post-processing are not meshes and are not affected either.
- **Never in captures.** A reflection probe's capture and a realtime global illumination capture are drawn without the look (they are scene data, not a
  picture of the screen). The shadow maps are not snapped (above).
- **Fog replaced by the stack.** `PostProcess` fog and the volumetric fog replace the scene's fog (docs/rendering/RENDERING_EFFECTS.md,
  RENDERING_DECALS_FOG.md): the linear mode is then off and the stack's fog (exponential squared) is drawn. The studio camera of the editor draws
  without the scene's fog, linear or not.
- **Subsurface meshes.** A mesh with `subsurface` above 0 is drawn by the subsurface pass, which snaps and maps like any mesh but does not quantise the colour.
- **Terrain, foliage and impostors** are drawn by the same mesh passes from the same template, so the scene's colour depth (and its dither) reaches them; the
  tests check that each is drawn with the look on and quantised (a numeric check, no golden). Terrain and impostor cards have their own vertex stage, so the
  vertex snap and the affine mapping do not move them.

## Backends

`renderer.supports {"feature":"retro3d"}` is `true` for D3D11, OpenGL, Metal, GLES3 and WebGL2: the effects are the same shader arithmetic in the mesh
programs everywhere, and the affine mapping is the `uv * w` trick (no `noperspective`). The goldens run on the backend of the machine that runs the
tests; the others compile the same text.
