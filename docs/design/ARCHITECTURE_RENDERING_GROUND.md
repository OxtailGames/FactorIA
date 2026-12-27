# Rendering: the ground texture

`Terrain.groundTexture` composes a terrain's layers, the roads and the ground decals into pages of a virtual texture and
lets the terrain read them. What a user sets is in [RENDERING_GROUND.md](../rendering/RENDERING_GROUND.md). The pages,
their table and their cache are those of [the virtual textures](ARCHITECTURE_RENDERING_VIRTUAL.md) (`VirtualCache`).

| File (`engine/render/`) | What |
| --- | --- |
| `src/renderer_ground.{h,cpp}` | `GroundTextures`: what to compose, which pages, what changed, the atlases. |
| `shaders/ground.glsl` | The programs that draw a page: `layers`, `mesh` (roads), `decal`. |
| `shaders/terrain.glsl` (`fa_t_ground`) | The terrain reading the pages. |
| `shaders/mesh_common.glsl` (`fa_ground_blend`) | `MeshRenderer.groundBlend`. |

## A camera job

1. `gather_ground` takes the meshes and decals marked `inGroundTexture` that lie over a terrain with a ground texture out
   of what the job draws. So shadow maps and rays do not see them either. The terrain itself is not in the ray tracing
   acceleration structure, with or without this.
2. `add`, per terrain, marks the pages something changed under: the dirty rectangles of the heights and the splat maps, a
   hash of the layers' pictures and values (a streamed picture that sharpens changes it), and each road part or decal by
   its key and hash, both where it was and where it is.
3. `compose` picks the pages, draws the new ones and then the changed resident ones in place, coarse to fine: the old
   picture shows until then. At most 16 pages a frame (a capture composes all it needs); the coarsest page of a terrain
   goes in whatever the budget says, so there is never a hole.
4. `append` writes the page table and a record of six texels per terrain at the end of the light data texture.

A record is kept per world, camera tags (`showTags` / `hideTags`) and terrain entity, and dropped after 120 frames
unused. Pages are placed in the terrain's own space, so streamed cells and the floating origin move nothing. A mesh with
levels of detail is not composed: two cameras would compose different pages under it.

## Which pages

On the CPU, on every backend (there is no feedback pass to wait for). Per terrain a quadtree from its coarsest page: a
page in the frustum is split while one of its texels covers more than a pixel at its closest point, the one whose texels
cover the most pixels first. A page's box has the height range of the terrain's tiles under it (`TerrainTileBounds`):
with the range of the whole terrain every page looked close. The views of a frame ask for at most seven eighths of the
atlases together, so a view that needs more gets coarser pages evenly.

## The atlases

Two RGBA8 atlases of pages of 128 texels with a border of 4, at most 16 x 16 pages (fewer where textures are smaller;
refused under 4 x 4, `render.supports` row `groundTexture`), 56.8 MB at 16 x 16:

| Atlas | Size | Holds |
| --- | --- | --- |
| first | 4352 x 2176, two halves | colour + height (high byte); normal x and z, roughness, height (low byte) |
| second | 2176 x 2176 | metalness, occlusion, how much a road or a decal covers |

They are not block compressed: the engine composes with draws, so compressing on the GPU would need a compute encoder
and a copy, and a read back to encode on the CPU would cost more than the memory saved (a page is 222 KB, about 56 KB
in BC7).

## Shading

The terrain's fragment program already reads the 16 texture units WebGL2 guarantees. The atlases are bound where the
standard surface has its albedo and metallic/roughness maps (`FA_STD_UV` reads one texel of them there, or every pixel
would fetch all over an atlas), and the page table is in the light data texture, which the program reads anyway. The
layer arrays stay bound for the close view.

The level is picked from the shorter side of the pixel's footprint (at most 16 times anisotropy) and two levels are
blended. Where the finest level is magnified, the layers are blended per pixel again and faded in over one level. Where a
road or a decal covers the point the pages stay: the layers must not show through.

`groundBlend` reads the ground from the atlas bound in the place of the mesh's emissive map (no unit is free in the lit
programs, so a mesh with an emissive map does not blend) with eight `texelFetch` (bilinear by hand, one level) and fades
colour, normal and roughness by the point's height over the stored ground height. It is one out-of-line call in Metal.

The terrain's layers have albedo, normal, `tileSize`, roughness, metalness and normal scale: there are no slope or height
rules, tint, occlusion, displacement or parallax of layers to compose.

## Measured

Apple M5 (MacBook Air), Metal, 1920 x 1080, a `-O1` build; frame time with a read back every frame, two rounds. A 512 m
terrain at 32 texels a metre with 8 layers, a road of 40 meshes and 50 decals:

| View | Off | On |
| --- | --- | --- |
| near the ground | 8.2 - 8.7 ms | 8.5 - 8.6 ms |
| 40 m up | 11.7 ms | 11.5 ms |
| 120 m up | 13.5 - 13.7 ms | 13.5 - 13.6 ms |

One draw fewer, 56.8 MB more. On the main thread the selection and the recording of the draws take 0.03 ms in a still
frame, 0.1 ms (median) and 0.75 ms (worst) in a frame that composes. Metal has no GPU timer here, so the GPU time alone
is not known.
