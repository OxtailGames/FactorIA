// What is behind a fa::xr::Session: OpenXR (xr_session.cpp) or a browser's WebXR (webxr.cpp), behind the same public
// types.
#pragma once

#include <memory>
#include <string>

#include "fa/platform/xr.h"

namespace fa::xr::detail {

class Backend {
public:
    virtual ~Backend() = default;  // ends everything
    virtual Result<void> open(const SessionOptions& options) = 0;
    virtual PollResult poll() = 0;
    virtual void stop() = 0;
    virtual void close() = 0;
    // True when a frame was begun; `serial` names it for end_frame.
    virtual bool begin_frame(FrameData& data, u64& serial) = 0;
    virtual Result<void> end_frame(u64 serial) = 0;
    // Session::latch, takes_eye_images, blends_by_depth and submit_eyes: only a backend over a compositor that takes
    // pictures needs them.
    virtual bool latch(u64 /*serial*/, FrameData& /*data*/) { return false; }
    virtual bool takes_eye_images() const { return false; }
    virtual bool blends_by_depth() const { return false; }
    virtual void submit_eyes(u64 /*serial*/, const EyeImages& /*images*/) {}
    virtual void haptic(Hand hand, float amplitude, float seconds, float frequency) = 0;
    virtual void stop_haptics(Hand hand) = 0;
    virtual SessionState state() const = 0;
    virtual bool running() const = 0;
    virtual Error error() const = 0;
    virtual Info info() const = 0;
    virtual bool pending() const { return false; }  // open() waits for a gesture of the player (a browser)
    virtual bool asking() const { return false; }   // of pending(): the browser is already asking the player
    virtual void relabel(const std::string&) {}
    virtual void set_passthrough(bool) {}  // a browser composites an AR layer by its alpha with nothing to say
    virtual void set_room_wanted(bool) {}
    virtual real_room::RoomPtr room() const { return nullptr; }
    virtual void set_depth_wanted(bool, bool) {}  // FrameData::depth is filled by begin_frame
    virtual void set_light_wanted(bool) {}        // FrameData::light likewise
    virtual Access access(Need) { return Access::Granted; }
    virtual bool anchor_request(const anchors::Request&) { return false; }
    virtual anchors::SetPtr anchors() const { return nullptr; }
};

}  // namespace fa::xr::detail

namespace fa::xr::web {
class Page;
}

namespace fa::xr::detail {
std::shared_ptr<Backend> make_web_backend(std::shared_ptr<web::Page> page);  // webxr.cpp
}  // namespace fa::xr::detail
