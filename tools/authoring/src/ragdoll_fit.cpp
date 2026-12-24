// The capsule or box of one ragdoll body, from the vertices its bone moves, and keeping bodies that no joint holds
// together apart (ragdoll_fit.h).
#include "ragdoll_fit.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <set>

#include "fa/core/det_math.h"

namespace fa::ragdoll_fit {

namespace {

float at_fraction(const std::vector<float>& sorted, float f) {
    const float x = f * float(sorted.size() - 1);
    const std::size_t i = std::size_t(x);
    const std::size_t j = std::min(i + 1, sorted.size() - 1);
    return lerp(sorted[i], sorted[j], x - float(i));
}

// The range of one coordinate that holds all but `cut` of the points at each end.
std::pair<float, float> range(const std::vector<Vec3>& points, float Vec3::* axis, float cut) {
    std::vector<float> v;
    v.reserve(points.size());
    for (const Vec3& p : points) v.push_back(p.*axis);
    std::sort(v.begin(), v.end());
    return {at_fraction(v, cut), at_fraction(v, 1.0f - cut)};
}

struct Segment {
    Vec3 a, b;
};

Vec3 to_world(const Placed& p, Vec3 v) { return p.origin + p.x * v.x + p.y * v.y + p.z * v.z; }

Segment spine_of(const Placed& p) {
    const float h = std::max(p.shape.height * 0.5f - p.shape.radius, 0.0f);
    return {to_world(p, p.shape.center - Vec3{0, h, 0}), to_world(p, p.shape.center + Vec3{0, h, 0})};
}

// Closest distance between two segments.
float segment_distance(const Segment& s, const Segment& t) {
    const Vec3 d1 = s.b - s.a, d2 = t.b - t.a, r = s.a - t.a;
    const float a = dot(d1, d1), e = dot(d2, d2), f = dot(d2, r);
    float u = 0.0f, v = 0.0f;
    if (a <= 1e-20f && e <= 1e-20f) return length(r);
    if (a <= 1e-20f) {
        v = clamp(f / e, 0.0f, 1.0f);
    } else {
        const float c = dot(d1, r);
        if (e <= 1e-20f) {
            u = clamp(-c / a, 0.0f, 1.0f);
        } else {
            const float b = dot(d1, d2), den = a * e - b * b;
            u = den > 1e-9f * a * e ? clamp((b * f - c * e) / den, 0.0f, 1.0f) : 0.0f;
            v = (b * u + f) / e;
            if (v < 0.0f) {
                v = 0.0f;
                u = clamp(-c / a, 0.0f, 1.0f);
            } else if (v > 1.0f) {
                v = 1.0f;
                u = clamp((b - c) / a, 0.0f, 1.0f);
            }
        }
    }
    return length((s.a + d1 * u) - (t.a + d2 * v));
}

float box_point_distance(const Placed& box, Vec3 p) {
    const Vec3 d = p - to_world(box, box.shape.center);
    const std::array<float, 3> local{dot(d, box.x), dot(d, box.y), dot(d, box.z)};
    const std::array<float, 3> half{box.shape.half.x, box.shape.half.y, box.shape.half.z};
    float sum = 0.0f;
    for (int i = 0; i < 3; ++i) {
        const float out = std::max(std::fabs(local[std::size_t(i)]) - half[std::size_t(i)], 0.0f);
        sum += out * out;
    }
    return std::sqrt(sum);
}

// The distance from a segment to a box is convex along the segment.
float box_segment_distance(const Placed& box, const Segment& s) {
    float lo = 0.0f, hi = 1.0f;
    for (int i = 0; i < 40; ++i) {
        const float a = lo + (hi - lo) / 3.0f, b = hi - (hi - lo) / 3.0f;
        if (box_point_distance(box, lerp(s.a, s.b, a)) < box_point_distance(box, lerp(s.a, s.b, b)))
            hi = b;
        else
            lo = a;
    }
    return box_point_distance(box, lerp(s.a, s.b, (lo + hi) * 0.5f));
}

bool boxes_overlap(const Placed& a, const Placed& b, float slack) {
    const std::array<Vec3, 3> aa{a.x, a.y, a.z}, ba{b.x, b.y, b.z};
    const std::array<float, 3> ah{a.shape.half.x, a.shape.half.y, a.shape.half.z};
    const std::array<float, 3> bh{b.shape.half.x, b.shape.half.y, b.shape.half.z};
    const Vec3 between = to_world(b, b.shape.center) - to_world(a, a.shape.center);
    auto apart = [&](Vec3 axis) {
        const float len = length(axis);
        if (len < 1e-4f) return false;
        axis = axis * (1.0f / len);
        float reach = 0.0f;
        for (std::size_t i = 0; i < 3; ++i)
            reach += ah[i] * std::fabs(dot(aa[i], axis)) + bh[i] * std::fabs(dot(ba[i], axis));
        return std::fabs(dot(between, axis)) > reach - slack;
    };
    for (std::size_t i = 0; i < 3; ++i)
        if (apart(aa[i]) || apart(ba[i])) return false;
    for (const Vec3& u : aa)
        for (const Vec3& v : ba)
            if (apart(cross(u, v))) return false;
    return true;
}

float along(const Vec3& v, int axis) { return axis == 0 ? v.x : axis == 1 ? v.y : v.z; }
float& along(Vec3& v, int axis) { return axis == 0 ? v.x : axis == 1 ? v.y : v.z; }

// The side of `me` that looks at `other`: 2 * axis, plus 1 for the negative end. A capsule's is one of its ends unless
// the other is clearly beside it.
int facing(const Placed& me, const Placed& other) {
    const Vec3 d = to_world(other, other.shape.center) - to_world(me, me.shape.center);
    const Vec3 local{dot(d, me.x), dot(d, me.y), dot(d, me.z)};
    int axis = 1;
    if (me.shape.box) {
        float most = -1.0f;
        for (int k = 0; k < 3; ++k) {
            const float r = std::fabs(along(local, k)) / std::max(along(me.shape.half, k), 1e-9f);
            if (r > most) most = r, axis = k;
        }
    } else if (std::fabs(local.y) < 0.5f * det::hypot(local.x, local.z)) {
        axis = 0;
    }
    return 2 * axis + (along(local, axis) < 0.0f ? 1 : 0);
}

// Takes a little off the sides that reach another body, keeping the rest where it is; when those have no more to give,
// the whole shape gets thinner, down to a third of what was fitted. False when nothing is left to take.
bool trim(Shape& s, const Shape& fitted, const std::array<bool, 6>& faces) {
    bool changed = false, stuck = false;
    for (int face = 0; face < 6; ++face) {
        if (!faces[std::size_t(face)]) continue;
        const int axis = face / 2;
        const float sign = face % 2 ? -1.0f : 1.0f;
        float cut = 0.0f;
        if (s.box) {
            float& half = along(s.half, axis);
            const float give = half - along(fitted.half, axis) * 0.5f;
            cut = std::min(along(fitted.half, axis) * 0.08f, give * 2.0f);
            if (cut > along(fitted.half, axis) * 0.001f) half -= cut * 0.5f;
        } else if (axis == 1) {
            const float least = std::max(s.radius * 2.0f, fitted.height * 0.5f);
            cut = std::min(fitted.height * 0.04f, s.height - least);
            if (cut > fitted.height * 0.001f) s.height -= cut;
        }
        if (cut > (s.box ? along(fitted.half, axis) : fitted.height) * 0.001f) {
            along(s.center, axis) -= sign * cut * 0.5f;
            changed = true;
        } else {
            stuck = true;
        }
    }
    if (!stuck) return changed;
    if (s.box) {
        if (s.half.x <= fitted.half.x * 0.34f) return changed;
        s.half = s.half * Vec3{0.95f, 0.96f, 0.95f};
    } else {
        if (s.radius <= fitted.radius * 0.34f) return changed;
        s.radius *= 0.95f;
        s.height = std::max(s.height * 0.96f, s.radius * 2.0f);
    }
    return true;
}

}  // namespace

Shape fit(const std::vector<Vec3>& points, float length, Choice choice, float smallest) {
    Shape s;
    const float len = std::max(length, smallest * 2.0f);
    if (points.size() < 4) {
        s.box = choice == Choice::Box;
        s.center = {0.0f, len * 0.5f, 0.0f};
        s.radius = std::max(len * 0.15f, smallest);
        s.height = std::max(len, s.radius * 2.0f);
        s.half = {s.radius, s.height * 0.5f, s.radius};
        return s;
    }
    const auto [x0, x1] = range(points, &Vec3::x, 0.02f);
    const auto [y0, y1] = range(points, &Vec3::y, 0.02f);
    const auto [z0, z1] = range(points, &Vec3::z, 0.02f);
    s.center = {(x0 + x1) * 0.5f, (y0 + y1) * 0.5f, (z0 + z1) * 0.5f};
    s.half = {std::max((x1 - x0) * 0.5f, smallest), std::max((y1 - y0) * 0.5f, smallest),
              std::max((z1 - z0) * 0.5f, smallest)};
    if (choice == Choice::ShapeOfBlock) {
        const float wide = std::max(s.half.x, s.half.z), thin = std::min(s.half.x, s.half.z);
        s.box = wide > thin * 1.3f || wide > s.half.y;
    } else {
        s.box = choice == Choice::Box;
    }
    if (s.box) {  // no slab: a flat one barely turns about two of its axes and the solver struggles to hold it
        const float least = 0.25f * std::max({s.half.x, s.half.y, s.half.z});
        s.half = max(s.half, Vec3{least, least, least});
    }
    std::vector<float> radial;
    radial.reserve(points.size());
    for (const Vec3& p : points) radial.push_back(det::hypot(p.x - s.center.x, p.z - s.center.z));
    std::sort(radial.begin(), radial.end());
    s.radius = std::max(at_fraction(radial, 0.9f), smallest);
    // The round ends reach half a radius past the vertices, into the neighbour at the joint.
    s.height = std::max((y1 - y0) + s.radius, s.radius * 2.0f);
    return s;
}

bool overlaps(const Placed& a, const Placed& b, float slack) {
    if (a.shape.box && b.shape.box) return boxes_overlap(a, b, slack);
    if (a.shape.box) return box_segment_distance(a, spine_of(b)) < b.shape.radius - slack;
    if (b.shape.box) return box_segment_distance(b, spine_of(a)) < a.shape.radius - slack;
    return segment_distance(spine_of(a), spine_of(b)) < a.shape.radius + b.shape.radius - slack;
}

std::vector<std::pair<int, int>> separate(std::vector<Placed>& parts,
                                          const std::vector<std::pair<int, int>>& neighbours, float slack) {
    std::set<std::pair<int, int>> held;
    for (auto [a, b] : neighbours) held.insert(std::minmax(a, b));
    const std::vector<Placed> fitted = parts;
    const int n = int(parts.size());
    std::vector<std::pair<int, int>> still;
    for (int round = 0; round < 48; ++round) {
        still.clear();
        std::vector<std::array<bool, 6>> faces(parts.size(), std::array<bool, 6>{});  // the sides that reach another
        std::vector<char> shrink(parts.size(), 0);
        for (int i = 0; i < n; ++i)
            for (int j = i + 1; j < n; ++j) {
                if (held.contains({i, j}) || !overlaps(parts[std::size_t(i)], parts[std::size_t(j)], slack)) continue;
                still.emplace_back(i, j);
                for (auto [me, other] : {std::pair{i, j}, std::pair{j, i}}) {
                    const std::size_t m = std::size_t(me);
                    faces[m][std::size_t(facing(parts[m], parts[std::size_t(other)]))] = true;
                    shrink[m] = 1;
                }
            }
        if (still.empty()) break;
        bool changed = false;
        for (std::size_t i = 0; i < parts.size(); ++i)
            if (shrink[i]) changed = trim(parts[i].shape, fitted[i].shape, faces[i]) || changed;
        if (!changed) break;
    }
    return still;
}

float volume(const Shape& s) {
    if (s.box) return 8.0f * s.half.x * s.half.y * s.half.z;
    const float r = s.radius;
    return kPi * r * r * std::max(s.height - 2.0f * r, 0.0f) + 4.0f / 3.0f * kPi * r * r * r;
}

}  // namespace fa::ragdoll_fit
