// The real world behind the eyes' images of an OpenXR session (docs/design/XR.md, "Seeing through"): a blend mode of
// the runtime that sees through, else the layer of XR_FB_passthrough under the game's, else clear glasses.
#pragma once

#include <string>
#include <vector>

#include "fa/platform/openxr.h"
#include "fa/platform/xr.h"
#include "fa/platform/xr_runtime.h"

namespace fa::xr {

void add_passthrough_extensions(std::vector<std::string>& extensions);

class SessionPassthrough {
public:
    // The session exists and `info.blendModes` is filled: says in info.passthrough how this headset sees through.
    void create(const Runtime& rt, openxr::XrSystemId system, Info& info);
    // What xrEndFrame takes for a frame that is to show the real world (`on`), where `opaque` is what it takes else.
    openxr::XrEnvironmentBlendMode blend(openxr::XrEnvironmentBlendMode opaque, bool on) const;
    // The layer that goes under the game's for this frame, or null. Starts and pauses the cameras as `on` changes; a
    // runtime that refuses is warned about once, and info.passthrough says nothing from then on.
    const openxr::XrCompositionLayerBaseHeader* layer(Runtime& rt, openxr::XrSession session, bool on, Info& info);
    void destroy(Runtime& rt);  // before xrDestroySession

private:
    enum class Method { None, AlphaBlend, Additive, Layer };
    bool start(Runtime& rt, openxr::XrSession session, Info& info);

    Method method_ = Method::None;
    bool running_ = false;
    openxr::XrPassthroughFB passthrough_{};
    openxr::XrPassthroughLayerFB layer_{};
    openxr::XrCompositionLayerPassthroughFB composition_{};
};

}  // namespace fa::xr
