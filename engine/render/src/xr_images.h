// The images of one swapchain of a headset's runtime, imported into the GPU layer (xr_graphics.cpp, xr_layers.cpp).
#pragma once

#include <cstdint>
#include <vector>

#include "fa/platform/xr_swapchain.h"
#include "fa/render/xr_graphics.h"
#include "gpu/device.h"

namespace fa::render {

struct XrImages {
    xr::Swapchain chain;
    std::vector<gpu::Image> images;  // one per image of the chain
    std::vector<gpu::View> views;    // what each one is drawn into through
};

struct XrImageDesc {
    std::int64_t format = 0;  // the API's own number
    gpu::PixelFormat pixel = gpu::PixelFormat::None;
    std::uint64_t usage = openxr::XR_SWAPCHAIN_USAGE_COLOR_ATTACHMENT_BIT | openxr::XR_SWAPCHAIN_USAGE_SAMPLED_BIT;
    int width = 0, height = 0;
};

// Makes the swapchain and imports its images into `out`, which has to be empty. On an error `out` holds what was made:
// destroy_xr_images takes it.
Result<void> make_xr_images(XrApi api, xr::Runtime& runtime, openxr::XrSession session, gpu::Device& device,
                            const XrImageDesc& desc, XrImages& out);
// Nothing of the GPU's work may still use them (Device::wait_idle). `device` null: only the swapchain.
void destroy_xr_images(gpu::Device* device, XrImages& images);

}  // namespace fa::render
