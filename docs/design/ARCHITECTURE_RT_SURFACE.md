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
