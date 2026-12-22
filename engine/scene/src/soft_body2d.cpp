#include "fa/scene/soft_body2d.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/reflect.h"

namespace fa {

namespace {

constexpr float kTwoPi = 6.28318530717958647692f;
constexpr float kPi = 3.14159265358979323846f;

// A written value (0 or more) wins over the preset's; anything else (including NaN) takes the preset's.
float pick(float written, float preset, float max) { return written >= 0.0f ? std::min(written, max) : preset; }

float finite_positive(float v, float fallback) { return std::isfinite(v) && v > 0.0f ? std::min(v, 1.0e6f) : fallback; }

int ready_count(const SoftBody2D& b) {
    return std::clamp<std::int32_t>(b.pointCount, kSoftBody2DMinCount, kSoftBody2DMaxPoints);
}

std::vector<Vec2> circle_outline(float r, int n) {
    std::vector<Vec2> out;
    out.reserve(static_cast<std::size_t>(n));
    for (int i = 0; i < n; ++i) {
        float s = 0.0f, c = 1.0f;
        det::sin_cos(kTwoPi * static_cast<float>(i) / static_cast<float>(n), s, c);
        out.push_back({r * c, r * s});
    }
    return out;
}

// The four corners plus the other n - 4 points, each given to the side whose segments are longest at that moment.
std::vector<Vec2> box_outline(Vec2 size, int n) {
    const Vec2 h{size.x * 0.5f, size.y * 0.5f};
    const Vec2 corner[4] = {{-h.x, -h.y}, {h.x, -h.y}, {h.x, h.y}, {-h.x, h.y}};
    const float len[4] = {size.x, size.y, size.x, size.y};
    int extra[4] = {0, 0, 0, 0};
    for (int i = 4; i < n; ++i) {
        int best = 0;
        for (int s = 1; s < 4; ++s)
            if (len[s] / static_cast<float>(extra[s] + 1) > len[best] / static_cast<float>(extra[best] + 1)) best = s;
        ++extra[best];
    }
    std::vector<Vec2> out;
    out.reserve(static_cast<std::size_t>(n));
    for (int s = 0; s < 4; ++s) {
        const Vec2 a = corner[s], b = corner[(s + 1) % 4];
        for (int k = 0; k <= extra[s]; ++k) {
            const float t = static_cast<float>(k) / static_cast<float>(extra[s] + 1);
            out.push_back(a + (b - a) * t);
        }
    }
    return out;
}

// A vertical capsule of width x height (the Collider2D's); not taller than wide = a circle of the height.
std::vector<Vec2> capsule_outline(Vec2 size, int n) {
    if (size.y <= size.x) return circle_outline(size.y * 0.5f, n);
    const float r = size.x * 0.5f;
    const float a = size.y * 0.5f - r;  // half of the straight part
    const float side = 2.0f * a, cap = kPi * r;
    const float total = 2.0f * side + 2.0f * cap;
    std::vector<Vec2> out;
    out.reserve(static_cast<std::size_t>(n));
    for (int i = 0; i < n; ++i) {
        float s = total * static_cast<float>(i) / static_cast<float>(n);
        float sn = 0.0f, cs = 1.0f;
        if (s < side) {
            out.push_back({r, -a + s});
            continue;
        }
        s -= side;
        if (s < cap) {
            det::sin_cos(s / r, sn, cs);
            out.push_back({r * cs, a + r * sn});
            continue;
        }
        s -= cap;
        if (s < side) {
            out.push_back({-r, a - s});
            continue;
        }
        s -= side;
        det::sin_cos(kPi + s / r, sn, cs);
        out.push_back({r * cs, -a + r * sn});
    }
    return out;
}

std::vector<Vec2> polygon_points(const SoftBody2D& b) {
    std::vector<Vec2> out;
    const std::size_t n = b.points.size() / 2;
    if (b.points.size() % 2 != 0 || n < static_cast<std::size_t>(kSoftBody2DMinPoints) ||
        n > static_cast<std::size_t>(kSoftBody2DMaxPoints))
        return out;
    out.reserve(n);
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 p{b.points[2 * i], b.points[2 * i + 1]};
        if (!std::isfinite(p.x) || !std::isfinite(p.y) || std::fabs(p.x) > 1.0e6f || std::fabs(p.y) > 1.0e6f) return {};
        out.push_back(p);
    }
    return out;
}

float orient(Vec2 a, Vec2 b, Vec2 c) { return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x); }

bool opposite(float a, float b, float margin) { return (a > margin && b < -margin) || (a < -margin && b > margin); }

}  // namespace

SoftBody2DMaterial soft_body2d_preset(SoftBody2DPreset preset) {
    //                 stiffness shape  pressure inflation damping plasticity friction bounciness
    switch (preset) {
        case SoftBody2DPreset::Slime: return {0.25f, 0.12f, 0.6f, 1.0f, 9.0f, 0.35f, 0.9f, 0.0f};
        case SoftBody2DPreset::Balloon: return {0.35f, 0.05f, 0.9f, 1.1f, 1.0f, 0.0f, 0.3f, 0.6f};
        case SoftBody2DPreset::Tyre: return {0.9f, 0.75f, 0.8f, 1.0f, 5.0f, 0.0f, 1.1f, 0.35f};
        case SoftBody2DPreset::Jelly: break;
    }
    return {0.5f, 0.35f, 0.5f, 1.0f, 3.0f, 0.0f, 0.5f, 0.2f};
}

SoftBody2DMaterial soft_body2d_material(const SoftBody2D& body) {
    const SoftBody2DMaterial p = soft_body2d_preset(body.preset);
    SoftBody2DMaterial m;
    m.stiffness = pick(body.stiffness, p.stiffness, 1.0f);
    m.shapeStiffness = pick(body.shapeStiffness, p.shapeStiffness, 1.0f);
    m.pressure = pick(body.pressure, p.pressure, 1.0f);
    m.inflation = std::max(pick(body.inflation, p.inflation, 3.0f), 0.25f);
    m.damping = pick(body.damping, p.damping, 30.0f);
    m.plasticity = pick(body.plasticity, p.plasticity, 1.0f);
    m.friction = pick(body.friction, p.friction, 10.0f);
    m.bounciness = pick(body.bounciness, p.bounciness, 1.0f);
    return m;
}

float soft_body2d_area(std::span<const Vec2> outline) {
    if (outline.size() < 3) return 0.0f;
    // Around the first point, so a body far from the origin keeps its precision.
    const Vec2 o = outline[0];
    float twice = 0.0f;
    for (std::size_t i = 1; i + 1 < outline.size(); ++i) twice += orient(o, outline[i], outline[i + 1]);
    return twice * 0.5f;
}

bool soft_body2d_self_intersects(std::span<const Vec2> outline) {
    const std::size_t n = outline.size();
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 a = outline[i], b = outline[(i + 1) % n];
        for (std::size_t j = i + 2; j < n; ++j) {
            if (i == 0 && j == n - 1) continue;  // neighbours
            const Vec2 c = outline[j], d = outline[(j + 1) % n];
            // An end within a thousandth of the other side's length of its line is on it: sides lying flat on the
            // same floor must not count as crossing because of rounding.
            const float near1 = 1.0e-3f * dot(b - a, b - a), near2 = 1.0e-3f * dot(d - c, d - c);
            if (opposite(orient(a, b, c), orient(a, b, d), near1) && opposite(orient(c, d, a), orient(c, d, b), near2))
                return true;
        }
    }
    return false;
}

std::vector<Vec2> soft_body2d_outline(const SoftBody2D& body) {
    std::vector<Vec2> out;
    const Vec2 size{finite_positive(body.size.x, 64.0f), finite_positive(body.size.y, 64.0f)};
    switch (body.shape) {
        case SoftBody2DShape::Circle:
            out = circle_outline(finite_positive(body.radius, 32.0f), ready_count(body));
            break;
        case SoftBody2DShape::Box: out = box_outline(size, ready_count(body)); break;
        case SoftBody2DShape::Capsule: out = capsule_outline(size, ready_count(body)); break;
        case SoftBody2DShape::Polygon: out = polygon_points(body); break;
    }
    if (out.empty()) return out;
    Vec2 mean{};
    for (const Vec2& p : out) mean += p;
    mean /= static_cast<float>(out.size());
    for (Vec2& p : out) p -= mean;
    const float area = soft_body2d_area(out);
    if (!(std::fabs(area) >= 1.0f)) return {};
    if (area < 0.0f) std::reverse(out.begin(), out.end());
    return out;
}

std::vector<WorldProblem> soft_body2d_problems(const SoftBody2D& body) {
    std::vector<WorldProblem> out;
    const std::string example = "Write [x0, y0, x1, y1, ...] in the entity's local space, for example "
                                "[-32, -24, 32, -24, 40, 24, -40, 24], or set \"shape\": \"circle\", \"box\" or "
                                "\"capsule\".";
    if (body.shape == SoftBody2DShape::Polygon) {
        const std::size_t numbers = body.points.size();
        if (numbers % 2 != 0 || numbers < 2 * static_cast<std::size_t>(kSoftBody2DMinPoints) ||
            numbers > 2 * static_cast<std::size_t>(kSoftBody2DMaxPoints)) {
            out.push_back({true, "/points",
                           std::format("SoftBody2D.points has {} numbers, but a polygon needs an x and a y for each of "
                                       "{} to {} points",
                                       numbers, kSoftBody2DMinPoints, kSoftBody2DMaxPoints),
                           example});
            return out;
        }
        const std::vector<Vec2> outline = soft_body2d_outline(body);
        if (outline.empty()) {
            out.push_back(
                {true, "/points",
                 "SoftBody2D.points does not enclose an area (or has a number that is not finite or is beyond "
                 "1000000)",
                 example});
        } else if (soft_body2d_self_intersects(outline)) {
            out.push_back({false, "/points", "SoftBody2D.points crosses itself, so the body will fold over",
                           "List the points in order around the outline."});
        }
        return out;
    }
    if (body.shape == SoftBody2DShape::Circle) {
        if (!(body.radius > 0.0f))
            out.push_back({true, "/radius",
                           std::format("SoftBody2D.radius is {:g}, but it must be above 0", body.radius),
                           "Write a radius in world units, for example \"radius\": 32."});
    } else if (!(body.size.x > 0.0f) || !(body.size.y > 0.0f)) {
        out.push_back(
            {true, "/size",
             std::format("SoftBody2D.size is [{:g}, {:g}], but both sides must be above 0", body.size.x, body.size.y),
             "Write a size in world units, for example \"size\": [96, 64]."});
    }
    return out;
}

void register_soft_body2d_components(TypeRegistry& r) {
    r.add<SoftBody2D>(
         "SoftBody2D",
         "A soft 2D body: a closed outline of points that falls, squashes, pushes rigid bodies and is pushed by them, "
         "rests on colliders and tilemaps and collides with other soft bodies (jelly, slime, a balloon, a tyre). It is "
         "simulated in the 2D physics step; do not add a RigidBody2D or a Collider2D to the same entity. The "
         "Transform follows the centre of the points and the outline's rotation. See docs/SOFT_BODIES_2D.md.",
         "Physics")
        .field("enabled", &SoftBody2D::enabled,
               "false = not simulated, not found by queries, no contacts; the component and its shape stay.")
        .enum_field(
            "preset", &SoftBody2D::preset, {"jelly", "slime", "balloon", "tyre"},
            "The material: jelly (wobbles and springs back), slime (soft, sticky, keeps dents), balloon (round, "
            "bouncy, holds its area) or tyre (firm, keeps its shape, grippy). A material field written with 0 "
            "or more wins over the preset's value.")
        .enum_field("shape", &SoftBody2D::shape, {"circle", "box", "capsule", "polygon"},
                    "The outline: circle (radius), box (size), capsule (size, vertical) or polygon (points).")
        .field("radius", &SoftBody2D::radius, "circle: radius in world units.")
        .field("size", &SoftBody2D::size, "box/capsule: [width, height] in world units (capsule is vertical).")
        .field("pointCount", &SoftBody2D::pointCount,
               "circle/box/capsule: how many points the outline has. More points bend more finely and cost more.")
        .range(kSoftBody2DMinCount, kSoftBody2DMaxPoints)
        .field("points", &SoftBody2D::points,
               "polygon: [x0, y0, x1, y1, ...] in the entity's local space, in order around the outline, 3 to 64 "
               "points. The outline is centred on the entity: only its shape matters. Put points along long sides.")
        .field("stiffness", &SoftBody2D::stiffness,
               "How strongly the outline keeps the length of its sides, 0..1. Below 0 = the preset's value.")
        .range(-1, 1)
        .field("shapeStiffness", &SoftBody2D::shapeStiffness,
               "How strongly the body pulls back to its shape, 0..1; 0 = only sides and area hold it. Below 0 = the "
               "preset's value.")
        .range(-1, 1)
        .field("pressure", &SoftBody2D::pressure,
               "How strongly the body keeps its area, 0..1; 0 = it can be flattened freely. Below 0 = the preset's "
               "value.")
        .range(-1, 1)
        .field("inflation", &SoftBody2D::inflation,
               "The area the pressure holds, as a multiple of the outline's area: above 1 = blown up like a balloon, "
               "0.25..3. Below 0 = the preset's value.")
        .range(-1, 3)
        .field("damping", &SoftBody2D::damping,
               "How fast the wobble dies out, per second; it does not slow the body as a whole. Below 0 = the preset's "
               "value.")
        .range(-1, 30)
        .field("plasticity", &SoftBody2D::plasticity,
               "How much of a deep deformation stays as a dent, 0..1; 0 = it springs back. Below 0 = the preset's "
               "value.")
        .range(-1, 1)
        .field("dentLimit", &SoftBody2D::dentLimit,
               "The furthest a dent moves a point from the authored outline, as a share of the body's mean radius.")
        .range(0, 1)
        .field("friction", &SoftBody2D::friction,
               "Surface friction; 0 = ice, 1 = grippy. Below 0 = the preset's value.")
        .range(-1, 10)
        .field("bounciness", &SoftBody2D::bounciness,
               "Bounce of a hit, as Collider2D.restitution: 0 = none, 1 = all. Below 0 = the preset's value.")
        .range(-1, 1)
        .field("density", &SoftBody2D::density,
               "Mass per area, as Collider2D.density; mass = density * outline area. A dynamic rigid body and this one "
               "trade momentum by their masses: raise it to carry or stop heavy things.")
        .range(0.01f, 10000)
        .field("gravityScale", &SoftBody2D::gravityScale,
               "Multiplier on world gravity. 0 = floats, negative = falls upwards.")
        .range(-100, 100)
        .field("linearDamping", &SoftBody2D::linearDamping,
               "Air resistance for movement; 0 = none, higher slows faster.")
        .range(0, 1000)
        .field("fixedRotation", &SoftBody2D::fixedRotation,
               "true = the body keeps the Transform's rotation: it deforms but does not roll (a player character).")
        .field("allowSleep", &SoftBody2D::allowSleep,
               "true = a body at rest stops being simulated until something touches it, moves it or takes its support.")
        .field("layer", &SoftBody2D::layer, "Collision category of this body, 0..31 (as Collider2D.layer).")
        .range(0, 31)
        .field("mask", &SoftBody2D::mask,
               "Bitmask of layers this body collides with. -1 = all layers (bit i = layer i).")
        .field(
            "velocity", &SoftBody2D::velocity,
            "Velocity of the centre [x, y] in world units per second. Read/write: a write changes the speed of every "
            "point before the next physics step and keeps the wobble.")
        .field("dents", &SoftBody2D::dents,
               "Written by the simulation when plasticity bends the outline: [dx0, dy0, ...] per point, empty without "
               "dents. Their mean is taken out (dents never move the body). Saved with the scene; write [] to repair "
               "the body.");
}

}  // namespace fa
