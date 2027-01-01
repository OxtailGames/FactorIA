#include "gpu/metal_indirect.h"

#if defined(SOKOL_METAL)
#import <Metal/Metal.h>

#include "sokol_gfx.h"

namespace fa::gpu {

void metal_dispatch_indirect(Buffer args, std::size_t offset, const int* threads) {
    id<MTLComputeCommandEncoder> enc = (__bridge id<MTLComputeCommandEncoder>)sg_mtl_compute_command_encoder();
    sg_buffer buffer{};
    buffer.id = args.id;
    const sg_mtl_buffer_info info = sg_mtl_query_buffer_info(buffer);
    id<MTLBuffer> native = (__bridge id<MTLBuffer>)info.buf[info.active_slot];
    if (!enc || !native) return;
    [enc dispatchThreadgroupsWithIndirectBuffer:native
                           indirectBufferOffset:offset
                          threadsPerThreadgroup:MTLSizeMake(NSUInteger(threads[0]), NSUInteger(threads[1]),
                                                            NSUInteger(threads[2]))];
}

}  // namespace fa::gpu
#endif
