// CommandList::dispatch_indirect on Metal (sokol_gfx has no indirect dispatch).
#pragma once

#include <cstddef>

#include "gpu/types.h"

namespace fa::gpu {

// Encodes the dispatch on sokol's open compute encoder, with the pipeline and bindings sokol applied last.
// `threads`: the threadgroup size of that pipeline (x, y, z). Nothing outside a compute pass.
void metal_dispatch_indirect(Buffer args, std::size_t offset, const int* threads);

}  // namespace fa::gpu
