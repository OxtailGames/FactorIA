#include <fa/platform/frame_pacer.h>

#include <algorithm>

namespace fa {

void FramePacer::event(double now) {
    framesLeft_ = settings_.lingerFrames;
    lingerUntil_ = now + settings_.lingerSeconds;
}

FramePacer::Step FramePacer::step(double now, const FrameRequest& request, bool woken, bool hidden) {
    woken_ = woken_ || woken;
    // The app answers "in so many seconds" on every turn, so the earliest answer since the last frame is what counts:
    // "half a second from now", said again after half a second asleep, does not push the frame away.
    if (request.wakeIn >= 0.0) {
        const double at = now + request.wakeIn;
        deadline_ = deadline_ < 0.0 ? at : std::min(deadline_, at);
    }
    const bool must = request.always || request.work || woken_;
    if (!must) {
        const bool due = deadline_ >= 0.0 && now >= deadline_;
        const bool wanted = request.animate || framesLeft_ > 0 || now < lingerUntil_ || due;
        if (!wanted) return {false, deadline_ < 0.0 ? -1.0 : deadline_ - now};
        const double next =
            lastFrame_ + (request.hiddenSeconds >= 0.0 ? request.hiddenSeconds : settings_.hiddenSeconds);
        if (hidden && now < next) return {false, next - now};
    }
    lastFrame_ = now;
    if (woken_)
        framesLeft_ = std::max(framesLeft_, settings_.wakeFrames);
    else if (framesLeft_ > 0)
        --framesLeft_;
    deadline_ = -1.0;
    woken_ = false;
    return {true, 0.0};
}

}  // namespace fa
