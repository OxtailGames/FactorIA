// The texture table on Metal (metal_texture_table.h; docs/design/ARCHITECTURE_RT_SURFACE.md, "Metal").
#include "gpu/metal_texture_table.h"

#if defined(SOKOL_METAL)

#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <algorithm>
#include <unordered_map>
#include <vector>

#include "sokol_gfx.h"

namespace fa::gpu {

namespace {

// Command buffers retain nothing (sokol) and two frames may be in flight: a buffer or a slot rests this many commits
// before it is written or given out again.
constexpr std::uint64_t kRestFrames = 3;
constexpr std::uint32_t kMinEntries = 256;

// The whole image of a view a `texture2d<float>` can sample, or nil.
id<MTLTexture> table_texture(View view) {
    const sg_view v{view.id};
    if (sg_query_view_state(v) != SG_RESOURCESTATE_VALID || sg_query_view_type(v) != SG_VIEWTYPE_TEXTURE) return nil;
    const sg_image image = sg_query_view_image(v);
    if (sg_query_image_state(image) != SG_RESOURCESTATE_VALID) return nil;
    if (sg_query_image_type(image) != SG_IMAGETYPE_2D || sg_query_image_sample_count(image) != 1) return nil;
    const sg_mtl_image_info info = sg_mtl_query_image_info(image);
    id<MTLTexture> texture = (__bridge id<MTLTexture>)info.tex[info.active_slot];
    if (!texture) return nil;
    switch (texture.pixelFormat) {
        // Integer and depth formats are not a texture2d<float>.
        case MTLPixelFormatR8Uint:
        case MTLPixelFormatR8Sint:
        case MTLPixelFormatR16Uint:
        case MTLPixelFormatR16Sint:
        case MTLPixelFormatR32Uint:
        case MTLPixelFormatR32Sint:
        case MTLPixelFormatRG8Uint:
        case MTLPixelFormatRG8Sint:
        case MTLPixelFormatRG16Uint:
        case MTLPixelFormatRG16Sint:
        case MTLPixelFormatRG32Uint:
        case MTLPixelFormatRG32Sint:
        case MTLPixelFormatRGBA8Uint:
        case MTLPixelFormatRGBA8Sint:
        case MTLPixelFormatRGBA16Uint:
        case MTLPixelFormatRGBA16Sint:
        case MTLPixelFormatRGBA32Uint:
        case MTLPixelFormatRGBA32Sint:
        case MTLPixelFormatDepth16Unorm:
        case MTLPixelFormatDepth32Float:
        case MTLPixelFormatDepth32Float_Stencil8: return nil;
        default: return texture;
    }
}

struct FrameBuffer {
    id<MTLBuffer> buffer = nil;
    std::uint32_t entries = 0;
};

}  // namespace

struct MetalTextureTable::Impl {
    id<MTLDevice> device = nil;
    std::vector<std::uint32_t> views;  // the view id of each slot handed out so far; 0 = free
    std::unordered_map<std::uint32_t, std::uint32_t> slotOf;
    std::vector<std::pair<std::uint32_t, std::uint64_t>> resting;  // slot, the frame it was given back
    std::vector<std::uint32_t> freeSlots;
    FrameBuffer frames[kRestFrames];
    std::vector<std::pair<id<MTLBuffer>, std::uint64_t>> retired;  // outgrown buffers a frame may still read
};

MetalTextureTable::MetalTextureTable() : impl_(std::make_unique<Impl>()) {}
MetalTextureTable::~MetalTextureTable() = default;

bool MetalTextureTable::supported(const void* mtlDevice, std::string* why) {
    id<MTLDevice> device = (__bridge id<MTLDevice>)mtlDevice;
    if (!device) {
        if (why) *why = "there is no Metal device";
        return false;
    }
    if (@available(macOS 13.0, iOS 16.0, tvOS 16.0, *)) {
        if (device.argumentBuffersSupport >= MTLArgumentBuffersTier2) return true;
        if (why)
            *why = std::string("the GPU ") + device.name.UTF8String +
                   " lacks argument buffers tier 2, so a ray hit cannot sample a texture it picks at run time";
        return false;
    }
    if (why) *why = "a texture table needs macOS 13 or iOS 16";
    return false;
}

std::unique_ptr<MetalTextureTable> MetalTextureTable::create(const void* mtlDevice) {
    if (!supported(mtlDevice, nullptr)) return nullptr;
    std::unique_ptr<MetalTextureTable> table(new MetalTextureTable());
    table->impl_->device = (__bridge id<MTLDevice>)mtlDevice;
    return table;
}

std::uint32_t MetalTextureTable::index(View view, std::uint64_t frame) {
    Impl& m = *impl_;
    const auto it = m.slotOf.find(view.id);
    if (it != m.slotOf.end()) return it->second;
    if (!table_texture(view)) return kNoBindlessIndex;
    for (std::size_t i = 0; i < m.resting.size();) {
        if (m.resting[i].second + kRestFrames > frame) {
            ++i;
            continue;
        }
        m.freeSlots.push_back(m.resting[i].first);
        m.resting[i] = m.resting.back();
        m.resting.pop_back();
    }
    std::uint32_t slot = 0;
    if (!m.freeSlots.empty()) {
        slot = m.freeSlots.back();
        m.freeSlots.pop_back();
        m.views[slot] = view.id;
    } else if (m.views.size() < kMaxTextureTableSlots) {
        slot = std::uint32_t(m.views.size());
        m.views.push_back(view.id);
    } else {
        return kNoBindlessIndex;
    }
    m.slotOf.emplace(view.id, slot);
    return slot;
}

void MetalTextureTable::forget_view(View view, std::uint64_t frame) {
    Impl& m = *impl_;
    const auto it = m.slotOf.find(view.id);
    if (it == m.slotOf.end()) return;
    m.views[it->second] = 0;
    m.resting.emplace_back(it->second, frame);
    m.slotOf.erase(it);
}

bool MetalTextureTable::bind(std::span<const View> used, std::uint64_t frame) {
    Impl& m = *impl_;
    id<MTLComputeCommandEncoder> enc = (__bridge id<MTLComputeCommandEncoder>)sg_mtl_compute_command_encoder();
    if (!enc) return false;
    if (@available(macOS 13.0, iOS 16.0, tvOS 16.0, *)) {
        FrameBuffer& f = m.frames[frame % kRestFrames];
        const auto needed = std::uint32_t(std::max<std::size_t>(m.views.size(), 1));
        if (f.entries < needed) {
            std::uint32_t entries = kMinEntries;
            while (entries < needed) entries *= 2;
            id<MTLBuffer> buffer = [m.device newBufferWithLength:std::size_t(entries) * sizeof(MTLResourceID)
                                                         options:MTLResourceStorageModeShared];
            if (!buffer) return false;
            buffer.label = @"fa-texture-table";
            if (f.buffer) m.retired.emplace_back(f.buffer, frame);
            f.buffer = buffer;
            f.entries = entries;
        }
        std::erase_if(m.retired, [&](const auto& r) { return r.second + kRestFrames <= frame; });
        auto* ids = static_cast<MTLResourceID*>(f.buffer.contents);
        for (std::size_t slot = 0; slot < f.entries; ++slot) {
            id<MTLTexture> texture = slot < m.views.size() && m.views[slot] ? table_texture(View{m.views[slot]}) : nil;
            ids[slot] = texture ? texture.gpuResourceID : MTLResourceID{};
        }
        [enc setBuffer:f.buffer offset:0 atIndex:NSUInteger(kMslTextureTableIndex)];
        for (const View view : used)
            if (m.slotOf.count(view.id))
                if (id<MTLTexture> texture = table_texture(view)) [enc useResource:texture usage:MTLResourceUsageRead];
        return true;
    }
    return false;
}

}  // namespace fa::gpu

#endif  // SOKOL_METAL
