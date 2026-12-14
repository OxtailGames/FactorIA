# FactorIA architecture: rendering, the stackable 2D effects (SpriteFx)

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page; the rendering page is
[ARCHITECTURE_RENDERING.md](ARCHITECTURE_RENDERING.md)). The user page is "Built-in effects (SpriteFx)" in
[SHADERS_SPRITES.md](../shaders/SHADERS_SPRITES.md). Code: `engine/render/src/sprite_fx.h` and `sprite_fx.cpp` (the row of an entity),
`engine/render/shaders/quad_fx.glsl` (the decoder and the effects), the hooks in `quad_common.glsl`, `QuadList::flatten` in `quadlist.cpp`,
`build_quad_stream` in `renderer_draw.cpp`, `emit_sprite` and the Tilemap gather in `scene2d.cpp`, `emit_text` in `text_draw.cpp` and the widgets in `ui2d.cpp`.

## Stackable 2D effects

M105 adds the `SpriteFx` component (outline, inner outline, hit flash, shine sweep, glow, dissolve, burn, drop shadow; then glitch, colour
split, wave, wobble, pixelate, hue shift, palette swap, hologram, gradient fill and wind sway; then Text and UI). The requirement is that sprites with different effects still batch: fifty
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
The shader has three stages: `fa_fx_begin` (called first in `main`) decodes the row into globals and warps the uv (`fa_fx_p`: wobble, wind, wave, glitch, pixelate), so the texture, the normal map, the rim and the emissive map are read at the moved place and a material's `fragment()` sees it in `uv`; `fa_fx_picture` is the texture sample with the recolours (colour split, palette swap, hue shift); `fa_fx_apply` colours and draws around the lit result. `fa_fx_apply` uses `textureLod` only (no derivatives, no early returns: HLSL and Metal compile the loops with the same code), and
composes premultiplied: the picture over the outline over the glow over the shadow, then straight alpha again.

**Loops.** No loop has a constant bound: the outline and the inner outline walk `rings` rings (1, 2 or 3 by the width) of 8 neighbours, the glow `rings` (2..6, about one per 1.5 pixels of radius) with the normaliser `4 * (rings + 1)`, the shadow 0 or 8 taps (soft 0 is one tap), the palette swap one iteration per pair, all read from the row. fxc cannot unroll them (up to 110 texture reads per sprite program before), and a small glow or outline costs less than the old fixed 24 / 48 taps. The neighbour loops count 0..7 and ask for `i + i / 4`, which skips the middle one without a `continue`.

**Varyings.** The quad program writes 9 plain varyings plus the instance block (`fa_inst_index_v`, up to 3 `fa_inst_vN`) and `fa_fx_v` = 14 of the 15 locations of GLES 3.0 / WebGL2; the comment next to `fa_inst_out` in `quad_common.glsl` says so. A new varying needs another one packed away first (`world_xy` and `world_z` are template globals of the materials, so they stay as they are).

**Quads that grow.** The outer effects (outline, glow, shadow) draw outside the silhouette, so a plain sprite rectangle is padded by the reach
of its active effects (`sprite_fx_margin_px`: the outer reach plus the warp reach of the distortions, at most `kSpriteFxMaxMargin` = 160 pixels) and its uvs continue linearly beyond the frame (the shader multiplies alpha by "inside the
frame", so what an atlas holds there is never drawn). The 9-slice, mesh, skinned and buffered sprites and Tilemap tiles keep their quad: their outer
effects are clipped at it (documented on the component).

**Rows.** A row is a header `(mask, grid, noiseScale, 0)` (the fourth float is free: the shader never sees the time), the frame, then the sections of the active effects in mask-bit order, each
1-3 texels (the palette swap 1 + 2 per pair); bits 0..7 are part 1, 8..17 part 2 (`kSfxGlitch` .. `kSfxWind`), 18..23 stay free, so an effect adds a section without touching the others. **The clock** is a double (`Frame::clock`, `SpriteFxFrame::time`) and never reaches the shader: the engine's quad program has no time uniform, and a float of 36000 seconds has a step of 4 ms, so the moving effects would stutter after ten hours. Instead each section carries its own phase, reduced on the CPU in double: wobble and wind a fraction of a cycle (`cycles_of(rate, time)`), the wave's phase the same, the hologram's scroll too, the glitch and the hologram's flicker the step number modulo 1024 (`floor(rate x time)`; the pattern of a step is a hash of it). The wind adds the entity's world x times `kSpriteFxWindPhasePerUnit` (0.02 of a cycle per unit) to its phase, in the same double. With reduce motion the phases are 0 and the wind strength is packed as 0 (the lean stays). Directions are
packed as uv-space unit vectors already flipped by `Sprite.flipX / flipY`, colours stay sRGB in the row and go through `scene_rgb()` in the
shader. The noise of the dissolve and the burn is a hash of the pixel of the frame (and the cell of a tile), so it is the same in every frame
and on every backend: no texture, no time.

**Text and UI.** `emit_text` packs ONE row for the Text (`pack_sprite_fx` with `uvPerPx` = 1 / atlas size, so lengths are atlas pixels) and then two texels per glyph appended to the item's row (`append_sprite_fx_glyph`): a POINTER texel `(-distance back to the shared row, noise cell x, noise cell y, pass)` and the glyph's FRAME `(lo.u, lo.v, hi.u, hi.v)`, its pixel box in the atlas. The glyph quads carry the index of their pointer texel relative to the row's start in `halfH` (mode 4 = `kModeGlyph`, now one of the modes that carry a row; `QuadList::flatten` makes it absolute with `QuadEmitter::fxRow`, so the shared raw vertices are still never edited). `fa_fx_begin` reads the texel at `fa_fx_v`; a negative first value (a mask is never negative) means a glyph: it reads the frame at +1, takes the noise cell from the pointer and jumps back to the shared row, and the glyph's frame replaces the row's. The atlas is an R8 picture with the coverage in `.r`: `fa_fx_tex_color` and `fa_fx_a` read `.r` for a glyph and the picture is white, so `main()` multiplies `fa_fx_recolor(color.rgb)` (palette swap, hue shift) with it. The quads grow by `sprite_fx_margin_px` of the glyph's own size, in uv and in local units. The pass is 0 (all), or 1 and 2 when the mask has an outline, glow or shadow: the Text emits its glyphs twice, pass 1 draws only the layers under the glyph (its alpha is 0), pass 2 only the glyph, so the outline of a letter never lies over the body of the previous one (one item, so one draw). The UI widgets (`ui2d.cpp`) pack one row per background (`background()`: the frame is the box, or the whole texture for an image; a single plain rect grows by the margin, a 9-slice does not) and per label (the Text path), and one row for the bar of a meter; a `Ctx::fx` set in `draw_widget` from the entity's own component carries them, so a child never inherits it.

Tests: `engine/render/tests/sprite_fx_text_ui_tests.cpp` (Text outline and its bounds, the passes, flash, markup + component, gradient per glyph, reduce motion, the draw-call count of 24 Texts with different values, UI box + label, a meter, the child that does not inherit, the wind phase, ten hours of clock, the rings of width 1.5 and 2) and `engine/render/tests/sprite_material_tests.cpp` ("SpriteFx: ..."): one pixel test per effect, the batching test (fifty different
rows, the draw count of the plain sprites), stacking on a custom material, the Tilemap and the flips.

Part 2 tests: one case per new effect (a region or a sum, never an exact texel: the filtering of a backend differs), the stack, reduce motion, 120 sprites whose rows pass the 1024-texel line of the table, the table cap with its single warning (`RendererTestAccess::set_palette_row_cap`, `reset_sprite_fx_warning`), two cameras with rows, and `quadlist_tests.cpp` for the rows through `append` and `append_items`.
