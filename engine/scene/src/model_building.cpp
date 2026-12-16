// Buildings from a footprint (the `building` operation of model documents, docs/modeling/MODELING_SHAPES.md "Buildings"): walls with
// real window and door openings, a glass pane in every window, a door leaf, window sills, and a flat, gabled, shed or hipped roof.
//
// The body is one closed shell: outer wall faces, the cavity inside (inner wall faces, ground slab, ceiling slab) and the reveals that join
// the two faces round every opening. Every wall face is a grid whose lines are the openings' edges, so no T-junction is left inside a wall
// and neighbouring walls share their corner vertices; the first and last band of a face (against the ground, the roof, the floor and the
// ceiling) are zig-zag strips from the two corners to the grid line, so the polygons that close the shell need only the corners. Panes, the
// door leaf, sills, upper floor slabs and a sloped roof are separate closed solids that touch the body. A new roof kind is a function next
// to `roof_gabled` / `roof_shed` / `roof_hipped` / `roof_flat` that takes the RectFrame of the rectangle (or of any footprint a later kind
// supports, as `roof_hipped` does through the straight skeleton) and fills the Out; `model_building` picks it by `BuildingRoof`.
//
// Deterministic: + - * / and sqrt on floats, fa::det::sin_cos for the pitch, an integer hash of (seed, wall, storey, window) for the
// blind windows, and nothing else.
#include <algorithm>
#include <cmath>
#include <format>
#include <numeric>

#include "fa/scene/model_modifiers.h"

namespace fa {

namespace {

constexpr float kSlab = 0.2f;          // the ground slab and the ceiling slab, metres
constexpr float kFloorSlab = 0.15f;    // an optional upper floor slab
constexpr float kDoorStep = 0.05f;     // the door's threshold above the floor of the ground storey
constexpr float kWindowMargin = 0.3f;  // wall left between a window or the door and the corner of its wall
constexpr float kMerge = 1e-5f;        // grid lines closer than this are one line

// ---- polygon checks (doubles; the footprint is user input) ------------------------------------------------------------------------

double orient(Vec2 a, Vec2 b, Vec2 c) {
    const double v = (double(b.x) - a.x) * (double(c.y) - a.y) - (double(b.y) - a.y) * (double(c.x) - a.x);
    return std::fabs(v) < 1e-9 ? 0.0 : v;
}
bool within_box(Vec2 a, Vec2 b, Vec2 c) {
    return std::min(a.x, b.x) <= c.x && c.x <= std::max(a.x, b.x) && std::min(a.y, b.y) <= c.y &&
           c.y <= std::max(a.y, b.y);
}
// Do the closed segments ab and cd share a point?
bool segments_touch(Vec2 a, Vec2 b, Vec2 c, Vec2 d) {
    const double o1 = orient(a, b, c), o2 = orient(a, b, d), o3 = orient(c, d, a), o4 = orient(c, d, b);
    if (((o1 > 0 && o2 < 0) || (o1 < 0 && o2 > 0)) && ((o3 > 0 && o4 < 0) || (o3 < 0 && o4 > 0))) return true;
    return (o1 == 0 && within_box(a, b, c)) || (o2 == 0 && within_box(a, b, d)) || (o3 == 0 && within_box(c, d, a)) ||
           (o4 == 0 && within_box(c, d, b));
}
double area_of(const std::vector<Vec2>& p) {
    double a = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const Vec2 q = p[i], r = p[(i + 1) % p.size()];
        a += double(q.x) * r.y - double(r.x) * q.y;
    }
    return a * 0.5;
}
// "" when `p` is a simple polygon of at least 3 points; else which edges meet.
std::string simple_problem(const std::vector<Vec2>& p) {
    const std::size_t n = p.size();
    for (std::size_t i = 0; i < n; ++i) {
        const Vec2 prev = p[(i + n - 1) % n], cur = p[i], next = p[(i + 1) % n];
        if (orient(prev, cur, next) == 0 &&
            (double(prev.x) - cur.x) * (double(next.x) - cur.x) + (double(prev.y) - cur.y) * (double(next.y) - cur.y) >
                0)
            return std::format("point {} doubles back along the edge before it (edges {} and {} overlap)", i,
                               (i + n - 1) % n, i);
    }
    for (std::size_t i = 0; i < n; ++i)
        for (std::size_t j = i + 2; j < n; ++j) {
            if (i == 0 && j == n - 1) continue;  // neighbours
            if (segments_touch(p[i], p[(i + 1) % n], p[j], p[(j + 1) % n]))
                return std::format("edge {} (point {} to {}) crosses or touches edge {} (point {} to {})", i, i,
                                   (i + 1) % n, j, j, (j + 1) % n);
        }
    return {};
}

// ---- the mesh being built -------------------------------------------------------------------------------------------------------

using Chain = std::vector<std::pair<float, Vec3>>;  // (position along the wall, point)

struct Proj {
    Vec3 u, v;
};
// uv in metres: a wall (or any upright face) runs along its own length and down, a flat face is projected on XZ.
Proj proj_of(Vec3 n) {
    if (std::fabs(n.y) > 0.7f) return {{1, 0, 0}, {0, 0, 1}};
    return {normalize(Vec3(-n.z, 0, n.x)), {0, -1, 0}};
}

struct Out {
    ModelMesh m;
    void tri(BuildingSlot slot, Vec3 a, Vec3 b, Vec3 c, Vec3 hint, const Proj* pr = nullptr) {
        const Vec3 cr = cross(b - a, c - a);
        if (dot(cr, cr) < 1e-14f) return;  // a sliver of no area (cannot happen with the grids below, never emitted)
        if (dot(cr, hint) < 0) std::swap(b, c);
        const Vec3 nrm = normalize(hint);
        const Proj proj = pr ? *pr : proj_of(nrm);
        const auto base = std::uint32_t(m.positions.size());
        for (const Vec3 p : {a, b, c}) {
            m.positions.push_back(p);
            m.normals.push_back(nrm);
            m.uvs.push_back({dot(p, proj.u), dot(p, proj.v)});
        }
        m.indices.insert(m.indices.end(), {base, base + 1, base + 2});
        m.triParts.push_back(std::uint32_t(slot));
    }
    void quad(BuildingSlot slot, Vec3 a, Vec3 b, Vec3 c, Vec3 d, Vec3 hint, const Proj* pr = nullptr) {
        tri(slot, a, b, c, hint, pr);
        tri(slot, a, c, d, hint, pr);
    }
    // The region between two chains that run the same way, as a zig-zag of triangles.
    void strip(BuildingSlot slot, const Chain& A, const Chain& B, Vec3 hint, const Proj* pr = nullptr) {
        std::size_t i = 0, j = 0;
        while (i + 1 < A.size() || j + 1 < B.size()) {
            const bool advanceA = i + 1 >= A.size()   ? false
                                  : j + 1 >= B.size() ? true
                                                      : A[i + 1].first <= B[j + 1].first;
            if (advanceA) {
                tri(slot, A[i].second, A[i + 1].second, B[j].second, hint, pr);
                ++i;
            } else {
                tri(slot, A[i].second, B[j + 1].second, B[j].second, hint, pr);
                ++j;
            }
        }
    }
    // A flat polygon (points at one height), triangulated; the corners only.
    void cap(BuildingSlot slot, const std::vector<Vec3>& pts, Vec3 hint, const Proj* pr = nullptr) {
        std::vector<Vec2> flat;
        for (const Vec3& p : pts) flat.push_back({p.x, p.z});
        const auto idx = triangulate_polygon(flat, {});
        for (std::size_t k = 0; k + 2 < idx.size(); k += 3)
            tri(slot, pts[idx[k]], pts[idx[k + 1]], pts[idx[k + 2]], hint, pr);
    }
};

// A box in the frame of a wall: s along it, y up, depth outwards from the outer plane (negative is into the wall).
void wall_box(Out& o, BuildingSlot slot, Vec3 base, Vec3 d, Vec3 n, float s0, float s1, float y0, float y1, float d0,
              float d1) {
    auto c = [&](float s, float y, float depth) { return base + d * s + Vec3(0, y, 0) + n * depth; };
    const Vec3 up{0, 1, 0};
    o.quad(slot, c(s0, y0, d1), c(s1, y0, d1), c(s1, y1, d1), c(s0, y1, d1), n);
    o.quad(slot, c(s0, y0, d0), c(s1, y0, d0), c(s1, y1, d0), c(s0, y1, d0), n * -1.0f);
    o.quad(slot, c(s1, y0, d0), c(s1, y0, d1), c(s1, y1, d1), c(s1, y1, d0), d);
    o.quad(slot, c(s0, y0, d0), c(s0, y0, d1), c(s0, y1, d1), c(s0, y1, d0), d * -1.0f);
    o.quad(slot, c(s0, y1, d0), c(s1, y1, d0), c(s1, y1, d1), c(s0, y1, d1), up);
    o.quad(slot, c(s0, y0, d0), c(s1, y0, d0), c(s1, y0, d1), c(s0, y0, d1), up * -1.0f);
}

// ---- footprint geometry ---------------------------------------------------------------------------------------------------------

struct Ring {
    std::vector<Vec3> P;    // corners, y = 0, counter-clockwise in (x, z): the interior is to the left of the walk
    std::vector<Vec3> d;    // unit direction of edge i (P[i] to P[i+1])
    std::vector<Vec3> nrm;  // outward normal of edge i
    std::vector<float> L;   // its length
};
bool make_ring(const std::vector<Vec3>& P, Ring& r) {
    const std::size_t n = P.size();
    r.P = P;
    r.d.assign(n, {});
    r.nrm.assign(n, {});
    r.L.assign(n, 0);
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 e = P[(i + 1) % n] - P[i];
        r.L[i] = length(e);
        if (r.L[i] < 1e-4f) return false;
        r.d[i] = e * (1.0f / r.L[i]);
        r.nrm[i] = Vec3(r.d[i].z, 0, -r.d[i].x);
    }
    return true;
}
// The ring moved inwards by t with mitred corners. False when an edge turns over or the result is not a simple polygon.
bool inset_ring(const Ring& r, float t, std::vector<Vec3>& Q) {
    const std::size_t n = r.P.size();
    Q.assign(n, {});
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t a = (i + n - 1) % n;
        const float denom = dot(r.d[i], r.nrm[a]);
        if (std::fabs(denom) < 1e-5f) {
            Q[i] = r.P[i] - r.nrm[i] * t;
        } else {
            const float k = t * (dot(r.nrm[a], r.nrm[i]) - 1.0f) / denom;
            Q[i] = r.P[i] - r.nrm[i] * t + r.d[i] * k;
        }
    }
    std::vector<Vec2> flat;
    for (std::size_t i = 0; i < n; ++i) {
        flat.push_back({Q[i].x, Q[i].z});
        if (dot(Q[(i + 1) % n] - Q[i], r.d[i]) < 0.02f) return false;
    }
    return area_of(flat) > 1e-4 && simple_problem(flat).empty();
}

std::uint32_t mix32(std::uint32_t h) {
    h ^= h >> 16;
    h *= 0x7feb352dU;
    h ^= h >> 15;
    h *= 0x846ca68bU;
    h ^= h >> 16;
    return h;
}
float unit_hash(int seed, int a, int b, int c) {
    std::uint32_t h = mix32(std::uint32_t(seed) * 2654435761U + 0x9e3779b9U);
    h = mix32(h ^ std::uint32_t(a) * 0x85ebca6bU);
    h = mix32(h ^ std::uint32_t(b) * 0xc2b2ae35U);
    h = mix32(h ^ std::uint32_t(c) * 0x27d4eb2fU);
    return float(h & 0xFFFFFFu) / 16777216.0f;
}

struct Hole {
    float x0, x1, y0, y1;
};
struct Window {
    float x0, x1, yb, yt;
    bool blind;
};

// One face of a wall: a line a to b at the foot, `s0..s1` the coordinate along it, holes in that coordinate.
struct Panel {
    Vec3 a, b;
    float s0 = 0, s1 = 1;
    Vec3 hint;
    Vec3 pos(float s, float y) const {
        const float f = (s - s0) / (s1 - s0);
        return a * (1.0f - f) + b * f + Vec3(0, y, 0);
    }
};

std::vector<float> merged(std::vector<float> v, float lo, float hi) {
    std::sort(v.begin(), v.end());
    std::vector<float> out;
    for (float x : v)
        if (out.empty() || x - out.back() > kMerge) out.push_back(x);
    if (out.size() > 1 && hi - out.back() <= kMerge) out.pop_back();
    out.front() = lo;
    if (out.size() < 2 || hi - out.back() > kMerge)
        out.push_back(hi);
    else
        out.back() = hi;
    return out;
}

void emit_panel(Out& o, const Panel& pn, const std::vector<float>& xs, const std::vector<float>& rows,
                const std::vector<Hole>& holes, const Proj& pr) {
    const std::size_t bands = rows.size() - 1;
    auto line = [&](float y) {
        Chain c;
        for (float x : xs) c.push_back({x, pn.pos(x, y)});
        return c;
    };
    auto ends = [&](float y) { return Chain{{pn.s0, pn.pos(pn.s0, y)}, {pn.s1, pn.pos(pn.s1, y)}}; };
    if (bands == 1) {
        o.strip(BuildingSlot::Wall, ends(rows[0]), ends(rows[1]), pn.hint, &pr);
        return;
    }
    o.strip(BuildingSlot::Wall, ends(rows[0]), line(rows[1]), pn.hint, &pr);
    o.strip(BuildingSlot::Wall, line(rows[bands - 1]), ends(rows[bands]), pn.hint, &pr);
    // (the first strip runs from the foot to the first grid line, the second from the last grid line to the top)
    for (std::size_t b = 1; b + 1 < bands; ++b) {
        const float y0 = rows[b], y1 = rows[b + 1];
        for (std::size_t k = 0; k + 1 < xs.size(); ++k) {
            const float cx = 0.5f * (xs[k] + xs[k + 1]), cy = 0.5f * (y0 + y1);
            bool inside = false;
            for (const Hole& h : holes) inside = inside || (h.x0 < cx && cx < h.x1 && h.y0 < cy && cy < h.y1);
            if (inside) continue;
            o.quad(BuildingSlot::Wall, pn.pos(xs[k], y0), pn.pos(xs[k + 1], y0), pn.pos(xs[k + 1], y1),
                   pn.pos(xs[k], y1), pn.hint, &pr);
        }
    }
}

// Roof kinds: each builds a closed solid on the walls' top (y = H) over the rectangle `fr`.
struct RectFrame {
    Vec3 C;      // centre, y = 0
    Vec3 u, w;   // unit axes: u along the long side, w across (w = the outward normal of the first long edge)
    float a, b;  // side lengths along u and w
};

// The roof kinds. A sloped one is a wedge on the walls' top (y = H); `flush` (no overhang) leaves out its foot and the walls' top cap so the
// shell stays closed.
void roof_flat(Out& o, const Ring& ring, const std::vector<Vec3>& Q, const std::vector<float>& sa,
               const std::vector<float>& sb, const std::vector<Vec3>& qH, const std::vector<Vec3>& atH, float H,
               float parapet) {
    const Vec3 up(0, 1, 0);
    const std::size_t n = Q.size();
    if (parapet > 0) {
        for (std::size_t e = 0; e < n; ++e) {
            const std::size_t e1 = (e + 1) % n;
            const Vec3 t0(0, H + parapet, 0);
            Chain A = {{0.0f, ring.P[e] + t0}, {ring.L[e], ring.P[e1] + t0}};
            Chain B = {{sa[e], Q[e] + t0}, {sb[e], Q[e1] + t0}};
            o.strip(BuildingSlot::Trim, A, B, up);
            o.quad(BuildingSlot::Wall, qH[e], qH[e1], Q[e1] + t0, Q[e] + t0, ring.nrm[e] * -1.0f);
        }
        o.cap(BuildingSlot::Roof, qH, up);
    } else {
        o.cap(BuildingSlot::Roof, atH, up);
    }
}

void roof_gabled(Out& o, const RectFrame& rf, float H, float overhang, float pitch, const std::vector<Vec3>& atH) {
    const Vec3 up(0, 1, 0);
    const float oh = std::max(overhang, 0.0f);
    const bool flush = oh < 1e-6f;
    const float A = 0.5f * rf.a + oh, B = 0.5f * rf.b + oh;
    float sp, cp;
    det::sin_cos(radians(std::clamp(pitch, 1.0f, 75.0f)), sp, cp);
    const Vec3 C = rf.C + Vec3(0, H, 0);
    const float h = B * (sp / cp);
    const Vec3 E1 = C + rf.u * A + rf.w * B, E2 = C - rf.u * A + rf.w * B, E3 = C - rf.u * A - rf.w * B,
               E4 = C + rf.u * A - rf.w * B;
    const Vec3 R1 = C + rf.u * A + Vec3(0, h, 0), R2 = C - rf.u * A + Vec3(0, h, 0);
    const Vec3 nP = rf.w * sp + up * cp, nM = rf.w * -sp + up * cp;
    const Proj prP{rf.u, normalize(rf.w * cp - up * sp)};  // v grows down the slope
    const Proj prM{rf.u, normalize(rf.w * -cp - up * sp)};
    o.quad(BuildingSlot::Roof, E1, E2, R2, R1, nP, &prP);
    o.quad(BuildingSlot::Roof, E3, E4, R1, R2, nM, &prM);
    o.tri(BuildingSlot::Roof, E1, E4, R1, rf.u);
    o.tri(BuildingSlot::Roof, E2, E3, R2, rf.u * -1.0f);
    if (!flush) {
        o.quad(BuildingSlot::Roof, E1, E2, E3, E4, up * -1.0f);
        o.cap(BuildingSlot::Wall, atH, up);
    }
}

void roof_shed(Out& o, const RectFrame& rf, float H, float overhang, float pitch, const std::vector<Vec3>& atH) {
    const Vec3 up(0, 1, 0);
    const float oh = std::max(overhang, 0.0f);
    const bool flush = oh < 1e-6f;
    const float A = 0.5f * rf.a + oh, B = 0.5f * rf.b + oh;
    float sp, cp;
    det::sin_cos(radians(std::clamp(pitch, 1.0f, 75.0f)), sp, cp);
    const Vec3 C = rf.C + Vec3(0, H, 0);
    const float rise = 2.0f * B * (sp / cp);
    const Vec3 L1 = C + rf.u * A + rf.w * B, L2 = C - rf.u * A + rf.w * B;
    const Vec3 B1 = C + rf.u * A - rf.w * B, B2 = C - rf.u * A - rf.w * B;
    const Vec3 Hh1 = B1 + Vec3(0, rise, 0), Hh2 = B2 + Vec3(0, rise, 0);
    const Proj prS{rf.u, normalize(rf.w * cp - up * sp)};
    o.quad(BuildingSlot::Roof, L1, L2, Hh2, Hh1, rf.w * sp + up * cp, &prS);
    o.quad(BuildingSlot::Roof, B1, B2, Hh2, Hh1, rf.w * -1.0f);
    o.tri(BuildingSlot::Roof, L1, B1, Hh1, rf.u);
    o.tri(BuildingSlot::Roof, L2, B2, Hh2, rf.u * -1.0f);
    if (!flush) {
        o.quad(BuildingSlot::Roof, L1, L2, B2, B1, up * -1.0f);
        o.cap(BuildingSlot::Wall, atH, up);
    }
}

// The eave of a hipped roof and the straight skeleton over it: the outline pushed out by the overhang (mitred corners), then every edge has
// its own plane of `pitch` rising inwards, meeting the neighbours in hips, valleys and a ridge.
struct HipRoof {
    std::vector<Vec3> eave;  // y = 0, counter-clockwise like the ring
    StraightSkeleton skeleton;
};
Result<HipRoof> prepare_hipped(const Ring& ring, float overhang) {
    HipRoof hip;
    const float oh = std::max(overhang, 0.0f);
    if (oh < 1e-6f) {
        hip.eave = ring.P;
    } else if (!inset_ring(ring, -oh, hip.eave)) {
        return make_error(
            std::format(
                "roofOverhang {} m is too large for this footprint: the outline of the roof turns over or crosses "
                "itself",
                oh),
            "Lower `roofOverhang` (the narrowest notch of the footprint must stay wider than twice the overhang) or "
            "set it to 0.");
    }
    std::vector<Vec2> flat;
    for (const Vec3& p : hip.eave) flat.push_back({p.x, p.z});
    auto sk = straight_skeleton(flat);
    if (!sk.ok()) return sk.error();
    hip.skeleton = std::move(*sk);
    return hip;
}

// Ear clipping of one roof face (counter-clockwise, (x, z)). A node where a ridge meets the face's side lies on a straight run of
// its outline: it is never cut off as a zero-area ear, because the face next door has an edge to it, and a triangle that skips it
// would leave a T-junction. The triangulation of `triangulate_polygon` works in `float` and accepts the sliver such a node makes.
std::vector<std::uint32_t> triangulate_face(const std::vector<Vec2>& pts) {
    std::vector<std::uint32_t> out;
    if (pts.size() < 3) return out;
    double scale = 1;
    for (const Vec2& q : pts) scale = std::max({scale, std::fabs(double(q.x)), std::fabs(double(q.y))});
    // positions carry float errors of about 1e-7 of their size: a corner off the line of its neighbours by less than that is on it
    auto hyp = [](double x, double y) { return std::sqrt(x * x + y * y); };
    auto tol_of = [&](std::uint32_t a, std::uint32_t b, std::uint32_t c) {
        const double l = std::max({hyp(double(pts[b].x) - pts[a].x, double(pts[b].y) - pts[a].y),
                                   hyp(double(pts[c].x) - pts[b].x, double(pts[c].y) - pts[b].y),
                                   hyp(double(pts[a].x) - pts[c].x, double(pts[a].y) - pts[c].y)});
        return 4e-7 * scale * l;
    };
    auto area2 = [&](std::uint32_t a, std::uint32_t b, std::uint32_t c) {
        return (double(pts[b].x) - pts[a].x) * (double(pts[c].y) - pts[a].y) -
               (double(pts[b].y) - pts[a].y) * (double(pts[c].x) - pts[a].x);
    };
    std::vector<std::uint32_t> ring(pts.size());
    for (std::uint32_t i = 0; i < ring.size(); ++i) ring[i] = i;
    while (ring.size() > 3) {
        const std::size_t n = ring.size();
        std::size_t pick = n;
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t a = ring[(i + n - 1) % n], b = ring[i], c = ring[(i + 1) % n];
            const double tol = tol_of(a, b, c), ar = area2(a, b, c);
            if (ar <= tol) continue;
            bool ear = true;
            for (std::size_t j = 0; j < n && ear; ++j) {
                const std::uint32_t q = ring[j];
                if (q == a || q == b || q == c) continue;
                if (area2(a, b, q) >= -tol && area2(b, c, q) >= -tol && area2(c, a, q) >= -tol) ear = false;
            }
            if (ear) {
                pick = i;
                break;
            }
        }
        if (pick == n) {  // not a simple outline: drop the flattest corner so that this ends
            double flattest = 1e300;
            for (std::size_t i = 0; i < n; ++i) {
                const double ar = std::fabs(area2(ring[(i + n - 1) % n], ring[i], ring[(i + 1) % n]));
                if (ar < flattest) flattest = ar, pick = i;
            }
            ring.erase(ring.begin() + std::ptrdiff_t(pick));
            continue;
        }
        out.push_back(ring[(pick + n - 1) % n]);
        out.push_back(ring[pick]);
        out.push_back(ring[(pick + 1) % n]);
        ring.erase(ring.begin() + std::ptrdiff_t(pick));
    }
    if (ring.size() == 3 && area2(ring[0], ring[1], ring[2]) > tol_of(ring[0], ring[1], ring[2])) {
        out.push_back(ring[0]);
        out.push_back(ring[1]);
        out.push_back(ring[2]);
    }
    return out;
}

void roof_hipped(Out& o, const HipRoof& hip, float H, float pitch, bool flush, const std::vector<Vec3>& atH) {
    const Vec3 up(0, 1, 0);
    float sp, cp;
    det::sin_cos(radians(std::clamp(pitch, 1.0f, 75.0f)), sp, cp);
    const double tn = double(sp) / double(cp);
    const std::size_t n = hip.eave.size();
    std::vector<Vec3> pts(hip.skeleton.nodes.size());
    for (std::size_t i = 0; i < pts.size(); ++i) {
        const SkeletonNode& s = hip.skeleton.nodes[i];
        pts[i] = i < n ? hip.eave[i] + Vec3(0, H, 0) : Vec3(float(s.x), H + float(s.t * tn), float(s.y));
    }
    for (std::size_t e = 0; e < n; ++e) {
        const std::vector<int>& face = hip.skeleton.faces[e];
        const Vec3 d = normalize(hip.eave[(e + 1) % n] - hip.eave[e]);
        const Vec3 out(d.z, 0, -d.x);  // outwards, horizontal
        const Vec3 nrm = out * -sp + up * cp;
        const Proj pr{d, normalize(out * cp - up * sp)};  // v grows down the slope
        std::vector<Vec3> poly;
        std::vector<Vec2> flat;
        for (int k : face) {
            poly.push_back(pts[std::size_t(k)]);
            flat.push_back({pts[std::size_t(k)].x, pts[std::size_t(k)].z});
        }
        const auto idx = triangulate_face(flat);
        for (std::size_t k = 0; k + 2 < idx.size(); k += 3)
            o.tri(BuildingSlot::Roof, poly[idx[k]], poly[idx[k + 1]], poly[idx[k + 2]], nrm, &pr);
    }
    if (!flush) {
        std::vector<Vec3> under;
        for (const Vec3& p : hip.eave) under.push_back(p + Vec3(0, H, 0));
        o.cap(BuildingSlot::Roof, under, up * -1.0f);
        o.cap(BuildingSlot::Wall, atH, up);
    }
}

}  // namespace

// ---- public ---------------------------------------------------------------------------------------------------------------------

Error model_building_footprint_problem(const std::vector<Vec2>& fp) {
    if (fp.size() < 3 || fp.size() > std::size_t(kBuildingMaxFootprint))
        return make_error(
            std::format("a footprint needs 3 to {} points, it has {}", kBuildingMaxFootprint, fp.size()),
            "Give the corners of the building in order round it, [x, z] in metres, e.g. [[0,0],[8,0],[8,6],[0,6]].");
    for (std::size_t i = 0; i < fp.size(); ++i)
        if (length(fp[(i + 1) % fp.size()] - fp[i]) < 1e-3f)
            return make_error(std::format("footprint points {} and {} are in the same place", i, (i + 1) % fp.size()),
                              "Remove the repeated point.");
    const std::string why = simple_problem(fp);
    if (!why.empty())
        return make_error(
            "the footprint is not a simple outline: " + why,
            "No edge may cross or touch another. Put the points in order round the building (clockwise or "
            "anticlockwise, both work), without visiting a place twice.");
    if (std::fabs(area_of(fp)) < 1e-3)
        return make_error("the footprint has no area (its points are on a line)",
                          "Give at least three corners that are not in a straight line.");
    return Error{};
}

Result<ModelBuildingResult> model_building(const ModelBuildingParams& p) {
    if (Error e = model_building_footprint_problem(p.footprint); !e.message.empty()) return e;
    const int floors = std::clamp(p.floors, 1, kBuildingMaxFloors);
    const float fh = std::max(p.floorHeight, 2.2f);
    const float t = std::max(p.wallThickness, 0.05f);
    ModelBuildingResult res;

    // ---- the outline, anticlockwise in (x, z) ----
    std::vector<Vec2> pts = p.footprint;
    const std::size_t n = pts.size();
    const bool reversed = area_of(pts) < 0;
    if (reversed) std::reverse(pts.begin(), pts.end());
    std::vector<int> orig(n);  // the edge numbering of the document, for `door`
    for (std::size_t e = 0; e < n; ++e) orig[e] = reversed ? int((n + n - 2 - e) % n) : int(e);
    std::vector<Vec3> corners;
    for (const Vec2& q : pts) corners.push_back({q.x, 0, q.y});
    Ring ring;
    if (!make_ring(corners, ring))
        return make_error("a footprint edge is shorter than 0.1 mm", "Remove the repeated point.");
    std::vector<Vec3> Q;
    if (!inset_ring(ring, t, Q))
        return make_error(
            std::format("wallThickness {} m is too large for this footprint: the inside outline turns over or crosses "
                        "itself",
                        t),
            "Lower `wallThickness` (the shortest wall or the narrowest part of the footprint must stay wider than "
            "twice the thickness), or draw a bigger footprint.");
    std::vector<float> sa(n), sb(n);
    for (std::size_t i = 0; i < n; ++i) {
        sa[i] = dot(Q[i] - ring.P[i], ring.d[i]);
        sb[i] = dot(Q[(i + 1) % n] - ring.P[i], ring.d[i]);
    }

    // ---- heights ----
    const float H = float(floors) * fh;
    const float yc = H - kSlab;  // ceiling
    const float floorY = kSlab;
    // a gabled or shed roof needs a rectangle; a hipped one is built on any footprint
    const bool wantRect = p.roof == BuildingRoof::Gabled || p.roof == BuildingRoof::Shed;
    RectFrame rf;
    bool rect = n == 4;
    for (std::size_t i = 0; rect && i < 4; ++i) rect = std::fabs(dot(ring.d[i], ring.d[(i + 1) % 4])) < 0.005f;
    BuildingRoof roofKind = p.roof;
    if (wantRect && !rect) {
        roofKind = BuildingRoof::Flat;
        res.warnings.push_back(
            std::format("the footprint has {} corners or angles that are not square, and a {} roof "
                        "is built only on a rectangle: the roof is flat "
                        "(with a parapet of {} m). Use a rectangle, roof \"hipped\" (any footprint), "
                        "or roof \"flat\".",
                        n, p.roof == BuildingRoof::Gabled ? "gabled" : "shed", p.parapet));
    }
    HipRoof hip;
    if (roofKind == BuildingRoof::Hipped) {
        auto prepared = prepare_hipped(ring, p.roofOverhang);
        if (!prepared.ok()) return prepared.error();
        hip = std::move(*prepared);
    }
    res.roof = roofKind;
    const bool sloped = roofKind != BuildingRoof::Flat;
    const float Htop = sloped ? H : H + std::max(p.parapet, 0.0f);
    if (sloped && roofKind != BuildingRoof::Hipped) {
        std::size_t e0 = 0;
        for (std::size_t i = 1; i < 4; ++i)
            if (ring.L[i] > ring.L[e0] + 1e-4f) e0 = i;
        rf.u = ring.d[e0];
        rf.w = ring.nrm[e0];
        rf.a = ring.L[e0];
        rf.b = ring.L[(e0 + 1) % 4];
        rf.C = (ring.P[0] + ring.P[1] + ring.P[2] + ring.P[3]) * 0.25f;
    }

    // ---- openings ----
    std::vector<std::vector<Hole>> holes(n);
    std::vector<std::vector<Window>> windows(n);
    int doorEdge = -1;
    if (p.door >= 0) {
        for (std::size_t e = 0; e < n; ++e)
            if (orig[e] == p.door) doorEdge = int(e);
        if (doorEdge < 0)
            return make_error(
                std::format("door {} is not an edge of the footprint (it has {} edges, 0 to {})", p.door, n, n - 1),
                "`door` is the number of the footprint point where the wall starts: edge k runs from point k to "
                "point k+1. Use -1 for no door.");
    }
    std::vector<float> rowSet = {0, floorY, yc, Htop};
    float doorC = 0;
    int windowCount = 0;
    for (std::size_t e = 0; e < n; ++e) {
        const float lo = std::max(0.0f, sa[e]) + kWindowMargin, hi = std::min(ring.L[e], sb[e]) - kWindowMargin;
        const bool hasDoor = int(e) == doorEdge;
        if (hasDoor) {
            if (hi - lo < p.doorWidth)
                return make_error(
                    std::format(
                        "the wall with the door (edge {}) leaves {:.2f} m for it between its corners, the door is "
                        "{} m wide",
                        p.door, std::max(hi - lo, 0.0f), p.doorWidth),
                    "Lower `doorWidth`, pick a longer wall with `door`, or lower `wallThickness`.");
            doorC = 0.5f * (lo + hi);
            const float yb = floorY + kDoorStep;
            holes[e].push_back({doorC - 0.5f * p.doorWidth, doorC + 0.5f * p.doorWidth, yb, yb + p.doorHeight});
            rowSet.push_back(yb);
            rowSet.push_back(yb + p.doorHeight);
            ++res.doors;
        }
        const float span = hi - lo;
        if (p.windowWidth <= 0 || span < p.windowWidth) continue;
        const int cnt = int(std::floor((span - p.windowWidth) / std::max(p.windowSpacing, 0.2f) + 1e-4f)) + 1;
        const float mid = 0.5f * (lo + hi);
        for (int k = 0; k < floors; ++k) {
            const float base = k == 0 ? floorY : float(k) * fh;
            const float yb = base + p.sillHeight, yt = yb + p.windowHeight;
            for (int w = 0; w < cnt; ++w) {
                const float c = mid + (float(w) - 0.5f * float(cnt - 1)) * std::max(p.windowSpacing, 0.2f);
                const float x0 = c - 0.5f * p.windowWidth, x1 = c + 0.5f * p.windowWidth;
                if (hasDoor && k == 0 && x1 > doorC - 0.5f * p.doorWidth - 0.2f &&
                    x0 < doorC + 0.5f * p.doorWidth + 0.2f)
                    continue;
                if (++windowCount > kBuildingMaxWindows)
                    return make_error(std::format("the building would have more than {} windows", kBuildingMaxWindows),
                                      "Raise `windowSpacing`, lower `floors`, or use a smaller footprint.");
                const bool blind = p.blindChance > 0 && unit_hash(p.seed, orig[e], k, w) < p.blindChance;
                windows[e].push_back({x0, x1, yb, yt, blind});
                if (blind) {
                    ++res.blindWindows;
                    continue;
                }
                ++res.windows;
                holes[e].push_back({x0, x1, yb, yt});
                rowSet.push_back(yb);
                rowSet.push_back(yt);
            }
        }
    }
    if (p.windowWidth > 0 && windowCount == 0)
        res.warnings.push_back(
            "no wall is long enough for a window (each needs windowWidth plus 0.6 m of wall): the walls are plain; "
            "lower windowWidth or draw a bigger footprint");
    const std::vector<float> rows = merged(rowSet, 0.0f, Htop);
    std::vector<float> innerRows;
    for (float y : rows)
        if (y >= floorY - kMerge && y <= yc + kMerge) innerRows.push_back(y);

    Out o;
    const Vec3 up{0, 1, 0};
    // ---- walls: outer face, inner face, reveals ----
    for (std::size_t e = 0; e < n; ++e) {
        const std::size_t e1 = (e + 1) % n;
        std::vector<float> xo = {0, ring.L[e]}, xi = {sa[e], sb[e]};
        for (const Hole& h : holes[e]) {
            xo.insert(xo.end(), {h.x0, h.x1});
            xi.insert(xi.end(), {h.x0, h.x1});
        }
        const std::vector<float> xsO = merged(xo, 0.0f, ring.L[e]), xsI = merged(xi, sa[e], sb[e]);
        Panel outer{ring.P[e], ring.P[e1], 0, ring.L[e], ring.nrm[e]};
        Panel inner{Q[e], Q[e1], sa[e], sb[e], ring.nrm[e] * -1.0f};
        const Proj prO = proj_of(outer.hint), prI = proj_of(inner.hint);
        emit_panel(o, outer, xsO, rows, holes[e], prO);
        emit_panel(o, inner, xsI, innerRows, holes[e], prI);
        for (const Hole& h : holes[e]) {
            std::vector<float> sx, sy;
            for (float x : xsO)
                if (x >= h.x0 - kMerge && x <= h.x1 + kMerge) sx.push_back(x);
            for (float y : rows)
                if (y >= h.y0 - kMerge && y <= h.y1 + kMerge) sy.push_back(y);
            const float hx0 = sx.front(), hx1 = sx.back(), hy0 = sy.front(), hy1 = sy.back();  // the grid's own values
            auto reveal = [&](float xa, float ya, float xb, float yb, Vec3 hint) {
                o.quad(BuildingSlot::Wall, outer.pos(xa, ya), outer.pos(xb, yb), inner.pos(xb, yb), inner.pos(xa, ya),
                       hint);
            };
            for (std::size_t k = 0; k + 1 < sx.size(); ++k) {
                reveal(sx[k], hy0, sx[k + 1], hy0, up);
                reveal(sx[k], hy1, sx[k + 1], hy1, up * -1.0f);
            }
            for (std::size_t k = 0; k + 1 < sy.size(); ++k) {
                reveal(hx0, sy[k], hx0, sy[k + 1], ring.d[e]);
                reveal(hx1, sy[k], hx1, sy[k + 1], ring.d[e] * -1.0f);
            }
        }
        // glass panes, the door leaf and the sills
        const float pane = std::min(0.03f, t * 0.4f), leaf = std::min(0.06f, t * 0.5f);
        for (const Window& w : windows[e]) {
            if (!w.blind)
                wall_box(o, BuildingSlot::Window, ring.P[e], ring.d[e], ring.nrm[e], w.x0 + 0.01f, w.x1 - 0.01f,
                         w.yb + 0.01f, w.yt - 0.01f, -0.5f * t - 0.5f * pane, -0.5f * t + 0.5f * pane);
            wall_box(o, BuildingSlot::Trim, ring.P[e], ring.d[e], ring.nrm[e], w.x0 - 0.08f, w.x1 + 0.08f, w.yb - 0.06f,
                     w.yb, 0.0f, 0.1f);
        }
        if (int(e) == doorEdge) {
            const Hole& dh = holes[e].front();
            wall_box(o, BuildingSlot::Door, ring.P[e], ring.d[e], ring.nrm[e], dh.x0 + 0.01f, dh.x1 - 0.01f, dh.y0,
                     dh.y1 - 0.01f, -0.5f * t - 0.5f * leaf, -0.5f * t + 0.5f * leaf);
        }
    }

    // ---- ground, floor, ceiling and the top of the walls ----
    std::vector<Vec3> at0, atFloor, atCeil, atH, qH;
    for (std::size_t i = 0; i < n; ++i) {
        at0.push_back(ring.P[i]);
        atFloor.push_back(Q[i] + Vec3(0, floorY, 0));
        atCeil.push_back(Q[i] + Vec3(0, yc, 0));
        atH.push_back(ring.P[i] + Vec3(0, H, 0));
        qH.push_back(Q[i] + Vec3(0, H, 0));
    }
    o.cap(BuildingSlot::Wall, at0, up * -1.0f);
    o.cap(BuildingSlot::Wall, atFloor, up);
    o.cap(BuildingSlot::Wall, atCeil, up * -1.0f);

    switch (roofKind) {
        case BuildingRoof::Flat: roof_flat(o, ring, Q, sa, sb, qH, atH, H, p.parapet); break;
        case BuildingRoof::Gabled: roof_gabled(o, rf, H, p.roofOverhang, p.roofPitch, atH); break;
        case BuildingRoof::Shed: roof_shed(o, rf, H, p.roofOverhang, p.roofPitch, atH); break;
        case BuildingRoof::Hipped:
            roof_hipped(o, hip, H, p.roofPitch, std::max(p.roofOverhang, 0.0f) < 1e-6f, atH);
            break;
    }

    // ---- floor slabs (separate closed solids a hand's breadth inside the walls) ----
    if (p.floorSlabs && floors > 1) {
        Ring inner;
        std::vector<Vec3> S;
        if (make_ring(Q, inner) && inset_ring(inner, 0.02f, S)) {
            for (int k = 1; k < floors; ++k) {
                const float y0 = float(k) * fh, y1 = y0 + kFloorSlab;
                std::vector<Vec3> lowP, highP;
                for (const Vec3& s : S) {
                    lowP.push_back(s + Vec3(0, y0, 0));
                    highP.push_back(s + Vec3(0, y1, 0));
                }
                o.cap(BuildingSlot::Wall, highP, up);
                o.cap(BuildingSlot::Wall, lowP, up * -1.0f);
                for (std::size_t i = 0; i < S.size(); ++i) {
                    const std::size_t j = (i + 1) % S.size();
                    o.quad(BuildingSlot::Wall, lowP[i], lowP[j], highP[j], highP[i], inner.nrm[i]);
                }
            }
        } else {
            res.warnings.push_back("the floor slabs were left out: the inside outline is too small to hold them");
        }
    }

    res.mesh = std::move(o.m);
    res.wallHeight = H;
    return res;
}

}  // namespace fa
