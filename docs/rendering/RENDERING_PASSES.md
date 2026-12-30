Part of [RENDERING.md](../RENDERING.md): the passes of a frame, in order, with what each one draws and when. The stack they belong to is
described on [RENDERING_POSTPROCESS.md](RENDERING_POSTPROCESS.md), in "Post-processing: bloom, exposure, tonemap, colour grading, lens effects, colour filter".

# Rendering: the passes of a frame

The post-processing passes of a frame, in order (`render.frame_graph` lists them, and `RenderStats::passes` times them). Each camera
has its own, named `camera:<n>/<pass>`:

| Pass | When | What |
|---|---|---|
| `bloom-bright`, `bloom-down-*`, `bloom-blur-h`, `bloom-blur-v`, `bloom-composite` | `bloomEnabled` | The glow: threshold with a soft knee, a reduced-resolution blur, added back (times the lens dirt texture). |
| `exposure-luma`, `exposure-adapt` | `exposureMode` auto | The frame reduced to 32x32 brightness values, then the stored 1x1 exposure moves toward the one that makes the average 18% grey by `1 - exp(-speed * dt)`, kept between `exposureMinEv` and `exposureMaxEv`. No read back; the engine's frame `dt`, so the same frames give the same exposure on every run. Needs a float render target. The 1x1 exposure is kept as two 16-bit numbers (a coarse step and the remainder), so a slow speed at a high frame rate reaches the target on every GPU. Frames of `capture_world` do not count as frames of the game, so a capture does not make it jump. |
| `prepass` | `outlineEnabled` in depth mode, `ssaoEnabled`, `ssgiEnabled`, `temporalAAEnabled`, a temporal upscaler, `motionBlurMode` `object` (and the effects of "Depth and normals" in RENDERING.md) | The opaque meshes' depth and normals, read by the outline and the ambient occlusion (see "Depth and normals" in [RENDERING_POSTPROCESS.md](RENDERING_POSTPROCESS.md)). |
| `ssao-ao`, `ssao-blur-h`, `ssao-blur-v` | `ssaoEnabled`, 3D meshes in the view | The ambient occlusion image, made before the camera's main pass, which applies it right after the opaque meshes (see [Screen-space effects](RENDERING_EFFECTS.md)). |
| `game-opaque`, `ssgi-levels-1`, `ssgi-levels-2`, `ssgi-trace`, `ssgi-temporal`, `ssgi-blur-h`, `ssgi-blur-v`, `ssgi-upsample` | `ssgiEnabled` with an intensity above 0, 3D meshes in the view | The screen-space global illumination: the main pass is split, `game-opaque` draws the sky and the opaque meshes, the bounce is computed from that picture, and the main pass applies it before the ambient occlusion and draws the rest (see [Screen-space effects](RENDERING_EFFECTS.md)). |
| `quad-velocity`, `quad-reactive` | a camera that needs the velocity image (the temporal antialiasing, the temporal upscalers, `motionBlurMode` `object`, the `motionVectors` debug view) and sprites, tiles, glyphs or quads in the world; the second only when a particle, an additive item or a `reactive` sprite asks | The 2D items' own motion written over the prepass's velocity image (cutouts only), and the reactive mask (R8) that tells the temporal passes to trust this frame at those pixels (see [UPSCALING.md](../UPSCALING.md), "Temporal antialiasing"). |
| `ssr-trace`, `ssr-copy` | `ssrEnabled` with an intensity above 0, 3D meshes in the view | The screen-space reflections: one trace over the camera's rectangle into a scratch image, one copy back (see [Screen-space effects](RENDERING_EFFECTS.md)). |
| `shafts-rays`, `shafts-add` | `sunShaftsEnabled` | The sun shafts (see [Screen-space effects](RENDERING_EFFECTS.md)). The distance and height fog is not a pass: the main pass draws it after the opaque meshes. |
| `underwater-fx`, `underwater-copy` | a perspective 3D camera under a `Water` (or whose near plane the surface crosses), and the quality's `waterDepth` on | The underwater view: one pass over the camera's rectangle into a scratch image, one copy back (see [Water in 3D](RENDERING_3D_WATER.md), "The underwater view"). A frame with no camera in the water has none of them. |
| `taa-resolve`, `taa-output` | `temporalAAEnabled`, on a camera the frame jitters (not a render target, a `CameraView` or a capture), and not while a temporal upscaler draws | The temporal antialiasing: the frame blended with the camera's history at the render size, then the result sharpened into the picture. After the sun shafts, before the depth of field (see [UPSCALING.md](../UPSCALING.md), "Temporal antialiasing"). |
| `dof-down`, `dof-gather`, `dof-composite`, `dof-copy` | `depthOfFieldEnabled` with a blur above 0 (otherwise no pass and no prepass) | The depth of field (see "Depth of field and motion blur" in [RENDERING_POSTPROCESS.md](RENDERING_POSTPROCESS.md)). |
| `motion-blur`, `motion-copy` | `motionBlurEnabled`, from the second frame of a camera (the first frame and a cut draw no blur) | The motion blur (same section of RENDERING_POSTPROCESS.md): in `motionBlurMode` `camera` from the depth alone (the first frame and a cut ask for no prepass), in `object` the gather of the per-object blur. |
| `motion-velocity`, `motion-tile-x`, `motion-tile-y` | `motionBlurEnabled` with `motionBlurMode` `object` and a velocity image | The per-object blur's blur vectors and depth, and the longest vector of each block of pixels (docs/rendering/RENDERING_POSTPROCESS.md, "Depth of field and motion blur"). `object` mode asks for the prepass with the velocity image on the first frame and after a cut too: they draw that prepass but no blur. |
| `sprite-coverage` | `outlineEnabled` in sprite mode | The 2D world drawn once more into an RGBA8 image whose alpha is how much each pixel is covered, read by the sprite outline (see [The outline](RENDERING_EFFECTS.md#the-outline)). |
| `debug-view`, `prepass-view` | `render.debug_view` is `overdraw`, `cost` or `uvDensity` (not on a `CameraView`'s image) | The camera's meshes and world quads drawn again into an image of counts (no prepass), then painted over the picture with a legend (see "Overdraw, cost and texel density" below). |
| `post` | exposure, tonemap, colour grading, vignette, chromatic aberration, lens distortion, sharpen, outline, pixelate, posterize, film grain, palette, or a colour filter in a linear scene | The final pass, one full-screen pass: pixelate (the picture is read at the block centres), lens distortion and chromatic aberration (while the picture is read), exposure, tonemap (`none` clips, `neutral`, `aces`, `agx`, `reinhard`), the encode for the display, colour grading, vignette, sharpen, outline, posterize, film grain, the flash or fade overlay, the palette (every colour becomes the nearest of a small set, with an ordered dither), a one-step (1/255) dither so smooth gradients do not band on an 8-bit screen, on an HDR output too (not under posterize or the palette), and the colour filter. |
| `hud-over-post` | the final pass ran and screen-space items exist | The HUD, drawn over the final picture in display colours: it is never exposed or tonemapped, and never glows. |
| `color-filter` | a colour filter with no `post` (or a HUD after it) | The accessibility filter over everything, the last pass. With `post` and no HUD it is part of `post`. |

After every camera's passes, when `window.renderScale`, the quality of `render.upscaler` or the dynamic resolution draws the game below the window's size, the frame
ends with the **upscale stage** ([UPSCALING.md](../UPSCALING.md)):

| Pass | When | What |
|---|---|---|
| `upscale` (inside it `upscale-stretch`, or `upscale-spatial-edge` and `upscale-spatial-sharpen`, or `upscale-resolve` and `upscale-output`, or MetalFX's own command buffer, `upscale-metalfx-prep` first, or the pass a vendor SDK (DLSS, XeSS, FSR) records) | the render size is below the output, or a temporal mode or MetalFX asks for the stage at `native` quality | Brings the picture to the window's size: the plain stretch, the spatial upscaler's two passes, the temporal upscaler's resolve and sharpen, MetalFX, or a vendor SDK. It reads the camera's prepass, velocity image and reactive mask when they exist. |
| `hud-over-upscale` | the stage ran and screen-space items exist that the post stack would not change | The HUD and the UI drawn at the window's size, so their text stays sharp. |
| `output-color-filter` | the stage ran and a colour filter is on | The accessibility colour filter over the output, after the HUD. |

## Debug views of the G-buffer and the velocity image

`render.debug_view` (see [Rendering](../RENDERING.md), "Depth and normals") also paints two images the renderer makes only for what reads them.

- **`albedo`** and **`material`** paint the thin G-buffer: the albedo of what the camera sees, or the roughness as red and the metalness
  as green; black where no opaque mesh was drawn. The renderer draws the G-buffer only while one of them is shown (or DLSS Ray
  Reconstruction reads it). A mesh with a custom or layered material shows its mesh renderer's own colour, roughness and metallic.
- **`motionVectors`** paints the motion of every pixel since the previous frame: hue = direction, brightness = length, black = still,
  grey = no object wrote a vector (the sky, blended or additive particles and sprites, skinned meshes of over 512 joints). It turns the
  velocity image on while it is shown.
- **The velocity image (M76).** When a temporal effect, the per-object motion blur or the `motionVectors` debug view reads it, the prepass
  also writes a second attachment (`RG16F`, where each pixel was in the frame before, from unjittered matrices) where the GPU can render to
  `RG16F` (`render.supports` `motionVectors`); skinned meshes, material `vertex()` displacement, instances, terrain, foliage and impostors
  move their pixels, and in a 2D game the sprites' own passes write it. Without the attachment the temporal passes rebuild the camera's own motion from the depth. See [UPSCALING.md](../UPSCALING.md).

## Overdraw, cost and texel density

Three debug views (M88) show where a frame's pixel work goes. Set one with `render.debug_view {"view":"overdraw"}` (or `"cost"`,
`"uvDensity"`; `"none"` goes back), step a frame, then take `game.screenshot`. Each camera that draws the world, 2D or 3D, draws its
meshes and world quads once more into an image of its own (`debug-view`, after the main pass), and `prepass-view` paints it over the
picture with a legend in the top left corner. No prepass is drawn for them. They are views for checking a scene, never saved, and
the game's own picture is unchanged.

- **`overdraw`**: the fragments drawn at each pixel, hidden ones included (no depth test). It counts opaque and blended meshes,
  skinned and instanced ones, and the world's sprites, tiles, text and CPU particles. The heat map runs dark blue 1, green 2,
  yellow 4, red 8 and more; black means nothing was drawn. Two stacked quads read 2.
- **`cost`**: each fragment weighted by its shading work. The unit is one fragment shaded once with no light. A mesh fragment costs
  1, plus the lights its light loop runs (the directional lights, plus the local lights of its cluster; an unlit mesh runs none),
  plus its material's extra passes (`extraPasses` of `render.material_cost`). A quad fragment costs 1. The heat map runs dark blue
  1, green 4, yellow 16, red 64 and more.
- **`uvDensity`**: the texels of the base colour texture per screen pixel, on the nearest surface (depth tested), against a target
  of 1. Blue means 1/4 or less (the texture looks blurry), green 1, red 4 or more (it shimmers and the memory is wasted).
  A magenta and grey checker marks a mesh with no texture coordinates (a glTF without `TEXCOORD_0`), plain grey a mesh with no
  texture. `MeshRenderer.uvScale` counts: a texture tiled 4 times has 4 times the density.

**What the GPU draws.** With `render.gpuDriven` the views count what the GPU scene draws, from the lists its culling left (a mesh it
culled is not counted), and mesh clusters (`render.meshClusters`) at the levels they are drawn at; `clusters` and `clusterLevels` show
which those are. With the visibility buffer (`render.clusterVisibility`) `overdraw` counts the raster of ids, the same layers as forward,
and `cost` counts a part the buffer resolves once a pixel, where it is the front-most of the resolved parts: the raster of ids shades
nothing. A render test measures two overlapping clustered meshes: the counts from the GPU equal the CPU path's pixel for pixel but for
edges, and resolving brings `cost` down where they overlap while `overdraw` stays. Nothing sways in these views: a mesh with wind
weights is drawn at rest.

**What is left out:** the layers of a `Shells` (M111; each layer is the mesh drawn again as a cutout, so a furry mesh does cost
`layers` times its fragments in the frame but the views do not count them; docs/OUTDOORS.md, "Shells"), terrain, impostor cards, meshes placed from GPU buffers, GPU particles, quads drawn from instance buffers,
built-in 2D effects and clipped quads. A custom material is drawn with the engine's vertex stage, so its `vertex()` does not run.
An alpha-clipped cutout (a leaf card, a fence) counts as a whole quad in `overdraw` and `cost`: the views run no alpha test, so the
discarded texels count too and a foliage-heavy scene reads hotter than the picture is. A card cut to its picture
(`foliage.cut_cards`, docs/BIG_WORLDS_TERRAIN.md "Cards cut to the picture") is a mesh of its own shape, so the views count only
the fragments it covers: the same leaf card, a disc in a square, reads 1 over about 60% of the square after the cut against 1
over all of it before (a render test measures the sum of the counts of a 16-vertex cut against its quad). Take the view before
and after the command to see the saving on a real scene.
A sprite with `cutBudget` is drawn as a polygon around its opaque pixels ("Sprites cut to the silhouette" below), so the 2D quads of the views
count only the fragments of that polygon; a render test measures the sum of the counts of a 16-vertex cut against the same sprite's quad.
Impostor cards are drawn as a polygon of the silhouette (`model.bake_impostor`'s `cutBudget`, docs/BIG_WORLDS_LOD.md "Impostors") but
the views skip them, so they cannot show that saving; a render test measures the polygon as an ordinary mesh against the card's quad (a
round silhouette: about half the fragments) and the renderer's `triangles` count shows which cards use the polygon.

**Precision.** The counts go into a half-float image (`RGBA16F`) with additive blending. A GPU that cannot blend half floats uses
`RGBA8` instead. There a pixel's count stops at 31: the overdraw scale stays whole, and cost shows 31 or more in the colour of 31,
between yellow and red. The density stops at 8 texels per pixel. The `counts` field of `render.debug_view`'s result reports the
format (`format`, `floatCounts`, `cap`, and a `note`). C++: `Renderer::debug_view_precision()`. `debug_view_infos()` lists every view with its name and label (the editor's View button > Viewport view menu is built from it), `debug_view_name` and `debug_view_from_name` convert between a view and its `render.debug_view` name.

## Sprites cut to the silhouette

`Sprite.cutBudget` (M111, default 0) draws a sprite as a polygon around the pixels of its picture that are not transparent, instead of a
full quad, so the GPU stops shading the transparent corners of a round or thin sprite. It is the 2D counterpart of `foliage.cut_cards`
and of the impostor cards. `0` keeps the quad; `4` to `256` is the most vertices of the polygon (a value of 1 to 3 acts as 4; a value
above 256 is a load error).

- **What it draws.** The polygon is made with the `cut_card` kernel (`fa/scene/card_cut.h`) from the alpha of the picture, for the
  sprite's `region` (the whole picture when `region` has no size). It holds every texel with alpha above 0, grown by the filtering reach (1
  texel for `pixelArt`; for a linear sprite 2 texels for each texel of the picture that one texel of the sprite's `size` covers, up to 8:
  a picture shown at a quarter of its size is cut with 8, because its mip levels read further), so the image is the same as with the quad: a render test
  compares them (at most 0.1% of the pixels of a frame differ, the polygon's edge on a software rasteriser). The vertices read the
  picture by position, so the texture coordinates, the tint, the lighting, the emission, the blend mode (alpha, additive, multiply), the
  parallax repeat and the `skew` are as with the quad. The polygon is cut into the same vertex stream as the quads, so the batches, the
  layer and the order of the draw do not change.
- **Made once.** The polygon is made on the first frame that draws the sprite and kept per picture, region, budget and margin (never per
  frame), in the renderer's asset cache, next to 1 byte per texel of the picture's alpha; at most 1024 rectangles per picture. Each
  sprite also remembers the polygon it was given, so the frames after the first do no lookup. The reach is measured against the sprite's
  `size` at one pixel per unit: a camera that zooms out or a render scale that shrinks the sprite further is not in the key, so a sprite
  shown much smaller than its `size` can lose a faint edge texel. Making a polygon takes time that grows quickly with the budget (about
  its cube at 256 vertices): it pays for a large sprite whose transparent corners cost fragments, not for a tiny one, a particle or a
  sprite with a `Parallax` repeat (every copy has the polygon's vertices). The picture is read
  again from its file (or its `.ktx2` twin, or the export's atlas) on that frame, on the main thread, so a very large picture shows a one-off
  hitch. Saving a changed picture (hot reload) makes the polygons again.
- **What keeps the quad.** `flipX`, `flipY`, `slice` (9-slice), `meshColumns` / `meshRows`, a `SpriteSkin`, `instances`, a `material`, any
  `SpriteFx` on the same entity (an effect can draw outside the picture's alpha), a `region` that is not whole pixels inside the picture, a
  sprite with no texture, a `runtime:`, `target:` or `compute:` picture, a picture whose polygon would save less than 10% of the quad,
  and a picture the renderer cannot read again (one warning in the log). A Sprite with a `Billboard` is drawn as a mesh in the 3D pipeline and ignores `cutBudget`.
  Colliders, bounds and picking use the quad.
- **A transparent region draws nothing.** A `region` (or a picture) whose texels all have alpha 0 draws no triangle at all with a
  `cutBudget`, where the quad would shade only transparent pixels. (A `region` outside the picture, or not whole pixels, keeps the quad.)
- **Seeing the saving.** The `overdraw` view counts only the polygon's fragments (`render.debug_view`, above): take it with `cutBudget` 0
  and again with a budget, and compare the counts. A polygon has more triangles than the quad's two, so a budget above what the shape
  needs only adds vertices: 8 to 32 covers most pictures.

## Sprite stacks

A `SpriteStack` (M107) draws a sheet of slices as a pseudo-3D object, like the pages of a book seen from above: a crate, a tree or a car in a
top-down or three-quarter game that turns with its entity and still looks solid. It needs no `Sprite` on the entity.

```json
{ "Transform": {"position": [40, 10, 0], "rotation": [0, 0, 35]},
  "SpriteStack": {"texture": "assets/crate.stack.png", "slices": 8, "columns": 4, "spacing": 1, "lit": true,
                  "normalMap": "assets/crate.stack_n.png"} }
```

- **The sheet.** `texture` holds `slices` equal cells, `columns` per row (0 = one row), and `ceil(slices / columns)` rows; a cell is the picture's
  width divided by the columns and its height divided by the rows (use whole pixels: a fractional cell filters into its neighbour; with `pixelArt` false every slice reads half a texel inside its cell, so the
  linear filter does not mix in the next cell, and a cell narrower than 2 texels is read whole). Cell 0 is the
  BOTTOM slice, then the cells run left to right and top to bottom. With no `texture` every slice is a solid quad of `color` (32 x 32 unless `size`
  says). A `normalMap` has the same layout and makes a lit stack shade slice by slice.
- **The lift.** Slice `k` is drawn with the entity's own matrix, lifted by `k * spacing` world units along the world's +Y (the screen's up axis for an
  upright camera), AFTER the entity's rotation and scale: a turning stack turns every slice about the base and keeps the lift upright, which is what
  gives the solid look. `spacing` 0 is one texel of the sheet in world units (`size.y` divided by the cell's height in pixels); a negative one
  stacks downwards. `pivot` places the bottom slice at the entity's position (default `[0.5, 0]`: bottom centre); `size` is one slice's world size
  (0 = the cell's pixels at one per unit). `flipX` and `flipY` mirror each slice and leave the stack where it is.
- **One item.** All the slices of a stack are the quads of ONE draw item, bottom first, so a slice above covers the one below, and the whole stack
  sorts as one: by `layer`, then by the position.y of its BASE (lower y on top), like a `Sprite`. Stacks that use the same sheet batch with each
  other and with the sprites of that picture. A perspective 2D camera sorts by the distance of the base. Ties (same layer and y) go by kind first,
  then by creation among entities of the same kind: the 2D gather adds the Sprites, then the stacks, then the shapes, tilemaps and text, so a stack
  draws above a `Sprite` of the same layer and y whichever was created first (there is no one creation-order key shared by the kinds: a
  `Sprite` and a `Shape2D` already tie that way). Give the one that must be on top a higher `layer`.
- **Light.** A `lit` stack is shaded by the `Light2D` entities and `SceneSettings.ambientLight`, each slice with the normals of its own cell, turned
  with the entity (`lightLayers` picks the lights, as for a `Sprite`). It has no emission, rim light or material: those are `Sprite` fields.
- **Camera and tags.** A stack is the same for every camera that sees it, so it is built once per frame and the other cameras copy it (as a
  `Sprite`), except a stack whose sheet is a render target's picture, which is built for each camera. A `Tint` on a parent tints it.
  `Camera.showTags` and `hideTags` apply.
- **Cost and counts.** A stack of N slices is N quads (at most 256); `stats.sprites` counts the stack once, and `stats.stacks` and
  `stats.stackSlices` (`game.render_stats`) count the stacks drawn and their quads, summed over the cameras. From 32 stacks in a camera the
  quads are built as jobs (`render.gather_stacks`, joined in the order of the stacks, so the picture does not depend on the thread count).
  The stack's `entity.bounds()` and the editor's picking cover the base slice and the top one, measured in the
  entity's turned space (a box that turns with it, a little larger than the stack's outline when it turns).
- **Motion.** The velocity image (temporal antialiasing, the temporal upscalers, the per-object motion blur) takes ONE motion for the whole
  item, the base's: every slice moves as the base did. A stack that only moves is exact; one that turns or scales between two frames has an
  error in its upper slices (they turn about their own lifted point in the history) that grows with the lift, so a fast-spinning tall stack
  may ghost a little under the temporal effects.

## Voxel volumes

A `VoxelVolume` (M107) draws a grid of cubes, from a `*.voxel.json` document or from its own `voxels`, and a game can dig into it at run
time (`voxel_volume_set`, `_box`, `_sphere`; the cells and the meshing are in `fa/scene/voxel_volume.h`). The renderer draws its chunks with
the same pipeline as a `MeshRenderer`, so a volume is lit, shadowed (`castShadows`), culled, sorted and batched like any mesh, with nothing
backend-specific in it.

- **One mesh per chunk.** A volume is cut into 32 x 32 x 32 cell chunks; each chunk with triangles is one mesh at the entity's matrix (the
  entity's transform moves, turns and scales the whole volume). A chunk is uploaded to the GPU the first time it is drawn and again only when
  its mesh was replaced (`VoxelChunkMesh::version`): a dig re-uploads the chunks it changed, and the neighbours that read the changed cells
  (one cell around for blocks, three for `smooth`), not the volume. A frame with no edit makes and uploads nothing. The meshes of an entity
  that is destroyed, hidden or has no more cells are freed at the next frame. A world that is no longer drawn keeps its chunk meshes on the
  GPU until 600 full builds of another world have passed (`kVoxelForeignGraceBuilds`), and keeps them indefinitely if nothing else builds. `Renderer::voxel_uploads()` counts the uploads and
  `voxel_meshes()` the chunk meshes held.
- **Colour and material.** Every cell is a palette index. The renderer makes three 16 x 16 pictures from the volume's palette, read at the
  centre of a texel with a nearest filter (no mip, so no neighbour colour bleeds in): the base colour (palette colour, its alpha times one
  minus the entry's `transparency`), roughness and metalness (the entry's `roughness` and `metalness`, in the glTF layout) and the emission
  (the colour times the entry's `emissive`). They are made again only when the palette or a material changes. The baked ambient occlusion of
  the corners is in the vertex colours. A volume has no lightmap and takes no part in baked or probe GI (`lightmapScale` 0, no GI contribution).
- **Transparent colours.** A palette entry with `transparency` above 0 (or a colour alpha below 255) is drawn blended. Blending is decided per
  mesh, so its triangles are taken out of the chunk into a second mesh of the same chunk that blends and does not cast a shadow; the opaque ones
  stay in the first. A blended piece sorts by the distance from the camera to the middle of its own chunk, so two blended chunks of one volume
  draw far one first like any two blended meshes (blended meshes are sorted whole, not per triangle: inside one chunk the order is the mesh's).
- **Level of detail.** With `lodDistances` the mesher makes, in the same job as the chunk, one coarser mesh per distance (2 x 2 x 2 cells
  merged into one, then 4 x 4 x 4...), and the renderer picks the level like `MeshRenderer.lods` does, from the distance of the camera to the volume's
  box (the box of its cells in world space, 0 while the camera is inside it): every chunk of a volume has the same distance, so the whole
  volume is at one level, one that stays the finest while you stand in a big volume, and two chunks never meet at different resolutions
  (no seams, no cross-fade: the switch is hard). A level without triangles is drawn as the next finer one that has some. The price is on the edit
  side: a chunk reads a margin of `2^n` cells around it (`3 * 2^n` for `smooth`, n = the number of distances), so a dig near a chunk border
  re-meshes its neighbours too, and the coarse levels are uploaded only when a camera first reaches their distance. The chunks are not
  members of the entity's `LodGroup`: a volume that is the child of a `LodGroup` gets only its last chunk linked, so do not put one there.
  The first frame that crosses a distance uploads that level's meshes to the GPU (the mesher made them with the chunk) for every chunk of the
  volume at once, which can be a hitch on a big volume: a level that is never reached costs nothing, and the next crossings of the same level
  cost nothing until a dig changes a chunk. A game
  that moves fast across a big volume can look at the far level once at load (a camera there for a frame) to pay for it then.
  One Renderer can draw several worlds in turn (the editor's scene and a preview): the uploaded chunks are kept per world, so drawing one world
  never frees another's. Chunks of a world that is not drawn any more are freed after 600 whole-world builds of the other worlds without it.
- **Who updates the volume.** One owner meshes a volume: `voxel_volume_update` called by the simulation's fixed step (what a game with
  dig scripts gets). A volume nobody calls it for is built by the renderer (and by the physics) with `voxel_volume_ensure_built`, which does
  nothing while `voxel_volume_update` keeps being called for that volume, so a picture and a collider do not depend on the frame rate.
  The Engine also calls it once per frame in the editor's edit mode (paused, no fixed step, where a command edits the volume), so that
  an edit shows there; that is not simulation. A game paused with `game.pause` is not that case: an edit made while it is paused shows
  from the next step on, whatever number of frames is drawn meanwhile. A volume the Engine updated is never built by the renderer
  again, however many frames are drawn between two steps.
  A driven volume none of whose chunks was adopted yet is built by the renderer too: the first update after a load only starts the
  jobs and the next adopts them, so the first frame after a load (or a single capture frame) draws the volume instead of an empty one. That build takes up to
  `kVoxelVolumeChunksPerUpdate` chunks of a big volume and waits for them; the rest appear over the next steps (or frames, while paused). After a big edit
  `voxel_volume_update` waits for the jobs of the previous update on the main thread (docs in `voxel_volume.h`, "The adopt hitch").

Collision is in the physics page: a volume with `collision` is a static triangle mesh made of the box cover of its chunks, one piece (with its
own BVH) per chunk, with only the faces that show; a dig makes the pieces of the chunks it touched again and wakes the sleeping bodies near
them, not the ones elsewhere on the volume. The cost is the boxes of the touched chunks: one radius-6 dig into a 256 x 64 x 256 volume (128 chunks, 0.25 m cells) took about 4 to 15 ms to mesh and make the colliders of the 1 to 4 chunks it touched (`-O1` debug build, Apple M-series; a first step, all 128 chunks, 217 ms). There is no cap on the number of chunks of a
volume (a first build costs all of them, once); `kVoxelBoxCoverMaxBoxes` caps the boxes of one chunk. A `Terrain3D` with `collision` on the same
entity takes the collider and the volume does not collide (a warning says it). Details: the `VoxelVolume` entry of `docs.components`.
