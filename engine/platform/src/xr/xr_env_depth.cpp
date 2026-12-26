#include "xr_env_depth.h"

#include <algorithm>
#include <cmath>
#include <mutex>

#include "fa/core/log.h"
#include "xr_input.h"

namespace fa::xr {

using namespace openxr;

namespace {

// Angles a picture can be looked up by: each within a quarter turn of straight ahead (NaN is not) and with some width
// and height between them, since the lookup divides by it.
bool usable(const XrFovf& fov) {
    const auto ahead = [](float angle) { return std::abs(angle) < 1.5707f; };
    return ahead(fov.angleLeft) && ahead(fov.angleRight) && ahead(fov.angleUp) && ahead(fov.angleDown) &&
           fov.angleLeft != fov.angleRight && fov.angleUp != fov.angleDown;
}

}  // namespace

void add_depth_extensions(std::vector<std::string>& extensions) {
    extensions.emplace_back(XR_META_ENVIRONMENT_DEPTH_EXTENSION_NAME);
}

void SessionDepth::create(const Runtime& rt, XrSystemId system, const GraphicsBinding& binding, Info& info) {
    supported_ = false;
    if (std::find(rt.enabled.begin(), rt.enabled.end(), XR_META_ENVIRONMENT_DEPTH_EXTENSION_NAME) == rt.enabled.end() ||
        !binding.reads_depth())
        return;
    // The extension says that the runtime knows how, not that this headset measures: the system does.
    XrSystemEnvironmentDepthPropertiesMETA depth{XR_TYPE_SYSTEM_ENVIRONMENT_DEPTH_PROPERTIES_META, nullptr, 0, 0};
    XrSystemProperties properties{};
    properties.type = XR_TYPE_SYSTEM_PROPERTIES;
    properties.next = &depth;
    const XrResult r = rt.api.xrGetSystemProperties(rt.instance, system, &properties);
    if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrGetSystemProperties", r).message);
    supported_ = succeeded(r) && depth.supportsEnvironmentDepth != 0;
    handRemoval_ = supported_ && depth.supportsHandRemoval != 0;
    if (supported_) info.environmentDepth = true;
    if (handRemoval_) info.environmentDepthWithoutHands = true;
}

bool SessionDepth::start(Runtime& rt, XrSession session, GraphicsBinding& binding) {
    const auto create =
        reinterpret_cast<PFN_xrCreateEnvironmentDepthProviderMETA>(rt.lookup("xrCreateEnvironmentDepthProviderMETA"));
    const auto createChain =
        reinterpret_cast<PFN_xrCreateEnvironmentDepthSwapchainMETA>(rt.lookup("xrCreateEnvironmentDepthSwapchainMETA"));
    const auto state = reinterpret_cast<PFN_xrGetEnvironmentDepthSwapchainStateMETA>(
        rt.lookup("xrGetEnvironmentDepthSwapchainStateMETA"));
    const auto enumerate = reinterpret_cast<PFN_xrEnumerateEnvironmentDepthSwapchainImagesMETA>(
        rt.lookup("xrEnumerateEnvironmentDepthSwapchainImagesMETA"));
    const auto run =
        reinterpret_cast<PFN_xrStartEnvironmentDepthProviderMETA>(rt.lookup("xrStartEnvironmentDepthProviderMETA"));
    if (!create || !createChain || !state || !enumerate || !run) {
        give_up(rt, binding, "the runtime misses functions of XR_META_environment_depth");
        return false;
    }
    if (provider_ == XrEnvironmentDepthProviderMETA{}) {
        const XrEnvironmentDepthProviderCreateInfoMETA info{XR_TYPE_ENVIRONMENT_DEPTH_PROVIDER_CREATE_INFO_META,
                                                            nullptr, 0};
        XrResult r = create(session, &info, &provider_);
        if (!succeeded(r)) {
            provider_ = {};
            give_up(rt, binding, rt.failure("xrCreateEnvironmentDepthProviderMETA", r).message);
            return false;
        }
        const XrEnvironmentDepthSwapchainCreateInfoMETA chain{XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_CREATE_INFO_META,
                                                              nullptr, 0};
        r = createChain(provider_, &chain, &swapchain_);
        if (!succeeded(r)) {
            swapchain_ = {};
            give_up(rt, binding, rt.failure("xrCreateEnvironmentDepthSwapchainMETA", r).message);
            return false;
        }
        XrEnvironmentDepthSwapchainStateMETA size{XR_TYPE_ENVIRONMENT_DEPTH_SWAPCHAIN_STATE_META, nullptr, 0, 0};
        r = state(swapchain_, &size);
        if (!succeeded(r) || size.width == 0 || size.height == 0 || size.width > std::uint32_t(real_depth::kMaxSide) ||
            size.height > std::uint32_t(real_depth::kMaxSide)) {
            give_up(rt, binding, "the runtime gives no size for its depth images");
            return false;
        }
        width_ = static_cast<int>(size.width);
        height_ = static_cast<int>(size.height);
        const XrEnvironmentDepthSwapchainMETA made = swapchain_;
        images_ = binding.depth_images(
            [enumerate, made](std::uint32_t capacity, std::uint32_t* count, XrSwapchainImageBaseHeader* images) {
                return enumerate(made, capacity, count, images);
            },
            width_, height_);
        if (images_.empty()) {
            give_up(rt, binding, "the graphics API cannot read the runtime's depth images");
            return false;
        }
        handsKept_ = true;
    }
    const XrResult r = run(provider_);
    if (!succeeded(r)) {
        give_up(rt, binding, rt.failure("xrStartEnvironmentDepthProviderMETA", r).message);
        return false;
    }
    running_ = true;
    return true;
}

void SessionDepth::update(Runtime& rt, XrSession session, XrSpace origin, XrTime time, bool wanted, bool hands,
                          GraphicsBinding& binding, FrameData& data) {
    if (!supported_) return;
    if (!wanted) {
        if (running_) {
            if (const auto stop = reinterpret_cast<PFN_xrStopEnvironmentDepthProviderMETA>(
                    rt.lookup("xrStopEnvironmentDepthProviderMETA")))
                stop(provider_);
            running_ = false;
        }
        return;
    }
    if (!running_ && !start(rt, session, binding)) return;
    if (handRemoval_ && handsKept_ != hands) {
        if (const auto set = reinterpret_cast<PFN_xrSetEnvironmentDepthHandRemovalMETA>(
                rt.lookup("xrSetEnvironmentDepthHandRemovalMETA"))) {
            const XrEnvironmentDepthHandRemovalSetInfoMETA info{XR_TYPE_ENVIRONMENT_DEPTH_HAND_REMOVAL_SET_INFO_META,
                                                                nullptr, hands ? 0u : 1u};
            const XrResult r = set(provider_, &info);
            if (!succeeded(r)) FA_WARN("xr", "{}", rt.failure("xrSetEnvironmentDepthHandRemovalMETA", r).message);
        }
        handsKept_ = hands;
    }
    if (!data.shouldRender) return;
    const auto acquire =
        reinterpret_cast<PFN_xrAcquireEnvironmentDepthImageMETA>(rt.lookup("xrAcquireEnvironmentDepthImageMETA"));
    if (!acquire) return;
    XrEnvironmentDepthImageAcquireInfoMETA info{XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_ACQUIRE_INFO_META, nullptr, origin,
                                                time};
    XrEnvironmentDepthImageMETA image{};
    image.type = XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_META;
    for (XrEnvironmentDepthImageViewMETA& view : image.views) view.type = XR_TYPE_ENVIRONMENT_DEPTH_IMAGE_VIEW_META;
    XrResult r = XR_SUCCESS;
    {
        // As around the swapchains' images: the runtime may use the graphics queue here.
        const std::unique_lock<std::mutex> queue = binding.queue_lock();
        r = acquire(provider_, &info, &image);
    }
    if (r == XR_ENVIRONMENT_DEPTH_NOT_AVAILABLE_META) return;
    if (!succeeded(r)) {
        give_up(rt, binding, rt.failure("xrAcquireEnvironmentDepthImageMETA", r).message);
        return;
    }
    const bool sound = image.swapchainIndex < images_.size() && std::isfinite(image.nearZ) && image.nearZ > 0.0f &&
                       usable(image.views[0].fov) && usable(image.views[1].fov);
    if (!sound) {
        if (!warnedUnsound_)
            FA_WARN("xr", "the headset gave a depth image of the surroundings with an impossible index, near distance "
                          "or field of view: images like it are left out, and the room's surfaces hide instead");
        warnedUnsound_ = true;
        return;
    }
    auto picture = std::make_shared<real_depth::Picture>();
    picture->width = width_;
    picture->height = height_;
    picture->image = images_[image.swapchainIndex];
    picture->nearZ = image.nearZ;
    picture->farZ = std::isfinite(image.farZ) ? image.farZ : 0.0f;  // +infinity: no far plane, the picture's 0
    picture->serial = ++serial_;
    for (std::size_t i = 0; i < 2; ++i) {
        real_depth::View& view = data.depth.views[i];
        const XrEnvironmentDepthImageViewMETA& in = image.views[i];
        view.pose = pose_from(in.pose, XR_SPACE_LOCATION_ORIENTATION_VALID_BIT | XR_SPACE_LOCATION_POSITION_VALID_BIT);
        view.left = in.fov.angleLeft;
        view.right = in.fov.angleRight;
        view.up = in.fov.angleUp;
        view.down = in.fov.angleDown;
    }
    data.depth.picture = std::move(picture);
}

void SessionDepth::give_up(Runtime& rt, GraphicsBinding& binding, const std::string& why) {
    FA_WARN("xr", "the headset's depth of the surroundings is off, so the room's surfaces hide instead: {}", why);
    destroy(rt, binding);
    supported_ = false;
}

void SessionDepth::destroy(Runtime& rt, GraphicsBinding& binding) {
    if (running_) {
        if (const auto stop = reinterpret_cast<PFN_xrStopEnvironmentDepthProviderMETA>(
                rt.lookup("xrStopEnvironmentDepthProviderMETA")))
            stop(provider_);
        running_ = false;
    }
    binding.depth_closing();
    images_.clear();
    if (swapchain_ != XrEnvironmentDepthSwapchainMETA{}) {
        if (const auto f = reinterpret_cast<PFN_xrDestroyEnvironmentDepthSwapchainMETA>(
                rt.lookup("xrDestroyEnvironmentDepthSwapchainMETA")))
            f(swapchain_);
        swapchain_ = {};
    }
    if (provider_ != XrEnvironmentDepthProviderMETA{}) {
        if (const auto f = reinterpret_cast<PFN_xrDestroyEnvironmentDepthProviderMETA>(
                rt.lookup("xrDestroyEnvironmentDepthProviderMETA")))
            f(provider_);
        provider_ = {};
    }
}

}  // namespace fa::xr
