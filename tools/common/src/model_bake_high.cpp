#include "fa/tooling/model_bake_high.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <format>
#include <map>
#include <numeric>
#include <utility>

#include "fa/core/command.h"
#include "fa/core/det_math.h"
#include "fa/core/jobs.h"
#include "fa/core/math.h"
#include "fa/scene/bvh.h"
#include "fa/scene/model_texture.h"
#include "model_retopo_internal.h"  // ClosestTree, the nearest point of a triangle soup

namespace fa {
namespace {

using retopo::ClosestTree;

constexpr float kMaxCoordinate = 1e9f;  // beyond this the products of the ray tests overflow a float
constexpr float kMaxUv = 1000.0f;
constexpr float kAutoCageCap = 0.1f;  // of the original's diagonal

Error cancelled() { return make_error("Cancelled: the bake was stopped", "run it again"); }

// ---- input ----------------------------------------------------------------------------------------------------------

// The triangles the renderer draws: those of the submeshes, in order.
struct Tris {
    std::vector<std::array<std::uint32_t, 3>> v;
    std::vector<std::uint32_t> submesh;
    Vec3 lo{}, hi{};
    float diag = 0;
};

Vec3 vec3_at(const std::vector<float>& a, std::size_t i) { return {a[3 * i], a[3 * i + 1], a[3 * i + 2]}; }

Vec3 unit_or(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1e-20f ? v / l : fallback;
}

Result<void> check_floats(const std::vector<float>& a, std::size_t expected, float limit, const std::string& where) {
    if (a.size() != expected)
        return make_error(std::format("{}: {} numbers where {} are needed", where, a.size(), expected),
                          "Build the mesh with build_mesh_data: every array has one entry per vertex.");
    for (std::size_t i = 0; i < a.size(); ++i)
        if (!(std::fabs(a[i]) <= limit))  // also refuses NaN
            return make_error(std::format("{}/{}: the value is not finite or larger than {}", where, i, limit),
                              "Fix or remove that vertex.");
    return {};
}

Result<Tris> read_mesh(const MeshData& m, const std::string& at, std::size_t maxTriangles) {
    const std::size_t n = m.positions.size() / 3;
    if (m.positions.empty() || m.indices.empty())
        return make_error(at + ": the mesh is empty", "Give a mesh with positions and triangle indices.");
    if (m.indices.size() / 3 > maxTriangles)
        return make_error(std::format("{}/indices: {} triangles, more than {}", at, m.indices.size() / 3, maxTriangles),
                          "Simplify the mesh first (LOD or retopology).");
    if (n > 3 * maxTriangles)
        return make_error(std::format("{}/positions: {} vertices, more than {}", at, n, 3 * maxTriangles),
                          "Remove the vertices no triangle uses.");
    if (auto r = check_floats(m.positions, 3 * n, kMaxCoordinate, at + "/positions"); !r) return r.error();
    if (auto r = check_floats(m.normals, 3 * n, kMaxCoordinate, at + "/normals"); !r) return r.error();
    if (!m.colors.empty())
        if (auto r = check_floats(m.colors, 4 * n, kMaxCoordinate, at + "/colors"); !r) return r.error();
    if (m.indices.size() % 3 != 0)
        return make_error(at + "/indices: the count is not a multiple of 3", "Three indices make a triangle.");
    for (std::size_t i = 0; i < m.indices.size(); ++i)
        if (m.indices[i] >= n)
            return make_error(std::format("{}/indices/{}: vertex {} of a mesh with {}", at, i, m.indices[i], n),
                              "Indices count from 0.");
    Tris out;
    std::uint64_t total = 0;
    for (std::size_t s = 0; s < m.submeshes.size(); ++s) {
        const MeshSubmesh& sm = m.submeshes[s];
        const std::uint64_t start = sm.start;
        const std::uint64_t end = sm.count == kSubmeshToEnd ? m.indices.size() : start + sm.count;
        if (start % 3 != 0 || start > end || end > m.indices.size() || (end - start) % 3 != 0)
            return make_error(std::format("{}/submeshes/{}: not a run of whole triangles of the index list", at, s),
                              "start and count are multiples of 3 inside the indices.");
        total += (end - start) / 3;
        if (total > m.indices.size() / 3)
            return make_error(std::format("{}/submeshes/{}: the submeshes overlap", at, s),
                              "Every triangle belongs to one submesh.");
        for (std::uint64_t k = start; k < end; k += 3) {
            out.v.push_back({m.indices[k], m.indices[k + 1], m.indices[k + 2]});
            out.submesh.push_back(std::uint32_t(s));
        }
    }
    if (out.v.empty())
        return make_error(at + "/submeshes: no triangle is in a submesh", "A mesh needs at least one submesh.");
    out.lo = out.hi = vec3_at(m.positions, out.v[0][0]);
    for (const auto& t : out.v)
        for (std::uint32_t i : t) {
            out.lo = min(out.lo, vec3_at(m.positions, i));
            out.hi = max(out.hi, vec3_at(m.positions, i));
        }
    out.diag = length(out.hi - out.lo);
    return out;
}

Result<void> check_options(const BakeHighOptions& o) {
    if (o.size < kModelTextureMinSize || o.size > kModelTextureMaxSize)
        return make_error(
            std::format("/size: {} is outside {} to {}", o.size, kModelTextureMinSize, kModelTextureMaxSize),
            "Use a power of two such as 1024.");
    if (o.bleed < 0 || o.bleed > kModelTextureMaxBleed)
        return make_error(std::format("/bleed: {} is outside 0 to {}", o.bleed, kModelTextureMaxBleed),
                          "8 pixels is enough for mipmapped drawing at usual sizes.");
    if (o.aoSamples < 0 || o.aoSamples > kModelTextureMaxSamples)
        return make_error(std::format("/aoSamples: {} is outside 0 to {}", o.aoSamples, kModelTextureMaxSamples),
                          "32 is a good value; 0 bakes no occlusion.");
    if (!(o.cage >= 0 && o.cage <= kMaxCoordinate))
        return make_error("/cage: must be a distance of 0 or more", "0 measures it from the two meshes.");
    if (!(o.aoDistance >= 0 && o.aoDistance <= kMaxCoordinate))
        return make_error("/aoDistance: must be a distance of 0 or more", "0 takes 15% of the original's diagonal.");
    return {};
}

// The uvs of the baked mesh, bounded so that the rasteriser's integer and work counts stay small.
Result<bool> check_low_uvs(const MeshData& low, const Tris& tris, int size) {
    if (!low.hasUvs || low.uvs.empty())
        return make_error("/low/uvs: the mesh has no uvs", "Unwrap it first (a uv atlas), then bake.");
    if (auto r = check_floats(low.uvs, 2 * low.vertex_count(), kMaxUv, "/low/uvs"); !r) return r.error();
    bool outside = false;
    const float S = float(size);
    std::uint64_t work = 0;
    const std::uint64_t budget = std::max<std::uint64_t>(64'000'000, 64 * std::uint64_t(size) * std::uint64_t(size));
    for (const auto& t : tris.v) {
        Vec2 lo{kMaxUv, kMaxUv}, hi{-kMaxUv, -kMaxUv};
        for (std::uint32_t i : t) {
            const Vec2 uv{low.uvs[2 * i], low.uvs[2 * i + 1]};
            lo = {std::min(lo.x, uv.x), std::min(lo.y, uv.y)};
            hi = {std::max(hi.x, uv.x), std::max(hi.y, uv.y)};
        }
        outside = outside || lo.x < -1e-3f || lo.y < -1e-3f || hi.x > 1.001f || hi.y > 1.001f;
        const float w = std::clamp(hi.x, 0.0f, 1.0f) - std::clamp(lo.x, 0.0f, 1.0f);
        const float h = std::clamp(hi.y, 0.0f, 1.0f) - std::clamp(lo.y, 0.0f, 1.0f);
        work += std::uint64_t(w * S + 1) * std::uint64_t(h * S + 1);
        if (work > budget)
            return make_error("/low/uvs: the uv triangles lie on top of each other many times over",
                              "A bake needs an atlas: each triangle in its own place (unwrap the mesh).");
    }
    return outside;
}

// Texels whose centre lies strictly inside two or more uv triangles. (ModelTexelMap::overlapped also counts the centres on
// an edge two neighbours share.)
std::size_t count_overlaps(const MeshData& low, const Tris& tris, int size) {
    std::vector<std::uint8_t> inside(std::size_t(size) * std::size_t(size), 0);
    std::size_t overlapped = 0;
    const float S = float(size);
    for (const auto& t : tris.v) {
        std::array<Vec2, 3> c;
        for (std::size_t k = 0; k < 3; ++k) c[k] = Vec2{low.uvs[2 * t[k]] * S, low.uvs[2 * t[k] + 1] * S};
        const float det = cross(c[1] - c[0], c[2] - c[0]);
        if (std::fabs(det) < 1e-12f) continue;
        const auto first = [](float a, float b, float d) {
            return std::max(0, int(std::ceil(std::min({a, b, d}) - 0.5f)));
        };
        const auto last = [size](float a, float b, float d) {
            return std::min(size - 1, int(std::floor(std::max({a, b, d}) - 0.5f)));
        };
        const int x1 = last(c[0].x, c[1].x, c[2].x), y1 = last(c[0].y, c[1].y, c[2].y);
        for (int y = first(c[0].y, c[1].y, c[2].y); y <= y1; ++y)
            for (int x = first(c[0].x, c[1].x, c[2].x); x <= x1; ++x) {
                const Vec2 p{float(x) + 0.5f - c[0].x, float(y) + 0.5f - c[0].y};
                const float w1 = cross(p, c[2] - c[0]) / det, w2 = cross(c[1] - c[0], p) / det;
                if (!(w1 > 1e-4f && w2 > 1e-4f && 1 - w1 - w2 > 1e-4f)) continue;
                std::uint8_t& n = inside[std::size_t(y) * std::size_t(size) + std::size_t(x)];
                if (n == 1) ++overlapped;
                if (n < 2) ++n;
            }
    }
    return overlapped;
}

// ---- the source colour ----------------------------------------------------------------------------------------------

struct SourceColor {
    std::vector<Image> images;
    std::vector<std::int32_t> imageOf;  // per submesh of `high`, -1 = none
    bool any = false;                   // the original is not plain white
};

Result<SourceColor> read_colors(const MeshData& high, const Tris& tris, const BakeHighOptions& o) {
    SourceColor out;
    out.imageOf.assign(high.submeshes.size(), -1);
    std::vector<char> used(high.submeshes.size(), 0);
    for (std::uint32_t s : tris.submesh) used[s] = 1;
    std::map<std::string, std::int32_t> byPath;
    std::uint64_t pixels = 0;
    for (std::size_t s = 0; s < high.submeshes.size(); ++s) {
        if (!used[s]) continue;
        const MeshMaterial& m = high.submeshes[s].material;
        const std::string where = std::format("/high/submeshes/{}/material", s);
        for (float v : {m.color.r, m.color.g, m.color.b})
            if (!(v >= 0 && v <= kMaxCoordinate))
                return make_error(where + "/color: not a colour", "Components are 0 or more.");
        out.any = out.any || m.color.r != 1 || m.color.g != 1 || m.color.b != 1 || !m.texture.empty();
        if (m.texture.empty()) continue;
        if (auto r = check_floats(high.uvs, 2 * high.vertex_count(), 1e6f, "/high/uvs"); !r) return r.error();
        auto [it, added] = byPath.emplace(m.texture, std::int32_t(out.images.size()));
        out.imageOf[s] = it->second;
        if (!added) continue;
        auto img = o.loadTexture ? o.loadTexture(m.texture) : load_image(m.texture);
        if (!img)
            return make_error(where + "/texture: " + img.error().message,
                              "Check that the image file is in the project.");
        const Image& i = img.value();
        if (i.empty() || i.rgba.size() != std::uint64_t(i.width) * std::uint64_t(i.height) * 4)
            return make_error(where + "/texture: the image is empty", "Give a readable image.");
        pixels += std::uint64_t(i.width) * std::uint64_t(i.height);
        if (pixels > kBakeHighMaxTexturePixels)
            return make_error(std::format("{}/texture: the original's textures are over {} pixels together", where,
                                          kBakeHighMaxTexturePixels),
                              "Shrink them or bake without the colour.");
        out.images.push_back(std::move(img).value());
    }
    out.any = out.any || !high.colors.empty();
    return out;
}

double to_linear(double c) { return c <= 0.04045 ? c / 12.92 : det::f64::pow((c + 0.055) / 1.055, 2.4); }
double to_srgb(double c) { return c <= 0.0031308 ? c * 12.92 : 1.055 * det::f64::pow(c, 1.0 / 2.4) - 0.055; }

std::uint8_t to_byte(float v) { return std::uint8_t(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f); }

// Bilinear, repeating, the colour channels in 0..1.
Vec3 sample(const Image& img, Vec2 uv) {
    const float x = (uv.x - std::floor(uv.x)) * float(img.width) - 0.5f;
    const float y = (uv.y - std::floor(uv.y)) * float(img.height) - 0.5f;
    const float fx = x - std::floor(x), fy = y - std::floor(y);
    const int x0 = (int(std::floor(x)) + img.width) % img.width, x1 = (x0 + 1) % img.width;
    const int y0 = (int(std::floor(y)) + img.height) % img.height, y1 = (y0 + 1) % img.height;
    const auto at = [&](int px, int py) {
        const std::size_t k = 4 * (std::size_t(py) * std::size_t(img.width) + std::size_t(px));
        return Vec3{float(img.rgba[k]), float(img.rgba[k + 1]), float(img.rgba[k + 2])};
    };
    const Vec3 top = at(x0, y0) * (1 - fx) + at(x1, y0) * fx, bottom = at(x0, y1) * (1 - fx) + at(x1, y1) * fx;
    return (top * (1 - fy) + bottom * fy) / 255.0f;
}

// ---- cage -----------------------------------------------------------------------------------------------------------

// The direction of the rays at each vertex of `low`: the normals of every corner at the same position, weighted by the
// corner's angle, so that vertices split by a hard edge or a uv seam send their rays the same way.
std::vector<Vec3> cage_normals(const MeshData& low, const Tris& tris) {
    const std::size_t n = low.vertex_count();
    std::vector<std::uint32_t> order(n), group(n);
    std::iota(order.begin(), order.end(), 0u);
    const auto less = [&](std::uint32_t a, std::uint32_t b) {
        const Vec3 p = vec3_at(low.positions, a), q = vec3_at(low.positions, b);
        if (p.x != q.x) return p.x < q.x;
        if (p.y != q.y) return p.y < q.y;
        return p.z < q.z;
    };
    std::sort(order.begin(), order.end(), [&](std::uint32_t a, std::uint32_t b) {
        if (less(a, b)) return true;
        if (less(b, a)) return false;
        return a < b;
    });
    std::uint32_t groups = 0;
    for (std::size_t k = 0; k < n; ++k) {
        if (k > 0 && less(order[k - 1], order[k])) ++groups;
        group[order[k]] = groups;
    }
    std::vector<Vec3> sum(std::size_t(groups) + 1);
    for (const auto& t : tris.v)
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t i = t[std::size_t(k)];
            const Vec3 p = vec3_at(low.positions, i);
            const Vec3 a = vec3_at(low.positions, t[std::size_t((k + 1) % 3)]) - p;
            const Vec3 b = vec3_at(low.positions, t[std::size_t((k + 2) % 3)]) - p;
            const float la = length(a), lb = length(b);
            if (!(la > 0 && lb > 0)) continue;
            const float angle = det::acos(std::clamp(dot(a, b) / (la * lb), -1.0f, 1.0f));
            sum[group[i]] += unit_or(vec3_at(low.normals, i), Vec3{}) * angle;
        }
    std::vector<Vec3> out(n);
    for (std::size_t i = 0; i < n; ++i) out[i] = unit_or(sum[group[i]], Vec3{});
    return out;
}

DVec3 to_double(Vec3 v) { return {double(v.x), double(v.y), double(v.z)}; }

void build_closest(ClosestTree& tree, const MeshData& m, const Tris& tris) {
    std::vector<std::array<DVec3, 3>> list;
    list.reserve(tris.v.size());
    for (const auto& t : tris.v) {
        const Vec3 a = vec3_at(m.positions, t[0]), b = vec3_at(m.positions, t[1]), c = vec3_at(m.positions, t[2]);
        if (length_sq(cross(b - a, c - a)) > 0) list.push_back({to_double(a), to_double(b), to_double(c)});
    }
    tree.build_triangles(std::move(list));
}

// The largest distance from a point of `points` to the tree; below 0 when cancelled.
Result<double> farthest(const ClosestTree& tree, const std::vector<Vec3>& points, const std::atomic<bool>* cancel) {
    auto parts = jobs::parallel_map_chunks<double>("bake cage", points.size(), 2048, [&](const jobs::Chunk& c) {
        double worst = 0;
        for (std::size_t i = c.begin; i < c.end; ++i) {
            if (cancel && cancel->load(std::memory_order_relaxed)) break;
            worst = std::max(worst, tree.closest(to_double(points[i])).distSq);
        }
        return worst;
    });
    if (!parts) return parts.error();
    double worst = 0;
    for (double d : parts.value()) worst = std::max(worst, d);
    return std::sqrt(worst);
}

Result<float> measure_distance(const MeshData& low, const Tris& lowTris, const MeshData& high, const Tris& highTris,
                               const std::atomic<bool>* cancel) {
    ClosestTree lowTree, highTree;
    build_closest(lowTree, low, lowTris);
    build_closest(highTree, high, highTris);
    if (lowTree.empty() || highTree.empty())
        return make_error(std::string(lowTree.empty() ? "/low" : "/high") + ": every triangle is degenerate (no area)",
                          "Give a mesh with real triangles.");
    std::vector<Vec3> fromHigh, fromLow;
    std::vector<char> seen(high.vertex_count(), 0);
    for (const auto& t : highTris.v)
        for (std::uint32_t i : t)
            if (!seen[i]) {
                seen[i] = 1;
                fromHigh.push_back(vec3_at(high.positions, i));
            }
    fromLow.reserve(7 * lowTris.v.size());
    for (const auto& t : lowTris.v) {
        const Vec3 a = vec3_at(low.positions, t[0]), b = vec3_at(low.positions, t[1]), c = vec3_at(low.positions, t[2]);
        for (const Vec3& p : {a, b, c, (a + b) * 0.5f, (b + c) * 0.5f, (c + a) * 0.5f, (a + b + c) / 3.0f})
            fromLow.push_back(p);
    }
    auto a = farthest(lowTree, fromHigh, cancel);
    if (!a) return a.error();
    auto b = farthest(highTree, fromLow, cancel);
    if (!b) return b.error();
    return float(std::max(a.value(), b.value()));
}

// ---- the texels -----------------------------------------------------------------------------------------------------

enum : std::uint8_t { kOutside = 0, kMissed = 1, kHit = 2 };

struct Counts {
    std::size_t missed = 0, backFaceOnly = 0, badFrames = 0;
};

struct Baker {
    const MeshData& low;
    const MeshData& high;
    const BakeHighOptions& options;
    const Tris& highTris;
    const SourceColor& colors;
    const ModelTexelMap& map;
    const std::vector<Vec3>& cageN;
    const TriBvh& tree;
    float cage = 0;
    float nudge = 0;  // a sideways step for a ray that slips between two triangles
    float aoDistance = 0;
    bool bakeColor = false;
    std::vector<std::uint8_t> state;
    BakeHighResult out;

    void texel(std::size_t i, Counts& counts);
};

void Baker::texel(std::size_t i, Counts& counts) {
    if (map.triangle[i] < 0) return;
    const std::size_t t = std::size_t(map.triangle[i]);
    const std::array<std::uint32_t, 3> v{low.indices[3 * t], low.indices[3 * t + 1], low.indices[3 * t + 2]};
    const std::array<float, 3> w{1 - map.b1[i] - map.b2[i], map.b1[i], map.b2[i]};
    Vec3 p{}, normal{}, direction{}, tangent{};
    float handedness = 0;
    for (std::size_t k = 0; k < 3; ++k) {
        p += vec3_at(low.positions, v[k]) * w[k];
        normal += unit_or(vec3_at(low.normals, v[k]), Vec3{}) * w[k];
        direction += cageN[v[k]] * w[k];
        const float* tg = &low.tangents[4 * std::size_t(v[k])];
        tangent += unit_or({tg[0], tg[1], tg[2]}, Vec3{}) * w[k];
        handedness += (tg[3] < 0 ? -1.0f : 1.0f) * w[k];
    }
    const Vec3 face = unit_or(cross(vec3_at(low.positions, v[1]) - vec3_at(low.positions, v[0]),
                                    vec3_at(low.positions, v[2]) - vec3_at(low.positions, v[0])),
                              Vec3{0, 1, 0});
    normal = unit_or(normal, face);
    direction = unit_or(direction, face);
    if (dot(direction, face) < 0.05f) direction = face;
    // the cage is a distance from the surface: a slanted ray needs more length to cover it
    const float reach = cage / std::max(dot(direction, face), 0.5f);

    RayHit hit;
    Vec3 origin = p + direction * reach;
    bool found = tree.closest_front(origin, -direction, 2 * reach, hit);
    if (!found) {
        const Vec3 side =
            unit_or(cross(direction, std::fabs(direction.x) < 0.9f ? Vec3{1, 0, 0} : Vec3{0, 1, 0}), Vec3{0, 0, 1});
        const Vec3 up = cross(direction, side);
        for (const Vec3& step : {side, up}) {
            found = tree.closest_front(origin + step * nudge, -direction, 2 * reach, hit);
            if (found) break;
        }
    }
    std::uint8_t* nm = &out.normal.rgba[4 * i];
    if (!found) {
        ++counts.missed;
        if (tree.closest(origin, -direction, 2 * reach, -1, hit)) ++counts.backFaceOnly;
        state[i] = kMissed;
        return;
    }
    state[i] = kHit;

    const auto& h = highTris.v[std::size_t(hit.tri)];
    const std::array<float, 3> hw{1 - hit.u - hit.v, hit.u, hit.v};
    const Vec3 a = vec3_at(high.positions, h[0]), b = vec3_at(high.positions, h[1]), c = vec3_at(high.positions, h[2]);
    const Vec3 highFace = unit_or(cross(b - a, c - a), direction);
    Vec3 highNormal{};
    for (std::size_t k = 0; k < 3; ++k) highNormal += unit_or(vec3_at(high.normals, h[k]), highFace) * hw[k];
    highNormal = unit_or(highNormal, highFace);

    // The inverse of the shader's frame: n = t * m.x + cross(n, t) * w * m.y + n * m.z.
    const Vec3 tg = tangent - normal * dot(normal, tangent);
    if (length(tg) < 1e-4f || std::fabs(handedness) < 0.1f) {
        ++counts.badFrames;
    } else {
        const Vec3 tu = tg / length(tg);
        const Vec3 m =
            unit_or({dot(highNormal, tu), dot(highNormal, cross(normal, tu)) / handedness, dot(highNormal, normal)},
                    Vec3{0, 0, 1});
        nm[0] = to_byte(m.x * 0.5f + 0.5f);
        nm[1] = to_byte(m.y * 0.5f + 0.5f);
        nm[2] = to_byte(m.z * 0.5f + 0.5f);
    }

    const Vec3 at = a * hw[0] + b * hw[1] + c * hw[2];
    if (options.aoSamples > 0) {
        const float ao = model_point_occlusion(tree, at + highFace * (highTris.diag * 5e-4f), highFace, hit.tri, i,
                                               options.aoSamples, aoDistance);
        std::uint8_t* px = &out.occlusion.rgba[4 * i];
        px[0] = px[1] = px[2] = to_byte(ao);
    }
    if (!bakeColor) return;
    const std::uint32_t s = highTris.submesh[std::size_t(hit.tri)];
    const Color factor = high.submeshes[s].material.color;
    Vec3 mul{factor.r, factor.g, factor.b};
    if (!high.colors.empty()) {
        Vec3 vc{};
        for (std::size_t k = 0; k < 3; ++k) {
            const float* col = &high.colors[4 * std::size_t(h[k])];
            vc += Vec3{col[0], col[1], col[2]} * hw[k];
        }
        mul = {mul.x * vc.x, mul.y * vc.y, mul.z * vc.z};
    }
    Vec3 tex{1, 1, 1};
    if (colors.imageOf[s] >= 0) {
        Vec2 uv{};
        for (std::size_t k = 0; k < 3; ++k)
            uv += Vec2{high.uvs[2 * std::size_t(h[k])], high.uvs[2 * std::size_t(h[k]) + 1]} * hw[k];
        tex = sample(colors.images[std::size_t(colors.imageOf[s])], uv);
    }
    std::uint8_t* px = &out.color.rgba[4 * i];
    for (int k = 0; k < 3; ++k) {
        float value = tex[k] * mul[k];
        if (options.linearColor)
            value = float(to_srgb(std::clamp(to_linear(double(tex[k])) * double(mul[k]), 0.0, 1.0)));
        px[k] = to_byte(value);
    }
}

// ---- filling --------------------------------------------------------------------------------------------------------

// Grows the texels of state `from` into those of state `into`, at most `rounds` pixels (0 = as far as they go): each takes
// the first filled neighbour in row order, as the other texture bakes bleed. Returns (texel, source) pairs in the order
// they are to be copied.
std::vector<std::pair<std::uint32_t, std::uint32_t>> grow(std::vector<std::uint8_t>& state, int size, std::uint8_t from,
                                                          std::uint8_t into, int rounds) {
    std::vector<std::pair<std::uint32_t, std::uint32_t>> copies;
    const auto neighbors = [size](std::uint32_t i, auto&& fn) {
        const int x = int(i % std::uint32_t(size)), y = int(i / std::uint32_t(size));
        for (int dy = -1; dy <= 1; ++dy)
            for (int dx = -1; dx <= 1; ++dx) {
                const int xx = x + dx, yy = y + dy;
                if ((dx || dy) && xx >= 0 && yy >= 0 && xx < size && yy < size)
                    if (!fn(std::uint32_t(yy) * std::uint32_t(size) + std::uint32_t(xx))) return;
            }
    };
    constexpr std::uint8_t kQueued = 0x80;
    std::vector<std::uint32_t> front, next;
    for (std::size_t i = 0; i < state.size(); ++i)
        if (state[i] == from) front.push_back(std::uint32_t(i));
    for (int round = 0; (rounds == 0 || round < rounds) && !front.empty(); ++round) {
        next.clear();
        for (std::uint32_t i : front)
            neighbors(i, [&](std::uint32_t j) {
                if (state[j] == into) {
                    state[j] = kQueued;
                    next.push_back(j);
                }
                return true;
            });
        for (std::uint32_t i : next)
            neighbors(i, [&](std::uint32_t j) {
                if (state[j] != from) return true;
                copies.emplace_back(i, j);
                return false;
            });
        for (std::uint32_t i : next) state[i] = from;
        front.swap(next);
    }
    return copies;
}

void copy_texels(Image& img, const std::vector<std::pair<std::uint32_t, std::uint32_t>>& copies) {
    if (img.empty()) return;
    for (const auto& [to, source] : copies)
        std::copy_n(&img.rgba[4 * std::size_t(source)], 4, &img.rgba[4 * std::size_t(to)]);
}

Image filled(int size, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    Image img;
    img.width = img.height = size;
    img.rgba.resize(4 * std::size_t(size) * std::size_t(size));
    for (std::size_t i = 0; i < img.rgba.size(); i += 4) {
        img.rgba[i] = r;
        img.rgba[i + 1] = g;
        img.rgba[i + 2] = b;
        img.rgba[i + 3] = 255;
    }
    return img;
}

}  // namespace

Result<BakeHighResult> bake_high_to_low(const MeshData& low, const MeshData& high, const BakeHighOptions& options) {
    if (auto r = check_options(options); !r) return r.error();
    auto lowTris = read_mesh(low, "/low", kBakeHighMaxLowTriangles);
    if (!lowTris) return lowTris.error();
    auto highTris = read_mesh(high, "/high", kBakeHighMaxSourceTriangles);
    if (!highTris) return highTris.error();
    auto outside = check_low_uvs(low, lowTris.value(), options.size);
    if (!outside) return outside.error();
    if (auto r = check_floats(low.tangents, 4 * low.vertex_count(), kMaxCoordinate, "/low/tangents"); !r)
        return r.error();
    SourceColor colors;
    if (options.color) {
        auto c = read_colors(high, highTris.value(), options);
        if (!c) return c.error();
        colors = std::move(c).value();
    }

    const std::atomic<bool>* cancel = command_cancel_flag();
    const auto stopped = [cancel] { return cancel && cancel->load(); };
    report_command_progress("bake: reading the meshes");

    BakeHighReport report;
    report.cage = options.cage;
    if (options.cage <= 0) {
        report_command_progress("bake: measuring the cage");
        auto d = measure_distance(low, lowTris.value(), high, highTris.value(), cancel);
        if (!d) return d.error();
        if (stopped()) return cancelled();
        report.measuredDistance = d.value();
        const float diag = highTris.value().diag;
        const float wanted = 1.25f * d.value() + 0.001f * diag;
        report.cage = std::min(wanted, kAutoCageCap * diag);
        if (wanted > report.cage)
            report.warnings.push_back(std::format(
                "the two meshes are up to {:.4g} apart: the automatic cage is limited to {:.4g} (10% of the original's "
                "size). Check that they overlap, or give `cage`",
                d.value(), report.cage));
    }

    auto texels = model_texel_map(low, options.size, 0);
    if (!texels) return make_error("/low/uvs: " + texels.error().message, texels.error().hint);
    const ModelTexelMap& map = texels.value();

    TriBvh tree;
    {
        std::vector<Vec3> corners;
        corners.reserve(3 * highTris.value().v.size());
        for (const auto& t : highTris.value().v)
            for (std::uint32_t i : t) corners.push_back(vec3_at(high.positions, i));
        if (!tree.build(std::move(corners), cancel)) return cancelled();
        if (tree.empty())
            return make_error("/high: every triangle is degenerate (no area)", "Give a mesh with real triangles.");
    }

    const std::vector<Vec3> cageN = cage_normals(low, lowTris.value());
    Baker baker{low, high, options, highTris.value(), colors, map, cageN, tree, 0, 0, 0, false, {}, {}};
    baker.cage = report.cage;
    baker.nudge = highTris.value().diag * 2e-5f;
    baker.aoDistance = options.aoDistance > 0 ? options.aoDistance : 0.15f * highTris.value().diag;
    baker.bakeColor = options.color && colors.any;
    const std::size_t count = std::size_t(options.size) * std::size_t(options.size);
    baker.state.assign(count, kOutside);
    baker.out.normal = filled(options.size, 128, 128, 255);
    if (options.aoSamples > 0) baker.out.occlusion = filled(options.size, 255, 255, 255);
    if (baker.bakeColor) baker.out.color = filled(options.size, 255, 255, 255);

    // In batches, so that progress is reported and a cancel is seen; every texel writes its own pixels only.
    const std::size_t batch = std::max<std::size_t>(4096, (count + 39) / 40);
    Counts total;
    for (std::size_t first = 0; first < count; first += batch) {
        if (stopped()) return cancelled();
        const std::size_t len = std::min(batch, count - first);
        auto parts = jobs::parallel_map_chunks<Counts>("bake texels", len, 256, [&](const jobs::Chunk& c) {
            Counts counts;
            for (std::size_t k = c.begin; k < c.end; ++k) {
                if (cancel && cancel->load(std::memory_order_relaxed)) break;
                baker.texel(first + k, counts);
            }
            return counts;
        });
        if (!parts) return parts.error();
        for (const Counts& c : parts.value()) {
            total.missed += c.missed;
            total.backFaceOnly += c.backFaceOnly;
            total.badFrames += c.badFrames;
        }
        report_command_progress(
            std::format("bake: texels {}/{} ({}%)", first + len, count, (first + len) * 100 / count));
    }
    if (stopped()) return cancelled();

    report.texels = map.covered;
    report.overlapped = count_overlaps(low, lowTris.value(), options.size);
    report.missed = total.missed;
    report.backFaceOnly = total.backFaceOnly;
    report.badFrames = total.badFrames;
    if (total.missed == map.covered)
        return make_error(std::format("/cage: no ray from the mesh met the original within {:.4g}{}", report.cage,
                                      total.backFaceOnly > 0 ? " (only from behind)" : ""),
                          total.backFaceOnly > 0
                              ? "Check that the original's faces point outward, or raise `cage`."
                              : "Check that both meshes have the same position and scale, or raise `cage`.");
    if (total.missed > 0)
        report.warnings.push_back(std::format("{} of {} texels found no surface of the original within {:.4g} ({} met "
                                              "it only from behind): they are flat. "
                                              "Raise `cage`, or check the original's holes and face directions",
                                              total.missed, map.covered, report.cage, total.backFaceOnly));
    if (total.badFrames > 0)
        report.warnings.push_back(
            std::format("{} texels have no tangent frame and are flat: split the vertices where the uvs are mirrored",
                        total.badFrames));
    if (report.overlapped > 0)
        report.warnings.push_back(std::format(
            "{} texels are used by two or more triangles and hold one of them (right only for mirrored equal halves)",
            report.overlapped));
    if (outside.value()) report.warnings.emplace_back("some uvs are outside 0..1: nothing is baked there");
    for (std::size_t s : highTris.value().submesh)
        if (!high.submeshes[s].material.normalTexture.empty()) {
            report.warnings.emplace_back(
                "the original's normal maps are not applied: the baked normals come from its geometry");
            break;
        }

    // Missed texels take occlusion and colour from the hits around them, then everything bleeds past the charts.
    auto state = baker.state;
    const auto holes = grow(state, options.size, kHit, kMissed, 0);
    copy_texels(baker.out.occlusion, holes);
    copy_texels(baker.out.color, holes);
    for (std::uint8_t& s : state)
        if (s != kOutside) s = kHit;
    if (options.bleed > 0) {
        const auto bled = grow(state, options.size, kHit, kOutside, options.bleed);
        copy_texels(baker.out.normal, bled);
        copy_texels(baker.out.occlusion, bled);
        copy_texels(baker.out.color, bled);
    }

    BakeHighResult out = std::move(baker.out);
    out.report = std::move(report);
    return out;
}

}  // namespace fa
