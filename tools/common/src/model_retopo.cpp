// Retopology (fa/tooling/model_retopo.h): the input checks, the run of the three stages (model_retopo_internal.h), the
// face count correction, the mirror, what the result keeps of the original, and the report.
#include "fa/tooling/model_retopo.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <map>
#include <numeric>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/det_math.h"
#include "model_retopo_internal.h"

namespace fa {

namespace {

using namespace retopo;

constexpr std::uint32_t kNone = 0xFFFFFFFFu;
constexpr double kSpacingToEdge = 0.75;  // the working mesh has no edge longer than this share of the lattice spacing
constexpr int kAttempts = 3;             // to come near the face count asked for
constexpr int kRefineAttempts = 3;       // more, each with a finer lattice, while faces cut across the surface
constexpr std::size_t kRefineFaces = 50'000;  // a result larger than this is not refined
constexpr double kBadOff = 0.3;               // in lattice spacings: further off the surface than this is wrong

Error cancelled() { return make_error("Cancelled: the retopology was stopped", "run it again"); }

std::string number(double v) {
    const double rounded = std::floor(v * 10000.0 + 0.5) / 10000.0;
    return Json(rounded).dump();
}

Result<void> check_input(const MeshData& input, const RetopoOptions& o) {
    if (o.faces < kRetopoMinFaces || o.faces > kRetopoMaxFaces)
        return make_error("/faces: " + std::to_string(o.faces) + " is outside " + std::to_string(kRetopoMinFaces) +
                              ".." + std::to_string(kRetopoMaxFaces),
                          "ask for the number of faces the result should have, for example 2000");
    if (!(o.keepHard >= 0.0 && o.keepHard <= 180.0))
        return make_error("/keepHard: the angle must be between 0 and 180 degrees",
                          "40 keeps the edges of a box; 180 keeps none");
    if (!std::isfinite(o.symmetryAt))
        return make_error("/symmetryAt: must be a finite number", "0 is the model's middle");
    if (std::uint8_t(o.symmetry) > std::uint8_t(RetopoSymmetry::Z))
        return make_error("/symmetry: unknown value", "use None, X, Y or Z");
    const std::size_t vertices = input.positions.size() / 3;
    if (vertices == 0 || input.indices.empty())
        return make_error("the mesh has no triangles", "give a mesh with geometry");
    if (input.positions.size() % 3 != 0) return make_error("/positions: not 3 numbers per vertex", "rebuild the mesh");
    for (std::size_t i = 0; i < input.positions.size(); ++i)
        if (!std::isfinite(input.positions[i]))
            return make_error("/positions/" + std::to_string(i) + ": not a finite number", "repair the mesh first");
    std::uint64_t triangles = 0;
    for (std::size_t s = 0; s < input.submeshes.size(); ++s) {
        const MeshSubmesh& sub = input.submeshes[s];
        if (std::uint64_t(sub.start) + std::uint64_t(sub.count) > input.indices.size() || sub.count % 3 != 0)
            return make_error("/submeshes/" + std::to_string(s) +
                                  ": the range is not whole triangles of the index list",
                              "rebuild the mesh");
        triangles += sub.count / 3;
    }
    if (triangles == 0) return make_error("the mesh has no submesh with triangles", "rebuild the mesh");
    if (triangles > kRetopoMaxInputTriangles)
        return make_error("the mesh has " + std::to_string(triangles) + " triangles, more than the " +
                              std::to_string(kRetopoMaxInputTriangles) + " retopology takes",
                          "simplify the mesh first");
    for (std::size_t i = 0; i < input.indices.size(); ++i)
        if (input.indices[i] >= vertices)
            return make_error("/indices/" + std::to_string(i) + ": points past the last vertex", "rebuild the mesh");
    return {};
}

P position_of(const MeshData& m, std::uint32_t v) {
    return {double(m.positions[v * 3]), double(m.positions[v * 3 + 1]), double(m.positions[v * 3 + 2])};
}

Soup soup_of(const MeshData& input) {
    Soup s;
    s.p.reserve(input.vertex_count());
    for (std::size_t v = 0; v < input.vertex_count(); ++v) s.p.push_back(position_of(input, std::uint32_t(v)));
    for (std::size_t r = 0; r < input.submeshes.size(); ++r) {
        const MeshSubmesh& sub = input.submeshes[r];
        for (std::uint32_t i = sub.start; i < sub.start + sub.count; i += 3) {
            s.t.push_back({input.indices[i], input.indices[i + 1], input.indices[i + 2]});
            s.region.push_back(std::uint32_t(r));
        }
    }
    return s;
}

std::vector<std::array<P, 3>> corners_of(const Soup& s) {
    std::vector<std::array<P, 3>> out;
    out.reserve(s.t.size());
    for (const auto& t : s.t) out.push_back({s.p[t[0]], s.p[t[1]], s.p[t[2]]});
    return out;
}

double area_of(const Soup& s) {
    double sum = 0;
    for (const auto& t : s.t) sum += 0.5 * norm(cross(s.p[t[1]] - s.p[t[0]], s.p[t[2]] - s.p[t[0]]));
    return sum;
}

// About how many triangles cutting `s` down to edges of at most `edge` makes.
double working_triangles(const Soup& s, double edge) {
    double sum = 0;
    for (const auto& t : s.t) {
        const P a = s.p[t[0]], b = s.p[t[1]], c = s.p[t[2]];
        const double area = 0.5 * norm(cross(b - a, c - a));
        const double longest = std::sqrt(std::max({norm_sq(b - a), norm_sq(c - b), norm_sq(a - c)}));
        sum += std::max({1.0, area / (0.2 * edge * edge), 2.0 * longest / edge});
    }
    return sum;
}

// By the bits too: std::sort leaves equal keys in an order that differs between standard libraries.
bool edge_order(const EdgeBits& a, const EdgeBits& b) { return a.key != b.key ? a.key < b.key : a.bits < b.bits; }

// Every constraint side of the working mesh once, as (edge, bits).
std::vector<EdgeBits> constraint_edges(const DMesh& m) {
    std::vector<EdgeBits> out;
    for (const Tri& t : m.t)
        for (std::size_t k = 0; k < 3; ++k)
            if (t.f[k]) out.push_back({edge_key(t.v[k], t.v[(k + 1) % 3]), t.f[k]});
    std::sort(out.begin(), out.end(), edge_order);
    out.erase(std::unique(out.begin(), out.end(), [](const EdgeBits& a, const EdgeBits& b) { return a.key == b.key; }),
              out.end());
    return out;
}

// The number of open borders: connected chains of the given border edges.
std::size_t count_loops(const std::vector<std::pair<std::uint32_t, std::uint32_t>>& edges, std::size_t vertices) {
    std::vector<std::uint32_t> parent(vertices);
    std::iota(parent.begin(), parent.end(), 0u);
    auto find = [&](std::uint32_t x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    };
    for (const auto& [a, b] : edges) {
        const std::uint32_t x = find(a), y = find(b);
        if (x != y) parent[std::max(x, y)] = std::min(x, y);
    }
    std::vector<std::uint32_t> roots;
    roots.reserve(edges.size());
    for (const auto& edge : edges) roots.push_back(find(edge.first));
    std::sort(roots.begin(), roots.end());
    return std::size_t(std::unique(roots.begin(), roots.end()) - roots.begin());
}

struct SideUse {
    std::uint64_t key;
    std::uint32_t face;
    bool forward;
};

std::vector<SideUse> side_uses(const std::vector<PolyFace>& faces) {
    std::vector<SideUse> uses;
    uses.reserve(faces.size() * 4);
    for (std::size_t i = 0; i < faces.size(); ++i) {
        const PolyFace& f = faces[i];
        for (int k = 0; k < f.n; ++k) {
            const std::uint32_t a = f.v[std::size_t(k)], b = f.v[std::size_t((k + 1) % f.n)];
            uses.push_back({edge_key(a, b), std::uint32_t(i), a < b});
        }
    }
    std::sort(uses.begin(), uses.end(),
              [](const SideUse& a, const SideUse& b) { return a.key != b.key ? a.key < b.key : a.face < b.face; });
    return uses;
}

// The border edges of a half (or whole) mesh; with `seam`, the mirror seam is closed and the other half's borders are
// added with its own vertex numbers (`count` + v for a vertex off the plane).
std::vector<std::pair<std::uint32_t, std::uint32_t>>
with_mirror(const std::vector<std::pair<std::uint32_t, std::uint32_t>>& borders,
            const std::vector<std::uint8_t>& onPlane) {
    std::vector<std::pair<std::uint32_t, std::uint32_t>> out;
    const std::uint32_t count = std::uint32_t(onPlane.size());
    auto other = [&](std::uint32_t v) { return onPlane[v] ? v : v + count; };
    for (const auto& [a, b] : borders) {
        if (onPlane[a] && onPlane[b]) continue;
        out.push_back({a, b});
        out.push_back({other(a), other(b)});
    }
    return out;
}

std::size_t input_loops(const DMesh& m, int axis) {
    std::vector<std::pair<std::uint32_t, std::uint32_t>> borders;
    std::vector<std::uint8_t> onPlane(m.p.size(), 0);
    for (const EdgeBits& e : constraint_edges(m)) {
        const std::uint32_t a = std::uint32_t(e.key >> 32), b = std::uint32_t(e.key);
        if (e.bits & kSeamEdge)
            onPlane[a] = onPlane[b] = 1;
        else if (e.bits & kBorderEdge)
            borders.push_back({a, b});
    }
    if (axis < 0) return count_loops(borders, m.p.size());
    return count_loops(with_mirror(borders, onPlane), m.p.size() * 2);
}

// Adds the other half of a mirrored mesh. Vertices of seam edges are shared and lie exactly on the plane.
void mirror(PolyMesh& mesh, int axis, double at, const ClosestTree& original,
            const std::vector<std::uint32_t>& regions) {
    const std::uint32_t count = std::uint32_t(mesh.p.size());
    std::vector<std::uint8_t> onPlane(count, 0);
    for (const EdgeBits& e : mesh.features)
        if (e.bits & kSeamEdge) onPlane[std::uint32_t(e.key >> 32)] = onPlane[std::uint32_t(e.key)] = 1;
    std::vector<std::uint32_t> other(count, kNone);
    for (std::uint32_t v = 0; v < count; ++v) {
        if (onPlane[v]) {
            set_axis(mesh.p[v], axis, at);
            other[v] = v;
            continue;
        }
        P p = mesh.p[v], n = mesh.n[v];
        set_axis(p, axis, 2.0 * at - axis_of(p, axis));
        set_axis(n, axis, -axis_of(n, axis));
        other[v] = std::uint32_t(mesh.p.size());
        mesh.p.push_back(p);
        mesh.n.push_back(n);
        mesh.corner.push_back(mesh.corner[v]);
    }
    const std::size_t faces = mesh.faces.size();
    mesh.faces.reserve(faces * 2);
    for (std::size_t i = 0; i < faces; ++i) {
        const PolyFace f = mesh.faces[i];
        PolyFace g = f;
        g.v[0] = other[f.v[0]];
        for (int k = 1; k < f.n; ++k) g.v[std::size_t(k)] = other[f.v[std::size_t(f.n - k)]];
        // The part of the original that lies there: a left arm stays a left arm.
        if (!regions.empty()) {
            const auto hit = original.closest(mesh.center(g));
            if (hit.item >= 0) g.region = regions[std::size_t(hit.item)];
        }
        mesh.faces.push_back(g);
    }
    const std::size_t features = mesh.features.size();
    for (std::size_t i = 0; i < features; ++i) {
        const EdgeBits e = mesh.features[i];
        const std::uint32_t a = std::uint32_t(e.key >> 32), b = std::uint32_t(e.key);
        if (onPlane[a] && onPlane[b]) continue;
        mesh.features.push_back({edge_key(other[a], other[b]), e.bits});
    }
    std::sort(mesh.features.begin(), mesh.features.end(), edge_order);
}

// Drops the vertices no face uses.
void compact(PolyMesh& mesh) {
    std::vector<std::uint32_t> map(mesh.p.size(), kNone);
    PolyMesh out;
    for (PolyFace& f : mesh.faces)
        for (int k = 0; k < f.n; ++k) {
            std::uint32_t& v = f.v[std::size_t(k)];
            if (map[v] == kNone) {
                map[v] = std::uint32_t(out.p.size());
                out.p.push_back(mesh.p[v]);
                out.n.push_back(mesh.n[v]);
                out.corner.push_back(mesh.corner[v]);
            }
            v = map[v];
        }
    for (const EdgeBits& e : mesh.features) {
        const std::uint32_t a = map[std::uint32_t(e.key >> 32)], b = map[std::uint32_t(e.key)];
        if (a != kNone && b != kNone) out.features.push_back({edge_key(a, b), e.bits});
    }
    std::sort(out.features.begin(), out.features.end(), edge_order);
    out.faces = std::move(mesh.faces);
    mesh = std::move(out);
}

// Holes, non-manifold edges, turned faces and irregular vertices of the finished faces.
void check_topology(const PolyMesh& mesh, const ClosestTree& original, double h, RetopoReport& report) {
    const std::vector<SideUse> uses = side_uses(mesh.faces);
    std::vector<std::pair<std::uint32_t, std::uint32_t>> borders;
    std::vector<std::uint8_t> onBorder(mesh.p.size(), 0), turned(mesh.faces.size(), 0);
    for (std::size_t i = 0; i < uses.size();) {
        std::size_t j = i + 1;
        while (j < uses.size() && uses[j].key == uses[i].key) ++j;
        const std::uint32_t a = std::uint32_t(uses[i].key >> 32), b = std::uint32_t(uses[i].key);
        if (j - i == 1) {
            borders.push_back({a, b});
            onBorder[a] = onBorder[b] = 1;
        } else if (j - i > 2 || uses[i].forward == uses[i + 1].forward) {
            ++report.nonManifoldEdges;
        } else if (!(mesh.edge_bits(a, b) & kHardEdge)) {
            const std::uint32_t x = uses[i].face, y = uses[i + 1].face;
            if (dot(unit(mesh.newell(mesh.faces[x])), unit(mesh.newell(mesh.faces[y]))) < -0.5)
                turned[x] = turned[y] = 1;
        }
        i = j;
    }
    report.boundaryLoopsOut = count_loops(borders, mesh.p.size());
    std::vector<std::uint32_t> degree(mesh.p.size(), 0);
    for (std::size_t i = 0; i < mesh.faces.size(); ++i) {
        const PolyFace& f = mesh.faces[i];
        for (int k = 0; k < f.n; ++k) ++degree[f.v[std::size_t(k)]];
        const P center = mesh.center(f), normal = mesh.newell(f);
        const double near = std::sqrt(original.closest(center).distSq);
        if (!original.faces_like(center, normal, near + 0.25 * h)) turned[i] = 1;
        report.flippedFaces += turned[i];
    }
    for (std::size_t v = 0; v < mesh.p.size(); ++v)
        if (!onBorder[v] && degree[v] != 4 && degree[v] != 0) ++report.irregularVertices;
}

// Does the result fail to follow the surface somewhere: a face turned over, or a vertex, an edge or a face whose middle
// stands further off it than kBadOff lattice spacings?
bool strays(const PolyMesh& mesh, const ClosestTree& original, double h) {
    RetopoReport found;
    check_topology(mesh, original, h, found);
    if (found.flippedFaces > 0 || found.nonManifoldEdges > 0) return true;
    const double limit = (kBadOff * h) * (kBadOff * h);
    auto off = [&](const P& p) { return original.closest(p).distSq > limit; };
    if (std::any_of(mesh.p.begin(), mesh.p.end(), off)) return true;
    for (const PolyFace& f : mesh.faces) {
        if (off(mesh.center(f))) return true;
        for (int k = 0; k < f.n; ++k)
            if (off((mesh.p[f.v[std::size_t(k)]] + mesh.p[f.v[std::size_t((k + 1) % f.n)]]) * 0.5)) return true;
    }
    return false;
}

void measure_distances(const PolyMesh& mesh, const Soup& full, const ClosestTree& original, RetopoReport& report) {
    double sum = 0, worst = 0;
    std::size_t samples = 0;
    auto sample = [&](const P& p) {
        const double d = std::sqrt(original.closest(p).distSq);
        sum += d;
        worst = std::max(worst, d);
        ++samples;
    };
    for (const P& p : mesh.p) sample(p);
    std::vector<std::array<P, 3>> triangles;
    triangles.reserve(mesh.faces.size() * 2);
    for (const PolyFace& f : mesh.faces) {
        sample(mesh.center(f));
        for (int k = 0; k < f.n; ++k)
            sample((mesh.p[f.v[std::size_t(k)]] + mesh.p[f.v[std::size_t((k + 1) % f.n)]]) * 0.5);
        for (int k = 1; k + 1 < f.n; ++k)
            triangles.push_back({mesh.p[f.v[0]], mesh.p[f.v[std::size_t(k)]], mesh.p[f.v[std::size_t(k + 1)]]});
    }
    report.maxDistance = worst;
    report.meanDistance = samples ? sum / double(samples) : 0.0;
    ClosestTree result;
    result.build_triangles(std::move(triangles));
    double missing = 0;
    for (const P& p : full.p) missing = std::max(missing, result.closest(p).distSq);
    report.maxMissing = std::sqrt(missing);
}

// How much of the input's hard edges is on an edge of the result (measured on the half that was rebuilt). `sides` is 2
// for a mirrored mesh: an edge of the half counts twice, one on the mirror plane once.
void measure_hard_edges(const DMesh& input, const PolyMesh& mesh, double h, double sides, RetopoReport& report) {
    std::vector<std::array<P, 2>> segments;
    for (const EdgeBits& e : mesh.features)
        segments.push_back({mesh.p[std::uint32_t(e.key >> 32)], mesh.p[std::uint32_t(e.key)]});
    ClosestTree lines;
    lines.build_segments(segments);
    double total = 0, kept = 0;
    const double near = 0.25 * h;
    for (const EdgeBits& e : constraint_edges(input)) {
        if (!(e.bits & kHardEdge)) continue;
        const P a = input.p[std::uint32_t(e.key >> 32)], b = input.p[std::uint32_t(e.key)];
        const double length = norm(b - a);
        const double weight = (e.bits & kSeamEdge) ? length : length * sides;
        const int steps = int(std::min(std::max(std::ceil(length / near), 1.0), 64.0));
        int inside = 0;
        for (int i = 0; i < steps; ++i) {
            const P at = a + (b - a) * ((double(i) + 0.5) / double(steps));
            const auto hit = lines.closest(at);
            if (hit.item >= 0 && hit.distSq <= near * near) ++inside;
        }
        total += weight;
        kept += weight * double(inside) / double(steps);
    }
    report.hardEdgeLength = total;
    report.hardEdgeKept = total > 0 ? kept / total : 1.0;
}

// Colours and wind weights of the original, read where a point of the result lies on it.
class Attributes {
public:
    explicit Attributes(const MeshData& input) : input_(input) {
        if (input.colors.size() != input.vertex_count() * 4 && input.windData.size() != input.vertex_count() * 4)
            return;
        trees_.resize(input.submeshes.size());
        for (std::size_t r = 0; r < input.submeshes.size(); ++r) {
            const MeshSubmesh& sub = input.submeshes[r];
            std::vector<std::array<P, 3>> triangles;
            triangles.reserve(sub.count / 3);
            for (std::uint32_t i = sub.start; i < sub.start + sub.count; i += 3)
                triangles.push_back({position_of(input, input.indices[i]), position_of(input, input.indices[i + 1]),
                                     position_of(input, input.indices[i + 2])});
            trees_[r].build_triangles(std::move(triangles));
        }
    }
    void append(std::uint32_t region, const P& p, const P& normal, MeshInput& out) const {
        if (trees_.empty()) return;
        const auto hit = trees_[region].closest(p, &normal);
        auto blend = [&](const std::vector<float>& from, std::vector<float>& to) {
            if (from.size() != input_.vertex_count() * 4) return;
            for (std::size_t c = 0; c < 4; ++c) {
                double value = 0;
                if (hit.item >= 0) {
                    const std::size_t first = input_.submeshes[region].start + std::size_t(hit.item) * 3;
                    for (std::size_t k = 0; k < 3; ++k)
                        value += hit.w[k] * double(from[std::size_t(input_.indices[first + k]) * 4 + c]);
                }
                to.push_back(float(value));
            }
        };
        blend(input_.colors, out.colors);
        blend(input_.windData, out.windData);
    }

private:
    const MeshData& input_;
    std::vector<ClosestTree> trees_;
};

// The faces as a mesh: submeshes of the input, quads as triangle pairs first, normals split at hard edges.
Result<void> write_mesh(const PolyMesh& mesh, const MeshData& input, RetopoResult& result) {
    // Face corners joined across every edge that is not hard: each group is one smooth vertex.
    std::vector<std::uint32_t> first(mesh.faces.size() + 1, 0);
    for (std::size_t i = 0; i < mesh.faces.size(); ++i) first[i + 1] = first[i] + std::uint32_t(mesh.faces[i].n);
    std::vector<std::uint32_t> parent(first.back());
    std::iota(parent.begin(), parent.end(), 0u);
    auto find = [&](std::uint32_t x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    };
    auto corner_of = [&](std::uint32_t face, std::uint32_t v) {
        for (int k = 0; k < mesh.faces[face].n; ++k)
            if (mesh.faces[face].v[std::size_t(k)] == v) return first[face] + std::uint32_t(k);
        return first[face];
    };
    const std::vector<SideUse> uses = side_uses(mesh.faces);
    for (std::size_t i = 0; i < uses.size();) {
        std::size_t j = i + 1;
        while (j < uses.size() && uses[j].key == uses[i].key) ++j;
        const std::uint32_t a = std::uint32_t(uses[i].key >> 32), b = std::uint32_t(uses[i].key);
        if (j - i == 2 && !(mesh.edge_bits(a, b) & kHardEdge))
            for (const std::uint32_t v : {a, b}) {
                const std::uint32_t x = find(corner_of(uses[i].face, v)), y = find(corner_of(uses[i + 1].face, v));
                if (x != y) parent[std::max(x, y)] = std::min(x, y);
            }
        i = j;
    }
    std::vector<P> normal(first.back());
    for (std::size_t i = 0; i < mesh.faces.size(); ++i) {
        const P n = mesh.newell(mesh.faces[i]);
        for (int k = 0; k < mesh.faces[i].n; ++k) normal[find(first[i] + std::uint32_t(k))] += n;
    }

    const Attributes attributes(input);
    MeshInput out;
    out.hasIndices = true;
    std::map<std::pair<std::uint32_t, std::uint32_t>, std::uint32_t> made;  // (group, region) -> vertex
    auto vertex = [&](std::uint32_t face, int k) {
        const PolyFace& f = mesh.faces[face];
        const std::uint32_t group = find(first[face] + std::uint32_t(k));
        const auto [it, added] = made.emplace(std::make_pair(group, f.region), std::uint32_t(made.size()));
        if (added) {
            const P p = mesh.p[f.v[std::size_t(k)]];
            const P n = unit(normal[group], P{0, 1, 0});
            for (const double value : {p.x, p.y, p.z}) out.positions.push_back(float(value));
            for (const double value : {n.x, n.y, n.z}) out.normals.push_back(float(value));
            attributes.append(f.region, p, n, out);
        }
        return it->second;
    };
    // How well the two triangles of a quad cut along the diagonal from corner `k` agree with the quad.
    auto diagonal = [&](const PolyFace& f, int k) {
        const P n = unit(mesh.newell(f));
        const P a = mesh.p[f.v[std::size_t(k)]], b = mesh.p[f.v[std::size_t(k + 1)]],
                c = mesh.p[f.v[std::size_t((k + 2) % 4)]], d = mesh.p[f.v[std::size_t((k + 3) % 4)]];
        return std::min(dot(unit(cross(b - a, c - a)), n), dot(unit(cross(c - a, d - a)), n));
    };

    for (std::size_t r = 0; r < input.submeshes.size(); ++r) {
        const std::size_t start = out.indices.size();
        std::uint32_t quads = 0;
        for (std::size_t i = 0; i < mesh.faces.size(); ++i) {
            const PolyFace& f = mesh.faces[i];
            if (f.region != r || f.n != 4) continue;
            const double a = diagonal(f, 0), b = diagonal(f, 1);
            const bool turn = b > a + 1e-6 || (b >= a - 1e-6 && norm_sq(mesh.p[f.v[1]] - mesh.p[f.v[3]]) <
                                                                    0.999 * norm_sq(mesh.p[f.v[0]] - mesh.p[f.v[2]]));
            const int s = turn ? 1 : 0;
            std::array<std::uint32_t, 4> id{};
            for (int k = 0; k < 4; ++k) id[std::size_t(k)] = vertex(std::uint32_t(i), (k + s) % 4);
            for (const std::size_t k :
                 {std::size_t(0), std::size_t(1), std::size_t(2), std::size_t(0), std::size_t(2), std::size_t(3)})
                out.indices.push_back(id[k]);
            ++quads;
        }
        for (std::size_t i = 0; i < mesh.faces.size(); ++i) {
            const PolyFace& f = mesh.faces[i];
            if (f.region != r || f.n != 3) continue;
            for (int k = 0; k < 3; ++k) out.indices.push_back(vertex(std::uint32_t(i), k));
        }
        const MeshSubmesh& sub = input.submeshes[r];
        if (out.indices.size() == start) {
            if (sub.count > 0)
                result.report.warnings.push_back(
                    "submesh " + std::to_string(r) + (sub.part.empty() ? std::string() : " (part '" + sub.part + "')") +
                    " has no faces left: it is too small for the face count, or it repeated another one");
            continue;
        }
        MeshSubmesh part = sub;
        part.start = std::uint32_t(start);
        part.count = std::uint32_t(out.indices.size() - start);
        out.submeshes.push_back(std::move(part));
        result.quads.push_back(quads);
    }
    auto built = build_mesh_data(out);
    if (!built)
        return make_error("the result does not fit a mesh: " + built.error().message,
                          "ask for fewer faces, or raise /keepHard so that fewer edges are constraints");
    result.mesh = std::move(*built);
    return {};
}

// `asymmetry`: how far the input's mirror image stands from it, when a mirrored result was asked for (else 0).
void add_warnings(const MeshData& input, double asymmetry, RetopoReport& r) {
    auto& w = r.warnings;
    // Sides that differ: more faces cannot make a mirrored result follow both.
    const std::string sides = asymmetry > 0.25 * r.edgeLength
                                  ? "the two sides of the input differ by up to " + number(asymmetry) +
                                        " m and the result is the positive side mirrored; run without symmetry to "
                                        "keep both"
                                  : std::string();
    if (r.boundaryLoopsOut > r.boundaryLoopsIn)
        w.push_back("the result has " + std::to_string(r.boundaryLoopsOut) + " open borders where the input had " +
                    std::to_string(r.boundaryLoopsIn) + ": there are new holes; ask for more faces");
    else if (r.boundaryLoopsOut < r.boundaryLoopsIn)
        w.push_back("the result has " + std::to_string(r.boundaryLoopsOut) + " open borders where the input had " +
                    std::to_string(r.boundaryLoopsIn) + ": some openings were closed or joined");
    if (r.nonManifoldEdges > 0)
        w.push_back(std::to_string(r.nonManifoldEdges) + " edges of the result are not manifold");
    if (r.flippedFaces > 0)
        w.push_back(std::to_string(r.flippedFaces) + " faces look turned against the original surface; " +
                    (!sides.empty()
                         ? sides
                         : std::string("ask for more faces or check those places") +
                               (r.hardEdgeLength > 0 ? ", or raise keepHard if the hard edges are only noise" : "")));
    if (r.smoothedEdges > 0)
        w.push_back(std::to_string(r.smoothedEdges) +
                    " sharp edges of the input were too short and loose to be a line (noise more than a feature) and "
                    "were smoothed over; ask for more faces to keep them");
    if (r.hardEdgeKept < 0.999)
        w.push_back(number((1.0 - r.hardEdgeKept) * 100.0) +
                    "% of the length of the hard edges is not on an edge of the result; ask for more faces");
    const double off = std::fabs(double(r.faces) - double(r.targetFaces)) / double(r.targetFaces);
    if (off > kRetopoFaceTolerance)
        w.push_back(
            std::to_string(r.faces) + " faces where " + std::to_string(r.targetFaces) +
            " were asked for: hard edges, borders and part borders need faces of their own, and a surface has a "
            "smallest number it can be drawn with");
    if (r.maxDistance > r.edgeLength * 0.5 || r.maxMissing > r.edgeLength)
        w.push_back(
            "the result is up to " + number(r.maxDistance) + " m off the original and misses it by up to " +
            number(r.maxMissing) + " m: " +
            (!sides.empty() ? sides : "there are features smaller than a face; ask for more faces to keep them"));
    if (r.nonManifoldCut > 0)
        w.push_back(std::to_string(r.nonManifoldCut) +
                    " edges of the input had more than two faces; they are open borders in the result");
    for (const MeshSubmesh& sub : input.submeshes) {
        bool textured = false;
        for (const MeshMap map : kMeshMaps) textured = textured || !mesh_map_path(sub.material, map).empty();
        if (textured) {
            w.push_back("UVs are not kept: unwrap the result and bake the textures onto it");
            break;
        }
    }
}

}  // namespace

Result<RetopoResult> model_retopo(const MeshData& input, const RetopoOptions& options) {
    if (auto ok = check_input(input, options); !ok) return ok.error();
    RetopoResult result;
    RetopoReport& report = result.report;
    report_command_progress("retopo: preparing the mesh");

    Soup soup = soup_of(input);
    report.inputTriangles = soup.t.size();
    P lo = soup.p[soup.t[0][0]], hi = lo;
    for (const auto& t : soup.t)
        for (const std::uint32_t v : t) {
            const P p = soup.p[v];
            lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
            hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
        }
    const double diagonalLength = norm(hi - lo);
    if (!(diagonalLength > 0)) return make_error("the mesh has no size", "give a mesh with geometry");
    weld(soup, 1e-6 * diagonalLength);
    CleanStats stats;
    remove_bad_triangles(soup, stats);
    if (soup.t.empty()) return make_error("the mesh has no triangle with an area", "give a mesh with geometry");
    orient(soup, stats);
    make_manifold(soup, stats);
    report.degenerateRemoved = stats.degenerate;
    report.duplicateRemoved = stats.duplicate;
    report.reoriented = stats.reoriented;
    report.nonManifoldCut = stats.nonManifoldEdges;
    if (command_cancelled()) return cancelled();

    // The whole cleaned surface: what the result is compared with.
    const Soup full = soup;
    ClosestTree original;
    original.build_triangles(corners_of(full));

    const int axis = int(options.symmetry) - 1;
    double asymmetry = 0;  // how far the mirror image of the input stands from the input
    if (axis >= 0) {
        for (const P& p : full.p) {
            if (command_cancelled()) return cancelled();
            P image = p;
            set_axis(image, axis, 2.0 * options.symmetryAt - axis_of(p, axis));
            asymmetry = std::max(asymmetry, original.closest(image).distSq);
        }
        asymmetry = std::sqrt(asymmetry);
        soup = clip_half(soup, axis, options.symmetryAt, 1e-5 * diagonalLength);
        CleanStats ignored;
        remove_bad_triangles(soup, ignored);
        make_manifold(soup, ignored);
        if (soup.t.empty())
            return make_error(std::string("/symmetry: nothing of the mesh lies on the positive side of ") +
                                  "XYZ"[axis] + " = " + number(options.symmetryAt),
                              "move the plane with symmetryAt, or mirror the mesh first");
    }

    const double cosKeep =
        options.keepHard >= 180.0 ? -2.0 : det::f64::cos(options.keepHard * 3.14159265358979323846 / 180.0);
    const std::size_t sides = axis >= 0 ? 2 : 1;
    const double wanted = double(options.faces) / double(sides);
    const double coarse = std::max(options.allQuads ? wanted / 4.0 : wanted, 1.0);
    double h = std::sqrt(area_of(soup) / coarse);
    const DMesh base = make_dmesh(soup, cosKeep, axis, options.symmetryAt, h);
    report.boundaryLoopsIn = input_loops(base, axis);
    Reference reference;
    reference.surface.build_triangles(corners_of(soup));
    {
        std::vector<std::array<P, 2>> segments;
        for (const EdgeBits& e : constraint_edges(base))
            segments.push_back({base.p[std::uint32_t(e.key >> 32)], base.p[std::uint32_t(e.key)]});
        reference.lines.build_segments(segments);
    }

    const double limit = double(kRetopoMaxWorkingTriangles);
    if (!(working_triangles(soup, h * kSpacingToEdge) <= limit))
        return make_error("/faces: " + std::to_string(options.faces) +
                              " faces on this mesh need a working surface of more " + "than " +
                              std::to_string(kRetopoMaxWorkingTriangles) + " triangles",
                          "ask for fewer faces, or simplify the mesh first (long thin triangles cost the most)");

    // One extraction at lattice spacing `h`.
    auto build = [&](double spacing, PolyMesh& mesh) -> Result<void> {
        DMesh work = base;
        if (!subdivide(work, spacing * kSpacingToEdge, kRetopoMaxWorkingTriangles)) {
            if (command_cancelled()) return cancelled();
            return make_error(
                "/faces: the working surface grew past its limit of " + std::to_string(kRetopoMaxWorkingTriangles) +
                    " triangles",
                "ask for fewer faces, or simplify the mesh first (long thin triangles, as around a vertex "
                "shared by thousands, cost the most)");
        }
        Fields fields;
        if (!solve_fields(work, spacing, fields)) return cancelled();
        if (!extract(work, fields, reference, spacing, options.allQuads, mesh)) return cancelled();
        if (mesh.tooLarge)
            return make_error("/keepHard: the hard edges and borders alone need more than " +
                                  std::to_string(kMaxSplitFaces) + " faces",
                              "raise keepHard, or simplify the mesh first");
        return {};
    };
    auto fits = [&](double spacing) { return working_triangles(soup, spacing * kSpacingToEdge) <= limit; };

    // The spacing is corrected until the count is near the one asked for; a result with faces that do not follow the
    // surface loses against one without.
    PolyMesh best;
    double bestOff = 0, bestH = h;
    bool bestBad = true;
    for (int attempt = 0; attempt < kAttempts; ++attempt) {
        PolyMesh mesh;
        if (auto made = build(h, mesh); !made) {
            if (attempt == 0 || command_cancelled()) return made.error();
            break;
        }
        const double ratio = std::max(double(mesh.faces.size()), 1.0) / wanted;
        const double off = std::max(ratio, 1.0 / ratio);
        const bool bad = strays(mesh, original, h);
        if (attempt == 0 || (bad != bestBad ? !bad : off < bestOff)) {
            best = std::move(mesh);
            bestOff = off;
            bestH = h;
            bestBad = bad;
        }
        if (!bestBad && ratio > 0.9 && ratio < 1.1) break;
        const double next = h * std::sqrt(std::min(std::max(ratio, 0.25), 4.0));
        if (!fits(next)) break;
        h = next;
    }
    // Still cutting across: the shape needs more faces than asked for.
    h = bestH;
    for (int attempt = 0; attempt < kRefineAttempts && bestBad && best.faces.size() <= kRefineFaces; ++attempt) {
        h *= 0.75;
        if (!fits(h)) break;
        PolyMesh mesh;
        if (auto made = build(h, mesh); !made) {
            if (command_cancelled()) return made.error();
            break;
        }
        if (!strays(mesh, original, h)) {
            best = std::move(mesh);
            bestH = h;
            bestBad = false;
        }
    }
    h = bestH;

    report.targetFaces = std::size_t(options.faces);
    report.edgeLength = h;
    measure_hard_edges(base, best, h, double(sides), report);
    report.smoothedEdges = base.smoothedEdges * sides;
    if (axis >= 0) {
        std::vector<std::uint32_t> regions;
        if (input.submeshes.size() > 1) regions = full.region;
        mirror(best, axis, options.symmetryAt, original, regions);
    }
    compact(best);
    if (best.faces.empty()) return make_error("no face is left", "ask for more faces");
    if (command_cancelled()) return cancelled();
    report_command_progress("retopo: checking the result");

    report.faces = best.faces.size();
    for (const PolyFace& f : best.faces) (f.n == 4 ? report.quads : report.triangles) += 1;
    report.vertices = best.p.size();
    report.quadShare = double(report.quads) / double(report.faces);
    check_topology(best, original, h, report);
    measure_distances(best, full, original, report);
    if (command_cancelled()) return cancelled();
    if (auto written = write_mesh(best, input, result); !written) return written.error();
    add_warnings(input, asymmetry, report);
    return result;
}

Json retopo_report_json(const RetopoReport& r) {
    auto length = [](double v) { return std::floor(v * 1e6 + 0.5) / 1e6; };
    auto share = [](double v) { return std::floor(v * 1e4 + 0.5) / 1e4; };
    Json out = Json::object();
    out["inputTriangles"] = r.inputTriangles;
    out["degenerateRemoved"] = r.degenerateRemoved;
    out["duplicateRemoved"] = r.duplicateRemoved;
    out["reoriented"] = r.reoriented;
    out["nonManifoldCut"] = r.nonManifoldCut;
    out["faces"] = r.faces;
    out["quads"] = r.quads;
    out["triangles"] = r.triangles;
    out["vertices"] = r.vertices;
    out["targetFaces"] = r.targetFaces;
    out["quadShare"] = share(r.quadShare);
    out["irregularVertices"] = r.irregularVertices;
    out["edgeLength"] = length(r.edgeLength);
    out["hardEdgeLength"] = length(r.hardEdgeLength);
    out["hardEdgeKept"] = share(r.hardEdgeKept);
    out["smoothedEdges"] = r.smoothedEdges;
    out["maxDistance"] = length(r.maxDistance);
    out["meanDistance"] = length(r.meanDistance);
    out["maxMissing"] = length(r.maxMissing);
    out["boundaryLoopsIn"] = r.boundaryLoopsIn;
    out["boundaryLoopsOut"] = r.boundaryLoopsOut;
    out["nonManifoldEdges"] = r.nonManifoldEdges;
    out["flippedFaces"] = r.flippedFaces;
    out["warnings"] = r.warnings;
    return out;
}

}  // namespace fa
