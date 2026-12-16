// Meshes along a spline (model_spline.h): spline_extrude, spline_repeat, spline_cable and the collision pieces. No std::sin/cos/exp here
// (the determinism scan): angles go through fa::det and the catenary through det::f64::cosh.
#include "fa/scene/model_spline.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <map>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/scene/model_kernel.h"

namespace fa {

namespace {

constexpr double kTwoPi = 6.283185307179586;

bool finite(float v) { return std::isfinite(v); }
bool finite3(Vec3 v) { return finite(v.x) && finite(v.y) && finite(v.z); }

Vec3 unit_or(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return (l > 1e-12f && finite(l)) ? v * (1.0f / l) : fallback;
}

// splitmix64 over (seed, instance, channel): a number in [-1, 1], the same on every machine.
float jitter_unit(std::uint32_t seed, std::uint64_t index, std::uint32_t channel) {
    std::uint64_t z = (std::uint64_t(seed) << 32) ^ (index * 0x9E3779B97F4A7C15ull) ^
                      (std::uint64_t(channel) * 0xD1B54A32D192ED03ull);
    z += 0x9E3779B97F4A7C15ull;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    z ^= z >> 31;
    return float(double(z >> 40) / double(1ull << 24)) * 2.0f - 1.0f;  // 24 bits: exact in float
}

Result<MeshData> finish(std::vector<float>&& positions, std::vector<float>&& normals, std::vector<float>&& uvs,
                        std::vector<float>&& tangents, std::vector<float>&& colors,
                        std::vector<std::uint32_t>&& indices, std::vector<MeshSubmesh>&& submeshes) {
    MeshInput in;
    in.positions = std::move(positions);
    in.normals = std::move(normals);
    in.uvs = std::move(uvs);
    in.tangents = std::move(tangents);
    in.colors = std::move(colors);
    in.indices = std::move(indices);
    in.hasIndices = true;
    in.submeshes = std::move(submeshes);
    return build_mesh_data(in);
}

void push3(std::vector<float>& v, Vec3 p) {
    v.push_back(p.x);
    v.push_back(p.y);
    v.push_back(p.z);
}

Error no_length_error() {
    return make_error("the spline has no length: it needs at least 2 points that are not in the same place",
                      "Add points to the Spline (spline.add_point) or move them apart.");
}

// The stretch of the curve a range option selects, clamped; false when it is shorter than 1 micrometre.
bool resolve_range(const SplineCurve& curve, double start, double end, double& d0, double& d1) {
    const double len = curve.length;
    d0 = std::isfinite(start) ? std::clamp(start, 0.0, len) : 0.0;
    d1 = (std::isfinite(end) && end >= 0.0) ? std::clamp(end, 0.0, len) : len;
    return d1 - d0 > 1e-6;
}

// ---- extrude -------------------------------------------------------------------------------------------------------------------------

struct ProfileVertex {
    Vec2 pos;
    Vec2 nrm;
    float u = 0.0f;  // metres along the profile
};

struct Profile {
    std::vector<Vec2> pts;  // closed: counter-clockwise
    std::vector<ProfileVertex> verts;
    std::vector<std::uint32_t> inV, outV;  // per unrolled point 0..E: the vertex edge i-1 ends at / edge i starts from
    std::size_t edges = 0;
    bool closed = false;
};

Vec2 edge_dir(Vec2 a, Vec2 b) {
    const Vec2 d = b - a;
    const float l = length(d);
    return l > 1e-9f ? Vec2{d.x / l, d.y / l} : Vec2{1.0f, 0.0f};
}

Result<Profile> prepare_profile(const SplineExtrudeOptions& o) {
    if (o.profile.size() > kSplineExtrudeMaxProfile)
        return make_error(std::format("the profile has {} points, more than the {} allowed", o.profile.size(),
                                      kSplineExtrudeMaxProfile),
                          "Use a simpler cross-section.");
    for (std::size_t i = 0; i < o.profile.size(); ++i)
        if (!finite(o.profile[i].x) || !finite(o.profile[i].y))
            return make_error(std::format("profile point {} is NaN or infinite", i),
                              "Give every profile point two finite numbers in metres.");
    Profile pr;
    pr.closed = o.closedProfile;
    std::vector<int> orig;
    for (std::size_t i = 0; i < o.profile.size(); ++i)
        if (pr.pts.empty() || length(o.profile[i] - pr.pts.back()) > 1e-6f) {
            pr.pts.push_back(o.profile[i]);
            orig.push_back(int(i));
        }
    if (pr.closed && pr.pts.size() > 1 && length(pr.pts.front() - pr.pts.back()) <= 1e-6f) {
        pr.pts.pop_back();
        orig.pop_back();
    }
    const std::size_t minPts = pr.closed ? 3 : 2;
    if (pr.pts.size() < minPts)
        return make_error(std::format("the profile has {} distinct points; a {} profile needs at least {}",
                                      pr.pts.size(), pr.closed ? "closed" : "open", minPts),
                          "Give `profile` more points that are apart, e.g. [[-2,0],[2,0]] for a flat road.");
    if (pr.closed) {
        double area = 0;
        for (std::size_t i = 0; i < pr.pts.size(); ++i) {
            const Vec2 a = pr.pts[i], b = pr.pts[(i + 1) % pr.pts.size()];
            area += double(a.x) * b.y - double(b.x) * a.y;
        }
        if (area < 0) {
            std::reverse(pr.pts.begin(), pr.pts.end());
            std::reverse(orig.begin(), orig.end());
        }
    }
    const std::size_t n = pr.pts.size();
    pr.edges = pr.closed ? n : n - 1;
    const std::size_t E = pr.edges;
    const float cosCrease = det::cos(radians(std::clamp(o.creaseDeg, 0.0f, 180.0f)));
    // the 2D normal of edge k: closed = outward of a counter-clockwise outline, open = the left of the direction
    auto edge_normal = [&](std::size_t k) {
        const Vec2 d = edge_dir(pr.pts[k % n], pr.pts[(k + 1) % n]);
        return pr.closed ? Vec2{d.y, -d.x} : Vec2{-d.y, d.x};
    };
    std::vector<float> cum(E + 1, 0.0f);
    for (std::size_t k = 0; k < E; ++k) cum[k + 1] = cum[k] + length(pr.pts[(k + 1) % n] - pr.pts[k]);
    pr.inV.assign(E + 1, 0);
    pr.outV.assign(E + 1, 0);
    for (std::size_t i = 0; i <= E; ++i) {
        const bool hasGeoPrev = i > 0, hasGeoNext = i < E;
        const bool hasNormPrev = hasGeoPrev || pr.closed, hasNormNext = hasGeoNext || pr.closed;
        const std::size_t pe = hasGeoPrev ? i - 1 : E - 1, ne = hasGeoNext ? i : 0;
        bool hard = false;
        if (hasNormPrev && hasNormNext) {
            const std::size_t pt = i % n;
            for (int h : o.hardPoints)
                if (h == orig[pt]) hard = true;
            const Vec2 d0 = edge_dir(pr.pts[pe % n], pr.pts[(pe + 1) % n]);
            const Vec2 d1 = edge_dir(pr.pts[ne % n], pr.pts[(ne + 1) % n]);
            if (dot(d0, d1) < cosCrease) hard = true;
        }
        auto make = [&](Vec2 nrm) {
            ProfileVertex v;
            v.pos = pr.pts[i % n];
            v.nrm = nrm;
            v.u = cum[i];
            pr.verts.push_back(v);
            return std::uint32_t(pr.verts.size() - 1);
        };
        if (hard && hasGeoPrev && hasGeoNext) {
            pr.inV[i] = make(edge_normal(pe));
            pr.outV[i] = make(edge_normal(ne));
        } else if (hard || !(hasNormPrev && hasNormNext)) {
            pr.inV[i] = pr.outV[i] = make(hasGeoPrev ? edge_normal(pe) : edge_normal(ne));
        } else {
            const Vec2 s = edge_normal(pe) + edge_normal(ne);
            const float l = length(s);
            pr.inV[i] = pr.outV[i] = make(l > 1e-6f ? Vec2{s.x / l, s.y / l} : edge_normal(ne));
        }
    }
    return pr;
}

// The distances of the rings. Fails (empty optional is not used: `tooMany` set) when more than `maxRings` would be needed.
std::vector<double> ring_distances(const SplineCurve& curve, const SplineExtrudeOptions& o, double d0, double d1,
                                   std::size_t maxRings, bool& tooMany) {
    std::vector<double> out;
    tooMany = false;
    const double span = d1 - d0;
    if (o.sampling == SplineSampling::Fixed) {
        const double n = std::ceil(span / double(o.step));
        if (!(n + 1.0 <= double(maxRings))) {  // n spans make n + 1 rings
            tooMany = true;
            return out;
        }
        const std::size_t cnt = std::max<std::size_t>(1, std::size_t(n));
        for (std::size_t i = 0; i <= cnt; ++i) out.push_back(i == cnt ? d1 : d0 + span * double(i) / double(cnt));
        return out;
    }
    const float cosMax = det::cos(radians(std::clamp(o.maxAngleDeg, 0.01f, 180.0f)));
    double d = d0;
    out.push_back(d);
    while (d < d1 - 1e-9) {
        double h = std::min(double(o.maxStep), d1 - d);
        const Vec3 t0 = spline_sample(curve, d).tangent;
        for (int iter = 0; iter < 14 && h > 1e-3; ++iter) {
            const Vec3 t1 = spline_sample(curve, d + h).tangent;
            const Vec3 tm = spline_sample(curve, d + h * 0.5).tangent;
            if (dot(t0, t1) >= cosMax && dot(t0, tm) >= cosMax && dot(tm, t1) >= cosMax) break;
            h *= 0.5;
        }
        double nd = d + h;
        if (d1 - nd < 0.1 * h) nd = d1;
        out.push_back(nd);
        d = nd;
        if (out.size() > maxRings) {
            tooMany = true;
            out.clear();
            return out;
        }
    }
    return out;
}

Result<void> check_extrude_options(const SplineCurve& curve, const SplineExtrudeOptions& o) {
    if (curve.table.empty() || !(curve.length > 0.0)) return no_length_error();
    if (o.caps && !o.closedProfile)
        return make_error(
            "caps need a closed profile: `caps` is true but `closedProfile` is false",
            "Set closedProfile to true (the profile is then a solid outline), or turn caps off for a ribbon.");
    if (o.sampling == SplineSampling::Fixed) {
        if (!(o.step > 0.0f) || !finite(o.step))
            return make_error(std::format("`step` is {}, it must be a positive number of metres", o.step),
                              "Use e.g. 1.");
    } else {
        if (!(o.maxStep > 0.0f) || !finite(o.maxStep))
            return make_error(std::format("`maxStep` is {}, it must be a positive number of metres", o.maxStep),
                              "Use e.g. 2.");
        if (!(o.maxAngleDeg > 0.0f) || !finite(o.maxAngleDeg))
            return make_error(std::format("`maxAngleDeg` is {}, it must be a positive angle in degrees", o.maxAngleDeg),
                              "Use e.g. 10.");
    }
    if (!finite(o.uScale) || !finite(o.vScale) || !finite(o.referenceWidth) || !finite(o.creaseDeg))
        return make_error("uScale, vScale, referenceWidth or creaseDeg is NaN or infinite", "Give finite numbers.");
    if (o.useWidth && !(o.referenceWidth > 0.0f))
        return make_error(
            std::format("`referenceWidth` is {}, it must be positive when useWidth is true", o.referenceWidth),
            "Use the Spline's own `width` (4 by default).");
    return {};
}

}  // namespace

std::vector<double> spline_extrude_distances(const SplineCurve& curve, const SplineExtrudeOptions& options) {
    if (!check_extrude_options(curve, options).ok()) return {};
    double d0 = 0, d1 = 0;
    if (!resolve_range(curve, options.rangeStart, options.rangeEnd, d0, d1)) return {};
    bool tooMany = false;
    std::vector<double> r = ring_distances(curve, options, d0, d1, kMaxProceduralVertices, tooMany);
    return tooMany ? std::vector<double>{} : r;
}

Result<MeshData> spline_extrude(const SplineCurve& curve, const SplineExtrudeOptions& o,
                                std::vector<double>* vertexDistance) {
    if (auto ok = check_extrude_options(curve, o); !ok.ok()) return ok.error();
    auto prof = prepare_profile(o);
    if (!prof.ok()) return prof.error();
    const Profile& pr = *prof;
    double d0 = 0, d1 = 0;
    if (!resolve_range(curve, o.rangeStart, o.rangeEnd, d0, d1))
        return make_error(
            std::format("the range [{}, {}] has no length on a curve of {} m", o.rangeStart, o.rangeEnd, curve.length),
            "Use rangeStart < rangeEnd inside [0, length], or rangeEnd < 0 for \"to the end\".");
    const bool fullLoop = curve.closed && d0 <= 1e-9 && d1 >= curve.length - 1e-9;
    const bool caps = o.caps && !fullLoop;
    const std::size_t V = pr.verts.size();
    const std::size_t capVerts = caps ? 2 * pr.pts.size() : 0;
    const std::size_t maxRings = (kMaxProceduralVertices - capVerts) / V;
    bool tooMany = false;
    const std::vector<double> dist = ring_distances(curve, o, d0, d1, maxRings, tooMany);
    if (tooMany)
        return make_error(
            std::format("the extrusion would need more than {} rings ({} vertices per ring, limit {} vertices)",
                        maxRings, V, kMaxProceduralVertices),
            "Raise `maxStep` / `step` or `maxAngleDeg`, extrude a shorter `range`, or use a profile with fewer "
            "points.");
    const std::size_t R = dist.size();
    if (R < 2) return no_length_error();

    std::vector<float> pos, nrm, uv;
    pos.reserve((R * V + capVerts) * 3);
    nrm.reserve((R * V + capVerts) * 3);
    uv.reserve((R * V + capVerts) * 2);
    std::vector<SplineSample> samples;
    samples.reserve(R);
    std::vector<float> sxs(R);
    std::vector<double> vdist;  // the ring distance of every vertex, for vertexDistance
    if (vertexDistance) vdist.reserve(R * V + capVerts);
    for (std::size_t j = 0; j < R; ++j) {
        // the last ring of a closed whole loop is sampled at the length: the frame there is the one of the start (spline.h, wrapping)
        SplineSample s = spline_sample(curve, dist[j]);
        samples.push_back(s);
        float sx = 1.0f;
        if (o.useWidth) sx = std::max(0.0f, s.width / o.referenceWidth);
        if (!finite(sx)) sx = 1.0f;
        sxs[j] = sx;
        if (vertexDistance) vdist.insert(vdist.end(), V, dist[j]);
        const float sxInv = 1.0f / std::max(sx, 1e-4f);
        for (const ProfileVertex& v : pr.verts) {
            push3(pos, s.position + s.right * (v.pos.x * sx) + s.up * v.pos.y);
            Vec2 n2{v.nrm.x * sxInv, v.nrm.y};
            const float nl = length(n2);
            n2 = nl > 1e-12f ? Vec2{n2.x / nl, n2.y / nl} : Vec2{0.0f, 1.0f};
            Vec3 n3 = s.right * n2.x + s.up * n2.y;
            if (o.flipFaces) n3 = n3 * -1.0f;
            push3(nrm, n3);
            uv.push_back(v.u * o.uScale);
            uv.push_back(float(dist[j]) * o.vScale);
        }
    }
    std::vector<std::uint32_t> idx;
    idx.reserve((R - 1) * pr.edges * 6 + (caps ? pr.pts.size() * 6 : 0));
    const bool reverse = (!pr.closed) != o.flipFaces;
    for (std::size_t j = 0; j + 1 < R; ++j)
        for (std::size_t k = 0; k < pr.edges; ++k) {
            const std::uint32_t p = std::uint32_t(j * V + pr.outV[k]), q = std::uint32_t(j * V + pr.inV[k + 1]);
            const std::uint32_t pn = std::uint32_t((j + 1) * V + pr.outV[k]),
                                qn = std::uint32_t((j + 1) * V + pr.inV[k + 1]);
            if (!reverse)
                idx.insert(idx.end(), {p, pn, q, q, pn, qn});
            else
                idx.insert(idx.end(), {p, q, pn, q, qn, pn});
        }
    if (caps) {
        const std::vector<std::uint32_t> tri = triangulate_polygon(pr.pts, {});
        // The triangles must cover exactly the outline's area: an outline that crosses itself or folds back on itself ends the ear
        // clipping with triangles left out (or made up), and the cap would have a hole in it. Say so instead of staying silent.
        double outline = 0.0, covered = 0.0;
        for (std::size_t k = 0; k < pr.pts.size(); ++k) {
            const Vec2 a = pr.pts[k], b = pr.pts[(k + 1) % pr.pts.size()];
            outline += double(a.x) * double(b.y) - double(b.x) * double(a.y);
        }
        outline = std::fabs(outline) * 0.5;
        for (std::size_t t = 0; t + 2 < tri.size(); t += 3) {
            const Vec2 a = pr.pts[tri[t]], b = pr.pts[tri[t + 1]], c = pr.pts[tri[t + 2]];
            covered += std::fabs(double(b.x - a.x) * double(c.y - a.y) - double(c.x - a.x) * double(b.y - a.y)) * 0.5;
        }
        if (std::fabs(covered - outline) > 1e-3 * std::max(covered, outline) + 1e-9)
            FA_WARN("spline",
                    "the caps of the extrusion cover {:.4f} m2 but the closed profile ({} points) encloses {:.4f} m2: "
                    "its outline "
                    "crosses itself or folds back on itself, so the caps are only partly filled or overlap. Make the "
                    "profile a "
                    "simple outline (no crossing edges) or turn `caps` off.",
                    covered, pr.pts.size(), outline);
        for (int end = 0; end < 2; ++end) {
            const std::size_t j = end == 0 ? 0 : R - 1;
            const SplineSample& s = samples[j];
            const std::uint32_t base = std::uint32_t(pos.size() / 3);
            const float sx = sxs[j];
            for (const Vec2& p : pr.pts) {
                push3(pos, s.position + s.right * (p.x * sx) + s.up * p.y);
                push3(nrm, s.tangent * ((end == 0) != o.flipFaces ? -1.0f : 1.0f));
                uv.push_back(p.x * o.uScale);
                uv.push_back(p.y * o.uScale);
                if (vertexDistance) vdist.push_back(dist[j]);
            }
            for (std::size_t t = 0; t + 2 < tri.size(); t += 3) {
                // counter-clockwise in (right, up) faces -tangent: right for the start cap
                const bool flip = (end == 1) != o.flipFaces;
                idx.insert(idx.end(), {base + tri[t], base + tri[t + (flip ? 2 : 1)], base + tri[t + (flip ? 1 : 2)]});
            }
        }
    }
    if (idx.size() > kMaxProceduralIndices)
        return make_error(std::format("the extrusion would have {} indices, more than the {} a mesh may have",
                                      idx.size(), kMaxProceduralIndices),
                          "Raise `maxStep` / `step`, extrude a shorter `range` or use fewer profile points.");
    if (vertexDistance) *vertexDistance = std::move(vdist);
    return finish(std::move(pos), std::move(nrm), std::move(uv), {}, {}, std::move(idx), {});
}

// ---- repeat --------------------------------------------------------------------------------------------------------------------------

namespace {
struct Instance {
    double at = 0.0;     // Bend: where the piece starts; Place: where its centre is
    float scale = 1.0f;  // Bend: along the axis
};
}  // namespace

Result<MeshData> spline_repeat(const SplineCurve& curve, const MeshData& piece, const SplineRepeatOptions& o,
                               std::vector<double>* vertexDistance) {
    if (curve.table.empty() || !(curve.length > 0.0)) return no_length_error();
    const std::size_t pv = piece.vertex_count();
    if (pv == 0 || piece.indices.size() < 3 || piece.normals.size() != pv * 3 || piece.uvs.size() != pv * 2 ||
        piece.tangents.size() != pv * 4)
        return make_error(
            "the piece has no triangles, or its arrays are incomplete",
            "Give a mesh with positions, normals, uvs and tangents (a model document's mesh, a MeshStore mesh).");
    if (!(o.spacing >= 0.0f) || !finite(o.spacing))
        return make_error(std::format("`spacing` is {}, it must be 0 or more metres", o.spacing),
                          "Use 0 for pieces end to end.");
    if (!finite(o.jitterSide) || !finite(o.jitterUp) || !finite(o.jitterYawDeg) || !finite(o.jitterScale))
        return make_error("a jitter value is NaN or infinite", "Give finite numbers.");
    if (o.mode == SplineRepeatMode::Bend && (o.jitterYawDeg != 0.0f || o.jitterScale != 0.0f))
        return make_error("jitterYawDeg and jitterScale need mode \"place\": a piece that is bent along the curve has "
                          "no spot to turn or scale about",
                          "Use jitterSide / jitterUp with bend, or switch mode to place.");
    double d0 = 0, d1 = 0;
    if (!resolve_range(curve, o.rangeStart, o.rangeEnd, d0, d1))
        return make_error(
            std::format("the range [{}, {}] has no length on a curve of {} m", o.rangeStart, o.rangeEnd, curve.length),
            "Use rangeStart < rangeEnd inside [0, length], or rangeEnd < 0 for \"to the end\".");
    const int ia = int(o.axis), iu = (ia + 2) % 3, is = (ia + 1) % 3;
    float amin = piece.positions[std::size_t(ia)], amax = amin;
    for (std::size_t v = 0; v < pv; ++v) {
        const float a = piece.positions[v * 3 + std::size_t(ia)];
        if (!finite(a) || !finite(piece.positions[v * 3 + std::size_t(is)]) ||
            !finite(piece.positions[v * 3 + std::size_t(iu)]))
            return make_error("the piece has a NaN or infinite position", "Fix the piece's mesh.");
        amin = std::min(amin, a);
        amax = std::max(amax, a);
    }
    const double pl = double(amax) - double(amin);
    if (!(pl > 1e-6))
        return make_error(std::format("the piece has no length along its {} axis ({} m)",
                                      ia == 0   ? "X"
                                      : ia == 1 ? "Y"
                                                : "Z",
                                      pl),
                          "Choose the `axis` the piece is long in, or give a piece with some extent.");
    const double L = d1 - d0, sp = o.spacing;
    const bool periodic = curve.closed && d0 <= 1e-9 && d1 >= curve.length - 1e-9;
    std::vector<Instance> inst;
    const double pitch0 = pl + sp;
    double count = 0;
    double scale = 1.0, offset = 0.0;
    if (o.mode == SplineRepeatMode::Bend && o.fit == SplineRepeatFit::Stretch) {
        count = std::max(1.0, std::floor((periodic ? L / pitch0 : (L + sp) / pitch0) + 0.5));
        const double gaps = periodic ? count : count - 1.0;
        scale = (L - gaps * sp) / (count * pl);
        if (!(scale > 1e-4))
            return make_error(std::format("`spacing` {} m leaves no room for a piece in a range of {} m", sp, L),
                              "Lower `spacing`, or use a longer range.");
    } else if (o.mode == SplineRepeatMode::Place && o.fit == SplineRepeatFit::Stretch) {
        count = std::max(1.0, std::floor((L + sp) / pitch0 + 0.5));
    } else {
        count = std::floor((periodic ? L / pitch0 : (L + sp) / pitch0) + 1e-9);
        if (count < 1.0)
            return make_error(std::format("the range of {} m is shorter than one piece of {} m", L, pl),
                              "Use fit \"stretch\" (it shrinks the piece to fit), a longer range or a shorter piece.");
        const double used = count * pl + (periodic ? count : count - 1.0) * sp;
        if (o.centered) offset = (L - used) * 0.5;
    }
    if (count > double(kSplineRepeatMaxInstances) || count * double(pv) > double(kMaxProceduralVertices))
        return make_error(
            std::format("{} pieces of {} vertices would be more than the {} vertices a mesh may have (or {} pieces)",
                        count, pv, kMaxProceduralVertices, kSplineRepeatMaxInstances),
            "Use a longer piece, a shorter range, a bigger `spacing`, or a piece with fewer vertices.");
    const std::size_t N = std::size_t(count);
    for (std::size_t i = 0; i < N; ++i) {
        Instance in;
        in.scale = float(scale);
        if (o.mode == SplineRepeatMode::Bend) {
            in.at = d0 + offset + double(i) * (pl * scale + sp);
        } else if (o.fit == SplineRepeatFit::Stretch) {
            in.at = d0 + (L / count) * (double(i) + 0.5);
        } else {
            in.at = d0 + offset + pl * 0.5 + double(i) * pitch0;
        }
        inst.push_back(in);
    }

    // the runs of indices to copy: each submesh (clamped), or the whole list
    struct Run {
        std::size_t start, count;
        int sub;
    };
    std::vector<Run> runs;
    if (piece.submeshes.empty()) runs.push_back({0, piece.indices.size() / 3 * 3, -1});
    for (std::size_t s = 0; s < piece.submeshes.size(); ++s) {
        const std::size_t st = std::min<std::size_t>(piece.submeshes[s].start, piece.indices.size());
        const std::size_t cn = std::min<std::size_t>(piece.submeshes[s].count, piece.indices.size() - st) / 3 * 3;
        runs.push_back({st, cn, int(s)});
    }
    std::size_t perInstanceIdx = 0;
    for (const Run& r : runs) perInstanceIdx += r.count;
    if (perInstanceIdx == 0)
        return make_error("the piece has no triangles in its submeshes", "Give a piece with triangles.");
    if (std::uint64_t(perInstanceIdx) * N > kMaxProceduralIndices)
        return make_error(std::format("{} pieces of {} indices would be more than the {} indices a mesh may have", N,
                                      perInstanceIdx, kMaxProceduralIndices),
                          "Use a shorter range, a bigger `spacing` or a piece with fewer triangles.");

    std::vector<float> P, Nn, U, T, C;
    P.reserve(N * pv * 3);
    Nn.reserve(N * pv * 3);
    T.reserve(N * pv * 4);
    U.reserve(N * pv * 2);
    if (!piece.colors.empty()) C.reserve(N * pv * 4);
    std::vector<double> vdist;
    if (vertexDistance) vdist.reserve(N * pv);
    const bool hasColors = piece.colors.size() == pv * 4;
    const float acenter = (amin + amax) * 0.5f;
    for (std::size_t i = 0; i < N; ++i) {
        const Instance& in = inst[i];
        const float jr = o.jitterSide != 0 ? jitter_unit(o.seed, i, 0) * o.jitterSide : 0.0f;
        const float ju = o.jitterUp != 0 ? jitter_unit(o.seed, i, 1) * o.jitterUp : 0.0f;
        float yawC = 1.0f, yawS = 0.0f, sc = 1.0f;
        SplineSample F;
        if (o.mode == SplineRepeatMode::Place) {
            F = spline_sample(curve, in.at);
            if (o.jitterYawDeg != 0.0f) {
                const float a = radians(jitter_unit(o.seed, i, 2) * o.jitterYawDeg);
                yawC = det::cos(a);
                yawS = det::sin(a);
            }
            if (o.jitterScale != 0.0f) sc = std::max(0.01f, 1.0f + jitter_unit(o.seed, i, 3) * o.jitterScale);
        }
        for (std::size_t v = 0; v < pv; ++v) {
            const float* p = &piece.positions[v * 3];
            const float* n = &piece.normals[v * 3];
            const float* t = &piece.tangents[v * 4];
            // local components: side (left of travel), up, along
            const float ps = p[is], pu = p[iu], pa = p[ia];
            if (vertexDistance)
                vdist.push_back(o.mode == SplineRepeatMode::Bend ? in.at + double(pa - amin) * double(in.scale)
                                                                 : in.at);
            if (o.mode == SplineRepeatMode::Bend) {
                F = spline_sample(curve, in.at + double(pa - amin) * double(in.scale));
                push3(P, F.position - F.right * ps + F.up * pu + F.right * jr + F.up * ju);
                auto vec = [&](const float* q, float alongScale) {
                    return unit_or(F.right * -q[is] + F.up * q[iu] + F.tangent * (q[ia] * alongScale), F.up);
                };
                push3(Nn, vec(n, 1.0f / in.scale));
                const Vec3 tv = vec(t, in.scale);
                push3(T, tv);
            } else {
                const float r = -ps * sc, up = pu * sc, a = (pa - acenter) * sc;
                const float r2 = r * yawC + a * yawS, a2 = -r * yawS + a * yawC;
                push3(P, F.position + F.right * (r2 + jr) + F.up * (up + ju) + F.tangent * a2);
                auto vec = [&](const float* q) {
                    const float qr = -q[is], qa = q[ia];
                    return unit_or(
                        F.right * (qr * yawC + qa * yawS) + F.up * q[iu] + F.tangent * (-qr * yawS + qa * yawC), F.up);
                };
                push3(Nn, vec(n));
                push3(T, vec(t));
            }
            T.push_back(t[3]);
            U.push_back(piece.uvs[v * 2]);
            U.push_back(piece.uvs[v * 2 + 1]);
            if (hasColors)
                for (int c = 0; c < 4; ++c) C.push_back(piece.colors[v * 4 + std::size_t(c)]);
        }
    }
    std::vector<std::uint32_t> idx;
    idx.reserve(perInstanceIdx * N);
    std::vector<MeshSubmesh> subs;
    for (const Run& r : runs) {
        const std::uint32_t first = std::uint32_t(idx.size());
        for (std::size_t i = 0; i < N; ++i)
            for (std::size_t k = 0; k < r.count; ++k) {
                const std::uint32_t src = piece.indices[r.start + k];
                if (src >= pv)
                    return make_error("the piece has an index outside its vertices", "Fix the piece's mesh.");
                idx.push_back(src + std::uint32_t(i * pv));
            }
        if (r.sub >= 0) {
            MeshSubmesh sm = piece.submeshes[std::size_t(r.sub)];
            sm.start = first;
            sm.count = std::uint32_t(idx.size()) - first;
            subs.push_back(std::move(sm));
        }
    }
    if (vertexDistance) *vertexDistance = std::move(vdist);
    return finish(std::move(P), std::move(Nn), std::move(U), std::move(T), std::move(C), std::move(idx),
                  std::move(subs));
}

// ---- cable ---------------------------------------------------------------------------------------------------------------------------

namespace {

// The catenary's k = (half chord) / a with sag = a (cosh k - 1): solves (cosh k - 1) / k = sag / half-chord by a fixed number of bisections.
double catenary_k(double sag, double chord) {
    const double r = sag / (chord * 0.5);
    if (!(r > 1e-6)) return 0.0;
    double lo = 1e-6, hi = 40.0;
    if ((det::f64::cosh(hi) - 1.0) / hi <= r) return hi;
    for (int i = 0; i < 80; ++i) {
        const double mid = 0.5 * (lo + hi);
        if ((det::f64::cosh(mid) - 1.0) / mid < r)
            lo = mid;
        else
            hi = mid;
    }
    return 0.5 * (lo + hi);
}

// 0 at both anchors, 1 at the middle.
double cable_shape(SplineCableShape shape, double k, double s) {
    if (shape == SplineCableShape::Parabola || k < 1e-4) return 4.0 * s * (1.0 - s);
    const double ck = det::f64::cosh(k);
    return (ck - det::f64::cosh(k * (2.0 * s - 1.0))) / (ck - 1.0);
}

Vec3 cable_at(Vec3 a, Vec3 b, double sag, SplineCableShape shape, double k, Vec3 g, float s) {
    const Vec3 line = a + (b - a) * s;
    return line + g * float(sag * cable_shape(shape, k, double(s)));
}

}  // namespace

Vec3 spline_cable_point(Vec3 a, Vec3 b, float sag, SplineCableShape shape, Vec3 gravity, float s) {
    const Vec3 g = unit_or(gravity, Vec3{0.0f, -1.0f, 0.0f});
    const double chord = double(length(b - a));
    const double sg = std::max(0.0, double(sag));
    return cable_at(a, b, sg, shape, chord > 1e-9 ? catenary_k(sg, chord) : 0.0, g, std::clamp(s, 0.0f, 1.0f));
}

Result<MeshData> spline_cable(const SplineCurve& curve, const SplineCableOptions& o) {
    if (curve.table.empty() || curve.spans.empty() || !(curve.length > 0.0)) return no_length_error();
    if (!(o.radius > 0.0f) || !finite(o.radius))
        return make_error(std::format("`radius` is {}, it must be a positive number of metres", o.radius),
                          "Use e.g. 0.02.");
    if (o.sides < 3 || o.sides > 64)
        return make_error(std::format("`sides` is {}, it must be 3 to 64", o.sides),
                          "Use 6 for a thin cable, 12 for a thick one.");
    if (o.segments < 1 || o.segments > 256)
        return make_error(std::format("`segments` is {}, it must be 1 to 256", o.segments),
                          "Use 12 for a smooth hang.");
    if (!finite(o.sag) || o.sag < 0.0f || !finite(o.everyMetres) || !finite3(o.gravity) || !finite(o.uScale) ||
        !finite(o.vScale))
        return make_error("`sag` must be 0 or more, and every number must be finite", "Use sag 0 for a taut cable.");
    std::vector<Vec3> anchors;
    if (o.everyMetres > 0.0f) {
        const double n = std::ceil(curve.length / double(o.everyMetres));
        if (n > double(kSplineCableMaxCables))
            return make_error(std::format("`everyMetres` {} would make {} cables on a curve of {} m (limit {})",
                                          o.everyMetres, n, curve.length, kSplineCableMaxCables),
                              "Raise `everyMetres`.");
        for (double d = 0.0; d < curve.length - 1e-6; d += double(o.everyMetres))
            anchors.push_back(spline_sample(curve, d).position);
        anchors.push_back(spline_sample(curve, curve.length).position);
    } else {
        for (const SplineSpan& sp : curve.spans) anchors.push_back(spline_sample(curve, sp.dist0).position);
        anchors.push_back(spline_sample(curve, curve.length).position);
    }
    const std::size_t cables = anchors.size() - 1;
    if (cables > std::size_t(kSplineCableMaxCables))
        return make_error(std::format("{} cables, the limit is {}", cables, kSplineCableMaxCables),
                          "Use fewer points or raise `everyMetres`.");
    const std::size_t ringV = std::size_t(o.sides) + 1, rings = std::size_t(o.segments) + 1;
    const std::size_t perCable = ringV * rings + (o.endCaps ? 2 * (std::size_t(o.sides) + 1) : 0);
    if (perCable * cables > kMaxProceduralVertices)
        return make_error(std::format("{} cables of {} vertices would be more than the {} vertices a mesh may have",
                                      cables, perCable, kMaxProceduralVertices),
                          "Lower `sides` or `segments`, or use fewer cables.");
    const Vec3 g = unit_or(o.gravity, Vec3{0.0f, -1.0f, 0.0f});
    std::vector<float> pos, nrm, uv;
    std::vector<std::uint32_t> idx;
    const float circ = float(kTwoPi) * o.radius;
    for (std::size_t c = 0; c < cables; ++c) {
        const Vec3 a = anchors[c], b = anchors[c + 1];
        const double chord = double(length(b - a));
        if (!(chord > 1e-6)) continue;  // two anchors in one place: nothing hangs between them
        const double sag = o.sagIsRatio ? double(o.sag) * chord : double(o.sag);
        const double k = catenary_k(sag, chord);
        std::vector<Vec3> pts;
        for (std::size_t j = 0; j < rings; ++j)
            pts.push_back(cable_at(a, b, sag, o.shape, k, g, float(double(j) / double(rings - 1))));
        std::vector<float> arc(rings, 0.0f);
        for (std::size_t j = 1; j < rings; ++j) arc[j] = arc[j - 1] + length(pts[j] - pts[j - 1]);
        std::vector<Vec3> tangents(rings), nor(rings), bin(rings);
        for (std::size_t j = 0; j < rings; ++j)
            tangents[j] = unit_or(pts[std::min(j + 1, rings - 1)] - pts[j == 0 ? 0 : j - 1], Vec3{1, 0, 0});
        Vec3 ref = cross(tangents[0], g);
        if (length(ref) < 1e-3f) ref = std::fabs(tangents[0].x) < 0.9f ? Vec3{1, 0, 0} : Vec3{0, 0, 1};
        Vec3 nn = unit_or(cross(unit_or(ref, Vec3{0, 0, 1}), tangents[0]), Vec3{0, 1, 0});
        for (std::size_t j = 0; j < rings; ++j) {
            nn = unit_or(nn - tangents[j] * dot(nn, tangents[j]), nn);
            nor[j] = nn;
            bin[j] = cross(tangents[j], nn);
        }
        const std::uint32_t base = std::uint32_t(pos.size() / 3);
        for (std::size_t j = 0; j < rings; ++j)
            for (std::size_t i = 0; i <= std::size_t(o.sides); ++i) {
                const float ang = float(kTwoPi) * float(i) / float(o.sides);
                const Vec3 rad = nor[j] * det::cos(ang) + bin[j] * det::sin(ang);
                push3(pos, pts[j] + rad * o.radius);
                push3(nrm, rad);
                uv.push_back(float(i) / float(o.sides) * circ * o.uScale);
                uv.push_back(arc[j] * o.vScale);
            }
        for (std::size_t j = 0; j + 1 < rings; ++j)
            for (std::size_t i = 0; i < std::size_t(o.sides); ++i) {
                const std::uint32_t p = base + std::uint32_t(j * ringV + i), q = p + 1;
                const std::uint32_t pn = p + std::uint32_t(ringV), qn = q + std::uint32_t(ringV);
                idx.insert(idx.end(), {p, q, pn, q, qn, pn});
            }
        if (o.endCaps)
            for (int end = 0; end < 2; ++end) {
                const std::size_t j = end == 0 ? 0 : rings - 1;
                const Vec3 nrmCap = tangents[j] * (end == 0 ? -1.0f : 1.0f);
                const std::uint32_t cbase = std::uint32_t(pos.size() / 3);
                push3(pos, pts[j]);
                push3(nrm, nrmCap);
                uv.push_back(0.0f);
                uv.push_back(0.0f);
                for (int i = 0; i < o.sides; ++i) {
                    const float ang = float(kTwoPi) * float(i) / float(o.sides);
                    const Vec3 rad = nor[j] * det::cos(ang) + bin[j] * det::sin(ang);
                    push3(pos, pts[j] + rad * o.radius);
                    push3(nrm, nrmCap);
                    uv.push_back(det::cos(ang) * o.radius);
                    uv.push_back(det::sin(ang) * o.radius);
                }
                for (int i = 0; i < o.sides; ++i) {
                    const std::uint32_t p = cbase + 1 + std::uint32_t(i),
                                        q = cbase + 1 + std::uint32_t((i + 1) % o.sides);
                    if (end == 1)
                        idx.insert(idx.end(), {cbase, p, q});
                    else
                        idx.insert(idx.end(), {cbase, q, p});
                }
            }
    }
    if (idx.empty())
        return make_error("every cable has zero length (all the anchors are in the same place)",
                          "Move the spline's points apart.");
    return finish(std::move(pos), std::move(nrm), std::move(uv), {}, {}, std::move(idx), {});
}

// ---- collision pieces ----------------------------------------------------------------------------------------------------------------

namespace {

ModelHull box_hull(const SplineCurve& curve, const std::vector<Vec3>& pts, double mid) {
    const SplineSample F = spline_sample(curve, mid);
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    for (const Vec3& p : pts) {
        const Vec3 d = p - F.position;
        const Vec3 l{dot(d, F.right), dot(d, F.up), dot(d, F.tangent)};
        lo = {std::min(lo.x, l.x), std::min(lo.y, l.y), std::min(lo.z, l.z)};
        hi = {std::max(hi.x, l.x), std::max(hi.y, l.y), std::max(hi.z, l.z)};
    }
    auto widen = [](float& a, float& b) {
        if (b - a < 2e-3f) {
            const float m = (a + b) * 0.5f;
            a = m - 1e-3f;
            b = m + 1e-3f;
        }
    };
    widen(lo.x, hi.x);
    widen(lo.y, hi.y);
    widen(lo.z, hi.z);
    ModelHull h;
    for (int c = 0; c < 8; ++c) {
        const float a = (c & 1) ? hi.x : lo.x, b = (c & 2) ? hi.y : lo.y, d = (c & 4) ? hi.z : lo.z;
        h.points.push_back(F.position + F.right * a + F.up * b + F.tangent * d);
    }
    const Vec3 centre = (h.points[0] + h.points[7]) * 0.5f;
    static const int faces[6][4] = {{0, 1, 3, 2}, {4, 5, 7, 6}, {0, 1, 5, 4}, {2, 3, 7, 6}, {0, 2, 6, 4}, {1, 3, 7, 5}};
    for (const auto& f : faces)
        for (int t = 0; t < 2; ++t) {
            std::uint32_t a = std::uint32_t(f[0]), b = std::uint32_t(f[t + 1]), c = std::uint32_t(f[t + 2]);
            const Vec3 n = cross(h.points[b] - h.points[a], h.points[c] - h.points[a]);
            if (dot(n, (h.points[a] + h.points[b] + h.points[c]) * (1.0f / 3.0f) - centre) < 0) std::swap(b, c);
            h.indices.insert(h.indices.end(), {a, b, c});
        }
    h.volume = double(hi.x - lo.x) * double(hi.y - lo.y) * double(hi.z - lo.z);
    return h;
}

}  // namespace

namespace {

// `vertexDistance` (optional): the distance along the curve of every vertex; without it the distance of a triangle is the one of the
// curve point nearest to its centroid.
Result<std::vector<SplineCollisionPiece>> collision_pieces(const SplineCurve& curve, const MeshData& mesh,
                                                           const SplineCollisionOptions& o,
                                                           const std::vector<double>* vertexDistance) {
    if (curve.table.empty() || !(curve.length > 0.0)) return no_length_error();
    if (!(o.maxLength > 0.0) || !std::isfinite(o.maxLength))
        return make_error(std::format("`maxLength` is {}, it must be a positive number of metres", o.maxLength),
                          "Use e.g. 4.");
    if (mesh.indices.size() < 3 || mesh.positions.size() < 9)
        return make_error("the mesh has no triangles", "Make the road, fence or wall mesh first.");
    if (vertexDistance && vertexDistance->size() != mesh.vertex_count())
        return make_error(std::format("`vertexDistance` has {} entries but the mesh has {} vertices",
                                      vertexDistance->size(), mesh.vertex_count()),
                          "Pass the distances spline_extrude or spline_repeat gave for this very mesh.");
    std::map<long long, std::vector<std::uint32_t>> buckets;  // piece number -> vertices
    const double total = std::max(0.0, curve.length - o.startDistance) / o.maxLength;
    for (std::size_t t = 0; t + 2 < mesh.indices.size(); t += 3) {
        Vec3 c{0, 0, 0};
        double dsum = 0.0;
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t v = mesh.indices[t + std::size_t(k)];
            if (v >= mesh.vertex_count())
                return make_error("the mesh has an index outside its vertices", "Fix the mesh.");
            c = c + Vec3{mesh.positions[v * 3], mesh.positions[v * 3 + 1], mesh.positions[v * 3 + 2]} * (1.0f / 3.0f);
            if (vertexDistance) dsum += (*vertexDistance)[v];
        }
        const double d = vertexDistance ? dsum / 3.0 : spline_nearest(curve, c).distance;
        const double rel = std::max(0.0, d - o.startDistance) / o.maxLength;
        long long piece = rel > 1e9 ? 1000000000ll : (long long)std::floor(rel);
        // a triangle at the very end of the curve belongs to the last piece, not to a piece of zero length
        if (total < 1e9) piece = std::min(piece, std::max(0ll, (long long)std::ceil(total - 1e-9) - 1));
        auto& vs = buckets[piece];
        for (int k = 0; k < 3; ++k) vs.push_back(mesh.indices[t + std::size_t(k)]);
        if (buckets.size() > kSplineCollisionMaxPieces)
            return make_error(std::format("more than {} collision pieces", kSplineCollisionMaxPieces),
                              "Raise `maxLength` (a piece covers that many metres of curve).");
    }
    std::vector<SplineCollisionPiece> out;
    for (auto& [num, vs] : buckets) {
        std::sort(vs.begin(), vs.end());
        vs.erase(std::unique(vs.begin(), vs.end()), vs.end());
        std::vector<Vec3> pts;
        for (std::uint32_t v : vs)
            pts.push_back({mesh.positions[v * 3], mesh.positions[v * 3 + 1], mesh.positions[v * 3 + 2]});
        SplineCollisionPiece p;
        p.start = o.startDistance + double(num) * o.maxLength;
        p.end = std::min(p.start + o.maxLength, curve.length);
        const double mid = std::clamp((p.start + p.end) * 0.5, 0.0, curve.length);
        if (o.shape == SplineCollisionShape::Hull) {
            p.hull = model_convex_hull(pts, std::clamp(o.maxHullVertices, 4, kGameReadyMaxHullVertices));
            if (p.hull.points.empty()) p.hull = box_hull(curve, pts, mid);
        } else {
            p.hull = box_hull(curve, pts, mid);
        }
        out.push_back(std::move(p));
    }
    return out;
}

}  // namespace

Result<std::vector<SplineCollisionPiece>> spline_collision_pieces(const SplineCurve& curve, const MeshData& mesh,
                                                                  const SplineCollisionOptions& options) {
    return collision_pieces(curve, mesh, options, nullptr);
}

Result<std::vector<SplineCollisionPiece>> spline_collision_pieces(const SplineCurve& curve, const MeshData& mesh,
                                                                  const SplineCollisionOptions& options,
                                                                  const std::vector<double>& vertexDistance) {
    return collision_pieces(curve, mesh, options, &vertexDistance);
}

}  // namespace fa
