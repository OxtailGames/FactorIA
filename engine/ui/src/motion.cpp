// UiMotion: the transitions a UI element declares (appear, leave, hover, press, focus, disabled, valueChanged), played every frame
// by UiSystem::update with its dt. The result is a pose (World::ui_motion_pose: an offset, a scale and an alpha) that sits on top of the
// element's own Transform and Tint, so the authored values are never touched and a scene saved mid-transition holds them.
// Deterministic: only the dt sequence and the UI state decide, no clock and no random numbers.
#include <algorithm>
#include <cmath>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/ui_rect.h"
#include "ui_internal.h"

namespace fa {
namespace {

constexpr float kReducedFade = 0.15f;  // reduce motion: the longest an appear or leave fade lasts
constexpr const char* kHoldEasing[4] = {"hoverEasing", "pressEasing", "focusEasing", "disabledEasing"};
constexpr float kPi = 3.14159265f;

float dsin(float x) {  // the same value on every CPU (no libm)
    float s = 0.0f, c = 1.0f;
    det::sin_cos(x, s, c);
    return s;
}

enum class Kind { Appear, Leave, Hold, Value };

// The fields of one transition, read from the component.
struct Spec {
    UiMotionPreset preset;
    float duration, delay, amount;
    const std::string* easing;
};

Spec spec_of(const UiMotion& m, int i) {  // 0..6: appear, leave, hover, press, focus, disabled, valueChanged
    switch (i) {
        case 0: return {m.appear, m.appearDuration, m.appearDelay, m.appearAmount, &m.appearEasing};
        case 1: return {m.leave, m.leaveDuration, m.leaveDelay, m.leaveAmount, &m.leaveEasing};
        case 2: return {m.hover, m.hoverDuration, m.hoverDelay, m.hoverAmount, &m.hoverEasing};
        case 3: return {m.press, m.pressDuration, m.pressDelay, m.pressAmount, &m.pressEasing};
        case 4: return {m.focus, m.focusDuration, m.focusDelay, m.focusAmount, &m.focusEasing};
        case 5: return {m.disabled, m.disabledDuration, m.disabledDelay, m.disabledAmount, &m.disabledEasing};
        default:
            return {m.valueChanged, m.valueChangedDuration, m.valueChangedDelay, m.valueChangedAmount,
                    &m.valueChangedEasing};
    }
}

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
float clamp01(float v) { return std::clamp(v, 0.0f, 1.0f); }

bool dynamic(UiMotionPreset p) {  // plays once and returns to rest
    return p == UiMotionPreset::Bounce || p == UiMotionPreset::Shake || p == UiMotionPreset::Pulse;
}

// The easing index (clip_ease_names()) of a transition: its own name, else the preset's. An unknown name is reported once.
int easing_index(const World& w, Entity e, const std::string& name, UiMotionPreset preset, bool leaving, bool* warned,
                 const char* field) {
    const std::vector<std::string>& names = clip_ease_names();
    if (!name.empty()) {
        const auto it = std::find(names.begin(), names.end(), name);
        if (it != names.end()) return int(it - names.begin());
        if (!*warned) {
            *warned = true;
            FA_WARN("ui", "UiMotion.{} on '{}': unknown easing '{}'. {} The preset's own easing is used.", field,
                    w.info(e).id, name, did_you_mean(name, names, 6));
        }
    }
    const char* def =
        preset == UiMotionPreset::Pop ? (leaving ? "backIn" : "backOut") : (leaving ? "quadIn" : "quadOut");
    return int(std::find(names.begin(), names.end(), def) - names.begin());
}

struct MPose {
    Vec2 offset{0, 0};
    Vec2 scale{1, 1};
    float alpha = 1.0f;
    void add(const MPose& o) {
        offset.x += o.offset.x;
        offset.y += o.offset.y;
        scale.x *= o.scale.x;
        scale.y *= o.scale.y;
        alpha *= o.alpha;
    }
};

Vec2 slide_dir(UiMotionPreset p) {
    switch (p) {
        case UiMotionPreset::SlideUp: return {0, -1};
        case UiMotionPreset::SlideDown: return {0, 1};
        case UiMotionPreset::SlideLeft: return {-1, 0};
        default: return {1, 0};
    }
}

// The pose of a preset. `s` is the displacement from rest (eased; 1 = fully away, may leave 0..1 with an overshooting
// easing); `p` the progress 0..1 of the one-shot presets. `hold`: 0 hover, 1 press, 2 focus, 3 disabled (Kind::Hold only).
MPose preset_pose(UiMotionPreset preset, Kind kind, int hold, float s, float p, float amount) {
    MPose out;
    const bool hold_ = kind == Kind::Hold || kind == Kind::Value;
    amount = std::max(0.0f, finite_or(amount, 0.0f));
    switch (preset) {
        case UiMotionPreset::None: break;
        case UiMotionPreset::Fade: {
            const float a = amount > 0 ? amount : (hold_ ? 0.5f : 1.0f);
            out.alpha = std::max(0.0f, 1.0f - s * std::min(a, 1.0f));
            break;
        }
        case UiMotionPreset::Scale:
        case UiMotionPreset::Pop: {
            float f;
            if (!hold_) {
                f = 1.0f - s * std::min(amount > 0 ? amount : 0.8f, 1.0f);
            } else {
                const float a = amount > 0 ? amount : 0.06f;
                const bool shrink = kind == Kind::Hold && (hold == 1 || hold == 3);
                f = 1.0f + s * (shrink ? -std::min(a, 1.0f) : a);
            }
            out.scale = {std::max(0.0f, f), std::max(0.0f, f)};
            break;
        }
        case UiMotionPreset::SlideUp:
        case UiMotionPreset::SlideDown:
        case UiMotionPreset::SlideLeft:
        case UiMotionPreset::SlideRight: {
            const float d = amount > 0 ? amount : (hold_ ? 4.0f : 64.0f);
            const Vec2 dir = slide_dir(preset);
            const float k = kind == Kind::Appear ? -d * s : d * s;  // appear: starts behind and moves along dir
            out.offset = {dir.x * k, dir.y * k};
            break;
        }
        case UiMotionPreset::Bounce: {
            const float d = amount > 0 ? amount : (hold_ ? 6.0f : 12.0f);
            out.offset = {0, -d * std::fabs(dsin(3.0f * kPi * p)) * (1.0f - p)};
            break;
        }
        case UiMotionPreset::Shake: {
            const float d = amount > 0 ? amount : (hold_ ? 4.0f : 8.0f);
            out.offset = {d * (1.0f - p) * dsin(12.0f * kPi * p), 0};
            break;
        }
        case UiMotionPreset::Pulse: {
            const float a = amount > 0 ? amount : 0.1f;
            const float f = 1.0f + a * dsin(kPi * p);
            out.scale = {f, f};
            break;
        }
    }
    return out;
}

// Reduce motion: appear and leave of a moving preset become a short fade; the hold and value transitions of one do nothing.
void reduce(Spec& sp, Kind kind) {
    switch (sp.preset) {
        case UiMotionPreset::None:
        case UiMotionPreset::Fade: return;
        default: break;
    }
    if (kind == Kind::Appear || kind == Kind::Leave) {
        sp.preset = UiMotionPreset::Fade;
        sp.duration = std::min(sp.duration, kReducedFade);
        sp.amount = 0.0f;
    } else {
        sp.preset = UiMotionPreset::None;
    }
}

// One-shot progress 0..1 of a transition `t` seconds after it started (the delay first). A zero duration jumps.
float progress(float t, float delay, float duration) {
    const float x = t - std::max(0.0f, delay);
    if (x <= 0.0f) return 0.0f;
    if (!(duration > 0.0f)) return 1.0f;
    return clamp01(x / duration);
}

// The pose of an appear / leave / value transition at progress p.
MPose one_shot(const World& w, Entity e, const Spec& sp, Kind kind, float p, bool* warned, const char* field) {
    if (sp.preset == UiMotionPreset::None) return {};
    float s = 0.0f;
    if (!dynamic(sp.preset)) {
        const int ease = easing_index(w, e, *sp.easing, sp.preset, kind == Kind::Leave, warned, field);
        const float v = clip_ease(ease, p);
        s = kind == Kind::Appear ? 1.0f - v : v;
        if (kind == Kind::Value)
            s = dsin(kPi * v);  // out and back: the pose ends at rest, with no jump when the record ends
    }
    return preset_pose(sp.preset, kind, 0, s, p, sp.amount);
}

// Which of hover, press, focus, disabled the element shows now (the priority of InteractableState), -1 = none.
int shown_state(const World& w, Entity e, bool* has) {
    *has = true;
    if (const Interactable* ia = w.get<Interactable>(e); ia && ui_kind(w, e) == UiKind::None) {
        switch (ia->state) {
            case InteractableState::Hover: return 0;
            case InteractableState::Pressed: return 1;
            case InteractableState::Focused: return 2;
            case InteractableState::Disabled: return 3;
            default: return -1;
        }
    }
    if (const UiControl* c = ui_control(w, e)) {
        if (!c->interactable) return 3;
        if (c->pressed) return 1;
        if (c->hovered) return 0;
        if (c->focused) return 2;
        return -1;
    }
    *has = false;
    return -1;
}

// The value a toggle / slider / Interactable shows, for valueChanged. false when the element has none.
bool value_of(const World& w, Entity e, double* out) {
    if (const Toggle* t = w.get<Toggle>(e)) return *out = t->value ? 1.0 : 0.0, true;
    if (const Slider* s = w.get<Slider>(e)) return *out = double(s->value), true;
    if (const Interactable* ia = w.get<Interactable>(e)) {
        if (ia->kind == InteractableKind::Toggle) return *out = ia->on ? 1.0 : 0.0, true;
        if (ia->kind == InteractableKind::Slider) return *out = double(ia->value), true;
    }
    return false;
}

}  // namespace

void UiSystem::settle_motion(World& w) {
    update_motion(w, 1.0e6f);
    update_meters(w, 1.0e6f);
    update_counters(w, 1.0e6f);
}

void UiSystem::update_motion(World& w, float dt) {
    if (!w.any<UiMotion>() && motion_.empty() && !w.any_ui_motion_pose()) return;
    dt = std::max(0.0f, finite_or(dt, 0.0f));
    const bool reduced = w.feel().reduce_motion();
    const std::vector<Entity> list = w.entities_with<UiMotion>();
    std::set<std::uint64_t> seen;
    std::vector<Entity> toDestroy;
    for (const Entity e : list) {
        seen.insert(e.bits());
        UiMotion& m = *w.get<UiMotion>(e);
        if (!w.active_in_hierarchy(e) ||
            w.pending_destroy(e)) {  // gone from the screen: it plays its appear again when shown
            motion_.erase(e.bits());
            w.set_ui_motion_pose(e, {});
            m.leaving = false;  // a leave cut short by a deactivation does not replay when it is shown again
            continue;
        }
        MotionRec& r = motion_[e.bits()];
        if (!r.started) {  // the element just became active
            r.started = true;
            r.appearT = 0.0f;
            r.appearExtra = 0.0f;
            const Entity parent = w.parent(e);
            if (parent) {
                const UiMotion* pm = w.get<UiMotion>(parent);
                if (pm && pm->stagger > 0.0f) {
                    int index = 0;
                    for (const Entity c : w.children(parent)) {
                        if (c == e) break;
                        if (w.has<UiMotion>(c) && w.info(c).active) ++index;
                    }
                    r.appearExtra = float(index) * finite_or(pm->stagger, 0.0f);
                }
            }
            r.leaveStarted = false;
        }
        // leave
        if (m.leaving && !r.leaveStarted) {
            r.leaveStarted = true;
            r.leaveT = 0.0f;
        } else if (!m.leaving && r.leaveStarted) {  // called off (or shown again after onLeave none): appear again
            r.leaveStarted = false;
            r.appearT = 0.0f;
            r.appearExtra = 0.0f;
        }
        r.appearT += dt;
        if (r.leaveStarted) r.leaveT += dt;

        MPose pose;
        // appear
        {
            Spec sp = spec_of(m, 0);
            if (reduced) reduce(sp, Kind::Appear);
            sp.delay = std::max(0.0f, finite_or(sp.delay, 0.0f)) + r.appearExtra;
            const float p = progress(r.appearT, sp.delay, sp.duration);
            if (p < 1.0f && !r.leaveStarted)
                pose.add(one_shot(w, e, sp, Kind::Appear, p, &r.warnedEasing, "appearEasing"));
        }
        // leave
        bool leaveDone = false;
        if (r.leaveStarted) {
            Spec sp = spec_of(m, 1);
            if (reduced) reduce(sp, Kind::Leave);
            const float p = progress(r.leaveT, sp.delay, sp.duration);
            pose.add(one_shot(w, e, sp, Kind::Leave, p, &r.warnedEasing, "leaveEasing"));
            leaveDone = p >= 1.0f;  // a leave with no preset still waits its delay and duration
        }
        // hover, press, focus, disabled
        bool hasState = false;
        const int shown = shown_state(w, e, &hasState);
        if (hasState) {
            for (int i = 0; i < 4; ++i) {
                Spec sp = spec_of(m, 2 + i);
                if (reduced) reduce(sp, Kind::Hold);
                const bool on = shown == i;
                if (on != r.was[std::size_t(i)]) {
                    r.was[std::size_t(i)] = on;
                    r.holdDelay[std::size_t(i)] = std::max(0.0f, finite_or(sp.delay, 0.0f));
                    if (on) r.entryT[std::size_t(i)] = 0.0f;
                }
                float left = dt;
                float& wait = r.holdDelay[std::size_t(i)];
                if (wait > 0.0f) {
                    const float used = std::min(wait, left);
                    wait -= used;
                    left -= used;
                }
                float& wt = r.weight[std::size_t(i)];
                const float step = sp.duration > 0.0f ? left / sp.duration : 1.0f;
                wt = clamp01(wt + (on ? step : -step));
                if (on) r.entryT[std::size_t(i)] += left;
                if (sp.preset == UiMotionPreset::None) continue;
                if (dynamic(sp.preset)) {
                    const float p = sp.duration > 0.0f ? clamp01(r.entryT[std::size_t(i)] / sp.duration) : 1.0f;
                    if (on && p < 1.0f) {
                        pose.add(preset_pose(sp.preset, Kind::Hold, i, 0.0f, p, sp.amount));
                    }
                } else {
                    const int ease = easing_index(w, e, *sp.easing, sp.preset, false, &r.warnedEasing, kHoldEasing[i]);
                    pose.add(preset_pose(sp.preset, Kind::Hold, i, clip_ease(ease, wt), wt, sp.amount));
                }
            }
        }
        // valueChanged
        {
            double v = 0.0;
            if (value_of(w, e, &v)) {
                if (r.haveValue && v != r.lastValue) r.valueT = 0.0f;
                r.lastValue = v;
                r.haveValue = true;
            }
            if (r.valueT >= 0.0f) {
                Spec sp = spec_of(m, 6);
                if (reduced) reduce(sp, Kind::Value);
                const float t = r.valueT + dt;
                const float p = progress(t, sp.delay, sp.duration);
                r.valueT = p >= 1.0f ? -1.0f : t;
                if (r.valueT >= 0.0f)
                    pose.add(one_shot(w, e, sp, Kind::Value, p, &r.warnedEasing, "valueChangedEasing"));
            }
        }
        const World::UiMotionPose out{pose.offset, pose.scale, std::clamp(pose.alpha, 0.0f, 1.0f)};
        w.set_ui_motion_pose(e, out);
        if (leaveDone) {
            m.leaving = false;
            if (m.onLeave == UiMotionOnLeave::Hide) {
                w.set_active(e, false);
                motion_.erase(e.bits());
                w.set_ui_motion_pose(e, {});
            } else if (m.onLeave == UiMotionOnLeave::Destroy) {
                toDestroy.push_back(e);
            } else {
                m.leaving = true;  // none: it stays where it ended until a script sets `leaving` back to false
                r.leaveT = 1.0e9f;
            }
        }
    }
    for (const Entity e : toDestroy) {
        motion_.erase(e.bits());
        w.destroy(e);
    }
    // Records of entities that lost their UiMotion or died.
    for (auto it = motion_.begin(); it != motion_.end();) {
        if (seen.count(it->first)) {
            ++it;
            continue;
        }
        const Entity e = Entity::from_bits(it->first);
        if (w.alive(e)) w.set_ui_motion_pose(e, {});
        it = motion_.erase(it);
    }
}

// ---- The editor's preview (ui.h): the same poses, driven by a time given from outside.
namespace {
constexpr float kPreviewHold = 0.4f;  // seconds a hover, press, focus or disabled preview holds the state

// The seconds of stagger delay the parent of `e` adds to its appear (the rule of update_motion).
float stagger_extra(const World& w, Entity e) {
    const Entity parent = w.parent(e);
    if (!parent) return 0.0f;
    const UiMotion* pm = w.get<UiMotion>(parent);
    if (!pm || !(pm->stagger > 0.0f)) return 0.0f;
    int index = 0;
    for (const Entity c : w.children(parent)) {
        if (c == e) break;
        if (w.has<UiMotion>(c) && w.info(c).active) ++index;
    }
    return float(index) * finite_or(pm->stagger, 0.0f);
}

bool preview_spec(const World& w, Entity e, int transition, Spec& sp) {
    const UiMotion* m = w.get<UiMotion>(e);
    if (!m || transition < 0 || transition >= kUiMotionTransitions) return false;
    sp = spec_of(*m, transition);
    sp.delay = std::max(0.0f, finite_or(sp.delay, 0.0f));
    sp.duration = std::max(0.0f, finite_or(sp.duration, 0.0f));
    if (transition == 0) sp.delay += stagger_extra(w, e);
    return sp.preset != UiMotionPreset::None;
}
}  // namespace

float ui_motion_preview_length(const World& w, Entity e, int transition) {
    Spec sp{};
    if (!preview_spec(w, e, transition, sp)) return 0.0f;
    if (transition >= 2 && transition <= 5 && !dynamic(sp.preset)) return sp.delay + sp.duration * 2.0f + kPreviewHold;
    return sp.delay + sp.duration;
}

World::UiMotionPose ui_motion_preview_pose(const World& w, Entity e, int transition, float t) {
    Spec sp{};
    if (!preview_spec(w, e, transition, sp)) return {};
    t = std::max(0.0f, finite_or(t, 0.0f));
    bool warned = true;  // an unknown easing is the preset's own here; the warning is the running game's
    MPose pose;
    if (transition == 0 || transition == 1 || transition == 6) {
        const Kind kind = transition == 0 ? Kind::Appear : transition == 1 ? Kind::Leave : Kind::Value;
        const float p = progress(t, sp.delay, sp.duration);
        if (kind == Kind::Appear && p >= 1.0f) return {};
        if (kind == Kind::Value && p >= 1.0f) return {};
        const char* field = kind == Kind::Appear  ? "appearEasing"
                            : kind == Kind::Leave ? "leaveEasing"
                                                  : "valueChangedEasing";
        pose = one_shot(w, e, sp, kind, p, &warned, field);
    } else {
        const int i = transition - 2;
        if (dynamic(sp.preset)) {
            const float p = progress(t, sp.delay, sp.duration);
            if (p >= 1.0f) return {};
            pose = preset_pose(sp.preset, Kind::Hold, i, 0.0f, p, sp.amount);
        } else {
            const float onEnd = sp.delay + sp.duration, offStart = onEnd + kPreviewHold;
            float wt = 0.0f;
            if (t < onEnd)
                wt = progress(t, sp.delay, sp.duration);
            else if (t < offStart)
                wt = 1.0f;
            else
                wt = sp.duration > 0.0f ? clamp01(1.0f - (t - offStart) / sp.duration) : 0.0f;
            const char* const kHold[4] = {"hoverEasing", "pressEasing", "focusEasing", "disabledEasing"};
            const int ease = easing_index(w, e, *sp.easing, sp.preset, false, &warned, kHold[i]);
            pose = preset_pose(sp.preset, Kind::Hold, i, clip_ease(ease, wt), wt, sp.amount);
        }
    }
    return World::UiMotionPose{pose.offset, pose.scale, std::clamp(pose.alpha, 0.0f, 1.0f)};
}

}  // namespace fa
