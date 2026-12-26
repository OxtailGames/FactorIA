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
