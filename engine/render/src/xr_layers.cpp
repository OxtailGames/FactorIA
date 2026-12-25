#include "xr_layers.h"

#include <algorithm>
#include <cmath>

#include "fa/core/log.h"

namespace fa::render {
namespace {

// The place of a picture as the runtime takes it: a pose with the orientation of the matrix's x and y, and the size.
struct Placed {
    openxr::XrPosef pose{};
    float width = 0.0f, height = 0.0f;
    Vec3 front{0, 0, 1};
};

Placed placed(const Mat4& m) {
    Placed out;
    const Vec3 ax = m.transform_dir({1, 0, 0}), ay = m.transform_dir({0, 1, 0});
    out.width = 2.0f * length(ax);
    out.height = 2.0f * length(ay);
    const Vec3 x = normalize(ax);
    const Vec3 z = normalize(cross(x, ay));
    const Vec3 y = cross(z, x);
    out.front = z;
    // The quaternion of the rotation with columns x, y, z.
    openxr::XrQuaternionf q{};
    const float trace = x.x + y.y + z.z;
    if (trace > 0.0f) {
        const float s = std::sqrt(trace + 1.0f) * 2.0f;
        q = {(y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, 0.25f * s};
    } else if (x.x > y.y && x.x > z.z) {
        const float s = std::sqrt(std::max(0.0f, 1.0f + x.x - y.y - z.z)) * 2.0f;
        q = {0.25f * s, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s};
    } else if (y.y > z.z) {
        const float s = std::sqrt(std::max(0.0f, 1.0f + y.y - x.x - z.z)) * 2.0f;
        q = {(y.x + x.y) / s, 0.25f * s, (z.y + y.z) / s, (z.x - x.z) / s};
    } else {
        const float s = std::sqrt(std::max(0.0f, 1.0f + z.z - x.x - y.y)) * 2.0f;
        q = {(z.x + x.z) / s, (z.y + y.z) / s, 0.25f * s, (x.y - y.x) / s};
    }
    const Vec3 at = m.transform_point({0, 0, 0});
    out.pose.orientation = q;
    out.pose.position = {at.x, at.y, at.z};
    return out;
}

}  // namespace

const openxr::XrCompositionLayerBaseHeader* make_quad_layer(openxr::XrSpace space,
                                                           const openxr::XrSwapchainSubImage& image, const Mat4& place,
                                                           float radius, bool cylinders,
                                                           openxr::XrCompositionLayerQuad& flat,
                                                           openxr::XrCompositionLayerCylinderKHR& bent) {
    Placed at = placed(place);
    if (cylinders && radius > 0.0f && at.width > 0.0f && at.height > 0.0f) {
        bent = {};
        bent.type = openxr::XR_TYPE_COMPOSITION_LAYER_CYLINDER_KHR;
        bent.layerFlags = openxr::XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT;
        bent.space = space;
        bent.eyeVisibility = openxr::XR_EYE_VISIBILITY_BOTH;
        bent.subImage = image;
        // The pose is on the axis, in front of the surface by the radius; the surface is seen along -Z from there.
        at.pose.position.x += at.front.x * radius;
        at.pose.position.y += at.front.y * radius;
        at.pose.position.z += at.front.z * radius;
        bent.pose = at.pose;
        bent.radius = radius;
        bent.centralAngle = std::min(at.width / radius, 6.28f);
        bent.aspectRatio = at.width / at.height;
        return reinterpret_cast<const openxr::XrCompositionLayerBaseHeader*>(&bent);
    }
    flat = {};
    flat.type = openxr::XR_TYPE_COMPOSITION_LAYER_QUAD;
    flat.layerFlags = openxr::XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT;
    flat.space = space;
    flat.eyeVisibility = openxr::XR_EYE_VISIBILITY_BOTH;
    flat.subImage = image;
    flat.pose = at.pose;
    flat.size = {at.width, at.height};
    return reinterpret_cast<const openxr::XrCompositionLayerBaseHeader*>(&flat);
}

void XrQuadLayers::refuse(const std::string& why) {
    refused_ = why;
    log(LogLevel::Warn, "xr", "no layers over the eyes until XR is started again: " + why);
}

void XrQuadLayers::acquire(XrApi api, xr::Runtime& runtime, openxr::XrSession session, gpu::Device& device,
                           std::int64_t format, gpu::PixelFormat pixel, std::span<const XrQuad> quads,
                           const Lock& lock) {
    count_ = refused_.empty() ? std::min(quads.size(), kMost) : 0;
    for (std::size_t i = 0; i < count_; ++i) {
        Slot& slot = slots_[i];
        slot.index = -1;
        const XrQuad& quad = quads[i];
        if (slot.width != quad.width || slot.height != quad.height) {
            if (!slot.images.images.empty()) {
                if (Result<void> r = device.wait_idle(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
            }
            destroy_xr_images(&device, slot.images);
            slot.width = slot.height = 0;
            slot.shown = false;
            XrImageDesc desc;
            desc.format = format;
            desc.pixel = pixel;
            desc.width = quad.width;
            desc.height = quad.height;
            if (Result<void> r = make_xr_images(api, runtime, session, device, desc, slot.images); !r) {
                destroy_xr_images(&device, slot.images);
                refuse(r.error().message);
                count_ = 0;
                return;
            }
            slot.width = quad.width;
            slot.height = quad.height;
        }
        slot.place = quad.place;
        slot.radius = quad.radius;
        const Result<u32> acquired = slot.images.chain.acquire(lock());
        if (acquired && *acquired < slot.images.views.size()) {
            slot.index = static_cast<std::int32_t>(*acquired);
            failures_ = 0;
        } else if (++failures_ >= kFailureLimit) {
            refuse(acquired ? "the runtime gave an image it does not have" : acquired.error().message);
        }
    }
}

void XrQuadLayers::copy(Renderer& renderer, gpu::PixelFormat pixel, std::span<const XrQuad> quads) {
    for (std::size_t i = 0; i < count_ && i < quads.size(); ++i) {
        const Slot& slot = slots_[i];
        if (slot.index < 0) continue;
        const std::size_t at = static_cast<std::size_t>(slot.index);
        RendererDeviceAccess::copy_layer(renderer, quads[i], slot.images.images[at], slot.images.views[at], pixel,
                                         slot.width, slot.height);
    }
}

void XrQuadLayers::release(const Lock& lock) {
    for (Slot& slot : slots_) {
        if (slot.index < 0) continue;
        const std::unique_lock<std::mutex> queue = lock();
        if (slot.images.chain.release()) slot.shown = true;
        slot.index = -1;
    }
}

void XrQuadLayers::push(openxr::XrSpace space, bool cylinders,
                        std::vector<const openxr::XrCompositionLayerBaseHeader*>& out) {
    for (std::size_t i = 0; i < count_; ++i) {
        Slot& slot = slots_[i];
        if (!slot.shown) continue;
        openxr::XrSwapchainSubImage image{};
        image.swapchain = slot.images.chain.handle();
        image.imageRect.extent = {slot.width, slot.height};
        out.push_back(make_quad_layer(space, image, slot.place, slot.radius, cylinders, slot.flat, slot.bent));
    }
}

void XrQuadLayers::destroy(gpu::Device* device) {
    const bool any = std::any_of(slots_.begin(), slots_.end(), [](const Slot& s) { return !s.images.images.empty(); });
    if (device && any) {
        if (Result<void> r = device->wait_idle(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
    }
    for (Slot& slot : slots_) {
        destroy_xr_images(device, slot.images);
        slot = Slot{};
    }
    count_ = 0;
    failures_ = 0;
    refused_.clear();
}

}  // namespace fa::render
