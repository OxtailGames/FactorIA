// Draw on demand (AppDesc::needs_frame) in the window's loop: what on_init, on_frame and the events of app.cpp call.
// Private to fa_platform. Main thread only.
#pragma once

#include <functional>

#include "fa/platform/frame_pacer.h"

namespace fa::frame_loop {

// From on_init: `needs` empty, or a platform that cannot skip a frame, leaves the loop as it was.
void start(std::function<FrameRequest()> needs, const FramePacerSettings& settings);
void stop();

// The start of one turn of the loop (sokol_app's frame callback). False: no frame now, the turn has slept or stopped the
// display's callbacks. True: run one; `dt`, sokol_app's frame duration on entry, becomes the time since the last frame
// when the loop slept in between.
bool begin_turn(double& dt);
// The frame begin_turn asked for has run.
void end_frame();

}  // namespace fa::frame_loop
