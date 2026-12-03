#include "fa/core/speed_watch.h"

#include <algorithm>
#include <cmath>

namespace fa {

void SpeedWatch::reset_window() {
    havePrev_ = false;
    sumSteady_ = sumPlatform_ = sumWall_ = 0;
}

bool SpeedWatch::feed(const ClockSample& s) {
    if (s.platform < 0) return false;  // no second clock on this platform: nothing to compare
    if (!havePrev_) {
        prev_ = s;
        havePrev_ = true;
        return false;
    }
    const double dS = s.steady - prev_.steady, dP = s.platform - prev_.platform, dW = s.wall - prev_.wall;
    prev_ = s;
    // A step that went backwards or lasted long (sleep, debugger break, a stalled process) says nothing about speed: the
    // clocks disagree about how long the machine was away. Drop it, keep the window going.
    if (dS < 0 || dP < 0 || dS > kMaxStep || dP > kMaxStep) return false;
    sumSteady_ += dS;
    sumPlatform_ += dP;
    // The wall clock only counts while it moved like a clock (a step of more than a second is the user or NTP).
    if (std::fabs(dW - dP) < 1.0) sumWall_ += dW;
    const double span = std::max(sumSteady_, sumPlatform_);
    if (span < kWindow) return false;

    const double ratio = sumPlatform_ > 0 ? sumSteady_ / sumPlatform_ : 1.0;
    const bool off = ratio > kThreshold || ratio < 1.0 / kThreshold;
    verdict_.ratio = std::round(ratio * 1000.0) / 1000.0;
    ++verdict_.windows;
    const double toSteady = std::fabs(sumWall_ - sumSteady_), toPlatform = std::fabs(sumWall_ - sumPlatform_);
    if (!s.wallIsIndependent || sumWall_ <= 0 || std::fabs(toSteady - toPlatform) < 0.02 * span)
        verdict_.voter = "none";
    else
        verdict_.voter = toSteady < toPlatform ? "steady" : "platform";
    sumSteady_ = sumPlatform_ = sumWall_ = 0;

    const bool before = verdict_.suspected;
    offWindows_ = off ? offWindows_ + 1 : 0;
    if (offWindows_ >= kWindowsToSuspect)
        verdict_.suspected = true;
    else if (!off)
        verdict_.suspected = false;
    return verdict_.suspected != before;
}

}  // namespace fa
