// The layers over a headset's eyes (docs/design/XR.md, "Layers"): one swapchain per picture of EyePictures::quads, made
// when the first one comes, and the quad (or cylinder) each one is submitted as. xr_graphics.cpp puts them after the
// projection layer. Every call is on the session's thread.
#pragma once

#include <array>
#include <functional>
#include <mutex>
#include <span>
#include <string>
#include <vector>

#include "render_internal.h"
#include "xr_images.h"

namespace fa::render {

// The layer of one picture: `place` puts its unit square (x and y in -1..1, front +Z) in `space`. `bent` is filled and
// returned where the picture has a radius and the runtime takes cylinders, `flat` otherwise.
const openxr::XrCompositionLayerBaseHeader* make_quad_layer(openxr::XrSpace space,
                                                           const openxr::XrSwapchainSubImage& image, const Mat4& place,
                                                           float radius, bool cylinders,
                                                           openxr::XrCompositionLayerQuad& flat,
                                                           openxr::XrCompositionLayerCylinderKHR& bent);

class XrQuadLayers {
public:
    using Lock = std::function<std::unique_lock<std::mutex>()>;  // the graphics queue's, around the runtime's calls

    // A swapchain for each picture, of its size, with an image of each acquired. A runtime that refuses one ends the
    // layers for this session (refused()).
    void acquire(XrApi api, xr::Runtime& runtime, openxr::XrSession session, gpu::Device& device, std::int64_t format,
                 gpu::PixelFormat pixel, std::span<const XrQuad> quads, const Lock& lock);
    // Into the acquired images, of the format given to acquire(); the caller commits.
    void copy(Renderer& renderer, gpu::PixelFormat pixel, std::span<const XrQuad> quads);
    void release(const Lock& lock);
    // The layers of the pictures released last, the lowest first. `cylinders`: the runtime takes cylinder layers.
    void push(openxr::XrSpace space, bool cylinders, std::vector<const openxr::XrCompositionLayerBaseHeader*>& out);
    void destroy(gpu::Device* device);  // and forgets a refusal
    // Why there are none in this session ("" = there can be).
    const std::string& refused() const { return refused_; }

private:
    static constexpr std::size_t kMost = 8;
    static constexpr int kFailureLimit = 3;  // frames in a row without an image before it gives up
    struct Slot {
        XrImages images;
        int width = 0, height = 0;
        std::int32_t index = -1;  // the acquired image
        bool shown = false;       // an image of it was released: it can be submitted
        Mat4 place;
        float radius = 0.0f;
        openxr::XrCompositionLayerQuad flat{};
        openxr::XrCompositionLayerCylinderKHR bent{};
    };
    void refuse(const std::string& why);

    std::array<Slot, kMost> slots_{};
    std::size_t count_ = 0;  // the slots in use by the last pictures
    int failures_ = 0;
    std::string refused_;
};

}  // namespace fa::render
