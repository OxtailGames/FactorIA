#include "xr_timing.h"

#include <algorithm>
#include <cmath>

namespace fa {

namespace {

// The dynamic foveation level: how long a load has to last before the level moves, in frames.
constexpr double kBusy = 0.85;  // of the budget: coarser
constexpr double kIdle = 0.60;  // finer
constexpr int kUpAfter = 30;
constexpr int kDownAfter = 180;
constexpr i64 kMostMissedAtOnce = 1000;      // a clock that jumps is not a million missed frames
constexpr i64 kMostLatency = 1'000'000'000;  // ns: a longer wait for a frame to be seen is a broken clock

void smooth(std::optional<double>& value, std::optional<double> sample) {
    if (!sample || !std::isfinite(*sample) || *sample < 0.0) return;
    value = value ? *value + 0.1 * (*sample - *value) : *sample;
}

double rounded(double v) { return std::round(v * 100.0) / 100.0; }

}  // namespace

void XrTiming::frame(const XrFrameSample& s) {
    if (s.displayPeriod > 0) periodMs_ = double(s.displayPeriod) * 1.0e-6;
    smooth(waitMs_, s.waitMs);
    smooth(cpuMs_, s.cpuMs);
    if (s.posesReadTime > 0 && s.displayTime > s.posesReadTime && s.displayTime - s.posesReadTime < kMostLatency)
        smooth(latencyMs_, double(s.displayTime - s.posesReadTime) * 1.0e-6);
    if (!s.drawn || s.displayPeriod <= 0) {
        lastDisplayTime_ = 0;  // nothing was due: the next drawn frame starts counting again
        return;
    }
    // Without a display time (a simulated headset, a runtime that does not say) no frame is counted or missed, and only
    // a GPU time says the load.
    const bool clocked = s.displayTime > 0;
    if (clocked) ++frames_;
    bool late = false;
    if (clocked && lastDisplayTime_ > 0 && s.displayTime > lastDisplayTime_) {
        // The runtime's prediction advances by one period per refresh, give or take a little.
        const i64 skipped = (s.displayTime - lastDisplayTime_ + s.displayPeriod / 2) / s.displayPeriod - 1;
        if (skipped > 0) {
            missed_ += std::min(skipped, kMostMissedAtOnce);
            late = true;
        }
    }
    lastDisplayTime_ = clocked ? s.displayTime : 0;
    if (!clocked && !gpuMs_) return;

    // The level: the GPU's share of the budget where it is measured, else the missed frames.
    const double budget = budget_ms();
    const bool busy = gpuMs_ && budget > 0 ? *gpuMs_ > kBusy * budget : late;
    const bool idle = gpuMs_ && budget > 0 ? *gpuMs_ < kIdle * budget : !late;
    high_ = busy ? high_ + 1 : 0;
    low_ = idle ? low_ + 1 : 0;
    const bool up = gpuMs_ ? high_ >= kUpAfter : late;
    if (up && level_ < kMostLevel) {
        ++level_;
        high_ = 0;
        low_ = 0;
    } else if (low_ >= kDownAfter && level_ > 0) {
        --level_;
        low_ = 0;
    }
}

void XrTiming::gpu(double ms) { smooth(gpuMs_, ms); }

Json XrTiming::describe() const {
    Json out = Json::object({{"frames", frames_}, {"missedFrames", missed_}});
    if (periodMs_ > 0) {
        out["periodMs"] = rounded(periodMs_);
        out["budgetMs"] = rounded(budget_ms());
    }
    if (waitMs_) out["waitMs"] = rounded(*waitMs_);
    if (cpuMs_) out["cpuMs"] = rounded(*cpuMs_);
    if (gpuMs_) out["gpuMs"] = rounded(*gpuMs_);
    // Said also when unknown: a runtime without the time conversion has no clock the poses can be dated on.
    out["latencyMs"] = latencyMs_ ? Json(rounded(*latencyMs_)) : Json("unknown");
    return out;
}

}  // namespace fa
