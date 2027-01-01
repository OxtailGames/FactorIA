# Architecture: the grid of lights in world space

The index of the pages is [ARCHITECTURE.md](ARCHITECTURE.md).

The clusters of the rasterizer (`engine/render/src/light_clusters.h`) belong to a camera's frustum. A ray that leaves the
picture needs the lights of a point anywhere in the world, so the ray traced effects have a second structure: a grid of the
world around no camera in particular (M125). It holds the point, spot and area lights by their real reach, the meshes that
glow, and the directional lights apart. A hit asks it two things: the short list of lights that reach the point, and one
light chosen at random with a known probability.

| File (`engine/render/`) | What it is |
|---|---|
| `src/light_grid.h`, `.cpp` | the grid on the CPU: `LightGrid`, the structs the GPU reads, `lookup` and `pick` |
| `src/light_grid_scene.h`, `.cpp` | `LightGridScene`: the four storage buffers and their upload |
| `src/renderer_light_grid.cpp` | what fills it each frame |
| `shaders/rt/rt_light_grid.hlsli`, `.msli` | the same lookup and pick for HLSL and MSL |
| `tests/light_grid_tests.cpp` | brute force against the grid, the probabilities, Metal against the C++ |

No kernel binds it yet: the includes and the buffers are what a kernel takes.

## Levels and cells

There are 15 levels; level `l` has cubic cells of side `2^(l-2)` units, 0.25 to 4096. A light lives in ONE level, the
first whose side is at least its radius, and is listed in every cell of that level its sphere touches (about 27 at most). Far
from the origin, where floats are coarse, the sphere is listed with a wider margin and the level follows the radius plus
that margin, so a small light never takes thousands of small cells. So a point looks at one cell per level in use, and no light is found twice. Cells are sparse: a hash table of the cells some
light reaches (linear probing; `maxProbe` bounds the search). With more than 8192 local lights each takes the next level
up, which keeps the number of cells down.

A light whose radius passes 4096 goes to one list every point reads (the "global" list). Directional lights are the first
`directionalCount` lights of the light buffer and are in no cell. The radius is `Light.range` (an area light adds the size
of its surface), with a small margin so that a point on the border is never missed to rounding.

**Floating origin.** The grid holds positions of the renderer's space. Before a position is quantised the origin modulo
4096 is added to it (`RtGridParams.anchor`), so the cells stay where they are in the world when the origin moves and a
point gets the same lights.

## A cell's list and the random choice

A cell holds an entry for EVERY light that reaches it: the lamps first, then the emitters, each sorted by what the light
can contribute there (its luminance times the falloff, measured from the cell; an emitter by power over distance squared),
ties by entity id. The first 32 are the cell's short list (`count`); the rest are counted as dropped (`lightGridDropped`)
and are still chosen by `pick` (`total`). Each entry carries the cumulative probability inside its cell. No lamp weighs
less than 1/64 of the heaviest lamp and no emitter less than 1/64 of the heaviest light, so every light that can reach the
point has a probability above zero: an estimator that divides by it stays unbiased when a cell is full. Since the lamps
come first, the shaders can also choose among them alone (`rt_light_grid_pick_found` with `lamps`): the hits that sample
no emitter spend no ray on one.

`pick(point, u)` takes one `u` in [0, 1): it chooses a cell (one per level, plus the global list) by the cells' weights,
then binary-searches the cell's entries with what is left of `u`. The pdf it returns is the product of the two. Directional
lights are not in it: a caller treats them one by one.

## Emissive meshes

A mesh part that glows is a light of type `Emitter`: at most 1024 triangles (`kLightGridTrianglesPerEmitter`, every
primitive mesh fits), placed with the instance's transform. A part with more is picked at even steps of cumulative area
and is not `whole` (`EmitterGeometry::whole`): the renderer leaves it out of the grid. The path tracer weighs a point it
samples on an emitter against the same point found by a bounce, so it needs the chance of EVERY point of the surface;
what the grid does not hold whole is lit by bouncing alone. Its radiance is what the lit
shader emits, `MeshRenderer.emissive` plus the glTF `emissiveFactor`, times `emissiveStrength`, the factor times the
AVERAGE of the emissive texture (its smallest mip; a picture without mips, or a KTX2 file of one level, is averaged when
it is loaded). It reaches as far as `sqrt(luminance * area * 256 / pi)` past its own
size. The triangles of a part are picked only while ray tracing is on: a model file's when it is loaded, those of a mesh
made at run time (`mesh.create`, a voxel chunk) the first time it glows with the path tracer drawing after each change.
Only the path tracer samples emitters, so only while it draws are the glows gathered, placed and uploaded.

A hit on an instance counts as a hit on a light only when every glow the instance made is in the grid
(`GridGlow::made`): where the caps keep some colours of a voxel chunk and leave others, the bounces alone light it.

A chunk of a voxel volume is told triangle by triangle instead: its emission texture is the whole palette, so what glows
is what the palette entries its triangles read give off (the colour times the material's `emissive`; a smooth triangle
takes the mean of its three corners). Its triangles are grouped by that colour, each group a light of its own (at most 8
per part: past it the dimmest become one, of their mean by area), and a chunk with no glowing entry adds nothing. A chunk
drawn by a `MeshRenderer` whose own `emissive` is not black is left out: the triangles no entry lights give off that
colour and are in no group.

What the grid does not see, so it lights nothing through it:

- meshes outside the ray tracing scene (water, terrain, shells, crowds, geometry caches, impostors, materials that draw
  from buffers), parts a skeleton or morph targets deform, and parts of more than 1024 triangles;
- what a custom material's shader emits on its own;
- a texture an export packed into an atlas, and a float (HDR or EXR) image, count as white. So does a KTX2 file of one
  level too large for `importLimits` to be read back a second time.

Cookies and IES profiles are not in the structs: a light in the grid has its plain shape.

## When it is built, and what it costs

Only the job whose meshes are the ray tracing scene's fills it, right after `RtScene::collect`. With no effect tracing
nothing is gathered, built, allocated or copied, and the six `lightGrid*` numbers of `game.render_stats` are 0. Each frame
the renderer gathers the lights and the glowing parts (the part, its transform, what it emits and which version of its
triangles it has) and hashes them: when nothing moved or changed, no triangle is transformed, nothing is built or uploaded
and nothing is allocated, so the cost follows the number of lights and parts, not of triangles. When something did, the
WHOLE grid is rebuilt (there is no update in place) and the four buffers are copied through staging buffers in the
`rt-accel` pass. The caps on emissive parts and triangles are applied before any of that work. Past 16,384 lights the
camera decides which stay: it moving fills the grid again, and only a different choice rebuilds and uploads it.

Grid build alone on an Apple M5, `clang -O2`, lights in a city-like layout, all of them moved every frame:

| Lights | Moved | Unchanged | Buffers |
|---|---|---|---|
| 10 | 0.004 ms | | |
| 1,000 | 0.30 to 0.37 ms | 0.05 ms | 0.7 MB |
| 10,000 | 2.8 ms | 0.5 ms | 2.5 MB |

The whole gathering of a frame on the main thread (the grid build included) with 1,000 lights and 500 emissive parts, the
renderer's grid files at `-O2` (measured when a part kept 64 triangles and the grid 16,384 in all):

| Emissive parts | All of them moved | Unchanged, or only the camera turned | Buffers |
|---|---|---|---|
| 500 cubes (6,000 triangles) | 0.66 ms | 0.05 ms | 0.9 MB |
| 500 spheres (256 kept: 16,384 triangles) | 0.97 ms | 0.05 ms | 1.3 MB |

## Limits

16,384 point, spot, area and emissive lights (past that the ones nearest to the camera stay), 1,024 emissive parts (each
colour of a voxel chunk is one) and 65,536 of their triangles (the nearest stay; a voxel chunk goes in with all of its
colours or with none), and 64 directional lights (those with the
lowest entity ids stay: they have no distance). A light with a NaN or infinite value, a range of 0 or less, or a position
past 1e7 units is refused.
`game.render_stats` counts what was left out (`lightGridOverCap`, `lightGridRefused`).

## Using it from a kernel

Bind the four buffers as structured buffers of `RtGridLight` (112 bytes), `RtGridTriangle` (48), `RtGridCell` (32) and
`RtGridEntry` (8), pass `LightGridScene::params()` (64 bytes) as constants, include the shader file and call
`rt_light_grid_pick`, or `rt_light_grid_cells` and walk `[first, first + count)` of each found cell. On Metal the storage
buffers take the slots 8 and up. The three implementations (C++, HLSL, MSL) change together; a test compares the field
names, and on Metal another compares the answers of the kernel with the C++ ones point by point.

`params()` are the constants of the last upload that was complete, which is what the buffers hold. Before the first one,
and after a buffer could not be made (warned once, tried again every frame), they are all zero: no light, so a kernel takes
its fallback.
