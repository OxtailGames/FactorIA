// Floating text (feel.h, FloatingTextOptions): a pool of Text entities that show a short moving label.
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/feel.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

constexpr float kCriticalSize = 1.5f;          // "critical" is this much bigger than `size`
constexpr float kPopStart = 0.6f;              // size multiplier at the first frame of a pop
constexpr float kPopPeak = 1.5f;               // size multiplier at the top of the pop
constexpr float kPopPeakAt = 0.12f;            // fraction of the duration where the pop peaks
constexpr float kPopEnd = 0.33f;               // fraction of the duration where it has settled
constexpr float kReduceMotionDistance = 0.5f;  // distance multiplier of an arc or critical with reduce motion on
constexpr std::int32_t kLabelLayer = 1000;

bool is_finite(float v) { return std::isfinite(v); }

const std::vector<std::string>& spaces() {
    static const std::vector<std::string> names = {"world", "screen"};
    return names;
}

const std::vector<std::string>& presets() {
    static const std::vector<std::string> names = {"rise", "arc", "critical"};
    return names;
}

// The pose of a label `u` (0..1 of its duration) after it started: offset from `at` in the label's own units (+y up in the
// world, down on the screen: the caller flips it), opacity multiplier and size multiplier. Only + and * (the same on every CPU).
struct Pose {
    float dx = 0, dy = 0, alpha = 1, scale = 1;
};

Pose pose_at(const FloatingTextRequest& q, float u) {
    const FloatingTextOptions& o = q.options;
    u = std::clamp(u, 0.0f, 1.0f);
    Pose p;
    const float rise = 1.0f - (1.0f - u) * (1.0f - u);  // ease-out
    if (o.preset == "arc") {
        p.dx = q.side * o.distance * 0.8f * u;
        p.dy = o.distance * (3.0f * u - 2.2f * u * u);  // up, apex near u = 0.68, then falling under gravity
        p.alpha = u < 0.6f ? 1.0f : 1.0f - (u - 0.6f) / 0.4f;
        return p;
    }
    p.dy = o.distance * rise;
    p.alpha = u < 0.5f ? 1.0f : 1.0f - (u - 0.5f) / 0.5f;
    if (o.preset == "critical") {
        if (u < kPopPeakAt)
            p.scale = kPopStart + (kPopPeak - kPopStart) * (u / kPopPeakAt);
        else if (u < kPopEnd)
            p.scale = kPopPeak + (1.0f - kPopPeak) * ((u - kPopPeakAt) / (kPopEnd - kPopPeakAt));
    }
    return p;
}

void init_label(Text& t) {
    t.align = Align::Center;
    t.pivot = {0.5f, 0.5f};
    t.layer = kLabelLayer;
}

void apply_pose(World& w, Entity e, const FloatingTextLabel& l) {
    const FloatingTextOptions& o = l.req.options;
    const float u = o.duration > 0.0f ? l.age / o.duration : 1.0f;
    const Pose p = pose_at(l.req, u);
    const bool screen = o.space == "screen";
    Vec3 pos = o.at;
    pos.x += p.dx;
    pos.y += screen ? -p.dy : p.dy;
    if (screen)
        w.get<Transform>(e)->position = pos;
    else
        w.set_world_position(e, pos);
    w.get<Transform>(e)->scale = {p.scale, p.scale, 1.0f};
    if (Text* t = w.get<Text>(e)) {
        t->color = o.color;
        t->color.a = o.color.a * p.alpha;
    }
}

}  // namespace

Result<void> floating_text_check(const FloatingTextOptions& o) {
    if (o.text.empty())
        return make_error("floatingText: 'text' is required",
                          "Pass what to write, e.g. floatingText(\"-12\", [x, y]).");
    if (o.text.size() > kMaxFloatingTextBytes)
        return make_error(std::format("floatingText: 'text' is {} bytes; at most {} (it is a number or a few words)",
                                      o.text.size(), kMaxFloatingTextBytes),
                          "Shorten the text.");
    if (std::find(presets().begin(), presets().end(), o.preset) == presets().end())
        return make_error(
            std::format("floatingText: unknown preset '{}'. {}", o.preset, did_you_mean(o.preset, presets())),
            "Presets: rise, arc, critical.");
    if (o.space != "world" && o.space != "screen")
        return make_error(std::format("floatingText: unknown space '{}'. {}", o.space, did_you_mean(o.space, spaces())),
                          "\"world\" draws in the scene, \"screen\" over it like UI text.");
    if (!is_finite(o.at.x) || !is_finite(o.at.y) || !is_finite(o.at.z))
        return make_error("floatingText: 'at' must be finite numbers", "Pass [x, y] or [x, y, z] of numbers.");
    if (!is_finite(o.size) || o.size < 0.0f || o.size > 10000.0f)
        return make_error(std::format("floatingText: 'size' must be 0 (the default) or 1..10000, got {}", o.size),
                          "Use 0 for the default or a font size in units.");
    if (!is_finite(o.duration) || o.duration < 0.0f || o.duration > 60.0f)
        return make_error(
            std::format("floatingText: 'duration' must be 0 (the default) or seconds up to 60, got {}", o.duration),
            "Use 0 for the default or a number of seconds.");
    if (!is_finite(o.distance) || std::fabs(o.distance) > 1.0e6f)
        return make_error(std::format("floatingText: 'distance' must be a finite number, got {}", o.distance),
                          "Use 0 for the default or a distance in units.");
    if (o.capacity < 1 || o.capacity > kMaxFloatingTextCapacity)
        return make_error(
            std::format("floatingText: 'capacity' must be 1..{}, got {}", kMaxFloatingTextCapacity, o.capacity),
            "A pool of 32 is enough for most games.");
    return {};
}

Result<void> feel_floating_text(World& w, const FloatingTextOptions& in) {
    if (auto c = floating_text_check(in); !c.ok()) return c;
    FeelState& fs = w.feel();
    if (fs.floatingQueue.size() >= kMaxQueuedFloatingTexts)
        return make_error(std::format("floatingText: more than {} labels in one frame; the extra ones are refused",
                                      kMaxQueuedFloatingTexts),
                          "Merge the numbers (one \"+50\" for a pile of coins) or spawn fewer per frame.");
    FloatingTextRequest q;
    q.options = in;
    FloatingTextOptions& o = q.options;
    const bool reduce = fs.reduce_motion();
    // The side of an arc comes from the world's RNG, once per arc, so the same seed throws the same way.
    // Two draws, in this order, in separate statements: the order of the operands of `*` is not defined, and a replay must
    // throw the same way on every compiler. (A reduce-motion arc draws them too, so the RNG state does not depend on the setting.)
    if (o.preset == "arc") {
        const float magnitude = w.rng().range(0.5f, 1.0f);
        const bool left = w.rng().chance(0.5f);
        q.side = left ? -magnitude : magnitude;
    }
    const float ppm = fs.pixelsPerMeter;
    if (o.size <= 0.0f) o.size = 0.24f * ppm;
    if (o.distance == 0.0f) o.distance = 0.6f * ppm;
    if (o.duration <= 0.0f) o.duration = o.preset == "critical" ? 1.2f : 1.0f;
    if (o.preset == "critical") o.size *= kCriticalSize;
    if (reduce && o.preset != "rise") {
        o.preset = "rise";
        o.distance *= kReduceMotionDistance;
        o.duration = std::min(o.duration, kReduceMotionFloatingSeconds);
    }
    fs.floatingQueue.push_back(std::move(q));
    return {};
}

void floating_text_update(World& w, float dt) {
    FeelState& fs = w.feel();
    // Age the live ones; a label whose entity is gone leaves the pool, one whose time is up is hidden and free again.
    for (auto it = fs.floatingTexts.begin(); it != fs.floatingTexts.end();) {
        const Entity e = Entity::from_bits(it->entity);
        if (!w.alive(e) || w.pending_destroy(e)) {
            it = fs.floatingTexts.erase(it);
            continue;
        }
        if (it->live) {
            it->age += dt;
            if (it->age >= it->req.options.duration) {
                it->live = false;
                w.set_active(e, false);
            }
        }
        ++it;
    }
    std::vector<FloatingTextRequest> todo;
    todo.swap(fs.floatingQueue);
    for (FloatingTextRequest& q : todo) {
        FloatingTextLabel* slot = nullptr;
        for (FloatingTextLabel& l : fs.floatingTexts)
            if (!l.live) {
                slot = &l;
                break;
            }
        if (!slot && fs.floatingTexts.size() < std::size_t(q.options.capacity)) {
            const std::string id = std::format("floating_text_{}", fs.floatingTexts.size());
            const Entity e = w.create("floating text", id);
            w.info(e).scriptSpawned = true;  // scene.save leaves the pool out
            init_label(w.add<Text>(e));
            FloatingTextLabel l;
            l.entity = e.bits();
            fs.floatingTexts.push_back(l);
            slot = &fs.floatingTexts.back();
        }
        if (!slot) {  // every label is busy: the oldest is recycled
            for (FloatingTextLabel& l : fs.floatingTexts)
                if (!slot || l.serial < slot->serial) slot = &l;
        }
        if (!slot) continue;
        const Entity e = Entity::from_bits(slot->entity);
        slot->live = true;
        slot->serial = ++fs.floatingSerial;
        slot->age = 0.0f;
        slot->req = std::move(q);
        const FloatingTextOptions& o = slot->req.options;
        Text* t = w.get<Text>(e);
        if (!t) {  // a script removed the Text component of a pooled label: give it back the creation settings
            t = &w.add<Text>(e);
            init_label(*t);
        }
        t->text = o.text;
        t->key.clear();
        t->font = o.font;
        t->fontSize = o.size;
        t->space = o.space == "screen" ? RenderSpace::Screen : RenderSpace::World;
        t->anchor = o.anchor;
        if (!w.info(e).active) w.set_active(e, true);
        apply_pose(w, e, *slot);
    }
    for (FloatingTextLabel& l : fs.floatingTexts)
        if (l.live && l.age > 0.0f) apply_pose(w, Entity::from_bits(l.entity), l);
}

}  // namespace fa
