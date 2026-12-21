// Surface roles, wall spans, trims and texel density of a level (level_roles.h, M113 package 3a).
#include "fa/scene/level_roles.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <map>
#include <numeric>
#include <tuple>
#include <unordered_map>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/level_brush.h"

namespace fa {

namespace {

constexpr double kRolePi = 3.14159265358979323846;
constexpr double kWeld = 1.0e4;             // positions closer than 0.1 mm are one vertex
constexpr double kCoplanarNormal = 0.9999;  // dot of two normals of one plane
constexpr double kCoplanarDistance = 2.0e-3;
constexpr double kConvexEps = 1.0e-3;  // metres: an edge whose neighbour's plane is this near is flat
constexpr double kMinDegenerateArea = 1.0e-9;
constexpr std::size_t kMaxGridEntries = 8u << 20;  // saturating guard of the 2D search grids
constexpr int kGridSide = 128;

struct V {
    double x = 0, y = 0, z = 0;
};
V operator+(V a, V b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
V operator-(V a, V b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
V operator*(V a, double s) { return {a.x * s, a.y * s, a.z * s}; }
double dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
V cross(V a, V b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
double len(V a) { return std::sqrt(dot(a, a)); }
V norm(V a) {
    const double l = len(a);
    return l > 1e-12 ? a * (1.0 / l) : V{0, 1, 0};
}
Vec3 to_vec3(V a) { return {float(a.x), float(a.y), float(a.z)}; }
V from_vec3(Vec3 a) { return {a.x, a.y, a.z}; }

struct UnionFind {
    std::vector<std::uint32_t> parent;
    explicit UnionFind(std::size_t n) : parent(n) { std::iota(parent.begin(), parent.end(), 0u); }
    std::uint32_t find(std::uint32_t x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    }
    void join(std::uint32_t a, std::uint32_t b) {
        a = find(a);
        b = find(b);
        if (a == b) return;
        if (a < b)
            parent[b] = a;
        else
            parent[a] = b;  // the root is the smallest index: groups keep the order of their first triangle
    }
};

struct WeldKey {
    std::int64_t x, y, z;
    bool operator==(const WeldKey&) const = default;
};
struct WeldHash {
    std::size_t operator()(const WeldKey& k) const {
        std::uint64_t h = std::uint64_t(k.x) * 0x9E3779B97F4A7C15ull;
        h ^= (std::uint64_t(k.y) + 0x7F4A7C15ull + (h << 6) + (h >> 2)) * 0xC2B2AE3D27D4EB4Full;
        h ^= (std::uint64_t(k.z) + 0x165667B1ull + (h << 6) + (h >> 2)) * 0x9E3779B97F4A7C15ull;
        return std::size_t(h);
    }
};

struct Tri {
    std::uint32_t v[3] = {0, 0, 0};
    V n{0, 1, 0};
    double area = 0;
    bool ok = false;
};

// One edge of a triangle whose neighbour belongs to another group: the unit of every adjacency question.
struct EdgeRec {
    int ga = -1, gb = -1;  // the group of the triangle that owns the directed edge, and of the one across it
    std::uint32_t va = 0, vb = 0;
    std::uint32_t tri = 0;
    int cls = 0;  // 0 flat (coplanar), 1 convex (an outer corner), 2 concave (an inner corner)
};

// A 2D search grid over the XZ plane for the vertical rays that find sky above and floor below.
struct TriGrid {
    double x0 = 0, z0 = 0, bin = 1;
    int nx = 1, nz = 1;
    bool ok = false;
    std::vector<std::vector<std::uint32_t>> cells;

    void build(const std::vector<std::uint32_t>& tris, const std::vector<Tri>& all, const std::vector<V>& pos,
               double minBin) {
        ok = false;
        cells.clear();
        if (tris.empty()) return;
        double ax = 1e300, bx = -1e300, az = 1e300, bz = -1e300;
        for (std::uint32_t t : tris)
            for (std::uint32_t v : all[t].v) {
                ax = std::min(ax, pos[v].x);
                bx = std::max(bx, pos[v].x);
                az = std::min(az, pos[v].z);
                bz = std::max(bz, pos[v].z);
            }
        x0 = ax;
        z0 = az;
        bin = std::max({minBin, (bx - ax) / kGridSide, (bz - az) / kGridSide, 1e-3});
        nx = int((bx - ax) / bin) + 1;
        nz = int((bz - az) / bin) + 1;
        cells.assign(std::size_t(nx) * std::size_t(nz), {});
        std::size_t entries = 0;
        for (std::uint32_t t : tris) {
            double tx0 = 1e300, tx1 = -1e300, tz0 = 1e300, tz1 = -1e300;
            for (std::uint32_t v : all[t].v) {
                tx0 = std::min(tx0, pos[v].x);
                tx1 = std::max(tx1, pos[v].x);
                tz0 = std::min(tz0, pos[v].z);
                tz1 = std::max(tz1, pos[v].z);
            }
            const int i0 = clampi(int((tx0 - x0) / bin), nx), i1 = clampi(int((tx1 - x0) / bin), nx);
            const int j0 = clampi(int((tz0 - z0) / bin), nz), j1 = clampi(int((tz1 - z0) / bin), nz);
            entries += std::size_t(i1 - i0 + 1) * std::size_t(j1 - j0 + 1);
            if (entries > kMaxGridEntries) {
                cells.clear();
                return;
            }
            for (int j = j0; j <= j1; ++j)
                for (int i = i0; i <= i1; ++i) cells[std::size_t(j) * std::size_t(nx) + std::size_t(i)].push_back(t);
        }
        ok = true;
    }
    static int clampi(int v, int n) { return std::max(0, std::min(n - 1, v)); }

    // Calls fn(y) with the height of every triangle of the grid that lies over (px, pz).
    template <class Fn>
    void over(double px, double pz, const std::vector<Tri>& all, const std::vector<V>& pos, Fn&& fn) const {
        if (!ok) return;
        const int i = int(std::floor((px - x0) / bin)), j = int(std::floor((pz - z0) / bin));
        if (i < 0 || j < 0 || i >= nx || j >= nz) return;
        for (std::uint32_t t : cells[std::size_t(j) * std::size_t(nx) + std::size_t(i)]) {
            const Tri& tr = all[t];
            const V a = pos[tr.v[0]], b = pos[tr.v[1]], c = pos[tr.v[2]];
            const double d = (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z);
            if (std::fabs(d) < 1e-12) continue;
            const double l1 = ((b.z - c.z) * (px - c.x) + (c.x - b.x) * (pz - c.z)) / d;
            const double l2 = ((c.z - a.z) * (px - c.x) + (a.x - c.x) * (pz - c.z)) / d;
            const double l3 = 1.0 - l1 - l2;
            constexpr double e = -1e-9;
            if (l1 < e || l2 < e || l3 < e) continue;
            fn(l1 * a.y + l2 * b.y + l3 * c.y);
        }
    }
};

bool is_floorish(LevelRole r) { return r == LevelRole::Floor || r == LevelRole::Tread || r == LevelRole::Ground; }

double signed_turn(double ax, double ay, double bx, double by) {
    return double(det::atan2(float(ax * by - ay * bx), float(ax * bx + ay * by)));
}

}  // namespace

const char* level_role_name(LevelRole role) {
    switch (role) {
        case LevelRole::Floor: return "floor";
        case LevelRole::Wall: return "wall";
        case LevelRole::Ceiling: return "ceiling";
        case LevelRole::Tread: return "tread";
        case LevelRole::Riser: return "riser";
        case LevelRole::Ground: return "ground";
        case LevelRole::Trim: return "trim";
    }
    return "wall";
}

std::vector<std::string> level_role_names() {
    std::vector<std::string> out;
    for (int i = 0; i <= int(LevelRole::Trim); ++i) out.push_back(level_role_name(LevelRole(i)));
    return out;
}

const char* level_trim_kind_name(LevelTrimKind kind) {
    switch (kind) {
        case LevelTrimKind::Skirting: return "skirting";
        case LevelTrimKind::Crown: return "crown";
        case LevelTrimKind::OuterCorner: return "outerCorner";
        case LevelTrimKind::OpeningFrame: return "openingFrame";
    }
    return "skirting";
}

Result<LevelRoleMesh> level_role_fold(const LevelDoc& doc) {
    LevelRoleMesh out;
    std::vector<LevelFoldItem> items;
    items.reserve(doc.brushes.size());
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        std::map<std::string, std::uint32_t, std::less<>> ids;
        LevelSlotOfFace slotOf = [&](std::string_view key) -> std::uint32_t {
            auto it = ids.find(key);
            if (it != ids.end()) return it->second;
            const std::uint32_t id = std::uint32_t(out.faces.size());
            out.faces.push_back({i, std::string(key)});
            ids.emplace(std::string(key), id);
            return id;
        };
        auto m = brush_mesh(doc.brushes[i], slotOf);
        if (!m) return Error{std::format("/brushes/{}: {}", i, m.error().message), m.error().hint};
        items.push_back({i, doc.brushes[i].mode, std::move(*m)});
    }
    auto folded = level_fold(items);
    if (!folded) return folded.error();
    out.mesh = std::move(*folded);
    return out;
}

Result<LevelRoles> level_surface_roles(const LevelDoc& doc, const LevelRoleOptions& options) {
    auto rm = level_role_fold(doc);
    if (!rm) return rm.error();
    return level_analyze_roles(doc, *rm, options);
}

Result<LevelRoles> level_analyze_roles(const LevelDoc& doc, const LevelRoleMesh& rm, const LevelRoleOptions& opt) {
    if (!(opt.slopeLimitDeg >= 0.0f && opt.slopeLimitDeg <= 89.0f))
        return Error{std::format("slopeLimitDeg is {}", opt.slopeLimitDeg),
                     "The slope limit is in degrees, 0..89 (the CharacterController3D default is 45)."};
    if (!(opt.stepMaxHeight >= 0.0f && opt.stepMaxHeight <= 2.0f))
        return Error{std::format("stepMaxHeight is {}", opt.stepMaxHeight),
                     "The tallest riser is in metres, 0..2 (default 0.5)."};
    const ModelMesh& m = rm.mesh;
    const std::size_t T = m.triangle_count();
    if (m.indices.size() % 3 != 0 || m.triParts.size() != T)
        return Error{std::format("the level mesh has {} indices and {} triParts", m.indices.size(), m.triParts.size()),
                     "Build it with level_role_fold: one triParts entry per triangle."};
    if (T > kLevelRoleMaxTriangles)
        return Error{
            std::format("the level has {} triangles; the role analysis handles at most {}", T, kLevelRoleMaxTriangles),
            "Analyse a smaller level, or split it into several *.level.json files."};
    for (std::size_t i = 0; i < m.indices.size(); ++i)
        if (m.indices[i] >= m.positions.size())
            return Error{std::format("index {} of the level mesh is out of range", i), "The mesh is corrupt."};
    for (std::size_t t = 0; t < T; ++t)
        if (m.triParts[t] >= rm.faces.size() || rm.faces[m.triParts[t]].brushIndex >= doc.brushes.size())
            return Error{std::format("triangle {} carries face id {} but the mesh has {} faces over {} brushes", t,
                                     m.triParts[t], rm.faces.size(), doc.brushes.size()),
                         "A triParts entry is an index of LevelRoleMesh::faces: use level_role_fold."};

    LevelRoles out;
    out.options = opt;
    out.triangles = T;
    const double cosLimit = double(det::cos(float(double(opt.slopeLimitDeg) * kRolePi / 180.0))) - 1.0e-3;

    // ---- weld, triangles, neighbours ----
    std::vector<V> pos;
    std::vector<std::uint32_t> weld(m.positions.size());
    {
        std::unordered_map<WeldKey, std::uint32_t, WeldHash> seen;
        seen.reserve(m.positions.size());
        for (std::size_t i = 0; i < m.positions.size(); ++i) {
            const V p = from_vec3(m.positions[i]);
            const WeldKey k{std::int64_t(std::llround(p.x * kWeld)), std::int64_t(std::llround(p.y * kWeld)),
                            std::int64_t(std::llround(p.z * kWeld))};
            auto [it, fresh] = seen.emplace(k, std::uint32_t(pos.size()));
            if (fresh) pos.push_back(p);
            weld[i] = it->second;
        }
    }
    std::vector<Tri> tris(T);
    std::unordered_map<std::uint64_t, std::uint32_t> directed;  // (a << 32 | b) -> tri * 3 + k
    directed.reserve(T * 3);
    for (std::size_t t = 0; t < T; ++t) {
        Tri& tr = tris[t];
        for (std::size_t k = 0; k < 3; ++k) tr.v[k] = weld[m.indices[t * 3 + k]];
        const V a = pos[tr.v[0]], b = pos[tr.v[1]], c = pos[tr.v[2]];
        const V n = cross(b - a, c - a);
        tr.area = 0.5 * len(n);
        tr.ok = tr.area > kMinDegenerateArea;
        if (!tr.ok) continue;
        tr.n = norm(n);
        for (std::size_t k = 0; k < 3; ++k)
            directed.emplace((std::uint64_t(tr.v[k]) << 32) | tr.v[(k + 1) % 3], std::uint32_t(t * 3 + k));
    }
    std::vector<std::int64_t> nb(T * 3, -1);  // the triangle across edge k of triangle t
    for (std::size_t t = 0; t < T; ++t) {
        if (!tris[t].ok) continue;
        for (std::size_t k = 0; k < 3; ++k) {
            auto it = directed.find((std::uint64_t(tris[t].v[(k + 1) % 3]) << 32) | tris[t].v[k]);
            if (it != directed.end()) nb[t * 3 + k] = it->second / 3;
        }
    }
    auto coplanar = [&](std::size_t t, std::size_t u) {
        if (dot(tris[t].n, tris[u].n) < kCoplanarNormal) return false;
        const V p0 = pos[tris[t].v[0]];
        for (std::uint32_t v : tris[u].v)
            if (std::fabs(dot(tris[t].n, pos[v] - p0)) > kCoplanarDistance) return false;
        return true;
    };

    // ---- surfaces: one brush face, connected, coplanar ----
    std::vector<int> surfOf(T, -1);
    {
        UnionFind uf(T);
        for (std::size_t t = 0; t < T; ++t) {
            if (!tris[t].ok) continue;
            for (std::size_t k = 0; k < 3; ++k) {
                const std::int64_t u = nb[t * 3 + k];
                if (u > std::int64_t(t) && m.triParts[t] == m.triParts[std::size_t(u)] && coplanar(t, std::size_t(u)))
                    uf.join(std::uint32_t(t), std::uint32_t(u));
            }
        }
        std::vector<int> rootSurf(T, -1);
        std::vector<V> normalSum;
        for (std::size_t t = 0; t < T; ++t) {
            if (!tris[t].ok) continue;
            const std::uint32_t r = uf.find(std::uint32_t(t));
            if (rootSurf[r] < 0) {
                rootSurf[r] = int(out.surfaces.size());
                LevelSurface s;
                const LevelFaceRef& f = rm.faces[m.triParts[t]];
                s.brushIndex = f.brushIndex;
                s.brushId = doc.brushes[f.brushIndex].id;
                s.faceKey = f.faceKey;
                s.slot = level_face_material(doc.brushes[f.brushIndex], f.faceKey);
                s.bmin = {1e30f, 1e30f, 1e30f};
                s.bmax = {-1e30f, -1e30f, -1e30f};
                out.surfaces.push_back(std::move(s));
                normalSum.push_back({});
            }
            const int si = rootSurf[r];
            surfOf[t] = si;
            LevelSurface& s = out.surfaces[std::size_t(si)];
            s.area += tris[t].area;
            ++s.triangles;
            normalSum[std::size_t(si)] = normalSum[std::size_t(si)] + tris[t].n * tris[t].area;
            for (std::uint32_t v : tris[t].v) {
                const Vec3 p = to_vec3(pos[v]);
                s.bmin = {std::min(s.bmin.x, p.x), std::min(s.bmin.y, p.y), std::min(s.bmin.z, p.z)};
                s.bmax = {std::max(s.bmax.x, p.x), std::max(s.bmax.y, p.y), std::max(s.bmax.z, p.z)};
            }
        }
        for (std::size_t i = 0; i < out.surfaces.size(); ++i) out.surfaces[i].normal = to_vec3(norm(normalSum[i]));
    }
    const std::size_t S = out.surfaces.size();

    // ---- base roles ----
    std::vector<bool> hasTrimTag(S, false);
    for (std::size_t i = 0; i < S; ++i) {
        LevelSurface& s = out.surfaces[i];
        const LevelBrush& b = doc.brushes[s.brushIndex];
        hasTrimTag[i] = std::find(b.tags.begin(), b.tags.end(), kLevelTrimTag) != b.tags.end();
        if (hasTrimTag[i])
            s.role = LevelRole::Trim;
        else if (s.normal.y >= cosLimit)
            s.role = LevelRole::Floor;
        else if (s.normal.y <= -cosLimit)
            s.role = LevelRole::Ceiling;
        else
            s.role = LevelRole::Wall;
        if (hasTrimTag[i]) continue;
        if (b.kind == LevelBrushKind::Stairs) {
            if (s.role == LevelRole::Floor && starts_with(s.faceKey, "tread")) s.role = LevelRole::Tread;
            if (s.role == LevelRole::Wall && starts_with(s.faceKey, "riser")) s.role = LevelRole::Riser;
        }
    }

    // The edges between two ids (surfaces or groups) as records, in triangle order: deterministic.
    auto edge_records = [&](const std::vector<int>& idOf) {
        std::vector<EdgeRec> recs;
        for (std::size_t t = 0; t < T; ++t) {
            if (!tris[t].ok || idOf[t] < 0) continue;
            for (std::size_t k = 0; k < 3; ++k) {
                const std::int64_t u = nb[t * 3 + k];
                if (u < 0 || idOf[std::size_t(u)] < 0 || idOf[std::size_t(u)] == idOf[t]) continue;
                EdgeRec e;
                e.ga = idOf[t];
                e.gb = idOf[std::size_t(u)];
                e.va = tris[t].v[k];
                e.vb = tris[t].v[(k + 1) % 3];
                e.tri = std::uint32_t(t);
                const double d = dot(tris[std::size_t(u)].n, pos[tris[t].v[(k + 2) % 3]] - pos[e.va]);
                e.cls = d < -kConvexEps ? 1 : (d > kConvexEps ? 2 : 0);
                recs.push_back(e);
            }
        }
        return recs;
    };
    auto edge_len = [&](const EdgeRec& e) { return len(pos[e.vb] - pos[e.va]); };

    // ---- steps: a low wall between two floors is a riser, a floor at its top is a tread ----
    {
        const std::vector<EdgeRec> recs = edge_records(surfOf);
        std::vector<LevelRole> base(S);
        for (std::size_t i = 0; i < S; ++i) base[i] = out.surfaces[i].role;
        std::vector<double> bottom(S, 0.0), top(S, 0.0);
        std::vector<bool> riser(S, false);
        for (const EdgeRec& e : recs) {
            const std::size_t a = std::size_t(e.ga);
            const LevelSurface& s = out.surfaces[a];
            if (base[a] != LevelRole::Wall || hasTrimTag[a] || !is_floorish(base[std::size_t(e.gb)])) continue;
            if (s.bmax.y - s.bmin.y > opt.stepMaxHeight || s.bmax.y - s.bmin.y < 0.02 || std::fabs(s.normal.y) > 0.1f)
                continue;
            const double ymid = 0.5 * (pos[e.va].y + pos[e.vb].y), l = edge_len(e);
            if (e.cls == 2 && std::fabs(ymid - s.bmin.y) < 0.02) bottom[a] += l;
            if (e.cls == 1 && std::fabs(ymid - s.bmax.y) < 0.02) top[a] += l;
        }
        for (std::size_t i = 0; i < S; ++i)
            if (base[i] == LevelRole::Wall && bottom[i] >= 0.1 && top[i] >= 0.1) {
                out.surfaces[i].role = LevelRole::Riser;
                riser[i] = true;
            }
        for (const EdgeRec& e : recs) {
            const std::size_t a = std::size_t(e.ga);
            if (base[a] == LevelRole::Floor && e.cls == 1 && riser[std::size_t(e.gb)] && edge_len(e) >= 0.1 &&
                out.surfaces[a].normal.y > 0.99f)
                out.surfaces[a].role = LevelRole::Tread;
        }
    }

    // ---- ground: a floor with open sky over it ----
    {
        // cover is anything that faces down: a ceiling, or the underside of a roof steeper than the slope limit
        std::vector<std::uint32_t> ceilingTris;
        for (std::size_t t = 0; t < T; ++t)
            if (surfOf[t] >= 0 && tris[t].n.y < -0.05) ceilingTris.push_back(std::uint32_t(t));
        TriGrid sky;
        sky.build(ceilingTris, tris, pos, std::max(1.0, double(doc.cellSize) * 0.5));
        if (!ceilingTris.empty() && !sky.ok)
            out.notes.push_back("The level has too many ceiling triangles for the open-sky test: no surface is called "
                                "ground.");
        else {
            std::vector<double> openArea(S, 0.0);
            for (std::size_t t = 0; t < T; ++t) {
                const int si = surfOf[t];
                if (si < 0 || out.surfaces[std::size_t(si)].role != LevelRole::Floor) continue;
                const V c = (pos[tris[t].v[0]] + pos[tris[t].v[1]] + pos[tris[t].v[2]]) * (1.0 / 3.0);
                bool covered = false;
                sky.over(c.x, c.z, tris, pos, [&](double y) { covered = covered || y > c.y + 0.01; });
                if (!covered) openArea[std::size_t(si)] += tris[t].area;
            }
            for (std::size_t i = 0; i < S; ++i)
                if (out.surfaces[i].role == LevelRole::Floor && openArea[i] >= 0.5 * out.surfaces[i].area)
                    out.surfaces[i].role = LevelRole::Ground;
        }
    }

    // ---- groups: coplanar, connected surfaces of one role ----
    std::vector<int> groupOf(T, -1);
    std::vector<LevelRole> groupRole;
    std::vector<std::size_t> groupSpan, groupRegion;  // index into spans / regions (npos when the other kind)
    {
        UnionFind uf(T);
        for (std::size_t t = 0; t < T; ++t) {
            if (!tris[t].ok) continue;
            for (std::size_t k = 0; k < 3; ++k) {
                const std::int64_t u = nb[t * 3 + k];
                if (u > std::int64_t(t) &&
                    out.surfaces[std::size_t(surfOf[t])].role ==
                        out.surfaces[std::size_t(surfOf[std::size_t(u)])].role &&
                    coplanar(t, std::size_t(u)))
                    uf.join(std::uint32_t(t), std::uint32_t(u));
            }
        }
        std::vector<int> rootGroup(T, -1);
        for (std::size_t t = 0; t < T; ++t) {
            if (!tris[t].ok) continue;
            const std::uint32_t r = uf.find(std::uint32_t(t));
            if (rootGroup[r] < 0) {
                rootGroup[r] = int(groupRole.size());
                groupRole.push_back(out.surfaces[std::size_t(surfOf[t])].role);
            }
            groupOf[t] = rootGroup[r];
        }
    }
    const std::size_t G = groupRole.size();
    constexpr std::size_t npos = std::size_t(-1);
    groupSpan.assign(G, npos);
    groupRegion.assign(G, npos);
    struct GroupAcc {
        std::vector<std::size_t> surfaces;
        double area = 0;
        V normalSum{};
        V bmin{1e30, 1e30, 1e30}, bmax{-1e30, -1e30, -1e30};
    };
    std::vector<GroupAcc> acc(G);
    for (std::size_t t = 0; t < T; ++t) {
        if (groupOf[t] < 0) continue;
        GroupAcc& a = acc[std::size_t(groupOf[t])];
        const std::size_t si = std::size_t(surfOf[t]);
        if (a.surfaces.empty() || a.surfaces.back() != si) {
            if (std::find(a.surfaces.begin(), a.surfaces.end(), si) == a.surfaces.end()) a.surfaces.push_back(si);
        }
        a.area += tris[t].area;
        a.normalSum = a.normalSum + tris[t].n * tris[t].area;
        for (std::uint32_t v : tris[t].v) {
            const V p = pos[v];
            a.bmin = {std::min(a.bmin.x, p.x), std::min(a.bmin.y, p.y), std::min(a.bmin.z, p.z)};
            a.bmax = {std::max(a.bmax.x, p.x), std::max(a.bmax.y, p.y), std::max(a.bmax.z, p.z)};
        }
    }
    for (std::size_t g = 0; g < G; ++g) {
        std::sort(acc[g].surfaces.begin(), acc[g].surfaces.end());
        if (groupRole[g] == LevelRole::Wall) {
            groupSpan[g] = out.spans.size();
            LevelWallSpan sp;
            sp.surfaces = acc[g].surfaces;
            sp.area = acc[g].area;
            sp.bmin = to_vec3(acc[g].bmin);
            sp.bmax = to_vec3(acc[g].bmax);
            sp.normal = to_vec3(norm(acc[g].normalSum));
            for (std::size_t si : sp.surfaces) out.surfaces[si].span = int(out.spans.size());
            out.spans.push_back(std::move(sp));
        } else {
            groupRegion[g] = out.regions.size();
            LevelRegion r;
            r.role = groupRole[g];
            r.surfaces = acc[g].surfaces;
            r.area = acc[g].area;
            r.bmin = to_vec3(acc[g].bmin);
            r.bmax = to_vec3(acc[g].bmax);
            r.normal = to_vec3(norm(acc[g].normalSum));
            for (std::size_t si : r.surfaces) out.surfaces[si].region = int(out.regions.size());
            out.regions.push_back(std::move(r));
        }
    }

    // ---- adjacency between groups ----
    const std::vector<EdgeRec> recs = edge_records(groupOf);
    std::vector<std::vector<std::uint32_t>> edgesOfGroup(G);
    for (std::size_t i = 0; i < recs.size(); ++i) edgesOfGroup[std::size_t(recs[i].ga)].push_back(std::uint32_t(i));
    std::vector<bool> groupNearOpening(G, false);
    // The part of a jamb's depth the opening's frame edges cover, along the horizontal normal of the span the opening is in (the first
    // one that touched the group): a real jamb reaches exactly from the front frame edge to the back one, a face that goes on beyond
    // them is a wall the jamb is flush with (a door against a corner) and is not a reveal.
    std::vector<V> groupFrameNh(G, V{});
    std::vector<double> groupFrameLo(G, 1e30), groupFrameHi(G, -1e30);

    // ---- span frames, openings and frame trims ----
    std::vector<std::vector<std::uint32_t>> groupTris(G);
    for (std::size_t t = 0; t < T; ++t)
        if (groupOf[t] >= 0) groupTris[std::size_t(groupOf[t])].push_back(std::uint32_t(t));
    std::vector<V> spanNormalH(out.spans.size()), spanAlong(out.spans.size());
    for (std::size_t g = 0; g < G; ++g) {
        if (groupSpan[g] == npos) continue;
        const std::size_t si = groupSpan[g];
        LevelWallSpan& sp = out.spans[si];
        const V n = from_vec3(sp.normal);
        const V nh = norm(V{n.x, 0, n.z});
        const V along = norm(cross(V{0, 1, 0}, nh));
        spanNormalH[si] = nh;
        spanAlong[si] = along;
        sp.normal = to_vec3(nh);
        sp.along = to_vec3(along);
        double u0 = 1e30, u1 = -1e30;
        for (std::uint32_t t : groupTris[g])
            for (std::uint32_t v : tris[t].v) {
                const double u = dot(pos[v], along);
                u0 = std::min(u0, u);
                u1 = std::max(u1, u);
            }
        sp.length = u1 - u0;
        sp.height = double(sp.bmax.y) - double(sp.bmin.y);
        // the point of the plane at u = u0 and the lowest y: a vertex moved along `along` and down, then back onto the plane
        const V v0 = pos[tris[groupTris[g].front()].v[0]];
        V p = v0 + along * (u0 - dot(v0, along)) + V{0, double(sp.bmin.y) - v0.y, 0};
        const double dn = dot(n, nh);
        if (std::fabs(dn) > 1e-6) p = p + nh * (-dot(n, p - v0) / dn);
        sp.origin = to_vec3(p);
    }

    struct Run {
        int cls = 0;
        std::vector<std::uint32_t> edges;
        V a, b, dir;
    };
    for (std::size_t g = 0; g < G; ++g) {
        if (groupSpan[g] == npos) continue;
        const std::size_t si = groupSpan[g];
        const V along = spanAlong[si], nh = spanNormalH[si];
        // chain the directed boundary edges into loops
        const std::vector<std::uint32_t>& list = edgesOfGroup[g];
        std::unordered_map<std::uint32_t, std::vector<std::uint32_t>> startingAt;
        for (std::uint32_t ei : list) startingAt[recs[ei].va].push_back(ei);
        std::vector<bool> used(recs.size(), false);
        for (std::uint32_t first : list) {
            if (used[first]) continue;
            std::vector<std::uint32_t> loop;
            std::uint32_t cur = first;
            while (true) {
                used[cur] = true;
                loop.push_back(cur);
                std::uint32_t next = std::uint32_t(-1);
                auto it = startingAt.find(recs[cur].vb);
                if (it != startingAt.end())
                    for (std::uint32_t c : it->second)
                        if (!used[c]) {
                            next = c;
                            break;
                        }
                if (next == std::uint32_t(-1)) break;
                cur = next;
            }
            // runs of straight edges of one class
            std::vector<Run> runs;
            for (std::uint32_t ei : loop) {
                const EdgeRec& e = recs[ei];
                const V a = pos[e.va], b = pos[e.vb];
                const V d = norm(b - a);
                if (len(b - a) < 1e-6) continue;
                if (!runs.empty() && runs.back().cls == e.cls && dot(runs.back().dir, d) > 0.99999) {
                    runs.back().b = b;
                    runs.back().edges.push_back(ei);
                } else
                    runs.push_back({e.cls, {ei}, a, b, d});
            }
            if (runs.empty()) continue;
            // a closed loop that started in the middle of a straight side has that side as its last and first run
            if (runs.size() > 1 && recs[loop.back()].vb == recs[loop.front()].va &&
                runs.back().cls == runs.front().cls && dot(runs.back().dir, runs.front().dir) > 0.99999) {
                runs.back().b = runs.front().b;
                runs.back().edges.insert(runs.back().edges.end(), runs.front().edges.begin(), runs.front().edges.end());
                runs.erase(runs.begin());
            }
            // chains of convex runs between joints
            std::vector<std::vector<std::size_t>> chains;
            bool closed = false;
            std::size_t joint = runs.size();
            for (std::size_t r = 0; r < runs.size(); ++r)
                if (runs[r].cls != 1) {
                    joint = r;
                    break;
                }
            if (joint == runs.size()) {
                closed = true;
                std::vector<std::size_t> all(runs.size());
                std::iota(all.begin(), all.end(), std::size_t(0));
                chains.push_back(std::move(all));
            } else {
                std::vector<std::size_t> chain;
                for (std::size_t k = 1; k <= runs.size(); ++k) {
                    const std::size_t r = (joint + k) % runs.size();
                    if (runs[r].cls == 1)
                        chain.push_back(r);
                    else if (!chain.empty()) {
                        chains.push_back(std::move(chain));
                        chain.clear();
                    }
                }
                if (!chain.empty()) chains.push_back(std::move(chain));
            }
            for (const std::vector<std::size_t>& chain : chains) {
                double turn = 0;
                const std::size_t pairs = closed ? chain.size() : chain.size() - 1;
                for (std::size_t k = 0; k < pairs; ++k) {
                    const V d0 = runs[chain[k]].dir, d1 = runs[chain[(k + 1) % chain.size()]].dir;
                    turn += signed_turn(dot(d0, along), d0.y, dot(d1, along), d1.y);
                }
                if (turn > -0.5) continue;  // the span's own free edge (top, end), not an opening
                LevelOpening op;
                op.door = !closed;
                op.uMin = 1e30;
                op.yMin = 1e30;
                op.uMax = -1e30;
                op.yMax = -1e30;
                const double uBase = dot(from_vec3(out.spans[si].origin), along);
                const double yBase = double(out.spans[si].origin.y);
                auto take = [&](V p) {
                    const double u = dot(p, along) - uBase;
                    op.uMin = std::min(op.uMin, u);
                    op.uMax = std::max(op.uMax, u);
                    op.yMin = std::min(op.yMin, p.y - yBase);
                    op.yMax = std::max(op.yMax, p.y - yBase);
                };
                for (std::size_t r : chain) {
                    take(runs[r].a);
                    take(runs[r].b);
                }
                const int opIndex = int(out.spans[si].openings.size());
                for (std::size_t r : chain) {
                    LevelTrim tr;
                    tr.kind = LevelTrimKind::OpeningFrame;
                    tr.start = to_vec3(runs[r].a);
                    tr.end = to_vec3(runs[r].b);
                    tr.length = len(runs[r].b - runs[r].a);
                    tr.facing = to_vec3(nh);
                    tr.span = si;
                    tr.opening = opIndex;
                    out.trims.push_back(tr);
                    for (std::uint32_t ei : runs[r].edges) {
                        const std::size_t jg = std::size_t(recs[ei].gb);
                        groupNearOpening[jg] = true;
                        if (len(groupFrameNh[jg]) == 0.0) groupFrameNh[jg] = nh;
                        for (std::uint32_t v : {recs[ei].va, recs[ei].vb}) {
                            const double c = dot(pos[v], groupFrameNh[jg]);
                            groupFrameLo[jg] = std::min(groupFrameLo[jg], c);
                            groupFrameHi[jg] = std::max(groupFrameHi[jg], c);
                        }
                    }
                }
                out.spans[si].openings.push_back(op);
            }
        }
    }

    // the sides of an opening are framed by its strips: no skirting, crown or corners on them
    for (std::size_t g = 0; g < G; ++g) {
        if (groupSpan[g] == npos || !groupNearOpening[g]) continue;
        double lo = 1e30, hi = -1e30;
        for (std::uint32_t t : groupTris[g])
            for (std::uint32_t v : tris[t].v) {
                const double c = dot(pos[v], groupFrameNh[g]);
                lo = std::min(lo, c);
                hi = std::max(hi, c);
            }
        if (lo >= groupFrameLo[g] - 2.0e-3 && hi <= groupFrameHi[g] + 2.0e-3) out.spans[groupSpan[g]].reveal = true;
    }

    // ---- skirting, crown and corners from the edges between groups ----
    {
        struct Seg {
            V a, b;
        };
        using Key = std::tuple<int, int, int>;  // kind (0 skirting, 1 crown, 2 inner, 3 outer), group a, group b
        std::map<Key, std::vector<Seg>> segs;
        for (const EdgeRec& e : recs) {
            if (e.cls == 0 || groupRole[std::size_t(e.ga)] != LevelRole::Wall) continue;
            if (out.spans[groupSpan[std::size_t(e.ga)]].reveal) continue;
            const V a = pos[e.va], b = pos[e.vb];
            if (len(b - a) < 1e-6) continue;
            const LevelRole other = groupRole[std::size_t(e.gb)];
            if (e.cls == 2 && is_floorish(other))
                segs[{0, e.ga, e.gb}].push_back({a, b});
            else if (e.cls == 2 && other == LevelRole::Ceiling)
                segs[{1, e.ga, e.gb}].push_back({a, b});
            else if (other == LevelRole::Wall && e.ga < e.gb && !out.spans[groupSpan[std::size_t(e.gb)]].reveal &&
                     std::fabs(norm(b - a).y) > 0.9)
                segs[{e.cls == 2 ? 2 : 3, e.ga, e.gb}].push_back({a, b});
        }
        for (auto& [key, list] : segs) {
            const int kind = std::get<0>(key);
            const std::size_t ga = std::size_t(std::get<1>(key)), gb = std::size_t(std::get<2>(key));
            const std::size_t sa = groupSpan[ga];
            const V dir = kind <= 1 ? spanAlong[sa] : V{0, 1, 0};
            for (Seg& s : list)
                if (dot(s.a, dir) > dot(s.b, dir)) std::swap(s.a, s.b);
            std::sort(list.begin(), list.end(),
                      [&](const Seg& x, const Seg& y) { return dot(x.a, dir) < dot(y.a, dir); });
            std::vector<Seg> merged;
            for (const Seg& s : list) {
                if (!merged.empty() && dot(s.a, dir) <= dot(merged.back().b, dir) + 2.0e-3) {
                    if (dot(s.b, dir) > dot(merged.back().b, dir)) merged.back().b = s.b;
                } else
                    merged.push_back(s);
            }
            for (const Seg& s : merged) {
                const double l = len(s.b - s.a);
                if (l < kLevelRoleMinEdgeLength) continue;
                if (kind >= 2) {
                    LevelCorner c;
                    c.kind = kind == 2 ? LevelCornerKind::Inner : LevelCornerKind::Outer;
                    c.base = to_vec3(s.a);
                    c.height = l;
                    c.spanA = sa;
                    c.spanB = groupSpan[gb];
                    out.corners.push_back(c);
                }
                if (kind == 2) continue;
                LevelTrim tr;
                tr.kind = kind == 0   ? LevelTrimKind::Skirting
                          : kind == 1 ? LevelTrimKind::Crown
                                      : LevelTrimKind::OuterCorner;
                tr.start = to_vec3(s.a);
                tr.end = to_vec3(s.b);
                tr.length = l;
                tr.span = sa;
                if (kind == 3) {
                    tr.otherSpan = int(groupSpan[gb]);
                    tr.facing = to_vec3(norm(spanNormalH[sa] + spanNormalH[groupSpan[gb]]));
                } else
                    tr.facing = to_vec3(spanNormalH[sa]);
                out.trims.push_back(tr);
            }
        }
        // a stable order: kind, span, position
        std::stable_sort(out.trims.begin(), out.trims.end(), [](const LevelTrim& a, const LevelTrim& b) {
            return std::tuple(int(a.kind), a.span) < std::tuple(int(b.kind), b.span);
        });
    }

    // ---- openings mark the surfaces next to them; heights above the floor ----
    for (std::size_t i = 0; i < S; ++i) {
        LevelSurface& s = out.surfaces[i];
        if (s.span >= 0 && !out.spans[std::size_t(s.span)].openings.empty()) s.nearOpening = true;
    }
    for (std::size_t g = 0; g < G; ++g) {
        if (!groupNearOpening[g]) continue;
        const std::vector<std::size_t>& members =
            groupSpan[g] != npos ? out.spans[groupSpan[g]].surfaces : out.regions[groupRegion[g]].surfaces;
        for (std::size_t si : members) out.surfaces[si].nearOpening = true;
    }
    {
        std::vector<std::uint32_t> floorTris;
        for (std::size_t t = 0; t < T; ++t)
            if (surfOf[t] >= 0 && is_floorish(out.surfaces[std::size_t(surfOf[t])].role))
                floorTris.push_back(std::uint32_t(t));
        TriGrid floors;
        floors.build(floorTris, tris, pos, std::max(1.0, double(doc.cellSize) * 0.5));
        if (!floorTris.empty() && !floors.ok)
            out.notes.push_back("The level has too many floor triangles for the height-above-floor test: "
                                "heightAboveFloor is empty.");
        std::vector<V> centroid(S);
        std::vector<double> centroidWeight(S, 0.0);
        for (std::size_t t = 0; t < T; ++t) {
            if (surfOf[t] < 0) continue;
            const std::size_t si = std::size_t(surfOf[t]);
            centroid[si] =
                centroid[si] + (pos[tris[t].v[0]] + pos[tris[t].v[1]] + pos[tris[t].v[2]]) * (tris[t].area / 3.0);
            centroidWeight[si] += tris[t].area;
        }
        std::vector<bool> onFloor(S, false);
        for (const EdgeRec& e : edge_records(surfOf)) {
            const LevelSurface& s = out.surfaces[std::size_t(e.ga)];
            if (e.cls == 2 && is_floorish(out.surfaces[std::size_t(e.gb)].role) && !is_floorish(s.role) &&
                std::fabs(0.5 * (pos[e.va].y + pos[e.vb].y) - s.bmin.y) < 0.02)
                onFloor[std::size_t(e.ga)] = true;
        }
        for (std::size_t i = 0; i < S; ++i) {
            LevelSurface& s = out.surfaces[i];
            if (is_floorish(s.role)) {
                s.heightAboveFloor = 0.0;
                continue;
            }
            if (onFloor[i]) {
                s.heightAboveFloor = 0.0;
                continue;
            }
            if (!floors.ok || centroidWeight[i] <= 0) continue;
            const V c = centroid[i] * (1.0 / centroidWeight[i]) + norm(V{s.normal.x, 0, s.normal.z}) * 0.05;
            const double y = double(s.bmin.y) + 0.02;
            double best = -1e30;
            floors.over(c.x, c.z, tris, pos, [&](double fy) {
                if (fy <= y) best = std::max(best, fy);
            });
            if (best > -1e29) s.heightAboveFloor = std::max(0.0, double(s.bmin.y) - best);
        }
    }
    return out;
}

std::vector<LevelFaceRole> level_face_roles(const LevelDoc& doc, const LevelRoles& roles) {
    std::map<std::pair<std::size_t, std::string>, std::vector<std::size_t>> byFace;
    for (std::size_t i = 0; i < roles.surfaces.size(); ++i)
        byFace[{roles.surfaces[i].brushIndex, roles.surfaces[i].faceKey}].push_back(i);
    std::vector<LevelFaceRole> out;
    for (std::size_t b = 0; b < doc.brushes.size(); ++b)
        for (const std::string& key : level_face_keys(doc.brushes[b])) {
            LevelFaceRole f;
            f.brushIndex = b;
            f.brushId = doc.brushes[b].id;
            f.faceKey = key;
            f.slot = level_face_material(doc.brushes[b], key);
            double byRole[int(LevelRole::Trim) + 1] = {};
            auto it = byFace.find({b, key});
            if (it != byFace.end())
                for (std::size_t si : it->second) {
                    const LevelSurface& s = roles.surfaces[si];
                    byRole[int(s.role)] += s.area;
                    f.area += s.area;
                    ++f.surfaces;
                }
            double best = 0;
            for (int r = 0; r <= int(LevelRole::Trim); ++r) {
                if (byRole[r] <= 0) continue;
                f.areaByRole.push_back({LevelRole(r), byRole[r]});
                if (byRole[r] > best) {
                    best = byRole[r];
                    f.role = LevelRole(r);
                }
            }
            out.push_back(std::move(f));
        }
    return out;
}

float level_texel_target(const LevelDoc& doc, std::optional<double> styleGuide) {
    if (doc.texelsPerMetre != kLevelDefaultTexelsPerMetre) return doc.texelsPerMetre;
    if (styleGuide && *styleGuide >= 1.0 && *styleGuide <= 8192.0) return float(*styleGuide);
    return kLevelDefaultTexelsPerMetre;
}

Vec2 level_density_scale(const LevelMaterial& slot, LevelTextureSize texture, float texelsPerMetre) {
    auto one = [&](int pixels, float current) {
        const double mag = double(pixels) / (double(texelsPerMetre) * double(slot.metresPerTile));
        const float clamped = float(std::clamp(mag, 0.01, 100.0));
        return current < 0 ? -clamped : clamped;
    };
    return {one(texture.width, slot.scale.x), one(texture.height, slot.scale.y)};
}

float level_density_metres_per_tile(LevelTextureSize texture, float texelsPerMetre) {
    return float(std::clamp(double(texture.width) / double(texelsPerMetre), 0.01, 1000.0));
}

std::vector<LevelDensityIssue> level_density_issues(const LevelDoc& doc, const LevelTextureSizeOf& sizeOf,
                                                    float texelsPerMetre, float tolerance) {
    std::vector<LevelDensityIssue> out;
    for (std::size_t i = 0; i < doc.materials.size(); ++i) {
        const LevelMaterial& m = doc.materials[i];
        const auto size = sizeOf ? sizeOf(m) : std::nullopt;
        if (!size || size->width <= 0 || size->height <= 0) continue;
        const double tu = double(size->width) / (double(m.metresPerTile) * std::fabs(double(m.scale.x)));
        const double tv = double(size->height) / (double(m.metresPerTile) * std::fabs(double(m.scale.y)));
        const double want = texelsPerMetre;
        if (std::fabs(tu - want) <= want * tolerance && std::fabs(tv - want) <= want * tolerance) continue;
        LevelDensityIssue is;
        is.slotIndex = i;
        is.slot = m.name;
        is.texelsU = std::round(tu * 10.0) / 10.0;
        is.texelsV = std::round(tv * 10.0) / 10.0;
        is.wanted = want;
        is.suggestedScale = level_density_scale(m, *size, texelsPerMetre);
        is.suggestedMetresPerTile = level_density_metres_per_tile(*size, texelsPerMetre);
        is.message =
            std::format("/materials/{}: slot '{}' has {:.1f} x {:.1f} texels per metre but the level wants {:.1f} "
                        "(a {}x{} texture, metresPerTile {}, scale [{}, {}])",
                        i, m.name, tu, tv, want, size->width, size->height, m.metresPerTile, m.scale.x, m.scale.y);
        is.hint = std::format("Set metresPerTile to {:.3f} with scale [1, 1], or keep metresPerTile and set scale to "
                              "[{:.3f}, {:.3f}], so every surface has the same density.",
                              is.suggestedMetresPerTile, is.suggestedScale.x, is.suggestedScale.y);
        out.push_back(std::move(is));
    }
    return out;
}

}  // namespace fa
