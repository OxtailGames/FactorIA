// The engine's own frames on Android while a headset session exists (headset_pump_android.cpp). Android only; every call
// is made on sokol_app's loop thread, the frame thread.
#pragma once

#include "fa/platform/app.h"

namespace fa {

// Starts, changes or stops the ticks. Returns true while nothing is to be presented to the flat window.
bool headset_pump_set(HeadsetFrames frames);
// Our ticks run the game: a frame sokol_app starts runs nothing.
bool headset_pump_pacing();
void headset_pump_stop();  // the game ends: no more frames of ours

void app_headset_frame();  // app.cpp: one frame of the game, timed by the monotonic clock

}  // namespace fa
