// CommandList::dispatch_indirect and draw_indexed_indirect on Metal (sokol_gfx has neither).
#pragma once

#include <cstddef>

#include "gpu/types.h"

namespace fa::gpu {

// Encodes the dispatch on sokol's open compute encoder, with the pipeline and bindings sokol applied last.
// `threads`: the threadgroup size of that pipeline (x, y, z). Nothing outside a compute pass.
void metal_dispatch_indirect(Buffer args, std::size_t offset, const int* threads);

// Encodes `drawCount` indexed indirect draws, one command each, on sokol's open render encoder, with the pipeline
// and bindings sokol applied last. `indices` and `pipeline` are the ones applied: the index buffer (bound at offset
// 0) and the primitive and index types are arguments of the draw on Metal, not state of the encoder. The caller has
// checked the range. Nothing outside a render pass.
void metal_draw_indexed_indirect(Buffer args, std::size_t offset, int drawCount, int stride, Buffer indices,
                                 Pipeline pipeline);

}  // namespace fa::gpu
