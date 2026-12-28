# FactorIA architecture: what GPU-driven drawing stands on

Part of [FactorIA architecture](ARCHITECTURE.md) (the entry page lists every page; the GPU interface page is
[ARCHITECTURE_RENDERING_GPU.md](ARCHITECTURE_RENDERING_GPU.md)). Two pieces that let the GPU decide what is drawn:
draws whose arguments it wrote, and shared vertex and index buffers so that one bound pair serves many meshes. The
renderer draws nothing through indirect draws yet, and uses the shared buffers only when asked (below).

## Indirect draws and dispatches

`CommandList::draw_indexed_indirect(args, offset, drawCount, stride)` reads `drawCount` sets of
`DrawIndexedIndirectArgs` from `args`: five 32-bit words, `indexCount`, `instanceCount` (0 draws nothing),
`firstIndex`, `baseVertex` (signed) and `firstInstance`, the layout every API below shares (20 bytes, `stride` 20 when
they are packed). `dispatch_indirect(args, offset)` reads the three group counts of a compute dispatch.

The rules, checked by the RecordingDevice and by every backend (`draw_indirect_problem`, `gpu/types.h`):

- `args` was made with `BufferUsage::indirect`, and is not bound as writable by the draw that reads it. A compute pass
  of the same command list may have written it: the backends put their own barrier in between.
- `offset` is a multiple of 4, `stride` a multiple of 4 of at least 20, `drawCount` at most `maxDrawIndirectCount`
  (1,048,576), and every argument is inside the buffer.
- The index buffer is bound with `indexBufferOffset` 0: `firstIndex` counts from its start (GL cannot move it).
- `firstInstance` other than 0 needs `Features::drawIndirectFirstInstance`. A shader's instance index includes it on
  Metal and Vulkan and not on Direct3D and GL: what must work everywhere takes the instance from a per-instance vertex
  attribute.

| Backend | `draw_indexed_indirect` | Notes |
| --- | --- | --- |
| Metal (sokol) | one `drawIndexedPrimitives:indirectBuffer:` per draw | |
| Vulkan | `vkCmdDrawIndexedIndirect`, one call with `multiDrawIndirect`, else one per draw | |
| Direct3D 12 | `ExecuteIndirect` with a draw signature; one call per draw when `stride` is not 20 | the buffer is transitioned to the indirect argument state |
| Direct3D 11 (sokol) | `DrawIndexedInstancedIndirect` per draw | the buffer is made by the engine with the indirect flag; not `writeTransient` or staging |
| OpenGL 4.3 (sokol) | `glMultiDrawElementsIndirect`, one call | the command barrier is issued by the engine |
| GLES3, WebGL2 | none | `Features::drawIndirect` is false and nothing is recorded |

`render.supports indirectDraws` answers for the open GPU.

## The geometry pool

`engine/render/src/geometry_pool.{h,cpp}`. `PageRanges` is the allocator, without a device: pages counted in elements
(vertices or indices), best fit, neighbours coalesce, a page that empties can be removed. `GeometryPool` gives each page
a GPU buffer, keeps vertices and 32-bit indices in separate pages, and returns for a mesh the two buffers, its
`baseVertex` and its `firstIndex`.

- **Page size.** A thirty-second of what the space already holds, in steps of 64 KiB, at least 128 KiB (vertices) or
  64 KiB (indices) and at most 8 MiB; a mesh of more than a quarter of that gets a page of its own exact size. 1,000
  different meshes of 81 to 256 vertices reserve about 6 % more than their bytes. Meshes loaded while released ranges
  still wait take other places, so a scene reloaded in one frame can hold up to twice its bytes until the freed pages
  empty.
- **Uploads.** A page may be read by a frame the GPU has not finished, so it is never mapped or written in place: the
  data goes into an immutable buffer of its own and `copy_buffer_to_buffer` copies it into the page, on the frame's
  command list and outside any pass. The upload happens where the mesh loads, as with buffers of its own.
- **Frees.** `release` only queues the range. It is given back once the frame index is past the release by more than
  `gpu::kInflightFrames`, and a page that empties is destroyed.

### Which meshes use it

`Renderer::set_geometry_pool(on)` is an engine-internal switch, off by default and not a project setting; changing it
loads the meshes again. `geometry_pool_stats()` reports meshes, pages, bytes used, waiting and reserved, and the largest
free range.

With it on, the parts of static opaque triangle meshes go to the pool. These keep buffers of their own: skinned meshes,
meshes with morph targets, parts with a blended material, parts rebuilt for a lightmap, everything while ray tracing is
on (the acceleration structures are built from a part's own buffers), a mesh first loaded inside a pass, and what is not
a mesh asset (terrain, water, impostors, voxels, procedural meshes, sprite and canvas quads).

A `SubMesh` says where it starts: `ibOffset` in the index buffer, and `baseVertex` with `vertex_offset()`, its bytes in
the vertex buffer. Every draw binds `sm.vb` at `vertex_offset()` and keeps indices counted from 0, so the streams a part
binds beside it (second UV set, second colour, wind) start at their own 0. A draw that used the pool's `baseVertex`
instead, as an indirect draw over many meshes would, would read those streams from the wrong element: it must be limited
to parts without them, or have them in the pool too.
