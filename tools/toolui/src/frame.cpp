// When the window has to be built and drawn again (docs/design/TOOLUI.md, "Draw on demand"). Time is what the host
// gives: no clock here.
#include <algorithm>
#include <cmath>
#include <limits>

#include "fa/toolui/tree.h"
#include "input_state.h"

namespace fa::toolui {

namespace {

constexpr double kLongestAnimation = 1.0;
constexpr double kLongestWait = 24.0 * 60.0 * 60.0;

struct Animation {
    float from = 0.0f, to = 0.0f;
    double start = 0.0, seconds = 0.0;
    bool set = false;

    float at(double now) const {
        if (seconds <= 0.0 || now >= start + seconds) return to;
        const float t = static_cast<float>(std::max(0.0, now - start) / seconds);
        const float eased = 1.0f - (1.0f - t) * (1.0f - t) * (1.0f - t);
        return from + (to - from) * eased;
    }
};

}  // namespace

void Ui::invalidate() {
    io_->dirty.store(true);
    if (io_->wake) io_->wake();
}

void Ui::set_wake(std::function<void()> wake) { io_->wake = std::move(wake); }

double Ui::now() const { return io_->now; }

void Ui::wake_in(double seconds) {
    if (!std::isfinite(seconds)) return;
    io_->wakeAt = std::min(io_->wakeAt, io_->now + std::clamp(seconds, 0.0, kLongestWait));
}

float Ui::animate(std::string_view id, float target, double seconds) {
    InputState& io = *io_;
    if (!std::isfinite(target)) target = 0.0f;
    Animation& a = state<Animation>(id);
    const bool still = io.settings.reduceMotion || !std::isfinite(seconds) || seconds <= 0.0;
    if (!a.set || still) {
        a = {target, target, io.now, 0.0, true};
        return target;
    }
    if (target != a.to) a = {a.at(io.now), target, io.now, std::min(seconds, kLongestAnimation), true};
    if (io.now < a.start + a.seconds) io.animating = true;
    return a.at(io.now);
}

bool Ui::caret_visible() const {
    const InputState& io = *io_;
    const double since = std::max(0.0, io.now - io.blinkFrom);
    if (since >= kBlinkStops) return true;
    return static_cast<long long>(since / kBlinkSeconds) % 2 == 0;
}

FrameNeed Ui::next_frame(double now, const DrawSize& frame) {
    InputState& io = *io_;
    if (std::isfinite(now) && now > io.now) io.now = now;
    finger_held();
    FrameNeed need;
    const bool resized =
        frame.width != io.frame.width || frame.height != io.frame.height || frame.scale != io.frame.scale;
    need.work = build_ == 0 || io.dirty.load() || io.again || resized || io.now >= io.wakeAt ||
                strings_.generation() != io.stringsGeneration;
    need.animate = io.animating;
    need.build = need.work || io.animating;
    need.draw = need.build || io.hasLive;
    if (io.hasLive) need.animate = true;

    double wake = io.wakeAt - io.now;
    if (text_input().wanted) {
        const double since = std::max(0.0, io.now - io.blinkFrom);
        const bool visible = caret_visible();
        if (visible != io.caretDrawn) {
            io.caretDrawn = visible;
            need.draw = true;
        }
        if (since < kBlinkStops) {
            const double next = (std::floor(since / kBlinkSeconds) + 1.0) * kBlinkSeconds;
            wake = std::min(wake, std::min(next, kBlinkStops) - since);
        }
    }
    if (io.spinning) {  // painted again at each step, without a build
        const double step = std::floor(io.now * kSpinSteps);
        if (step != io.spinDrawn) {
            io.spinDrawn = step;
            need.draw = true;
        }
        wake = std::min(wake, std::max(0.001, (step + 1.0) / kSpinSteps - io.now));
    }
    if (need.build || need.animate) wake = 0.0;
    need.wakeIn = std::isfinite(wake) ? std::max(0.0, wake) : -1.0;
    return need;
}

}  // namespace fa::toolui
