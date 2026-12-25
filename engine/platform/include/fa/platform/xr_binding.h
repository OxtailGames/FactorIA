// What a graphics API gives a session so that the headset shows images: its graphics binding, the swapchains and the
// layers of each frame. One implementation per graphics API; every call is on the session's thread.
#pragma once

#include <functional>
#include <memory>
#include <mutex>
#include <span>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/openxr.h"
#include "fa/platform/real_sense.h"
#include "fa/platform/xr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

// The frame a binding builds its layers for.
struct FrameLayers {
    openxr::XrSpace space{};                // the space of the views' poses
    std::span<const openxr::XrView> views;  // left, right: where each eye looks from
    openxr::XrTime displayTime = 0;
    bool blendAlpha = false;  // the images' alpha (premultiplied) says where the real world shows
};

class GraphicsBinding {
public:
    virtual ~GraphicsBinding() = default;
    // The instance extension of the API ("XR_KHR_vulkan_enable2"...). A runtime without it cannot start a session.
    virtual std::string_view extension() const = 0;
    // Another extension the API can work with ("" for none): a runtime with either of the two will do.
    virtual std::string_view fallback_extension() const { return {}; }
    // Extensions it uses where the runtime has them (layers of its own): enabled for the session when offered.
    virtual std::vector<const char*> optional_extensions() const { return {}; }
    // Held around xrBeginFrame and xrEndFrame, which may use the graphics queue (Vulkan asks that the application
    // synchronises it with its own submissions). Empty for the APIs that need none.
    virtual std::unique_lock<std::mutex> queue_lock() { return {}; }
    // Adds to `info` what xr.info says of the images (graphicsApi, gpu, imageFormat...).
    virtual void describe(Info& info) const { (void)info; }
    // Before xrCreateSession: asks the runtime's graphics requirements (a runtime refuses a session without).
    virtual Result<void> requirements(Runtime& runtime, openxr::XrSystemId system) = 0;
    // The XrGraphicsBinding* structure for XrSessionCreateInfo::next; null for a headless session. It has to stay
    // alive until session_ending.
    virtual const void* session_binding() = 0;
    // The session exists: create the swapchains, one image size per eye (`views`). An error ends the session.
    virtual Result<void> session_created(Runtime& runtime, openxr::XrSession session,
                                         std::span<const openxr::XrViewConfigurationView> views) {
        (void)runtime;
        (void)session;
        (void)views;
        return {};
    }
    // The layers of a frame that should be seen: what was drawn into the swapchains and released since it began. The
    // structures have to stay alive until the next call. Not called when the runtime wants no image or when the eyes
    // could not be located: that frame is ended without layers.
    virtual void layers(const FrameLayers& frame, std::vector<const openxr::XrCompositionLayerBaseHeader*>& out) {
        (void)frame;
        (void)out;
    }
    // The two-call function of a swapchain that is not an XrSwapchain (the surroundings' depth): fills `capacity`
    // XrSwapchainImage*KHR structures, or says how many there are.
    using EnumerateImages = std::function<openxr::XrResult(std::uint32_t capacity, std::uint32_t* count,
                                                           openxr::XrSwapchainImageBaseHeader* images)>;
    // Whether this API can read the runtime's depth images (XR_META_environment_depth).
    virtual bool reads_depth() const { return false; }
    // The session made a depth swapchain of `width` by `height` with a layer per eye: what the renderer reads of each
    // of its images, in the order of the enumeration. Empty: it cannot be read. Kept until depth_closing.
    virtual std::vector<real_depth::NativeImage> depth_images(const EnumerateImages& enumerate, int width, int height) {
        (void)enumerate;
        (void)width;
        (void)height;
        return {};
    }
    // Before that swapchain is destroyed: release what depth_images made.
    virtual void depth_closing() {}
    // Before xrDestroySession, also when session_created failed or the session is lost: destroy the swapchains.
    virtual void session_ending(Runtime& runtime) { (void)runtime; }
};

// A session without images (XR_MND_headless): poses, states and input only.
std::shared_ptr<GraphicsBinding> headless_binding();

}  // namespace fa::xr
