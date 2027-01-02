# Virtual shadow maps

`SceneSettings.shadowMethod = "virtual"` stores shadows in **pages**: small squares of a map (128 x 128 texels). Only the pages
the screen looks at exist, a shadow texel is about the size of a pixel near and far, and a page is kept until something in it
changes, so a still picture draws no shadow at all. The sun (the first directional light with `castShadows`) and every point,
spot and area light with `castShadows` use them. The default is `"cascades"` (cascades for the sun, the shadow atlas for the
lamps); a scene that does not ask draws the same picture as before.

```json
{"sceneSettings": {"shadowMethod": "virtual"}}
```

`shadowFilter`, `shadowSoftness`, `shadowBias`, `shadowNormalBias`, `shadowDistance` and `shadowCascadeBlend` (between the
sun's levels) mean what they mean without pages. `shadowCascades`, `shadowCascadeSplit` and the sun's `shadowResolution` do
not apply. A lamp's `shadowResolution` caps the finest level it draws (rounded up to a power of two from 128; 0 = up to
4096), and `shadowAtlasSize` does not apply to lamps in pages.

## When to use it

- A large view where shadows must be sharp at your feet and still readable far away: cascades and tiles give each stretch or
  lamp one resolution, pages give each pixel its own.
- More lamps with shadows than the atlas holds (it has room for 64 maps, and a point light takes six): in pages up to 256
  lamps a camera have one.
- A scene that is mostly still, or a camera that rests: nothing is drawn into the shadow maps until something moves.
- Not for a scene where most casters change every frame (crowds in the wind, a field of animated plants): their pages are
  drawn again each frame, plus the work of asking which pages the screen needs. Measure both with `game.render_stats`.

## The settings

| Field | Values | Default | What it does |
|---|---|---|---|
| `shadowMethod` | `cascades`, `virtual` | `cascades` | how the shadows are stored |
| `shadowPageBudget` | 64..3600 pages | 900 (64 MB; 3600 = 256 MB) | the most pages resident at once, sun and lamps together. A quality preset may lower it: Low 324, Medium 576, High 900 |
| `shadowPageBias` | -2..4 levels | 0 | 0: a texel no larger than a pixel; 1: twice as wide, a quarter of the pages; -1: half as wide, four times |

## How it behaves

- **The sun's levels.** Twelve grids around the camera, each with texels twice as wide as the one before, from about a
  millimetre to 2 m. A pixel reads the level that matches its size on screen. The grid is fixed in the world, so a camera that
  walks keeps the pages it still sees, and moving the floating origin changes nothing.
- **A lamp's levels.** A spot light is one square picture from the lamp (six, a cube, past a `spotAngle` of 70), a point or
  area light six. Each face has six levels, from 4096 texels a side (32 x 32 pages) down to one page. A pixel reads the level
  whose texels match its size on screen, with no blending between levels.
- **Which pages.** The graphics card marks the pages the visible pixels need and the CPU reads the list one or two frames
  later. The coarsest pages (the sun's around the camera, one a face of every lamp in view) are asked first: while a finer one
  is missing the pixel reads a coarser one, so there is no hole and no lit flash. A headless run waits for the list in every
  frame, and `game.screenshot` and `camera.capture` draw until nothing is missing, so their pictures are complete and repeat.
  In a window, the first frame of a scene or of a camera is drawn again (at most three times) before it is shown; any other
  frame is never held up, so a fast turn or a jump of the camera may show softer shadows for a frame or two.
- **Glass, water, blended foliage and fog.** The graphics card only marks what is opaque. For blended surfaces that receive
  shadows and for the volumetric fog the CPU asks for the pages under their boxes and under the fog in view, after the pages
  the picture marked: a wide pane or a large water surface costs pages even where it casts nothing to see. The fog reads one
  level of the sun, chosen from the size of its march pixel, and of each lamp the level of 2 x 2 pages a face.
- **Each camera has its own pages.** Cameras leave out different things (`hideTags`, levels of detail, distances), so no page
  is shared: two cameras ask for about twice the pages of one. Every camera gets its coarsest pages before any camera gets the
  finer ones (from its second frame on, and while the budget holds them).
- **What draws a page again.** A caster that moved, appeared, went, or changed mesh, material, texture, pose, morph weights or
  level of detail (both where it was and where it is), and terrain edits. A lamp that moved, turned or changed its `range` or
  `spotAngle` redraws its own pages (a flickering `range` does so every frame). Colour and `intensity` never draw anything.
  Casters that move by themselves (wind, geometry animation, a vertex or shadow shader, a live texture) draw their own pages
  every frame.
- **A turning sun.** Every time the sun has turned a tenth of a degree, all its pages are dropped and drawn again, coarsest
  first, in as many frames as that takes. A day and night cycle that turns the sun all the time therefore draws pages all the
  time and, in a window, shows coarser shadows right after each step: cascades are usually the better choice there.
- **Budget.** The sun and the lamps share it. When the screen asks for more pages than it holds, shadows get coarser in
  half-level steps, the least important lamp (by brightness, range and distance to the camera) first and the sun last; when
  the need drops to under 40 % of the budget they get sharper again. If even the coarsest pages do not fit, the least
  important lamps cast no shadow. A normal frame draws at most 196 pages: first the pages with no picture yet (the widest
  of them before the rest), then the ones drawn longest ago, whatever their size. A quarter of them is always left for
  pages that already have a picture, so with more changing pages than that each one has its turn and its shadow follows
  every few frames.
- **Distance.** `shadowDistance` (the light's, else the scene's) is how far the sun casts (0 fits the casters, between 10 m
  and 4 km) and where a lamp's shadow fades out.

- **Glass whose shadow the rays colour** (`render.rayTracing`). The pages draw it as a solid caster. Where a pixel reads the pages as
  well as the rays (the scene has casters the rays do not trace, or the pixel has no traced answer) its shadow is dark, not
  coloured.

## Limits of the lamps

- 256 lamps with shadows a camera; past them the least important cast none, with one warning.
- A pixel asks for fine pages for at most 8 lamps (those of its light cluster, in the cluster's order); the other lamps it is
  lit by are read at whatever level their pages have, at worst the coarsest.
- Blended surfaces ask for at most 96 pages of each lamp: a very large pane is read coarser.

## Where the cascades and the atlas are drawn instead

- A device without compute shaders (GLES3, WebGL2) or without reading a buffer back: one warning, the sun takes the cascades
  and the lamps the atlas. `render.supports` with `{"feature": "virtualShadows"}` says so before a scene is run.
- Captures of reflection and light probes, the picture of a single entity, and the eyes of a headset.
- Cameras past the eighth (split screen, render textures and camera views each ask for their own pages; one that stops drawing
  keeps its place for 120 frames), and a device whose largest image cannot hold the pages: one warning that says why.

## Looking at it

- `render.debug_view {"view": "shadowPages"}` tints every surface by the level its shadow was read from (the sun's or a
  lamp's), brighter where the page was drawn this frame.
- `game.render_stats` has `shadowPages`: `resident`, `asked`, `drawn` (0 in a still picture), `missing` and `bias` (the most
  levels the budget has added to the sun or to a lamp).

## Memory and cost

The pages are one R32F image of the budget's size (900 pages: 4080 x 4080, 67 MB), plus a 1824 x 1824 target with depth that
they are drawn in before they are copied into it (27 MB), and about 190 KB of page table per camera for the sun, uploaded only
when it changes. A renderer that has drawn no pages for 120 frames frees them. The atlas of the same scene with tiles is
usually smaller: 4 MB with 8 lamps, 64 MB with 100.

Pages are not the cheaper choice for every scene. Measured on an Apple M5 at 1920 x 1080 with 2,000 boxes and ten capsules
standing or walking, spot lights of one map each (70 degrees) or point lights of six. Every pair is tiles / pages. The machine
was busy: read the differences, not the last digit. The CPU times leave out the wait for the page marks that a headless
renderer adds and a window does not.

| Lamps that ask for a shadow | Draw calls, still; walking | Shadow time on the GPU, still; walking (ms) | CPU frame, still; walking (ms) |
|---|---|---|---|
| 8 spots | 24 / 7; 23 / 33 | 0 to 2 in both | 0.9 / 1.0; 0.8 / 1.0 |
| 32 spots | 76 / 7; 79 / 132 | 3 / 8; 3 / 8 | 1.4 / 1.6; 0.9 / 1.3 |
| 100 spots (tiles shadow 64 of them) | 172 / 7; 170 / 212 | 15 / 26; 14 / 22 | 1.3 / 1.0; 3.1 / 2.1 |
| 32 points (tiles shadow 10 of them) | 112 / 7; 112 / 215 | 4 / 11; 2 / 8 | 1.9 / 1.4; 1.9 / 1.7 |

The GPU time is the frame less the same frame with no lamp shadow (the middle of six runs), the CPU time the whole frame of the
lowest run. A still picture draws no shadow with pages, but a lit pixel pays more to read them (their texels are about the size
of a pixel, far finer than a small tile's), and more lamps have a shadow to read. With the capsules walking, pages drew 26 to
144 pages a frame. Use pages for sharpness and for more lamps than the atlas holds; use tiles where few lamps are enough and
the frame time matters most.
