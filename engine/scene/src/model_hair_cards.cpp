// Hair cards (model_hair_cards.h).
#include "fa/scene/model_hair_cards.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/scene/model_modifiers.h"

namespace fa {

namespace {

constexpr std::size_t kMaxVertices = std::size_t(1) << 20;  // what evaluate_model accepts

std::uint64_t mix64(std::uint64_t x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}
// A value in [0, 1) that depends only on (seed, card, channel).
float rnd(std::uint32_t seed, std::uint64_t card, std::uint32_t channel) {
    const std::uint64_t h = mix64(mix64((std::uint64_t(seed) << 32) ^ channel) ^ card);
    return float(h >> 40) * (1.0f / 16777216.0f);
}

Vec3 safe_normalize(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1e-12f ? v / l : fallback;
}

// A unit vector perpendicular to the unit vector `n`, turned by `angle` round it.
Vec3 perpendicular(Vec3 n, float angle) {
    const Vec3 helper = std::fabs(n.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0};
    const Vec3 a = normalize(cross(helper, n)), b = cross(n, a);
    float s, c;
    det::sin_cos(angle, s, c);
    return a * c + b * s;
}

// `v` turned by the smallest rotation that takes the unit vector `from` to the unit vector `to`.
struct Turn {
    Vec3 axis{0, 0, 1};
    float c = 1, s = 0;
    Vec3 apply(Vec3 v) const { return v * c + cross(axis, v) * s + axis * (dot(axis, v) * (1.0f - c)); }
};
Turn turn_between(Vec3 from, Vec3 to) {
    Turn t;
    const Vec3 k = cross(from, to);
    const float sinA = length(k), cosA = dot(from, to);
    if (sinA > 1e-6f) {
        t.axis = k / sinA;
        t.c = cosA;
        t.s = sinA;
    } else if (cosA < 0) {  // opposite: half a turn about any perpendicular
        t.axis = perpendicular(from, 0);
        t.c = -1;
        t.s = 0;
    }
    return t;
}

// The area of triangle `t` after `toModel`, and its face normal in the mesh's own space.
float triangle_area(const ModelMesh& m, std::size_t t, const Mat4& toModel, Vec3& faceNormal) {
    const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
               c = m.positions[m.indices[t * 3 + 2]];
    const Vec3 n = cross(b - a, c - a);
    const float len = length(n);
    faceNormal = len > 0 ? n / len : Vec3{0, 1, 0};
    const Vec3 ma = toModel.transform_point(a), mb = toModel.transform_point(b), mc = toModel.transform_point(c);
    return 0.5f * length(cross(mb - ma, mc - ma));
}

// Barycentric coordinates (of a, b, c) of the point of triangle abc nearest to p.
std::array<float, 3> closest_barycentric(Vec3 p, Vec3 a, Vec3 b, Vec3 c) {
    const Vec3 ab = b - a, ac = c - a, ap = p - a;
    const float d1 = dot(ab, ap), d2 = dot(ac, ap);
    if (d1 <= 0 && d2 <= 0) return {1, 0, 0};
    const Vec3 bp = p - b;
    const float d3 = dot(ab, bp), d4 = dot(ac, bp);
    if (d3 >= 0 && d4 <= d3) return {0, 1, 0};
    const float vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) {
        const float v = d1 / (d1 - d3);
        return {1 - v, v, 0};
    }
    const Vec3 cp = p - c;
    const float d5 = dot(ab, cp), d6 = dot(ac, cp);
    if (d6 >= 0 && d5 <= d6) return {0, 0, 1};
    const float vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) {
        const float w = d2 / (d2 - d6);
        return {1 - w, 0, w};
    }
    const float va = d3 * d6 - d5 * d4;
    if (va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0) {
        const float w = (d4 - d3) / ((d4 - d3) + (d5 - d6));
        return {0, 1 - w, w};
    }
    const float sum = va + vb + vc;
    if (!(std::fabs(sum) > 1e-20f)) return {1.0f / 3, 1.0f / 3, 1.0f / 3};
    const float v = vb / sum, w = vc / sum;
    return {1 - v - w, v, w};
}

struct Guide {
    std::vector<Vec3> offsets;  // `segments + 1` points from the root, root = 0, evenly spaced along the curve's length
    Vec3 root;
    Vec3 normal{0, 1, 0};  // the surface normal nearest the root
    Turn turn;
};

// Points of `guide` at `count` evenly spaced arc-length fractions, relative to its first point.
std::vector<Vec3> resample(const std::vector<Vec3>& guide, int count, double& totalLength) {
    std::vector<double> acc(guide.size(), 0.0);
    for (std::size_t i = 1; i < guide.size(); ++i) acc[i] = acc[i - 1] + double(length(guide[i] - guide[i - 1]));
    totalLength = acc.back();
    std::vector<Vec3> out(std::size_t(count) + 1, Vec3{0, 0, 0});
    std::size_t seg = 1;
    for (int j = 1; j <= count; ++j) {
        const double at = totalLength * double(j) / double(count);
        while (seg + 1 < guide.size() && acc[seg] < at) ++seg;
        const double span = acc[seg] - acc[seg - 1];
        const float f = span > 0 ? float((at - acc[seg - 1]) / span) : 1.0f;
        out[std::size_t(j)] = lerp(guide[seg - 1], guide[seg], std::min(1.0f, f)) - guide[0];
    }
    return out;
}

}  // namespace

Result<ModelHairCardsResult> model_hair_cards(const ModelMesh& scalp, const std::vector<char>& region,
                                              const ModelHairCardsParams& p) {
    if (p.guides.empty() || p.guides.size() > std::size_t(kModelHairMaxGuides))
        return make_error(
            std::format("hair_cards needs 1 to {} guides, got {}", kModelHairMaxGuides, p.guides.size()),
            "Give `guides` one curve per lock of hair, each a list of [x, y, z] points from the root to the tip.");
    for (std::size_t g = 0; g < p.guides.size(); ++g) {
        const auto& guide = p.guides[g];
        if (guide.size() < 2 || guide.size() > std::size_t(kModelHairMaxGuidePoints))
            return make_error(std::format("/guides/{} has {} points: a guide needs 2 to {}", g, guide.size(),
                                          kModelHairMaxGuidePoints),
                              "List the points from the root (on the scalp) to the tip.");
    }
    if (p.segments < 1 || p.segments > kModelHairMaxSegments)
        return make_error(std::format("segments is {}: a card has 1 to {} segments", p.segments, kModelHairMaxSegments),
                          "3 or 4 segments bend a card smoothly enough for most hair.");
    if (!(p.density > 0) || !(p.width > 0) || !(p.widthTip >= 0) || !(p.clump >= 0 && p.clump <= 1) ||
        !(p.jitter >= 0 && p.jitter <= 1))
        return make_error("density and width must be above 0, widthTip at least 0, clump and jitter between 0 and 1",
                          "Typical values: density 200, width 0.02, widthTip 0.005, clump 0.3, jitter 0.3.");

    ModelHairCardsResult result;
    // The triangles of the region and their cumulative area.
    std::vector<std::uint32_t> tris;
    std::vector<double> cumulative;
    std::vector<Vec3> faceNormals;
    double area = 0;
    for (std::size_t t = 0; t < scalp.triangle_count() && t < region.size(); ++t) {
        if (!region[t]) continue;
        Vec3 fn;
        const float a = triangle_area(scalp, t, p.toModel, fn);
        if (!(a > 0)) continue;
        area += double(a);
        tris.push_back(std::uint32_t(t));
        cumulative.push_back(area);
        faceNormals.push_back(fn);
    }
    result.regionArea = area;
    if (tris.empty()) {
        result.warnings.push_back("the region has no faces with an area, so no hair cards were made: check the "
                                  "`region` query with model.select");
        return result;
    }

    // The budget, before anything is allocated (64-bit, saturating through double).
    const double wanted = std::floor(area * double(p.density) + 0.5);
    const double trisPerCard = 2.0 * double(p.segments), vertsPerCard = 2.0 * double(p.segments + 1);
    const double roomTris = double(kModelMaxTriangles) - double(scalp.triangle_count());
    const double roomVerts = double(kMaxVertices) - double(scalp.vertex_count());
    const double maxCards = std::max(0.0, std::min(roomTris / trisPerCard, roomVerts / vertsPerCard));
    if (wanted > maxCards) {
        const double maxDensity = std::floor(maxCards / area);
        return make_error(
            std::format("density {:g} over {:.4g} m2 would make {:.0f} cards of {} segments ({:.0f} triangles), "
                        "but the model has room for {:.0f} cards",
                        p.density, area, wanted, p.segments, wanted * trisPerCard, maxCards),
            std::format("Lower `density` to at most {:.0f}, use fewer `segments`, or choose a smaller `region`.",
                        maxDensity));
    }
    const std::size_t cards = std::size_t(wanted);
    if (cards == 0) {
        result.warnings.push_back(
            std::format("density {:g} over {:.4g} m2 gives less than one card: raise `density`", p.density, area));
        return result;
    }

    // The guides: resampled, and turned from the surface normal under their root.
    const int segs = p.segments;
    std::vector<Guide> guides(p.guides.size());
    for (std::size_t g = 0; g < guides.size(); ++g) {
        double len = 0;
        guides[g].offsets = resample(p.guides[g], segs, len);
        if (!(len > 1e-6))
            return make_error(std::format("/guides/{} has all its points in the same place", g),
                              "Give the guide points that are apart: root on the scalp, tip where the hair ends.");
        guides[g].root = p.guides[g][0];
        // The normal of the surface where the root is: the nearest point of the region's triangles (not the nearest triangle
        // centre, which is the wrong face on a concave scalp or beside a big triangle), with the vertex normals blended there.
        float bestD = -1;
        for (std::size_t k = 0; k < tris.size(); ++k) {
            const std::size_t t = tris[k];
            const std::uint32_t i0 = scalp.indices[t * 3], i1 = scalp.indices[t * 3 + 1], i2 = scalp.indices[t * 3 + 2];
            const auto w =
                closest_barycentric(guides[g].root, scalp.positions[i0], scalp.positions[i1], scalp.positions[i2]);
            const Vec3 at = scalp.positions[i0] * w[0] + scalp.positions[i1] * w[1] + scalp.positions[i2] * w[2];
            const float d = length_sq(at - guides[g].root);
            if (bestD < 0 || d < bestD - 1e-12f) {
                bestD = d;
                guides[g].normal = safe_normalize(
                    scalp.normals[i0] * w[0] + scalp.normals[i1] * w[1] + scalp.normals[i2] * w[2], faceNormals[k]);
            }
        }
    }

    ModelMesh& out = result.cards;
    out.positions.resize(cards * std::size_t(2 * (segs + 1)));
    out.normals.resize(out.positions.size());
    out.uvs.resize(out.positions.size());
    out.indices.reserve(cards * std::size_t(6 * segs));

    std::vector<Vec3> pts(std::size_t(segs) + 1);
    for (std::size_t c = 0; c < cards; ++c) {
        // The root: stratified along the cumulative area, then a uniform point of the triangle.
        const double target = (double(c) + double(rnd(p.seed, c, 1))) / double(cards) * area;
        std::size_t k =
            std::size_t(std::lower_bound(cumulative.begin(), cumulative.end(), target) - cumulative.begin());
        k = std::min(k, tris.size() - 1);
        const std::size_t t = tris[k];
        const float r1 = std::sqrt(rnd(p.seed, c, 2)), r2 = rnd(p.seed, c, 3);
        const float b0 = 1 - r1, b1 = r1 * (1 - r2), b2 = r1 * r2;
        const std::uint32_t i0 = scalp.indices[t * 3], i1 = scalp.indices[t * 3 + 1], i2 = scalp.indices[t * 3 + 2];
        const Vec3 root = scalp.positions[i0] * b0 + scalp.positions[i1] * b1 + scalp.positions[i2] * b2;
        const Vec3 n =
            safe_normalize(scalp.normals[i0] * b0 + scalp.normals[i1] * b1 + scalp.normals[i2] * b2, faceNormals[k]);

        // The three nearest guides (by root), their inverse-distance weights.
        std::size_t nearIdx[3] = {0, 0, 0};
        float nearDist[3] = {-1, -1, -1};
        for (std::size_t g = 0; g < guides.size(); ++g) {
            const float d = length_sq(guides[g].root - root);
            for (int s = 0; s < 3; ++s) {
                if (nearDist[s] < 0 || d < nearDist[s]) {
                    for (int m = 2; m > s; --m) {
                        nearIdx[m] = nearIdx[m - 1];
                        nearDist[m] = nearDist[m - 1];
                    }
                    nearIdx[s] = g;
                    nearDist[s] = d;
                    break;
                }
            }
        }
        float weight[3] = {0, 0, 0}, total = 0;
        int used = 0;
        for (int s = 0; s < 3 && nearDist[s] >= 0; ++s) {
            weight[s] = 1.0f / (nearDist[s] + 1e-6f);
            total += weight[s];
            ++used;
        }
        for (int s = 0; s < used; ++s) weight[s] /= total;

        const float lengthScale = 1.0f + p.jitter * (rnd(p.seed, c, 4) - 0.5f) * 0.5f;
        const float leanAmount = p.jitter * (rnd(p.seed, c, 5) - 0.5f) * 0.5f;
        const Vec3 lean = perpendicular(n, rnd(p.seed, c, 6) * 6.2831853f);
        const float twist = p.jitter * (rnd(p.seed, c, 7) - 0.5f) * 1.0f;

        std::vector<Turn> turns(static_cast<std::size_t>(used));
        for (int s = 0; s < used; ++s) turns[std::size_t(s)] = turn_between(guides[nearIdx[s]].normal, n);
        for (int j = 0; j <= segs; ++j) {
            const float along = float(j) / float(segs);
            Vec3 blend{0, 0, 0};
            for (int s = 0; s < used; ++s)
                blend += turns[std::size_t(s)].apply(guides[nearIdx[s]].offsets[std::size_t(j)]) * weight[s];
            const Vec3 nearest = turns[0].apply(guides[nearIdx[0]].offsets[std::size_t(j)]);
            Vec3 offset = lerp(blend, nearest, p.clump * along);
            offset = offset * lengthScale;
            // The lean grows with the distance from the root.
            offset += lean * (leanAmount * length(offset));
            pts[std::size_t(j)] = root + offset;
        }

        // The frame at every point: T along the strand, N facing away from the surface (as far as T allows), W across.
        // A strand that leaves the surface straight up has no "away from the surface" direction to face: it takes a seeded azimuth, kept
        // (carried along the strand as it bends).
        const Vec3 rootTangent = safe_normalize(pts[1] - pts[0], n);
        Vec3 prevN = std::fabs(dot(rootTangent, n)) > 0.9f ? lean : n;
        const std::size_t base = c * std::size_t(2 * (segs + 1));
        for (int j = 0; j <= segs; ++j) {
            const Vec3 a = pts[std::size_t(std::max(0, j - 1))], b = pts[std::size_t(std::min(segs, j + 1))];
            const Vec3 tangent = safe_normalize(b - a, n);
            // The frame is carried from the root: the previous facing, turned just enough to stay perpendicular to the strand.
            Vec3 face = prevN - tangent * dot(tangent, prevN);
            face = safe_normalize(face, perpendicular(tangent, 0));
            prevN = face;
            // Twist the card round its strand.
            float ts, tc;
            det::sin_cos(twist, ts, tc);
            const Vec3 side0 = cross(tangent, face);
            const Vec3 faceT = face * tc + side0 * ts;
            const Vec3 side = normalize(cross(tangent, faceT));
            const float along = float(j) / float(segs);
            const float half = 0.5f * lerp(p.width, p.widthTip, along);
            const std::size_t v0 = base + std::size_t(2 * j);
            out.positions[v0] = pts[std::size_t(j)] - side * half;
            out.positions[v0 + 1] = pts[std::size_t(j)] + side * half;
            out.normals[v0] = out.normals[v0 + 1] = cross(side, tangent);
            out.uvs[v0] = {0, along};
            out.uvs[v0 + 1] = {1, along};
        }
        for (int j = 0; j < segs; ++j) {
            const std::uint32_t l0 = std::uint32_t(base + std::size_t(2 * j)), r0 = l0 + 1, l1 = l0 + 2, r1v = l0 + 3;
            out.indices.insert(out.indices.end(), {l0, r0, r1v, l0, r1v, l1});
        }
    }
    out.triParts.assign(out.indices.size() / 3, 0);
    result.cardCount = cards;
    return result;
}

}  // namespace fa
