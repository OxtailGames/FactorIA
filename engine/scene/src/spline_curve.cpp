// The maths of splines (fa/scene/spline.h has the model and the conventions): Bezier spans from the points, the arc-length table, the
// rotation-minimising frames, sampling by distance, the nearest point and the bounds. Double precision, + - * / and sqrt only (plus
// fa::det for the roll and the closing twist), so the bits are the same on every machine.
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <limits>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/scene/spline.h"

namespace fa {

namespace {

struct V {
    double x = 0.0, y = 0.0, z = 0.0;
};
V operator+(V a, V b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
V operator-(V a, V b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
V operator*(V a, double s) { return {a.x * s, a.y * s, a.z * s}; }
V operator/(V a, double s) { return {a.x / s, a.y / s, a.z / s}; }
double dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
V cross(V a, V b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
double length_of(V a) { return std::sqrt(dot(a, a)); }
// `v` normalised, or `fallback` when it is (nearly) zero.
V unit_or(V v, V fallback) {
    const double l = length_of(v);
    return l > 1e-12 ? v / l : fallback;
}
V to_v(const double (&a)[3]) { return {a[0], a[1], a[2]}; }
V to_v(Vec3 a) { return {double(a.x), double(a.y), double(a.z)}; }
Vec3 to_vec3(V a) { return {float(a.x), float(a.y), float(a.z)}; }
void put(double (&a)[3], V v) {
    a[0] = v.x;
    a[1] = v.y;
    a[2] = v.z;
}

constexpr double kDegToRadD = 3.14159265358979323846 / 180.0;
constexpr double kTinyLength = 1e-12;

// `v` turned by `angle` radians about the unit axis `axis` (right-hand rule).
V rotate_about(V v, V axis, double angle) {
    double s, c;
    det::f64::sin_cos(angle, s, c);
    return v * c + cross(axis, v) * s + axis * (dot(axis, v) * (1.0 - c));
}

V bezier(const SplineSpan& sp, double t) {
    const double u = 1.0 - t;
    const double b0 = u * u * u, b1 = 3.0 * u * u * t, b2 = 3.0 * u * t * t, b3 = t * t * t;
    return to_v(sp.p0) * b0 + to_v(sp.c1) * b1 + to_v(sp.c2) * b2 + to_v(sp.p3) * b3;
}

V bezier_derivative(const SplineSpan& sp, double t) {
    const double u = 1.0 - t;
    const V p0 = to_v(sp.p0), c1 = to_v(sp.c1), c2 = to_v(sp.c2), p3 = to_v(sp.p3);
    return ((c1 - p0) * (u * u) + (c2 - c1) * (2.0 * u * t) + (p3 - c2) * (t * t)) * 3.0;
}

V safe_div(V v, double d) { return d > kTinyLength ? v / d : V{}; }

// The centripetal Catmull-Rom tangents (in the units of the span's parameter interval) at P1 and P2 for the span P1 -> P2 with the
// neighbours P0 and P3 (alpha = 0.5: the knot step is the square root of the distance).
void centripetal_tangents(V p0, V p1, V p2, V p3, V& m1, V& m2) {
    const double t01 = std::sqrt(length_of(p1 - p0)), t12 = std::sqrt(length_of(p2 - p1)),
                 t23 = std::sqrt(length_of(p3 - p2));
    m1 = (safe_div(p1 - p0, t01) - safe_div(p2 - p0, t01 + t12) + safe_div(p2 - p1, t12)) * t12;
    m2 = (safe_div(p2 - p1, t12) - safe_div(p3 - p1, t12 + t23) + safe_div(p3 - p2, t23)) * t12;
}

// The frame of the next table entry by double reflection (Wang et al.): `r0` is the carried up vector at x0 with tangent t0.
V carry_frame(V x0, V t0, V r0, V x1, V t1) {
    const V v1 = x1 - x0;
    const double c1 = dot(v1, v1);
    V rL = r0, tL = t0;
    if (c1 > 1e-20) {
        rL = r0 - v1 * (2.0 / c1 * dot(v1, r0));
        tL = t0 - v1 * (2.0 / c1 * dot(v1, t0));
    }
    const V v2 = t1 - tL;
    const double c2 = dot(v2, v2);
    V r1 = rL;
    if (c2 > 1e-20) r1 = rL - v2 * (2.0 / c2 * dot(v2, rL));
    return unit_or(r1 - t1 * dot(r1, t1), unit_or(r0 - t1 * dot(r0, t1), V{}));
}

// `ref` made perpendicular to the unit tangent, or the first of two fixed directions that works.
V start_up(V tangent, V ref) {
    const V cands[3] = {ref, V{0.0, 0.0, -1.0}, V{1.0, 0.0, 0.0}};
    for (const V& c : cands) {
        if (std::fabs(dot(c, tangent)) > 0.9999) continue;
        const V u = unit_or(c - tangent * dot(c, tangent), V{});
        if (dot(u, u) > 0.5) return u;
    }
    return V{0.0, 1.0, 0.0};
}

constexpr std::uint32_t kBoxLeafPieces = 16;  // pieces in a leaf of the box tree

// The box tree over the pieces of the table (piece k = table[k] .. table[k + 1]): halves of the piece range, down to leaves of
// `leaf`. Children are made after their parent, so the root is 0 and no child is 0.
void build_boxes(SplineCurve& c, std::uint32_t leaf) {
    c.boxes.clear();
    if (c.table.size() < 2) return;
    struct Job {
        std::uint32_t node, first, count;
    };
    const std::uint32_t pieces = std::uint32_t(c.table.size() - 1);
    c.boxes.reserve(std::size_t(pieces / std::min(leaf / 2, pieces)) + 2);
    c.boxes.emplace_back();
    std::vector<Job> stack{{0, 0, pieces}};
    while (!stack.empty()) {
        const Job j = stack.back();
        stack.pop_back();
        SplineBox box;
        box.first = j.first;
        box.count = j.count;
        for (int a = 0; a < 3; ++a) {
            box.min[a] = std::numeric_limits<double>::infinity();
            box.max[a] = -box.min[a];
        }
        for (std::uint32_t k = j.first; k <= j.first + j.count; ++k)
            for (int a = 0; a < 3; ++a) {
                box.min[a] = std::min(box.min[a], c.table[k].pos[a]);
                box.max[a] = std::max(box.max[a], c.table[k].pos[a]);
            }
        if (j.count > leaf) {
            const std::uint32_t half = j.count / 2;
            box.left = std::uint32_t(c.boxes.size());
            c.boxes.emplace_back();
            box.right = std::uint32_t(c.boxes.size());
            c.boxes.emplace_back();
            stack.push_back({box.left, j.first, half});
            stack.push_back({box.right, j.first + half, j.count - half});
        }
        c.boxes[j.node] = box;
    }
}

}  // namespace

SplineCurve build_spline_curve(const Spline& spline, SplineDetail detail) {
    return build_spline_curve(spline_points_from_json(spline.points, spline.width), spline.closed, spline.space,
                              spline.up, detail);
}

SplineCurve build_spline_curve(const std::vector<SplinePoint>& pointsIn, bool closed, SplineSpace space, Vec3 upIn,
                               SplineDetail detail) {
    SplineCurve c;
    const std::size_t n = std::min(pointsIn.size(), std::size_t(kSplineMaxPoints));
    c.points.assign(pointsIn.begin(), pointsIn.begin() + std::ptrdiff_t(n));
    c.pointCount = n;
    c.twoD = space == SplineSpace::Space2D;
    c.closed = closed && n >= 2;
    if (n < 2) return c;

    // positions and handles; a 2D curve keeps z = 0
    std::vector<V> P(n), TIn(n), TOut(n);
    for (std::size_t i = 0; i < n; ++i) {
        P[i] = to_v(c.points[i].position);
        TIn[i] = to_v(c.points[i].tangentIn);
        TOut[i] = to_v(c.points[i].tangentOut);
        if (c.twoD) P[i].z = TIn[i].z = TOut[i].z = 0.0;
    }
    const long ln = long(n);
    auto at = [&](long i) -> V {
        if (c.closed) return P[std::size_t(((i % ln) + ln) % ln)];
        if (i < 0) return P[0] * 2.0 - P[1];
        if (i >= ln) return P[n - 1] * 2.0 - P[n - 2];
        return P[std::size_t(i)];
    };

    // the Bezier spans
    const std::size_t spanCount = c.closed ? n : n - 1;
    c.spans.resize(spanCount);
    std::vector<int> pieces(spanCount);
    for (std::size_t s = 0; s < spanCount; ++s) {
        const std::size_t a = s, b = (s + 1) % n;
        const V p1 = P[a], p2 = P[b];
        const V chord = p2 - p1;
        V m1, m2;
        centripetal_tangents(at(long(a) - 1), p1, p2, at(long(a) + 2), m1, m2);
        V h1, h2;  // the two inner control points
        switch (c.points[a].mode) {
            case SplineMode::Bezier: h1 = p1 + TOut[a]; break;
            case SplineMode::Corner: h1 = p1 + chord / 3.0; break;
            default: h1 = p1 + m1 / 3.0; break;
        }
        switch (c.points[b].mode) {
            case SplineMode::Bezier: h2 = p2 + TIn[b]; break;
            case SplineMode::Corner: h2 = p2 - chord / 3.0; break;
            default: h2 = p2 - m2 / 3.0; break;
        }
        SplineSpan& sp = c.spans[s];
        put(sp.p0, p1);
        put(sp.c1, h1);
        put(sp.c2, h2);
        put(sp.p3, p2);
        sp.roll0 = c.points[a].roll;
        sp.roll1 = c.points[b].roll;
        sp.width0 = c.points[a].width;
        sp.width1 = c.points[b].width;
        const double poly = length_of(h1 - p1) + length_of(h2 - h1) + length_of(p2 - h2);
        // the turning of the control polygon bounds the turning of the curve: one piece per 0.02 radians of it, and one per 0.25 m
        auto angle_between = [](V a, V b) {
            if (!(length_of(a) > kTinyLength) || !(length_of(b) > kTinyLength)) return 0.0;
            return det::f64::atan2(length_of(cross(a, b)), dot(a, b));
        };
        const double turn = angle_between(h1 - p1, h2 - h1) + angle_between(h2 - h1, p2 - h2);
        const double coarse = detail == SplineDetail::Full ? 1.0 : 2.0;  // Preview: pieces twice as long
        pieces[s] = int(std::clamp(std::max(std::ceil(poly / (0.25 * coarse)), std::ceil(turn / (0.02 * coarse))),
                                   8.0 / coarse, 256.0 / coarse));
    }

    // the table: positions and arc lengths
    std::size_t total = 1;
    for (int k : pieces) total += std::size_t(k);
    c.table.resize(total);
    std::size_t e = 0;
    std::vector<std::size_t> first(spanCount + 1);
    for (std::size_t s = 0; s < spanCount; ++s) {
        first[s] = e;
        for (int j = 0; j < pieces[s]; ++j, ++e) {
            SplineTableEntry& en = c.table[e];
            en.span = std::uint32_t(s);
            en.t = double(j) / double(pieces[s]);
            put(en.pos, bezier(c.spans[s], en.t));
        }
    }
    first[spanCount] = e;
    {
        SplineTableEntry& en = c.table[e];
        en.span = std::uint32_t(spanCount - 1);
        en.t = 1.0;
        put(en.pos, to_v(c.spans[spanCount - 1].p3));
    }
    double run = 0.0;
    c.table[0].dist = 0.0;
    for (std::size_t k = 1; k < total; ++k) {
        run += length_of(to_v(c.table[k].pos) - to_v(c.table[k - 1].pos));
        c.table[k].dist = run;
    }
    c.length = run;
    for (std::size_t s = 0; s < spanCount; ++s) {
        c.spans[s].dist0 = c.table[first[s]].dist;
        c.spans[s].length = c.table[first[s + 1]].dist - c.spans[s].dist0;
    }

    // the tangents: the derivative, or where it vanishes the chord next to the entry, or the entry before
    std::vector<V> tangents(total);
    std::vector<char> has(total, 0);
    for (std::size_t k = 0; k < total; ++k) {
        const SplineTableEntry& en = c.table[k];
        V d = bezier_derivative(c.spans[en.span], en.t);
        if (c.twoD) d.z = 0.0;
        if (length_of(d) > kTinyLength) {
            tangents[k] = d / length_of(d);
            has[k] = 1;
        } else {
            V ch = k + 1 < total ? to_v(c.table[k + 1].pos) - to_v(en.pos) : V{};
            if (length_of(ch) <= kTinyLength && k > 0) ch = to_v(en.pos) - to_v(c.table[k - 1].pos);
            if (length_of(ch) > kTinyLength) {
                tangents[k] = ch / length_of(ch);
                has[k] = 1;
            }
        }
    }
    {
        std::size_t firstSet = total;
        for (std::size_t k = 0; k < total; ++k)
            if (has[k]) {
                firstSet = k;
                break;
            }
        const V start = firstSet < total ? tangents[firstSet] : V{1.0, 0.0, 0.0};
        for (std::size_t k = 0; k < total; ++k) {
            if (!has[k]) tangents[k] = k > 0 ? tangents[k - 1] : start;
            if (k < firstSet) tangents[k] = start;
        }
    }

    // the frames
    std::vector<V> up(total, V{0.0, 0.0, 1.0});
    if (!c.twoD) {
        V ref = to_v(upIn);
        ref = unit_or(ref, V{0.0, 1.0, 0.0});
        up[0] = start_up(tangents[0], ref);
        const bool carried = detail == SplineDetail::Full;
        for (std::size_t k = 1; !carried && k < total; ++k) up[k] = start_up(tangents[k], ref);
        for (std::size_t k = 0; carried && k + 1 < total; ++k)
            up[k + 1] =
                carry_frame(to_v(c.table[k].pos), tangents[k], up[k], to_v(c.table[k + 1].pos), tangents[k + 1]);
        if (carried && c.closed && c.length > kTinyLength) {
            // the frame came back turned by phi about the tangent: spread -phi over the arc length so the ends meet
            const V t0 = tangents[0];
            const V nEnd = unit_or(up[total - 1] - t0 * dot(up[total - 1], t0), up[0]);
            const double phi = det::f64::atan2(dot(cross(nEnd, up[0]), t0), dot(nEnd, up[0]));
            for (std::size_t k = 0; k < total; ++k)
                up[k] = rotate_about(up[k], tangents[k], phi * (c.table[k].dist / c.length));
        }
    }
    for (std::size_t k = 0; k < total; ++k) {
        c.table[k].tangent = to_vec3(tangents[k]);
        c.table[k].up = to_vec3(up[k]);
    }
    build_boxes(c, detail == SplineDetail::Full ? kBoxLeafPieces : std::numeric_limits<std::uint32_t>::max());
    return c;
}

double spline_length(const SplineCurve& curve) { return curve.length; }

namespace {

Vec3 flat(const SplineCurve& c, Vec3 p) { return c.twoD ? Vec3{p.x, p.y, 0.0f} : p; }

// The right vector of a frame: cross(tangent, up) in 3D, the clockwise in-plane normal in 2D.
Vec3 right_of(const SplineCurve& c, Vec3 tangent, Vec3 up) {
    if (c.twoD) return {tangent.y, -tangent.x, 0.0f};
    return cross(tangent, up);
}

}  // namespace

SplineSample spline_sample(const SplineCurve& c, double distance) {
    SplineSample out;
    if (c.twoD) out.up = {0.0f, 0.0f, 1.0f};
    if (c.table.empty()) {
        if (c.pointCount == 1) {
            out.position = flat(c, c.points[0].position);
            out.roll = c.twoD ? 0.0f : c.points[0].roll;
            out.width = c.points[0].width;
        }
        out.right = right_of(c, out.tangent, out.up);
        if (!c.twoD && out.roll != 0.0f) {
            out.up = to_vec3(rotate_about(to_v(out.up), to_v(out.tangent), double(out.roll) * kDegToRadD));
            out.right = right_of(c, out.tangent, out.up);
        }
        return out;
    }

    double d = distance;
    if (c.closed) {
        if (!std::isfinite(d) || !(c.length > 0.0)) {
            d = 0.0;
        } else {
            d = d - std::floor(d / c.length) * c.length;
        }
    } else if (!(d == d)) {
        d = 0.0;
    }
    d = std::clamp(d, 0.0, c.length);
    out.distance = d;

    const std::size_t last = c.table.size() - 1;  // the last entry; intervals are k -> k + 1 for k < last
    std::size_t lo = 0, hi = c.table.size();      // first entry with dist > d
    while (lo < hi) {
        const std::size_t mid = lo + (hi - lo) / 2;
        if (c.table[mid].dist > d)
            hi = mid;
        else
            lo = mid + 1;
    }
    std::size_t k = lo == 0 ? 0 : lo - 1;
    if (k >= last) k = last - 1;
    const SplineTableEntry& e0 = c.table[k];
    const SplineTableEntry& e1 = c.table[k + 1];
    const double den = e1.dist - e0.dist;
    const double f = den > 1e-15 ? std::clamp((d - e0.dist) / den, 0.0, 1.0) : 0.0;
    const double t1 = e1.span == e0.span ? e1.t : 1.0;
    const double t = e0.t + f * (t1 - e0.t);
    const SplineSpan& sp = c.spans[e0.span];

    out.position = to_vec3(bezier(sp, t));
    V tangent;
    {
        V dv = bezier_derivative(sp, t);
        if (c.twoD) dv.z = 0.0;
        tangent = unit_or(dv, unit_or(to_v(e0.tangent) * (1.0 - f) + to_v(e1.tangent) * f, to_v(e0.tangent)));
    }
    out.tangent = to_vec3(tangent);
    const double g = sp.length > 1e-15 ? std::clamp((d - sp.dist0) / sp.length, 0.0, 1.0) : 0.0;
    out.width = float(double(sp.width0) + (double(sp.width1) - double(sp.width0)) * g);
    if (c.twoD) {
        out.up = {0.0f, 0.0f, 1.0f};
        out.right = right_of(c, out.tangent, out.up);
        return out;
    }
    out.roll = float(double(sp.roll0) + (double(sp.roll1) - double(sp.roll0)) * g);
    V up = to_v(e0.up) * (1.0 - f) + to_v(e1.up) * f;
    up = unit_or(up - tangent * dot(up, tangent), V{});
    if (dot(up, up) < 0.5) up = start_up(tangent, to_v(e0.up));
    if (out.roll != 0.0f) up = rotate_about(up, tangent, double(out.roll) * kDegToRadD);
    out.up = to_vec3(up);
    out.right = right_of(c, out.tangent, out.up);
    return out;
}

std::vector<SplineSample> spline_samples_uniform(const SplineCurve& c, double step) {
    std::vector<SplineSample> out;
    if (!(step > 0.0) || !std::isfinite(step)) return out;
    const double len = c.length;
    if (!(len > 0.0)) {
        out.push_back(spline_sample(c, 0.0));
        return out;
    }
    // the most samples: raise the step so the count fits
    const double cap = double(kSplineMaxSamples - 1);
    if (len / step > cap) step = len / cap;
    if (c.closed) {
        for (std::size_t i = 0;; ++i) {
            const double d = double(i) * step;
            if (d >= len - 1e-9) break;
            out.push_back(spline_sample(c, d));
        }
        return out;
    }
    std::size_t i = 0;
    for (;; ++i) {
        const double d = double(i) * step;
        if (d > len) break;
        out.push_back(spline_sample(c, d));
    }
    if (len - double(i - 1) * step > 1e-9) out.push_back(spline_sample(c, len));
    return out;
}

namespace {

// The closest point of the piece k (a chord of the table) to q, as (squared distance, u in 0..1 along the chord).
struct PieceHit {
    double sq;
    double u;
};
PieceHit piece_hit(const SplineCurve& c, std::size_t k, V q) {
    const V a = to_v(c.table[k].pos), b = to_v(c.table[k + 1].pos);
    const V ab = b - a;
    const double l2 = dot(ab, ab);
    const double u = l2 > 1e-24 ? std::clamp(dot(q - a, ab) / l2, 0.0, 1.0) : 0.0;
    const V d = q - (a + ab * u);
    return {dot(d, d), u};
}

double box_sq(const SplineBox& b, V q) {
    const double p[3] = {q.x, q.y, q.z};
    double sq = 0.0;
    for (int a = 0; a < 3; ++a) {
        const double d = p[a] < b.min[a] ? b.min[a] - p[a] : (p[a] > b.max[a] ? p[a] - b.max[a] : 0.0);
        sq += d * d;
    }
    return sq;
}

// The pieces whose distance range meets [dMin, dMax]: [kLo, kHi] (inclusive).
void window_pieces(const SplineCurve& c, double dMin, double dMax, std::size_t& kLo, std::size_t& kHi) {
    const std::size_t last = c.table.size() - 1;  // the number of pieces
    auto first_above = [&](double d) {            // first entry with dist > d
        std::size_t lo = 0, hi = c.table.size();
        while (lo < hi) {
            const std::size_t mid = lo + (hi - lo) / 2;
            if (c.table[mid].dist > d)
                hi = mid;
            else
                lo = mid + 1;
        }
        return lo;
    };
    const std::size_t a = first_above(dMin);  // piece a - 1 holds dMin
    kLo = a == 0 ? 0 : a - 1;
    if (kLo >= last) kLo = last - 1;
    const std::size_t b = first_above(dMax);
    kHi = b == 0 ? 0 : b - 1;
    if (kHi >= last) kHi = last - 1;
    if (kHi < kLo) kHi = kLo;
}

// The shared body of spline_nearest and spline_nearest_scan: `tree` false scans every piece of the window.
SplineNearest nearest_impl(const SplineCurve& c, Vec3 point, double dMin, double dMax, bool tree) {
    SplineNearest r;
    const V q = to_v(flat(c, point));
    if (c.table.empty()) {
        if (c.pointCount == 1) r.position = flat(c, c.points[0].position);
        const V d = q - to_v(r.position);
        r.squaredDistance = dot(d, d);
        return r;
    }
    if (!(dMin == dMin)) dMin = 0.0;
    if (!(dMax == dMax)) dMax = c.length;
    if (dMin > dMax) std::swap(dMin, dMax);
    dMin = std::clamp(dMin, 0.0, c.length);
    dMax = std::clamp(dMax, 0.0, c.length);
    std::size_t kLo = 0, kHi = 0;
    window_pieces(c, dMin, dMax, kLo, kHi);

    std::size_t bestK = kLo;
    double bestSq = std::numeric_limits<double>::infinity(), bestU = 0.0;
    auto consider = [&](std::size_t k) {
        const PieceHit h = piece_hit(c, k, q);
        if (h.sq < bestSq || (h.sq == bestSq && k < bestK)) {
            bestSq = h.sq;
            bestK = k;
            bestU = h.u;
        }
    };
    if (!tree || c.boxes.empty()) {
        for (std::size_t k = kLo; k <= kHi; ++k) consider(k);
    } else {
        std::uint32_t stack[64];
        int top = 0;
        stack[top++] = 0;
        while (top > 0) {
            const SplineBox& n = c.boxes[stack[--top]];
            if (n.first > kHi || std::size_t(n.first) + n.count <= kLo) continue;  // outside the window
            if (box_sq(n, q) > bestSq) continue;  // equal boxes are visited, so the first of equal pieces wins
            if (n.left == 0) {
                const std::size_t from = std::max<std::size_t>(n.first, kLo);
                const std::size_t to = std::min<std::size_t>(std::size_t(n.first) + n.count - 1, kHi);
                for (std::size_t k = from; k <= to; ++k) consider(k);
                continue;
            }
            // the nearer child is popped first
            const std::uint32_t l = n.left, rr = n.right;
            if (box_sq(c.boxes[l], q) <= box_sq(c.boxes[rr], q)) {
                stack[top++] = rr;
                stack[top++] = l;
            } else {
                stack[top++] = l;
                stack[top++] = rr;
            }
        }
    }
    // refine on the curve inside that piece (ternary search), and keep the best of it, its ends and the chord's closest point;
    // the window cuts the piece when it ends inside it
    const SplineTableEntry& e0 = c.table[bestK];
    const SplineTableEntry& e1 = c.table[bestK + 1];
    const SplineSpan& sp = c.spans[e0.span];
    const double t0 = e0.t, t1 = e1.span == e0.span ? e1.t : 1.0;
    const double den = e1.dist - e0.dist;
    const double fMin = den > 1e-15 ? std::clamp((dMin - e0.dist) / den, 0.0, 1.0) : 0.0;
    const double fMax = den > 1e-15 ? std::clamp((dMax - e0.dist) / den, 0.0, 1.0) : 1.0;
    auto sq_at = [&](double f) {
        const V d = q - bezier(sp, t0 + f * (t1 - t0));
        return dot(d, d);
    };
    // Newton's method on the derivative of the squared distance, from the chord's closest point (a piece is nearly straight, so
    // two or three steps are exact to the last digits); where the second derivative is not positive, a ternary search instead
    double bestF = std::clamp(bestU, fMin, fMax);
    bool newton = true;
    for (int i = 0; i < 6 && newton; ++i) {
        const double t = t0 + bestF * (t1 - t0), w = t1 - t0;
        const V diff = bezier(sp, t) - q;
        const V d1 = bezier_derivative(sp, t) * w;
        const double u = 1.0 - t;
        const V d2 = ((to_v(sp.c2) - to_v(sp.c1) * 2.0 + to_v(sp.p0)) * u +
                      (to_v(sp.p3) - to_v(sp.c2) * 2.0 + to_v(sp.c1)) * t) *
                     (6.0 * w * w);
        const double g = dot(diff, d1), h = dot(d1, d1) + dot(diff, d2);
        if (!(h > 1e-18)) {
            newton = false;
            break;
        }
        const double next = std::clamp(bestF - g / h, fMin, fMax);
        if (std::fabs(next - bestF) < 1e-13) {
            bestF = next;
            break;
        }
        bestF = next;
    }
    if (!newton) {
        double lo = fMin, hi = fMax;
        for (int i = 0; i < 40; ++i) {
            const double m1 = lo + (hi - lo) / 3.0, m2 = hi - (hi - lo) / 3.0;
            if (sq_at(m1) <= sq_at(m2))
                hi = m2;
            else
                lo = m1;
        }
        bestF = 0.5 * (lo + hi);
    }
    double best = sq_at(bestF);
    for (double f : {fMin, fMax, std::clamp(bestU, fMin, fMax)}) {
        const double s = sq_at(f);
        if (s < best) {
            best = s;
            bestF = f;
        }
    }
    r.distance = e0.dist + bestF * (e1.dist - e0.dist);
    if (c.closed && r.distance >= c.length) r.distance = 0.0;
    r.position = to_vec3(bezier(sp, t0 + bestF * (t1 - t0)));
    r.squaredDistance = best;
    return r;
}

}  // namespace

SplineNearest spline_nearest(const SplineCurve& c, Vec3 point) { return nearest_impl(c, point, 0.0, c.length, true); }

SplineNearest spline_nearest(const SplineCurve& c, Vec3 point, double dMin, double dMax) {
    return nearest_impl(c, point, dMin, dMax, true);
}

SplineNearest spline_nearest_scan(const SplineCurve& c, Vec3 point, double dMin, double dMax) {
    return nearest_impl(c, point, dMin, dMax, false);
}

SplineSample transform_spline_sample(const SplineSample& s, const Mat4& m) {
    SplineSample out = s;
    out.position = m.transform_point(s.position);
    auto dir = [&](Vec3 d) {
        const Vec3 t = m.transform_dir(d);
        const float l = length(t);
        return l > 1e-12f ? t / l : d;
    };
    out.tangent = dir(s.tangent);
    out.up = dir(s.up);
    out.right = dir(s.right);
    return out;
}

SplineSample spline_sample_world(const SplineCurve& c, const Mat4& m, double distance) {
    return transform_spline_sample(spline_sample(c, distance), m);
}

SplineBounds spline_bounds(const SplineCurve& c) {
    SplineBounds b;
    if (c.spans.empty()) {
        if (c.pointCount == 1) b.min = b.max = flat(c, c.points[0].position);
        return b;
    }
    double lo[3] = {std::numeric_limits<double>::infinity(), std::numeric_limits<double>::infinity(),
                    std::numeric_limits<double>::infinity()};
    double hi[3] = {-lo[0], -lo[1], -lo[2]};
    auto take = [&](const double (&p)[3]) {
        for (int a = 0; a < 3; ++a) {
            lo[a] = std::min(lo[a], p[a]);
            hi[a] = std::max(hi[a], p[a]);
        }
    };
    for (const SplineSpan& sp : c.spans) {
        take(sp.p0);
        take(sp.p3);
        for (int a = 0; a < 3; ++a) {
            // B'(t) / 3 = A t^2 + B t + C: the extremes inside the span are its roots in (0, 1)
            const double d0 = sp.c1[a] - sp.p0[a], d1 = sp.c2[a] - sp.c1[a], d2 = sp.p3[a] - sp.c2[a];
            const double qa = d0 - 2.0 * d1 + d2, qb = 2.0 * (d1 - d0), qc = d0;
            double roots[2];
            int count = 0;
            if (std::fabs(qa) < 1e-12) {
                if (std::fabs(qb) > 1e-12) roots[count++] = -qc / qb;
            } else {
                const double disc = qb * qb - 4.0 * qa * qc;
                if (disc >= 0.0) {
                    const double sq = std::sqrt(disc);
                    roots[count++] = (-qb + sq) / (2.0 * qa);
                    roots[count++] = (-qb - sq) / (2.0 * qa);
                }
            }
            for (int i = 0; i < count; ++i) {
                if (!(roots[i] > 0.0 && roots[i] < 1.0)) continue;
                const V p = bezier(sp, roots[i]);
                const double v = a == 0 ? p.x : (a == 1 ? p.y : p.z);
                lo[a] = std::min(lo[a], v);
                hi[a] = std::max(hi[a], v);
            }
        }
    }
    b.min = {float(lo[0]), float(lo[1]), float(lo[2])};
    b.max = {float(hi[0]), float(hi[1]), float(hi[2])};
    return b;
}

}  // namespace fa
