# FactorIA architecture: rendering, the stackable 2D effects (SpriteFx)

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page; the rendering page is
[ARCHITECTURE_RENDERING.md](ARCHITECTURE_RENDERING.md)). The user page is "Built-in effects (SpriteFx)" in
[SHADERS_SPRITES.md](../shaders/SHADERS_SPRITES.md). Code: `engine/render/src/sprite_fx.h` and `sprite_fx.cpp` (the row of an entity),
`engine/render/shaders/quad_fx.glsl` (the decoder and the effects), the hooks in `quad_common.glsl`, `QuadList::flatten` in `quadlist.cpp`,
`build_quad_stream` in `renderer_draw.cpp`, `emit_sprite` and the Tilemap gather in `scene2d.cpp`.

## Stackable 2D effects

M105 adds the `SpriteFx` component (outline, inner outline, hit flash, shine sweep, glow, dissolve, burn, drop shadow; the next
packages add the rest of the list and the Text / UI wiring). The requirement is that sprites with different effects still batch: fifty
sprites with fifty different outline colours are the draw calls of fifty plain ones, and an entity without the component, or with every
amount at 0, costs nothing.

**Where the values live: a table texture, not the vertex.** A `Vertex2D` has no room for 30 floats and an instance buffer would split batches
(the instanced parameters of a material do, by design). Instead, `build_quad_stream` makes ONE RGBA32F image per camera job, the same
kind of image as the skin palettes (`Gpu::write_palette_image`, 1024 texels a row), and the quads carry only the index of their row:

- `emit_sprite` / the Tilemap gather call `pack_sprite_fx(fx, frame, texels)` (`sprite_fx.h` documents the layout) and
  `QuadList::set_sprite_fx` stores the row in `QuadList::spriteFx` and its place in `QuadItem::fxFirst` / `fxTexels`. An item with a row is
  not `plain` (the lean `fs_plain` program has no table); `append` and `append_items` copy and offset the rows with the items, so the
  `Scene2D` share cache and the chunk lists of a parallel gather keep them.
- `QuadList::flatten` appends the rows of its sorted items to a `SpriteFxStream` (texel 0 is an empty dummy: index 0 means "no row"),
  one stream for the four lists of the job, and writes the first texel of each item's row into `Vertex2D::halfH` of its quads (the field
  is unused by the modes 0, 5 and 6 that carry a row; in the other modes halfH keeps its meaning). An item with a row is restreamed like a
  lit or a flashed one, so the shared raw vertices are never edited. The batches do not split on it: `QuadBatch` equality never looked at
  the vertices.
- The vertex stage turns `halfH` of the modes 0, 5 and 6 into the flat varying `fa_fx_v` (appended to the instance varying blocks of
  `quad_common.glsl`, so `fs` and `fs_plain` declare the same list); the fragment stage runs `fa_fx_apply` when it is above 0.5, after the
  material's `fragment()` and before the item's legacy flash (`set_flash`, which stays separate and stacks), the multiply conversion and the
  fog. A custom sprite material therefore keeps working and the effects stack on its result.
- The table has a cap of `kSpriteFxMaxTexelCount` (256 rows of 1024 texels, 4 MiB, never more rows than the device's largest 2D texture):
  a COUNT of texels, so which sprites lose their effects is the same on every machine. The items past the cap draw without effects and the
  renderer logs one warning (`warnedSpriteFx`). With no row in the frame the white texture is bound to the view.
- Bindings: view `kQuadFxView` = 30 (slots 16..23 are the storage buffers of a material with buffers; the mesh programs keep their palette
  image at 30 as well), sampler `kQuadFxSampler` = 11 (nonfiltering: the table is read with `texelFetch`). `fs` declares them, `fs_plain`
  does not. `too_many_pairs` counts `fa_fx_tex` among the engine's views (the fragment stage now has up to 13 textures of the 16 of
  GLES3 and WebGL2). The debug-lines draw binds the white texture to them.

**The picture and its frame.** Every effect works in the uv space of the texture: the row holds the frame (`lo`..`hi`: the region of a
Sprite, the whole texture of an untextured one, or for a Tilemap the grid origin, stride and cell size: the shader finds the tile cell of the
pixel) and the uv width of one texture pixel, so every length of the component is in texture pixels and a pixel-art outline of 1 is exactly
one texel wide at any zoom. Taps outside the frame read as transparent, so the neighbours of a packed atlas never bleed into an outline.
`fa_fx_apply` uses `textureLod` only (no derivatives, no early returns: HLSL and Metal compile the loops with the same code), and
composes premultiplied: the picture over the outline over the glow over the shadow, then straight alpha again.

**Quads that grow.** The outer effects (outline, glow, shadow) draw outside the silhouette, so a plain sprite rectangle is padded by the reach
of its active effects (`sprite_fx_margin_px`) and its uvs continue linearly beyond the frame (the shader multiplies alpha by "inside the
frame", so what an atlas holds there is never drawn). The 9-slice, mesh, skinned and buffered sprites and Tilemap tiles keep their quad: their outer
effects are clipped at it (documented on the component).

**Rows.** A row is a header `(mask, grid, noiseScale, 0)`, the frame, then the sections of the active effects in mask-bit order, each
2-3 texels; bits 8..23 are reserved for the next packages, so a part-2 effect adds a section without touching the others. Directions are
packed as uv-space unit vectors already flipped by `Sprite.flipX / flipY`, colours stay sRGB in the row and go through `scene_rgb()` in the
shader. The noise of the dissolve and the burn is a hash of the pixel of the frame (and the cell of a tile), so it is the same in every frame
and on every backend: no texture, no time.

Tests: `engine/render/tests/sprite_material_tests.cpp` ("SpriteFx: ..."): one pixel test per effect, the batching test (fifty different
rows, the draw count of the plain sprites), stacking on a custom material, the Tilemap and the flips.
