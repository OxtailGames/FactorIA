// What a headset's frames cost and whether they are met (docs/XR.md, "Frame timing"), and the foveation level that
// follows that load (xr.foveation "dynamic"). Pure: it is fed numbers once per headset frame and reads no clock, and
// nothing of the simulation reads it.
#pragma once

#include <optional>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct XrFrameSample {
    i64 displayTime = 0;    // when the frame will be seen, in nanoseconds; 0: the runtime did not say
    i64 displayPeriod = 0;  // nanoseconds between two refreshes of the display
    bool drawn = false;     // the runtime asked for a picture: a frame that is not drawn is never missed
    int refreshesPerFrame = 1;  // 2 while the game renders at half the display's rate
    std::optional<double> waitMs;     // in xrWaitFrame, waiting for the headset
    std::optional<double> cpuMs;      // from there to the frame handed back
    std::optional<double> latencyMs;  // from the pose being asked to the picture being seen
};

class XrTiming {
public:
    static constexpr int kMostLevel = 3;

    void reset() { *this = XrTiming{}; }
    void frame(const XrFrameSample& sample);
    void gpu(double ms);  // a measured GPU time of a frame (a few frames late)

    double period_ms() const { return periodMs_; }  // of the display; 0 before the first frame that said it
    double budget_ms() const { return periodMs_ * refreshes_; }  // what one frame of the game has
    i64 frames() const { return frames_; }
    i64 missed() const { return missed_; }  // refreshes of the display that had no new frame, each counted once
    std::optional<double> gpu_ms() const { return gpuMs_; }
    std::optional<double> cpu_ms() const { return cpuMs_; }
    // The level of xr.foveation "dynamic", 0 to 3: up while the GPU is near the budget (without GPU times: at a missed
    // frame), down after a long quiet stretch.
    int dynamic_level() const { return level_; }
    Json describe() const;  // xr.info "timing"

private:
    i64 lastDisplayTime_ = 0;
    i64 frames_ = 0;
    i64 missed_ = 0;
    double periodMs_ = 0;
    int refreshes_ = 1;
    std::optional<double> waitMs_, cpuMs_, gpuMs_, latencyMs_;  // smoothed
    int level_ = 1;
    int high_ = 0;  // frames in a row the load asks for a coarser level
    int low_ = 0;   // and for a finer one
    bool missedSinceGpu_ = false;
};

}  // namespace fa
