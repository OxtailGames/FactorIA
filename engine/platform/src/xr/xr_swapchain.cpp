#include "fa/platform/xr_swapchain.h"

#include <utility>

namespace fa::xr {

using namespace openxr;

Swapchain::Swapchain(Swapchain&& other) noexcept
    : runtime_(std::exchange(other.runtime_, nullptr)), handle_(std::exchange(other.handle_, XrSwapchain{})),
      acquired_(std::exchange(other.acquired_, false)) {}

Swapchain& Swapchain::operator=(Swapchain&& other) noexcept {
    if (this != &other) {
        destroy();
        runtime_ = std::exchange(other.runtime_, nullptr);
        handle_ = std::exchange(other.handle_, XrSwapchain{});
        acquired_ = std::exchange(other.acquired_, false);
    }
    return *this;
}

Result<Swapchain> Swapchain::create(Runtime& runtime, XrSession session, const XrSwapchainCreateInfo& info) {
    Swapchain made;
    made.runtime_ = &runtime;
    const XrResult r = runtime.api.xrCreateSwapchain(session, &info, &made.handle_);
    if (!succeeded(r)) return runtime.failure("xrCreateSwapchain", r);
    return made;
}

Result<u32> Swapchain::image_count() const {
    if (!runtime_) return Error{"the swapchain was not created", ""};
    std::uint32_t count = 0;
    const XrResult r = runtime_->api.xrEnumerateSwapchainImages(handle_, 0, &count, nullptr);
    if (!succeeded(r)) return runtime_->failure("xrEnumerateSwapchainImages", r);
    return static_cast<u32>(count);
}

Result<void> Swapchain::images(XrSwapchainImageBaseHeader* first, u32 count) const {
    if (!runtime_) return Error{"the swapchain was not created", ""};
    std::uint32_t written = 0;
    const XrResult r = runtime_->api.xrEnumerateSwapchainImages(handle_, count, &written, first);
    if (!succeeded(r)) return runtime_->failure("xrEnumerateSwapchainImages", r);
    return {};
}

Result<u32> Swapchain::acquire(std::unique_lock<std::mutex> queue) {
    if (!runtime_) return Error{"the swapchain was not created", ""};
    std::uint32_t index = 0;
    XrSwapchainImageAcquireInfo acquireInfo{};
    acquireInfo.type = XR_TYPE_SWAPCHAIN_IMAGE_ACQUIRE_INFO;
    XrResult r = runtime_->api.xrAcquireSwapchainImage(handle_, &acquireInfo, &index);
    if (queue.owns_lock()) queue.unlock();  // the wait is not a use of the queue
    if (!succeeded(r)) return runtime_->failure("xrAcquireSwapchainImage", r);
    XrSwapchainImageWaitInfo wait{};
    wait.type = XR_TYPE_SWAPCHAIN_IMAGE_WAIT_INFO;
    wait.timeout = XR_INFINITE_DURATION;
    r = runtime_->api.xrWaitSwapchainImage(handle_, &wait);
    if (!succeeded(r)) return runtime_->failure("xrWaitSwapchainImage", r);
    acquired_ = true;
    return static_cast<u32>(index);
}

Result<void> Swapchain::release() {
    if (!runtime_ || !acquired_) return Error{"no image of the swapchain is acquired", ""};
    XrSwapchainImageReleaseInfo info{};
    info.type = XR_TYPE_SWAPCHAIN_IMAGE_RELEASE_INFO;
    const XrResult r = runtime_->api.xrReleaseSwapchainImage(handle_, &info);
    if (!succeeded(r)) return runtime_->failure("xrReleaseSwapchainImage", r);
    acquired_ = false;
    return {};
}

void Swapchain::destroy() {
    if (runtime_ && handle_ != XrSwapchain{}) runtime_->api.xrDestroySwapchain(handle_);
    runtime_ = nullptr;
    handle_ = XrSwapchain{};
    acquired_ = false;
}

}  // namespace fa::xr
