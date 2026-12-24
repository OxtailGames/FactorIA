// One swapchain of a session: the images a graphics binding draws into. acquire() then release(), once per frame.
#pragma once

#include <cstdint>
#include <mutex>

#include "fa/core/types.h"
#include "fa/platform/openxr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

class Swapchain {
public:
    Swapchain() = default;
    Swapchain(Swapchain&& other) noexcept;
    Swapchain& operator=(Swapchain&& other) noexcept;
    Swapchain(const Swapchain&) = delete;
    Swapchain& operator=(const Swapchain&) = delete;
    ~Swapchain() { destroy(); }

    // The runtime has to outlive the swapchain, and destroy() comes before the session's end.
    static Result<Swapchain> create(Runtime& runtime, openxr::XrSession session,
                                    const openxr::XrSwapchainCreateInfo& info);
    openxr::XrSwapchain handle() const { return handle_; }
    Result<u32> image_count() const;
    // Fills an array of `count` XrSwapchainImage*KHR structures of the graphics API (their `type` already set).
    Result<void> images(openxr::XrSwapchainImageBaseHeader* first, u32 count) const;
    // The index of the image to draw into, once it is free (waits for it). `queue`: held for the acquire only, not
    // for the wait (GraphicsBinding::queue_lock).
    Result<u32> acquire(std::unique_lock<std::mutex> queue = {});
    Result<void> release();  // the image is drawn
    void destroy();

private:
    Runtime* runtime_ = nullptr;
    openxr::XrSwapchain handle_{};
    bool acquired_ = false;
};

}  // namespace fa::xr
