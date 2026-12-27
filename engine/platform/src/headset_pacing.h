// The Android loop while a headset session exists, as a pure decision (headset_pump_android.cpp acts on it).
#pragma once

#include <cstdint>

#include "fa/platform/app.h"

namespace fa {

// How often the engine's own ticks come while a session waits: often enough that xrPollEvent moves the session on
// (ready, stopping), slow enough not to drain a headset that sleeps with the app paused.
inline constexpr std::int64_t kHeadsetWaitingNs = 20'000'000;  // resumed
inline constexpr std::int64_t kHeadsetPausedNs = 100'000'000;

struct HeadsetTick {
    std::int64_t intervalNs = 0;  // between the engine's own ticks; 0: none
    bool runFrame = false;        // this tick runs a frame of the game
    bool holdWindow = false;      // nothing is presented to the flat window
};

// `resumed`, `focused` and `surface` are the three things sokol_app wants before it starts a frame. Pacing: our ticks come
// back to back and xrWaitFrame paces them; sokol_app's frames, if it starts any, run nothing. Waiting: sokol_app's
// frames drive the game whenever it starts them, and our ticks do when it does not.
constexpr HeadsetTick headset_tick(HeadsetFrames frames, bool resumed, bool focused, bool surface) {
    switch (frames) {
        case HeadsetFrames::Off: break;
        case HeadsetFrames::Waiting: {
            const bool ours = !(resumed && focused && surface);
            return {resumed ? kHeadsetWaitingNs : kHeadsetPausedNs, ours, ours};
        }
        case HeadsetFrames::Pacing: return {1, true, true};  // 1 ns: due again as soon as the looper has been polled
    }
    return {};
}

}  // namespace fa
