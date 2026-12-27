// The compositor::Host of visionOS: Compositor Services' layer renderer for the frames, ARKit for the device's pose.
// Objective-C++ only; app_visionos.mm makes one for the immersive space and runs the loop on the same thread.
#pragma once

#import <CompositorServices/CompositorServices.h>

#include <memory>

#include "xr/xr_compositor.h"

namespace fa::xr::compositor {

class VisionHost : public Host {
public:
    // Frames asked of the compositor so far: the shell submits one of its own when the engine asked for none.
    virtual u64 frames_begun() const = 0;
    // A whole frame with nothing of the game in it: black, or the room in a mixed immersion.
    virtual void idle_frame() = 0;
};

std::shared_ptr<VisionHost> make_vision_host(cp_layer_renderer_t layer, bool mixed);

}  // namespace fa::xr::compositor
