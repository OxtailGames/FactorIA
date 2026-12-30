// How far the real surroundings are, of an OpenXR session (XR_META_environment_depth; docs/design/XR.md, "Seeing
// through"): a depth provider and its swapchain, made only once a game wants the depth, and an image of it each frame.
#pragma once

#include <string>
#include <vector>

#include "fa/platform/openxr.h"
#include "fa/platform/xr.h"
#include "fa/platform/xr_binding.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

void add_depth_extensions(std::vector<std::string>& extensions);

class SessionDepth {
public:
    // Says in info.environmentDepth whether this headset measures it and the graphics API reads it, and in
    // info.environmentDepthWithoutHands whether it can leave the hands out.
    void create(const Runtime& rt, openxr::XrSystemId system, const GraphicsBinding& binding, Info& info);
    bool supported() const { return supported_; }
    // Each frame, between xrBeginFrame and xrEndFrame: starts or stops measuring as `wanted`, leaves the player's
    // hands out of the picture with `hands` where the headset can, and puts this frame's picture in `data.depth`
    // (poses in `origin`). A runtime that refuses is warned about once and the depth is off from then on.
    void update(Runtime& rt, openxr::XrSession session, openxr::XrSpace origin, openxr::XrTime time, bool wanted,
                bool hands, GraphicsBinding& binding, FrameData& data);
    void destroy(Runtime& rt, GraphicsBinding& binding);  // before xrDestroySession

private:
    bool start(Runtime& rt, openxr::XrSession session, GraphicsBinding& binding);
    void give_up(Runtime& rt, GraphicsBinding& binding, const std::string& why);

    bool supported_ = false;
    bool handRemoval_ = false;  // the headset can leave the hands out
    bool handsKept_ = true;     // what the provider was last told: hands are in the picture
    bool running_ = false;
    openxr::XrEnvironmentDepthProviderMETA provider_{};
    openxr::XrEnvironmentDepthSwapchainMETA swapchain_{};
    int width_ = 0, height_ = 0;
    std::vector<real_depth::NativeImage> images_;
    u64 serial_ = 0;
    bool warnedUnsound_ = false;  // an image that cannot be used is told once
};

}  // namespace fa::xr
