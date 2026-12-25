// The Android loop's decision while a headset session exists (headset_pacing.h).
#include <doctest.h>

#include <utility>

#include "headset_pacing.h"

using fa::HeadsetFrames;
using fa::HeadsetTick;
using fa::headset_tick;

TEST_CASE("headset pacing: without a session the loop is sokol_app's alone") {
    for (const bool resumed : {false, true})
        for (const bool focused : {false, true})
            for (const bool surface : {false, true}) {
                const HeadsetTick t = headset_tick(HeadsetFrames::Off, resumed, focused, surface);
                CHECK(t.intervalNs == 0);
                CHECK_FALSE(t.runFrame);
                CHECK_FALSE(t.holdWindow);
            }
}

TEST_CASE("headset pacing: while the headset paces, frames come back to back whatever the window does") {
    for (const bool resumed : {false, true})
        for (const bool focused : {false, true})
            for (const bool surface : {false, true}) {
                const HeadsetTick t = headset_tick(HeadsetFrames::Pacing, resumed, focused, surface);
                CHECK(t.intervalNs == 1);
                CHECK(t.runFrame);
                CHECK(t.holdWindow);
            }
}

TEST_CASE("headset pacing: a waiting session is run also when sokol_app gives no frames") {
    // sokol_app starts frames: ours only watch.
    const HeadsetTick front = headset_tick(HeadsetFrames::Waiting, true, true, true);
    CHECK(front.intervalNs == fa::kHeadsetWaitingNs);
    CHECK_FALSE(front.runFrame);
    CHECK_FALSE(front.holdWindow);
    // Without focus or without a window it starts none: the session still has to hear the runtime.
    for (const auto& [focused, surface] : {std::pair{false, true}, std::pair{true, false}}) {
        const HeadsetTick t = headset_tick(HeadsetFrames::Waiting, true, focused, surface);
        CHECK(t.intervalNs == fa::kHeadsetWaitingNs);
        CHECK(t.runFrame);
        CHECK(t.holdWindow);
    }
    // Paused: xrEndSession still has to be called, at a slower beat.
    const HeadsetTick paused = headset_tick(HeadsetFrames::Waiting, false, false, false);
    CHECK(paused.intervalNs == fa::kHeadsetPausedNs);
    CHECK(paused.runFrame);
    CHECK(paused.intervalNs > fa::kHeadsetWaitingNs);
}
