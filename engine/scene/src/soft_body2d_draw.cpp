#include "fa/scene/soft_body2d_draw.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <memory>
#include <mutex>
#include <unordered_map>

#include "fa/core/det_math.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

Vec2 rotate(Vec2 v, float s, float c) { return {v.x * c - v.y * s, v.x * s + v.y * c}; }

// The weights of many points at once, kept by what they are made of: identical bodies share one table.
struct WeightTable {
    std::vector<Vec2> outline, points;
    std::vector<float> weights;  // points.size() x outline.size()
};

constexpr std::size_t kMaxTables = 256;
constexpr std::size_t kMaxCachedWeights = std::size_t(4) << 20;  // floats in all the tables kept

struct WeightCache {
    std::mutex mutex;
    std::unordered_map<std::uint64_t, std::shared_ptr<const WeightTable>> tables;
    std::size_t floats = 0;
};

std::uint64_t hash_points(std::uint64_t h, const Vec2* p, std::size_t n) {
    for (std::size_t i = 0; i < n; ++i) {
        std::uint64_t bits = 0;
        static_assert(sizeof(Vec2) == sizeof(bits));
        std::memcpy(&bits, &p[i], sizeof(bits));
        h = (h ^ bits) * 0x100000001b3ull;
        h ^= h >> 29;
    }
    return h;
}

bool same_points(const std::vector<Vec2>& a, const Vec2* b, std::size_t n) {
    return a.size() == n && (n == 0 || std::memcmp(a.data(), b, n * sizeof(Vec2)) == 0);
}

std::shared_ptr<const WeightTable> weight_table(const std::vector<Vec2>& outline, const Vec2* points,
                                                std::size_t count) {
    static WeightCache cache;
    const std::uint64_t key =
        hash_points(hash_points(0xcbf29ce484222325ull ^ outline.size(), outline.data(), outline.size()), points, count);
    {
        std::lock_guard<std::mutex> lock(cache.mutex);
        if (auto it = cache.tables.find(key); it != cache.tables.end() &&
                                              same_points(it->second->outline, outline.data(), outline.size()) &&
                                              same_points(it->second->points, points, count))
            return it->second;
    }
    auto table = std::make_shared<WeightTable>();
    table->outline = outline;
    table->points.assign(points, points + count);
    table->weights.resize(count * outline.size());
    for (std::size_t i = 0; i < count; ++i)
        soft_body2d_weights(outline, points[i], &table->weights[i * outline.size()]);
    if (table->weights.size() <= kMaxCachedWeights) {
        std::lock_guard<std::mutex> lock(cache.mutex);
        if (cache.tables.size() >= kMaxTables || cache.floats + table->weights.size() > kMaxCachedWeights) {
            cache.tables.clear();
            cache.floats = 0;
        }
        auto& slot = cache.tables[key];
        if (slot) cache.floats -= slot->weights.size();
        cache.floats += table->weights.size();
        slot = table;
    }
    return table;
}

}  // namespace

void soft_body2d_weights(const std::vector<Vec2>& outline, Vec2 p, float* weights) {
    const std::size_t n = outline.size();
    std::fill(weights, weights + n, 0.0f);
    if (n < 3) {
        if (n > 0) weights[0] = 1.0f;
        return;
    }
    // The nearest point of the boundary, and whether p is inside it (even-odd).
    double best = 1.0e300, along = 0.0, size = 0.0;
    std::size_t edge = 0;
    bool inside = false;
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 a = outline[i], b = outline[(i + 1) % n];
        const double ex = double(b.x) - a.x, ey = double(b.y) - a.y;
        const double px = double(p.x) - a.x, py = double(p.y) - a.y;
        const double len2 = ex * ex + ey * ey;
        const double t = len2 > 0.0 ? std::clamp((px * ex + py * ey) / len2, 0.0, 1.0) : 0.0;
        const double dx = px - ex * t, dy = py - ey * t;
        if (dx * dx + dy * dy < best) {
            best = dx * dx + dy * dy;
            edge = i;
            along = t;
        }
        size = std::max(size, len2);
        if ((a.y > p.y) != (b.y > p.y) && px < ex * py / ey) inside = !inside;
    }
    auto on_edge = [&] {
        weights[edge] = float(1.0 - along);
        weights[(edge + 1) % n] += float(along);
    };
    if (!inside || best <= size * 1.0e-10) {
        on_edge();
        return;
    }
    // Mean value coordinates (Floater): w_i = (tan(a_{i-1} / 2) + tan(a_i / 2)) / r_i, a_i the angle edge i spans from p.
    auto half_tan = [&](std::size_t i, double& ri) {
        const Vec2 a = outline[i], b = outline[(i + 1) % n];
        const double ax = double(a.x) - p.x, ay = double(a.y) - p.y;
        const double bx = double(b.x) - p.x, by = double(b.y) - p.y;
        ri = std::sqrt(ax * ax + ay * ay);
        const double rj = std::sqrt(bx * bx + by * by);
        const double cross = ax * by - ay * bx;
        // p is off the boundary, so the angle is never a straight one and a zero cross means a zero angle.
        return std::fabs(cross) > 1.0e-12 * ri * rj ? (ri * rj - (ax * bx + ay * by)) / cross : 0.0;
    };
    double r = 0.0, sum = 0.0;
    double before = half_tan(n - 1, r);
    for (std::size_t i = 0; i < n; ++i) {
        const double here = half_tan(i, r);
        const double w = (before + here) / r;
        weights[i] = float(w);
        sum += w;
        before = here;
    }
    if (!(std::fabs(sum) > 1.0e-9)) {  // a crossed outline
        std::fill(weights, weights + n, 0.0f);
        on_edge();
        return;
    }
    for (std::size_t i = 0; i < n; ++i) weights[i] = float(double(weights[i]) / sum);
}

void soft_body2d_deform(const SoftBody2DPose& pose, Vec2* points, std::size_t count) {
    const std::size_t n = pose.rest.size();
    if (!pose.deformed || count == 0 || n < 3 || pose.now.size() != n) return;
    const std::shared_ptr<const WeightTable> table = weight_table(pose.rest, points, count);
    std::vector<Vec2> moved(n);
    for (std::size_t k = 0; k < n; ++k) moved[k] = pose.now[k] - pose.rest[k];
    for (std::size_t i = 0; i < count; ++i) {
        const float* w = &table->weights[i * n];
        Vec2 d{0.0f, 0.0f};
        for (std::size_t k = 0; k < n; ++k) d += moved[k] * w[k];
        points[i] += d;
    }
}

bool soft_body2d_pose(const World& w, Entity e, const SoftBody2D& body, float blend, SoftBody2DPose& out) {
    out.rest = soft_body2d_outline(body);
    out.now = out.rest;
    out.deformed = false;
    const std::size_t n = out.rest.size();
    if (n < 3) return false;

    // The entity's pose as the solver reads it: a mirrored one has a negative x scale.
    const Mat4 m = w.world_matrix(e);
    const bool mirrored = m.at(0, 0) * m.at(1, 1) - m.at(1, 0) * m.at(0, 1) < 0.0f;
    auto column = [&](int c) {
        return std::sqrt(m.at(c, 0) * m.at(c, 0) + m.at(c, 1) * m.at(c, 1) + m.at(c, 2) * m.at(c, 2));
    };
    const float sx = column(0), sy = column(1);

    const SoftBody2DRuntime& rt = body.rt;
    bool live = body.enabled && rt.owner == e.bits() && rt.points.size() == n && rt.rest.size() == n &&
                rt.previous.size() == n && mirrored == (rt.scale.x < 0.0f);
    // A runtime the next step will build anew (the shape or the scale changed) says nothing about the body to come.
    live = live && std::fabs(sx - std::fabs(rt.scale.x)) <= 1.0e-3f * sx &&
           std::fabs(sy - std::fabs(rt.scale.y)) <= 1.0e-3f * sy;
    for (std::size_t i = 0; live && i < n; ++i) {
        const Vec2 q = out.rest[mirrored ? n - 1 - i : i];
        const Vec2 d = rt.rest[i] - Vec2{q.x * rt.scale.x, q.y * rt.scale.y};
        live = std::fabs(d.x) + std::fabs(d.y) <= 0.01f + 1.0e-3f * (std::fabs(rt.rest[i].x) + std::fabs(rt.rest[i].y));
    }

    bool invertible = false;
    const Affine2 inverse = Affine2::from_mat4(m).inverse(&invertible);
    if (!live || !invertible) {
        if (body.dents.size() == 2 * n && sx > 1.0e-6f && sy > 1.0e-6f) {
            for (std::size_t k = 0; k < n; ++k) {
                const Vec2 d{body.dents[2 * k] / sx, body.dents[2 * k + 1] / sy};
                if (!std::isfinite(d.x) || !std::isfinite(d.y) || (d.x == 0.0f && d.y == 0.0f)) continue;
                out.now[k] += d;
                out.deformed = true;
            }
        }
        return true;
    }

    // A Transform written since the last step: the solver moves the body there on the next one.
    const Vec2 position{m.at(3, 0), m.at(3, 1)};
    const float rotZ = degrees(mirrored ? det::atan2(-m.at(0, 1), -m.at(0, 0)) : det::atan2(m.at(0, 1), m.at(0, 0)));
    const Vec2 move = position - Vec2{rt.lastPos.x, rt.lastPos.y};
    float turn = rotZ - rt.lastRotZ;
    turn -= 360.0f * std::floor((turn + 180.0f) / 360.0f);
    const float eps = 1.0e-3f + 1.0e-6f * std::max(std::fabs(position.x), std::fabs(position.y));
    const bool teleported = std::fabs(move.x) > eps || std::fabs(move.y) > eps || std::fabs(turn) > 1.0e-3f;
    const float a = teleported ? 1.0f : std::clamp(blend, 0.0f, 1.0f);

    float ts = 0.0f, tc = 1.0f, ps = 0.0f, pc = 1.0f;
    if (teleported) det::sin_cos(radians(turn), ts, tc);
    // The step before, turned as far as the body has turned since: the entity's matrix holds the latest angle.
    const bool turns = a < 1.0f && !body.fixedRotation;
    if (turns) det::sin_cos(rt.angle - rt.previousAngle, ps, pc);
    for (std::size_t i = 0; i < n; ++i) {
        Vec2 p = rt.points[i];
        if (teleported) p = rt.center + rotate(p - rt.center, ts, tc) + move;
        Vec2 local = inverse.apply(p);
        if (a < 1.0f) {
            Vec2 q = rt.previous[i] - rt.previousCenter;
            if (turns) q = rotate(q, ps, pc);
            const Vec2 before = inverse.apply(rt.center + q);
            local = before + (local - before) * a;
        }
        out.now[mirrored ? n - 1 - i : i] = local;
    }
    out.deformed = true;
    return true;
}

}  // namespace fa
