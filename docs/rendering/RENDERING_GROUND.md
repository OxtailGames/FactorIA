# Ground texture

A terrain blends its layers in every pixel of every frame, and each road or decal on it is drawn on top again. With
`Terrain.groundTexture` `"on"` all of that is composed once into pages of a large texture, and the terrain reads it with
one lookup. Lit 3D only. It is `"off"` by default, and an off terrain draws and costs what it did before.

```json
"Terrain": { "heightmap": "assets/hills.png", "groundTexture": "on", "groundTexelsPerMetre": 32 }
```

## What is composed

| What | How |
| --- | --- |
| The terrain's layers | Always: albedo, normal, roughness and metalness, with their `tileSize` and splat weights. |
| Roads, paths, painted patches | `MeshRenderer.inGroundTexture`, `SplineMesh.inGroundTexture`, `SplineJunction.inGroundTexture`. |
| Static marks | `Decal.inGroundTexture`. |

A mesh marked this way is seen from above and painted into the ground instead of drawn: it has no height of its own,
casts no shadow and rays do not see it. Meant for flat things that follow the terrain. It is composed when the centre of
its bounds is over (or under) a terrain with a ground texture, and what sticks out past every such terrain is not drawn,
so cut a long road where the ground ends. Within a terrain's composed meshes, the order is by entity; decals go on top in
their `sortOrder`.

These are drawn by themselves, as before, even when marked: a mesh that is unlit, glows, is blended, is skinned, has
levels of detail (its own, or those of a `LodGroup` above it), a custom material or a virtual texture, and a mesh or
decal over no terrain with a ground texture.
A ground decal paints only the ground: it no longer projects onto other meshes, and `layers` is not read.

## Resolution and close views

`groundTexelsPerMetre` (32 by default, about 3 cm a texel) is the finest the composed texture gets. A 1080p camera with
a 60 degree field of view has pixels of that size about 29 m away, so farther than that the pages hold all the detail
there is to see. A view that needs more pages than the atlases hold gets coarser ones where
their texels cover the fewest pixels. Closer, where one texel would cover more than one pixel, the layers are blended per pixel again, faded
in over one mip level, so there is no visible step. Composed roads and decals stay as composed (at most as sharp as the
texels): raise the value for sharper marks, or leave a road as a mesh if it must be crisp underfoot.

A terrain's texture has at most 16384 texels a side, so a terrain longer than 512 m gets fewer texels per metre than
asked (2 km: 8).

## Meshes that blend into the ground

`MeshRenderer.groundBlend` (metres, 0 = off) fades the colour, normal and roughness of a mesh standing on such a terrain
into the ground's over that height above it: a rock or the foot of a wall meets the ground without a hard edge. The mesh
is drawn as usual, after the ground is read once more per pixel. Not for a mesh with a custom material, blending or an
emissive texture.

## Pages, changes and cost

The texture is cut into pages of 128 texels. The engine picks the pages each camera needs from its view and distance,
draws at most 16 of them a frame (the coarsest one always, so there is never a hole) and keeps the most recently used in
two atlases of 57 MB together, shared by every terrain. A page not made yet is shown from a coarser one for a few
frames. `engine.capture` and `play.snapshot` compose everything they need first, so a picture is always complete.

Sculpting, painting, holes, a changed layer picture, a moved road or decal, and a streamed texture that sharpens redraw
only the pages they touch; the old page stays until the new one is drawn. A still view draws nothing. Cameras with
different `showTags` / `hideTags` keep pages of their own.

`game.render_stats` reports `groundPages` (in the atlases), `groundPagesComposed` (drawn in the last frame) and
`groundBytes`. The debug view `virtualPages` (`render.debug_view`) colours the ground by the level of the page each pixel
reads, with the page edges in black; where it keeps its own colours, the layers are blended per pixel.

It is not faster by itself: with 8 layers, a road and 50 decals on a 512 m terrain (1080p, Apple M5) a frame took the
same time on and off, with one draw fewer and 57 MB more. Measure your own scene with `perf.measure` before keeping it on
for speed.
