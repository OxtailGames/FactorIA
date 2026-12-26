# Virtual shadow maps (the sun)

`SceneSettings.shadowMethod = "virtual"` stores the sun's shadow in **pages**: small squares of the map (128 x 128 texels) laid
on a grid around the camera. Only the pages the screen looks at exist, a shadow texel is about the size of a pixel near and
far, and a page is kept until something in it changes, so a still picture draws no shadow at all. The default is `"cascades"`;
a scene that does not ask draws the same picture as before.

```json
{"sceneSettings": {"shadowMethod": "virtual"}}
```

Only the **sun** (the first directional light with `castShadows`) uses pages. Point and spot lights use the shadow atlas with
both methods, so their shadows do not change. `shadowFilter`, `shadowSoftness`, `shadowBias`, `shadowNormalBias`,
`shadowDistance` and `shadowCascadeBlend` mean what they mean with cascades (the blend is between levels);
`shadowCascades`, `shadowCascadeSplit` and `shadowResolution` do not apply to the sun.

## When to use it

- A large view where shadows must be sharp at your feet and still readable hundreds of metres away: cascades give each
  stretch one resolution, pages give each pixel its own.
- A scene that is mostly still, or a camera that rests: nothing is drawn into the shadow map until something moves.
- Not for a scene where most casters change every frame (crowds in the wind, a field of animated plants): their pages are
  drawn again each frame, plus the work of asking which pages the screen needs. Measure both with `game.render_stats`.

## The settings

| Field | Values | Default | What it does |
|---|---|---|---|
| `shadowMethod` | `cascades`, `virtual` | `cascades` | how the sun's shadow is stored |
| `shadowPageBudget` | 64..3600 pages | 900 (64 MB; 3600 = 256 MB) | the most pages resident at once. A quality preset may lower it: Low 324, Medium 576, High 900 |
| `shadowPageBias` | -2..4 levels | 0 | 0: a texel no larger than a pixel; 1: twice as wide, a quarter of the pages; -1: half as wide, four times |

## How it behaves

- **Levels.** Twelve grids around the camera, each with texels twice as wide as the one before, from about a millimetre
  to 2 m. A pixel reads the level that matches its size on screen. The grid is fixed in the world, so a camera
  that walks keeps the pages it still sees, and moving the floating origin changes nothing.
- **Which pages.** The graphics card marks the pages the visible pixels need and the CPU reads the list one or two frames
  later. The coarsest pages around the camera are asked first: while a finer one is missing, the pixel reads a coarser one,
  so there is no hole and no lit flash. A headless run waits for the list in every frame, and `game.screenshot` and
  `camera.capture` draw until nothing is missing, so their pictures are complete and repeat. In a window, the first frame of
  a scene or of a camera is drawn again (at most three times) before it is shown; any other frame is never held up, so a
  fast turn or a jump of the camera may show softer shadows for a frame or two.
- **Glass, water, blended foliage and fog.** The graphics card only marks what is opaque. For blended surfaces that receive
  shadows and for the volumetric fog the CPU asks for the pages under their boxes and under the fog in view, after the
  pages the picture marked: a wide pane or a large water surface costs pages even where it casts nothing to see. The fog
  reads one level, chosen from the size of its march pixel.
- **Each camera has its own pages.** Cameras leave out different things (`hideTags`, levels of detail, distances), so no
  page is shared: two cameras ask for about twice the pages of one. Every camera gets its coarsest pages before any camera
  gets the finer ones (from its second frame on, and while the budget holds 25 pages per camera).
- **What draws a page again.** A caster that moved, appeared, went, or changed mesh, material, texture, pose, morph weights
  or level of detail (both where it was and where it is), and terrain edits. Casters that move by themselves (wind, geometry
  animation, a vertex or shadow shader, a live texture) draw their own pages every frame.
- **A turning sun.** Every time the sun has turned a tenth of a degree, all pages are dropped and drawn again, coarsest
  first, in as many frames as that takes. A day and night cycle that turns the sun all the time therefore draws pages all
  the time and, in a window, shows coarser shadows right after each step: cascades are usually the better choice there.
- **Budget.** When the screen asks for more pages than the budget, shadows get coarser in half-level steps; when the need
  drops they get sharper again. A normal frame draws at most 196 pages: the coarsest first, then the pages with no picture
  yet, then the ones drawn longest ago, so with more changing pages than that each one has its turn.
- **Distance.** `shadowDistance` (the light's, else the scene's) is how far the sun casts. 0 fits the casters, between 10 m
  and 4 km.

## Where the cascades are drawn instead

- A device without compute shaders (GLES3, WebGL2) or without reading a buffer back: one warning, the cascades are drawn.
  `render.supports` with `{"feature": "virtualShadows"}` says so before a scene is run.
- Captures of reflection and light probes, the picture of a single entity, and the eyes of a headset.
- Cameras past the eighth (split screen, render textures and camera views each ask for their own pages; one that stops
  drawing keeps its place for 120 frames), and a device whose largest image cannot hold the pages: one warning that says why.

## Looking at it

- `render.debug_view {"view": "shadowPages"}` tints every surface by the level it reads, brighter where the page was drawn
  this frame.
- `game.render_stats` has `shadowPages`: `resident`, `asked`, `drawn` (0 in a still picture), `missing` and `bias` (the
  levels the budget added).

The memory is one R32F image of the budget's size (with the lamps' tiles below the pages), a 1824 x 1824 target the pages
are drawn in before they are copied into it, and about 190 KB of page table per camera, uploaded only when it changes. A
renderer that has drawn no pages for 120 frames frees them.

On the graphics card a lit pixel pays more to read a page than to read a cascade. Measured on an Apple M5 at 1920 x 1080
with 5,000 cubes and 8 shadowed spot lights: about 1.3 to 1.6 ms more a frame than with four 2048 cascades, in a still
picture and walking alike. What pages save is drawing the casters into the sun's map, which a still picture never does.
