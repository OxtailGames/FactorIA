# Rendering, what a ray hit can read

What a kernel needs to shade a hit with the surface's own data: the textures of every material by number (this
section), the triangle's vertices, a record per traced instance and the shared include that puts them together.
The acceleration structures and the 128-byte record are in [ARCHITECTURE_RT_SCENE.md](ARCHITECTURE_RT_SCENE.md);
the kernels and how they are compiled in [ARCHITECTURE_RENDERING_RAYTRACING.md](ARCHITECTURE_RENDERING_RAYTRACING.md).

## The texture table

A ray can hit any material of the scene, so a kernel cannot have its textures bound one by one: it indexes a table
of every 2D colour texture by a number the CPU wrote for the instance. The device interface (`gpu/device.h`):

- `Device::texture_table_supported(why)`: whether a compute kernel can do that here; `why` is a sentence for the
  player. `Device::texture_table_index(view)`: the number of a sampled view, the same for as long as the view lives;
  `kNoBindlessIndex` when there is no table or it is full.
- `ShaderDesc::usesTextureTable`: the kernel indexes the table. `make_shader` fails such a shader on a device without
  it, so the caller asks `texture_table_supported` first and shades with flat colours otherwise.
- `CommandList::use_texture_table(views)`: the views the next dispatches may sample, in the compute pass after
  `set_pipeline`. A view whose number is used but that is not in the list is not resident (Metal) or may be in the
  wrong layout (D3D12, Vulkan).

A number is never given to another view while a frame in flight may still read it, and a destroyed view's number is
not used by the renderer again: the records are written every frame from each texture's current view, so hot reload
and streaming need nothing else.

### D3D12 and Vulkan

The bindless table of the backends (32768 sampled images, [ARCHITECTURE_RENDERING_GPU.md](ARCHITECTURE_RENDERING_GPU.md),
"Queues, tokens, threads and bindless"): D3D12 an unbounded SRV range in `space1` of every root signature, Vulkan set 2
of every pipeline layout. A kernel declares `Texture2D<float4> fa_textures[] : register(t0, space1)` (set 2 for SPIR-V)
and indexes it through `NonUniformResourceIndex`. Vulkan also needs `shaderSampledImageArrayNonUniformIndexing`,
which the device enables where the GPU offers it; without it `texture_table_supported` is false.
`use_texture_table` records the barriers that put the listed images in the layout a compute kernel reads.

### Metal

sokol has no bindless textures, so the choice was measured against what it can bind. Result (M125 spike):

- **Argument buffers (chosen).** The table is a plain buffer of `MTLResourceID`, one per slot, bound by hand at
  `buffer(24)` (`gpu::kMslTextureTableIndex`, above the slots sokol uses: 0 to 7 uniform blocks, 8 to 23 storage
  buffers) on the compute encoder sokol already has open, the same way the acceleration structure is bound
  (`metal_accel_apple.mm`). The kernel declares `struct FaTexture { texture2d<float> t; };` and
  `device const FaTexture* table [[buffer(24)]]`. It works beside sokol's own bindings: the test
  `texture_table_metal_tests.cpp` dispatches a sokol kernel with sokol's storage buffers and uniforms plus the table.
  `use_texture_table` calls `useResource` for the listed textures, since no binding names them.
- **Texture arrays (rejected).** Every texture would need one size and format, and binding them one by one is limited
  to 128 per stage by Metal and 32 views by sokol.
- **Samplers** are `constexpr sampler` in the MSL: sokol refuses a sampler that no view is paired with.
- **Frames in flight.** sokol's command buffers retain nothing, so the table keeps one buffer per frame in flight,
  and an outgrown buffer or a freed slot rests three commits (`metal_texture_table_apple.mm`).
- **A GPU without argument buffers tier 2** (or an OS before macOS 13 / iOS 16, which gave textures a
  `gpuResourceID`) has no table: `texture_table_supported` is false with that reason and hits are shaded with flat
  colours, as before. Every Apple silicon Mac has tier 2.

## The geometry a hit reads

`RtScene::set_surfaces(true)` (off by default; off there is no buffer and no copy; the renderer turns it on in a frame that traces when
`rayTracing.surfaces` is `full`, the device has the texture table and the `_full` kernels have code for the backend) makes the scene keep, for the parts of its TLAS, a copy of their geometry in one
storage buffer of 32-bit words (`rt_surfaces.h`):

- the vertices as the mesh has them (13 words each: position, normal, UV, tangent, colour), the indices of the part and
  its second UVs when it has them;
- for a skinned or morphed instance, what its BLAS is built from, copied every frame after the skinning dispatches: the
  deformed position, normal and tangent of every vertex, 10 words (the position alone when a storage view of this
  GPU cannot see the larger buffer: that part is then shaded with its face normal and no normal map);
- one block for every part and instance that reads the same bytes of the same mesh buffer.

A part that leaves the TLAS gives its room back that frame. The buffer starts at 256 KiB and is made again, twice as big,
when what the frame traces does not fit; it never passes 512 MiB or the device's storage buffer range. What does not fit
is traced all the same and shaded with its flat colours, with one warning. The mesh buffers gain `copySrc` only while ray
tracing is on.

The other choice was to reach the mesh buffers themselves through a second bindless table. It takes no memory, but needs a
table of buffers beside the one of textures on three backends. What the copy takes, measured on larkspur-lodge (41,696
vertices and 39,822 indices in its 77 models, no second UVs): 1.32 MiB for its ground floor (42 models), 0.65 MiB
upstairs, 0.42 MiB for the cellar and 2.22 MiB for all 77 models at once.

## The surface record

Beside the 128 bytes of `RtInstanceRecord` (which keep their layout, so a kernel that only needs them is as it was) a
second buffer has one `RtSurfaceRecord` of 96 bytes per instance, at the same index (`rt_records.h`): where its geometry
is in the buffer above, the slots of its base colour, normal, metal-rough, emissive and occlusion textures in the texture
table (slot + 1; 0 = none), the UV scale, the alpha cutoff, the normal and occlusion strengths, the share of the emission
the emissive texture multiplies, and the sampler and colour-space bits. A record of zeros is a flat surface.

The textures and factors are the ones the mesh draw uses: the renderer's override before the model's own, none for the
error material, and no texture slot at all on a device without the texture table. A custom material is opaque to a hit
except with `alphaMode` "clip", which is tested against half: what its shader does is not known to the alpha test (its `surface()` runs
afterwards where reflections and per-pixel GI hit it, ARCHITECTURE_RT_SCENE.md, "Custom materials at a hit").

A texture that gets no number (the table is full) leaves its factor alone, with one warning; a device without the table
(no descriptor indexing, or a runtime that refuses it) warns once when something turns the surfaces on, and
`render.supports` answers false for `raytracingTextures`. No frame fails for it. The probe comparison replaces a texture's
image while a frame that samples it has just been submitted: that frame keeps the old picture and the next has the new.

A kernel's views of these buffers carry the size of the element its HLSL declares (`ViewDesc::storageBuffer.structureStride`:
128 for the instance records, 96 for the surface records, 4 for the geometry). Direct3D 12 makes a raw view without it,
which a `StructuredBuffer` cannot read; Metal and Vulkan do not look at it.

## load_surface

`shaders/rt/rt_surface.hlsli` and its twin `rt_surface.msli` put the above together. A kernel traces with
`rt_trace_hit` (or fills an `RtHit` from a query of its own: origin, direction, distance, instance custom index,
primitive and barycentrics) and calls `load_surface(hit, cone)`, which returns an `RtSurfaceFull`:

- position, face normal, shading normal, tangent and bitangent in world space. Normals go with the cofactor matrix of
  the instance's axes, so a non-uniform scale does not skew them and a mirrored instance is not turned inside out. The
  two normals point to the side the ray came from; `front` says whether that is the side the mesh calls its front;
- the UVs (the first ones with the material's scale applied), the vertex colour;
- albedo, alpha and the alpha cutoff (the kernel does the test), roughness, metalness, emission and occlusion: the
  record's factors times the textures, as the mesh shader combines them; `unlit`;
- the level of detail it sampled at, the distance and the record's index.

Without geometry for the instance (a record of zeros, an index out of range) `full` is false and the surface is the flat
one of the 128-byte record, facing the ray. The shading normal is kept on the side of the triangle the ray came from;
ray offsets use the face normal. The kernel declares nothing for this: the include
declares the bindings written at its top (the MSL takes the buffers and the table as arguments). Binding the textures is
`use_texture_table(RtSurfaces::texture_views())`, and the Vulkan and D3D12 versions also bind four samplers (linear
repeat, nearest repeat, linear clamp, nearest clamp).

## The mip level

A hit has no screen derivatives, so the level comes from the ray's cone: its width `w` at the origin and how much it
grows per unit of distance, `s` (an angle in radians, for the small ones). For a camera ray `w` is 0 and `s` the angle of
one pixel. With `A_uv` twice the area of the triangle in UV space (after the material's scale), `A_world` twice its area
in the world, `n` its face normal and `d` the ray's direction:

    lod = 0.5 * log2(A_uv / A_world) + log2((w + s * t) / max(|n . d|, 1/16))
    level of a texture of W x H texels = clamp(lod + 0.5 * log2(W * H), 0, 16)

The floor of `|n . d|` keeps a ray that grazes the triangle from reading the smallest level. Sampling is trilinear
(nearest for a material that asks for nearest filtering), without anisotropy.

## The kernels that use it

Each kernel that traces has a twin `<name>_full`, the same source compiled with `FA_RT_SURFACES` (`rt_ao`, `rt_shadow`,
`rt_shadow_local`, `rt_reflect`, `rt_refract`, `rt_gi`, `rt_gi_pixel`, `rt_pathtrace`). `RtEffect` (and `RtGiProbes`) run
the twin when `RtScene::surfaces().readable()`, with the records, the two buffers and the texture table bound; a backend
whose driver refuses the twin keeps the flat kernel and says so once. So `surfaces: flat` costs exactly what the kernels
cost before, and a flat kernel declares none of the new bindings. (The deltas of
normals and tangents of morphed meshes stay in memory under either setting while the scene is traced, up to 24 bytes per vertex
and target, so that switching to `full` reloads nothing.) When a buffer of the surfaces cannot be made, `readable()` is false from
then on and the flat kernels run, until the surfaces are switched off and on. `rt_bake` (the GPU lightmap bake) has no twin.

- **One query site.** Apple's GPU compiler service fails on a kernel with a second `intersection_query` of other parameters,
  so each MSL kernel keeps its one: the alpha test is a loop over the candidates of that query (`RT_ALPHA_PROCEED`).
- **Alpha.** A candidate of a part that is not opaque is committed when `albedo.a * vertex alpha * texture alpha` reaches the
  cutoff (`rt_alpha_passes`, which reads only what that needs). A ray tests at most `kRtMaxCandidates` (64) candidates and
  commits the next as solid: a count, so the picture does not depend on the GPU's speed. Its mip level uses a spread of at most
  `kRtAlphaSpread` (0.01 rad): a wide bounced ray would read a level whose averaged alpha is under the cutoff and a far
  canopy would vanish.
- **Cones** (`rt_cone.hlsli`, `.msli`). A kernel starts from the cone of the pixel (width 0 at the eye, the angle of a pixel
  as spread), carries the width along the path and widens the spread at each bounce: a glossy one by a share of the
  roughness squared, a diffuse one by `kRtDiffuseSpread` (0.2 rad; 0.1 in the path tracer).
- **Shadows of cutouts.** With surfaces the shadow rays test them, so `RtSceneStats::untracedCasters` does not count them
  and the lit pass does not take the cascade beside the ray for them ([ARCHITECTURE_RT_EFFECTS.md](ARCHITECTURE_RT_EFFECTS.md),
  "No caster loses its shadow").
- **Skinned normals** (`rt_skin.glsl`, twin `rt_skin_frame` in `rt_skin.h`): the normal goes with the cofactor of the blended
  3x3 times the sign of its determinant, not normalized per vertex, as the vertex shader does it.

## The light at a hit

The `_full` kernels that shade hits (`rt_reflect`, `rt_refract`, `rt_gi`, `rt_gi_pixel`, `rt_pathtrace`) are compiled with
`FA_RT_SCENE_LIGHT` too (`rt_scene_light.hlsli` / `.msli`, C++ `rt_scene_light.h`). What a player sees of it is in
[RAY_TRACING_HITS.md](../RAY_TRACING_HITS.md). The flat kernels declare none of it.

- **Bindings** (`RtSceneLight::declare`): the four buffers of the world light grid ([ARCHITECTURE_LIGHT_GRID.md](ARCHITECTURE_LIGHT_GRID.md)),
  the light atlas (cookies, IES) and the probe atlas (the sky's entry and the GI probes), read with a bilinear load of the shader's own
  (no sampler), and one constants block (`RtSceneLightParams`: the grid's numbers, the sky's tile, the camera's fog, up to four
  realtime GI grids). `rt_scene_light_of` (`renderer_draw.cpp`) fills it for the camera; `renderer_light_grid.cpp` asks the atlas for
  the cookie and IES tiles of the grid's lights, only while rays shade full surfaces.
- **Lights** (`rt_scene_direct`): the emitters are not lights here (a cell lists them after its lamps and tells how many). With
  at most `lightRays` lights on the point, one shadow ray each; else each ray resamples one among
  four picks among the grid's lamps and the directional lights by what it gives unshadowed, and divides by that probability. The formulas are the
  raster's (`light_loop.glsl`). The random state is a hash of the hit's position and the frame, so it needs no pixel.
- **Emitters** (`pt_emitters`, path tracer only): one point of one emitter, resampled the same way, then a ray that must find that
  surface first, whose own emission is what counts. A bounce that finds an emitter the grid holds weighs what it sees with the power
  heuristic against that. The instance record holds which grid lights the instance is (`kRtFlagGridEmitter`, the run in
  `emissive.w` and `attenuation.w`, set by `RtScene::mark_grid_emitters`), and both sides weigh with one function,
  `pt_emitter_pdf`: the chance that the picks at THAT vertex give that point, from the pick probabilities of the vertex's cells
  and the emitter's area. It is 0 for a back face of a one-sided emitter and where no cell of the vertex holds one of the
  instance's lights (past its reach); then only the bounce counts. The grid holds emitters only while the path tracer draws.
- **The next bounce** (`rt_hit_ambient`): the GI grids by their coverage, else the sky's spherical harmonics, else the flat ambient.
  The GI kernels pass no grids here and add their own on top. Baked lightmaps and baked probes are not read at a hit.
- **Fog** (`rt_scene_fog_transmit`): the raster's distance and height fog over a segment, with the distances along the whole path, so
  a straight path from the camera has the raster's value.
- **Tests**: `rt_compare_tests.cpp` draws each light type, the fog and a sky by raster and path tracer, and a mirror that shows a
  wall tinted by an emissive panel out of view; `rt_effect_tests.cpp` compares the constants' names in both languages and checks that
  a scene without `rayTracing` traces nothing whatever `lightRays` says.

## What it costs

Apple M5, Metal, a Release build, 1920 x 1080, vsync off; milliseconds per **whole frame** (median of three runs, `factoria call perf.measure` for
60 and 260 frames timed from outside, the difference over 200), `surfaces: flat` to `full`, one effect at a time. The crate scene is the comparison
fixture below; the forest is its ground and 220 trees of three crossed alpha-clipped cards under the sun.

| effect | crate scene | forest |
|---|---|---|
| raster alone | 13.3 | 8.0 |
| shadows hard | 16.3 to 8.4 | 10.7 to 9.5 |
| shadows soft | 24.5 to 20.1 | 13.9 to 14.2 |
| ambient occlusion | 15.9 to 15.9 | 12.3 to 13.0 |
| reflections | 30.4 to 29.2 | 19.8 to 27.1 |
| translucency (the forest has no glass) | 14.4 to 14.0 | 7.6 to 8.2 |
| GI per pixel | 20.2 to 19.9 | 31.4 to 23.2 |
| path tracer | 36.5 to 27.6 | 30.9 to 48.7 |

A flat hit traces two more rays to find its normal and passes through cutouts; a full one reads buffers and textures and tests each cutout it
crosses. With a fence in view, flat shadows also draw the cascade maps beside the rays, which full ones do not.

`surfaces: full` before and after "The light at a hit", same machine and method, both builds measured in turns while other
builds ran (load averages from 4 to 23). The forest was made again for this run, so its numbers compare only within this table.
Single runs of the crate scene spread by several milliseconds with that method, so its rows for soft shadows, reflections, GI
per pixel and the path tracer were measured again with `factoria call perf.profile` (`profile.frameMs.avg` of 150 frames after
90 of warmup): the median of five runs of each build in turns, at load averages from 1 to 7.

| effect (before to after) | crate scene | forest |
|---|---|---|
| raster alone | 11.3 to 10.2 | 5.3 to 5.2 |
| shadows hard | 10.5 to 10.6 | 6.5 to 6.6 |
| shadows soft | 17.5 to 17.5 | 10.2 to 10.1 |
| ambient occlusion | 13.7 to 13.8 | 10.8 to 10.8 |
| reflections | 27.3 to 33.2 | 20.3 to 19.5 |
| translucency | 13.0 to 13.6 | 4.8 to 4.9 |
| GI per pixel | 18.4 to 25.1 | 17.3 to 18.1 |
| path tracer | 26.2 to 72.3 | 30.1 to 35.3 |

In the crate scene the path tracer's difference is mostly its lights: a vertex now traces a shadow ray to the sun, one to the
point, spot and area lights and one to the emissive panel. One ray per vertex, chosen among the three by what each would
give, was measured and dropped: the same mean, the same time (51.7 against 51.2 ms) and more noise (mean squared error at
16 samples 73 against 67). The forest has no light besides the sun, and there the block of the grid's lights is not entered.
About a tenth of the path tracer's time is the choice among the lamps alone: with the panel's emission off, where that
choice and the one among everything pick the same lights, the frame takes 43.6 ms against 38.5 without it. Apple's compiler
makes a slower kernel of it; it stays because a ray chosen among everything can fall on an emitter and light nothing.

Part of the path tracer's cost is deliberate on Metal: `pt_emitters` is not inlined. Inlined, Apple's compiler made a kernel
whose pictures differed from run to run, also in a scene with no emitter: in the furnace case of the path tracer, 16 runs gave
16 pictures with a spread of 0.25 to 0.48 (the case allows 0.4), and not inlined they gave one picture, spread 0.125.

## The probe kernel

`rt_surface_probe` (`shaders/rt/`, no effect uses it) casts one primary ray per pixel and writes one attribute of what
`load_surface` returned, chosen by number (the list is at the top of `rt_surface_probe.hlsl`). The comparison in
`tests/rt_surface_probe_harness.h` runs it against a CPU ray caster that shares no code with it, over six panels:
non-uniformly scaled, mirrored, seen from behind, textured, nearest-filtered and skinned, and again with morph targets (positions,
normals and tangents) on the last one, with its joints and without them. Metal runs it in the `render`
tests of a Mac, Vulkan in `render_vulkan_raytracing` and D3D12 (WARP) in `render_d3d12_raytracing`.

## The comparison scene

`tools/cli/tests/fixtures/rt_compare` is the scene the traced effects are held against the path tracer on: textures, an
alpha-clipped fence, glass, metal, a skinned mesh, a sun, a point, a spot and an area light, an emissive panel and fog.
`engine/runtime/tests/rt_compare.h` draws it both ways and measures each region of the picture: the difference of the region's
average colour, which the noise of the path tracer averages out of, and the average difference per pixel. Each region has its
own tolerances, set from what was measured; `rt_compare_tests.cpp` also checks that two seeds of the reference agree and that a
light taken out of the scene is seen. With `surfaces: full` the two ways read the same surfaces, so the textured regions
are held as tight as the flat ones (the measured values are in the test's comment). On a device that cannot
trace rays the pictures are skipped. The scene is also the baseline for what ray tracing costs (no budget file yet).
