# Rendering: coloured shadows without rays (M127.2)

What a user gets and what is left out: [RENDERING_TINTED_SHADOWS.md](../rendering/RENDERING_TINTED_SHADOWS.md). Code:
`engine/render/src/shadow_tint.{h,cpp}`, `engine/render/shaders/shadow_tint.glsl`, the hooks in `renderer_draw.cpp`
(`tint_mark`, `tint_plan`, `tint_pages`).

## The idea

The lit programs have no texture unit left, and they already read, at view 28, the image the shadow rays write:
`r` = view depth, `g` = the sun's visibility, `b` = the local lights' visibilities, and in a right half of the same
size the colour that reaches each pixel, one packed RGB8 per light (the sun and three local slots). The shadow-map path
writes an image of **the same layout** (visibility 1, the colour from the maps), and the lit pass is told to take the
darker of it and its shadow maps (`fa_ct_b.z`). The maps leave the coloured casters out, so the product is "solid
shadow x colour". No lit shader changed; who reads the colour is who reads it from the rays.

## One job

1. `tint_mark` (in `cull_and_batch`, before the shadow runs): the blended items with parts that colour
   (`gather_tint_casters`) are listed as `TintCaster`s and marked in `MeshItem::rtGlass`, which puts them last in their
   shadow runs (and in the runs of the virtual pages). Skipped when the rays trace this job's shadows: they write the
   image themselves.
2. `tint_plan` (before the lights are uploaded): one view of the maps per sun cascade (two fitted ones when the sun is
   paged) and per face of up to 3 local lights with a caster in range, ranked by `local_shadow_importance`; a view with
   no caster is dropped. The chosen lights get `LightData::rtSlot`, as the rays give it.
3. `shadow_pass` / `vsm_pages_pass`: the maps and pages of the sun and of those lights are drawn without the marked
   parts. Pages are kept between frames, so `tint_pages` dirties those of a light whose answer changed (it takes effect
   the next frame).
4. `shadow-tint-maps`: one RGBA16F transient atlas. Each caster adds the optical depth `-ln(keep)` per channel
   (additive, so order does not matter) and alpha keeps the maximum of `1 - depth`, the first caster from the light.
5. `shadow-tint`: a full-screen pass over the prepass. For each pixel and light: the world position, the view of the
   map that holds it, `exp(-depths)` where the pixel is farther from the light than the first caster.

## The colour

`tint_glass_terms` is the formula of `rt_glass_shadow` (`rt_media`): a thin sheet keeps colour x transmission x
(1 - metallic) x (1 - F0); a volume Beer-Lambert inside and F0 at each face, taken from the two faces the map draws.
`tint_film_terms` is `1 - alpha x (1 - colour)`. `shadow_tint_render_tests.cpp` compares the maps with the rays on one
scene.

## Limits of the structure

One product and one depth per texel: a receiver between two casters takes both. The maps draw the mesh as authored (as
the acceleration structures hold it), so skinned, morphed, geometry-cache and buffer-driven casters keep the solid
shadow. CameraView, render-target and eye jobs have no prepass of their own image here and stay solid. Fog reads the
shadow maps, which no longer hold the coloured casters of a tinted light: it sees through them, as it does with rays.

## Particles

`gather_tint_particles` (in `shadow_bounds`, so particles widen what the cascades fit) turns every group of a
`castShadow` emitter into a `TintCaster` with `quads`: one `Mat4` per kept particle (position, half size, colour, UV
rectangle, rotation, the decimation step). `build_tint_draws` uploads them once, each view draws them in one instanced
call of the `particle` program (`particle_vs` turns the quad toward the light), and alpha takes their depth like any
caster's. They add nothing to the box the virtual pages are fitted to when there are solid casters.

## Soft cut-outs

No new pass or map: `shadow_fs` (`mesh_common.glsl`, the programs with `FA_ALPHA_CLIP`) compares the alpha with a
threshold hashed on the object-space position (`fa_shadow_threshold`), and the filter the shadow already has does the
averaging. The cell of the hash is one texel of the map being drawn, from the derivatives of that position, blended
between two powers of two. `draw_shadow_run` turns it on with `fa_layers_c.w = 2`, so the sun's cascades, the local
atlas and the virtual pages share it; `cutoutShadow` is part of the batch keys and of the page cache's signature.

## Cost

Two passes and two transients only while a coloured caster is in a view that holds a map; the transient pool destroys
them a few frames after the last use. `RenderStats::translucentShadowCasters` / `translucentShadowBytes`.
