#include "fa/physics/avoidance.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"

namespace fa {

namespace {

constexpr float kFar = 1.0e30f;  // positions beyond this are treated as not there (their squares would overflow)

inline float dot2(Vec2 a, Vec2 b) { return a.x * b.x + a.y * b.y; }
inline float len2(Vec2 a) { return std::sqrt(dot2(a, a)); }
inline bool finite2(Vec2 a) {
    return std::isfinite(a.x) && std::isfinite(a.y) && std::fabs(a.x) < kFar && std::fabs(a.y) < kFar;
}

// A direction that depends only on two indices: used when two agents stand on the same point and nothing else says which way to part.
Vec2 index_direction(std::size_t i, std::size_t j) {
    const float angle = float((std::uint64_t(i) * 2654435761ull + std::uint64_t(j) * 40503ull) % 6283ull) * 0.001f;
    float s, c;
    det::sin_cos(angle, s, c);
    return {c, s};
}

AvoidanceParams sanitize(AvoidanceParams p) {
    auto fin = [](float v, float fallback) { return std::isfinite(v) ? v : fallback; };
    p.neighbourRadius = std::clamp(fin(p.neighbourRadius, 3.0f), 0.01f, 10000.0f);
    p.maxNeighbours = std::clamp(p.maxNeighbours, 1, kAvoidanceMaxNeighbours);
    p.strength = std::clamp(fin(p.strength, 0.5f), 0.0f, 1.0f);
    p.timeHorizon = std::clamp(fin(p.timeHorizon, 2.0f), 0.05f, 30.0f);
    p.maxSpeed = std::clamp(fin(p.maxSpeed, 3.0f), 0.0f, 10000.0f);
    return p;
}

inline float radius_of(std::span<const float> radius, std::size_t i) {
    const float r = radius[i];
    return std::isfinite(r) ? std::clamp(r, 0.0f, 1000.0f) : 0.0f;
}

}  // namespace

void AvoidanceSolver::build_grid(std::span<const Vec2> position, std::size_t n, float cell) {
    double lox = 0, loz = 0, hix = 0, hiz = 0;
    bool any = false;
    for (std::size_t i = 0; i < n; ++i) {
        if (!finite2(position[i])) continue;
        const double x = position[i].x, z = position[i].y;
        if (!any) {
            lox = hix = x;
            loz = hiz = z;
            any = true;
        } else {
            lox = std::min(lox, x);
            hix = std::max(hix, x);
            loz = std::min(loz, z);
            hiz = std::max(hiz, z);
        }
    }
    // At most kAvoidanceMaxCells cells, and at most a few per agent: a wider spread makes the cells wider (a 3 x 3 look still covers `cell`).
    const double limit =
        double(std::min<std::int64_t>(kAvoidanceMaxCells, std::max<std::int64_t>(64, std::int64_t(n) * 4)));
    double c = std::max(double(cell), 1.0e-3);
    double cols = 1, rows = 1;
    for (int guard = 0; guard < 200; ++guard) {
        cols = std::floor((hix - lox) / c) + 1.0;
        rows = std::floor((hiz - loz) / c) + 1.0;
        if (cols * rows <= limit) break;
        c *= 1.5;
    }
    minX_ = float(lox);
    minZ_ = float(loz);
    cell_ = float(std::min(c, 1.0e30));
    cols_ = std::int64_t(cols);
    rows_ = std::int64_t(rows);
    const std::size_t cells = std::size_t(cols_ * rows_);
    cellStart_.assign(cells + 1, 0);
    cellOf_.resize(n);
    for (std::size_t i = 0; i < n; ++i) {
        if (!finite2(position[i])) {
            cellOf_[i] = -1;
            continue;
        }
        const std::int64_t cx = std::clamp<std::int64_t>(std::int64_t((double(position[i].x) - lox) / c), 0, cols_ - 1);
        const std::int64_t cz = std::clamp<std::int64_t>(std::int64_t((double(position[i].y) - loz) / c), 0, rows_ - 1);
        cellOf_[i] = std::int32_t(cz * cols_ + cx);
        ++cellStart_[std::size_t(cellOf_[i]) + 1];
    }
    for (std::size_t c2 = 0; c2 < cells; ++c2) cellStart_[c2 + 1] += cellStart_[c2];
    cursor_.assign(cellStart_.begin(), cellStart_.end() - 1);
    cellItems_.resize(std::size_t(cellStart_[cells]));
    for (std::size_t i = 0; i < n; ++i)
        if (cellOf_[i] >= 0) cellItems_[std::size_t(cursor_[std::size_t(cellOf_[i])]++)] = std::int32_t(i);
}

int AvoidanceSolver::neighbours_of(std::span<const Vec2> position, std::size_t i, float reach, int k) {
    const float reach2 = reach * reach;
    const std::int64_t cell = cellOf_[i];
    const std::int64_t cx = cell % cols_, cz = cell / cols_;
    int count = 0;
    for (std::int64_t z = std::max<std::int64_t>(cz - 1, 0); z <= std::min(cz + 1, rows_ - 1); ++z) {
        for (std::int64_t x = std::max<std::int64_t>(cx - 1, 0); x <= std::min(cx + 1, cols_ - 1); ++x) {
            const std::size_t c = std::size_t(z * cols_ + x);
            for (std::int32_t s = cellStart_[c]; s < cellStart_[c + 1]; ++s) {
                const std::int32_t j = cellItems_[std::size_t(s)];
                if (std::size_t(j) == i) continue;
                ++candidates_;
                const Vec2 d = position[std::size_t(j)] - position[i];
                const float d2 = dot2(d, d);
                if (!(d2 <= reach2)) continue;
                // Insert by (d2, index) in a sorted array of at most k.
                if (count == k) {
                    const Near& worst = near_[count - 1];
                    if (d2 > worst.d2 || (d2 == worst.d2 && j > worst.index)) continue;
                } else {
                    ++count;
                }
                int at = count - 1;
                while (at > 0 && (near_[at - 1].d2 > d2 || (near_[at - 1].d2 == d2 && near_[at - 1].index > j))) {
                    near_[at] = near_[at - 1];
                    --at;
                }
                near_[at] = Near{d2, j};
            }
        }
    }
    return count;
}

void AvoidanceSolver::solve(std::span<const Vec2> position, std::span<const Vec2> velocity,
                            std::span<const Vec2> preferred, std::span<const float> radius,
                            const AvoidanceParams& paramsIn, std::span<Vec2> out) {
    const std::size_t n = std::min({position.size(), velocity.size(), preferred.size(), radius.size(), out.size()});
    if (n == 0) return;
    const AvoidanceParams params = sanitize(paramsIn);
    build_grid(position, n, params.neighbourRadius);
    constexpr float kMargin = 0.1f;  // metres added to the sum of two radii when looking for a meeting
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 pref = finite2(preferred[i]) ? preferred[i] : Vec2{0, 0};
        if (cellOf_[i] < 0) {
            out[i] = pref;
            continue;
        }
        ++agents_;
        const int found =
            params.strength > 0.0f ? neighbours_of(position, i, params.neighbourRadius, params.maxNeighbours) : 0;
        const float ri = radius_of(radius, i);
        const Vec2 vi = finite2(velocity[i]) ? velocity[i] : Vec2{0, 0};
        // The side an agent steps to when the meeting is dead ahead: its own left (seen from above with +y up; {fwd.y, -fwd.x} in x, z).
        Vec2 fwd = len2(pref) > 1.0e-4f ? pref : vi;
        const float fl = len2(fwd);
        fwd = fl > 1.0e-4f ? fwd / fl : Vec2{0, 0};
        const Vec2 side{fwd.y, -fwd.x};
        Vec2 push{0, 0};
        for (int n2 = 0; n2 < found; ++n2) {
            const std::size_t j = std::size_t(near_[n2].index);
            const Vec2 p = position[j] - position[i];
            const float dist = std::sqrt(near_[n2].d2);
            const float sum = ri + radius_of(radius, j);
            // Separation: already overlapping, straight apart.
            if (dist < sum && sum > 0.0f) {
                const Vec2 away = dist > 1.0e-5f ? p * (-1.0f / dist) : index_direction(i, j);
                push = push + away * (((sum - dist) / sum) * 2.0f * params.maxSpeed);
            }
            // Prediction: where the other will be, relative to this agent, at the closest approach within the horizon.
            const Vec2 vj = finite2(velocity[j]) ? velocity[j] : Vec2{0, 0};
            const Vec2 u = vj - vi;
            const float uu = dot2(u, u);
            const float t = uu > 1.0e-6f ? std::clamp(-dot2(p, u) / uu, 0.0f, params.timeHorizon) : 0.0f;
            const Vec2 q = p + u * t;
            const float qd = len2(q);
            const float safe = sum + kMargin;
            if (qd < safe) {
                const Vec2 away = qd > 1.0e-3f ? q * (-1.0f / qd) : (fl > 1.0e-4f ? side : index_direction(i, j));
                const float w = (1.0f - t / params.timeHorizon) * ((safe - qd) / safe);
                push = push + away * (w * 2.0f * params.maxSpeed);
            }
        }
        Vec2 v = pref + push * params.strength;
        const float l = len2(v);
        // The preferred speed may be above maxSpeed only when the caller asked for it; the solver never adds to it past maxSpeed.
        const float cap = std::max(params.maxSpeed, len2(pref));
        if (l > cap && l > 0.0f) v = v * (cap / l);
        out[i] = v;
    }
}

float AvoidanceSolver::separate(std::span<Vec2> position, std::span<const float> radius,
                                const AvoidanceParams& paramsIn, float relax) {
    const std::size_t n = std::min(position.size(), radius.size());
    if (n == 0) return 0.0f;
    const AvoidanceParams params = sanitize(paramsIn);
    float maxR = 0.0f;
    for (std::size_t i = 0; i < n; ++i) maxR = std::max(maxR, radius_of(radius, i));
    const float reach = std::max(params.neighbourRadius, 2.0f * maxR);
    relax = std::isfinite(relax) ? std::clamp(relax, 0.0f, 1.0f) : 0.8f;
    build_grid(position, n, reach);
    delta_.assign(n, Vec2{0, 0});
    float deepest = 0.0f;
    for (std::size_t i = 0; i < n; ++i) {
        if (cellOf_[i] < 0) continue;
        ++agents_;
        const float ri = radius_of(radius, i);
        const int found = neighbours_of(position, i, reach, params.maxNeighbours);
        for (int n2 = 0; n2 < found; ++n2) {
            const std::size_t j = std::size_t(near_[n2].index);
            const float dist = std::sqrt(near_[n2].d2);
            const float sum = ri + radius_of(radius, j);
            if (!(dist < sum)) continue;
            const Vec2 p = position[j] - position[i];
            const Vec2 away = dist > 1.0e-5f ? p * (-1.0f / dist) : index_direction(i, j);
            delta_[i] = delta_[i] + away * ((sum - dist) * 0.5f * relax);
            deepest = std::max(deepest, sum - dist);
        }
    }
    for (std::size_t i = 0; i < n; ++i) position[i] = position[i] + delta_[i];
    return deepest;
}

}  // namespace fa
