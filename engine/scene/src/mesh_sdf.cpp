#include "fa/core/features.h"
#include "fa/scene/mesh_sdf.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <unordered_map>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_geometry.h"

namespace fa::sdf {
namespace {

constexpr float kPi = 3.14159265358979323846f;

struct Tri {
    Vec3 a, b, c;
};

// The squared distance from p to the triangle (the region tests of the barycentric coordinates).
float distance2(Vec3 p, const Tri& t) {
    const Vec3 ab = t.b - t.a, ac = t.c - t.a, ap = p - t.a;
    const float d1 = dot(ab, ap), d2 = dot(ac, ap);
    if (d1 <= 0 && d2 <= 0) return dot(ap, ap);
    const Vec3 bp = p - t.b;
    const float d3 = dot(ab, bp), d4 = dot(ac, bp);
    if (d3 >= 0 && d4 <= d3) return dot(bp, bp);
    const float vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) {
        const Vec3 q = ap - ab * (d1 / std::max(d1 - d3, 1e-30f));
        return dot(q, q);
    }
    const Vec3 cp = p - t.c;
    const float d5 = dot(ab, cp), d6 = dot(ac, cp);
    if (d6 >= 0 && d5 <= d6) return dot(cp, cp);
    const float vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) {
        const Vec3 q = ap - ac * (d2 / std::max(d2 - d6, 1e-30f));
        return dot(q, q);
    }
    const float va = d3 * d6 - d5 * d4;
    if (va <= 0 && d4 - d3 >= 0 && d5 - d6 >= 0) {
        const float w = (d4 - d3) / std::max((d4 - d3) + (d5 - d6), 1e-30f);
        const Vec3 q = bp - (t.c - t.b) * w;
        return dot(q, q);
    }
    const float inv = 1.0f / std::max(va + vb + vc, 1e-30f);
    const Vec3 q = ap - ab * (vb * inv) - ac * (vc * inv);
    return dot(q, q);
}

// The solid angle the triangle covers seen from p, signed by its winding (over 4 pi it is the triangle's winding number).
float solid_angle(Vec3 p, const Tri& t) {
    const Vec3 a = t.a - p, b = t.b - p, c = t.c - p;
    const float la = length(a), lb = length(b), lc = length(c);
    const float num = dot(a, cross(b, c));
    const float den = la * lb * lc + dot(a, b) * lc + dot(b, c) * la + dot(c, a) * lb;
    return 2.0f * det::atan2(num, den);
}

// A bounding tree that answers the closest distance and the generalised winding number (a node far from the point counts as one
// dipole of its summed area vector).
struct Tree {
    struct Node {
        Vec3 lo, hi;
        Vec3 centre{};  // area weighted
        Vec3 normal{};  // the sum of the area vectors
        float radius = 0;
        std::uint32_t first = 0, count = 0;  // leaf: count > 0
        std::uint32_t right = 0;             // inner: the left child follows the node
    };
    std::vector<Tri> tris;
    std::vector<Node> nodes;

    void build() {
        nodes.clear();
        nodes.reserve(tris.size() / 2 + 8);
        split(0, std::uint32_t(tris.size()));
    }

    std::uint32_t split(std::uint32_t first, std::uint32_t count) {
        const std::uint32_t at = std::uint32_t(nodes.size());
        nodes.push_back({});
        Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f}, clo = lo, chi = hi;
        Vec3 normal{}, weighted{};
        float area = 0;
        for (std::uint32_t i = first; i < first + count; ++i) {
            const Tri& t = tris[i];
            for (const Vec3& v : {t.a, t.b, t.c}) {
                lo = fa::min(lo, v);
                hi = fa::max(hi, v);
            }
            const Vec3 mid = (t.a + t.b + t.c) * (1.0f / 3.0f);
            clo = fa::min(clo, mid);
            chi = fa::max(chi, mid);
            const Vec3 n = cross(t.b - t.a, t.c - t.a) * 0.5f;
            const float a = length(n);
            normal += n;
            weighted += mid * a;
            area += a;
        }
        const Vec3 centre = area > 0 ? weighted * (1.0f / area) : (lo + hi) * 0.5f;
        const Vec3 far3{std::max(centre.x - lo.x, hi.x - centre.x), std::max(centre.y - lo.y, hi.y - centre.y),
                        std::max(centre.z - lo.z, hi.z - centre.z)};
        Node n;
        n.lo = lo;
        n.hi = hi;
        n.centre = centre;
        n.normal = normal;
        n.radius = length(far3);
        const Vec3 ext = chi - clo;
        if (count <= 8 || std::max({ext.x, ext.y, ext.z}) <= 0) {
            n.first = first;
            n.count = count;
            nodes[at] = n;
            return at;
        }
        const int axis = ext.x >= ext.y && ext.x >= ext.z ? 0 : (ext.y >= ext.z ? 1 : 2);
        const auto key = [axis](const Tri& t) {
            return axis == 0 ? t.a.x + t.b.x + t.c.x : (axis == 1 ? t.a.y + t.b.y + t.c.y : t.a.z + t.b.z + t.c.z);
        };
        const std::uint32_t half = count / 2;
        std::nth_element(tris.begin() + first, tris.begin() + first + half, tris.begin() + first + count,
                         [&](const Tri& x, const Tri& y) { return key(x) < key(y); });
        split(first, half);
        n.right = split(first + half, count - half);
        nodes[at] = n;
        return at;
    }

    static float box_distance2(Vec3 p, const Node& n) {
        const Vec3 d = fa::max(fa::max(n.lo - p, p - n.hi), Vec3{});
        return dot(d, d);
    }

    // The distance to the surface, or `limit` when it is further than that.
    float distance(Vec3 p, float limit) const {
        float best = limit * limit;
        std::uint32_t stack[64];
        int top = 0;
        stack[top++] = 0;
        while (top > 0) {
            const std::uint32_t at = stack[--top];
            const Node& n = nodes[at];
            if (box_distance2(p, n) >= best) continue;
            if (n.count > 0) {
                for (std::uint32_t i = n.first; i < n.first + n.count; ++i)
                    best = std::min(best, distance2(p, tris[i]));
                continue;
            }
            const std::uint32_t left = at + 1, right = n.right;
            const bool leftFirst = box_distance2(p, nodes[left]) <= box_distance2(p, nodes[right]);
            stack[top++] = leftFirst ? right : left;
            stack[top++] = leftFirst ? left : right;
        }
        return std::sqrt(best);
    }

    float winding(Vec3 p) const {
        float sum = 0;
        std::uint32_t stack[64];
        int top = 0;
        stack[top++] = 0;
        while (top > 0) {
            const std::uint32_t at = stack[--top];
            const Node& n = nodes[at];
            const Vec3 to = n.centre - p;
            const float d = length(to);
            if (d > 2.0f * n.radius && d > 0) {
                sum += dot(to, n.normal) / (d * d * d);
                continue;
            }
            if (n.count > 0) {
                for (std::uint32_t i = n.first; i < n.first + n.count; ++i) sum += solid_angle(p, tris[i]);
                continue;
            }
            stack[top++] = at + 1;
            stack[top++] = n.right;
        }
        return sum / (4.0f * kPi);
    }
};

// The share of edges that belong to one triangle only, after welding positions that are the same point.
float open_edge_fraction(const std::vector<Tri>& tris, Vec3 lo, float weld) {
    std::unordered_map<std::uint64_t, std::uint32_t> ids;
    const auto id_of = [&](Vec3 p) {
        const auto q = [&](float v, float base) {
            return std::uint64_t(std::clamp((v - base) / weld + 0.5f, 0.0f, 2097000.0f));
        };
        const std::uint64_t key = q(p.x, lo.x) | q(p.y, lo.y) << 21 | q(p.z, lo.z) << 42;
        return ids.emplace(key, std::uint32_t(ids.size())).first->second;
    };
    std::unordered_map<std::uint64_t, int> edges;
    for (const Tri& t : tris) {
        const std::uint32_t v[3] = {id_of(t.a), id_of(t.b), id_of(t.c)};
        for (int k = 0; k < 3; ++k) {
            std::uint32_t a = v[k], b = v[(k + 1) % 3];
            if (a == b) continue;
            if (a > b) std::swap(a, b);
            ++edges[std::uint64_t(a) << 32 | b];
        }
    }
    std::size_t open = 0;
    for (const auto& [key, uses] : edges) open += uses == 1;
    return edges.empty() ? 1.0f : float(open) / float(edges.size());
}

std::uint8_t encode_brick(float d, float range) {
    const float x = (d + range) / (2.0f * range) * 254.0f;  // 254 steps: zero is exact
    return std::uint8_t(int(std::floor(std::clamp(x, 0.0f, 254.0f))));
}

float decode_brick(std::uint8_t v, float range) { return float(v) / 254.0f * 2.0f * range - range; }

Error cancelled() { return Error("the distance field's build was cancelled", "build it again"); }

}  // namespace

Mode mode_of(const Json& importSettings, std::string* warning) {
    if (!importSettings.is_object() || !importSettings.contains("distanceField")) return Mode::Auto;
    const Json& value = importSettings.at("distanceField");
    const std::string text = value.is_string() ? value.get<std::string>() : value.dump();
    if (text == "on") return Mode::On;
    if (text == "off") return Mode::Off;
    if (text != "auto" && warning) {
        const std::vector<std::string> known{"auto", "on", "off"};
        *warning = std::format("the import setting \"distanceField\" is \"{}\", and \"auto\" is used. {}", text,
                               did_you_mean(text, known));
    }
    return Mode::Auto;
}

Vec3 MeshSdf::size() const {
    return Vec3{float(bricks[0]), float(bricks[1]), float(bricks[2])} * (float(kBrickCells) * voxel);
}

float MeshSdf::sample(Vec3 p) const {
    if (voxel <= 0) return 1e30f;
    const Vec3 rel = p - origin;
    const Vec3 ext = size();
    const Vec3 over = fa::max(fa::max(-rel, rel - ext), Vec3{});
    if (over.x > 0 || over.y > 0 || over.z > 0) return length(over) + kPaddingVoxels * voxel;
    int b[3];
    float local[3];
    const float g[3] = {rel.x / voxel, rel.y / voxel, rel.z / voxel};
    for (int a = 0; a < 3; ++a) {
        b[a] = std::clamp(int(g[a] / float(kBrickCells)), 0, bricks[a] - 1);
        local[a] = std::clamp(g[a] - float(b[a] * kBrickCells), 0.0f, float(kBrickCells));
    }
    const std::int32_t slot = index[std::size_t((b[2] * bricks[1] + b[1]) * bricks[0] + b[0])];
    if (slot == -2) return -kBandVoxels * voxel;
    if (slot < 0) {
        // No surface within the band: the coarse corners, less what interpolating over a whole brick can add.
        float c = 0;
        for (int k = 0; k < 8; ++k) {
            const int x = b[0] + (k & 1), y = b[1] + ((k >> 1) & 1), z = b[2] + (k >> 2);
            float w = 1;
            for (int a = 0; a < 3; ++a) {
                const float f = local[a] / float(kBrickCells);
                w *= ((k >> a) & 1) ? f : 1.0f - f;
            }
            c += w * float(coarse[std::size_t((z * (bricks[1] + 1) + y) * (bricks[0] + 1) + x)]);
        }
        c = c / 65535.0f * coarseRange;
        return std::max(c - kErrorVoxels * float(kBrickCells) * voxel, kBandVoxels * voxel);
    }
    int i[3];
    float f[3];
    for (int a = 0; a < 3; ++a) {
        i[a] = std::min(int(local[a]), kBrickCells - 1);
        f[a] = local[a] - float(i[a]);
    }
    const std::uint8_t* s = data.data() + std::size_t(slot) * kBrickSize;
    const float range = kRangeVoxels * voxel;
    float out = 0;
    for (int k = 0; k < 8; ++k) {
        const int x = i[0] + (k & 1), y = i[1] + ((k >> 1) & 1), z = i[2] + (k >> 2);
        const float w = ((k & 1) ? f[0] : 1 - f[0]) * ((k & 2) ? f[1] : 1 - f[1]) * ((k & 4) ? f[2] : 1 - f[2]);
        out += w * decode_brick(s[(z * kBrickSamples + y) * kBrickSamples + x], range);
    }
    return out;
}

Vec3 MeshSdf::gradient(Vec3 p) const {
    const float e = voxel * 0.5f;
    const Vec3 g{sample(p + Vec3{e, 0, 0}) - sample(p - Vec3{e, 0, 0}),
                 sample(p + Vec3{0, e, 0}) - sample(p - Vec3{0, e, 0}),
                 sample(p + Vec3{0, 0, e}) - sample(p - Vec3{0, 0, e})};
    const float len = length(g);
    return len > 1e-12f ? g * (1.0f / len) : Vec3{};
}

bool MeshSdf::trace(Vec3 from, Vec3 dir, float tmax, TraceHit& hit, int maxSteps) const {
    if (voxel <= 0) return false;
    float t = 0;
    for (int n = 0; n < maxSteps; ++n) {
        const float v = sample(from + dir * t);
        if (v <= kHitVoxels * voxel) {
            hit = {t, n};
            return true;
        }
        t += std::max(v - kErrorVoxels * voxel, kMinStepVoxels * voxel);
        if (t > tmax) return false;
    }
    hit = {t, maxSteps};
    return true;
}

Result<MeshSdf> build(const std::vector<Vec3>& positions, const std::vector<std::uint32_t>& indices,
                      const BuildParams& params, const std::atomic<bool>* cancel) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a distance field of a mesh", Feature::Mesh3D, "the 3D meshes");
    const std::string hint = "a distance field needs finite triangles; set the model's import setting "
                             "\"distanceField\" to \"off\" to leave it out";
    Tree tree;
    tree.tris.reserve(indices.size() / 3);
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    for (std::size_t i = 0; i + 2 < indices.size(); i += 3) {
        Tri t;
        Vec3* corner[3] = {&t.a, &t.b, &t.c};
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t at = indices[i + std::size_t(k)];
            if (at >= positions.size())
                return Error(
                    std::format("triangle {} of the mesh points at vertex {} of {}", i / 3, at, positions.size()),
                    hint);
            const Vec3 p = positions[at];
            if (!std::isfinite(p.x) || !std::isfinite(p.y) || !std::isfinite(p.z) ||
                std::max({std::fabs(p.x), std::fabs(p.y), std::fabs(p.z)}) > 1e7f)
                return Error(std::format("vertex {} of the mesh is not a finite position", at), hint);
            *corner[k] = p;
        }
        const Vec3 n = cross(t.b - t.a, t.c - t.a);
        if (dot(n, n) <= 0) continue;
        for (int k = 0; k < 3; ++k) {
            lo = fa::min(lo, *corner[k]);
            hi = fa::max(hi, *corner[k]);
        }
        tree.tris.push_back(t);
    }
    if (tree.tris.empty()) return Error("the mesh has no triangle with an area", hint);
    const Vec3 ext = hi - lo;
    const float longest = std::max({ext.x, ext.y, ext.z});
    if (!(longest > 1e-5f)) return Error("the mesh is smaller than a hundredth of a millimetre", hint);
    MeshSdf out;
    out.twoSided = open_edge_fraction(tree.tris, lo, longest * 1e-5f) > params.boundaryFraction;
    tree.build();
    if (cancel && cancel->load()) return cancelled();

    const int minCells = std::clamp(params.minCells, 4, 256), maxCells = std::clamp(params.maxCells, minCells, 256);
    const float wanted = longest / std::max(params.targetVoxel, 1e-4f);
    const int cells = int(std::clamp(std::ceil(wanted), float(minCells), float(maxCells)));
    float voxel = longest / float(cells);
    const std::size_t maxBricks = std::size_t(std::clamp(params.maxBricks, 8, 1 << 15));
    std::vector<std::uint8_t> near3;  // per brick: it keeps samples
    std::vector<float> centres;       // the distance at each brick's centre
    for (;;) {
        out.voxel = voxel;
        out.origin = lo - Vec3{1, 1, 1} * (kPaddingVoxels * voxel);
        const float e[3] = {ext.x, ext.y, ext.z};
        std::size_t total = 1;
        for (int a = 0; a < 3; ++a) {
            const int c = int(std::ceil(e[a] / voxel + 2.0f * kPaddingVoxels));
            out.bricks[a] = std::max(1, (c + kBrickCells - 1) / kBrickCells);
            total *= std::size_t(out.bricks[a]);
        }
        near3.assign(total, 0);
        centres.assign(total, 0.0f);
        const float half = 0.5f * float(kBrickCells) * voxel;
        const float reach = kBandVoxels * voxel + half * std::sqrt(3.0f);
        const auto marked = jobs::parallel_for("sdf.bricks", total, 64, [&](const jobs::Chunk& chunk) {
            for (std::size_t i = chunk.begin; i < chunk.end; ++i) {
                if (cancel && cancel->load()) return;
                const int x = int(i % std::size_t(out.bricks[0]));
                const int y = int(i / std::size_t(out.bricks[0]) % std::size_t(out.bricks[1]));
                const int z = int(i / (std::size_t(out.bricks[0]) * std::size_t(out.bricks[1])));
                const Vec3 centre =
                    out.origin + Vec3{float(x), float(y), float(z)} * (2.0f * half) + Vec3{half, half, half};
                centres[i] = tree.distance(centre, reach * 1.01f);
                near3[i] = centres[i] <= reach;
            }
        });
        if (!marked) return marked.error();
        if (cancel && cancel->load()) return cancelled();
        std::size_t kept = 0;
        for (std::uint8_t n : near3) kept += n;
        if (kept <= maxBricks) break;
        voxel *= 1.25f;
    }

    out.index.assign(near3.size(), -1);
    std::vector<std::size_t> kept;
    for (std::size_t i = 0; i < near3.size(); ++i)
        if (near3[i]) {
            out.index[i] = std::int32_t(kept.size());
            kept.push_back(i);
        }
    const bool closed = !out.twoSided;
    const float range = kRangeVoxels * voxel;
    out.data.assign(kept.size() * kBrickSize, 0);
    const auto filled = jobs::parallel_for("sdf.samples", kept.size(), 1, [&](const jobs::Chunk& chunk) {
        for (std::size_t n = chunk.begin; n < chunk.end; ++n) {
            const std::size_t i = kept[n];
            const int b[3] = {int(i % std::size_t(out.bricks[0])),
                              int(i / std::size_t(out.bricks[0]) % std::size_t(out.bricks[1])),
                              int(i / (std::size_t(out.bricks[0]) * std::size_t(out.bricks[1])))};
            std::uint8_t* to = out.data.data() + n * kBrickSize;
            for (int z = 0; z < kBrickSamples; ++z) {
                if (cancel && cancel->load()) return;
                for (int y = 0; y < kBrickSamples; ++y) {
                    float before = 0, sign = 1;
                    for (int x = 0; x < kBrickSamples; ++x) {
                        const Vec3 p = out.origin + Vec3{float(b[0] * kBrickCells + x), float(b[1] * kBrickCells + y),
                                                         float(b[2] * kBrickCells + z)} *
                                                        voxel;
                        const float d = tree.distance(p, range);
                        // Two samples one voxel apart are on the same side when the first is further than that.
                        if (closed && !(x > 0 && before > voxel))
                            sign = std::fabs(tree.winding(p)) > 0.5f ? -1.0f : 1.0f;
                        before = d;
                        *to++ = encode_brick(sign * d, range);
                    }
                }
            }
        }
    });
    if (!filled) return filled.error();
    if (cancel && cancel->load()) return cancelled();

    // The sides of the bricks without samples: the whole brick is on the side of its centre.
    if (closed) {
        const float half = 0.5f * float(kBrickCells) * voxel;
        for (std::size_t i = 0; i < out.index.size(); ++i) {
            if (out.index[i] >= 0) continue;
            const int x = int(i % std::size_t(out.bricks[0]));
            const int y = int(i / std::size_t(out.bricks[0]) % std::size_t(out.bricks[1]));
            const int z = int(i / (std::size_t(out.bricks[0]) * std::size_t(out.bricks[1])));
            const Vec3 centre =
                out.origin + Vec3{float(x), float(y), float(z)} * (2.0f * half) + Vec3{half, half, half};
            if (std::fabs(tree.winding(centre)) > 0.5f) out.index[i] = -2;
        }
    }
    const Vec3 size = out.size();
    out.coarseRange = length(size);
    const int cx = out.bricks[0] + 1, cy = out.bricks[1] + 1, cz = out.bricks[2] + 1;
    out.coarse.assign(std::size_t(cx) * std::size_t(cy) * std::size_t(cz), 0);
    const auto corners = jobs::parallel_for("sdf.coarse", out.coarse.size(), 64, [&](const jobs::Chunk& chunk) {
        for (std::size_t i = chunk.begin; i < chunk.end; ++i) {
            const int x = int(i % std::size_t(cx)), y = int(i / std::size_t(cx) % std::size_t(cy));
            const int z = int(i / (std::size_t(cx) * std::size_t(cy)));
            const Vec3 p = out.origin + Vec3{float(x), float(y), float(z)} * (float(kBrickCells) * voxel);
            const float d = tree.distance(p, out.coarseRange);
            out.coarse[i] = std::uint16_t(int(std::floor(std::clamp(d / out.coarseRange, 0.0f, 1.0f) * 65535.0f)));
        }
    });
    if (!corners) return corners.error();
    return out;
}

Result<MeshSdf> build(const MeshGeometry& mesh, const BuildParams& params, const std::atomic<bool>* cancel) {
    if (mesh.mirrored.empty()) return build(mesh.positions, mesh.indices, params, cancel);
    std::vector<std::uint32_t> turned = mesh.indices;
    for (const auto& [first, end] : mesh.mirrored)
        for (std::size_t i = first; i + 2 < std::min<std::size_t>(end, turned.size()); i += 3)
            std::swap(turned[i + 1], turned[i + 2]);
    return build(mesh.positions, turned, params, cancel);
}

// ---- the cache file ----

namespace {

struct Header {
    char magic[8];
    std::uint32_t version;
    std::uint32_t flags;  // 1: two-sided
    float voxel;
    float origin[3];
    float coarseRange;
    std::uint32_t bricks[3];
    std::uint32_t brickCount;
};
static_assert(sizeof(Header) == 52);
constexpr char kMagic[8] = {'F', 'A', 'M', 'S', 'D', 'F', 0, 1};
constexpr std::uint32_t kMaxBricksPerAxis = 64;

}  // namespace

std::string serialize(const MeshSdf& field) {
    Header h{};
    std::memcpy(h.magic, kMagic, sizeof(kMagic));
    h.version = kFileVersion;
    h.flags = field.twoSided ? 1u : 0u;
    h.voxel = field.voxel;
    h.origin[0] = field.origin.x;
    h.origin[1] = field.origin.y;
    h.origin[2] = field.origin.z;
    h.coarseRange = field.coarseRange;
    for (int a = 0; a < 3; ++a) h.bricks[a] = std::uint32_t(field.bricks[a]);
    h.brickCount = std::uint32_t(field.brick_count());
    std::string out;
    out.reserve(sizeof(h) + field.bytes());
    const auto put = [&out](const void* data, std::size_t size) { out.append(static_cast<const char*>(data), size); };
    put(&h, sizeof(h));
    put(field.index.data(), field.index.size() * 4);
    put(field.coarse.data(), field.coarse.size() * 2);
    put(field.data.data(), field.data.size());
    return out;
}

Result<MeshSdf> deserialize(std::string_view bytes) {
    const auto bad = [](std::string what) {
        return Error("the distance field file " + std::move(what),
                     "delete .factoria/cache/sdf and the field is built again");
    };
    Header h{};
    if (bytes.size() < sizeof(h)) return bad("is shorter than its header");
    std::memcpy(&h, bytes.data(), sizeof(h));
    if (std::memcmp(h.magic, kMagic, sizeof(kMagic)) != 0 || h.version != kFileVersion)
        return bad("is not one this engine version wrote");
    for (std::uint32_t n : h.bricks)
        if (n == 0 || n > kMaxBricksPerAxis) return bad("has a grid outside 1 .. 64 bricks");
    const std::uint64_t total = std::uint64_t(h.bricks[0]) * h.bricks[1] * h.bricks[2];
    const std::uint64_t corners = std::uint64_t(h.bricks[0] + 1) * (h.bricks[1] + 1) * (h.bricks[2] + 1);
    if (h.brickCount > total) return bad("counts more bricks than its grid has");
    const std::uint64_t size = sizeof(h) + total * 4 + corners * 2 + std::uint64_t(h.brickCount) * kBrickSize;
    if (size != bytes.size()) return bad("does not have the size its header says");
    if (!std::isfinite(h.voxel) || h.voxel <= 0 || !std::isfinite(h.coarseRange) || h.coarseRange <= 0 ||
        !std::isfinite(h.origin[0]) || !std::isfinite(h.origin[1]) || !std::isfinite(h.origin[2]))
        return bad("has a voxel size, range or origin that is not a number above zero");
    MeshSdf out;
    out.voxel = h.voxel;
    out.origin = {h.origin[0], h.origin[1], h.origin[2]};
    out.coarseRange = h.coarseRange;
    out.twoSided = (h.flags & 1u) != 0;
    for (int a = 0; a < 3; ++a) out.bricks[a] = int(h.bricks[a]);
    const char* at = bytes.data() + sizeof(h);
    const auto take = [&at](void* to, std::size_t n) {
        if (n > 0) std::memcpy(to, at, n);
        at += n;
    };
    out.index.resize(std::size_t(total));
    take(out.index.data(), out.index.size() * 4);
    for (std::int32_t slot : out.index)
        if (slot < -2 || (slot >= 0 && std::uint32_t(slot) >= h.brickCount))
            return bad("points at a brick it does not hold");
    out.coarse.resize(std::size_t(corners));
    take(out.coarse.data(), out.coarse.size() * 2);
    out.data.resize(std::size_t(h.brickCount) * kBrickSize);
    take(out.data.data(), out.data.size());
    return out;
}

std::string cache_path(const MeshGeometry& mesh, const BuildParams& params) {
    Sha256 sha;
    const std::string head = std::format("{};{};{};{};{};{};", kFileVersion, params.targetVoxel, params.minCells,
                                         params.maxCells, params.maxBricks, params.boundaryFraction);
    sha.update(head);
    sha.update(mesh.positions.data(), mesh.positions.size() * sizeof(Vec3));
    sha.update(mesh.indices.data(), mesh.indices.size() * sizeof(std::uint32_t));
    for (const auto& [first, end] : mesh.mirrored) sha.update(std::format("{}-{};", first, end));
    return ".factoria/cache/sdf/" + sha.finish_hex().substr(0, 32) + ".fsdf";
}

std::shared_ptr<const MeshSdf> load_or_build(const MeshGeometry& mesh, const BuildParams& params,
                                             const std::atomic<bool>* cancel, bool useCache) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return nullptr;
    const std::string file = useCache ? cache_path(mesh, params) : std::string();
    if (useCache && fs::exists(file)) {
        if (const auto bytes = fs::read_bytes(file)) {
            auto read = deserialize({reinterpret_cast<const char*>(bytes->data()), bytes->size()});
            if (read) return std::make_shared<const MeshSdf>(std::move(*read));
            FA_WARN("cache", "{}: {}", file, read.error().to_string());
        }
    }
    auto built = build(mesh, params, cancel);
    if (!built) {
        if (!cancel || !cancel->load()) FA_WARN("render", "no distance field: {}", built.error().to_string());
        return nullptr;
    }
    if (useCache) {
        const std::string bytes = serialize(*built);
        if (auto wrote = fs::write_bytes(file, bytes.data(), bytes.size()); !wrote)
            FA_DEBUG("cache", "{}", wrote.error().to_string());
    }
    return std::make_shared<const MeshSdf>(std::move(*built));
}

}  // namespace fa::sdf
