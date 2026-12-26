// A headset's images (docs/design/XR.md, "Images"): the renderer's graphics binding of a session. It makes the runtime's
// swapchains, imports their images into the GPU layer and copies the two eyes of each frame into them. Direct3D 11,
// Direct3D 12, Vulkan and desktop OpenGL; no header of those APIs or of OpenXR's SDK is needed. Every call is on the
// render thread, which is the session's thread.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <utility>

#include "fa/platform/xr_binding.h"
#include "fa/render/renderer.h"

namespace fa::gpu {
struct AdapterRequest;
}

namespace fa::render {

enum class XrApi : std::uint8_t { D3d11, D3d12, Vulkan, OpenGL, OpenGLES };

// The API a session uses with a renderer of `backend`; nullopt where no headset runtime takes images from it (Metal,
// OpenGL ES outside Android, WebGL, the recording backend).
std::optional<XrApi> xr_api_of(GpuBackend backend);

// A Windows LUID (low, high).
using XrLuid = std::pair<std::uint32_t, std::int32_t>;

// An error naming both cards when `device`'s LUID is known and is not the headset's.
Result<void> xr_same_adapter(bool deviceLuidValid, XrLuid device, XrLuid headset, std::string_view deviceName,
                             std::string_view headsetName);

class XrGraphics : public xr::GraphicsBinding {
public:
    // What the renderer's device has to be made like (RendererDesc::gpuAdapter), asked of the runtime by
    // requirements() before the device exists. Null when there is nothing to ask of it. Its calls need this object and
    // the runtime requirements() was given.
    virtual std::shared_ptr<const gpu::AdapterRequest> adapter_request() = 0;
    // The headset's card on Direct3D, after requirements().
    virtual std::optional<XrLuid> adapter_luid() const = 0;
    // The renderer whose eyes fill the images, set before the session starts; it has to outlive the session.
    virtual void attach(Renderer* renderer) = 0;
    // factoria.json xr.renderScale, set before the session starts: the first swapchains are made at this much of the
    // headset's recommended size, the size the eyes are drawn at. Later ones take the size of the pictures.
    virtual void set_first_size_scale(double scale) = 0;
    // After the runtime's calls of a frame: on OpenGL the runtime shares the context, so the GPU layer forgets the
    // state it remembers. Nothing elsewhere.
    virtual void restore_state() = 0;
    // Why the session takes no layer for the screen-space panel ("" = it does): the runtime refused its swapchain.
    virtual std::string panel_block() const = 0;
    // Why the session takes no depth of the eyes ("" = it does): no XR_KHR_composition_layer_depth, no 32-bit float
    // depth image, or a swapchain it refused. depth_sent: the projection layer of the last frame carried it.
    virtual std::string depth_block() const = 0;
    virtual bool depth_sent() const = 0;
};

// One per renderer: it may serve one session after another.
// In a browser there is no OpenXR runtime to serve, so it is null.
std::shared_ptr<XrGraphics> make_xr_graphics(XrApi api);

}  // namespace fa::render
