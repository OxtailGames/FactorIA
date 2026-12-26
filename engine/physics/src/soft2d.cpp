#include "soft2d.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstring>
#include <tuple>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {

constexpr float kPi = 3.14159265358979323846f;
constexpr float kTwoPi = 6.28318530717958647692f;
constexpr float kNoHit = 2.0f;
constexpr float kSubStep = 1.0f / 480.0f;  // the longest substep, seconds
constexpr int kMaxSubSteps = 32;
constexpr float kMaxSpeed = 20000.0f;  // of a point, world units per second
constexpr float kMaxAccel = 1.0e6f;    // of a body under apply_force, world units per second squared
constexpr float kMaxGravityScale = 1000.0f;
constexpr float kMaxMassRatio =
    4.0f;                           // soft against soft: a point gives way as if it weighed at least 1/4 of the other
constexpr float kMaxShift = 4.0f;   // px a step (at 100 px per metre) that a dynamic body is moved out of soft ones
constexpr int kContactPasses = 8;   // passes over the contacts with dynamic rigid bodies, per substep
constexpr float kSleepTime = 0.5f;  // seconds
constexpr int kEndAfter = 3;        // steps without a touch before a contact ends
constexpr int kTangledSteps = 20;   // steps crossing itself before the outline is put right

float dot2(Vec2 a, Vec2 b) { return a.x * b.x + a.y * b.y; }
float cross2(Vec2 a, Vec2 b) { return a.x * b.y - a.y * b.x; }
float len2(Vec2 a) { return std::sqrt(a.x * a.x + a.y * a.y); }
bool finite2(Vec2 a) { return std::isfinite(a.x) && std::isfinite(a.y); }
Vec2 xy(Vec3 v) { return {v.x, v.y}; }
Vec2 normalised(Vec2 v, Vec2 fallback) {
    const float l = len2(v);
    return l > 1.0e-6f ? v / l : fallback;
}
float wrap_angle(float a) {
    while (a > kPi) a -= kTwoPi;
    while (a < -kPi) a += kTwoPi;
    return a;
}
float wrap_degrees_near(float d) {
    while (d > 180.0f) d -= 360.0f;
    while (d < -180.0f) d += 360.0f;
    return d;
}
Vec2 rotate(Vec2 v, float s, float c) { return {v.x * c - v.y * s, v.x * s + v.y * c}; }
Vec2 mean_of(const std::vector<Vec2>& v) {
    Vec2 m{};
    for (const Vec2& p : v) m += p;
    return v.empty() ? m : m / static_cast<float>(v.size());
}
float max_speed(const std::vector<Vec2>& v) {
    float best = 0.0f;
    for (const Vec2& p : v) best = std::max(best, dot2(p, p));
    return std::sqrt(best);
}
// What gameplay may give as a velocity or a force: finite and no longer than `limit`.
Vec2 bounded(Vec2 v, float limit) {
    auto part = [&](float x) { return std::isnan(x) ? 0.0f : std::clamp(x, -limit, limit); };
    v = {part(v.x), part(v.y)};
    const float l = len2(v);
    return l > limit ? v * (limit / l) : v;
}
float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
float mass_of(const SoftBody2D& body, float area, float ppm) {
    const float density = body.density > 0.0f ? std::clamp(body.density, 0.01f, 10000.0f) : 1.0f;
    return density * std::max(area, 1.0f) / (ppm * ppm);
}
float mean_radius(const std::vector<Vec2>& rest) {
    float radius = 0.0f;
    for (const Vec2& q : rest) radius += len2(q);
    return std::max(radius / static_cast<float>(std::max<std::size_t>(rest.size(), 1)), 1.0f);
}

// A mirrored entity (its own scale or a parent's turns the plane over) as a negative x scale: world_pose() answers with
// positive scales and a half turn, which would rotate the outline instead of mirroring it.
WorldPose soft_pose(const World& world, Entity e) {
    WorldPose pose = world_pose(world, e);
    const Mat4 m = world.world_matrix(e);
    if (m.at(0, 0) * m.at(1, 1) - m.at(1, 0) * m.at(0, 1) < 0.0f) {
        pose.scale.x = -pose.scale.x;
        pose.rotZ = degrees(det::atan2(-m.at(0, 1), -m.at(0, 0)));
    }
    return pose;
}

// SoftBody2D.dents lists the points in the order of the outline as written, in the entity's own space; a mirrored body
// runs the other way round (its points are reversed to stay counter-clockwise) and its x is flipped.
std::size_t dent_slot(std::size_t i, std::size_t n, bool mirrored) { return mirrored ? n - 1 - i : i; }

// Dents as a body may hold them: none longer than `limit`, and together they move nothing. With a mean that is not zero
// the shape matching would push the body along for ever. Dents that are already like that stay as they are, so a saved
// body loads with the same shape.
void settle_dents(std::vector<Vec2>& plastic, const std::vector<Vec2>& rest, float limit) {
    std::vector<Vec2> d(plastic.size());
    for (std::size_t i = 0; i < d.size(); ++i) d[i] = bounded(plastic[i] - rest[i], 1.0e9f);
    for (int pass = 0; pass < 8; ++pass) {
        for (Vec2& q : d) q = bounded(q, limit);
        const Vec2 mean = mean_of(d);
        for (Vec2& q : d) q -= mean;
    }
    float longest = 0.0f;
    for (const Vec2& q : d) longest = std::max(longest, len2(q));
    if (longest > limit && longest > 0.0f)
        for (Vec2& q : d) q *= limit / longest;
    for (std::size_t i = 0; i < d.size(); ++i) plastic[i] = rest[i] + d[i];
}

struct Box2 {
    Vec2 lo{}, hi{};
    void set(const std::vector<Vec2>& p) {
        if (p.empty()) return;
        lo = hi = p[0];
        for (const Vec2& q : p) add(q);
    }
    void add(Vec2 q) {
        lo = {std::min(lo.x, q.x), std::min(lo.y, q.y)};
        hi = {std::max(hi.x, q.x), std::max(hi.y, q.y)};
    }
    bool overlaps(const Box2& o, float grow) const {
        return lo.x - grow <= o.hi.x && o.lo.x - grow <= hi.x && lo.y - grow <= o.hi.y && o.lo.y - grow <= hi.y;
    }
    bool contains(Vec2 p, float grow) const {
        return p.x >= lo.x - grow && p.x <= hi.x + grow && p.y >= lo.y - grow && p.y <= hi.y + grow;
    }
};

struct Fnv {
    std::uint64_t h = 14695981039346656037ull;
    void bytes(const void* data, std::size_t n) {
        const auto* p = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < n; ++i) {
            h ^= p[i];
            h *= 1099511628211ull;
        }
    }
    template <class T>
    void add(const T& v) {
        bytes(&v, sizeof v);
    }
};

// ------------------------------------------------------- polygon math ----
// Even-odd: also right for an outline that is not convex.
bool inside_outline(const std::vector<Vec2>& poly, Vec2 p) {
    bool in = false;
    for (std::size_t i = 0, j = poly.size() - 1; i < poly.size(); j = i++) {
        const Vec2 a = poly[i], b = poly[j];
        if ((a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) in = !in;
    }
    return in;
}

Vec2 closest_on_segment(Vec2 a, Vec2 b, Vec2 p, float* t = nullptr) {
    const Vec2 d = b - a;
    const float l2 = dot2(d, d);
    const float u = l2 > 1.0e-12f ? std::clamp(dot2(p - a, d) / l2, 0.0f, 1.0f) : 0.0f;
    if (t) *t = u;
    return a + d * u;
}

struct EdgeHit {
    std::size_t edge = 0;
    float t = 0.0f;
    float dist = 1.0e30f;
    Vec2 point{};
};
EdgeHit nearest_edge(const std::vector<Vec2>& poly, Vec2 p) {
    EdgeHit best;
    for (std::size_t i = 0; i < poly.size(); ++i) {
        float t = 0.0f;
        const Vec2 q = closest_on_segment(poly[i], poly[(i + 1) % poly.size()], p, &t);
        const float d = len2(p - q);
        if (d < best.dist) best = {i, t, d, q};
    }
    return best;
}

// Outward normal of edge i of a counter-clockwise outline.
Vec2 edge_normal(const std::vector<Vec2>& poly, std::size_t i) {
    const Vec2 d = poly[(i + 1) % poly.size()] - poly[i];
    return normalised({d.y, -d.x}, {0.0f, 1.0f});
}

// Parameter in [0, 1] where p0 + d*t crosses the segment a-b; kNoHit when it does not.
float segment_cross(Vec2 p0, Vec2 d, Vec2 a, Vec2 b) {
    const Vec2 e = b - a;
    const float den = cross2(d, e);
    if (std::fabs(den) < 1.0e-9f) return kNoHit;
    const float t = cross2(a - p0, e) / den, u = cross2(a - p0, d) / den;
    return (t >= 0.0f && t <= 1.0f && u >= 0.0f && u <= 1.0f) ? t : kNoHit;
}

// Entry of the segment p0 -> p0 + d into the capsule a-b of radius r (a == b: a circle). p0 must be outside.
float ray_capsule(Vec2 a, Vec2 b, float r, Vec2 p0, Vec2 d, Vec2& normal) {
    float best = kNoHit;
    const float qa = dot2(d, d);
    if (qa < 1.0e-12f) return best;
    for (const Vec2& c : {a, b}) {
        const Vec2 m = p0 - c;
        const float qb = dot2(m, d), qc = dot2(m, m) - r * r;
        const float disc = qb * qb - qa * qc;
        if (qc <= 0.0f || qb >= 0.0f || disc < 0.0f) continue;
        const float t = (-qb - std::sqrt(disc)) / qa;
        if (t >= 0.0f && t <= 1.0f && t < best) {
            best = t;
            normal = normalised(p0 + d * t - c, {0.0f, 1.0f});
        }
    }
    const Vec2 e = b - a;
    if (dot2(e, e) > 1.0e-12f) {
        const Vec2 side = normalised({e.y, -e.x}, {0.0f, 1.0f});
        for (const float sign : {1.0f, -1.0f}) {
            const Vec2 n = side * sign;
            if (dot2(d, n) >= 0.0f) continue;
            const float t = segment_cross(p0, d, a + n * r, b + n * r);
            if (t < best) {
                best = t;
                normal = n;
            }
        }
    }
    return best;
}

// ----------------------------------------------------------- obstacles ----
struct Feature {
    Vec2 p;
    float radius = 0.0f;
};

// A Box2D shape in world units, as it is at the end of the rigid step.
struct Obstacle {
    enum Kind { Circle, Capsule, Polygon } kind = Circle;
    std::array<Vec2, B2_MAX_POLYGON_VERTICES> v{};
    std::array<Vec2, B2_MAX_POLYGON_VERTICES> n{};
    int count = 0;
    float radius = 0.0f;
    Entity entity;
    b2BodyId body = b2_nullBodyId;
    b2ShapeId shape = b2_nullShapeId;
    int type = 0;  // 0 static, 1 kinematic, 2 dynamic
    bool awake = false;
    bool trigger = false;
    bool oneWay = false;
    bool collides = true;
    std::uint8_t seams = 0;
    float friction = 0.0f, bounciness = 0.0f;
    Vec2 velocity{};
    Box2 box;
    std::vector<Feature> features;

    bool seam_face(int i) const {
        if (!seams) return false;
        constexpr float k = 1.0e-3f;
        const Vec2 d = n[static_cast<std::size_t>(i)];
        return ((seams & 1u) && d.x < -k) || ((seams & 2u) && d.x > k) || ((seams & 4u) && d.y > k) ||
               ((seams & 8u) && d.y < -k);
    }
};

// Signed distance from p to the surface of `o` moved by `off` and grown by `grow` (negative inside), and the outward
// normal there.
float distance_to(const Obstacle& o, Vec2 p, Vec2 off, float grow, Vec2& normal) {
    p -= off;
    if (o.kind != Obstacle::Polygon) {
        const Vec2 q = o.kind == Obstacle::Circle ? o.v[0] : closest_on_segment(o.v[0], o.v[1], p);
        const Vec2 d = p - q;
        const float l = len2(d);
        normal = normalised(d, {0.0f, 1.0f});
        return l - o.radius - grow;
    }
    float deepest = -1.0e30f, open = -1.0e30f;
    int deepestFace = 0, openFace = -1;
    for (int i = 0; i < o.count; ++i) {
        const float s = dot2(o.n[static_cast<std::size_t>(i)], p - o.v[static_cast<std::size_t>(i)]);
        if (s > deepest) {
            deepest = s;
            deepestFace = i;
        }
        if (s > open && !o.seam_face(i)) {
            open = s;
            openFace = i;
        }
    }
    if (deepest <= 0.0f) {  // inside the core: out through the nearest face that is a real surface
        const int face = openFace >= 0 ? openFace : deepestFace;
        normal = o.n[static_cast<std::size_t>(face)];
        return (openFace >= 0 ? open : deepest) - o.radius - grow;
    }
    float best = 1.0e30f;
    Vec2 q{};
    for (int i = 0; i < o.count; ++i) {
        const Vec2 c =
            closest_on_segment(o.v[static_cast<std::size_t>(i)], o.v[static_cast<std::size_t>((i + 1) % o.count)], p);
        const float d = dot2(p - c, p - c);
        if (d < best) {
            best = d;
            q = c;
        }
    }
    normal = normalised(p - q, o.n[static_cast<std::size_t>(deepestFace)]);
    return std::sqrt(best) - o.radius - grow;
}

// A point moving from a to b that entered the grown shape from outside: where, and the normal of the side it came through.
bool sweep_into(const Obstacle& o, Vec2 a, Vec2 b, Vec2 off, float grow, Vec2& entry, Vec2& normal) {
    a -= off;
    b -= off;
    const Vec2 d = b - a;
    if (o.kind != Obstacle::Polygon) {
        const Vec2 c1 = o.kind == Obstacle::Circle ? o.v[0] : o.v[1];
        Vec2 check{};
        if (distance_to(o, a + off, off, grow, check) <= 0.0f) return false;
        const float t = ray_capsule(o.v[0], c1, o.radius + grow, a, d, normal);
        if (t > 1.0f) return false;
        entry = a + d * t + off;
        return true;
    }
    float tIn = 0.0f, tOut = 1.0f;
    int face = -1;
    for (int i = 0; i < o.count; ++i) {
        const Vec2 n = o.n[static_cast<std::size_t>(i)];
        const float s = dot2(n, a - o.v[static_cast<std::size_t>(i)]) - o.radius - grow;
        const float rate = dot2(n, d);
        if (std::fabs(rate) < 1.0e-9f) {
            if (s > 0.0f) return false;
            continue;
        }
        const float t = -s / rate;
        if (rate < 0.0f) {
            if (s > 0.0f && t >= tIn) {
                tIn = t;
                face = i;
            }
        } else {
            tOut = std::min(tOut, t);
        }
        if (s > 0.0f && rate >= 0.0f) return false;
    }
    if (face < 0 || tIn > tOut || o.seam_face(face)) return false;
    entry = a + d * tIn + off;
    normal = o.n[static_cast<std::size_t>(face)];
    return true;
}

// Whether the outline and the shape overlap (sensors, waking).
bool outline_overlaps(const std::vector<Vec2>& poly, const Obstacle& o) {
    Vec2 n{};
    for (const Vec2& p : poly)
        if (distance_to(o, p, {}, 0.0f, n) <= 0.0f) return true;
    if (o.kind != Obstacle::Polygon) {
        const int ends = o.kind == Obstacle::Circle ? 1 : 2;
        for (int i = 0; i < ends; ++i) {
            const Vec2 c = o.v[static_cast<std::size_t>(i)];
            if (inside_outline(poly, c) || nearest_edge(poly, c).dist <= o.radius) return true;
        }
        return false;
    }
    for (int i = 0; i < o.count; ++i) {
        const Vec2 a = o.v[static_cast<std::size_t>(i)], b = o.v[static_cast<std::size_t>((i + 1) % o.count)];
        if (inside_outline(poly, a)) return true;
        for (std::size_t k = 0; k < poly.size(); ++k)
            if (segment_cross(a, b - a, poly[k], poly[(k + 1) % poly.size()]) <= 1.0f) return true;
    }
    return false;
}

struct QueryCtx {
    std::vector<b2ShapeId> ids;
};
bool query_cb(b2ShapeId id, void* ctx) {
    static_cast<QueryCtx*>(ctx)->ids.push_back(id);
    return true;
}

bool make_obstacle(b2ShapeId id, const Soft2DShapeInfo& info, float ppm, Obstacle& o) {
    const b2BodyId body = b2Shape_GetBody(id);
    const b2Transform xf = b2Body_GetTransform(body);
    auto at = [&](b2Vec2 p) {
        const b2Vec2 w = b2TransformPoint(xf, p);
        return Vec2{w.x * ppm, w.y * ppm};
    };
    o.entity = info.entity;
    o.trigger = info.trigger;
    o.oneWay = info.oneWay;
    o.seams = info.seams;
    o.body = body;
    o.shape = id;
    const b2BodyType type = b2Body_GetType(body);
    o.type = type == b2_dynamicBody ? 2 : (type == b2_kinematicBody ? 1 : 0);
    o.awake = o.type != 0 && b2Body_IsAwake(body);
    o.friction = b2Shape_GetFriction(id);
    o.bounciness = b2Shape_GetRestitution(id);
    if (o.type != 0) {
        const b2Vec2 v = b2Body_GetLinearVelocity(body);
        o.velocity = {v.x * ppm, v.y * ppm};
    }
    auto segment = [&](b2Vec2 p1, b2Vec2 p2, float radius) {
        o.kind = Obstacle::Capsule;
        o.v[0] = at(p1);
        o.v[1] = at(p2);
        o.count = 2;
        o.radius = radius * ppm;
    };
    switch (b2Shape_GetType(id)) {
        case b2_circleShape: {
            const b2Circle c = b2Shape_GetCircle(id);
            o.kind = Obstacle::Circle;
            o.v[0] = at(c.center);
            o.count = 1;
            o.radius = c.radius * ppm;
            break;
        }
        case b2_capsuleShape: {
            const b2Capsule c = b2Shape_GetCapsule(id);
            segment(c.center1, c.center2, c.radius);
            break;
        }
        case b2_segmentShape: {
            const b2Segment s = b2Shape_GetSegment(id);
            segment(s.point1, s.point2, 0.0f);
            break;
        }
        case b2_chainSegmentShape: {
            const b2ChainSegment s = b2Shape_GetChainSegment(id);
            segment(s.segment.point1, s.segment.point2, 0.0f);
            break;
        }
        case b2_polygonShape: {
            const b2Polygon g = b2Shape_GetPolygon(id);
            o.kind = Obstacle::Polygon;
            o.count = std::min<int>(g.count, B2_MAX_POLYGON_VERTICES);
            o.radius = g.radius * ppm;
            for (int i = 0; i < o.count; ++i) {
                o.v[static_cast<std::size_t>(i)] = at(g.vertices[i]);
                const b2Vec2 n = b2RotateVector(xf.q, g.normals[i]);
                o.n[static_cast<std::size_t>(i)] = {n.x, n.y};
            }
            break;
        }
        default: return false;
    }
    o.box.lo = o.box.hi = o.v[0];
    for (int i = 1; i < o.count; ++i) o.box.add(o.v[static_cast<std::size_t>(i)]);
    o.box.lo -= Vec2{o.radius, o.radius};
    o.box.hi += Vec2{o.radius, o.radius};
    for (int i = 0; i < o.count; ++i) {
        // A corner whose two sides are both seams lies inside the solid: nothing can touch it.
        if (o.kind == Obstacle::Polygon && o.seam_face(i) && o.seam_face((i + o.count - 1) % o.count)) continue;
        o.features.push_back({o.v[static_cast<std::size_t>(i)], o.radius});
    }
    return true;
}

// Inverse mass of a dynamic body for a push at `point` along `n` (kg, world units).
float body_weight(b2BodyId body, Vec2 point, Vec2 n, float ppm) {
    const float mass = b2Body_GetMass(body);
    if (!(mass > 0.0f)) return 0.0f;
    float w = 1.0f / mass;
    const float inertia = b2Body_GetRotationalInertia(body);
    if (!b2Body_IsFixedRotation(body) && inertia > 0.0f) {
        const b2Vec2 c = b2Body_GetWorldCenterOfMass(body);
        const float arm = cross2(point - Vec2{c.x * ppm, c.y * ppm}, n);
        w += arm * arm / (inertia * ppm * ppm);
    }
    return w;
}

Vec2 body_velocity_at(b2BodyId body, Vec2 point, float ppm) {
    const b2Vec2 v = b2Body_GetWorldPointVelocity(body, {point.x / ppm, point.y / ppm});
    return {v.x * ppm, v.y * ppm};
}

void push_body(b2BodyId body, Vec2 impulse, Vec2 point, float ppm) {
    b2Body_ApplyLinearImpulse(body, {impulse.x / ppm, impulse.y / ppm}, {point.x / ppm, point.y / ppm}, true);
}

struct Bounce {
    std::size_t i = 0;
    Vec2 n, surface;
    float approach = 0.0f;  // normal speed before the contacts, negative = closing
    float e = 0.0f;
};

// How far a dynamic body is moved at the end of the step to take depth out of its contacts with soft bodies.
struct Shift {
    b2BodyId body = b2_nullBodyId;
    Vec2 by{};
};

// ---- what holds a dynamic body: static and kinematic shapes it touches, and dynamic bodies that are held themselves

// The supports of a body are the directions it cannot move in: unit vectors towards what holds it.
struct Hold {
    std::vector<Vec2> supports;
    bool jointed = false;  // never moved by hand: that would pull its joints apart
    Vec2 before{};         // its velocity (Box2D units) when the rigid step ended
};
constexpr std::size_t kMaxHeldBodies = 256;  // of one pile followed from the bodies the soft ones touch

// Adds a contact with normal d (towards what holds); false when it says nothing new.
bool add_support(std::vector<Vec2>& supports, Vec2 d) {
    for (const Vec2 s : supports)
        if (dot2(s, d) > 0.9f) return false;
    supports.push_back(d);
    return true;
}

// What is left of the direction `m` once the supports took what goes into them: nothing when wedged.
Vec2 give_way(const std::vector<Vec2>& supports, Vec2 m) {
    for (int pass = 0; pass < 2; ++pass)
        for (const Vec2 s : supports)
            if (const float k = dot2(m, s); k > 0.0f) m -= s * k;
    for (const Vec2 s : supports)
        if (dot2(m, s) > 0.05f) return {};
    return dot2(m, m) > 1.0e-4f ? m : Vec2{};
}

// The supports of `seeds` and of every body piled up with them, from Box2D's contacts.
std::map<std::uint64_t, Hold> find_holds(const std::vector<b2BodyId>& seeds) {
    struct Leaning {
        std::size_t on;
        Vec2 n;  // towards the other
    };
    std::vector<b2BodyId> bodies;
    std::map<std::uint64_t, std::size_t> index;
    auto index_of = [&](b2BodyId body) {
        const auto [it, fresh] = index.emplace(b2StoreBodyId(body), bodies.size());
        if (fresh) bodies.push_back(body);
        return it->second;
    };
    for (const b2BodyId body : seeds) index_of(body);
    std::vector<Hold> holds;
    std::vector<std::vector<Leaning>> leaning;
    std::vector<b2ContactData> contacts;
    for (std::size_t i = 0; i < bodies.size(); ++i) {
        const b2BodyId body = bodies[i];
        Hold hold;
        hold.jointed = b2Body_GetJointCount(body) > 0;
        const b2Vec2 velocity = b2Body_GetLinearVelocity(body);
        hold.before = {velocity.x, velocity.y};
        std::vector<Leaning> on;
        contacts.resize(static_cast<std::size_t>(std::max(b2Body_GetContactCapacity(body), 0)));
        const int n =
            contacts.empty() ? 0 : b2Body_GetContactData(body, contacts.data(), static_cast<int>(contacts.size()));
        for (int c = 0; c < n; ++c) {
            const b2ContactData& data = contacts[static_cast<std::size_t>(c)];
            if (data.manifold.pointCount <= 0) continue;
            const bool first = B2_ID_EQUALS(b2Shape_GetBody(data.shapeIdA), body);
            const b2BodyId other = b2Shape_GetBody(first ? data.shapeIdB : data.shapeIdA);
            const Vec2 normal = Vec2{data.manifold.normal.x, data.manifold.normal.y} * (first ? 1.0f : -1.0f);
            if (b2Body_GetType(other) != b2_dynamicBody) {
                add_support(hold.supports, normal);
            } else if (index.count(b2StoreBodyId(other)) != 0 || bodies.size() < kMaxHeldBodies) {
                on.push_back({index_of(other), normal});
            }
        }
        holds.push_back(std::move(hold));
        leaning.push_back(std::move(on));
    }
    // A body held along a contact holds whoever leans on it that way: wall - box - box.
    bool changed = true;
    for (std::size_t round = 0; changed && round <= bodies.size(); ++round) {
        changed = false;
        for (std::size_t i = 0; i < bodies.size(); ++i)
            for (const Leaning& l : leaning[i]) {
                if (dot2(give_way(holds[l.on].supports, l.n), l.n) >= 0.5f) continue;
                changed = add_support(holds[i].supports, l.n) || changed;
            }
    }
    std::map<std::uint64_t, Hold> out;
    for (std::size_t i = 0; i < bodies.size(); ++i) out.emplace(b2StoreBodyId(bodies[i]), std::move(holds[i]));
    return out;
}

// Takes from a held body the speed into what holds it that the soft contacts gave it: Box2D would only take it out in
// the next step, and by then a light body under a heavy soft one is through a thin floor. A body that already moved
// that way (on a lift going down) keeps doing so.
void stay_held(b2BodyId body, const Hold& hold) {
    const b2Vec2 now = b2Body_GetLinearVelocity(body);
    Vec2 v{now.x, now.y};
    for (const Vec2 d : hold.supports)
        if (const float more = dot2(v, d) - std::max(dot2(hold.before, d), 0.0f); more > 0.0f) v -= d * more;
    if (v.x != now.x || v.y != now.y) b2Body_SetLinearVelocity(body, {v.x, v.y});
}

// ---- moving a dynamic body without putting it into anything

struct CastCtx {
    b2BodyId self;
    float fraction = 1.0f;
};
float clear_cb(b2ShapeId shape, b2Vec2, b2Vec2, float fraction, void* context) {
    CastCtx& ctx = *static_cast<CastCtx*>(context);
    if (b2Shape_IsSensor(shape) || B2_ID_EQUALS(b2Shape_GetBody(shape), ctx.self)) return -1.0f;
    ctx.fraction = std::min(ctx.fraction, fraction);
    return ctx.fraction;
}

// The part (0..1) of the move `by` (metres) that the body's shapes can make before one of them runs into something.
float clear_fraction(b2WorldId world, b2BodyId body, b2Vec2 by) {
    std::vector<b2ShapeId> shapes(static_cast<std::size_t>(std::max(b2Body_GetShapeCount(body), 0)));
    if (shapes.empty()) return 1.0f;
    const int n = b2Body_GetShapes(body, shapes.data(), static_cast<int>(shapes.size()));
    const b2Transform xf = b2Body_GetTransform(body);
    // Cast slightly shrunk shapes: a body rests on its floor touching it, which is not a hit on the way along it.
    constexpr float kInset = 0.02f;  // metres, four times Box2D's slop
    CastCtx ctx{body};
    for (int i = 0; i < n; ++i) {
        const b2ShapeId shape = shapes[static_cast<std::size_t>(i)];
        if (b2Shape_IsSensor(shape)) continue;
        std::array<b2Vec2, B2_MAX_POLYGON_VERTICES> v{};
        int count = 0;
        float radius = 0.0f;
        switch (b2Shape_GetType(shape)) {
            case b2_circleShape: {
                const b2Circle c = b2Shape_GetCircle(shape);
                v[0] = c.center;
                count = 1;
                radius = c.radius - std::min(kInset, 0.5f * c.radius);
                break;
            }
            case b2_capsuleShape: {
                const b2Capsule c = b2Shape_GetCapsule(shape);
                v[0] = c.center1;
                v[1] = c.center2;
                count = 2;
                radius = c.radius - std::min(kInset, 0.5f * c.radius);
                break;
            }
            case b2_polygonShape: {
                const b2Polygon g = b2Shape_GetPolygon(shape);
                count = std::min<int>(g.count, B2_MAX_POLYGON_VERTICES);
                float inner = 1.0e30f;
                for (int k = 0; k < count; ++k)
                    inner = std::min(inner, b2Dot(g.normals[k], b2Sub(g.vertices[k], g.centroid)));
                float inset = std::min(kInset, 0.5f * std::max(inner + g.radius, 0.0f));
                radius = std::max(g.radius - inset, 0.0f);
                inset -= g.radius - radius;
                for (int k = 0; k < count; ++k) {
                    const b2Vec2 a = g.normals[(k + count - 1) % count], b = g.normals[k];
                    const float s = inset / std::max(1.0f + b2Dot(a, b), 0.1f);
                    v[static_cast<std::size_t>(k)] = b2MulSub(g.vertices[k], s, b2Add(a, b));
                }
                break;
            }
            case b2_segmentShape: {
                const b2Segment s = b2Shape_GetSegment(shape);
                v[0] = s.point1;
                v[1] = s.point2;
                count = 2;
                break;
            }
            default: continue;
        }
        for (int k = 0; k < count; ++k)
            v[static_cast<std::size_t>(k)] = b2TransformPoint(xf, v[static_cast<std::size_t>(k)]);
        const b2ShapeProxy proxy = b2MakeProxy(v.data(), count, radius);
        const b2Filter own = b2Shape_GetFilter(shape);
        b2QueryFilter filter = b2DefaultQueryFilter();
        filter.categoryBits = own.categoryBits;
        filter.maskBits = own.maskBits;
        b2World_CastShape(world, &proxy, by, filter, clear_cb, &ctx);
    }
    return ctx.fraction;
}

// A dynamic body still enough (`still` in metres per second) to sleep with the soft body it rests on: Box2D alone
// never lets it, as the gravity it gets each step is only taken back afterwards.
bool can_rest(b2WorldId world, b2BodyId body, float still) {
    if (!b2World_IsSleepingEnabled(world) || !b2Body_IsSleepEnabled(body) || b2Body_GetJointCount(body) > 0)
        return false;
    const b2Vec2 v = b2Body_GetLinearVelocity(body);
    if (!(b2Length(v) < still) || !(std::fabs(b2Body_GetAngularVelocity(body)) < 0.2f)) return false;
    // Alone: putting it to sleep puts its whole pile to sleep.
    std::vector<b2ContactData> contacts(static_cast<std::size_t>(std::max(b2Body_GetContactCapacity(body), 0)));
    const int n =
        contacts.empty() ? 0 : b2Body_GetContactData(body, contacts.data(), static_cast<int>(contacts.size()));
    for (int i = 0; i < n; ++i) {
        const b2ContactData& c = contacts[static_cast<std::size_t>(i)];
        const b2BodyId a = b2Shape_GetBody(c.shapeIdA);
        const b2BodyId other = B2_ID_EQUALS(a, body) ? b2Shape_GetBody(c.shapeIdB) : a;
        if (b2Body_GetType(other) == b2_dynamicBody) return false;
    }
    return true;
}

struct Seen {
    bool trigger = false;
    Vec2 point{}, normal{};  // normal from the pair's first entity to the second
    float speed = 0.0f;
};

}  // namespace

// Points a and b of a body (weights u and t, inverse masses wa and wc) against a dynamic rigid body at `at`; n points
// from the rigid body to them, `target` is the speed apart to reach, jn and jt the impulses given so far.
struct Soft2D::RigidContact {
    Frame* f;
    std::size_t a, b;
    float u, t, wa, wc;
    b2BodyId body;
    Vec2 at, n;
    float mu, target;
    float jn = 0.0f, jt = 0.0f;
};

struct Soft2D::Frame {
    std::uint64_t key = 0;
    Rec* rec = nullptr;
    SoftBody2D* sb = nullptr;
    SoftBody2DRuntime* rt = nullptr;
    SoftBody2DMaterial mat;
    std::size_t n = 0;
    float mass = 1.0f, pointMass = 1.0f, radius = 1.0f, restArea = 1.0f;
    std::uint64_t category = 1, mask = ~0ull;
    bool awake = true;
    bool touchesDynamic = false;  // an awake dynamic body that is not at rest: no sleeping under or on it
    Vec2 origin{};                // p, x0 and predicted are solved around it: as precise far out as at the centre
    std::vector<Vec2> x0, predicted, staticNormal, staticBefore;
    // Where each point was when the substep began, which no correction moves: the side it came from against the world.
    std::vector<Vec2> from;
    std::vector<Bounce> bounces;
    std::vector<Obstacle> obstacles;
    Box2 box;
    Vec2 gravity{};  // of this body

    std::vector<Vec2>& p() { return rt->points; }
    // Moves a point without giving it speed.
    void move(std::size_t i, Vec2 by) {
        p()[i] += by;
        x0[i] += by;
        predicted[i] += by;
    }
    void add_contact(Entity other, Vec2 normal, Vec2 point, float speed) {
        for (Contact& c : rec->contacts)
            if (c.other == other && dot2(c.normal, normal) > 0.9f) {
                c.speed = std::max(c.speed, speed);
                return;
            }
        rec->contacts.push_back({other, normal, point, speed});
    }
};

void Soft2D::reset() {
    recs_.clear();
    order_.clear();
    touches_.clear();
    warned_.clear();
    clamped_.clear();
}

void Soft2D::warn_clamped(const World& world, Entity e) {
    if (clamped_.insert(e.bits()).second)
        FA_WARN("physics",
                "SoftBody2D on '{}': a velocity above {:g} units per second, or a force that accelerates it by more "
                "than {:g} units per second squared, was cut to that limit.",
                world.id_of(e), kMaxSpeed, kMaxAccel);
}

void Soft2D::wake_partners(World& world, std::uint64_t key) const {
    for (const auto& [pair, touch] : touches_) {
        if (pair.first != key && pair.second != key) continue;
        auto other = recs_.find(pair.first == key ? pair.second : pair.first);
        if (other == recs_.end() || !world.alive(other->second.e)) continue;
        if (SoftBody2D* sb = world.get<SoftBody2D>(other->second.e)) {
            sb->rt.asleep = false;
            sb->rt.stillTime = 0.0f;
        }
    }
}

void Soft2D::wake_bodies(const Rec& rec) const {
    for (const b2BodyId b : rec.touchedBodies)
        if (b2Body_IsValid(b)) b2Body_SetAwake(b, true);
}

void Soft2D::remove(World& world, std::uint64_t key) {
    wake_partners(world, key);  // what rested on or against the body loses its support
    // A body that is only switched off falls when it comes back: what held it may be gone by then.
    if (auto it = recs_.find(key); it != recs_.end() && world.alive(it->second.e))
        if (SoftBody2D* sb = world.get<SoftBody2D>(it->second.e)) {
            sb->rt.asleep = false;
            sb->rt.stillTime = 0.0f;
        }
    for (auto it = touches_.begin(); it != touches_.end();) {
        const auto [first, second] = it->first;
        if (first != key && second != key) {
            ++it;
            continue;
        }
        const Entity a = Entity::from_bits(first), b = Entity::from_bits(second);
        CollisionEvent ev;
        ev.phase = CollisionEvent::Phase::End;
        ev.a = it->second.trigger ? b : a;
        ev.b = it->second.trigger ? a : b;
        ev.trigger = it->second.trigger;
        world.events().collisions.push_back(ev);
        it = touches_.erase(it);
    }
    if (auto it = recs_.find(key); it != recs_.end()) {
        wake_bodies(it->second);
        recs_.erase(it);
    }
}

void Soft2D::sync(World& world, float ppm) {
    if (recs_.empty() && world.count<SoftBody2D>() == 0) return;
    ++stamp_;
    order_.clear();
    const float scale = ppm / 100.0f;
    for (const Entity e : world.entities()) {
        SoftBody2D* sb = world.get<SoftBody2D>(e);
        if (!sb || !sb->enabled || world.pending_destroy(e) || !world.active_in_hierarchy(e)) continue;
        const std::uint64_t key = e.bits();
        auto warn = [&](const char* what) {
            if (warned_.insert(key).second) FA_WARN("physics", "SoftBody2D on '{}': {}", world.id_of(e), what);
        };
        if (world.get<RigidBody2D>(e) || world.get<Collider2D>(e)) {
            warn("not simulated while the entity also has a RigidBody2D or a Collider2D: remove them, the soft body "
                 "is its own body and collider.");
            continue;
        }
        const WorldPose pose = soft_pose(world, e);
        if (!finite2(xy(pose.position)) || !finite2(xy(pose.scale)) || !std::isfinite(pose.rotZ) ||
            std::fabs(pose.position.x) > 1.0e9f || std::fabs(pose.position.y) > 1.0e9f) {
            warn("not simulated: its Transform is not a finite number or is out of range.");
            continue;
        }
        SoftBody2DRuntime& rt = sb->rt;
        Fnv sig;
        sig.add(static_cast<std::int32_t>(sb->shape));
        sig.add(sb->radius);
        sig.add(sb->size.x);
        sig.add(sb->size.y);
        sig.add(sb->pointCount);
        for (std::size_t i = 0; i < sb->points.size(); ++i) sig.add(sb->points[i]);
        const bool same = rt.owner == key && !rt.points.empty();
        bool wake = false, moved = false;  // moved: what leans on the body must look again
        bool fresh = false;                // built anew just now
        // The world scale comes out of a matrix, with rounding that changes as the body turns: only a real change counts.
        const bool resized = same && (std::fabs(pose.scale.x - rt.scale.x) > 1.0e-3f * std::fabs(rt.scale.x) ||
                                      std::fabs(pose.scale.y - rt.scale.y) > 1.0e-3f * std::fabs(rt.scale.y));
        const bool flipped = same && (pose.scale.x < 0.0f) != (rt.scale.x < 0.0f);
        if (!same || resized || rt.signature != sig.h) {
            std::vector<Vec2> rest = soft_body2d_outline(*sb);
            for (Vec2& q : rest) q = {q.x * pose.scale.x, q.y * pose.scale.y};
            const float area = soft_body2d_area(rest);
            if (rest.empty() || !(std::fabs(area) >= 1.0f) || !(std::fabs(area) < 1.0e12f)) {
                warn("not simulated: the outline has no usable area (check points, radius, size and scale).");
                rt = {};
                continue;
            }
            if (area < 0.0f) std::reverse(rest.begin(), rest.end());
            const SoftBody2DRuntime old = same ? rt : SoftBody2DRuntime{};
            rt = {};
            rt.owner = key;
            rt.signature = sig.h;
            rt.scale = xy(pose.scale);
            rt.rest = std::move(rest);
            rt.plastic = rt.rest;
            const float turned = radians(pose.rotZ);
            rt.center = same ? old.center : xy(pose.position);
            rt.angle = same ? old.angle : turned;
            rt.lastPos = same ? old.lastPos : pose.position;
            rt.lastRotZ = same ? old.lastRotZ : pose.rotZ;
            // Mirroring changes what angle the same Transform means: it is not a turn of the body.
            if (flipped) {
                rt.angle = old.angle + radians(wrap_degrees_near(pose.rotZ - old.lastRotZ));
                rt.lastRotZ = pose.rotZ;
            }
            rt.lastVelocity = bounded(sb->velocity, kMaxSpeed);
            if (finite2(sb->velocity)) {
                if (len2(rt.lastVelocity - sb->velocity) > 1.0f) warn_clamped(world, e);
                sb->velocity = rt.lastVelocity;
            }
            float s = 0.0f, c = 1.0f;
            det::sin_cos(rt.angle, s, c);
            rt.points.reserve(rt.rest.size());
            for (const Vec2& q : rt.rest) rt.points.push_back(rt.center + rotate(q, s, c));
            rt.previous = rt.points;
            rt.velocities.assign(rt.points.size(), rt.lastVelocity);
            rt.previousCenter = rt.center;
            rt.previousAngle = rt.angle;
            wake = moved = fresh = true;
        }
        // Dents written by gameplay (or loaded with the scene): the rest shape follows them.
        bool dentsChanged = rt.dents.size() != sb->dents.size();
        for (std::size_t i = 0; !dentsChanged && i < rt.dents.size(); ++i) dentsChanged = rt.dents[i] != sb->dents[i];
        if (dentsChanged) {
            rt.dents.clear();
            for (std::size_t i = 0; i < sb->dents.size(); ++i) rt.dents.push_back(sb->dents[i]);
            rt.plastic = rt.rest;
            const std::size_t n = rt.rest.size();
            if (rt.dents.size() == 2 * n) {
                const bool mirrored = rt.scale.x < 0.0f;
                for (std::size_t i = 0; i < n; ++i) {
                    const std::size_t k = dent_slot(i, n, mirrored);
                    Vec2 d{rt.dents[2 * k], rt.dents[2 * k + 1]};
                    if (!finite2(d)) d = {};
                    if (mirrored) d.x = -d.x;
                    rt.plastic[i] += d;
                }
                settle_dents(rt.plastic, rt.rest, std::clamp(sb->dentLimit, 0.0f, 1.0f) * mean_radius(rt.rest));
                // A dented body starts dented (a loaded scene): from the undented shape the dents would bend it again.
                if (fresh) {
                    float s = 0.0f, c = 1.0f;
                    det::sin_cos(rt.angle, s, c);
                    for (std::size_t i = 0; i < n; ++i) rt.points[i] = rt.center + rotate(rt.plastic[i], s, c);
                    rt.previous = rt.points;
                }
            }
            wake = moved = true;
        }
        const Vec2 move = xy(pose.position) - xy(rt.lastPos);
        const float turn = wrap_degrees_near(pose.rotZ - rt.lastRotZ);
        const float eps = 1.0e-3f * scale + 1.0e-6f * std::max(std::fabs(pose.position.x), std::fabs(pose.position.y));
        if (std::fabs(move.x) > eps || std::fabs(move.y) > eps || std::fabs(turn) > 1.0e-3f) {  // a teleport
            float s = 0.0f, c = 1.0f;
            det::sin_cos(radians(turn), s, c);
            for (Vec2& q : rt.points) q = rt.center + rotate(q - rt.center, s, c) + move;
            rt.center += move;
            rt.angle += radians(turn);
            rt.previous = rt.points;
            rt.previousCenter = rt.center;
            rt.previousAngle = rt.angle;
            rt.lastPos = pose.position;
            rt.lastRotZ = pose.rotZ;
            wake = moved = true;
        }
        if (sb->velocity.x != rt.lastVelocity.x || sb->velocity.y != rt.lastVelocity.y) {
            if (finite2(sb->velocity)) {
                const Vec2 written = bounded(sb->velocity, kMaxSpeed);
                if (len2(written - sb->velocity) > 1.0f) warn_clamped(world, e);
                const Vec2 delta = written - rt.lastVelocity;
                for (Vec2& v : rt.velocities) v += delta;
                sb->velocity = rt.lastVelocity = written;
                wake = true;
            } else {
                sb->velocity = rt.lastVelocity;
            }
        }
        if (wake) {
            rt.asleep = false;
            rt.stillTime = 0.0f;
        }
        if (moved) wake_partners(world, key);
        Rec& rec = recs_[key];
        if (rec.seen == 0) rec.signatureDirty = rt.asleep;  // a world rebuilt around a sleeping body
        rec.e = e;
        rec.seen = stamp_;
        order_.push_back(key);
    }
    std::vector<std::uint64_t> gone;
    for (const auto& [key, rec] : recs_)
        if (rec.seen != stamp_) gone.push_back(key);
    for (const std::uint64_t key : gone) remove(world, key);
}

void Soft2D::step(World& world, b2WorldId physicsWorld, const Soft2DShapeLookup& lookup, float ppm, float dt) {
    if (order_.empty() || !(dt > 0.0f) || !std::isfinite(dt)) return;
    const float scale = ppm / 100.0f;
    const float skin = 1.0f * scale;
    const float touch = 0.5f * scale;
    const float still = 6.0f * scale;  // world units per second below which a body is at rest
    const int steps = std::clamp(static_cast<int>(std::ceil(dt / kSubStep - 1.0e-3f)), 1, kMaxSubSteps);
    const float h = dt / static_cast<float>(steps);
    const Vec2 gravity = world.settings().gravity2D;

    std::vector<Frame> frames;
    frames.reserve(order_.size());
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end() || !world.alive(it->second.e)) continue;
        SoftBody2D* sb = world.get<SoftBody2D>(it->second.e);
        if (!sb || !sb->rt.built()) continue;
        Frame f;
        f.key = key;
        f.rec = &it->second;
        f.sb = sb;
        f.rt = &sb->rt;
        f.mat = soft_body2d_material(*sb);
        f.n = f.rt->points.size();
        f.restArea = std::max(soft_body2d_area(f.rt->rest), 1.0f);
        f.mass = mass_of(*sb, f.restArea, ppm);
        f.pointMass = f.mass / static_cast<float>(f.n);
        f.radius = mean_radius(f.rt->rest);
        f.gravity = gravity * std::clamp(finite_or(sb->gravityScale, 1.0f), -kMaxGravityScale, kMaxGravityScale);
        f.category = category_bits(sb->layer);
        f.mask = mask_bits(sb->mask);
        f.x0 = f.from = f.rt->points;
        f.predicted = f.rt->points;
        f.staticNormal.assign(f.n, {});
        f.staticBefore.assign(f.n, {});
        f.rt->previous = f.rt->points;
        f.rt->previousCenter = f.rt->center;
        f.rt->previousAngle = f.rt->angle;
        f.box.set(f.rt->points);
        frames.push_back(std::move(f));
    }

    // ---- what each body may touch this step, sorted so that the order of Box2D's tree never matters
    for (Frame& f : frames) {
        const float speed = f.rt->asleep ? 0.0f : std::min(max_speed(f.rt->velocities), kMaxSpeed);
        const float fall = f.rt->asleep ? 0.0f : len2(f.gravity) * dt * dt;
        const float reach = speed * dt + fall + len2(f.rec->force) / f.mass * dt * dt;
        const float margin = std::min(finite_or(reach, 0.0f), kMaxSpeed * dt) + 4.0f * scale;
        const b2AABB area{{(f.box.lo.x - margin) / ppm, (f.box.lo.y - margin) / ppm},
                          {(f.box.hi.x + margin) / ppm, (f.box.hi.y + margin) / ppm}};
        b2QueryFilter filter = b2DefaultQueryFilter();
        filter.categoryBits = f.category;
        filter.maskBits = f.mask;
        QueryCtx ctx;
        b2World_OverlapAABB(physicsWorld, area, filter, query_cb, &ctx);
        for (const b2ShapeId id : ctx.ids) {
            Soft2DShapeInfo info;
            if (!lookup(id, info) || !live(world, info.entity)) continue;
            Obstacle o;
            if (make_obstacle(id, info, ppm, o)) f.obstacles.push_back(std::move(o));
        }
        std::sort(f.obstacles.begin(), f.obstacles.end(), [](const Obstacle& a, const Obstacle& b) {
            return std::make_tuple(a.entity.bits(), static_cast<int>(a.kind), a.v[0].x, a.v[0].y, a.v[1].x, a.v[1].y) <
                   std::make_tuple(b.entity.bits(), static_cast<int>(b.kind), b.v[0].x, b.v[0].y, b.v[1].x, b.v[1].y);
        });
    }

    // What holds a sleeping body: the shapes right around it, gravity and its own material. Another value wakes it.
    auto signature = [&](Frame& f) {
        Fnv s;
        s.add(gravity.x);
        s.add(gravity.y);
        s.add(f.sb->gravityScale);
        s.add(f.sb->density);
        s.add(f.sb->layer);
        s.add(f.sb->mask);
        s.add(f.mat);
        for (const Obstacle& o : f.obstacles) {
            if ((o.type == 2 && o.awake) || !o.box.overlaps(f.box, 4.0f * scale)) continue;
            s.add(o.entity.bits());
            s.add(o.trigger);
            for (int i = 0; i < o.count; ++i) {
                s.add(o.v[static_cast<std::size_t>(i)].x);
                s.add(o.v[static_cast<std::size_t>(i)].y);
            }
            s.add(o.radius);
        }
        return s.h;
    };

    // ---- waking
    for (Frame& f : frames) {
        if (!f.sb->allowSleep) f.rt->asleep = false;
        if (!f.rt->asleep) continue;
        bool wake = f.rec->force.x != 0.0f || f.rec->force.y != 0.0f;
        for (const Obstacle& o : f.obstacles) {
            if (o.type != 2 || !o.awake || o.trigger || !o.box.overlaps(f.box, 2.0f * scale)) continue;
            // Moving near it, or in it however slowly: a sleeping body holds nothing back.
            Vec2 n{};
            bool in = len2(o.velocity) > still || outline_overlaps(f.p(), o);
            for (std::size_t i = 0; !in && i < f.n; ++i) in = distance_to(o, f.p()[i], {}, skin, n) < touch;
            wake = wake || in;
        }
        if (f.rec->signatureDirty) {
            f.rec->sleepSignature = signature(f);
            f.rec->signatureDirty = false;
        } else if (signature(f) != f.rec->sleepSignature) {
            wake = true;
        }
        if (wake) {
            f.rt->asleep = false;
            f.rt->stillTime = 0.0f;
        }
    }
    auto collide_pair = [](const Frame& a, const Frame& b) {
        return (a.category & b.mask) != 0 && (b.category & a.mask) != 0;
    };
    for (Frame& a : frames) {
        if (a.rt->asleep || max_speed(a.rt->velocities) <= still) continue;
        for (Frame& b : frames)
            if (b.rt->asleep && collide_pair(a, b) && a.box.overlaps(b.box, 2.0f * scale)) {
                b.rt->asleep = false;
                b.rt->stillTime = 0.0f;
            }
    }
    for (Frame& f : frames) {
        f.awake = !f.rt->asleep;
        if (f.awake) {
            f.rec->contacts.clear();
            f.rec->touchedBodies.clear();
            // What fell asleep resting on it wakes with it.
            for (const b2BodyId b : f.rec->resting)
                if (b2Body_IsValid(b)) b2Body_SetAwake(b, true);
            if (!f.rec->resting.empty())
                for (Obstacle& o : f.obstacles) o.awake = o.type != 0 && b2Body_IsAwake(o.body);
            f.rec->resting.clear();
        }
        // One-way platforms: the body lands on one it was wholly above, or keeps standing on one it stood on.
        std::set<std::uint64_t> held;
        const float slop = std::max(4.0f * scale, 0.1f * f.radius);
        for (Obstacle& o : f.obstacles) {
            if (!o.oneWay) continue;
            const float up = b2Body_GetRotation(o.body).c >= 0.0f ? 1.0f : -1.0f;
            const float top = up > 0.0f ? o.box.hi.y : -o.box.lo.y;
            float bottom = 1.0e30f, closing = 0.0f;
            for (std::size_t i = 0; i < f.n; ++i) bottom = std::min(bottom, up * f.rt->points[i].y);
            closing = std::max(0.0f, -up * (mean_of(f.rt->velocities).y - o.velocity.y));
            o.collides = bottom >= top - slop - closing * dt || f.rec->oneWayHeld.count(b2StoreShapeId(o.shape)) != 0;
            // Held only while the body is still around the platform's top.
            if (o.collides && f.box.overlaps(o.box, 2.0f * scale)) held.insert(b2StoreShapeId(o.shape));
        }
        f.rec->oneWayHeld = std::move(held);
    }

    // Contacts with dynamic rigid bodies and between soft ones: found with the positions, solved on the velocities with
    // the true masses of both sides, so that every impulse one gets the other loses. Depth is taken out of both
    // positions, which moves nothing faster: `shifts` is what the rigid bodies are moved by, applied when the step is
    // done. A rigid body held by the world gives only as far as what holds it lets it.
    std::vector<b2BodyId> seeds;
    std::set<std::uint64_t> seeded;
    for (const Frame& f : frames) {
        if (!f.awake) continue;
        for (const Obstacle& o : f.obstacles)
            if (o.type == 2 && !o.trigger && o.collides && seeded.insert(b2StoreBodyId(o.body)).second)
                seeds.push_back(o.body);
    }
    const std::map<std::uint64_t, Hold> holds = find_holds(seeds);
    std::vector<RigidContact> rigid;
    struct Touching {
        Frame* one;
        Frame* two;
        Vec2 n;  // the push on `one`
    };
    std::vector<Touching> touching;  // of this substep
    // Whether a body cannot be moved along `m`: asleep, or the world is behind it, directly or through other bodies.
    auto grounded = [](const Frame& f, Vec2 m) {
        return !f.awake ||
               std::any_of(f.rec->ground.begin(), f.rec->ground.end(), [&](Vec2 d) { return dot2(d, m) > 0.5f; });
    };
    std::map<std::uint64_t, Shift> shifts;
    auto shift_of = [&](b2BodyId body) {
        auto it = shifts.find(b2StoreBodyId(body));
        return it == shifts.end() ? Vec2{} : it->second.by;
    };
    // Points a and b of `f` (weights 1-t and t; a == b and t == 0 for a single point) against the body of `o`: n points
    // out of the body, depth <= 0 is the gap still left, `at` is where on the body as it is now (the end of the step).
    auto meet = [&](Frame& f, std::size_t a, std::size_t b, float t, const Obstacle& o, Vec2 n, Vec2 at, float depth,
                    float approach, float mu, float e) {
        const float u = 1.0f - t;
        const float wa = dot2(n, f.staticBefore[a]) < -0.5f ? 0.0f : 1.0f / f.pointMass;
        const float wc = dot2(n, f.staticBefore[b]) < -0.5f ? 0.0f : 1.0f / f.pointMass;
        float target = depth / h;  // apart: it may close the gap and no more
        if (depth > 0.0f) target = approach < -40.0f * scale ? -e * approach : 0.0f;
        const auto found = holds.find(b2StoreBodyId(o.body));
        static const Hold loose;
        const Hold& hold = found == holds.end() ? loose : found->second;
        const float points = wa * u * u + wc * t * t;
        rigid.push_back({&f, a, b, u, t, wa, wc, o.body, at, n, mu, target});
        if (!(depth > 0.0f)) return;
        // The correction moves a body outside the rigid step, so only where Box2D's contacts say nothing holds it.
        const float invMass = 1.0f / b2Body_GetMass(o.body);
        const Vec2 way = give_way(hold.supports, -n);
        const float wl = std::max(dot2(way, -n), 0.0f) * invMass;
        if (hold.jointed && wl > 0.0f) {
            // Free, but its joints forbid moving it by hand: the points give all the way. That adds no speed to them;
            // the impulses below trade it, so the body loses what the points gain.
            if (!(points > 0.0f)) return;
            f.move(a, n * (depth / points * wa * u));
            f.move(b, n * (depth / points * wc * t));
            return;
        }
        if (!(points + wl > 0.0f)) return;  // held on both sides
        const float lambda = depth / (points + wl);
        if (!(wl > 0.0f)) {
            // Held: a wall as far as the points go. The correction counts in their speed, so none of it is stored
            // up in the body's shape.
            const Vec2 surface = body_velocity_at(o.body, at, ppm);
            f.p()[a] += n * (lambda * wa * u);
            f.p()[b] += n * (lambda * wc * t);
            if (wa * u > 0.0f) f.bounces.push_back({a, n, surface, std::min(approach, 0.0f), e});
            if (wc * t > 0.0f) f.bounces.push_back({b, n, surface, std::min(approach, 0.0f), e});
            return;
        }
        f.move(a, n * (lambda * wa * u));
        f.move(b, n * (lambda * wc * t));
        Shift& s = shifts[b2StoreBodyId(o.body)];
        s.body = o.body;
        s.by += way * (lambda * invMass);
    };
    // A dynamic body that gives way. One asleep that is only touched holds like a wall.
    auto gives = [&](const Obstacle& o, float approach) {
        return o.type == 2 && b2Body_GetMass(o.body) > 0.0f && (b2Body_IsAwake(o.body) || approach < -10.0f * scale);
    };

    for (Frame& f : frames) {
        if (!f.awake) continue;
        const Vec2 c = mean_of(f.p());
        f.origin = {std::floor(finite_or(c.x, 0.0f)), std::floor(finite_or(c.y, 0.0f))};
        for (Vec2& q : f.p()) q -= f.origin;
    }

    // ---- the substeps
    for (int sub = 0; sub < steps; ++sub) {
        const float later = dt - static_cast<float>(sub + 1) * h;  // how much of the rigid step is still to come

        for (Frame& f : frames) {
            f.box.set(f.p());
            if (!f.awake) continue;
            const Vec2 accel = f.gravity + f.rec->force / f.mass;
            const float drag = 1.0f / (1.0f + std::max(finite_or(f.sb->linearDamping, 0.0f), 0.0f) * h);
            std::vector<Vec2>& p = f.p();
            std::vector<Vec2>& v = f.rt->velocities;
            for (std::size_t i = 0; i < f.n; ++i) {
                f.x0[i] = f.from[i] = p[i];
                v[i] = (v[i] + accel * h) * drag;
                p[i] += v[i] * h;
                f.predicted[i] = p[i];
            }
            f.staticBefore.swap(f.staticNormal);
            f.staticNormal.assign(f.n, {});
            f.bounces.clear();
        }

        // -- the body's own shape
        for (Frame& f : frames) {
            if (!f.awake) continue;
            std::vector<Vec2>& p = f.p();
            const std::vector<Vec2>& q = f.rt->plastic;
            const float size = std::sqrt(f.mat.inflation);
            auto share = [&](float hertz) {
                const float w = kTwoPi * hertz * h;
                return w * w;
            };
            // Sides. Alternate the direction, so that solving them in order does not turn the body.
            const float ke = share(2.0f + 78.0f * f.mat.stiffness * f.mat.stiffness);
            const float edge = 2.0f * ke / (2.0f * ke + 1.0f);
            for (std::size_t k = 0; k < f.n; ++k) {
                const std::size_t i = (sub & 1) != 0 ? f.n - 1 - k : k;
                const std::size_t j = (i + 1) % f.n;
                const Vec2 d = p[j] - p[i];
                const float l = len2(d);
                if (l < 1.0e-6f) continue;
                const Vec2 c = d * (0.5f * edge * (l - len2(q[j] - q[i]) * size) / l);
                p[i] += c;
                p[j] -= c;
            }
            // Area.
            if (f.mat.pressure > 0.0f) {
                const float k = share(60.0f * f.mat.pressure * f.mat.pressure);
                const float error = soft_body2d_area(p) - f.restArea * f.mat.inflation;
                std::array<Vec2, kSoftBody2DMaxPoints> grad{};
                float sum = 0.0f;
                for (std::size_t i = 0; i < f.n; ++i) {
                    const Vec2 next = p[(i + 1) % f.n], prev = p[(i + f.n - 1) % f.n];
                    grad[i] = {0.5f * (next.y - prev.y), 0.5f * (prev.x - next.x)};
                    sum += dot2(grad[i], grad[i]);
                }
                if (sum > 1.0e-6f) {
                    const float lambda = k / (1.0f + k) * error / sum;
                    for (std::size_t i = 0; i < f.n; ++i) p[i] -= grad[i] * lambda;
                }
            }
            // Shape matching: towards the rest shape turned and moved to where the body is.
            const float ks = share(40.0f * f.mat.shapeStiffness * f.mat.shapeStiffness);
            if (ks > 0.0f) {
                const Vec2 c = mean_of(p);
                float s = 0.0f, co = 1.0f;
                if (f.sb->fixedRotation) {
                    det::sin_cos(f.rt->angle, s, co);
                } else {
                    float a = 0.0f, b = 0.0f;
                    for (std::size_t i = 0; i < f.n; ++i) {
                        a += dot2(q[i], p[i] - c);
                        b += cross2(q[i], p[i] - c);
                    }
                    const float l = std::sqrt(a * a + b * b);
                    if (l > 1.0e-6f) {
                        co = a / l;
                        s = b / l;
                    }
                }
                const float pull = ks / (1.0f + ks);
                for (std::size_t i = 0; i < f.n; ++i) p[i] += (c + rotate(q[i], s, co) * size - p[i]) * pull;
            }
            f.box.set(p);
        }

        // -- soft against soft
        touching.clear();
        for (std::size_t a = 0; a < frames.size(); ++a) {
            for (std::size_t b = a + 1; b < frames.size(); ++b) {
                Frame& first = frames[a];
                Frame& second = frames[b];
                if ((!first.awake && !second.awake) || !collide_pair(first, second)) continue;
                Box2 there = first.box;  // in the second's coordinates
                there.lo += first.origin - second.origin;
                there.hi += first.origin - second.origin;
                if (!there.overlaps(second.box, skin)) continue;
                const float mu = std::sqrt(first.mat.friction * second.mat.friction);
                auto points_against = [&](Frame& one, Frame& two) {
                    std::vector<Vec2>& p = one.p();
                    std::vector<Vec2>& poly = two.p();
                    const Vec2 across = one.origin - two.origin;
                    for (std::size_t i = 0; i < one.n; ++i) {
                        const Vec2 q = p[i] + across;
                        if (!two.box.contains(q, skin + touch)) continue;
                        const bool in = inside_outline(poly, q);
                        const EdgeHit hit = nearest_edge(poly, q);
                        if (!in && hit.dist >= skin + touch) continue;
                        const float depth = in ? hit.dist + skin : skin - hit.dist;
                        const Vec2 n = normalised(in ? hit.point - q : q - hit.point, edge_normal(poly, hit.edge));
                        const std::size_t j = hit.edge, k = (hit.edge + 1) % two.n;
                        const float closing = std::max(0.0f, -dot2(one.rt->velocities[i] - two.rt->velocities[j], n));
                        one.add_contact(two.rec->e, n, hit.point + two.origin, closing);
                        two.add_contact(one.rec->e, -n, hit.point + two.origin, closing);
                        if (touching.empty() || touching.back().one != &one || touching.back().two != &two ||
                            dot2(touching.back().n, n) < 0.9f)
                            touching.push_back({&one, &two, n});
                        if (depth <= 0.0f) continue;
                        // Weights; a point held against the world, or a sleeping body, does not give.
                        auto held = [](const Frame& f, std::size_t at, Vec2 push) {
                            return !f.awake || dot2(push, f.staticBefore[at]) < -0.5f;
                        };
                        const float free1 = held(one, i, n) ? 0.0f : 1.0f;
                        const float freej = held(two, j, -n) ? 0.0f : 1.0f;
                        const float freek = held(two, k, -n) ? 0.0f : 1.0f;
                        // The true masses, so that no momentum is made up. A light body with the world behind it gives
                        // way as if it were heavier: a heavy one on top would go through it, and the world takes what
                        // that adds.
                        const float m1 =
                            grounded(one, n) ? std::max(one.pointMass, two.pointMass / kMaxMassRatio) : one.pointMass;
                        const float m2 =
                            grounded(two, -n) ? std::max(two.pointMass, one.pointMass / kMaxMassRatio) : two.pointMass;
                        const float u = 1.0f - hit.t, t = hit.t;
                        const float w1 = free1 / m1, wj = freej / m2, wk = freek / m2;
                        const float total = w1 + wj * u * u + wk * t * t;
                        if (!(total > 0.0f)) continue;
                        const float lambda = depth / total;
                        p[i] += n * (lambda * w1);
                        poly[j] -= n * (lambda * wj * u);
                        poly[k] -= n * (lambda * wk * t);
                        // Friction: along the surface the world gives no hold, so always by the true masses.
                        const float f1 = free1 / one.pointMass, fj = freej / two.pointMass, fk = freek / two.pointMass;
                        const Vec2 rel = (p[i] - one.x0[i]) - ((poly[j] - two.x0[j]) * u + (poly[k] - two.x0[k]) * t);
                        Vec2 slide = rel - n * dot2(rel, n);
                        const float l = len2(slide), limit = mu * depth;
                        if (l > limit) slide *= limit / l;
                        const float each = 1.0f / (f1 + fj * u * u + fk * t * t);
                        p[i] -= slide * (f1 * each);
                        poly[j] += slide * (fj * u * each);
                        poly[k] += slide * (fk * t * each);
                    }
                };
                points_against(first, second);
                points_against(second, first);
            }
        }

        // -- soft against the Box2D shapes
        rigid.clear();
        for (Frame& f : frames) {
            if (!f.awake) continue;
            std::vector<Vec2>& p = f.p();
            for (const int type : {2, 1, 0}) {  // static last: a wall has the last word
                for (const Obstacle& o : f.obstacles) {
                    if (o.type != type || o.trigger || !o.collides) continue;
                    // Where the shape is in the body's coordinates, at this substep.
                    const Vec2 base = (o.type == 0 ? Vec2{} : o.velocity * -later) - f.origin;
                    auto offset = [&] { return o.type == 2 ? base + shift_of(o.body) : base; };
                    f.box.set(p);
                    Box2 reach = o.box;
                    reach.lo += offset();
                    reach.hi += offset();
                    Box2 swept = f.box;
                    for (const Vec2& q : f.x0) swept.add(q);
                    for (const Vec2& q : f.from) swept.add(q);
                    if (!reach.overlaps(swept, skin + touch + len2(o.velocity) * h)) continue;
                    const float mu = std::sqrt(std::max(f.mat.friction, 0.0f) * std::max(o.friction, 0.0f));
                    const float e = std::clamp(std::max(f.mat.bounciness, o.bounciness), 0.0f, 1.0f);
                    const std::uint64_t bodyKey = b2StoreBodyId(o.body);
                    auto record = [&](Vec2 normal, Vec2 at, float closing) {
                        f.add_contact(o.entity, normal, at, closing);
                        if (o.type == 2) {
                            auto& list = f.rec->touchedBodies;
                            if (list.empty() || b2StoreBodyId(list.back()) != bodyKey) list.push_back(o.body);
                        }
                    };
                    // The points against the shape.
                    for (std::size_t i = 0; i < f.n; ++i) {
                        const Vec2 off = offset();
                        const Vec2 start = (o.type == 2 ? f.x0[i] : f.from[i]) + o.velocity * h;
                        Box2 path;
                        path.lo = path.hi = p[i];
                        path.add(start);
                        if (!reach.overlaps(path, skin + touch)) continue;
                        Vec2 n{}, entry{};
                        float depth = 0.0f;
                        if (!(sweep_into(o, start, p[i], off, skin, entry, n) &&
                              (depth = dot2(n, entry - p[i])) > 0.0f)) {
                            const float d = distance_to(o, p[i], off, skin, n);
                            if (d >= touch) continue;
                            depth = -d;
                        }
                        const Vec2 surface = o.type == 0 ? Vec2{} : body_velocity_at(o.body, p[i] + f.origin, ppm);
                        const float approach = dot2((f.predicted[i] - f.x0[i]) / h - surface, n);
                        record(n, p[i] + f.origin - n * skin, std::max(0.0f, -approach));
                        if (gives(o, approach)) {
                            meet(f, i, i, 0.0f, o, n, p[i] - n * skin - off, depth, approach, mu, e);
                            continue;
                        }
                        if (depth <= 0.0f) continue;
                        p[i] += n * depth;
                        const Vec2 rel = (p[i] - f.x0[i]) - surface * h;
                        Vec2 slide = rel - n * dot2(rel, n);
                        const float l = len2(slide), limit = mu * depth;
                        if (l > limit) slide *= limit / l;
                        p[i] -= slide;
                        f.bounces.push_back({i, n, surface, approach, e});
                        if (o.type != 2) f.staticNormal[i] = n;
                    }
                    // The shape's corners against the sides, so nothing slips between two points.
                    f.box.set(p);
                    for (const Feature& feature : o.features) {
                        const Vec2 c = feature.p + offset();
                        const float rad = feature.radius + skin;
                        if (!f.box.contains(c, rad + touch)) continue;
                        const bool in = inside_outline(p, c);
                        const EdgeHit hit = nearest_edge(p, c);
                        if (!in && hit.dist >= rad + touch) continue;
                        float depth = in ? hit.dist + rad : rad - hit.dist;
                        const Vec2 n = normalised(in ? c - hit.point : hit.point - c, -edge_normal(p, hit.edge));
                        const std::size_t a = hit.edge, b = (hit.edge + 1) % f.n;
                        const float t = hit.t, u = 1.0f - hit.t;
                        const Vec2 surface = o.type == 0 ? Vec2{} : body_velocity_at(o.body, c + f.origin, ppm);
                        const float approach =
                            dot2(((f.predicted[a] - f.x0[a]) * u + (f.predicted[b] - f.x0[b]) * t) / h - surface, n);
                        record(n, c + f.origin, std::max(0.0f, -approach));
                        depth = std::min(depth, std::max(2.0f * scale, 0.25f * f.radius));
                        if (gives(o, approach)) {
                            meet(f, a, b, t, o, n, feature.p, depth, approach, mu, e);
                            continue;
                        }
                        if (depth <= 0.0f) continue;
                        const float total = u * u + t * t;
                        const float lambda = depth / total;
                        p[a] += n * (lambda * u);
                        p[b] += n * (lambda * t);
                        if (o.type != 2) {
                            f.bounces.push_back({a, n, surface, std::min(approach, 0.0f), 0.0f});
                            f.bounces.push_back({b, n, surface, std::min(approach, 0.0f), 0.0f});
                        }
                    }
                }
            }
        }

        // -- new velocities
        for (Frame& f : frames) {
            if (!f.awake) continue;
            std::vector<Vec2>& p = f.p();
            std::vector<Vec2>& v = f.rt->velocities;
            for (std::size_t i = 0; i < f.n; ++i) v[i] = (p[i] - f.x0[i]) / h;
            for (const Bounce& b : f.bounces) {
                const float vn = dot2(v[b.i] - b.surface, b.n);
                const float target = b.approach < -40.0f * scale ? -b.e * b.approach : 0.0f;
                if (vn < target || vn > std::max(target, 100.0f * scale)) v[b.i] += b.n * (target - vn);
            }
        }
        // Dynamic bodies: push only, never pull; friction no larger than the push allows.
        for (int pass = 0; pass < kContactPasses; ++pass) {
            for (RigidContact& c : rigid) {
                std::vector<Vec2>& v = c.f->rt->velocities;
                const float points = c.wa * c.u * c.u + c.wc * c.t * c.t;
                auto relative = [&] { return v[c.a] * c.u + v[c.b] * c.t - body_velocity_at(c.body, c.at, ppm); };
                auto give = [&](Vec2 impulse) {
                    if (impulse.x == 0.0f && impulse.y == 0.0f) return;
                    v[c.a] += impulse * (c.wa * c.u);
                    v[c.b] += impulse * (c.wc * c.t);
                    push_body(c.body, -impulse, c.at, ppm);
                };
                float k = points + body_weight(c.body, c.at, c.n, ppm);
                if (!(k > 0.0f)) continue;
                const float jn = std::max(c.jn + (c.target - dot2(relative(), c.n)) / k, 0.0f);
                give(c.n * (jn - c.jn));
                c.jn = jn;
                const Vec2 along{-c.n.y, c.n.x};
                k = points + body_weight(c.body, c.at, along, ppm);
                if (!(k > 0.0f)) continue;
                const float jt = std::clamp(c.jt - dot2(relative(), along) / k, -c.mu * c.jn, c.mu * c.jn);
                give(along * (jt - c.jt));
                c.jt = jt;
            }
        }
        // Once for the whole substep, so that pushes from two sides have cancelled out first.
        for (const RigidContact& c : rigid)
            if (const auto held = holds.find(b2StoreBodyId(c.body)); held != holds.end())
                stay_held(c.body, held->second);
        // What has the world behind it now, for the soft pairs of the next substep.
        for (Frame& f : frames) {
            if (!f.awake) continue;
            f.rec->ground.clear();
            for (const Vec2 n : f.staticNormal)
                if (dot2(n, n) > 0.25f) add_support(f.rec->ground, -n);
        }
        bool spread = true;
        for (std::size_t round = 0; spread && round < frames.size(); ++round) {
            spread = false;
            for (const Touching& c : touching) {
                if (c.one->awake && grounded(*c.two, -c.n)) spread = add_support(c.one->rec->ground, -c.n) || spread;
                if (c.two->awake && grounded(*c.one, c.n)) spread = add_support(c.two->rec->ground, c.n) || spread;
            }
        }
        for (Frame& f : frames) {
            if (!f.awake) continue;
            std::vector<Vec2>& p = f.p();
            std::vector<Vec2>& v = f.rt->velocities;
            // Damping of the wobble: towards the rigid motion that has the same momentum and spin.
            if (f.mat.damping > 0.0f) {
                const Vec2 c = mean_of(p), vm = mean_of(v);
                float spin = 0.0f, inertia = 0.0f;
                for (std::size_t i = 0; i < f.n; ++i) {
                    spin += cross2(p[i] - c, v[i] - vm);
                    inertia += dot2(p[i] - c, p[i] - c);
                }
                const float omega = inertia > 1.0e-6f && !f.sb->fixedRotation ? spin / inertia : 0.0f;
                const float k = f.mat.damping * h / (1.0f + f.mat.damping * h);
                for (std::size_t i = 0; i < f.n; ++i) {
                    const Vec2 r = p[i] - c;
                    v[i] += (vm + Vec2{-r.y, r.x} * omega - v[i]) * k;
                }
            }
            for (std::size_t i = 0; i < f.n; ++i) {
                const float l = len2(v[i]);
                if (l > kMaxSpeed) v[i] *= kMaxSpeed / l;
            }
        }
    }

    for (const auto& [id, s] : shifts) {
        // A correction, not a way to travel: what is left is for the next steps, and the speed comes from the impulses.
        const float wanted = len2(s.by), most = kMaxShift * scale;
        const float keep = wanted > most ? most / wanted : 1.0f;
        const b2Vec2 by{s.by.x * keep / ppm, s.by.y * keep / ppm};
        const float part = clear_fraction(physicsWorld, s.body, by);
        if (!(part > 0.0f)) continue;
        const b2Vec2 at = b2Body_GetPosition(s.body);
        b2Body_SetTransform(s.body, {at.x + by.x * part, at.y + by.y * part}, b2Body_GetRotation(s.body));
        b2Body_SetAwake(s.body, true);
    }

    // ---- the result of the step
    for (Frame& f : frames) {
        f.rec->force = {};
        if (!f.awake) continue;
        SoftBody2DRuntime& rt = *f.rt;
        std::vector<Vec2>& p = f.p();
        const float size = std::sqrt(f.mat.inflation);
        auto rebuild = [&](Vec2 center, Vec2 velocity) {
            float s = 0.0f, c = 1.0f;
            det::sin_cos(rt.angle, s, c);
            for (std::size_t i = 0; i < f.n; ++i) p[i] = center + rotate(rt.plastic[i], s, c) * size;
            rt.velocities.assign(f.n, velocity);
            // A body squashed flat against the ground must not come back on the other side of it.
            for (const Obstacle& o : f.obstacles) {
                if (o.type == 2 || o.trigger || !o.collides) continue;
                for (Vec2& q : p) {
                    Vec2 entry{}, n{};
                    if (sweep_into(o, center, q, -f.origin, 0.0f, entry, n)) q = entry + n * skin;
                }
            }
        };
        bool sound = true;
        for (std::size_t i = 0; i < f.n; ++i) sound = sound && finite2(p[i]) && finite2(rt.velocities[i]);
        if (!sound) rebuild(rt.previousCenter - f.origin, {});
        rt.center = mean_of(p);  // still around the origin, like p, until the end of this loop
        {
            float a = 0.0f, b = 0.0f;
            for (std::size_t i = 0; i < f.n; ++i) {
                a += dot2(rt.plastic[i], p[i] - rt.center);
                b += cross2(rt.plastic[i], p[i] - rt.center);
            }
            if (!f.sb->fixedRotation && a * a + b * b > 1.0e-6f) rt.angle += wrap_angle(det::atan2(b, a) - rt.angle);
        }
        // Inside out, flattened to nothing, or crossing itself for good: back to the shape, where it is.
        rt.tangledSteps = soft_body2d_self_intersects(p) ? rt.tangledSteps + 1 : 0;
        if (soft_body2d_area(p) <= 0.05f * f.restArea || rt.tangledSteps >= kTangledSteps) {
            rebuild(rt.center, mean_of(rt.velocities));
            rt.tangledSteps = 0;
        }

        // Plasticity: what is bent further than the yield stays, up to the dent limit, and the area is kept.
        if (f.mat.plasticity > 0.0f) {
            const float yield = (0.04f + 0.1f * (1.0f - f.mat.plasticity)) * f.radius;
            const float limit = std::clamp(f.sb->dentLimit, 0.0f, 1.0f) * f.radius;
            float s = 0.0f, c = 1.0f;
            det::sin_cos(-rt.angle, s, c);
            bool bent = false;
            for (std::size_t i = 0; i < f.n; ++i) {
                const Vec2 local = rotate(p[i] - rt.center, s, c) / size;
                const Vec2 dev = local - rt.plastic[i];
                const float l = len2(dev);
                if (l <= yield) continue;
                Vec2 next = rt.plastic[i] + dev * ((1.0f - yield / l) * std::min(1.0f, f.mat.plasticity * 10.0f * dt));
                const Vec2 dent = next - rt.rest[i];
                const float d = len2(dent);
                if (d > limit) next = rt.rest[i] + dent * (limit / d);
                rt.plastic[i] = next;
                bent = true;
            }
            if (bent) {
                const Vec2 mean = mean_of(rt.plastic);
                for (Vec2& q : rt.plastic) q -= mean;
                const float area = soft_body2d_area(rt.plastic);
                if (area > 1.0f) {
                    const float grow = std::sqrt(f.restArea / area);
                    for (Vec2& q : rt.plastic) q *= grow;
                }
                settle_dents(rt.plastic, rt.rest, limit);  // last: what is saved is what loads
            }
        } else {
            rt.plastic = rt.rest;
        }
        {
            bool dented = false;
            for (std::size_t i = 0; i < f.n; ++i) dented = dented || len2(rt.plastic[i] - rt.rest[i]) > 0.05f * scale;
            std::vector<float> dents;
            if (dented) {
                dents.resize(2 * f.n);
                const bool mirrored = rt.scale.x < 0.0f;
                for (std::size_t i = 0; i < f.n; ++i) {
                    const std::size_t k = dent_slot(i, f.n, mirrored);
                    const Vec2 d = rt.plastic[i] - rt.rest[i];
                    dents[2 * k] = mirrored ? -d.x : d.x;
                    dents[2 * k + 1] = d.y;
                }
            }
            bool changed = dents.size() != rt.dents.size();
            for (std::size_t i = 0; !changed && i < dents.size(); ++i)
                changed = std::fabs(dents[i] - rt.dents[i]) > 0.01f;
            if (changed) {
                rt.dents = dents;
                f.sb->dents.assign(dents.data(), dents.size());
            }
        }

        // Back to world coordinates.
        for (Vec2& q : p) q += f.origin;
        rt.center += f.origin;
        if (!sound) rt.previous = p;
        f.box.set(p);

        // A dynamic body that is not at rest, on or under this one, keeps it awake.
        for (const b2BodyId b : f.rec->touchedBodies)
            f.touchesDynamic = f.touchesDynamic || (b2Body_IsAwake(b) && !can_rest(physicsWorld, b, still / ppm));
        const bool quiet = max_speed(rt.velocities) < still && !f.touchesDynamic;
        rt.stillTime = quiet ? rt.stillTime + dt : 0.0f;
    }

    // ---- sleeping: a soft body and what rests on it go to sleep together, so every soft body that touches such a
    // dynamic body has to be ready
    std::vector<bool> ready(frames.size(), false);
    for (std::size_t i = 0; i < frames.size(); ++i) {
        const Frame& f = frames[i];
        ready[i] = f.awake && f.sb->allowSleep && f.rt->stillTime >= kSleepTime;
    }
    std::map<std::uint64_t, std::vector<std::size_t>> resting;  // dynamic body -> the soft bodies on it
    for (std::size_t i = 0; i < frames.size(); ++i)
        if (frames[i].awake)
            for (const b2BodyId b : frames[i].rec->touchedBodies)
                if (b2Body_IsAwake(b)) resting[b2StoreBodyId(b)].push_back(i);
    for (bool changed = true; changed;) {
        changed = false;
        for (const auto& [body, on] : resting) {
            if (std::all_of(on.begin(), on.end(), [&](std::size_t i) { return ready[i]; })) continue;
            for (const std::size_t i : on) {
                changed = changed || ready[i];
                ready[i] = false;
            }
        }
    }
    for (std::size_t i = 0; i < frames.size(); ++i) {
        if (!ready[i]) continue;
        Frame& f = frames[i];
        f.rt->asleep = true;
        f.rt->velocities.assign(f.n, {});
        f.rt->previous = f.p();
        f.rec->sleepSignature = signature(f);
        // What goes to sleep with it counts from the next step on.
        f.rec->resting.clear();
        for (const b2BodyId b : f.rec->touchedBodies)
            if (resting.count(b2StoreBodyId(b)) != 0) f.rec->resting.push_back(b);
        f.rec->signatureDirty = !f.rec->resting.empty();
    }
    for (std::size_t i = 0; i < frames.size(); ++i)
        if (ready[i])
            for (const b2BodyId b : frames[i].rec->resting) b2Body_SetAwake(b, false);

    // ---- velocity and Transform
    for (Frame& f : frames) {
        if (!f.awake) continue;
        SoftBody2DRuntime& rt = *f.rt;
        rt.lastVelocity = mean_of(rt.velocities);
        f.sb->velocity = rt.lastVelocity;
        const Entity entity = f.rec->e;
        const WorldPose now = soft_pose(world, entity);
        if (Transform* t = world.get<Transform>(entity); t && !f.sb->fixedRotation) {
            const float diff =
                degrees(rt.angle) - now.rotZ - 360.0f * std::floor((degrees(rt.angle) - now.rotZ + 180.0f) / 360.0f);
            t->rotation.z += diff;
            // Under a mirrored parent the same angle turns the other way in the world.
            if (wrap_degrees_near(soft_pose(world, entity).rotZ - now.rotZ) * diff < 0.0f)
                world.get<Transform>(entity)->rotation.z -= 2.0f * diff;
        }
        world.set_world_position(entity, {rt.center.x, rt.center.y, now.position.z});
        const WorldPose after = soft_pose(world, entity);
        rt.lastPos = after.position;
        rt.lastRotZ = after.rotZ;
    }

    // ---- sensors and events
    std::map<std::pair<std::uint64_t, std::uint64_t>, Seen> seen;
    for (Frame& f : frames) {
        // Sensors are looked at asleep or not: one that moves into a sleeping body enters it, and may leave again.
        for (const Obstacle& o : f.obstacles)
            if (o.trigger && outline_overlaps(f.p(), o))
                seen.emplace(std::make_pair(f.key, o.entity.bits()),
                             Seen{true, {f.rt->center.x, f.rt->center.y}, {}, 0.0f});
        if (!f.awake) continue;
        for (const Contact& c : f.rec->contacts) {
            const std::uint64_t other = c.other.bits();
            const bool soft = recs_.count(other) != 0;
            const bool flip = soft && other < f.key;
            const auto key = flip ? std::make_pair(other, f.key) : std::make_pair(f.key, other);
            auto [it, added] = seen.emplace(key, Seen{false, c.point, flip ? c.normal : -c.normal, c.speed});
            if (!added) it->second.speed = std::max(it->second.speed, c.speed);
        }
    }
    auto event = [&](CollisionEvent::Phase phase, const std::pair<std::uint64_t, std::uint64_t>& key, bool trigger,
                     const Seen* s) {
        CollisionEvent ev;
        ev.phase = phase;
        ev.trigger = trigger;
        ev.a = Entity::from_bits(trigger ? key.second : key.first);  // a sensor comes first, as with rigid bodies
        ev.b = Entity::from_bits(trigger ? key.first : key.second);
        if (s && !trigger) {
            ev.point = {s->point.x, s->point.y, 0.0f};
            ev.normal = {s->normal.x, s->normal.y, 0.0f};
            ev.impulse = s->speed;
        }
        world.events().collisions.push_back(ev);
    };
    for (const auto& [key, s] : seen) {
        auto [it, added] = touches_.emplace(key, Touch{s.trigger, 0});
        it->second.missing = 0;
        if (added) event(CollisionEvent::Phase::Begin, key, s.trigger, &s);
    }
    auto sleeping = [&](std::uint64_t key) {
        auto it = recs_.find(key);
        if (it == recs_.end()) return false;
        const SoftBody2D* sb = world.get<SoftBody2D>(it->second.e);
        return sb && sb->rt.asleep;
    };
    for (auto it = touches_.begin(); it != touches_.end();) {
        if (seen.count(it->first) != 0 || (!it->second.trigger && sleeping(it->first.first) &&
                                           (recs_.count(it->first.second) == 0 || sleeping(it->first.second)))) {
            ++it;
            continue;
        }
        if (++it->second.missing < (it->second.trigger ? 1 : kEndAfter)) {
            ++it;
            continue;
        }
        event(CollisionEvent::Phase::End, it->first, it->second.trigger, nullptr);
        it = touches_.erase(it);
    }
}

void Soft2D::origin_shifted() {
    for (auto& [key, rec] : recs_) {
        rec.signatureDirty = true;
        rec.oneWayHeld.clear();
    }
}

void Soft2D::apply_impulse(World& world, Entity e, Vec3 impulse, float ppm) {
    SoftBody2D* sb = world.get<SoftBody2D>(e);
    if (!sb || !sb->rt.built() || !finite2(xy(impulse))) return;
    const Vec2 delta = bounded(xy(impulse) / mass_of(*sb, soft_body2d_area(sb->rt.rest), ppm), 2.0f * kMaxSpeed);
    set_velocity(world, e, {sb->rt.lastVelocity.x + delta.x, sb->rt.lastVelocity.y + delta.y, 0.0f});
}

void Soft2D::apply_force(World& world, Entity e, Vec3 force, float ppm) {
    auto it = recs_.find(e.bits());
    SoftBody2D* sb = world.get<SoftBody2D>(e);
    if (it == recs_.end() || !sb || !sb->rt.built() || !finite2(xy(force))) return;
    const float limit = kMaxAccel * mass_of(*sb, soft_body2d_area(sb->rt.rest), ppm);
    const Vec2 sum = it->second.force + xy(force);
    it->second.force = bounded(sum, limit);
    if (len2(sum) > limit) warn_clamped(world, e);
    sb->rt.asleep = false;
    sb->rt.stillTime = 0.0f;
}

void Soft2D::set_velocity(World& world, Entity e, Vec3 velocity) {
    SoftBody2D* sb = world.get<SoftBody2D>(e);
    if (!sb || !sb->rt.built() || !finite2(xy(velocity))) return;
    const Vec2 to = bounded(xy(velocity), kMaxSpeed);
    if (len2(xy(velocity)) > kMaxSpeed) warn_clamped(world, e);
    const Vec2 delta = to - sb->rt.lastVelocity;
    for (Vec2& v : sb->rt.velocities) v += delta;
    sb->velocity = sb->rt.lastVelocity = to;
    sb->rt.asleep = false;
    sb->rt.stillTime = 0.0f;
}

bool Soft2D::is_touching(Entity e, Vec2 dir) const {
    auto it = recs_.find(e.bits());
    if (it == recs_.end()) return false;
    for (const Contact& c : it->second.contacts)
        if (-dot2(c.normal, dir) > 0.7f) return true;
    return false;
}

bool Soft2D::touched_from(Entity other, Vec2 dir) const {
    for (const auto& [key, rec] : recs_)
        for (const Contact& c : rec.contacts)
            if (c.other == other && dot2(c.normal, dir) > 0.7f) return true;
    return false;
}

const SoftBody2D* Soft2D::queryable(const World& world, const Rec& rec, std::int32_t mask, Entity ignore) const {
    if (!live(world, rec.e) || entity_or_ancestor_is(world, rec.e, ignore)) return nullptr;
    const SoftBody2D* sb = world.get<SoftBody2D>(rec.e);
    if (!sb || !sb->enabled || !sb->rt.built() || (category_bits(sb->layer) & mask_bits(mask)) == 0) return nullptr;
    return sb;
}

void Soft2D::raycast_all(const World& world, Vec2 from, Vec2 to, const RaycastOptions& opt,
                         std::vector<RaycastHit>& out) const {
    const Vec2 d = to - from;
    const float len = len2(d);
    if (!(len >= 1.0e-6f)) return;
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end()) continue;
        const SoftBody2D* sb = queryable(world, it->second, opt.mask, opt.ignore);
        if (!sb || left_out(opt, it->second.e) || inside_outline(sb->rt.points, from))
            continue;  // from inside: skipped
        const std::vector<Vec2>& p = sb->rt.points;
        float best = kNoHit;
        std::size_t edge = 0;
        for (std::size_t i = 0; i < p.size(); ++i) {
            const float t = segment_cross(from, d, p[i], p[(i + 1) % p.size()]);
            if (t < best) {
                best = t;
                edge = i;
            }
        }
        if (best > 1.0f) continue;
        Vec2 n = edge_normal(p, edge);
        if (dot2(n, d) > 0.0f) n = -n;
        const Vec2 at = from + d * best;
        RaycastHit h;
        h.entity = it->second.e;
        h.point = {at.x, at.y, 0.0f};
        h.normal = {n.x, n.y, 0.0f};
        h.distance = best * len;
        out.push_back(h);
    }
}

std::optional<RaycastHit> Soft2D::raycast(const World& world, Vec2 from, Vec2 to, const RaycastOptions& opt) const {
    std::vector<RaycastHit> all;
    raycast_all(world, from, to, opt, all);
    std::optional<RaycastHit> best;
    for (const RaycastHit& h : all)
        if (!best || h.distance < best->distance) best = h;
    return best;
}

std::optional<RaycastHit> Soft2D::shape_cast(const World& world, const CastShape& shape, Vec2 from, Vec2 to,
                                             const RaycastOptions& opt) const {
    const Vec2 d = to - from;
    const float len = len2(d);
    std::optional<RaycastHit> best;
    if (!std::isfinite(len) || len < 1.0e-6f) return best;
    const bool circle = shape.kind == CastShape::Kind::Circle;
    const float r = std::max(shape.radius, 0.0f);
    const Vec2 half{std::max(shape.size.x, 0.0f) * 0.5f, std::max(shape.size.y, 0.0f) * 0.5f};
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end()) continue;
        const SoftBody2D* sb = queryable(world, it->second, opt.mask, opt.ignore);
        if (!sb || left_out(opt, it->second.e)) continue;
        const std::vector<Vec2>& p = sb->rt.points;
        float t = kNoHit;
        Vec2 normal{}, point{};
        if (circle) {
            const EdgeHit near = nearest_edge(p, from);
            const bool in = inside_outline(p, from);
            if (in || near.dist < r - 1.0f) continue;  // starts overlapping: skipped
            if (near.dist <= r + 0.5f) {
                const Vec2 n = normalised(from - near.point, edge_normal(p, near.edge));
                if (dot2(d, n) < 0.0f) {
                    t = 0.0f;
                    normal = n;
                    point = near.point;
                }
            } else {
                for (std::size_t i = 0; i < p.size(); ++i) {
                    Vec2 n{};
                    const float hit = ray_capsule(p[i], p[(i + 1) % p.size()], r, from, d, n);
                    if (hit < t) {
                        t = hit;
                        normal = n;
                        point = from + d * hit - n * r;
                    }
                }
            }
        } else {
            Box2 inner;
            inner.lo = from - half + Vec2{1.0f, 1.0f};
            inner.hi = from + half - Vec2{1.0f, 1.0f};
            const Vec2 corner[4] = {{-half.x, -half.y}, {half.x, -half.y}, {half.x, half.y}, {-half.x, half.y}};
            bool overlapping = false;
            for (const Vec2& q : p) overlapping = overlapping || inner.contains(q, 0.0f);
            for (const Vec2& c : corner) overlapping = overlapping || inside_outline(p, from + c * 0.95f);
            if (overlapping) continue;
            for (const Vec2& c : corner) {
                for (std::size_t i = 0; i < p.size(); ++i) {
                    const float hit = segment_cross(from + c, d, p[i], p[(i + 1) % p.size()]);
                    Vec2 n = edge_normal(p, i);
                    if (hit < t && dot2(n, d) < 0.0f) {
                        t = hit;
                        normal = n;
                        point = from + c + d * hit;
                    }
                }
            }
            for (const Vec2& q : p) {
                for (int side = 0; side < 4; ++side) {
                    const Vec2 a = from + corner[side], b = from + corner[(side + 1) % 4];
                    const Vec2 face = normalised({(b - a).y, -(b - a).x}, {0.0f, 1.0f});  // out of the box
                    if (dot2(face, d) <= 0.0f) continue;
                    const float hit = segment_cross(q, -d, a, b);
                    if (hit < t) {
                        t = hit;
                        normal = -face;
                        point = q;
                    }
                }
            }
        }
        if (t > 1.0f || (best && t * len >= best->distance)) continue;
        RaycastHit h;
        h.entity = it->second.e;
        h.point = {point.x, point.y, 0.0f};
        h.normal = {normal.x, normal.y, 0.0f};
        h.distance = t * len;
        best = h;
    }
    return best;
}

void Soft2D::overlap_circle(const World& world, Vec2 center, float radius, std::int32_t mask,
                            std::vector<std::uint64_t>& out) const {
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end()) continue;
        const SoftBody2D* sb = queryable(world, it->second, mask, {});
        if (!sb) continue;
        if (inside_outline(sb->rt.points, center) || nearest_edge(sb->rt.points, center).dist <= std::max(radius, 0.0f))
            out.push_back(key);
    }
}

void Soft2D::overlap_box(const World& world, Rect box, std::int32_t mask, std::vector<std::uint64_t>& out) const {
    Obstacle o;
    o.kind = Obstacle::Polygon;
    o.count = 4;
    o.v[0] = {box.x, box.y};
    o.v[1] = {box.x + box.w, box.y};
    o.v[2] = {box.x + box.w, box.y + box.h};
    o.v[3] = {box.x, box.y + box.h};
    o.n[0] = {0.0f, -1.0f};
    o.n[1] = {1.0f, 0.0f};
    o.n[2] = {0.0f, 1.0f};
    o.n[3] = {-1.0f, 0.0f};
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end()) continue;
        const SoftBody2D* sb = queryable(world, it->second, mask, {});
        if (sb && outline_overlaps(sb->rt.points, o)) out.push_back(key);
    }
}

void Soft2D::debug_state(const World& world, Json& out) const {
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end() || !world.alive(it->second.e)) continue;
        const SoftBody2D* sb = world.get<SoftBody2D>(it->second.e);
        if (!sb || !sb->rt.built()) continue;
        const SoftBody2DRuntime& rt = sb->rt;
        Json j = Json::object();
        j["entity"] = world.id_of(it->second.e);
        j["dimension"] = "2d";
        j["type"] = "soft";
        j["position"] = Json::array({rt.center.x, rt.center.y});
        j["rotation"] = degrees(rt.angle);
        j["velocity"] = Json::array({rt.lastVelocity.x, rt.lastVelocity.y});
        j["awake"] = !rt.asleep;
        j["enabled"] = true;
        j["points"] = rt.points.size();
        const float rest = soft_body2d_area(rt.rest);
        j["areaRatio"] = rest > 0.0f ? std::round(soft_body2d_area(rt.points) / rest * 1000.0f) / 1000.0f : 0.0f;
        Json touching = Json::array();
        std::set<std::uint64_t> others;
        for (const Contact& c : it->second.contacts)
            if (world.alive(c.other) && others.insert(c.other.bits()).second) touching.push_back(world.id_of(c.other));
        j["touching"] = std::move(touching);
        out.push_back(std::move(j));
    }
}

void Soft2D::debug_shapes(const World& world, std::vector<Physics::DebugShape>& out) const {
    for (const std::uint64_t key : order_) {
        auto it = recs_.find(key);
        if (it == recs_.end() || !world.alive(it->second.e)) continue;
        const SoftBody2D* sb = world.get<SoftBody2D>(it->second.e);
        if (!sb || !sb->rt.built()) continue;
        Physics::DebugShape s;
        s.kind = Physics::DebugShape::Polyline;
        s.center = {sb->rt.center.x, sb->rt.center.y, 0.0f};
        Box2 box;
        box.set(sb->rt.points);
        s.size = {box.hi.x - box.lo.x, box.hi.y - box.lo.y, 0.0f};
        s.rotation = 0.0f;
        s.trigger = false;
        for (const Vec2& p : sb->rt.points) s.points.push_back({p.x, p.y, 0.0f});
        out.push_back(std::move(s));
    }
}

}  // namespace fa::detail
