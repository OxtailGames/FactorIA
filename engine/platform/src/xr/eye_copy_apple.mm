#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <algorithm>
#include <cstddef>

#include "xr/eye_copy.h"

namespace fa::xr::eye_copy {
namespace {

// A full-screen triangle over the view's viewport. Engine depth: 0 at the near plane, 1 at the far one. Compositor depth:
// reverse-Z over its own range.
NSString* const kShader = @R"MSL(
#include <metal_stdlib>
using namespace metal;

struct Params {
    float engineNear, engineFar, nearZ, farZ;
    float flatDistance;
    uint decode, mixed, covered, hasDepth, slice;
};
struct VertexOut {
    float4 position [[position]];
    float2 uv;
    uint layer [[render_target_array_index]];
};
struct FragmentOut {
    float4 color [[color(0)]];
    float depth [[depth(any)]];
};

vertex VertexOut fa_eye_vs(uint id [[vertex_id]], constant Params& p [[buffer(0)]]) {
    const float2 uv = float2((id << 1) & 2, id & 2);
    VertexOut out;
    out.position = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
    out.uv = uv;
    out.layer = p.slice;
    return out;
}

float3 fa_linear(float3 c) {
    return select(pow((c + 0.055) / 1.055, float3(2.4)), c / 12.92, c <= float3(0.04045));
}

fragment FragmentOut fa_eye_fs(VertexOut in [[stage_in]], constant Params& p [[buffer(0)]],
                               texture2d<float> color [[texture(0)]], texture2d<float> depth [[texture(1)]]) {
    constexpr sampler smooth(filter::linear, address::clamp_to_edge);
    constexpr sampler exact(filter::nearest, address::clamp_to_edge);
    FragmentOut out;
    const float4 from = color.sample(smooth, in.uv);
    // Only a picture that says so is read for its alpha: an opaque one may hold anything there.
    const float a = p.covered != 0 ? from.a : 1.0;
    float3 c = from.rgb;
    if (p.covered != 0 && a <= 0.0 && all(c <= float3(0.0))) {
        out.color = float4(0.0);
        out.depth = 0.0;
        return out;
    }
    // The colour is premultiplied by the coverage, the sRGB curve applies to what is under it.
    if (p.decode != 0) c = a > 0.0 && a < 1.0 ? fa_linear(saturate(c / a)) * a : fa_linear(c);
    float distance = p.flatDistance;
    if (p.hasDepth != 0) {
        const float d = depth.sample(exact, in.uv).r;  // R32Float, the engine's window depth
        if (d >= 1.0) {
            out.color = float4(c, a);
            // Over the room, the compositor is told of a point very far rather than of none.
            out.depth = p.mixed != 0 ? 1e-5 : 0.0;
            return out;
        }
        distance = p.engineNear * p.engineFar / (p.engineFar - d * (p.engineFar - p.engineNear));
    }
    out.color = float4(c, a);
    out.depth = saturate(p.nearZ * (p.farZ - distance) / (distance * (p.farZ - p.nearZ)));
    return out;
}
)MSL";

struct Params {
    float engineNear, engineFar, nearZ, farZ;
    float flatDistance;
    u32 decode, mixed, covered, hasDepth, slice;
};

bool srgb_format(MTLPixelFormat format) {
    return format == MTLPixelFormatRGBA8Unorm_sRGB || format == MTLPixelFormatBGRA8Unorm_sRGB;
}

}  // namespace

struct Copier::Impl {
    id<MTLDevice> device = nil;
    id<MTLLibrary> library = nil;
    id<MTLDepthStencilState> depthState = nil;
    id<MTLRenderPipelineState> pipeline = nil;
    MTLPixelFormat colorFormat = MTLPixelFormatInvalid;
    MTLPixelFormat depthFormat = MTLPixelFormatInvalid;

    bool prepare(MTLPixelFormat color, MTLPixelFormat depth, std::string& error) {
        if (pipeline && color == colorFormat && depth == depthFormat) return true;
        pipeline = nil;
        NSError* failure = nil;
        if (!library) library = [device newLibraryWithSource:kShader options:nil error:&failure];
        if (!library) {
            error = std::string("the eye copy shader does not compile: ") + failure.localizedDescription.UTF8String;
            return false;
        }
        MTLRenderPipelineDescriptor* d = [MTLRenderPipelineDescriptor new];
        d.label = @"fa-eye-copy";
        d.vertexFunction = [library newFunctionWithName:@"fa_eye_vs"];
        d.fragmentFunction = [library newFunctionWithName:@"fa_eye_fs"];
        d.inputPrimitiveTopology = MTLPrimitiveTopologyClassTriangle;  // the vertex shader picks the slice
        d.colorAttachments[0].pixelFormat = color;
        d.depthAttachmentPixelFormat = depth;
        pipeline = [device newRenderPipelineStateWithDescriptor:d error:&failure];
        if (!pipeline) {
            error = std::string("the eye copy pipeline cannot be made: ") + failure.localizedDescription.UTF8String;
            return false;
        }
        MTLDepthStencilDescriptor* ds = [MTLDepthStencilDescriptor new];
        ds.depthCompareFunction = MTLCompareFunctionAlways;
        ds.depthWriteEnabled = YES;
        depthState = [device newDepthStencilStateWithDescriptor:ds];
        colorFormat = color;
        depthFormat = depth;
        return true;
    }
};

Copier::Copier(void* device) : impl_(std::make_unique<Impl>()) { impl_->device = (__bridge id<MTLDevice>)device; }
Copier::~Copier() = default;

bool Copier::encode(void* commandBuffer, const Targets& targets, const EyeImages& images, std::string& error) {
    id<MTLCommandBuffer> commands = (__bridge id<MTLCommandBuffer>)commandBuffer;
    const u32 count = std::min<u32>(targets.viewCount, 2);
    for (u32 i = 0; i < count; ++i) {
        const View& view = targets.views[i];
        if (view.texture >= 2 || !targets.color[view.texture] || !targets.depth[view.texture]) {
            error = "a view of the drawable has no texture";
            return false;
        }
        id<MTLTexture> color = (__bridge id<MTLTexture>)targets.color[view.texture];
        id<MTLTexture> depth = (__bridge id<MTLTexture>)targets.depth[view.texture];
        id<MTLTexture> picture = (__bridge id<MTLTexture>)const_cast<void*>(images.color[i]);
        id<MTLTexture> sceneDepth = (__bridge id<MTLTexture>)const_cast<void*>(images.depth[i]);
        if (picture && !impl_->prepare(color.pixelFormat, depth.pixelFormat, error)) return false;

        // A layered pass clears every slice of its texture, and two views side by side share one: only the first view of
        // a texture clears it.
        bool first = true;
        for (u32 earlier = 0; earlier < i; ++earlier) first = first && targets.views[earlier].texture != view.texture;
        const bool layered = color.textureType == MTLTextureType2DArray;
        MTLRenderPassDescriptor* pass = [MTLRenderPassDescriptor renderPassDescriptor];
        pass.colorAttachments[0].texture = color;
        pass.colorAttachments[0].loadAction = first ? MTLLoadActionClear : MTLLoadActionLoad;
        pass.colorAttachments[0].storeAction = MTLStoreActionStore;
        pass.colorAttachments[0].clearColor = MTLClearColorMake(0.0, 0.0, 0.0, targets.mixed ? 0.0 : 1.0);
        pass.depthAttachment.texture = depth;
        pass.depthAttachment.loadAction = first ? MTLLoadActionClear : MTLLoadActionLoad;
        pass.depthAttachment.storeAction = MTLStoreActionStore;
        pass.depthAttachment.clearDepth = 0.0;  // the far end of reverse-Z
        pass.rasterizationRateMap = (__bridge id<MTLRasterizationRateMap>)targets.rateMap[view.texture];
        // Layered rendering, so that the rate map's layer of this slice is the one in use. A texture of one slice is a
        // layered pass of one: the vertex shader writes the layer in both cases.
        pass.renderTargetArrayLength = color.arrayLength;
        id<MTLRenderCommandEncoder> encoder = [commands renderCommandEncoderWithDescriptor:pass];
        if (!encoder) {
            error = "Metal made no render pass for a view of the drawable";
            return false;
        }
        encoder.label = @"fa-eye-copy";
        // Without layers the slice the vertex shader writes is ignored, and the attachment's own slice is 0.
        if (picture) {
            Params params{};
            params.engineNear = images.nearZ;
            params.engineFar = images.farZ;
            params.nearZ = targets.nearZ;
            params.farZ = targets.farZ;
            params.flatDistance = kFlatDistance;
            params.decode = srgb_format(picture.pixelFormat) ? 0u : 1u;
            params.mixed = targets.mixed ? 1u : 0u;
            params.covered = targets.mixed && images.covered ? 1u : 0u;
            params.hasDepth = sceneDepth != nil && images.farZ > images.nearZ && images.nearZ > 0.0f ? 1u : 0u;
            params.slice = layered ? view.slice : 0u;
            [encoder setRenderPipelineState:impl_->pipeline];
            [encoder setDepthStencilState:impl_->depthState];
            [encoder setViewport:MTLViewport{view.x, view.y, view.width, view.height, 0.0, 1.0}];
            [encoder setVertexBytes:&params length:sizeof params atIndex:0];
            [encoder setFragmentBytes:&params length:sizeof params atIndex:0];
            [encoder setFragmentTexture:picture atIndex:0];
            [encoder setFragmentTexture:sceneDepth atIndex:1];  // null is not sampled (hasDepth 0)
            [encoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
        }
        [encoder endEncoding];
    }
    return true;
}

}  // namespace fa::xr::eye_copy
