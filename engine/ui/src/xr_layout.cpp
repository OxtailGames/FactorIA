// The layout rules for a headset (fa/ui/xr_layout.h). Distances and sizes are the player's own metres: everything is
// taken into the XROrigin's space, which also undoes the origin's scale.
#include <algorithm>
#include <cmath>
#include <cstdio>

#include "fa/core/det_math.h"
#include "fa/scene/components.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/xr_origin.h"
#include "fa/ui/ui.h"
#include "fa/ui/xr_layout.h"

namespace fa {

namespace {

std::string number(float v) {
    char out[32];
    std::snprintf(out, sizeof out, "%.2f", double(v));
    std::string s = out;
    s.erase(s.find_last_not_of('0') + 1);
    if (!s.empty() && s.back() == '.') s.pop_back();
    return s;
}

float rounded(float v) {
    return std::round(v * 100.0f) / 100.0f;
}

float degrees_of(float size, float distance) {
    return 2.0f * det::atan2(size * 0.5f, std::max(distance, 0.01f)) * kRadToDeg;
}

// The size the widget's text is drawn at, in layout pixels; 0 = it shows none.
float font_of(const World& w, Entity e) {
    if (const Text* c = w.get<Text>(e)) return !c->text.empty() || !c->key.empty() ? c->fontSize : 0.0f;
    if (const Button* c = w.get<Button>(e)) return !c->text.empty() || !c->key.empty() ? c->fontSize : 0.0f;
    if (const Toggle* c = w.get<Toggle>(e)) return !c->label.empty() || !c->key.empty() ? c->fontSize : 0.0f;
    if (const Slider* c = w.get<Slider>(e)) return !c->label.empty() || !c->key.empty() ? c->fontSize : 0.0f;
    if (const TextField* c = w.get<TextField>(e)) return c->fontSize;
    return 0.0f;
}

bool takes_presses(const World& w, Entity e) {
    const UiKind k = ui_kind(w, e);
    return k == UiKind::Button || k == UiKind::Toggle || k == UiKind::Slider || k == UiKind::TextField;
}

bool descends_from(const World& w, Entity e, Entity ancestor) {
    for (Entity a = e; a; a = w.parent(a))
        if (a == ancestor) return true;
    return false;
}

}  // namespace

std::vector<XrUiFinding> xr_ui_findings(const World& w, Vec2 design) {
    std::vector<XrUiFinding> out;
    Entity origin;
    for (Entity e : w.entities())
        if (w.has<XROrigin>(e) && w.active_in_hierarchy(e)) {
            origin = e;
            break;
        }
    if (!origin) return out;
    const XROrigin& settings = *w.get<XROrigin>(origin);
    Entity head = settings.camera && w.alive(settings.camera) ? settings.camera : kNullEntity;
    if (!head)
        for (Entity c : w.children(origin))
            if (w.has<Camera>(c)) head = c;
    const Mat4 intoOrigin = w.world_matrix(origin).inverse();
    const float eyeHeight = settings.heightWithoutFloor + settings.heightOffset;

    const auto add = [&](const char* kind, Entity e, float value, std::string message, std::string fix) {
        out.push_back({kind, w.info(e).id, rounded(value), std::move(message), std::move(fix)});
    };

    // Where a canvas is and how big, as the player sees it from where the scene starts.
    struct Seen {
        float distance = 0.0f, metresPerPixel = 0.0f;
    };
    const auto see = [&](Entity canvas, const WorldCanvas& c) {
        const bool locked = head && descends_from(w, canvas, head);
        const Mat4 space = locked ? w.world_matrix(head).inverse() : intoOrigin;
        const Mat4 world = w.world_matrix(canvas);
        const Vec3 centre = space.transform_point(world.transform_point({0, 0, 0}));
        const Vec3 from = locked ? Vec3{0, 0, 0} : Vec3{0, eyeHeight, 0};
        const Vec3 to = centre - from;
        Seen seen;
        seen.distance = length(to);
        seen.metresPerPixel =
            length(space.transform_dir(world.transform_dir({1, 0, 0}))) / std::max(c.pixelsPerMetre, 1.0f);
        return std::pair<Seen, Vec3>(seen, to);
    };

    std::vector<Entity> screen;  // widgets of the screen-space UI
    const float uiScale = ui_scale_clamped(w.ui_scale());
    for (Entity e : w.entities()) {
        if (!w.active_in_hierarchy(e)) continue;
        if (const WorldCanvas* c = w.get<WorldCanvas>(e)) {
            const auto [seen, to] = see(e, *c);
            if (seen.distance < kXrNearestMetres)
                add("xrDistance", e, seen.distance,
                    "the canvas is " + number(seen.distance) + " m from the eyes: nearer than " +
                        number(kXrNearestMetres) + " m is hard to focus on",
                    "move it to 0.5 m for a finger, or 1 to 2 m for a ray");
            const float yaw = det::atan2(to.x, -to.z) * kRadToDeg;
            const float pitch = det::atan2(to.y, std::sqrt(to.x * to.x + to.z * to.z)) * kRadToDeg;
            const bool locked = head && descends_from(w, e, head);
            // What follows the head must be where the eyes reach; what stands in the room, where the neck is at ease.
            if (locked && (std::abs(yaw) > 30.0f || pitch > 20.0f || pitch < -30.0f))
                add("xrOutOfView", e, rounded(std::max(std::abs(yaw), std::abs(pitch))),
                    "the canvas follows the head " + number(std::round(yaw)) + " deg to the side and " +
                        number(std::round(pitch)) + " deg up: the player cannot look at it comfortably",
                    "keep what follows the head within 30 deg to the sides, 20 deg up and 30 deg down");
            else if (!locked && (pitch > 30.0f || pitch < -50.0f))
                add("xrOutOfView", e, rounded(pitch),
                    "the canvas is " + number(std::round(std::abs(pitch))) + " deg " + (pitch > 0 ? "above" : "below") +
                        " the eyes of a player standing at the start",
                    "keep it between 30 deg above and 50 deg below the eyes (at " + number(eyeHeight) + " m)");
            continue;
        }
        if (!ui_box(w, e) && !w.has<Text>(e)) continue;
        const Entity canvas = canvas_of(w, e);
        if (!canvas) {
            const Text* t = w.get<Text>(e);
            if (t && t->space != RenderSpace::Screen) continue;
            if (ui_kind(w, e) != UiKind::None || t) screen.push_back(e);
            continue;
        }
        const WorldCanvas& c = *w.get<WorldCanvas>(canvas);
        const auto [seen, to] = see(canvas, c);
        if (const float font = font_of(w, e) * uiScale; font > 0.0f) {
            const float height = font * seen.metresPerPixel;
            const float deg = degrees_of(height, seen.distance);
            if (deg < kXrMinTextDegrees - 0.005f) {
                const float need = std::ceil(2.0f * seen.distance * det::tan(kXrMinTextDegrees * 0.5f * kDegToRad) /
                                             std::max(seen.metresPerPixel, 1e-6f) / uiScale);
                add("xrTextSize", e, deg,
                    "text " + number(deg) + " deg tall (" + number(height * 100) + " cm) read from " +
                        number(seen.distance) + " m: the least that reads well is about " + number(kXrMinTextDegrees) +
                        " deg",
                    "set fontSize to " + number(need) + " or more, or bring the canvas nearer");
            }
        }
        if (c.interactable && takes_presses(w, e)) {
            const std::optional<Rect> r = ui_rect(w, e, canvas_pixels(c));
            if (!r) continue;
            const float side = std::min(r->w, r->h) * seen.metresPerPixel;
            const float cm = side * 100.0f, deg = degrees_of(side, seen.distance);
            const bool poked = seen.distance <= kXrReachMetres;
            if (poked ? cm < kXrMinPokeCentimetres - 0.005f : deg < kXrMinRayDegrees - 0.005f)
                add("xrTargetSize", e, poked ? cm : deg,
                    "a target " + number(cm) + " cm (" + number(deg) + " deg) on its shorter side, " +
                        number(seen.distance) + " m from the eyes",
                    poked ? "a finger needs about " + number(kXrMinPokeCentimetres) +
                                " cm: make the widget bigger or lower pixelsPerMetre"
                          : "a pointing hand needs about " + number(kXrMinRayDegrees) +
                                " deg: make the widget bigger or bring the canvas nearer");
        }
    }

    if (!screen.empty()) {
        const Entity first = screen.front();
        const std::string many = std::to_string(screen.size()) + " screen-space widget" +
                                 (screen.size() == 1 ? "" : "s") + " (the first: " + w.info(first).id + ")";
        if (settings.uiDistance <= 0.0f)
            add("xrHud", origin, 0.0f, "XROrigin.uiDistance is 0, so the headset does not show the " + many,
                "set uiDistance to 1.5 (a panel in front of the origin), or put them on a WorldCanvas");
        else if (settings.uiDistance < 0.75f)
            add("xrHud", origin, settings.uiDistance,
                "XROrigin.uiDistance " + number(settings.uiDistance) + " m puts the " + many + " on the player's eyes",
                "set uiDistance to 1 or more");
        else
            // The panel is 1.2 times as wide as it is far, so a letter's angle does not depend on the distance.
            for (Entity e : screen) {
                const float font = font_of(w, e) * uiScale;
                if (!(font > 0.0f) || !(design.x > 0.0f)) continue;
                const float deg = degrees_of(font / design.x * 1.2f, 1.0f);
                if (deg >= kXrMinTextDegrees - 0.005f) continue;
                const float need =
                    std::ceil(2.0f * det::tan(kXrMinTextDegrees * 0.5f * kDegToRad) / 1.2f * design.x / uiScale);
                add("xrTextSize", e, deg, "screen-space text " + number(deg) + " deg tall on the headset's panel",
                    "set fontSize to " + number(need) + " or more");
            }
    }
    return out;
}

}  // namespace fa
