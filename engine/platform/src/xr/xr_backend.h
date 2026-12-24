// What is behind a fa::xr::Session. The one backend today is OpenXR (xr_session.cpp); a browser's headset would be
// another, behind the same public types.
#pragma once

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
    virtual void haptic(Hand hand, float amplitude, float seconds, float frequency) = 0;
    virtual void stop_haptics(Hand hand) = 0;
    virtual SessionState state() const = 0;
    virtual bool running() const = 0;
    virtual Error error() const = 0;
    virtual Info info() const = 0;
};

}  // namespace fa::xr::detail
