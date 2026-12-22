// The brush kernel of level documents (M113.1a): see level_brush.h for what each function promises.
#include "fa/scene/level_brush.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <map>
#include <string>

#include "fa/core/det_math.h"
#include "fa/scene/model_modifiers.h"
#include "model_mesh_ops.h"

namespace fa {

LevelSlotOfFace level_slot_function(const LevelDoc& doc, const LevelBrush& brush) {
    // Copies what it needs: the function outlives neither the document nor the brush in a caller that edits them.
    std::vector<std::string> names;
    names.reserve(doc.materials.size());
    for (const LevelMaterial& m : doc.materials) names.push_back(m.name);
    return [names = std::move(names), brush](std::string_view faceKey) -> std::uint32_t {
        const std::string slot = level_face_material(brush, faceKey);
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == slot) return std::uint32_t(i);
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == "default") return std::uint32_t(i);
        return 0;
    };
}

namespace {

// ---- faces: a polygon in local space, wound so that it faces `hint`, triangulated and appended ----

Vec3 newell_normal(const std::vector<Vec3>& p) {
    double nx = 0, ny = 0, nz = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const Vec3& a = p[i];
        const Vec3& b = p[(i + 1) % p.size()];
        nx += (double(a.y) - double(b.y)) * (double(a.z) + double(b.z));
        ny += (double(a.z) - double(b.z)) * (double(a.x) + double(b.x));
        nz += (double(a.x) - double(b.x)) * (double(a.y) + double(b.y));
    }
    return Vec3{float(nx), float(ny), float(nz)};
}

using Tri = std::array<std::uint32_t, 3>;

// Ear clipping of a simple polygon (concave allowed), counter-clockwise around `normal`.
std::vector<Tri> ear_clip(const std::vector<Vec3>& p, Vec3 normal) {
    const std::size_t n = p.size();
    // The 2D projection that keeps the winding: counter-clockwise around `normal` is counter-clockwise in (a, b).
    const float ax = std::fabs(normal.x), ay = std::fabs(normal.y), az = std::fabs(normal.z);
    std::vector<std::array<double, 2>> q(n);
    for (std::size_t i = 0; i < n; ++i) {
        if (ax >= ay && ax >= az)
            q[i] = normal.x > 0 ? std::array<double, 2>{p[i].y, p[i].z} : std::array<double, 2>{p[i].z, p[i].y};
        else if (ay >= az)
            q[i] = normal.y > 0 ? std::array<double, 2>{p[i].z, p[i].x} : std::array<double, 2>{p[i].x, p[i].z};
        else
            q[i] = normal.z > 0 ? std::array<double, 2>{p[i].x, p[i].y} : std::array<double, 2>{p[i].y, p[i].x};
    }
    auto cross2 = [&](std::uint32_t a, std::uint32_t b, std::uint32_t c) {
        return (q[b][0] - q[a][0]) * (q[c][1] - q[a][1]) - (q[b][1] - q[a][1]) * (q[c][0] - q[a][0]);
    };
    std::vector<std::uint32_t> idx(n);
    for (std::size_t i = 0; i < n; ++i) idx[i] = std::uint32_t(i);
    std::vector<Tri> out;
    out.reserve(n);
    const double eps = 1e-12;  // inside tests
    // An ear must be bigger than what add_face drops (|cross| < 1e-7), or the cap would get a hole.
    const double kMinEar = 1e-6;
    while (idx.size() > 3) {
        const std::size_t m = idx.size();
        std::size_t best = m, fallback = 0;
        double fallbackCross = -1e300;
        for (std::size_t i = 0; i < m && best == m; ++i) {
            const std::uint32_t a = idx[(i + m - 1) % m], b = idx[i], c = idx[(i + 1) % m];
            const double cr = cross2(a, b, c);
            if (cr > fallbackCross) {
                fallbackCross = cr;
                fallback = i;
            }
            if (cr <= kMinEar) continue;
            bool inside = false;
            for (std::size_t k = 0; k < m && !inside; ++k) {
                const std::uint32_t d = idx[k];
                if (d == a || d == b || d == c) continue;
                if ((q[d][0] == q[a][0] && q[d][1] == q[a][1]) || (q[d][0] == q[b][0] && q[d][1] == q[b][1]) ||
                    (q[d][0] == q[c][0] && q[d][1] == q[c][1]))
                    continue;
                if (cross2(a, b, d) >= -eps && cross2(b, c, d) >= -eps && cross2(c, a, d) >= -eps) inside = true;
            }
            if (!inside) best = i;
        }
        if (best == m) best = fallback;  // degenerate input: clip the most convex corner, never loop forever
        out.push_back({idx[(best + m - 1) % m], idx[best], idx[(best + 1) % m]});
        idx.erase(idx.begin() + std::ptrdiff_t(best));
    }
    out.push_back({idx[0], idx[1], idx[2]});
    return out;
}

std::vector<Tri> triangulate(const std::vector<Vec3>& p, Vec3 normal) {
    if (p.size() == 3) return {{0, 1, 2}};
    if (p.size() == 4) {
        // A flat quad is the same either way; a bent one (a moved corner) is split along the shorter diagonal.
        if (length_sq(p[0] - p[2]) <= length_sq(p[1] - p[3])) return {{0, 1, 2}, {0, 2, 3}};
        return {{0, 1, 3}, {1, 2, 3}};
    }
    return ear_clip(p, normal);
}

struct Builder {
    ModelMesh mesh;
    const LevelSlotOfFace* slotOf = nullptr;

    // `fanApex` >= 0: triangulate as a fan from that point (it must see every other point; the staircase sides, whose noses lie on one
    // line, would otherwise give ear clipping a zero-area ear that opens the surface).
    void add_face(std::string_view key, std::vector<Vec3> pts, Vec3 hint, std::uint32_t partOverride = UINT32_MAX,
                  int fanApex = -1) {
        // Drop repeated points (a doorway as high as its half circle starts at the floor twice).
        std::vector<Vec3> p;
        p.reserve(pts.size());
        for (const Vec3& v : pts)
            if (p.empty() || length_sq(v - p.back()) > 1e-12f) p.push_back(v);
        while (p.size() > 1 && length_sq(p.front() - p.back()) <= 1e-12f) p.pop_back();
        if (p.size() < 3) return;
        Vec3 n = newell_normal(p);
        if (length_sq(n) < 1e-14f) return;
        int apex = p.size() == pts.size() ? fanApex : -1;
        if (dot(n, hint) < 0) {
            std::reverse(p.begin(), p.end());
            n = -n;
            if (apex >= 0) apex = int(p.size()) - 1 - apex;
        }
        const std::uint32_t part = partOverride != UINT32_MAX ? partOverride : (*slotOf)(key);
        std::vector<Tri> tris;
        if (apex >= 0) {
            for (std::uint32_t k = 0; k < p.size(); ++k) {
                const std::uint32_t a = k, b = (k + 1) % std::uint32_t(p.size());
                if (a != std::uint32_t(apex) && b != std::uint32_t(apex)) tris.push_back({std::uint32_t(apex), a, b});
            }
        } else {
            tris = triangulate(p, n);
        }
        std::vector<Vec3> triN;
        triN.reserve(tris.size());
        std::vector<Tri> kept;
        for (const Tri& t : tris) {
            const Vec3 c = cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]);
            if (length_sq(c) < 1e-14f) continue;
            kept.push_back(t);
            triN.push_back(normalize(c));
        }
        if (kept.empty()) return;
        bool flat = true;
        for (const Vec3& tn : triN)
            if (dot(tn, triN[0]) < 0.999999f) flat = false;
        if (flat) {
            const std::uint32_t base = std::uint32_t(mesh.positions.size());
            for (const Vec3& v : p) {
                mesh.positions.push_back(v);
                mesh.normals.push_back(triN[0]);
                mesh.uvs.push_back({0, 0});
            }
            for (const Tri& t : kept) {
                mesh.indices.push_back(base + t[0]);
                mesh.indices.push_back(base + t[1]);
                mesh.indices.push_back(base + t[2]);
                mesh.triParts.push_back(part);
            }
        } else {
            for (std::size_t k = 0; k < kept.size(); ++k)
                for (int c = 0; c < 3; ++c) {
                    mesh.indices.push_back(std::uint32_t(mesh.positions.size()));
                    mesh.positions.push_back(p[kept[k][std::size_t(c)]]);
                    mesh.normals.push_back(triN[k]);
                    mesh.uvs.push_back({0, 0});
                }
            for (std::size_t k = 0; k < kept.size(); ++k) mesh.triParts.push_back(part);
        }
    }

    // The six faces of a hexahedron given by its 8 corners (bit 0 = +x, bit 1 = +y, bit 2 = +z of its own frame); each is wound to
    // face away from the centre. `keys` are in the order +x -x +y -y +z -z.
    void add_hexa(const std::array<Vec3, 8>& c, const std::array<const char*, 6>& keys,
                  std::uint32_t partOverride = UINT32_MAX) {
        Vec3 centre{0, 0, 0};
        for (const Vec3& v : c) centre = centre + v;
        centre = centre / 8.0f;
        for (int axis = 0; axis < 3; ++axis)
            for (int side = 1; side >= 0; --side) {
                const int b1 = (axis + 1) % 3, b2 = (axis + 2) % 3;
                std::vector<Vec3> q;
                for (int k = 0; k < 4; ++k) {
                    const int u = (k == 1 || k == 2) ? 1 : 0, v = k >= 2 ? 1 : 0;
                    q.push_back(c[std::size_t((side << axis) | (u << b1) | (v << b2))]);
                }
                Vec3 mid = (q[0] + q[1] + q[2] + q[3]) / 4.0f;
                add_face(keys[std::size_t(axis * 2 + (1 - side))], q, mid - centre, partOverride);
            }
    }
};

constexpr std::array<const char*, 6> kBoxKeys = {"+x", "-x", "+y", "-y", "+z", "-z"};

Error bad_brush(const std::string& what, const std::string& hint) { return Error{what, hint}; }

// ---- the kinds, in the brush's local frame (centred on the middle of the bounds, before flip and rotation) ----

// A corner pushed past the one it faces (along the edge between them) turns the solid inside out; one pushed ONTO it collapses the edge.
Result<void> check_corners(const LevelBrush& br, const std::array<Vec3, 8>& c) {
    for (int i = 0; i < 8; ++i) {
        if (!level_corner_valid(br.kind, i)) continue;
        for (int axis = 0; axis < 3; ++axis) {
            const int j = i ^ (1 << axis);
            if (!(i & (1 << axis)) || !level_corner_valid(br.kind, j)) continue;
            const float gap = axis == 0   ? c[std::size_t(i)].x - c[std::size_t(j)].x
                              : axis == 1 ? c[std::size_t(i)].y - c[std::size_t(j)].y
                                          : c[std::size_t(i)].z - c[std::size_t(j)].z;
            if (!(gap > 1e-4f))
                return bad_brush(
                    std::format(
                        "corner \"{}\" is pushed past corner \"{}\" along {} (the edge between them has length {})",
                        level_corner_key(i), level_corner_key(j), "xyz"[axis], gap),
                    "Lower the offset of the corner in `corners` so that every edge keeps a positive length, or "
                    "make `size` larger.");
        }
    }
    return {};
}

Result<void> build_box(Builder& b, const LevelBrush& br) {
    const Vec3 h = br.size * 0.5f;
    std::array<Vec3, 8> c;
    for (int i = 0; i < 8; ++i)
        c[std::size_t(i)] =
            Vec3{(i & 1) ? h.x : -h.x, (i & 2) ? h.y : -h.y, (i & 4) ? h.z : -h.z} + br.corners[std::size_t(i)];
    if (auto ok = check_corners(br, c); !ok) return ok;
    b.add_hexa(c, kBoxKeys);
    return {};
}

Result<void> build_wedge(Builder& b, const LevelBrush& br) {
    const Vec3 h = br.size * 0.5f;
    auto corner = [&](int i) {
        return Vec3{(i & 1) ? h.x : -h.x, (i & 2) ? h.y : -h.y, (i & 4) ? h.z : -h.z} + br.corners[std::size_t(i)];
    };
    // Valid corners: every one except y + with z + (6 and 7).
    {
        std::array<Vec3, 8> all;
        for (int i = 0; i < 8; ++i) all[std::size_t(i)] = corner(i);
        if (auto ok = check_corners(br, all); !ok) return ok;
    }
    b.add_face("slope", {corner(4), corner(5), corner(3), corner(2)}, Vec3{0, br.size.z, br.size.y});
    b.add_face("-z", {corner(0), corner(1), corner(3), corner(2)}, Vec3{0, 0, -1});
    b.add_face("-y", {corner(0), corner(1), corner(5), corner(4)}, Vec3{0, -1, 0});
    b.add_face("+x", {corner(5), corner(1), corner(3)}, Vec3{1, 0, 0});
    b.add_face("-x", {corner(4), corner(0), corner(2)}, Vec3{-1, 0, 0});
    return {};
}

Result<void> build_cylinder(Builder& b, const LevelBrush& br) {
    const int n = br.sides;
    if (n < kLevelMinSides || n > kLevelMaxSides)
        return bad_brush(std::format("a cylinder with {} sides", n),
                         std::format("`sides` is {}..{}.", kLevelMinSides, kLevelMaxSides));
    const Vec3 h = br.size * 0.5f;
    std::vector<Vec3> bot(std::size_t(n), Vec3{}), top(std::size_t(n), Vec3{});
    for (int k = 0; k < n; ++k) {
        float s = 0, c = 1;
        det::sin_cos(2.0f * kPi * float(k) / float(n), s, c);
        bot[std::size_t(k)] = Vec3{h.x * c, -h.y, h.z * s};
        top[std::size_t(k)] = Vec3{h.x * c, h.y, h.z * s};
    }
    b.add_face("+y", top, Vec3{0, 1, 0});
    b.add_face("-y", bot, Vec3{0, -1, 0});
    for (int k = 0; k < n; ++k) {
        const std::size_t i = std::size_t(k), j = std::size_t((k + 1) % n);
        const Vec3 mid = (bot[i] + bot[j]) * 0.5f;
        b.add_face("side" + std::to_string(k), {bot[i], bot[j], top[j], top[i]}, Vec3{mid.x, 0, mid.z});
    }
    return {};
}

Result<void> build_stairs(Builder& b, const LevelBrush& br) {
    const int n = br.steps;
    if (n < 1 || n > kLevelMaxSteps)
        return bad_brush(std::format("stairs with {} steps", n), std::format("`steps` is 1..{}.", kLevelMaxSteps));
    const Vec3 h = br.size * 0.5f;
    // The last values are exact (not computed), so the faces that use h.y and -h.z close with the steps to the bit.
    auto zAt = [&](int i) { return i >= n ? -h.z : h.z - br.size.z * float(i) / float(n); };  // the +Z edge of step i
    auto topAt = [&](int i) {
        return i + 1 >= n ? h.y : -h.y + br.size.y * float(i + 1) / float(n);
    };  // the tread height of step i
    std::vector<Vec3> sideR, sideL;  // the stepped profile, at +x and at -x
    auto push = [&](float z, float y) {
        sideR.push_back({h.x, y, z});
        sideL.push_back({-h.x, y, z});
    };
    push(h.z, -h.y);
    for (int i = 0; i < n; ++i) {
        push(zAt(i), topAt(i));
        push(zAt(i + 1), topAt(i));
    }
    push(-h.z, -h.y);
    const int back = int(sideR.size()) - 1;  // the bottom back corner sees the whole profile
    b.add_face("+x", sideR, Vec3{1, 0, 0}, UINT32_MAX, back);
    b.add_face("-x", sideL, Vec3{-1, 0, 0}, UINT32_MAX, back);
    b.add_face("-y", {{-h.x, -h.y, h.z}, {h.x, -h.y, h.z}, {h.x, -h.y, -h.z}, {-h.x, -h.y, -h.z}}, Vec3{0, -1, 0});
    b.add_face("-z", {{-h.x, -h.y, -h.z}, {h.x, -h.y, -h.z}, {h.x, h.y, -h.z}, {-h.x, h.y, -h.z}}, Vec3{0, 0, -1});
    for (int i = 0; i < n; ++i) {
        const float z0 = zAt(i), z1 = zAt(i + 1), y1 = topAt(i), y0 = i == 0 ? -h.y : topAt(i - 1);
        b.add_face("tread" + std::to_string(i), {{-h.x, y1, z0}, {h.x, y1, z0}, {h.x, y1, z1}, {-h.x, y1, z1}},
                   Vec3{0, 1, 0});
        b.add_face("riser" + std::to_string(i), {{-h.x, y0, z0}, {h.x, y0, z0}, {h.x, y1, z0}, {-h.x, y1, z0}},
                   Vec3{0, 0, 1});
    }
    return {};
}

Result<void> build_arch(Builder& b, const LevelBrush& br) {
    const int seg = br.segments;
    if (seg < kLevelMinArchSegments || seg > kLevelMaxArchSegments)
        return bad_brush(std::format("an arch with {} segments", seg),
                         std::format("`segments` is {}..{}.", kLevelMinArchSegments, kLevelMaxArchSegments));
    const Vec3 h = br.size * 0.5f;
    const float r = br.openingWidth * 0.5f;
    if (!(r > 0) || !(r < h.x) || !(br.openingHeight >= r) || !(br.openingHeight < br.size.y))
        return bad_brush(std::format("an arch whose doorway ({} wide, {} high) does not fit in {} x {}",
                                     br.openingWidth, br.openingHeight, br.size.x, br.size.y),
                         "Keep `openingWidth` below size.x and `openingHeight` between openingWidth / 2 and size.y.");
    const float ys = -h.y + br.openingHeight - r;  // where the half circle starts
    std::vector<std::array<float, 2>> arc;         // (x, y) from the left spring to the right spring
    for (int j = 0; j <= seg; ++j) {
        if (j == 0) {
            arc.push_back({-r, ys});
        } else if (j == seg) {
            arc.push_back({r, ys});
        } else {
            float s = 0, c = 1;
            det::sin_cos(kPi * (1.0f - float(j) / float(seg)), s, c);
            arc.push_back({r * c, ys + r * s});
        }
    }
    for (int side = 0; side < 2; ++side) {
        const float z = side == 0 ? h.z : -h.z;
        std::vector<Vec3> o;
        o.push_back({-h.x, -h.y, z});
        o.push_back({-r, -h.y, z});
        for (const auto& a : arc) o.push_back({a[0], a[1], z});
        o.push_back({r, -h.y, z});
        o.push_back({h.x, -h.y, z});
        o.push_back({h.x, h.y, z});
        o.push_back({-h.x, h.y, z});
        b.add_face(side == 0 ? "+z" : "-z", o, Vec3{0, 0, side == 0 ? 1.0f : -1.0f});
    }
    b.add_face("+y", {{-h.x, h.y, h.z}, {h.x, h.y, h.z}, {h.x, h.y, -h.z}, {-h.x, h.y, -h.z}}, Vec3{0, 1, 0});
    b.add_face("-y", {{-h.x, -h.y, h.z}, {-r, -h.y, h.z}, {-r, -h.y, -h.z}, {-h.x, -h.y, -h.z}}, Vec3{0, -1, 0});
    b.add_face("-y", {{r, -h.y, h.z}, {h.x, -h.y, h.z}, {h.x, -h.y, -h.z}, {r, -h.y, -h.z}}, Vec3{0, -1, 0});
    b.add_face("+x", {{h.x, -h.y, h.z}, {h.x, h.y, h.z}, {h.x, h.y, -h.z}, {h.x, -h.y, -h.z}}, Vec3{1, 0, 0});
    b.add_face("-x", {{-h.x, -h.y, h.z}, {-h.x, h.y, h.z}, {-h.x, h.y, -h.z}, {-h.x, -h.y, -h.z}}, Vec3{-1, 0, 0});
    // The doorway: the left wall, the half circle, the right wall; every face points into the opening.
    b.add_face("inner", {{-r, -h.y, h.z}, {-r, ys, h.z}, {-r, ys, -h.z}, {-r, -h.y, -h.z}}, Vec3{1, 0, 0});
    b.add_face("inner", {{r, -h.y, h.z}, {r, ys, h.z}, {r, ys, -h.z}, {r, -h.y, -h.z}}, Vec3{-1, 0, 0});
    for (int j = 0; j < seg; ++j) {
        const auto &p = arc[std::size_t(j)], &q = arc[std::size_t(j + 1)];
        const Vec3 mid{(p[0] + q[0]) * 0.5f, (p[1] + q[1]) * 0.5f, 0};
        b.add_face("inner", {{p[0], p[1], h.z}, {q[0], q[1], h.z}, {q[0], q[1], -h.z}, {p[0], p[1], -h.z}},
                   Vec3{-mid.x, ys - mid.y, 0});
    }
    return {};
}

Result<void> build_polygon(Builder& b, const LevelBrush& br) {
    const int n = int(br.points.size());
    if (n < kLevelMinPolygonPoints || n > kLevelMaxPolygonPoints)
        return bad_brush(std::format("a polygon with {} points", n),
                         std::format("`points` is {}..{} entries.", kLevelMinPolygonPoints, kLevelMaxPolygonPoints));
    const float hy = br.size.y * 0.5f;
    double s = 0;  // the shoelace sum: its sign tells which way the outline runs
    for (int i = 0; i < n; ++i) {
        const Vec2 a = br.points[std::size_t(i)], c = br.points[std::size_t((i + 1) % n)];
        s += double(a.x) * double(c.y) - double(c.x) * double(a.y);
    }
    const float turn = s >= 0 ? 1.0f : -1.0f;
    std::vector<Vec3> top, bot;
    for (const Vec2& p : br.points) {
        top.push_back({p.x, hy, p.y});
        bot.push_back({p.x, -hy, p.y});
    }
    b.add_face("+y", top, Vec3{0, 1, 0});
    b.add_face("-y", bot, Vec3{0, -1, 0});
    for (int i = 0; i < n; ++i) {
        const std::size_t a = std::size_t(i), c = std::size_t((i + 1) % n);
        const Vec2 e{br.points[c].x - br.points[a].x, br.points[c].y - br.points[a].y};
        b.add_face("side" + std::to_string(i), {bot[a], bot[c], top[c], top[a]}, Vec3{turn * e.y, 0, -turn * e.x});
    }
    return {};
}

// The half space dot(normal, p) > offset (a big box) that a clip removes; its face on the plane carries `part`.
ModelMesh clip_cutter(const LevelClip& clip, float reach, std::uint32_t part) {
    const Vec3 n = normalize(clip.normal);
    const Vec3 helper = std::fabs(n.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0};
    const Vec3 u = normalize(cross(n, helper));
    const Vec3 v = cross(n, u);
    std::array<Vec3, 8> c;
    for (int i = 0; i < 8; ++i)
        c[std::size_t(i)] = n * (clip.offset + ((i & 1) ? 2.0f * reach : 0.0f)) + u * ((i & 2) ? reach : -reach) +
                            v * ((i & 4) ? reach : -reach);
    Builder cb;
    LevelSlotOfFace none;
    cb.slotOf = &none;
    cb.add_hexa(c, kBoxKeys, part);
    return std::move(cb.mesh);
}

std::string with_pointer(const std::string& pointer, const std::string& message) {
    return pointer.empty() ? message : pointer + ": " + message;
}

Result<ModelMesh> brush_mesh_at(const LevelBrush& brush, const LevelSlotOfFace& slotOfFace,
                                const std::string& pointer) {
    bool finite = true;
    for (float v : {brush.size.x, brush.size.y, brush.size.z, brush.position.x, brush.position.y, brush.position.z,
                    brush.rotation.x, brush.rotation.y, brush.rotation.z, brush.openingWidth, brush.openingHeight})
        finite = finite && std::isfinite(v);
    for (const Vec2& p : brush.points) finite = finite && std::isfinite(p.x) && std::isfinite(p.y);
    for (const Vec3& o : brush.corners)
        finite = finite && std::isfinite(o.x) && std::isfinite(o.y) && std::isfinite(o.z);
    for (const LevelClip& c : brush.clips)
        finite = finite && std::isfinite(c.offset) && std::isfinite(c.normal.x) && std::isfinite(c.normal.y) &&
                 std::isfinite(c.normal.z);
    if (!finite)
        return Error{
            with_pointer(pointer,
                         "the brush has a position, size, rotation, corner, clip, arch or polygon number that is "
                         "not finite"),
            "Give every number of the brush as a real number in metres or degrees."};
    if (brush.kind == LevelBrushKind::Polygon && !(brush.size.y > 0))
        return Error{with_pointer(pointer, "the polygon has no height: size.y is " + std::to_string(brush.size.y)),
                     std::format("Set `size` to [0, height, 0] with a height of at least {} metres.", kLevelMinSize)};
    if (brush.kind != LevelBrushKind::Polygon && !(brush.size.x > 0 && brush.size.y > 0 && brush.size.z > 0))
        return Error{with_pointer(pointer, std::format("the brush has no volume: size is [{}, {}, {}]", brush.size.x,
                                                       brush.size.y, brush.size.z)),
                     std::format("Every side of `size` is at least {} metres.", kLevelMinSize)};
    if (brush.clips.size() > std::size_t(kLevelMaxClips))
        return Error{with_pointer(pointer, std::format("the brush has {} clip planes", brush.clips.size())),
                     std::format("At most {} planes cut one brush: split it in two brushes.", kLevelMaxClips)};
    Builder b;
    b.slotOf = &slotOfFace;
    Result<void> built = Result<void>();
    switch (brush.kind) {
        case LevelBrushKind::Box: built = build_box(b, brush); break;
        case LevelBrushKind::Wedge: built = build_wedge(b, brush); break;
        case LevelBrushKind::Cylinder: built = build_cylinder(b, brush); break;
        case LevelBrushKind::Stairs: built = build_stairs(b, brush); break;
        case LevelBrushKind::Arch: built = build_arch(b, brush); break;
        case LevelBrushKind::Polygon: built = build_polygon(b, brush); break;
    }
    if (!built) return Error{with_pointer(pointer, built.error().message), built.error().hint};
    ModelMesh mesh = std::move(b.mesh);
    if (mesh.empty())
        return Error{with_pointer(pointer, "the brush makes no solid"),
                     "Check the size and the corner offsets: the faces must have an area."};
    if (!brush.clips.empty()) {
        Vec3 lo, hi;
        mesh.bounds(lo, hi);
        // Every point of the brush is within `reach` of the origin, so a cutter of half-width `reach` covers it wherever it is.
        const Vec3 farthest{std::max(std::fabs(lo.x), std::fabs(hi.x)), std::max(std::fabs(lo.y), std::fabs(hi.y)),
                            std::max(std::fabs(lo.z), std::fabs(hi.z))};
        const float reach = length(farthest) + 1.0f;
        for (std::size_t i = 0; i < brush.clips.size(); ++i) {
            const LevelClip& clip = brush.clips[i];
            if (!std::isfinite(clip.offset) || !(length_sq(clip.normal) > 0.5f))
                return Error{with_pointer(pointer + "/clips/" + std::to_string(i), "the clip plane is not valid"),
                             "A clip needs a unit `normal` and a finite `offset`."};
            const float r = reach + std::fabs(clip.offset);
            std::vector<ModelMesh> ops;
            ops.push_back(std::move(mesh));
            ops.push_back(clip_cutter(clip, r, slotOfFace("clip" + std::to_string(i))));
            auto cut = model_boolean(ops, ModelBooleanMode::Difference, {"the brush", "the clip plane"});
            if (!cut)
                return Error{with_pointer(pointer + "/clips/" + std::to_string(i),
                                          "cutting the brush failed: " + cut.error().message),
                             cut.error().hint};
            mesh = std::move(*cut);
            if (mesh.empty())
                return Error{
                    with_pointer(pointer + "/clips/" + std::to_string(i), "the clip planes leave nothing of the brush"),
                    "The half space kept by a clip is dot(normal, p) <= offset in the brush's local frame: flip the "
                    "normal or move the offset."};
        }
    }
    {
        const ModelMeshStats st = model_mesh_stats(mesh);
        if (!st.closed() || !(st.volume > 0))
            return Error{
                with_pointer(
                    pointer,
                    std::format("the brush does not make a closed solid ({} open edges, {} bad edges, volume {})",
                                st.boundaryEdges, st.nonManifoldEdges, st.volume)),
                brush.clips.empty()
                    ? "Move the `corners` back towards where the bounds put them (each face must stay in front of "
                      "the opposite one), or change the polygon `points` that make a face collapse."
                    : "Move the clip `offset` slightly (a plane that runs through a corner or along an edge of the "
                      "brush can leave an open edge; 0.01 m is enough), then check the `corners` (each face must "
                      "stay in front of the opposite one) and the polygon `points`."};
    }
    mesh.transform(level_brush_matrix(brush));
    return mesh;
}

std::string run_name(const std::vector<LevelFoldItem>& items, std::size_t from, std::size_t to) {
    if (to - from == 1) return "/brushes/" + std::to_string(items[from].brushIndex);
    return "/brushes/" + std::to_string(items[from].brushIndex) + " to /brushes/" +
           std::to_string(items[to - 1].brushIndex);
}

}  // namespace

Result<ModelMesh> brush_mesh(const LevelBrush& brush, const LevelSlotOfFace& slotOfFace) {
    return brush_mesh_at(brush, slotOfFace, {});
}

Result<ModelMesh> brush_mesh(const LevelDoc& doc, std::size_t brushIndex) {
    const std::string pointer = "/brushes/" + std::to_string(brushIndex);
    if (brushIndex >= doc.brushes.size())
        return Error{pointer + ": the document has " + std::to_string(doc.brushes.size()) + " brushes",
                     "Ask for a brush index below the brush count."};
    const LevelBrush& brush = doc.brushes[brushIndex];
    return brush_mesh_at(brush, level_slot_function(doc, brush), pointer);
}

namespace {

// One connected piece of the folded solid, with its bounds: a run of brushes only meets the pieces its bounds overlap, so the booleans
// work on a few small solids instead of the whole level (a level of many separate rooms folds in time proportional to the rooms).
struct FoldIsland {
    ModelMesh mesh;
    Vec3 lo{0, 0, 0}, hi{0, 0, 0};
};

constexpr float kFoldMargin = 1.0e-3f;  // metres: bounds this close count as touching (faces that meet must be merged)

FoldIsland make_island(ModelMesh&& mesh) {
    FoldIsland island;
    mesh.bounds(island.lo, island.hi);
    island.mesh = std::move(mesh);
    return island;
}

bool bounds_touch(const FoldIsland& a, const FoldIsland& b) {
    return a.lo.x <= b.hi.x + kFoldMargin && b.lo.x <= a.hi.x + kFoldMargin && a.lo.y <= b.hi.y + kFoldMargin &&
           b.lo.y <= a.hi.y + kFoldMargin && a.lo.z <= b.hi.z + kFoldMargin && b.lo.z <= a.hi.z + kFoldMargin;
}

// The signed volume of a closed shell (positive for an outer shell, negative for the surface of a cavity), measured from the
// shell's first vertex so a level far from the origin keeps its precision.
double shell_volume(const ModelMesh& m) {
    if (m.positions.empty()) return 0;
    const Vec3 o = m.positions[0];
    double volume = 0;
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]] - o, b = m.positions[m.indices[t * 3 + 1]] - o,
                   c = m.positions[m.indices[t * 3 + 2]] - o;
        volume += double(dot(a, cross(b, c))) / 6.0;
    }
    return volume;
}

// The winding number of a closed shell around a point: about 1 inside an outer shell, about 0 outside (the sum of the solid
// angles of its triangles over 4 pi; it has no ray to graze an edge, and it does not depend on the order of the triangles).
double shell_winding(const ModelMesh& m, Vec3 q) {
    constexpr double kPiD = 3.14159265358979323846;
    double sum = 0;
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        double v[3][3];
        double len[3];
        for (int k = 0; k < 3; ++k) {
            const Vec3 p = m.positions[m.indices[t * 3 + std::size_t(k)]];
            v[k][0] = double(p.x) - double(q.x);
            v[k][1] = double(p.y) - double(q.y);
            v[k][2] = double(p.z) - double(q.z);
            len[k] = std::sqrt(v[k][0] * v[k][0] + v[k][1] * v[k][1] + v[k][2] * v[k][2]);
        }
        auto dot3 = [](const double* a, const double* b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; };
        const double triple = v[0][0] * (v[1][1] * v[2][2] - v[1][2] * v[2][1]) -
                              v[0][1] * (v[1][0] * v[2][2] - v[1][2] * v[2][0]) +
                              v[0][2] * (v[1][0] * v[2][1] - v[1][1] * v[2][0]);
        const double den = len[0] * len[1] * len[2] + dot3(v[0], v[1]) * len[2] + dot3(v[1], v[2]) * len[0] +
                           dot3(v[2], v[0]) * len[1];
        sum += 2.0 * det::f64::atan2(triple, den);
    }
    return sum / (4.0 * kPiD);
}

// Splits a mesh into the solids that share no (welded) vertex, in the order of their first triangle. A shell that turns its faces
// inwards is the wall of a closed cavity: it goes with the smallest outer shell that contains it, so an island is an outer shell
// plus the cavities inside it (a sealed hollow room is legal geometry) and its volume stays positive.
void split_islands(ModelMesh&& mesh, std::vector<FoldIsland>& out) {
    if (mesh.empty()) return;
    std::vector<std::uint32_t> welded;
    const mm::Soup soup = mm::to_soup(mesh, mm::kWeldTolerance, &welded);
    std::vector<std::uint32_t> parent(soup.pos.size());
    for (std::size_t k = 0; k < parent.size(); ++k) parent[k] = std::uint32_t(k);
    auto find = [&](std::uint32_t x) {
        while (parent[x] != x) x = parent[x] = parent[parent[x]];
        return x;
    };
    const std::size_t tris = mesh.triangle_count();
    for (std::size_t t = 0; t < tris; ++t) {
        const std::uint32_t a = find(welded[mesh.indices[t * 3]]);
        for (int k = 1; k < 3; ++k) {
            const std::uint32_t b = find(welded[mesh.indices[t * 3 + std::size_t(k)]]);
            if (a != b) parent[std::max(a, b)] = std::min(a, b);
        }
    }
    std::map<std::uint32_t, std::size_t> slot;  // root -> index into pieces
    std::vector<ModelMesh> pieces;
    // A mesh vertex belongs to one piece only (a vertex shared by two triangles has one welded id, so one root): one remap table
    // for all the pieces, the size of the vertex list, not one table per piece.
    std::vector<std::uint32_t> map(mesh.positions.size(), UINT32_MAX);
    for (std::size_t t = 0; t < tris; ++t) {
        const std::uint32_t root = find(welded[mesh.indices[t * 3]]);
        auto it = slot.find(root);
        if (it == slot.end()) {
            it = slot.emplace(root, pieces.size()).first;
            pieces.emplace_back();
        }
        ModelMesh& piece = pieces[it->second];
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t v = mesh.indices[t * 3 + std::size_t(k)];
            if (map[v] == UINT32_MAX) {
                map[v] = std::uint32_t(piece.positions.size());
                piece.positions.push_back(mesh.positions[v]);
                if (v < mesh.normals.size()) piece.normals.push_back(mesh.normals[v]);
                if (v < mesh.uvs.size()) piece.uvs.push_back(mesh.uvs[v]);
                if (v < mesh.colors.size()) piece.colors.push_back(mesh.colors[v]);
                if (v < mesh.windData.size()) piece.windData.push_back(mesh.windData[v]);
            }
            piece.indices.push_back(map[v]);
        }
        piece.triParts.push_back(t < mesh.triParts.size() ? mesh.triParts[t] : 0);
    }
    std::vector<double> volume(pieces.size());
    bool anyCavity = false;
    for (std::size_t k = 0; k < pieces.size(); ++k) {
        volume[k] = shell_volume(pieces[k]);
        anyCavity = anyCavity || volume[k] < 0;
    }
    if (!anyCavity) {
        for (ModelMesh& piece : pieces) out.push_back(make_island(std::move(piece)));
        return;
    }
    std::vector<Vec3> lo(pieces.size()), hi(pieces.size());
    for (std::size_t k = 0; k < pieces.size(); ++k) pieces[k].bounds(lo[k], hi[k]);
    // owner[c] = the smallest outer shell that contains the cavity shell c (none: it stays alone, and the boolean reports it)
    std::vector<std::size_t> owner(pieces.size(), SIZE_MAX);
    for (std::size_t c = 0; c < pieces.size(); ++c) {
        if (!(volume[c] < 0)) continue;
        for (std::size_t p = 0; p < pieces.size(); ++p) {
            if (!(volume[p] > 0) || (owner[c] != SIZE_MAX && !(volume[p] < volume[owner[c]]))) continue;
            if (lo[c].x < lo[p].x - kFoldMargin || lo[c].y < lo[p].y - kFoldMargin || lo[c].z < lo[p].z - kFoldMargin ||
                hi[c].x > hi[p].x + kFoldMargin || hi[c].y > hi[p].y + kFoldMargin || hi[c].z > hi[p].z + kFoldMargin)
                continue;
            // a vertex of the cavity inside the shell (a second and third vertex when the first sits on its surface)
            bool inside = false;
            const std::size_t probes = std::min<std::size_t>(3, pieces[c].positions.size());
            for (std::size_t q = 0; q < probes; ++q) {
                const double w =
                    std::fabs(shell_winding(pieces[p], pieces[c].positions[q * (pieces[c].positions.size() / probes)]));
                if (w > 0.75 || w < 0.25) {
                    inside = w > 0.75;
                    break;
                }
            }
            if (inside) owner[c] = p;
        }
    }
    for (std::size_t k = 0; k < pieces.size(); ++k) {
        if (owner[k] != SIZE_MAX) continue;  // joined to its outer shell below
        for (std::size_t c = 0; c < pieces.size(); ++c)
            if (owner[c] == k) pieces[k].append(pieces[c]);
        out.push_back(make_island(std::move(pieces[k])));
    }
}

Error fold_error(const std::string& where, const std::string& what, const Error& e) {
    // The booleans of neighbouring brushes fail most often where two solids touch along an edge or a corner only.
    std::string hint = e.hint;
    if (!hint.empty() && hint.back() != ' ') hint += ' ';
    hint += "A gap of 1 mm between brushes that meet along an edge or a corner, or faces that overlap by a few "
            "millimetres, "
            "avoids it.";
    return Error{where + ": " + what + e.message, hint};
}

// The sequential fold of the whole list: one boolean per brush against everything so far, no bounds culling. Where the islands'
// cavities pinch along an edge the island fold can refuse a list this one folds, so level_fold falls back to it.
Result<ModelMesh> fold_sequential(const std::vector<LevelFoldItem>& items) {
    ModelMesh acc;
    for (const LevelFoldItem& it : items) {
        const bool add = it.mode == LevelBrushMode::Add;
        if (!add && acc.empty()) continue;  // nothing to cut yet
        if (acc.empty()) {
            acc = it.mesh;
            continue;
        }
        auto r = model_boolean({acc, it.mesh}, add ? ModelBooleanMode::Union : ModelBooleanMode::Difference,
                               {"the brushes before", "/brushes/" + std::to_string(it.brushIndex)});
        if (!r) return r.error();
        acc = std::move(*r);
    }
    return acc;
}

Result<ModelMesh> fold_by_islands(const std::vector<LevelFoldItem>& items);

}  // namespace

Result<ModelMesh> level_fold(const std::vector<LevelFoldItem>& items) {
    auto islands = fold_by_islands(items);
    if (islands.ok()) return islands;
    // one retry, deterministic: the same list always takes the same path
    auto plain = fold_sequential(items);
    if (plain.ok()) return plain;
    return islands;
}

namespace {

Result<ModelMesh> fold_by_islands(const std::vector<LevelFoldItem>& items) {
    std::vector<FoldIsland> islands;
    auto names_of = [&](const std::vector<std::size_t>& members) {
        const std::size_t lo = members.front(), hi = members.back();
        return run_name(items, lo, hi + 1);
    };
    auto cap_check = [&](std::size_t triangles, const std::string& where) -> Result<void> {
        if (triangles <= kModelMaxBooleanTriangles) return {};
        return Error{
            std::format("{}: the solids it meets have {} triangles together, more than the {} one boolean accepts",
                        where, triangles, kModelMaxBooleanTriangles),
            "Split the level in several documents (one LevelGeometry entity each), or lower `sides`, `segments` and "
            "`steps` "
            "of the round brushes and stairs."};
    };
    std::size_t i = 0;
    while (i < items.size()) {
        std::size_t j = i;
        while (j < items.size() && items[j].mode == items[i].mode) ++j;
        const bool add = items[i].mode == LevelBrushMode::Add;
        if (!add && islands.empty()) {
            i = j;  // nothing to cut yet
            continue;
        }
        std::vector<FoldIsland> run;  // the bounds of the brushes of the run (meshes stay in `items`)
        for (std::size_t k = i; k < j; ++k) {
            FoldIsland b;
            items[k].mesh.bounds(b.lo, b.hi);
            run.push_back(std::move(b));
        }
        std::vector<FoldIsland> next;
        if (add) {
            // Clusters of pieces and brushes whose bounds chain together: one union each; the rest is kept as it is.
            const std::size_t nIsl = islands.size(), n = nIsl + run.size();
            std::vector<std::size_t> parent(n);
            for (std::size_t k = 0; k < n; ++k) parent[k] = k;
            auto find = [&](std::size_t x) {
                while (parent[x] != x) x = parent[x] = parent[parent[x]];
                return x;
            };
            auto unite = [&](std::size_t a, std::size_t b) {
                a = find(a);
                b = find(b);
                if (a != b) parent[std::max(a, b)] = std::min(a, b);
            };
            for (std::size_t r = 0; r < run.size(); ++r) {
                for (std::size_t k = 0; k < nIsl; ++k)
                    if (bounds_touch(run[r], islands[k])) unite(nIsl + r, k);
                for (std::size_t q = 0; q < r; ++q)
                    if (bounds_touch(run[r], run[q])) unite(nIsl + r, nIsl + q);
            }
            std::map<std::size_t, std::vector<std::size_t>> clusters;  // root -> members, in order
            for (std::size_t k = 0; k < n; ++k) clusters[find(k)].push_back(k);
            for (auto& [root, members] : clusters) {
                if (members.size() == 1) {
                    if (members[0] < nIsl)
                        next.push_back(std::move(islands[members[0]]));
                    else
                        next.push_back(make_island(ModelMesh(items[i + members[0] - nIsl].mesh)));
                    continue;
                }
                std::vector<ModelMesh> ops;
                std::vector<std::string> names;
                std::vector<std::size_t> brushes;
                std::size_t triangles = 0;
                for (std::size_t m : members) {
                    if (m < nIsl) {
                        triangles += islands[m].mesh.triangle_count();
                        ops.push_back(std::move(islands[m].mesh));
                        names.push_back("the brushes before");
                    } else {
                        const LevelFoldItem& it = items[i + m - nIsl];
                        triangles += it.mesh.triangle_count();
                        ops.push_back(it.mesh);
                        names.push_back("/brushes/" + std::to_string(it.brushIndex));
                        brushes.push_back(i + m - nIsl);
                    }
                }
                const std::string where = brushes.empty() ? run_name(items, i, j) : names_of(brushes);
                if (auto ok = cap_check(triangles, where); !ok) return ok.error();
                auto r = model_boolean(ops, ModelBooleanMode::Union, names);
                if (!r) return fold_error(where, "the union failed: ", r.error());
                split_islands(std::move(*r), next);
            }
        } else {
            // Each piece is cut by the brushes whose bounds touch it; the pieces nothing touches pass through.
            for (FoldIsland& isl : islands) {
                std::vector<std::size_t> cutters;
                for (std::size_t r = 0; r < run.size(); ++r)
                    if (bounds_touch(isl, run[r])) cutters.push_back(i + r);
                if (cutters.empty()) {
                    next.push_back(std::move(isl));
                    continue;
                }
                std::size_t triangles = isl.mesh.triangle_count();
                std::vector<ModelMesh> ops;
                std::vector<std::string> names;
                ops.push_back(std::move(isl.mesh));
                names.push_back("the brushes before");
                for (std::size_t c : cutters) {
                    triangles += items[c].mesh.triangle_count();
                    ops.push_back(items[c].mesh);
                    names.push_back("/brushes/" + std::to_string(items[c].brushIndex));
                }
                const std::string where = names_of(cutters);
                if (auto ok = cap_check(triangles, where); !ok) return ok.error();
                auto r = model_boolean(ops, ModelBooleanMode::Difference, names);
                if (!r) return fold_error(where, "the cut failed: ", r.error());
                split_islands(std::move(*r), next);
            }
        }
        islands = std::move(next);
        i = j;
    }
    ModelMesh solid;
    for (const FoldIsland& isl : islands) solid.append(isl.mesh);
    return solid;
}

}  // namespace

Result<void> level_world_uv(ModelMesh& mesh, const std::vector<LevelMaterial>& slots) {
    const std::size_t tris = mesh.triangle_count();
    if (mesh.triParts.size() != tris)
        return Error{"the mesh has " + std::to_string(mesh.triParts.size()) + " triParts for " + std::to_string(tris) +
                         " triangles",
                     "Every triangle carries the slot index of its face: build the mesh with brush_mesh / level_fold."};
    for (std::size_t t = 0; t < tris; ++t)
        if (mesh.triParts[t] >= slots.size())
            return Error{std::format("triangle {} uses slot {} but the document has {} material slots", t,
                                     mesh.triParts[t], slots.size()),
                         "A triParts entry is the index of a slot of `materials`."};
    ModelMesh out = mesh;  // keeps the other streams; vertices are added at the end when a vertex needs two projections
    out.uvs.assign(out.positions.size(), Vec2{0, 0});
    std::vector<std::int64_t> first(out.positions.size(), -1);  // the projection key a vertex got first
    std::map<std::pair<std::uint32_t, std::int64_t>, std::uint32_t> copies;
    for (std::size_t t = 0; t < tris; ++t) {
        const std::uint32_t i0 = mesh.indices[t * 3], i1 = mesh.indices[t * 3 + 1], i2 = mesh.indices[t * 3 + 2];
        if (i0 >= mesh.positions.size() || i1 >= mesh.positions.size() || i2 >= mesh.positions.size())
            return Error{std::format("triangle {} points outside the vertex list", t),
                         "Every index is below the vertex count."};
        const Vec3 n = cross(mesh.positions[i1] - mesh.positions[i0], mesh.positions[i2] - mesh.positions[i0]);
        const float ax = std::fabs(n.x), ay = std::fabs(n.y), az = std::fabs(n.z);
        int plane;  // 0 +z, 1 -z, 2 +x, 3 -x, 4 +y, 5 -y
        if (ay >= ax && ay >= az)
            plane = n.y >= 0 ? 4 : 5;
        else if (ax >= az)
            plane = n.x >= 0 ? 2 : 3;
        else
            plane = n.z >= 0 ? 0 : 1;
        const LevelMaterial& m = mesh.triParts[t] < slots.size() ? slots[mesh.triParts[t]] : slots[0];
        float s = 0, c = 1;
        det::sin_cos(m.rotation * kPi / 180.0f, s, c);
        const float su = m.metresPerTile * m.scale.x, sv = m.metresPerTile * m.scale.y;
        const std::int64_t key = std::int64_t(plane) + 6 * std::int64_t(mesh.triParts[t]);
        for (int k = 0; k < 3; ++k) {
            std::uint32_t v = mesh.indices[t * 3 + std::size_t(k)];
            const Vec3 p = mesh.positions[v];
            float u, w;
            switch (plane) {
                case 0: u = p.x, w = p.y; break;
                case 1: u = -p.x, w = p.y; break;
                case 2: u = -p.z, w = p.y; break;
                case 3: u = p.z, w = p.y; break;
                case 4: u = p.x, w = -p.z; break;
                default: u = p.x, w = p.z; break;
            }
            const Vec2 uv{(u * c - w * s + m.offset.x) / su, (u * s + w * c + m.offset.y) / sv};
            if (first[v] < 0) {
                first[v] = key;
            } else if (first[v] != key) {
                auto [it, fresh] = copies.emplace(std::make_pair(v, key), std::uint32_t(out.positions.size()));
                if (fresh) {
                    out.positions.push_back(mesh.positions[v]);
                    if (v < out.normals.size()) out.normals.push_back(mesh.normals[v]);
                    if (v < mesh.colors.size()) out.colors.push_back(mesh.colors[v]);
                    if (v < mesh.windData.size()) out.windData.push_back(mesh.windData[v]);
                    out.uvs.push_back(uv);
                }
                out.indices[t * 3 + std::size_t(k)] = it->second;
                continue;
            }
            out.uvs[v] = uv;
        }
    }
    mesh = std::move(out);
    return {};
}

}  // namespace fa
