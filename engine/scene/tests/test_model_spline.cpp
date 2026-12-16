// The mesh-along-a-spline kernels (model_spline.h): extrusion, repetition, cables and collision pieces.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/scene/model_spline.h"

using namespace fa;

namespace {

SplinePoint pt(float x, float y, float z, SplineMode mode = SplineMode::Corner, float roll = 0.0f, float width = 4.0f) {
    SplinePoint p;
    p.position = {x, y, z};
    p.mode = mode;
    p.roll = roll;
    p.width = width;
    return p;
}
SplineCurve curve_of(const std::vector<SplinePoint>& pts, bool closed = false) {
    return build_spline_curve(pts, closed, SplineSpace::Space3D, Vec3{0, 1, 0});
}
SplineCurve straight(float len = 10.0f) { return curve_of({pt(0, 0, 0), pt(len, 0, 0)}); }
SplineCurve circle(float r, int n = 12) {
    std::vector<SplinePoint> v;
    for (int i = 0; i < n; ++i) {
        const float a = float(i) * 6.2831853f / float(n);
        v.push_back(pt(r * det::cos(a), 0, r * det::sin(a), SplineMode::Smooth));
    }
    return curve_of(v, true);
}

Vec3 vpos(const MeshData& m, std::size_t i) {
    return {m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]};
}
Vec3 vnrm(const MeshData& m, std::size_t i) { return {m.normals[i * 3], m.normals[i * 3 + 1], m.normals[i * 3 + 2]}; }

bool same_bytes(const MeshData& a, const MeshData& b) {
    auto eq = [](const auto& x, const auto& y) {
        return x.size() == y.size() && (x.empty() || std::memcmp(x.data(), y.data(), x.size() * sizeof(x[0])) == 0);
    };
    return eq(a.positions, b.positions) && eq(a.normals, b.normals) && eq(a.uvs, b.uvs) && eq(a.tangents, b.tangents) &&
           eq(a.indices, b.indices);
}

// Finite numbers, unit normals, and every triangle facing the way its corners' normals say.
void check_sane(const MeshData& m, bool facing = true) {
    for (float f : m.positions) REQUIRE(std::isfinite(f));
    for (float f : m.uvs) REQUIRE(std::isfinite(f));
    for (std::size_t v = 0; v < m.vertex_count(); ++v) CHECK(std::fabs(length(vnrm(m, v)) - 1.0f) < 1e-3f);
    if (!facing) return;
    int bad = 0;
    for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) {
        const Vec3 a = vpos(m, m.indices[t]), b = vpos(m, m.indices[t + 1]), c = vpos(m, m.indices[t + 2]);
        const Vec3 g = cross(b - a, c - a);
        if (length(g) < 1e-9f) continue;
        if (dot(g, vnrm(m, m.indices[t]) + vnrm(m, m.indices[t + 1]) + vnrm(m, m.indices[t + 2])) <= 0) ++bad;
    }
    CHECK(bad == 0);
}

double signed_volume(const MeshData& m) {
    double v = 0;
    for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) {
        const Vec3 a = vpos(m, m.indices[t]), b = vpos(m, m.indices[t + 1]), c = vpos(m, m.indices[t + 2]);
        v += double(dot(a, cross(b, c)));
    }
    return v / 6.0;
}

SplineExtrudeOptions ribbon(float half = 2.0f) {
    SplineExtrudeOptions o;
    o.profile = {{-half, 0.0f}, {half, 0.0f}};
    o.sampling = SplineSampling::Fixed;
    o.step = 5.0f;
    return o;
}
SplineExtrudeOptions square() {
    SplineExtrudeOptions o;
    o.profile = {{-0.5f, -0.5f}, {0.5f, -0.5f}, {0.5f, 0.5f}, {-0.5f, 0.5f}};
    o.closedProfile = true;
    o.sampling = SplineSampling::Fixed;
    o.step = 5.0f;
    return o;
}

// A strip along +Z, `len` metres long, 0.2 wide at x = -0.1 and 0.1, with `segs` pieces, lying flat (normal +Y).
MeshData strip_piece(float len, int segs) {
    MeshInput in;
    for (int i = 0; i <= segs; ++i)
        for (int s = 0; s < 2; ++s) {
            const float z = len * float(i) / float(segs);
            in.positions.insert(in.positions.end(), {s ? 0.1f : -0.1f, 0.0f, z});
            in.normals.insert(in.normals.end(), {0.0f, 1.0f, 0.0f});
            in.uvs.insert(in.uvs.end(), {float(s), z});
        }
    for (int i = 0; i < segs; ++i) {
        const std::uint32_t a = std::uint32_t(i * 2);
        in.indices.insert(in.indices.end(), {a, a + 2, a + 1, a + 1, a + 2, a + 3});
    }
    in.hasIndices = true;
    auto r = build_mesh_data(in);
    REQUIRE(r.ok());
    return *r;
}

}  // namespace

TEST_CASE("spline_extrude: a straight ribbon has the expected counts, uvs and faces up") {
    const SplineCurve c = straight();
    auto r = spline_extrude(c, ribbon());
    REQUIRE(r.ok());
    CHECK(r->vertex_count() == 6);  // 3 rings of 2
    CHECK(r->triangle_count() == 4);
    check_sane(*r);
    for (std::size_t v = 0; v < r->vertex_count(); ++v) {
        CHECK(vnrm(*r, v).y > 0.99f);
        CHECK(r->uvs[v * 2 + 1] == doctest::Approx(vpos(*r, v).x));  // v = distance
        CHECK(std::fabs(vpos(*r, v).z) == doctest::Approx(2.0f));
    }
    CHECK(r->uvs[0] == doctest::Approx(0.0f));
    CHECK(r->uvs[2] == doctest::Approx(4.0f));  // u = metres across the profile
    SplineExtrudeOptions o = ribbon();
    o.vScale = 0.5f;
    auto r2 = spline_extrude(c, o);
    REQUIRE(r2.ok());
    CHECK(r2->uvs.back() == doctest::Approx(5.0f));
    o = ribbon();
    o.flipFaces = true;
    auto r3 = spline_extrude(c, o);
    REQUIRE(r3.ok());
    check_sane(*r3);
    CHECK(vnrm(*r3, 0).y < -0.99f);
}

TEST_CASE("spline_extrude: a closed profile with caps is a closed solid of the right volume") {
    SplineExtrudeOptions o = square();
    o.caps = true;
    auto r = spline_extrude(straight(), o);
    REQUIRE(r.ok());
    check_sane(*r);
    CHECK(r->triangle_count() == 2 * 4 * 2 + 4);  // 2 spans of 4 quads, two caps of 2 triangles
    CHECK(signed_volume(*r) == doctest::Approx(10.0).epsilon(1e-3));
    // a clockwise profile is reversed, not inside out
    std::reverse(o.profile.begin(), o.profile.end());
    auto rr = spline_extrude(straight(), o);
    REQUIRE(rr.ok());
    CHECK(signed_volume(*rr) == doctest::Approx(10.0).epsilon(1e-3));
    // without caps the ends are open
    o = square();
    auto open = spline_extrude(straight(), o);
    REQUIRE(open.ok());
    CHECK(open->triangle_count() == 2 * 4 * 2);
    // the corners of the square are hard: 8 vertices per ring (4 corners x 2) + the seam copy of point 0
    CHECK(open->vertex_count() / 3 == 8);
    // caps with an open profile contradict
    SplineExtrudeOptions bad = ribbon();
    bad.caps = true;
    auto e = spline_extrude(straight(), bad);
    CHECK(!e.ok());
}

TEST_CASE("spline_extrude: a circle closes without a gap and v keeps counting") {
    const SplineCurve c = circle(20.0f);
    SplineExtrudeOptions o = ribbon();
    o.sampling = SplineSampling::Adaptive;
    auto r = spline_extrude(c, o);
    REQUIRE(r.ok());
    check_sane(*r);
    const std::size_t n = r->vertex_count();
    for (std::size_t k = 0; k < 2; ++k) CHECK(length(vpos(*r, k) - vpos(*r, n - 2 + k)) < 1e-3f);
    CHECK(r->uvs[n * 2 - 1] == doctest::Approx(float(c.length)).epsilon(1e-5));
    // consecutive v never jump back
    for (std::size_t v = 2; v < n; ++v) CHECK(r->uvs[v * 2 + 1] >= r->uvs[(v - 2) * 2 + 1]);
    // caps are ignored on a loop
    SplineExtrudeOptions s = square();
    s.sampling = SplineSampling::Adaptive;
    s.caps = true;
    auto solid = spline_extrude(c, s);
    REQUIRE(solid.ok());
    SplineExtrudeOptions s2 = s;
    s2.caps = false;
    auto solid2 = spline_extrude(c, s2);
    REQUIRE(solid2.ok());
    CHECK(solid->triangle_count() == solid2->triangle_count());
}

TEST_CASE("spline_extrude: adaptive sampling is finer where the curve bends") {
    const SplineCurve c = curve_of({pt(0, 0, 0, SplineMode::Smooth), pt(30, 0, 0, SplineMode::Smooth),
                                    pt(30, 0, 30, SplineMode::Smooth), pt(60, 0, 30, SplineMode::Smooth)});
    SplineExtrudeOptions o = ribbon();
    o.sampling = SplineSampling::Adaptive;
    o.maxStep = 5.0f;
    o.maxAngleDeg = 4.0f;
    const std::vector<double> fine = spline_extrude_distances(c, o);
    o.maxAngleDeg = 180.0f;
    const std::vector<double> coarse = spline_extrude_distances(c, o);
    REQUIRE(fine.size() > coarse.size());
    CHECK(fine.front() == 0.0);
    CHECK(fine.back() == doctest::Approx(c.length));
    o.maxAngleDeg = 4.0f;
    const float cosLimit = det::cos(radians(4.5f));
    double minGap = 1e9, maxGap = 0;
    for (std::size_t i = 1; i < fine.size(); ++i) {
        const double gap = fine[i] - fine[i - 1];
        minGap = std::min(minGap, gap);
        maxGap = std::max(maxGap, gap);
        CHECK(gap <= 5.0 + 1e-6);
        CHECK(dot(spline_sample(c, fine[i - 1]).tangent, spline_sample(c, fine[i]).tangent) >= cosLimit);
    }
    CHECK(minGap < 4.0);  // somewhere it stepped less than the maximum
}

TEST_CASE("spline_extrude: width scales the profile, roll turns it, range cuts it") {
    const SplineCurve c =
        curve_of({pt(0, 0, 0, SplineMode::Corner, 0, 2.0f), pt(10, 0, 0, SplineMode::Corner, 0, 6.0f)});
    SplineExtrudeOptions o = ribbon(1.0f);
    o.useWidth = true;
    auto r = spline_extrude(c, o);
    REQUIRE(r.ok());
    CHECK(length(vpos(*r, 0) - vpos(*r, 1)) == doctest::Approx(1.0f).epsilon(1e-3));  // width 2 / 4
    CHECK(length(vpos(*r, 4) - vpos(*r, 5)) == doctest::Approx(3.0f).epsilon(1e-3));  // width 6 / 4
    // roll 90: a fin that stood up now stands to the right (+Z)
    SplineExtrudeOptions fin;
    fin.profile = {{0.0f, 0.0f}, {0.0f, 1.0f}};
    fin.sampling = SplineSampling::Fixed;
    fin.step = 10.0f;
    auto flat = spline_extrude(curve_of({pt(0, 0, 0), pt(10, 0, 0)}), fin);
    auto rolled =
        spline_extrude(curve_of({pt(0, 0, 0, SplineMode::Corner, 90), pt(10, 0, 0, SplineMode::Corner, 90)}), fin);
    REQUIRE(flat.ok());
    REQUIRE(rolled.ok());
    CHECK(length(vpos(*flat, 1) - Vec3{0, 1, 0}) < 1e-3f);
    CHECK(length(vpos(*rolled, 1) - Vec3{0, 0, 1}) < 1e-3f);
    // range
    SplineExtrudeOptions ro = ribbon();
    ro.rangeStart = 2.0;
    ro.rangeEnd = 6.0;
    ro.step = 2.0f;
    auto part = spline_extrude(straight(), ro);
    REQUIRE(part.ok());
    CHECK(part->vertex_count() == 6);
    CHECK(vpos(*part, 0).x == doctest::Approx(2.0f));
    CHECK(vpos(*part, 5).x == doctest::Approx(6.0f));
    CHECK(part->uvs[1] == doctest::Approx(2.0f));
}

TEST_CASE("spline_extrude: degenerate input never gives NaN") {
    const SplineCurve none = curve_of({});
    CHECK(!spline_extrude(none, ribbon()).ok());
    CHECK(!spline_extrude(curve_of({pt(1, 2, 3)}), ribbon()).ok());
    CHECK(!spline_extrude(curve_of({pt(1, 2, 3), pt(1, 2, 3)}), ribbon()).ok());
    SplineExtrudeOptions zero = ribbon();
    zero.profile = {{0.0f, 0.0f}, {0.0f, 0.0f}};
    CHECK(!spline_extrude(straight(), zero).ok());
    SplineExtrudeOptions nan = ribbon();
    nan.profile[0].x = std::nanf("");
    CHECK(!spline_extrude(straight(), nan).ok());
    // width 0 collapses the profile, still finite
    SplineExtrudeOptions o = ribbon();
    o.useWidth = true;
    auto r = spline_extrude(
        curve_of({pt(0, 0, 0, SplineMode::Corner, 0, 0.0f), pt(10, 0, 0, SplineMode::Corner, 0, 0.0f)}), o);
    REQUIRE(r.ok());
    check_sane(*r, false);
    // a vertical curve and a tiny range
    auto up = spline_extrude(curve_of({pt(0, 0, 0), pt(0, 10, 0)}), ribbon());
    REQUIRE(up.ok());
    check_sane(*up);
    SplineExtrudeOptions tiny = ribbon();
    tiny.rangeStart = 3.0;
    tiny.rangeEnd = 3.0;
    CHECK(!spline_extrude(straight(), tiny).ok());
    // too many rings: a teaching error, not an allocation
    SplineExtrudeOptions huge = ribbon();
    huge.step = 1e-6f;
    auto e = spline_extrude(straight(), huge);
    REQUIRE(!e.ok());
    CHECK(!e.error().hint.empty());
}

TEST_CASE("spline_extrude: the same input gives the same bytes") {
    const SplineCurve c = circle(15.0f, 7);
    SplineExtrudeOptions o = square();
    o.sampling = SplineSampling::Adaptive;
    o.useWidth = true;
    auto a = spline_extrude(c, o);
    auto b = spline_extrude(c, o);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(same_bytes(*a, *b));
}

TEST_CASE("spline_repeat: stretch fills the range exactly, keep-size leaves a gap") {
    const SplineCurve c = straight(10.4f);
    const MeshData piece = strip_piece(1.0f, 4);
    SplineRepeatOptions o;
    auto stretch = spline_repeat(c, piece, o);
    REQUIRE(stretch.ok());
    CHECK(stretch->vertex_count() == piece.vertex_count() * 10);
    check_sane(*stretch);
    float maxX = 0;
    for (std::size_t v = 0; v < stretch->vertex_count(); ++v) maxX = std::max(maxX, vpos(*stretch, v).x);
    CHECK(maxX == doctest::Approx(10.4f));
    SplineRepeatOptions k = o;
    k.fit = SplineRepeatFit::KeepSize;
    auto keep = spline_repeat(c, piece, k);
    REQUIRE(keep.ok());
    CHECK(keep->vertex_count() == piece.vertex_count() * 10);
    maxX = 0;
    for (std::size_t v = 0; v < keep->vertex_count(); ++v) maxX = std::max(maxX, vpos(*keep, v).x);
    CHECK(maxX == doctest::Approx(10.0f));
    k.centered = true;
    auto cen = spline_repeat(c, piece, k);
    REQUIRE(cen.ok());
    CHECK(vpos(*cen, 0).x == doctest::Approx(0.2f));
    // spacing
    k.centered = false;
    k.spacing = 1.0f;
    auto sp = spline_repeat(c, piece, k);
    REQUIRE(sp.ok());
    CHECK(sp->vertex_count() == piece.vertex_count() * 5);  // (10.4 + 1) / 2
    // too short for one piece
    CHECK(!spline_repeat(straight(0.5f), piece, k).ok());
    // submeshes survive
    CHECK(keep->submeshes.size() == piece.submeshes.size());
    CHECK(keep->indices.size() == piece.indices.size() * 10);
}

TEST_CASE("spline_repeat: bend keeps the pieces on the curve") {
    const SplineCurve c = circle(20.0f, 16);
    const MeshData piece = strip_piece(2.0f, 8);
    SplineRepeatOptions o;
    auto r = spline_repeat(c, piece, o);
    REQUIRE(r.ok());
    check_sane(*r);
    for (std::size_t v = 0; v < r->vertex_count(); v += 3) {
        const double d = std::sqrt(spline_nearest(c, vpos(*r, v)).squaredDistance);
        CHECK(d == doctest::Approx(0.1).epsilon(0.03));  // the strip's lateral offset
    }
    // the normals stay perpendicular to the curve's tangent and point up
    for (std::size_t v = 0; v < r->vertex_count(); ++v) CHECK(vnrm(*r, v).y > 0.99f);
    // UVs are the piece's
    CHECK(r->uvs[3] == piece.uvs[3]);
}

TEST_CASE("spline_repeat: place copies rigidly, jitter is deterministic by seed") {
    const SplineCurve c = circle(20.0f, 16);
    const MeshData piece = strip_piece(1.0f, 2);
    SplineRepeatOptions o;
    o.mode = SplineRepeatMode::Place;
    o.fit = SplineRepeatFit::Stretch;
    o.spacing = 3.0f;
    auto r = spline_repeat(c, piece, o);
    REQUIRE(r.ok());
    const std::size_t pv = piece.vertex_count();
    REQUIRE(r->vertex_count() % pv == 0);
    check_sane(*r);
    for (std::size_t i = 0; i < r->vertex_count() / pv; ++i)
        for (std::size_t v = 1; v < pv; ++v)
            CHECK(length(vpos(*r, i * pv + v) - vpos(*r, i * pv)) ==
                  doctest::Approx(length(vpos(piece, v) - vpos(piece, 0))).epsilon(1e-3));
    o.jitterSide = 0.3f;
    o.jitterYawDeg = 25.0f;
    o.jitterScale = 0.2f;
    o.seed = 7;
    auto a = spline_repeat(c, piece, o);
    auto b = spline_repeat(c, piece, o);
    o.seed = 8;
    auto d = spline_repeat(c, piece, o);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    REQUIRE(d.ok());
    CHECK(same_bytes(*a, *b));
    CHECK(!same_bytes(*a, *d));
    check_sane(*a);
    // yaw and scale contradict bend
    o.mode = SplineRepeatMode::Bend;
    CHECK(!spline_repeat(c, piece, o).ok());
    // a flat piece has no length along Y
    SplineRepeatOptions y;
    y.axis = SplineAxis::Y;
    CHECK(!spline_repeat(c, piece, y).ok());
}

TEST_CASE("spline_cable: the lowest point is the sag below the chord") {
    const SplineCurve c = straight(10.0f);
    for (SplineCableShape shape : {SplineCableShape::Catenary, SplineCableShape::Parabola}) {
        const Vec3 mid = spline_cable_point({0, 0, 0}, {10, 0, 0}, 1.0f, shape, {0, -1, 0}, 0.5f);
        CHECK(mid.y == doctest::Approx(-1.0f).epsilon(1e-4));
        CHECK(mid.x == doctest::Approx(5.0f));
        CHECK(length(spline_cable_point({0, 0, 0}, {10, 0, 0}, 1.0f, shape, {0, -1, 0}, 0.0f)) < 1e-6f);
        CHECK(length(spline_cable_point({0, 0, 0}, {10, 0, 0}, 1.0f, shape, {0, -1, 0}, 1.0f) - Vec3{10, 0, 0}) <
              1e-5f);
    }
    // the catenary is flatter near the anchors than the parabola's chord line is deep at a quarter
    SplineCableOptions o;
    o.sag = 1.0f;
    o.sides = 8;
    o.segments = 10;
    o.radius = 0.05f;
    auto r = spline_cable(c, o);
    REQUIRE(r.ok());
    check_sane(*r);
    CHECK(r->vertex_count() == 9 * 11);
    float minY = 1e9f;
    for (std::size_t v = 0; v < r->vertex_count(); ++v) minY = std::min(minY, vpos(*r, v).y);
    CHECK(minY == doctest::Approx(-1.05f).epsilon(0.01));
    // ratio, every N metres, control points
    SplineCableOptions ratio = o;
    ratio.sagIsRatio = true;
    ratio.sag = 0.1f;
    auto rr = spline_cable(c, ratio);
    REQUIRE(rr.ok());
    CHECK(same_bytes(*r, *rr));
    SplineCableOptions every = o;
    every.everyMetres = 2.5f;
    auto e = spline_cable(c, every);
    REQUIRE(e.ok());
    CHECK(e->vertex_count() == 4 * 9 * 11);
    const SplineCurve three = curve_of({pt(0, 0, 0), pt(10, 0, 0), pt(10, 0, 10)});
    auto t = spline_cable(three, o);
    REQUIRE(t.ok());
    CHECK(t->vertex_count() == 2 * 9 * 11);
    SplineCableOptions caps = o;
    caps.endCaps = true;
    auto cc = spline_cable(c, caps);
    REQUIRE(cc.ok());
    check_sane(*cc);
    CHECK(cc->vertex_count() == 9 * 11 + 2 * 9);
    // errors and zero sag
    SplineCableOptions bad = o;
    bad.radius = 0.0f;
    CHECK(!spline_cable(c, bad).ok());
    bad = o;
    bad.sides = 2;
    CHECK(!spline_cable(c, bad).ok());
    SplineCableOptions taut = o;
    taut.sag = 0.0f;
    auto tr = spline_cable(c, taut);
    REQUIRE(tr.ok());
    check_sane(*tr);
    CHECK(!spline_cable(curve_of({}), o).ok());
    CHECK(same_bytes(*spline_cable(c, o), *r));
}

TEST_CASE("spline_collision_pieces: convex pieces cover the mesh") {
    const SplineCurve c = straight(20.0f);
    SplineExtrudeOptions eo = square();
    eo.step = 2.0f;
    eo.caps = true;
    auto mesh = spline_extrude(c, eo);
    REQUIRE(mesh.ok());
    for (SplineCollisionShape shape : {SplineCollisionShape::Hull, SplineCollisionShape::Box}) {
        SplineCollisionOptions o;
        o.maxLength = 5.0;
        o.shape = shape;
        auto pieces = spline_collision_pieces(c, *mesh, o);
        REQUIRE(pieces.ok());
        REQUIRE(pieces->size() == 4);
        for (std::size_t i = 1; i < pieces->size(); ++i) CHECK((*pieces)[i].start > (*pieces)[i - 1].start);
        int outside = 0;
        for (std::size_t v = 0; v < mesh->vertex_count(); ++v) {
            bool inside = false;
            for (const SplineCollisionPiece& p : *pieces) {
                bool in = true;
                for (std::size_t t = 0; t + 2 < p.hull.indices.size(); t += 3) {
                    const Vec3 a = p.hull.points[p.hull.indices[t]], b = p.hull.points[p.hull.indices[t + 1]],
                               d = p.hull.points[p.hull.indices[t + 2]];
                    const Vec3 n = normalize(cross(b - a, d - a));
                    if (dot(n, vpos(*mesh, v) - a) > 1e-3f) in = false;
                }
                if (in) inside = true;
            }
            if (!inside) ++outside;
        }
        CHECK(outside == 0);
    }
    SplineCollisionOptions bad;
    bad.maxLength = 0.0;
    CHECK(!spline_collision_pieces(c, *mesh, bad).ok());
    // a flat ribbon (no hull) falls back to a box
    auto flat = spline_extrude(c, ribbon());
    REQUIRE(flat.ok());
    SplineCollisionOptions fo;
    fo.maxLength = 10.0;
    auto fp = spline_collision_pieces(c, *flat, fo);
    REQUIRE(fp.ok());
    CHECK(fp->size() == 2);
    CHECK((*fp)[0].hull.points.size() == 8);
}

TEST_CASE("spline_collision_pieces: a hairpin is cut by the curve's distance, not by what is nearby") {
    // Two legs one metre apart joined by a corner turn; a ribbon four metres wide, so each leg's mesh reaches over the other leg's curve.
    const SplineCurve c = curve_of({pt(0, 0, 0), pt(20, 0, 0), pt(20, 0, 1), pt(0, 0, 1)});
    SplineExtrudeOptions eo = ribbon(2.0f);
    eo.step = 1.0f;
    std::vector<double> dist;
    auto mesh = spline_extrude(c, eo, &dist);
    REQUIRE(mesh.ok());
    REQUIRE(dist.size() == mesh->vertex_count());
    CHECK(dist.front() == 0.0);
    CHECK(dist.back() == doctest::Approx(c.length));
    SplineCollisionOptions o;
    o.maxLength = 5.0;
    // wrong-size distances are refused with a message
    CHECK(!spline_collision_pieces(c, *mesh, o, std::vector<double>(3, 0.0)).ok());
    auto pieces = spline_collision_pieces(c, *mesh, o, dist);
    REQUIRE(pieces.ok());
    REQUIRE(pieces->size() >= 8);
    int firstLeg = 0;
    for (const SplineCollisionPiece& p : *pieces) {
        if (p.end > 15.0) continue;  // the pieces well inside the first leg
        ++firstLeg;
        float xmin = 1e9f, xmax = -1e9f, zmin = 1e9f, zmax = -1e9f;
        for (const Vec3& v : p.hull.points) {
            xmin = std::min(xmin, v.x);
            xmax = std::max(xmax, v.x);
            zmin = std::min(zmin, v.z);
            zmax = std::max(zmax, v.z);
        }
        // only this stretch of the first leg (rings are one metre apart), and the whole width of the ribbon
        CHECK(xmin >= float(p.start) - 1.01f);
        CHECK(xmax <= float(p.end) + 1.01f);
        CHECK(zmin == doctest::Approx(-2.0f).epsilon(0.01));
        CHECK(zmax == doctest::Approx(2.0f).epsilon(0.01));
    }
    CHECK(firstLeg >= 3);
    // a cap vertex has the distance of its end ring; a mesh with caps still has one distance per vertex
    SplineExtrudeOptions solid = square();
    solid.step = 2.0f;
    solid.caps = true;
    std::vector<double> d2;
    auto m2 = spline_extrude(straight(20.0f), solid, &d2);
    REQUIRE(m2.ok());
    CHECK(d2.size() == m2->vertex_count());
    // repeat: Place gives one distance per instance's spot, and the size matches
    std::vector<double> d3;
    SplineRepeatOptions ro;
    ro.mode = SplineRepeatMode::Place;
    ro.spacing = 2.0f;
    auto rep = spline_repeat(straight(10.0f), strip_piece(1.0f, 2), ro, &d3);
    REQUIRE(rep.ok());
    CHECK(d3.size() == rep->vertex_count());
    CHECK(d3.front() <= d3.back());
}

TEST_CASE("spline_extrude: fixed sampling compares the rings (spans + 1) with the limit") {
    // A ribbon has two vertices per ring, so 524288 rings are the most: 524288 spans make 524289 rings, one too many.
    SplineExtrudeOptions o = ribbon();
    o.step = 1.0f;
    auto r = spline_extrude(straight(524288.0f), o);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("rings") != std::string::npos);
    CHECK(!r.error().hint.empty());
}

TEST_CASE("spline_extrude: the rings depend on the curve and the sampling, never on the profile") {
    const SplineCurve c = curve_of({pt(0, 0, 0, SplineMode::Smooth), pt(30, 0, 0, SplineMode::Smooth),
                                    pt(30, 0, 30, SplineMode::Smooth), pt(60, 0, 30, SplineMode::Smooth)});
    SplineExtrudeOptions a = ribbon(2.0f);
    a.sampling = SplineSampling::Adaptive;
    a.maxStep = 5.0f;
    a.maxAngleDeg = 6.0f;
    SplineExtrudeOptions b = square();
    b.sampling = SplineSampling::Adaptive;
    b.maxStep = 5.0f;
    b.maxAngleDeg = 6.0f;
    b.useWidth = true;  // even the width does not move them
    CHECK(spline_extrude_distances(c, a) == spline_extrude_distances(c, b));
    // the same rings in the mesh: the v of the first vertex of each ring
    auto ma = spline_extrude(c, a);
    auto mb = spline_extrude(c, b);
    REQUIRE(ma.ok());
    REQUIRE(mb.ok());
    const std::vector<double> rings = spline_extrude_distances(c, a);
    CHECK(ma->vertex_count() / 2 == rings.size());
    CHECK(ma->uvs.size() == ma->vertex_count() * 2);
    CHECK(ma->uvs[(ma->vertex_count() - 1) * 2 + 1] == doctest::Approx(float(rings.back())).epsilon(1e-5));
    CHECK(mb->uvs[1] == doctest::Approx(0.0f));
}

// ---- kernel options that had no test of their own ----------------------------------------------------------------------------------------

namespace {

// strip_piece turned so that its direction of travel is `axis`, its up the next axis and its side the one after (the order the
// kernel reads them): the same strip, so every kernel result must be the same bytes as for the Z one.
MeshData strip_along(SplineAxis axis, float len, int segs) {
    MeshData m = strip_piece(len, segs);
    const std::size_t ia = std::size_t(axis), iu = (ia + 2) % 3, is = (ia + 1) % 3;
    auto turn = [&](std::vector<float>& a, std::size_t stride) {
        for (std::size_t v = 0; v < a.size() / stride; ++v) {
            float* q = &a[v * stride];
            const float side = q[0], up = q[1], along = q[2];
            q[ia] = along;
            q[iu] = up;
            q[is] = side;
        }
    };
    turn(m.positions, 3);
    turn(m.normals, 3);
    turn(m.tangents, 4);
    return m;
}

// The warnings of category "spline" logged while it lives.
struct SplineWarnings {
    std::shared_ptr<std::pair<std::mutex, std::vector<std::string>>> lines =
        std::make_shared<std::pair<std::mutex, std::vector<std::string>>>();
    int sink = 0;
    SplineWarnings() {
        auto l = lines;
        sink = add_log_sink([l](const LogEntry& e) {
            if (e.level != LogLevel::Warn || e.category != "spline") return;
            std::lock_guard<std::mutex> lk(l->first);
            l->second.push_back(e.message);
        });
    }
    ~SplineWarnings() { remove_log_sink(sink); }
    std::size_t count() const {
        std::lock_guard<std::mutex> lk(lines->first);
        return lines->second.size();
    }
};

}  // namespace

TEST_CASE("spline_repeat: a piece long in X or in Y gives the bytes of the same piece long in Z") {
    const SplineCurve c = circle(20.0f, 16);
    const MeshData z = strip_piece(2.0f, 8);
    for (SplineRepeatMode mode : {SplineRepeatMode::Bend, SplineRepeatMode::Place})
        for (SplineAxis axis : {SplineAxis::X, SplineAxis::Y}) {
            SplineRepeatOptions o;
            o.mode = mode;
            o.spacing = mode == SplineRepeatMode::Place ? 3.0f : 0.0f;
            auto reference = spline_repeat(c, z, o);
            o.axis = axis;
            auto turned = spline_repeat(c, strip_along(axis, 2.0f, 8), o);
            REQUIRE(reference.ok());
            REQUIRE(turned.ok());
            CHECK(same_bytes(*reference, *turned));
            check_sane(*turned);
            for (std::size_t v = 0; v < turned->vertex_count(); ++v) CHECK(vnrm(*turned, v).y > 0.99f);
        }
    // a flat piece has no length along Y
    SplineRepeatOptions y;
    y.axis = SplineAxis::Y;
    CHECK(!spline_repeat(c, z, y).ok());  // the strip lies flat: no length along Y
}

TEST_CASE("spline_repeat: a NaN in any axis of the piece is an error, never a NaN in the mesh") {
    const SplineCurve c = circle(20.0f, 16);
    for (SplineAxis axis : {SplineAxis::X, SplineAxis::Y, SplineAxis::Z})
        for (std::size_t comp = 0; comp < 3; ++comp) {
            MeshData piece = strip_along(axis, 2.0f, 4);
            piece.positions[7 * 3 + comp] = std::nanf("");
            SplineRepeatOptions o;
            o.axis = axis;
            auto r = spline_repeat(c, piece, o);
            INFO("axis " << int(axis) << " component " << comp);
            REQUIRE(!r.ok());
            CHECK(!r.error().hint.empty());
        }
    MeshData inf = strip_piece(2.0f, 4);
    inf.positions[4] = INFINITY;
    CHECK(!spline_repeat(c, inf, SplineRepeatOptions{}).ok());
}

TEST_CASE("spline_extrude: hardPoints and creaseDeg decide which corners have two normals") {
    // a straight run of 3 rings (step 5 on 10 m): count the vertices of one ring
    auto ring_vertices = [](const SplineExtrudeOptions& o) {
        auto r = spline_extrude(straight(), o);
        REQUIRE(r.ok());
        CHECK(r->vertex_count() % 3 == 0);
        return r->vertex_count() / 3;
    };
    SplineExtrudeOptions o = square();
    o.creaseDeg = 180.0f;  // no corner turns by more than that: all smooth
    CHECK(ring_vertices(o) == 5);
    o.hardPoints = {2};
    CHECK(ring_vertices(o) == 6);
    o.hardPoints = {1, 2, 3};
    CHECK(ring_vertices(o) == 8);
    o.hardPoints = {0};  // the seam of a closed profile is one vertex either way
    CHECK(ring_vertices(o) == 5);
    o.hardPoints = {7, -1};  // out of range: ignored
    CHECK(ring_vertices(o) == 5);
    o.hardPoints.clear();
    o.creaseDeg = 0.0f;  // every turn is hard
    CHECK(ring_vertices(o) == 8);
    o.creaseDeg = 91.0f;  // the corners of a square turn by 90 degrees: smooth
    CHECK(ring_vertices(o) == 5);
    o.creaseDeg = 89.0f;
    CHECK(ring_vertices(o) == 8);
    // smooth corner = one diagonal normal, hard corner = a normal along each wall
    o.creaseDeg = 180.0f;
    auto smooth = spline_extrude(straight(), o);
    REQUIRE(smooth.ok());
    check_sane(*smooth);
    CHECK(std::fabs(vnrm(*smooth, 1).x) < 1e-4f);
    CHECK(std::fabs(vnrm(*smooth, 1).y) == doctest::Approx(0.7071f).epsilon(1e-3));
    CHECK(std::fabs(vnrm(*smooth, 1).z) == doctest::Approx(0.7071f).epsilon(1e-3));
    o.creaseDeg = 0.0f;
    auto hard = spline_extrude(straight(), o);
    REQUIRE(hard.ok());
    check_sane(*hard);
    for (std::size_t v = 0; v < hard->vertex_count(); ++v) {
        const Vec3 n = vnrm(*hard, v);
        CHECK(std::max(std::fabs(n.y), std::fabs(n.z)) == doctest::Approx(1.0f).epsilon(1e-4));
    }
    // an open profile: the corner between two edges follows the same rule, its ends need no entry
    SplineExtrudeOptions open = ribbon();
    open.profile = {{-1.0f, 0.0f}, {0.0f, 0.5f}, {1.0f, 0.0f}};
    open.creaseDeg = 180.0f;
    CHECK(ring_vertices(open) == 3);
    open.hardPoints = {1, 0, 2};
    CHECK(ring_vertices(open) == 4);
}

TEST_CASE("spline_extrude: useWidth scales x only, by width / referenceWidth, and referenceWidth must be positive") {
    const SplineCurve c =
        curve_of({pt(0, 0, 0, SplineMode::Corner, 0, 8.0f), pt(10, 0, 0, SplineMode::Corner, 0, 8.0f)});
    SplineExtrudeOptions o = ribbon();
    o.profile = {{-1.0f, 0.0f}, {1.0f, 0.5f}};
    auto plain = spline_extrude(c, o);
    REQUIRE(plain.ok());
    o.useWidth = true;
    o.referenceWidth = 4.0f;
    auto wide = spline_extrude(c, o);
    REQUIRE(wide.ok());
    o.referenceWidth = 8.0f;
    auto same = spline_extrude(c, o);
    REQUIRE(same.ok());
    CHECK(same_bytes(*plain, *same));  // width 8 / reference 8 = 1
    // the profile x doubled: the distance across the ring, with y (up) kept
    auto across = [](const MeshData& m) { return length(vpos(m, 1) - vpos(m, 0)); };
    CHECK(across(*wide) == doctest::Approx(std::sqrt(4.0f * 4.0f + 0.25f)).epsilon(1e-3));
    CHECK(across(*plain) == doctest::Approx(std::sqrt(2.0f * 2.0f + 0.25f)).epsilon(1e-3));
    o.referenceWidth = 0.0f;
    CHECK(!spline_extrude(c, o).ok());
    o.useWidth = false;  // an unused reference is not checked
    CHECK(spline_extrude(c, o).ok());
}

TEST_CASE("spline_extrude: flipFaces turns every triangle and normal of a closed solid, caps included") {
    SplineExtrudeOptions o = square();
    o.caps = true;
    auto a = spline_extrude(straight(), o);
    o.flipFaces = true;
    auto b = spline_extrude(straight(), o);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    check_sane(*a);
    check_sane(*b);
    CHECK(a->vertex_count() == b->vertex_count());
    CHECK(a->triangle_count() == b->triangle_count());
    CHECK(signed_volume(*a) == doctest::Approx(10.0).epsilon(1e-3));
    CHECK(signed_volume(*b) == doctest::Approx(-10.0).epsilon(1e-3));
    for (std::size_t v = 0; v < a->vertex_count(); ++v) {
        CHECK(length(vpos(*a, v) - vpos(*b, v)) < 1e-6f);
        CHECK(length(vnrm(*a, v) + vnrm(*b, v)) < 1e-4f);
    }
}

TEST_CASE("spline_cable: the hang on a slanted chord is dropped along gravity, so its lowest point is off the middle") {
    const Vec3 a{0, 0, 0}, b{10, 5, 0};
    const Vec3 down{0, -1, 0};
    for (SplineCableShape shape : {SplineCableShape::Catenary, SplineCableShape::Parabola}) {
        // the anchors are exact, the middle hangs `sag` below the chord's middle
        CHECK(length(spline_cable_point(a, b, 4.0f, shape, down, 0.0f) - a) < 1e-5f);
        CHECK(length(spline_cable_point(a, b, 4.0f, shape, down, 1.0f) - b) < 1e-5f);
        CHECK(length(spline_cable_point(a, b, 4.0f, shape, down, 0.5f) - Vec3{5.0f, 2.5f - 4.0f, 0.0f}) < 1e-4f);
        // symmetric about the middle of the chord, measured along gravity
        for (float s : {0.1f, 0.25f, 0.4f}) {
            const Vec3 p = spline_cable_point(a, b, 4.0f, shape, down, s) - (a + (b - a) * s);
            const Vec3 q = spline_cable_point(a, b, 4.0f, shape, down, 1.0f - s) - (a + (b - a) * (1.0f - s));
            CHECK(length(p - q) < 1e-4f);
            CHECK(p.y < 0.0f);
            CHECK(std::fabs(p.x) < 1e-5f);
        }
        // the lowest point in world Y is where the chord's rise balances the drop: before the middle
        float bestS = 0.0f, bestY = 1e9f;
        for (int i = 0; i <= 1000; ++i) {
            const float s = float(i) / 1000.0f;
            const float y = spline_cable_point(a, b, 4.0f, shape, down, s).y;
            if (y < bestY) bestY = y, bestS = s;
        }
        CHECK(bestS > 0.2f);
        CHECK(bestS < 0.45f);
        CHECK(bestY < spline_cable_point(a, b, 4.0f, shape, down, 0.5f).y - 0.1f);
    }
    // a parabola drops 4 s (1 - s) of the sag; a catenary of the same sag is slacker near the anchors
    const float quarterPara =
        (spline_cable_point(a, b, 4.0f, SplineCableShape::Parabola, down, 0.25f) - (a + (b - a) * 0.25f)).y;
    const float quarterCat =
        (spline_cable_point(a, b, 4.0f, SplineCableShape::Catenary, down, 0.25f) - (a + (b - a) * 0.25f)).y;
    CHECK(quarterPara == doctest::Approx(-3.0f).epsilon(1e-4));
    CHECK(quarterCat > -4.0f);
    CHECK(quarterCat < -2.0f);
    CHECK(std::fabs(quarterCat - quarterPara) > 0.05f);
    // a slanted gravity drops along it: the offset from the chord is the gravity's direction, `sag` long, at the middle
    const Vec3 g = normalize(Vec3{1.0f, -1.0f, 0.0f});
    const Vec3 mid = spline_cable_point({0, 0, 0}, {10, 0, 0}, 2.0f, SplineCableShape::Catenary, g, 0.5f);
    CHECK(length(mid - (Vec3{5, 0, 0} + g * 2.0f)) < 1e-4f);
    // a zero gravity falls back to -Y, a negative sag to no sag
    CHECK(length(spline_cable_point(a, b, 4.0f, SplineCableShape::Catenary, {0, 0, 0}, 0.5f) -
                 spline_cable_point(a, b, 4.0f, SplineCableShape::Catenary, down, 0.5f)) < 1e-6f);
    CHECK(length(spline_cable_point(a, b, -1.0f, SplineCableShape::Catenary, down, 0.5f) - Vec3{5.0f, 2.5f, 0.0f}) <
          1e-5f);
    // the mesh of a slanted cable: finite, and its lowest vertex is below the lower anchor by less than the sag
    const SplineCurve slanted = curve_of({pt(0, 0, 0), pt(10, 5, 0)});
    SplineCableOptions co;
    co.sag = 4.0f;
    co.radius = 0.05f;
    co.segments = 40;
    auto mesh = spline_cable(slanted, co);
    REQUIRE(mesh.ok());
    check_sane(*mesh);
    float minY = 1e9f;
    for (std::size_t v = 0; v < mesh->vertex_count(); ++v) minY = std::min(minY, vpos(*mesh, v).y);
    CHECK(minY < -0.5f);
    CHECK(minY > -4.0f);
}

TEST_CASE(
    "spline_extrude: a cap that the outline does not enclose exactly warns, a concave one that is whole does not") {
    auto capped = [](const std::vector<Vec2>& profile) {
        SplineExtrudeOptions o = square();
        o.profile = profile;
        o.caps = true;
        return o;
    };
    // an L (concave), a profile with a point in the middle of a straight edge, and a comb (many reflex corners): all filled whole
    const std::vector<std::vector<Vec2>> whole = {{{0, 0}, {2, 0}, {2, 1}, {1, 1}, {1, 2}, {0, 2}},
                                                  {{0, 0}, {1, 0}, {2, 0}, {2, 2}, {0, 2}},
                                                  {{0, 0},
                                                   {6, 0},
                                                   {6, 3},
                                                   {5, 3},
                                                   {5, 1},
                                                   {4, 1},
                                                   {4, 3},
                                                   {3, 3},
                                                   {3, 1},
                                                   {2, 1},
                                                   {2, 3},
                                                   {1, 3},
                                                   {1, 1},
                                                   {0, 1}}};
    for (const auto& profile : whole) {
        SplineWarnings w;
        auto r = spline_extrude(straight(), capped(profile));
        REQUIRE(r.ok());
        check_sane(*r, false);
        CHECK(w.count() == 0);
    }
    // a bow tie crosses itself: the caps cannot match the outline. The mesh is still built (finite), and the log says why
    SplineWarnings w;
    auto bow = spline_extrude(straight(), capped({{0, 0}, {2, 2}, {2, 0}, {0, 2}}));
    REQUIRE(bow.ok());
    check_sane(*bow, false);
    CHECK(w.count() == 1);
    // without caps the profile is not triangulated: no warning
    SplineExtrudeOptions nocaps = capped({{0, 0}, {2, 2}, {2, 0}, {0, 2}});
    nocaps.caps = false;
    auto rr = spline_extrude(straight(), nocaps);
    REQUIRE(rr.ok());
    CHECK(w.count() == 1);
}
