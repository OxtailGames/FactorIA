// The pictures of fa_toolui_windows --shots on Metal: what a window's drawable holds after the frame's commit.
#include "tool_windows_capture.h"

#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>

#include <cstring>
#include <utility>

namespace toolui_demo {

std::uint64_t gpu_bytes() {
    static id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    return device.currentAllocatedSize;
}

int system_windows() { return int(NSApp.windows.count); }

void allow_capture() {
    // The layers are made framebuffer-only (drawables can only be render targets); a blit needs them readable. Drawables
    // made from now on are.
    for (NSWindow* window in NSApp.windows) {
        CALayer* layer = window.contentView.layer;
        if ([layer isKindOfClass:[CAMetalLayer class]]) ((CAMetalLayer*)layer).framebufferOnly = NO;
    }
}

bool read_drawable(const void* drawablePtr, const void* queuePtr, fa::Image& out) {
    id<CAMetalDrawable> drawable = (__bridge id<CAMetalDrawable>)drawablePtr;
    id<MTLCommandQueue> queue = (__bridge id<MTLCommandQueue>)queuePtr;
    if (!drawable || !queue) return false;
    id<MTLTexture> tex = drawable.texture;
    if (!tex || tex.framebufferOnly) return false;
    const MTLPixelFormat format = tex.pixelFormat;
    const bool bgra = format == MTLPixelFormatBGRA8Unorm || format == MTLPixelFormatBGRA8Unorm_sRGB;
    if (!bgra && format != MTLPixelFormatRGBA8Unorm && format != MTLPixelFormatRGBA8Unorm_sRGB) return false;

    const NSUInteger width = tex.width, height = tex.height, row = width * 4;
    id<MTLBuffer> buffer = [queue.device newBufferWithLength:row * height options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> commands = [queue commandBuffer];
    id<MTLBlitCommandEncoder> blit = [commands blitCommandEncoder];
    [blit copyFromTexture:tex
                     sourceSlice:0
                     sourceLevel:0
                    sourceOrigin:MTLOriginMake(0, 0, 0)
                      sourceSize:MTLSizeMake(width, height, 1)
                        toBuffer:buffer
               destinationOffset:0
          destinationBytesPerRow:row
        destinationBytesPerImage:row * height];
    [blit endEncoding];
    [commands commit];
    [commands waitUntilCompleted];
    if (commands.status != MTLCommandBufferStatusCompleted) return false;

    out.width = int(width);
    out.height = int(height);
    out.rgba.resize(std::size_t(row * height));
    std::memcpy(out.rgba.data(), buffer.contents, out.rgba.size());
    for (std::size_t i = 0; i + 3 < out.rgba.size(); i += 4) {
        if (bgra) std::swap(out.rgba[i], out.rgba[i + 2]);
        out.rgba[i + 3] = 255;  // the window's alpha is never shown
    }
    return true;
}

}  // namespace toolui_demo
