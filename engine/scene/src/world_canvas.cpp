#include "fa/scene/world_canvas.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

// The size in metres, never zero, negative or not a number.
Vec2 metres_of(const WorldCanvas& c) {
    return {std::clamp(finite_or(c.size.x, 1.0f), 0.001f, 1000.0f),
            std::clamp(finite_or(c.size.y, 1.0f), 0.001f, 1000.0f)};
}

float side_pixels(float metres, float perMetre) {
    const float v = std::round(metres * perMetre);
    return std::isfinite(v) ? std::clamp(v, 1.0f, float(kMaxCanvasSide)) : 1.0f;
}

// Canvas pixels -> metres along the surface from the middle (s, right) and up (y).
Vec2 surface_metres(const WorldCanvas& c, Vec2 px) {
    const Vec2 m = metres_of(c), n = canvas_pixels(c);
    return {(px.x / n.x - 0.5f) * m.x, (0.5f - px.y / n.y) * m.y};
}

Vec2 pixels_of(const WorldCanvas& c, float s, float y) {
    const Vec2 m = metres_of(c), n = canvas_pixels(c);
    return {(s / m.x + 0.5f) * n.x, (0.5f - y / m.y) * n.y};
}

bool over(const WorldCanvas& c, float s, float y) {
    const Vec2 m = metres_of(c);
    return std::fabs(s) <= m.x * 0.5f && std::fabs(y) <= m.y * 0.5f;
}

bool finite3(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

}  // namespace

Entity canvas_of(const World& w, Entity e) {
    if (!w.any<WorldCanvas>()) return {};
    for (Entity a = w.parent(e); a; a = w.parent(a))
        if (w.get<WorldCanvas>(a)) return a;
    return {};
}

Vec2 canvas_pixels(const WorldCanvas& c) {
    const Vec2 m = metres_of(c);
    const float ppm = std::clamp(finite_or(c.pixelsPerMetre, 1000.0f), 1.0f, 100000.0f);
    return {side_pixels(m.x, ppm), side_pixels(m.y, ppm)};
}

float canvas_curve_radius(const WorldCanvas& c) {
    const float r = finite_or(c.curve, 0.0f);
    if (r <= 0.0f) return 0.0f;
    // The ends stop 18 degrees short of meeting behind the viewer.
    return std::max(r, metres_of(c).x / (1.8f * kPi));
}

Vec3 canvas_local_point(const WorldCanvas& c, Vec2 px) {
    const Vec2 s = surface_metres(c, px);
    const float r = canvas_curve_radius(c);
    if (r == 0.0f) return {s.x, s.y, 0.0f};
    float sn = 0.0f, cs = 1.0f;
    det::sin_cos(s.x / r, sn, cs);
    return {r * sn, s.y, r * (1.0f - cs)};
}

Vec3 canvas_local_normal(const WorldCanvas& c, Vec2 px) {
    const float r = canvas_curve_radius(c);
    if (r == 0.0f) return {0, 0, 1};
    float sn = 0.0f, cs = 1.0f;
    det::sin_cos(surface_metres(c, px).x / r, sn, cs);
    return {-sn, 0.0f, cs};
}

std::optional<Vec3> canvas_world_point(const World& w, Entity canvas, Vec2 px) {
    const WorldCanvas* c = w.get<WorldCanvas>(canvas);
    if (!c) return std::nullopt;
    return w.world_matrix(canvas).transform_point(canvas_local_point(*c, px));
}

std::optional<CanvasHit> canvas_raycast(const World& w, Entity canvas, Vec3 origin, Vec3 direction,
                                        float maxDistance) {
    const WorldCanvas* c = w.get<WorldCanvas>(canvas);
    if (!c) return std::nullopt;
    const Mat4 inv = w.world_matrix(canvas).inverse();
    // The direction is not normalised in local space, so the ray parameter stays in world units.
    const Vec3 o = inv.transform_point(origin), d = inv.transform_dir(direction);
    if (!finite3(o) || !finite3(d)) return std::nullopt;
    const float r = canvas_curve_radius(*c);
    float roots[2] = {0, 0};
    int count = 0;
    if (r == 0.0f) {
        if (std::fabs(d.z) < 1e-9f) return std::nullopt;
        roots[count++] = -o.z / d.z;
    } else {  // the cylinder x^2 + (z - r)^2 = r^2
        const float oz = o.z - r;
        const float a = d.x * d.x + d.z * d.z;
        const float b = 2.0f * (o.x * d.x + oz * d.z);
        const float k = o.x * o.x + oz * oz - r * r;
        const float disc = b * b - 4.0f * a * k;
        if (a < 1e-12f || disc < 0.0f) return std::nullopt;
        const float root = std::sqrt(disc);
        roots[count++] = (-b - root) / (2.0f * a);
        roots[count++] = (-b + root) / (2.0f * a);
    }
    for (int i = 0; i < count; ++i) {
        const float t = roots[i];
        if (!(t > 0.0f) || t > maxDistance) continue;
        const Vec3 p = o + d * t;
        const float s = r == 0.0f ? p.x : r * det::atan2(p.x, r - p.z);
        if (!over(*c, s, p.y)) continue;
        const Vec3 normal = r == 0.0f ? Vec3{0, 0, 1} : Vec3{-p.x / r, 0.0f, (r - p.z) / r};
        const bool front = dot(d, normal) < 0.0f;
        if (!front && !c->doubleSided) continue;
        return CanvasHit{pixels_of(*c, s, p.y), t, front};
    }
    return std::nullopt;
}

std::optional<CanvasProbe> canvas_probe(const World& w, Entity canvas, Vec3 point) {
    const WorldCanvas* c = w.get<WorldCanvas>(canvas);
    if (!c) return std::nullopt;
    const Mat4 m = w.world_matrix(canvas);
    const Vec3 p = m.inverse().transform_point(point);
    if (!finite3(p)) return std::nullopt;
    const float r = canvas_curve_radius(*c);
    Vec3 q{p.x, p.y, 0.0f}, tangent{1, 0, 0};
    float s = p.x, localFront = p.z;
    if (r > 0.0f) {
        const float theta = det::atan2(p.x, r - p.z);
        float sn = 0.0f, cs = 1.0f;
        det::sin_cos(theta, sn, cs);
        q = {r * sn, p.y, r * (1.0f - cs)};
        tangent = {cs, 0.0f, sn};
        s = r * theta;
        localFront = r - std::sqrt(p.x * p.x + (r - p.z) * (r - p.z));
    }
    // Measured in the world, along the surface's own normal there (the entity may be scaled unevenly).
    const Vec3 n = cross(m.transform_dir(tangent), m.transform_dir(Vec3{0, 1, 0}));
    const float len = length(n);
    if (!(len > 0.0f) || !std::isfinite(len)) return std::nullopt;
    const float away = std::fabs(dot(point - m.transform_point(q), n)) / len;
    return CanvasProbe{pixels_of(*c, s, p.y), localFront < 0.0f ? -away : away, over(*c, s, p.y)};
}

float canvas_ray_limit(const World& w, Vec3 origin, Vec3 unitDir, float maxDistance) {
    if (!w.any<WorldCanvas>()) return maxDistance;
    float limit = maxDistance;
    for (Entity e : w.entities()) {
        const WorldCanvas* c = w.get<WorldCanvas>(e);
        if (!c || !c->interactable || !w.active_in_hierarchy(e)) continue;
        if (const std::optional<CanvasHit> hit = canvas_raycast(w, e, origin, unitDir, limit)) limit = hit->distance;
    }
    return limit;
}

float canvas_texel_size(float pixelsPerMetre, float distance, float fovDegrees, float viewportHeight) {
    const float tanHalf = std::tan(radians(std::clamp(fovDegrees, 1.0f, 179.0f)) * 0.5f);
    const float perMetre = viewportHeight / (2.0f * std::max(distance, 0.01f) * tanHalf);
    return perMetre / std::max(pixelsPerMetre, 1.0f);
}

float canvas_mip_level(float pixelsPerMetre, float distance, float fovDegrees, float viewportHeight) {
    const float size = canvas_texel_size(pixelsPerMetre, distance, fovDegrees, viewportHeight);
    return size > 0.0f && size < 1.0f ? -std::log2(size) : 0.0f;
}

void register_world_canvas_components(TypeRegistry& r) {
    r.add<WorldCanvas>(
         "WorldCanvas",
         "A rectangle in the world that shows the UI widgets below this entity (Panel, Button, Slider, ...): a menu on a "
         "wall, a watch, a computer screen. Its children are laid out in its pixels as screen UI is in the screen's "
         "(position, anchor, Panel layout). Pointed at with the mouse, a controller's ray or a finger. docs/UI_WORLD.md.",
         "UI")
        .field("size", &WorldCanvas::size, "Width and height of the rectangle in metres (times Transform.scale).")
        .field("pixelsPerMetre", &WorldCanvas::pixelsPerMetre,
               "UI pixels in one metre; 1000 makes a pixel a millimetre, so a 24 px label is 24 mm tall. Each side of "
               "the picture is at most 4096 pixels.")
        .range(1, 100000)
        .field("curve", &WorldCanvas::curve,
               "Radius in metres of the vertical cylinder the rectangle is bent on, its ends towards the front (where "
               "the viewer is). 0 = flat.")
        .range(0, 1000)
        .field("doubleSided", &WorldCanvas::doubleSided,
               "True = seen from behind too (mirrored back so it reads). Only the front is pointed at and pressed.")
        .field("onTop", &WorldCanvas::onTop,
               "True = drawn over the scene, never hidden by it (a marker, a wrist menu); `lit` is then ignored.")
        .field("lit", &WorldCanvas::lit,
               "True = the scene's lights shade it like a poster; false = it shows its own colours, like a display.")
        .field("interactable", &WorldCanvas::interactable,
               "False = a display only: the mouse, rays and fingers go through it.")
        .field("pokeDepth", &WorldCanvas::pokeDepth,
               "Metres a finger tip has to get past the surface to press. A finger that comes from behind never "
               "presses.")
        .range(0, 0.1f)
        .field("pokeRelease", &WorldCanvas::pokeRelease,
               "Metres in front of the surface the finger tip has to come back to for the press to end.")
        .range(0, 0.1f);
}

}  // namespace fa
