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

`RtScene::set_surfaces(true)` (off by default, and off in every frame until something that shades with it turns it on;
off there is no buffer and no copy) makes the scene keep, for the parts of its TLAS, a copy of their geometry in one
storage buffer of 32-bit words (`rt_surfaces.h`):

- the vertices as the mesh has them (13 words each: position, normal, UV, tangent, colour), the indices of the part and
  its second UVs when it has them;
- for a skinned or morphed instance, its deformed positions, copied every frame after the skinning dispatches (its
  normals are still those of the base shape);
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
except with `alphaMode` "clip", which is tested against half: what its shader does is not known here.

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
one of the 128-byte record, facing the ray. A skinned or morphed instance has its deformed positions but the normals of
its base shape, so it gets the face normal and no normal map. The kernel declares nothing for this: the include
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

## The probe kernel

`rt_surface_probe` (`shaders/rt/`, no effect uses it) casts one primary ray per pixel and writes one attribute of what
`load_surface` returned, chosen by number (the list is at the top of `rt_surface_probe.hlsl`). The comparison in
`tests/rt_surface_probe_harness.h` runs it against a CPU ray caster that shares no code with it, over six panels:
non-uniformly scaled, mirrored, seen from behind, textured, nearest-filtered and skinned. Metal runs it in the `render`
tests of a Mac, Vulkan in `render_vulkan_raytracing` and D3D12 (WARP) in `render_d3d12_raytracing`.

## The comparison scene

`tools/cli/tests/fixtures/rt_compare` is the scene the traced effects are held against the path tracer on: textures, an
alpha-clipped fence, glass, metal, a skinned mesh, a sun, a point, a spot and an area light, an emissive panel and fog.
`engine/runtime/tests/rt_compare.h` draws it both ways and measures each region of the picture: the difference of the region's
average colour, which the noise of the path tracer averages out of, and the average difference per pixel. Each region has its
own tolerances, set from what was measured; `rt_compare_tests.cpp` also checks that two seeds of the reference agree and that a
light taken out of the scene is seen. The tolerances of the textured regions are wide because the path tracer and the effects
shade a hit with the material's flat colour: what teaches them `load_surface` narrows those numbers. On a device that cannot
trace rays the pictures are skipped. The scene is also the baseline for what ray tracing costs (no budget file yet).
