#include "frame_policy.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace fa::editor {

FrameRequest frame_request(const EditorActivity& a) {
    FrameRequest r;
    r.work = a.waiting;
    r.workOwner = a.waitingFor;
    r.animate = a.playing || a.held || a.moving;
    r.animateOwner = a.playing ? "play" : a.held ? "held" : a.movingBy;
    if (a.playing) r.hiddenSeconds = kPlaySeconds;  // covered or minimised, the game goes on at its speed
    auto sooner = [&](double seconds, const char* owner) {
        if (seconds < 0.0 || (r.wakeIn >= 0.0 && seconds >= r.wakeIn)) return;
        r.wakeIn = seconds;
        r.wakeOwner = owner;
    };
    if (a.job) sooner(kProgressSeconds, a.job);
    if (a.jobEnded) sooner(0.0, "job done");
    sooner(a.caretIn, "caret");
    sooner(a.toastIn, "toast");
    sooner(a.wakeIn, a.wakeOwner);
    return r;
}

bool wake_draws_scene(FrameCause cause, const char* owner) {
    if (cause == FrameCause::Wake) return true;
    if (cause != FrameCause::Deadline) return false;
    return !owner || (std::strcmp(owner, "caret") != 0 && std::strcmp(owner, "toast") != 0);
}

double caret_change_in(double anim, double idleSeconds) {
    constexpr double kShown = 0.8, kPeriod = 1.2, kPast = 0.002;  // a hair later, so the frame sees the change
    if (anim <= 0.0) return kShown - anim + kPast;
    const double phase = std::fmod(anim, kPeriod);
    const bool shown = phase <= kShown;
    if (shown && idleSeconds > kCaretRestSeconds) return -1.0;
    return (shown ? kShown : kPeriod) - phase + kPast;
}

FilesDue files_look(double age, bool changed, bool watched, double seconds) {
    if (age < 0.0) return {};
    if (!changed && age < seconds) return {false, watched ? -1.0 : seconds - age};
    if (changed && age < kFilesFloorSeconds) return {false, kFilesFloorSeconds - age};
    return {true, watched ? -1.0 : seconds};
}

FrameStep frame_step(double dt, double real, bool onDemand) {
    if (!onDemand || real < 0.0) return {dt, dt};
    return {real, real <= dt ? dt : std::min(real, kUiStepCap)};
}

void WakeList::begin_frame(double now) {
    ++frame_;
    std::erase_if(wakes_, [now](const Wake& w) { return w.at <= now; });
}

void WakeList::ask(const char* owner, double at) {
    for (Wake& w : wakes_) {
        if (std::strcmp(w.owner, owner) != 0) continue;
        if (w.frame != frame_ || at < w.at) w.at = at;
        w.frame = frame_;
        return;
    }
    wakes_.push_back({owner, at, frame_});
}

void WakeList::cancel(const char* owner) {
    std::erase_if(wakes_, [owner](const Wake& w) { return std::strcmp(w.owner, owner) == 0; });
}

bool WakeList::asked(const char* owner) const {
    return std::any_of(wakes_.begin(), wakes_.end(),
                       [owner](const Wake& w) { return std::strcmp(w.owner, owner) == 0; });
}

std::pair<double, const char*> WakeList::next() const {
    std::pair<double, const char*> out{-1.0, nullptr};
    for (const Wake& w : wakes_)
        if (!out.second || w.at < out.first) out = {w.at, w.owner};
    return out;
}

}  // namespace fa::editor
