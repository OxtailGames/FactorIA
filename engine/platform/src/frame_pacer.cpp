#include <fa/platform/frame_pacer.h>

#include <algorithm>

namespace fa {

const char* frame_cause_name(FrameCause cause) {
    switch (cause) {
        case FrameCause::None: return "none";
        case FrameCause::Always: return "always";
        case FrameCause::Work: return "work";
        case FrameCause::Wake: return "wake";
        case FrameCause::Animate: return "animate";
        case FrameCause::Settle: return "settle";
        case FrameCause::Deadline: return "deadline";
    }
    return "none";
}

void FramePacer::event(double now, const char* owner) {
    framesLeft_ = settings_.lingerFrames;
    lingerUntil_ = now + settings_.lingerSeconds;
    settleBy_ = owner;
}

void FramePacer::glance(double now, const char* owner, bool settled) {
    if (settled) {
        lingerUntil_ = now;
        framesLeft_ = settings_.glanceFrames;
    } else {
        framesLeft_ = std::max(framesLeft_, settings_.glanceFrames);
    }
    settleBy_ = owner;
}

FramePacer::Step FramePacer::step(double now, const FrameRequest& request, bool woken, bool hidden,
                                  const char* wokenBy) {
    if (woken && !woken_) wokenBy_ = wokenBy;
    woken_ = woken_ || woken;
    // The app answers "in so many seconds" on every turn, so the earliest answer since the last frame is what counts:
    // "half a second from now", said again after half a second asleep, does not push the frame away.
    if (request.wakeIn >= 0.0) {
        const double at = now + request.wakeIn;
        if (deadline_ < 0.0 || at < deadline_) {
            deadline_ = at;
            deadlineBy_ = request.wakeOwner ? request.wakeOwner : "app";
        }
    }
    const bool must = request.always || request.work || woken_;
    const bool due = deadline_ >= 0.0 && now >= deadline_;
    const bool settling = framesLeft_ > 0 || now < lingerUntil_;
    if (!must) {
        const bool wanted = request.animate || settling || due;
        if (!wanted) return {false, deadline_ < 0.0 ? -1.0 : deadline_ - now};
        const double next =
            lastFrame_ + (request.hiddenSeconds >= 0.0 ? request.hiddenSeconds : settings_.hiddenSeconds);
        if (hidden && now < next) return {false, next - now};
    }
    Step out{true, 0.0};
    if (request.always) {
        out.cause = FrameCause::Always;
        out.owner = "app";
    } else if (request.work) {
        out.cause = FrameCause::Work;
        out.owner = request.workOwner ? request.workOwner : "app";
    } else if (woken_) {
        out.cause = FrameCause::Wake;
        out.owner = wokenBy_;
    } else if (request.animate) {
        out.cause = FrameCause::Animate;
        out.owner = request.animateOwner ? request.animateOwner : "app";
    } else if (due && !settling) {
        out.cause = FrameCause::Deadline;
        out.owner = deadlineBy_;
    } else if (settling) {
        out.cause = FrameCause::Settle;
        out.owner = settleBy_;
    }
    lastFrame_ = now;
    if (woken_) {
        framesLeft_ = std::max(framesLeft_, settings_.wakeFrames);
        settleBy_ = wokenBy_;
    } else if (framesLeft_ > 0) {
        --framesLeft_;
    }
    deadline_ = -1.0;
    woken_ = false;
    return out;
}

}  // namespace fa
