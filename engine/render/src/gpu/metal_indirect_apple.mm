#include "gpu/metal_indirect.h"

#if defined(SOKOL_METAL)
#import <Metal/Metal.h>

#include "sokol_gfx.h"

namespace fa::gpu {

namespace {

id<MTLBuffer> native_buffer(Buffer handle) {
    sg_buffer buffer{};
    buffer.id = handle.id;
    const sg_mtl_buffer_info info = sg_mtl_query_buffer_info(buffer);
    return (__bridge id<MTLBuffer>)info.buf[info.active_slot];
}

MTLPrimitiveType primitive_of(sg_primitive_type type) {
    switch (type) {
        case SG_PRIMITIVETYPE_POINTS: return MTLPrimitiveTypePoint;
        case SG_PRIMITIVETYPE_LINES: return MTLPrimitiveTypeLine;
        case SG_PRIMITIVETYPE_LINE_STRIP: return MTLPrimitiveTypeLineStrip;
        case SG_PRIMITIVETYPE_TRIANGLE_STRIP: return MTLPrimitiveTypeTriangleStrip;
        default: return MTLPrimitiveTypeTriangle;
    }
}

}  // namespace

void metal_draw_indexed_indirect(Buffer args, std::size_t offset, int drawCount, int stride, Buffer indices,
                                 Pipeline pipeline) {
    id<MTLRenderCommandEncoder> enc = (__bridge id<MTLRenderCommandEncoder>)sg_mtl_render_command_encoder();
    id<MTLBuffer> native = native_buffer(args);
    id<MTLBuffer> index = native_buffer(indices);
    if (!enc || !native || !index) return;
    const sg_pipeline_desc desc = sg_query_pipeline_desc(sg_pipeline{pipeline.id});
    const MTLPrimitiveType primitive = primitive_of(desc.primitive_type);
    const MTLIndexType type = desc.index_type == SG_INDEXTYPE_UINT16 ? MTLIndexTypeUInt16 : MTLIndexTypeUInt32;
    // Metal has no multi-draw from a buffer outside indirect command buffers: one command per draw.
    for (int i = 0; i < drawCount; ++i)
        [enc drawIndexedPrimitives:primitive
                         indexType:type
                       indexBuffer:index
                 indexBufferOffset:0
                    indirectBuffer:native
              indirectBufferOffset:offset + std::size_t(i) * std::size_t(stride)];
}

void metal_dispatch_indirect(Buffer args, std::size_t offset, const int* threads) {
    id<MTLComputeCommandEncoder> enc = (__bridge id<MTLComputeCommandEncoder>)sg_mtl_compute_command_encoder();
    id<MTLBuffer> native = native_buffer(args);
    if (!enc || !native) return;
    [enc dispatchThreadgroupsWithIndirectBuffer:native
                           indirectBufferOffset:offset
                          threadsPerThreadgroup:MTLSizeMake(NSUInteger(threads[0]), NSUInteger(threads[1]),
                                                            NSUInteger(threads[2]))];
}

}  // namespace fa::gpu
#endif
