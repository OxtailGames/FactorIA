// UiMeter (a bar with a trailing segment) and NumberCounter (a Text that counts), advanced every frame by UiSystem::update with
// its dt. Both keep their animation state in runtime fields of the component, which are never saved. Deterministic: only the dt
// sequence and the component decide, plain float / double arithmetic, no clock and no random numbers.
#include <algorithm>
#include <array>
#include <charconv>
#include <cmath>

#include "fa/core/log.h"
#include "fa/core/number_format.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_clip.h"
#include "ui_internal.h"

namespace fa {
namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

// The fraction 0..1 of the bar `value` fills.
float fraction_of(const UiMeter& m) {
    const float lo = finite_or(m.min, 0.0f), hi = finite_or(m.max, 1.0f);
    if (!(hi > lo) || !std::isfinite(m.value)) return 0.0f;
    return std::clamp((m.value - lo) / (hi - lo), 0.0f, 1.0f);
}

// Removes the sign of a "-0" / "-0.00": a number that rounds to zero is not negative.
void strip_negative_zero(std::string& s) {
    if (s.empty() || s[0] != '-') return;
    for (const char ch : s)
        if (ch >= '1' && ch <= '9') return;
    s.erase(0, 1);
}

std::string format_counter(const NumberCounter& c, double v, const std::string& language) {
    const int decimals = std::clamp<int>(c.decimals, 0, 9);
    std::string num;
    if (c.thousandsSeparator) {
        num = format_number(v, decimals, language);
    } else {
        std::array<char, 400> buf{};
        const auto r = std::to_chars(buf.data(), buf.data() + buf.size(), v, std::chars_format::fixed, decimals);
        num.assign(buf.data(), r.ec == std::errc() ? r.ptr : buf.data());
    }
    strip_negative_zero(num);
    return c.prefix + num + c.suffix;
}

}  // namespace

void UiSystem::update_meters(World& w, float dt) {
    if (!w.any<UiMeter>()) return;
    dt = std::max(0.0f, finite_or(dt, 0.0f));
    const bool reduced = w.feel().reduce_motion();
    w.each<UiMeter>([&](Entity e, UiMeter& m) {
        if (!w.active_in_hierarchy(e)) return;
        const float t = fraction_of(m);
        if (!m.shownStarted) {  // the first value shows at once
            m.shownStarted = true;
            m.shownFill = m.shownOther = m.shownLast = t;
            m.shownWait = 0.0f;
            m.shownGaining = false;
            return;
        }
        if (t < m.shownLast) {  // a loss: the fill snaps, the lost part stays as the trail
            const float top = m.shownGaining ? m.shownFill : std::max(m.shownFill, m.shownOther);
            m.shownOther = std::max(top, t);
            m.shownFill = t;
            m.shownGaining = false;
            m.shownWait = std::max(0.0f, finite_or(m.trailDelay, 0.0f));
        } else if (t > m.shownLast) {  // a gain: the new part shows at once, the fill catches up
            if (!m.shownGaining) m.shownFill = std::min(m.shownFill, m.shownLast);  // a loss trail ends
            m.shownOther = t;
            m.shownGaining = true;
            m.shownWait = std::max(0.0f, finite_or(m.trailDelay, 0.0f));
        }
        m.shownLast = t;
        if (m.shownOther == m.shownFill) return;
        float left = dt;
        const float used = std::min(m.shownWait, left);
        m.shownWait -= used;
        left -= used;
        if (m.shownWait > 0.0f) return;
        const float speed = std::max(0.0f, finite_or(m.trailSpeed, 0.0f));
        if (reduced || !(speed > 0.0f)) {  // the segment ends at once (it showed the change for the delay)
            m.shownFill = m.shownOther = m.shownGaining ? m.shownOther : m.shownFill;
        } else if (m.shownGaining) {
            m.shownFill = std::min(m.shownOther, m.shownFill + speed * left);
        } else {
            m.shownOther = std::max(m.shownFill, m.shownOther - speed * left);
        }
        if (m.shownOther == m.shownFill) m.shownGaining = false;
    });
}

void UiSystem::update_counters(World& w, float dt) {
    if (!w.any<NumberCounter>()) return;
    dt = std::max(0.0f, finite_or(dt, 0.0f));
    const bool reduced = w.feel().reduce_motion();
    const std::string language = w.language();
    w.each<NumberCounter>([&](Entity e, NumberCounter& c) {
        Text* text = w.get<Text>(e);
        if (!text || !w.active_in_hierarchy(e)) return;
        const double v = std::isfinite(c.value) ? c.value : 0.0;
        c.finalText = format_counter(c, v, language);
        if (!c.started) {  // the first value shows at once
            c.started = true;
            c.shown = c.from = c.target = v;
            c.counting = false;
        } else if (v != c.target) {
            c.target = v;
            c.from = c.shown;
            c.elapsed = 0.0f;
            c.counting = true;
        }
        if (c.counting) {
            c.elapsed += dt;
            const float duration = std::max(0.0f, finite_or(c.duration, 0.0f));
            if (reduced || !(duration > 0.0f) || c.elapsed >= duration) {
                c.shown = v;
                c.counting = false;
            } else {
                const std::vector<std::string>& names = clip_ease_names();
                auto it = std::find(names.begin(), names.end(), c.easing);
                int ease = it == names.end() ? 0 : int(it - names.begin());
                if (it == names.end()) {
                    if (warnedCounterEasing_.insert(e.bits()).second)
                        FA_WARN("ui", "NumberCounter.easing on '{}': unknown easing '{}'. {} It counts linearly.",
                                w.info(e).id, c.easing, did_you_mean(c.easing, names, 6));
                    const auto lin = std::find(names.begin(), names.end(), "linear");
                    ease = lin == names.end() ? 0 : int(lin - names.begin());
                }
                c.shown = c.from + (v - c.from) * double(clip_ease(ease, c.elapsed / duration));
            }
        }
        const std::string& want = c.counting ? format_counter(c, c.shown, language) : c.finalText;
        if (text->text != want) w.get<Text>(e)->text = want;
    });
}

}  // namespace fa
