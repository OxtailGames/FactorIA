#include "level_model.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <format>
#include <limits>

#include "brush.h"
#include "fa/core/strings.h"
#include "fa/scene/level_brush.h"

namespace fa::editor {

namespace {

constexpr float kPi = 3.14159265358979323846f;
constexpr float kAxisEpsilon = 1.0e-3f;

Error teach(std::string message, std::string hint) { return Error{std::move(message), std::move(hint)}; }

std::string brush_label(const LevelBrush& b) { return "brush \"" + b.id + "\""; }

bool has_corners(LevelBrushKind k) { return k == LevelBrushKind::Box || k == LevelBrushKind::Wedge; }

// ---- groups: a brush is hidden or locked by its own group or by one of the groups above it
const LevelGroup* group_of(const LevelDoc& doc, const std::string& id) {
    const int i = level_group_index(doc, id);
    return i < 0 ? nullptr : &doc.groups[std::size_t(i)];
}

bool group_chain(const LevelDoc& doc, const std::string& id, bool LevelGroup::* flag, bool wanted) {
    std::string cur = id;
    for (int guard = 0; guard < kLevelMaxGroups + 1 && !cur.empty(); ++guard) {
        const LevelGroup* g = group_of(doc, cur);
        if (!g) return false;
        if (g->*flag == wanted) return true;
        cur = g->parent;
    }
    return false;
}

bool brush_hidden(const LevelDoc& doc, const LevelBrush& b) {
    return group_chain(doc, b.group, &LevelGroup::visible, false);
}

bool brush_locked(const LevelDoc& doc, const LevelBrush& b) {
    return b.locked || group_chain(doc, b.group, &LevelGroup::locked, true);
}

Result<void> check_editable(const LevelDoc& doc, std::size_t index) {
    if (index >= doc.brushes.size())
        return teach(std::format("brush index {} does not exist: the level has {} brushes", index, doc.brushes.size()),
                     "Pick a brush from the list or click one in the view.");
    const LevelBrush& b = doc.brushes[index];
    if (brush_locked(doc, b))
        return teach(brush_label(b) + " is locked",
                     "Unlock it (the lock box of the brush or of its group in the Blockout panel), then edit it.");
    return {};
}

// ---- the mesh of a brush with a face key per triangle (triParts of the kernel are material slots, so ask for the key instead)
struct FaceMesh {
    ModelMesh mesh;
    std::vector<std::string> keys;  // triParts[t] indexes it
};

Result<FaceMesh> face_mesh(const LevelBrush& brush) {
    FaceMesh out;
    std::vector<std::string>& keys = out.keys;
    const LevelSlotOfFace slot = [&keys](std::string_view key) {
        for (std::size_t i = 0; i < keys.size(); ++i)
            if (keys[i] == key) return std::uint32_t(i);
        keys.emplace_back(key);
        return std::uint32_t(keys.size() - 1);
    };
    auto mesh = brush_mesh(brush, slot);
    if (!mesh.ok()) return mesh.error();
    out.mesh = std::move(mesh.value());
    return out;
}

Vec3 tri_normal(const ModelMesh& m, std::size_t t) {
    const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
               c = m.positions[m.indices[t * 3 + 2]];
    return cross(b - a, c - a);
}

Vec3 unit_or(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return l > 1.0e-12f ? v * (1.0f / l) : fallback;
}

// ---- the corners
Vec3 local_corner(const LevelBrush& b, int i) {
    const Vec3 h = b.size * 0.5f;
    return Vec3{(i & 1) ? h.x : -h.x, (i & 2) ? h.y : -h.y, (i & 4) ? h.z : -h.z} + b.corners[std::size_t(i)];
}

// The local position of vertex `i` (a polygon's point at the bottom or the top of the extrusion).
Vec3 local_vertex(const LevelBrush& b, int i, bool top) {
    if (b.kind == LevelBrushKind::Polygon) {
        const Vec2 p = b.points[std::size_t(i)];
        return Vec3{p.x, top ? b.size.y * 0.5f : -b.size.y * 0.5f, p.y};
    }
    return local_corner(b, i);
}

float point_segment_distance(Vec3 p, Vec3 a, Vec3 b) {
    const Vec3 ab = b - a;
    const float l2 = dot(ab, ab);
    const float t = l2 > 1.0e-12f ? std::clamp(dot(p - a, ab) / l2, 0.0f, 1.0f) : 0.0f;
    return length(p - (a + ab * t));
}

// Möller-Trumbore, both sides. True with the distance along `dir` in `t`.
bool ray_triangle(Vec3 o, Vec3 d, Vec3 a, Vec3 b, Vec3 c, float& t) {
    const Vec3 e1 = b - a, e2 = c - a;
    const Vec3 p = cross(d, e2);
    const float det = dot(e1, p);
    if (std::fabs(det) < 1.0e-12f) return false;
    const float inv = 1.0f / det;
    const Vec3 s = o - a;
    const float u = dot(s, p) * inv;
    if (u < 0.0f || u > 1.0f) return false;
    const Vec3 q = cross(s, e1);
    const float v = dot(d, q) * inv;
    if (v < 0.0f || u + v > 1.0f) return false;
    const float tt = dot(e2, q) * inv;
    if (tt < 1.0e-6f) return false;
    t = tt;
    return true;
}

bool axis_aligned(Vec3 n, int& axis, float& sign) {
    for (int a = 0; a < 3; ++a) {
        if (std::fabs(n[a]) > 1.0f - kAxisEpsilon) {
            axis = a;
            sign = n[a] < 0.0f ? -1.0f : 1.0f;
            return true;
        }
    }
    return false;
}

}  // namespace

// --------------------------------------------------------------------------------------------------------- commands --
bool level_command_edits_scene(const CommandInfo* info) {
    if (!info) return true;
    return info->capabilities.has(Capability::State);
}

// ------------------------------------------------------------------------------------------------------------ the tool --
const char* level_tool_mode_name(LevelToolMode mode) {
    switch (mode) {
        case LevelToolMode::Off: return "Off";
        case LevelToolMode::Select: return "Select";
        case LevelToolMode::Box: return "Draw box";
        case LevelToolMode::Polygon: return "Draw polygon";
        case LevelToolMode::Face: return "Face";
        case LevelToolMode::Edge: return "Edge";
        case LevelToolMode::Vertex: return "Vertex";
        case LevelToolMode::Move: return "Move";
        case LevelToolMode::Rotate: return "Rotate";
        case LevelToolMode::Clip: return "Clip";
        case LevelToolMode::Hollow: return "Hollow";
    }
    return "Off";
}

const char* level_tool_mode_hint(LevelToolMode mode) {
    switch (mode) {
        case LevelToolMode::Off: return "The viewport selects entities. Pick a mode to work on the level's brushes.";
        case LevelToolMode::Select:
            return "Click a brush (its group comes with it); Shift adds it to the selection or, when it is all "
                   "selected, takes it out; "
                   "Alt picks one brush out of its group.";
        case LevelToolMode::Box:
            return "Drag a rectangle on the ground or on the face under the mouse, then move up or down and click for "
                   "the "
                   "height. Esc cancels.";
        case LevelToolMode::Polygon:
            return "Click the corners on the ground or on a floor, Enter closes the outline, move for the height and "
                   "click. "
                   "Backspace takes the last corner back, Esc cancels.";
        case LevelToolMode::Face:
            return "Drag a face of the selected brush along its normal (click a brush first to select it). Esc "
                   "cancels.";
        case LevelToolMode::Edge:
            return "Drag an edge of the selected brush; X, Y or Z held keeps it on that axis. Esc cancels.";
        case LevelToolMode::Vertex:
            return "Drag a corner of the selected brush; X, Y or Z held keeps it on that axis. Esc cancels.";
        case LevelToolMode::Move:
            return "Drag the selected brushes on the horizontal plane; X, Y or Z held moves along that axis. Esc "
                   "cancels.";
        case LevelToolMode::Rotate:
            return "Drag round the centre of the selected brushes to turn them about Y (hold X or Z for that axis), "
                   "snapped to 15 degrees. Esc cancels.";
        case LevelToolMode::Clip:
            return "Click two points: the plane goes through them and along the view. Tab changes the side that stays, "
                   "Enter "
                   "cuts, Esc cancels.";
        case LevelToolMode::Hollow:
            return "Click a brush to select it, then Enter makes it a room with the wall thickness below.";
    }
    return "";
}

LevelToolMode level_tool_mode_for_key(int number) {
    switch (number) {
        case 1: return LevelToolMode::Select;
        case 2: return LevelToolMode::Box;
        case 3: return LevelToolMode::Polygon;
        case 4: return LevelToolMode::Face;
        case 5: return LevelToolMode::Edge;
        case 6: return LevelToolMode::Vertex;
        case 7: return LevelToolMode::Move;
        case 8: return LevelToolMode::Rotate;
        case 9: return LevelToolMode::Clip;
        case 10: return LevelToolMode::Hollow;
        default: return LevelToolMode::Off;
    }
}

// ---------------------------------------------------------------------------------------------------------- picking --
bool level_brush_hidden(const LevelDoc& doc, const LevelBrush& brush) { return brush_hidden(doc, brush); }
bool level_brush_locked(const LevelDoc& doc, const LevelBrush& brush) { return brush_locked(doc, brush); }

bool level_brush_pickable(const LevelDoc& doc, const LevelBrush& brush) {
    return !brush_locked(doc, brush) && !brush_hidden(doc, brush);
}

Vec3 level_vertex_position(const LevelBrush& brush, int index) {
    return level_brush_matrix(brush).transform_point(local_vertex(brush, index, false));
}

int level_vertex_count(const LevelBrush& brush) {
    if (brush.kind == LevelBrushKind::Box) return 8;
    if (brush.kind == LevelBrushKind::Wedge) return 6;
    if (brush.kind == LevelBrushKind::Polygon) return int(brush.points.size());
    return 0;
}

std::vector<std::pair<int, int>> level_edges(const LevelBrush& brush) {
    std::vector<std::pair<int, int>> e;
    if (brush.kind == LevelBrushKind::Box) {
        for (int i = 0; i < 8; ++i)
            for (int bit = 0; bit < 3; ++bit)
                if (!(i & (1 << bit))) e.emplace_back(i, i | (1 << bit));
    } else if (brush.kind == LevelBrushKind::Wedge) {
        e = {{0, 1}, {2, 3}, {4, 5}, {0, 2}, {1, 3}, {0, 4}, {1, 5}, {4, 2}, {5, 3}};
    } else if (brush.kind == LevelBrushKind::Polygon) {
        const int n = int(brush.points.size());
        for (int i = 0; i < n; ++i) e.emplace_back(i, (i + 1) % n);
    }
    return e;
}

std::string level_normal_path(std::string path) {
    std::replace(path.begin(), path.end(), '\\', '/');
    while (path.rfind("./", 0) == 0) path.erase(0, 2);
    return path;
}

namespace {

// The face mesh of brush `i`, from the cache when there is one. A brush the kernel refuses gets an empty mesh (no triangle to hit).
std::shared_ptr<const FaceMesh> cached_face_mesh(const LevelDoc& doc, std::size_t i, LevelPickCache* cache) {
    if (cache) {
        if (cache->meshes.size() != doc.brushes.size()) cache->meshes.assign(doc.brushes.size(), nullptr);
        if (cache->meshes[i]) return std::static_pointer_cast<const FaceMesh>(cache->meshes[i]);
    }
    auto fm = face_mesh(doc.brushes[i]);
    auto out = std::make_shared<const FaceMesh>(fm.ok() ? std::move(fm.value()) : FaceMesh{});
    if (cache) cache->meshes[i] = out;
    return out;
}

// Where the ray (origin + t * dir, t >= 0) comes closest to the segment a-b: the distance, and t and the point of the segment.
struct RaySegment {
    float distance = 0.0f;
    float t = 0.0f;
    Vec3 point{0, 0, 0};
};

RaySegment ray_segment(Vec3 origin, Vec3 dir, Vec3 a, Vec3 b) {
    const Vec3 e = b - a, w = origin - a;
    const double dd = dot(dir, dir), de = dot(dir, e), ee = dot(e, e), dw = dot(dir, w), ew = dot(e, w);
    const double den = dd * ee - de * de;
    double s = den > 1.0e-9 * dd * ee ? (dd * ew - de * dw) / den : 0.0;
    s = std::clamp(s, 0.0, 1.0);
    double t = dd > 0.0 ? (s * de - dw) / dd : 0.0;
    if (t < 0.0) {  // the closest point is behind the ray's origin: measure from the origin
        t = 0.0;
        s = ee > 0.0 ? std::clamp(ew / ee, 0.0, 1.0) : 0.0;
    }
    RaySegment out;
    out.t = float(t);
    out.point = a + e * float(s);
    out.distance = distance(origin + dir * out.t, out.point);
    return out;
}

}  // namespace

std::optional<LevelPick> level_pick_feature(const LevelDoc& doc, Vec3 origin, Vec3 dir, bool wantVertex,
                                            const LevelFeatureOptions& options, LevelPickCache* cache) {
    const float dirLength = length(dir);
    if (!(dirLength > 1.0e-12f)) return std::nullopt;
    const std::optional<LevelPick> first = level_pick(doc, origin, dir, LevelPickOptions{0.0f, 0.0f}, cache);
    const bool camera = options.pixelWorld > 0.0f || options.pixelAngle > 0.0f;
    // a pixel's worth of metres at distance `t` along the ray
    auto metres_per_pixel = [&](float t) {
        return camera ? options.pixelWorld + t * dirLength * options.pixelAngle : 1.0f;
    };
    std::optional<LevelPick> best;
    float bestScore = std::numeric_limits<float>::max();
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        const LevelBrush& b = doc.brushes[i];
        if (!level_brush_pickable(doc, b)) continue;
        const Mat4 m = level_brush_matrix(b);
        const bool polygon = b.kind == LevelBrushKind::Polygon;
        auto consider = [&](const RaySegment& hit, int vertex, int edgeA, int edgeB) {
            const float mpp = metres_per_pixel(hit.t);
            const float tolerance = std::max(options.minMetres, options.pixels * mpp);
            if (hit.distance > tolerance) return;
            // behind the first face the ray meets: the far side of a brush, not something the user sees
            if (first && hit.t > first->t + tolerance / dirLength) return;
            const float score = hit.distance / std::max(mpp, 1.0e-6f);
            if (score >= bestScore) return;
            bestScore = score;
            LevelPick pick;
            pick.brush = i;
            pick.brushId = b.id;
            pick.t = hit.t;
            pick.point = hit.point;
            if (first) {
                pick.normal = first->normal;
                pick.face = first->face;
            }
            pick.feature = wantVertex ? LevelFeature::Vertex : LevelFeature::Edge;
            pick.vertex = vertex;
            pick.edgeA = edgeA;
            pick.edgeB = edgeB;
            best = std::move(pick);
        };
        if (wantVertex) {
            for (int v = 0; v < level_vertex_count(b); ++v)
                for (int top = 0; top < (polygon ? 2 : 1); ++top) {
                    const Vec3 p = m.transform_point(local_vertex(b, v, top != 0));
                    consider(ray_segment(origin, dir, p, p), v, -1, -1);
                }
        } else {
            for (const auto& [a, c] : level_edges(b))
                for (int top = 0; top < (polygon ? 2 : 1); ++top)
                    consider(ray_segment(origin, dir, m.transform_point(local_vertex(b, a, top != 0)),
                                         m.transform_point(local_vertex(b, c, top != 0))),
                             -1, a, c);
        }
    }
    return best;
}

std::optional<LevelPick> level_pick(const LevelDoc& doc, Vec3 origin, Vec3 dir, const LevelPickOptions& options,
                                    LevelPickCache* cache) {
    if (!(length(dir) > 1.0e-12f)) return std::nullopt;
    const float tol = std::max(options.vertexTolerance, options.edgeTolerance);
    float bestT = std::numeric_limits<float>::max();
    std::size_t bestBrush = 0;
    std::string bestFace;
    Vec3 bestNormal{0, 1, 0};
    bool found = false;
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
        const LevelBrush& b = doc.brushes[i];
        if (!level_brush_pickable(doc, b)) continue;
        const LevelBounds bb = level_brush_bounds(b);
        float t0 = 0, t1 = 0;
        if (!brush_ray_box(origin, dir, bb.min - Vec3{tol, tol, tol}, bb.max + Vec3{tol, tol, tol}, t0, t1)) continue;
        if (t0 > bestT) continue;
        const std::shared_ptr<const FaceMesh> fm =
            cached_face_mesh(doc, i, cache);  // empty for a brush the kernel refuses
        const ModelMesh& m = fm->mesh;
        for (std::size_t t = 0; t < m.triangle_count(); ++t) {
            float hit = 0;
            if (!ray_triangle(origin, dir, m.positions[m.indices[t * 3]], m.positions[m.indices[t * 3 + 1]],
                              m.positions[m.indices[t * 3 + 2]], hit) ||
                hit >= bestT)
                continue;
            const Vec3 n = tri_normal(m, t);
            if (!(length(n) > 1.0e-12f)) continue;
            bestT = hit;
            bestBrush = i;
            bestNormal = unit_or(n, Vec3{0, 1, 0});
            bestFace =
                t < m.triParts.size() && m.triParts[t] < fm->keys.size() ? fm->keys[m.triParts[t]] : std::string();
            found = true;
        }
    }
    if (!found) return std::nullopt;
    const LevelBrush& b = doc.brushes[bestBrush];
    LevelPick pick;
    pick.brush = bestBrush;
    pick.brushId = b.id;
    pick.t = bestT;
    pick.point = origin + dir * bestT;
    pick.normal = bestNormal;
    pick.face = bestFace;
    pick.feature = LevelFeature::Face;
    // a corner or an edge within the tolerance of the hit point beats the face (a polygon's extrusion has both outlines)
    const Mat4 m = level_brush_matrix(b);
    const int vc = level_vertex_count(b);
    const bool polygon = b.kind == LevelBrushKind::Polygon;
    float bestV = options.vertexTolerance;
    for (int v = 0; v < vc; ++v) {
        for (int top = 0; top < (polygon ? 2 : 1); ++top) {
            const float d = distance(pick.point, m.transform_point(local_vertex(b, v, top != 0)));
            if (d <= bestV) {
                bestV = d;
                pick.vertex = v;
            }
        }
    }
    if (pick.vertex >= 0) {
        pick.feature = LevelFeature::Vertex;
        return pick;
    }
    float bestE = options.edgeTolerance;
    for (const auto& [a, c] : level_edges(b)) {
        for (int top = 0; top < (polygon ? 2 : 1); ++top) {
            const float d = point_segment_distance(pick.point, m.transform_point(local_vertex(b, a, top != 0)),
                                                   m.transform_point(local_vertex(b, c, top != 0)));
            if (d <= bestE) {
                bestE = d;
                pick.edgeA = a;
                pick.edgeB = c;
            }
        }
    }
    if (pick.edgeA >= 0) pick.feature = LevelFeature::Edge;
    return pick;
}

// ------------------------------------------------------------------------------------------------------------- grid --
float level_snap(float value, float grid) {
    if (!(grid > 0.0f)) return value;
    return std::round(value / grid) * grid;
}

Vec3 level_snap_point(Vec3 p, float grid) {
    return Vec3{level_snap(p.x, grid), level_snap(p.y, grid), level_snap(p.z, grid)};
}

float level_snap_angle(float degrees, float step) {
    if (!(step > 0.0f)) return degrees;
    return std::round(degrees / step) * step;
}

LevelPlane level_ground_plane(float y) {
    LevelPlane p;
    p.origin = Vec3{0, y, 0};
    p.u = Vec3{1, 0, 0};
    p.v = Vec3{0, 0, 1};
    p.n = Vec3{0, 1, 0};
    return p;
}

Result<LevelPlane> level_face_plane(const LevelPick& pick, float grid) {
    const Vec3 n = unit_or(pick.normal, Vec3{0, 1, 0});
    LevelPlane p;
    if (std::fabs(n.y) > 1.0f - kAxisEpsilon) {
        p = level_ground_plane(pick.point.y);
        p.n = Vec3{0, n.y < 0.0f ? -1.0f : 1.0f, 0};
        p.origin = Vec3{level_snap(pick.point.x, grid), pick.point.y, level_snap(pick.point.z, grid)};
        return p;
    }
    if (std::fabs(n.y) < kAxisEpsilon) {
        const Vec3 h = unit_or(Vec3{n.x, 0, n.z}, Vec3{0, 0, 1});
        p.n = h;
        p.u = Vec3{h.z, 0, -h.x};  // up x n
        p.v = Vec3{0, 1, 0};
        p.vertical = true;
        p.yaw = std::atan2(h.x, h.z) * 180.0f / kPi;
        Vec3 o = pick.point;
        o.y = level_snap(o.y, grid);
        if (std::fabs(h.x) > 1.0f - kAxisEpsilon) o.z = level_snap(o.z, grid);
        if (std::fabs(h.z) > 1.0f - kAxisEpsilon) o.x = level_snap(o.x, grid);
        p.origin = o;
        return p;
    }
    return teach(
        std::format("the face \"{}\" of brush \"{}\" is sloped: it has no flat working plane to draw on", pick.face,
                    pick.brushId),
        "Pick a horizontal face (a floor or a roof) or a vertical wall, or draw on the ground and move the brush "
        "afterwards.");
}

std::optional<Vec3> level_ray_plane(Vec3 origin, Vec3 dir, const LevelPlane& plane) {
    const float denom = dot(plane.n, dir);
    if (std::fabs(denom) < 1.0e-8f) return std::nullopt;
    const float t = dot(plane.n, plane.origin - origin) / denom;
    if (t < 0.0f) return std::nullopt;
    return origin + dir * t;
}

Vec2 level_plane_coords(const LevelPlane& plane, Vec3 point) {
    const Vec3 d = point - plane.origin;
    return Vec2{dot(d, plane.u), dot(d, plane.v)};
}

Vec3 level_plane_point(const LevelPlane& plane, float s, float t) { return plane.origin + plane.u * s + plane.v * t; }

LevelBrush level_default_brush(LevelBrushKind kind, LevelBrushMode mode, float grid) {
    LevelBrush b;
    b.kind = kind;
    b.mode = mode;
    const float side = std::max(2.0f, level_snap(2.0f, grid));
    b.size = Vec3{side, side, side};
    if (kind == LevelBrushKind::Arch) b.size = Vec3{std::max(3.0f, side), std::max(2.5f, side), 0.5f};
    if (kind == LevelBrushKind::Polygon) {
        const float h = side * 0.5f;
        b.points = {Vec2{-h, -h}, Vec2{-h, h}, Vec2{h, h}, Vec2{h, -h}};
        b.size = Vec3{0, side, 0};
    }
    b.position = Vec3{0, b.size.y * 0.5f, 0};
    level_round_brush(b);
    return b;
}

Result<LevelBrush> level_box_from_rect(const LevelPlane& plane, float s0, float t0, float s1, float t1, float height,
                                       LevelBrushMode mode, float grid) {
    s0 = level_snap(s0, grid);
    s1 = level_snap(s1, grid);
    t0 = level_snap(t0, grid);
    t1 = level_snap(t1, grid);
    height = level_snap(height, grid);
    const float ds = std::fabs(s1 - s0), dt = std::fabs(t1 - t0), dh = std::fabs(height);
    const char* what = ds < kLevelMinSize   ? "width"
                       : dt < kLevelMinSize ? "depth"
                       : dh < kLevelMinSize ? "height"
                                            : nullptr;
    if (what)
        return teach(
            std::format("the box has no {}: the rectangle is {} x {} m and the height {} m after snapping to the "
                        "{} m grid",
                        what, ds, dt, dh, grid),
            "Drag further than one grid step on the ground and then pull the height up, or lower the grid size.");
    LevelBrush b;
    b.kind = LevelBrushKind::Box;
    b.mode = mode;
    const float sc = (s0 + s1) * 0.5f, tc = (t0 + t1) * 0.5f;
    const Vec3 centre = level_plane_point(plane, sc, tc) + plane.n * (height * 0.5f);
    b.position = centre;
    if (plane.vertical) {
        b.rotation = Vec3{0, plane.yaw, 0};
        b.size = Vec3{ds, dt, dh};  // local x along u, y up (v), z along the normal
    } else {
        b.size = Vec3{ds, dh, dt};
    }
    level_round_brush(b);
    return b;
}

Result<LevelBrush> level_polygon_from_points(const LevelPlane& plane, std::span<const Vec2> clicks, float height,
                                             LevelBrushMode mode, float grid) {
    if (plane.vertical || std::fabs(plane.n.y) < 0.5f)
        return teach("a polygon is drawn on a horizontal plane (the ground or a floor)",
                     "Pick the ground or a horizontal face, then click the corners of the outline.");
    height = level_snap(height, grid);
    if (std::fabs(height) < kLevelMinSize)
        return teach(std::format("the polygon has no height after snapping to the {} m grid", grid),
                     "Pull the height up by at least one grid step.");
    if (clicks.size() < std::size_t(kLevelMinPolygonPoints))
        return teach(
            std::format("{} points clicked, a polygon needs at least {}", clicks.size(), kLevelMinPolygonPoints),
            "Click the corners of the outline one after the other, then close it.");
    std::vector<Vec2> pts;
    pts.reserve(clicks.size());
    for (const Vec2 c : clicks) pts.push_back(Vec2{level_snap(c.x, grid), level_snap(c.y, grid)});
    // the plane's s runs along world x and t along world z (a horizontal plane keeps u = +x, v = +z)
    const Vec2 first = pts.front();
    for (Vec2& p : pts) p = Vec2{p.x - first.x, p.y - first.y};
    if (level_polygon_area(pts) < 0.0) std::reverse(pts.begin(), pts.end());
    if (auto problem = level_polygon_check(pts))
        return teach(
            std::format("the outline is not a valid polygon: {} (at point {})", problem->message, problem->index),
            problem->hint);
    LevelBrush b;
    b.kind = LevelBrushKind::Polygon;
    b.mode = mode;
    b.points = std::move(pts);
    b.size = Vec3{0, std::fabs(height), 0};
    const Vec3 at = level_plane_point(plane, first.x, first.y);
    b.position = Vec3{at.x, plane.origin.y + plane.n.y * height * 0.5f, at.z};
    level_round_brush(b);
    return b;
}

// ------------------------------------------------------------------------------------------------------------- drags --
namespace {

// A face of a brush as the picking sees it: the unit outward normal in level space and in the brush's own frame, a point on it.
struct FaceInfo {
    Vec3 world{0, 1, 0};
    Vec3 local{0, 1, 0};
    Vec3 point{0, 0, 0};
};

Result<FaceInfo> face_info(const LevelBrush& b, std::string_view key) {
    const std::vector<std::string> keys = level_face_keys(b);
    if (std::find(keys.begin(), keys.end(), key) == keys.end())
        return teach(std::format("{} has no face \"{}\"", brush_label(b), key),
                     "Unknown face " + did_you_mean(key, keys, 24));
    auto fm = face_mesh(b);
    if (!fm.ok()) return fm.error();
    FaceInfo info;
    Vec3 sum{0, 0, 0};
    bool any = false;
    const ModelMesh& m = fm->mesh;
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        if (t >= m.triParts.size() || m.triParts[t] >= fm->keys.size() || fm->keys[m.triParts[t]] != key) continue;
        sum = sum + tri_normal(m, t);  // the area weights the sum: a big face of a smooth side wins
        if (!any) info.point = m.positions[m.indices[t * 3]];
        any = true;
    }
    if (!any || !(length(sum) > 1.0e-12f))
        return teach(std::format("the face \"{}\" of {} has no surface (it is cut away)", key, brush_label(b)),
                     "Drag a face that is still there, or change the brush's size or clips first.");
    info.world = unit_or(sum, Vec3{0, 1, 0});
    info.local = unit_or(level_brush_matrix(b).inverse().transform_dir(info.world), Vec3{0, 1, 0});
    return info;
}

// The distance the face really moves: it lands on the grid when its world normal is an axis, else the distance snaps.
float snapped_distance(const FaceInfo& f, float distance, float grid) {
    if (!(grid > 0.0f)) return distance;
    int axis = 0;
    float sign = 1.0f;
    if (axis_aligned(f.world, axis, sign)) {
        const float now = f.point[axis];
        const float target = level_snap(now + distance * sign, grid);
        return (target - now) * sign;
    }
    return level_snap(distance, grid);
}

Result<LevelDoc> commit_brush(const LevelDoc& doc, std::size_t index, LevelBrush brush) {
    // A drag runs this on every mouse move: check the ONE brush (against the materials and groups of the document, the rules
    // level_replace_brush applies) and copy the document once, instead of checking and copying all of it twice.
    level_round_brush(brush);
    LevelDoc mini = make_level_doc();
    mini.cellSize = doc.cellSize;
    mini.gridSize = doc.gridSize;
    mini.texelsPerMetre = doc.texelsPerMetre;
    mini.materials = doc.materials;
    mini.groups = doc.groups;
    mini.brushes.push_back(brush);
    const std::vector<LevelIssue> issues = level_doc_issues(mini, 1);
    if (!issues.empty()) {
        std::string pointer = issues.front().pointer;
        if (pointer.rfind("/brushes/0", 0) == 0) pointer = "/brushes/" + std::to_string(index) + pointer.substr(10);
        return Error{pointer.empty() ? issues.front().message : pointer + ": " + issues.front().message,
                     issues.front().hint};
    }
    // the document check does not build the solid: a corner pushed through the brush shows only there
    if (auto mesh = brush_mesh(brush, [](std::string_view) { return std::uint32_t(0); }); !mesh.ok())
        return mesh.error();
    LevelDoc work = doc;
    work.brushes[index] = std::move(brush);
    return work;
}

}  // namespace

Result<LevelDoc> level_drag_face(const LevelDoc& doc, std::size_t index, std::string_view faceKey, float distance,
                                 float grid) {
    if (auto ok = check_editable(doc, index); !ok.ok()) return ok.error();
    if (!std::isfinite(distance))
        return teach("the drag distance is not a number", "Give the distance in metres along the face's normal.");
    LevelBrush b = doc.brushes[index];
    if (b.kind == LevelBrushKind::Wedge && faceKey == "slope")
        return teach(
            brush_label(b) + ": the slope of a wedge cannot be dragged along its normal",
            "Drag the wedge's \"-y\", \"-z\", \"+x\" or \"-x\" face, or move its top corners (level_drag_vertex).");
    if (b.kind == LevelBrushKind::Arch && faceKey == "inner")
        return teach(brush_label(b) + ": the inside of an arch cannot be dragged",
                     "Change openingWidth and openingHeight with level.set_brush, or drag the outer faces.");
    if (faceKey.rfind("clip", 0) == 0) {
        const std::string num(faceKey.substr(4));
        const bool digits = !num.empty() && num.size() < 6 &&
                            std::all_of(num.begin(), num.end(), [](char c) { return c >= '0' && c <= '9'; });
        const std::size_t k = digits ? std::size_t(std::atoi(num.c_str())) : b.clips.size();
        if (k >= b.clips.size())
            return teach(std::format("{} has no face \"{}\"", brush_label(b), faceKey),
                         std::format("It has {} clip planes: clip0 to clip{}.", b.clips.size(),
                                     b.clips.empty() ? 0 : b.clips.size() - 1));
        // the plane moves along its own normal, the face with it (clips are measured in the brush's frame)
        b.clips[k].offset += distance;
        return commit_brush(doc, index, std::move(b));
    }
    auto info = face_info(b, faceKey);
    if (!info.ok()) return info.error();
    const float d = snapped_distance(*info, distance, grid);
    const Vec3 ln = info->local;

    if (b.kind == LevelBrushKind::Polygon && faceKey.rfind("side", 0) == 0) {
        const std::size_t n = b.points.size();
        const std::size_t i = std::size_t(std::atoi(std::string(faceKey.substr(4)).c_str()));
        if (i >= n)
            return teach(std::format("{} has no face \"{}\"", brush_label(b), faceKey),
                         std::format("It has {} sides: side0 to side{}.", n, n - 1));
        const Vec2 dir{ln.x, ln.z};
        const float l = length(dir);
        if (!(l > 0.5f)) return teach(brush_label(b) + ": that side is not vertical", "Drag a side of the outline.");
        const Vec2 move = dir * (d / l);
        b.points[i] = b.points[i] + move;
        b.points[(i + 1) % n] = b.points[(i + 1) % n] + move;
        return commit_brush(doc, index, std::move(b));
    }

    // a bounds face: the dominant axis of the local normal grows or shrinks, the opposite face stays where it is
    int axis = 0;
    for (int a = 1; a < 3; ++a)
        if (std::fabs(ln[a]) > std::fabs(ln[axis])) axis = a;
    if (std::fabs(ln[axis]) < 0.85f)
        return teach(std::format("the face \"{}\" of {} is slanted: it cannot be dragged along its normal", faceKey,
                                 brush_label(b)),
                     "Drag a face that is square to an axis, or resize the brush with level.set_brush.");
    const float sign = ln[axis] < 0.0f ? -1.0f : 1.0f;
    if (b.kind == LevelBrushKind::Polygon && axis != 1)
        return teach(brush_label(b) + ": only the top and bottom of a polygon and its sides can be dragged",
                     "Drag \"+y\" or \"-y\" to change the height, or a side to move its two points.");
    b.size[axis] += d;
    Vec3 centre{0, 0, 0};
    centre[axis] = sign * d * 0.5f;
    for (LevelClip& c : b.clips) c.offset -= dot(c.normal, centre);
    b.position = b.position + level_brush_matrix(b).transform_dir(centre);
    return commit_brush(doc, index, std::move(b));
}

namespace {

// The delta that puts the vertex's new position on the grid (only on the axes the drag moves along).
Vec3 snapped_delta(Vec3 from, Vec3 delta, float grid) {
    if (!(grid > 0.0f)) return delta;
    Vec3 out = delta;
    for (int a = 0; a < 3; ++a)
        if (std::fabs(delta[a]) > 1.0e-6f) out[a] = level_snap(from[a] + delta[a], grid) - from[a];
    return out;
}

Result<void> check_vertex_kind(const LevelBrush& b) {
    if (has_corners(b.kind) || b.kind == LevelBrushKind::Polygon) return {};
    return teach(
        std::format("{} is a {}: it has no corners or points to drag", brush_label(b), level_kind_name(b.kind)),
        "Boxes and wedges (their `corners`) and polygons (their points) can be reshaped by a corner or an edge; "
        "resize the other kinds by a face.");
}

void move_vertex(LevelBrush& b, int v, Vec3 localDelta) {
    if (b.kind == LevelBrushKind::Polygon)
        b.points[std::size_t(v)] = b.points[std::size_t(v)] + Vec2{localDelta.x, localDelta.z};
    else
        b.corners[std::size_t(v)] = b.corners[std::size_t(v)] + localDelta;
}

Result<void> check_vertex_index(const LevelBrush& b, int v) {
    if (v < 0 || v >= level_vertex_count(b))
        return teach(std::format("{} has no corner {}", brush_label(b), v),
                     std::format("A {} has {} corners (points) numbered from 0.", level_kind_name(b.kind),
                                 level_vertex_count(b)));
    return {};
}

}  // namespace

Result<LevelDoc> level_drag_vertex(const LevelDoc& doc, std::size_t index, int vertex, Vec3 worldDelta, float grid) {
    if (auto ok = check_editable(doc, index); !ok.ok()) return ok.error();
    LevelBrush b = doc.brushes[index];
    if (auto ok = check_vertex_kind(b); !ok.ok()) return ok.error();
    if (auto ok = check_vertex_index(b, vertex); !ok.ok()) return ok.error();
    const Vec3 delta = snapped_delta(level_vertex_position(b, vertex), worldDelta, grid);
    move_vertex(b, vertex, level_brush_matrix(b).inverse().transform_dir(delta));
    return commit_brush(doc, index, std::move(b));
}

Result<LevelDoc> level_drag_edge(const LevelDoc& doc, std::size_t index, int a, int c, Vec3 worldDelta, float grid) {
    if (auto ok = check_editable(doc, index); !ok.ok()) return ok.error();
    LevelBrush b = doc.brushes[index];
    if (auto ok = check_vertex_kind(b); !ok.ok()) return ok.error();
    bool isEdge = false;
    for (const auto& [x, y] : level_edges(b)) isEdge = isEdge || (x == a && y == c) || (x == c && y == a);
    if (!isEdge)
        return teach(
            std::format("{} has no edge between corners {} and {}", brush_label(b), a, c),
            "An edge joins two corners that differ in one axis only (a box's edges) or neighbouring points of a "
            "polygon.");
    const Vec3 delta = snapped_delta(level_vertex_position(b, a), worldDelta, grid);
    const Vec3 local = level_brush_matrix(b).inverse().transform_dir(delta);
    move_vertex(b, a, local);
    move_vertex(b, c, local);
    return commit_brush(doc, index, std::move(b));
}

Vec3 level_selection_center(const LevelDoc& doc, std::span<const std::size_t> indices) {
    Vec3 lo{std::numeric_limits<float>::max(), std::numeric_limits<float>::max(), std::numeric_limits<float>::max()};
    Vec3 hi{std::numeric_limits<float>::lowest(), std::numeric_limits<float>::lowest(),
            std::numeric_limits<float>::lowest()};
    bool any = false;
    for (std::size_t i : indices) {
        if (i >= doc.brushes.size()) continue;
        const LevelBounds bb = level_brush_bounds(doc.brushes[i]);
        for (int a = 0; a < 3; ++a) {
            lo[a] = std::min(lo[a], bb.min[a]);
            hi[a] = std::max(hi[a], bb.max[a]);
        }
        any = true;
    }
    return any ? (lo + hi) * 0.5f : Vec3{0, 0, 0};
}

namespace {

Result<void> check_selection(const LevelDoc& doc, std::span<const std::size_t> indices) {
    if (indices.empty())
        return teach("no brush is selected", "Click a brush in the view or in the Blockout panel's list first.");
    for (std::size_t i : indices)
        if (auto ok = check_editable(doc, i); !ok.ok()) return ok;
    return {};
}

}  // namespace

Result<LevelDoc> level_move_selection(const LevelDoc& doc, std::span<const std::size_t> indices, Vec3 delta,
                                      float grid) {
    if (auto ok = check_selection(doc, indices); !ok.ok()) return ok.error();
    Vec3 lo{std::numeric_limits<float>::max(), std::numeric_limits<float>::max(), std::numeric_limits<float>::max()};
    for (std::size_t i : indices) {
        const LevelBounds bb = level_brush_bounds(doc.brushes[i]);
        for (int a = 0; a < 3; ++a) lo[a] = std::min(lo[a], bb.min[a]);
    }
    LevelTransform t;
    t.translate = snapped_delta(lo, delta, grid);
    LevelDoc work = doc;
    if (auto r = level_transform_brushes(work, indices, t); !r.ok()) return r.error();
    return work;
}

Result<LevelDoc> level_rotate_selection(const LevelDoc& doc, std::span<const std::size_t> indices, int axis,
                                        float degrees, float snapStep, Vec3 pivot) {
    if (auto ok = check_selection(doc, indices); !ok.ok()) return ok.error();
    if (axis < 0 || axis > 2)
        return teach(std::format("rotation axis {} is not 0, 1 or 2", axis),
                     "Use 0 for x (pitch), 1 for y (yaw), 2 for z (roll).");
    LevelTransform t;
    t.rotate[axis] = level_snap_angle(degrees, snapStep);
    t.pivot = pivot;
    LevelDoc work = doc;
    if (auto r = level_transform_brushes(work, indices, t); !r.ok()) return r.error();
    return work;
}

// ------------------------------------------------------------------------------------------------- clip, hollow --
Result<LevelClipPlane> level_clip_plane_from_points(Vec3 p0, Vec3 p1, Vec3 viewDir) {
    const Vec3 line = p1 - p0;
    if (!(length(line) > 1.0e-3f))
        return teach("the two clip points are the same point", "Click two points at least a millimetre apart.");
    const Vec3 n = cross(line, viewDir);
    if (!(length(n) > 1.0e-4f * length(line) * std::max(length(viewDir), 1.0e-6f)))
        return teach("the clip line points along the view direction, so it does not define a plane",
                     "Turn the view a little, or click two points that are not in line with the camera.");
    LevelClipPlane plane;
    plane.normal = normalize(n);
    plane.offset = dot(plane.normal, p0);
    return plane;
}

Result<LevelDoc> level_clip_with_points(const LevelDoc& doc, std::size_t index, Vec3 p0, Vec3 p1, Vec3 viewDir,
                                        LevelClipKeep keep) {
    if (auto ok = check_editable(doc, index); !ok.ok()) return ok.error();
    auto plane = level_clip_plane_from_points(p0, p1, viewDir);
    if (!plane.ok()) return plane.error();
    LevelDoc work = doc;
    if (auto r = level_clip_brush(work, index, plane->normal, plane->offset, keep); !r.ok()) return r.error();
    return work;
}

Result<LevelDoc> level_hollow_request(const LevelDoc& doc, std::size_t index, float thickness,
                                      const std::vector<std::string>& open) {
    if (auto ok = check_editable(doc, index); !ok.ok()) return ok.error();
    LevelHollowOptions o;
    o.thickness = thickness;
    o.open = open;
    LevelDoc work = doc;
    if (auto r = level_hollow_brush(work, index, o); !r.ok()) return r.error();
    return work;
}

// ---------------------------------------------------------------------------------------------------------- select --
std::vector<std::size_t> level_select_for_click(const LevelDoc& doc, std::size_t index, bool alt) {
    if (index >= doc.brushes.size()) return {};
    const std::string& group = doc.brushes[index].group;
    if (alt || group.empty()) return {index};
    auto all = level_select_brushes(doc, {}, group);
    if (!all.ok() || all->empty()) return {index};
    return *all;
}

// ------------------------------------------------------------------------------------------------------------- rays --
std::optional<float> level_ray_line_param(Vec3 origin, Vec3 dir, Vec3 point, Vec3 line) {
    const float a = dot(dir, dir), b = dot(dir, line), c = dot(line, line);
    const Vec3 w = origin - point;
    const float d = dot(dir, w), e = dot(line, w);
    const float denom = a * c - b * b;
    if (!(a > 1.0e-12f) || !(c > 1.0e-12f) || !(denom > 1.0e-5f * a * c)) return std::nullopt;
    return (a * e - b * d) / denom;
}

float level_ray_point_distance(Vec3 origin, Vec3 dir, Vec3 point) {
    const float dd = dot(dir, dir);
    if (!(dd > 1.0e-12f)) return length(point - origin);
    const float s = std::max(0.0f, dot(point - origin, dir) / dd);
    return length(origin + dir * s - point);
}

// ---------------------------------------------------------------------------------------------------------- outlines --
std::vector<LevelSegment> level_bounds_outline(const LevelBrush& brush) {
    const LevelBounds bb = level_brush_bounds(brush);
    auto corner = [&](int i) {
        return Vec3{(i & 1) ? bb.max.x : bb.min.x, (i & 2) ? bb.max.y : bb.min.y, (i & 4) ? bb.max.z : bb.min.z};
    };
    std::vector<LevelSegment> out;
    for (int i = 0; i < 8; ++i)
        for (int bit = 1; bit <= 4; bit <<= 1)
            if (!(i & bit)) out.push_back({corner(i), corner(i | bit)});
    return out;
}

std::vector<LevelSegment> level_brush_outline(const LevelBrush& brush) {
    auto fm = face_mesh(brush);
    if (!fm.ok() || fm->mesh.triangle_count() == 0) return level_bounds_outline(brush);
    const ModelMesh& m = fm->mesh;
    using Key = std::array<std::int64_t, 3>;
    struct Edge {
        Key a, b;
        Vec3 pa, pb, n;
    };
    auto quantize = [](Vec3 p) {
        return Key{std::int64_t(std::llround(double(p.x) * 1000.0)), std::int64_t(std::llround(double(p.y) * 1000.0)),
                   std::int64_t(std::llround(double(p.z) * 1000.0))};
    };
    std::vector<Edge> edges;
    edges.reserve(m.triangle_count() * 3);
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 n = tri_normal(m, t);
        if (!(length(n) > 1.0e-12f)) continue;
        const Vec3 un = n * (1.0f / length(n));
        for (int k = 0; k < 3; ++k) {
            const Vec3 pa = m.positions[m.indices[t * 3 + std::size_t(k)]];
            const Vec3 pb = m.positions[m.indices[t * 3 + std::size_t((k + 1) % 3)]];
            Key qa = quantize(pa), qb = quantize(pb);
            if (qa == qb) continue;
            if (qb < qa) {
                std::swap(qa, qb);
                edges.push_back({qa, qb, pb, pa, un});
            } else {
                edges.push_back({qa, qb, pa, pb, un});
            }
        }
    }
    std::stable_sort(edges.begin(), edges.end(),
                     [](const Edge& x, const Edge& y) { return x.a != y.a ? x.a < y.a : x.b < y.b; });
    std::vector<LevelSegment> out;
    for (std::size_t i = 0; i < edges.size();) {
        std::size_t j = i + 1;
        while (j < edges.size() && edges[j].a == edges[i].a && edges[j].b == edges[i].b) ++j;
        bool sharp = j - i != 2;  // a boundary, or a seam of three faces
        for (std::size_t k = i + 1; k < j && !sharp; ++k) sharp = dot(edges[i].n, edges[k].n) < 0.9995f;
        if (sharp) out.push_back({edges[i].pa, edges[i].pb});
        i = j;
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------ what changed --
std::vector<std::size_t> level_changed_brushes(const LevelDoc& before, const LevelDoc& after) {
    std::vector<std::size_t> out;
    for (std::size_t j = 0; j < after.brushes.size(); ++j) {
        // an edit keeps the order: the same id at the same index is the common case (the search by id is the slow one)
        if (j < before.brushes.size() && before.brushes[j].id == after.brushes[j].id) {
            if (!(before.brushes[j] == after.brushes[j])) out.push_back(j);
            continue;
        }
        const int i = level_brush_index(before, after.brushes[j].id);
        if (i < 0 || !(before.brushes[std::size_t(i)] == after.brushes[j])) out.push_back(j);
    }
    return out;
}

std::optional<std::size_t> level_single_changed_brush(const LevelDoc& before, const LevelDoc& after) {
    if (before.brushes.size() != after.brushes.size()) return std::nullopt;
    if (before.cellSize != after.cellSize || before.gridSize != after.gridSize ||
        before.texelsPerMetre != after.texelsPerMetre || !(before.materials == after.materials) ||
        !(before.groups == after.groups) || !(before.guides == after.guides) ||
        !(before.texturing == after.texturing) || !(before.kit == after.kit))
        return std::nullopt;
    std::optional<std::size_t> found;
    for (std::size_t i = 0; i < before.brushes.size(); ++i) {
        if (before.brushes[i] == after.brushes[i]) continue;
        if (found || before.brushes[i].id != after.brushes[i].id) return std::nullopt;
        found = i;
    }
    return found;
}

// ------------------------------------------------------------------------------------------------- the arguments --
Json level_replace_args(const std::string& path, const LevelDoc& doc) {
    return Json::object({{"path", path}, {"doc", level_doc_to_json(doc)}});
}

Json level_brush_args(const std::string& path, const LevelBrush& brush) {
    LevelDoc tmp = make_level_doc();
    LevelBrush b = brush;
    const bool noId = b.id.empty();
    if (noId) b.id = "tmp";
    tmp.brushes.push_back(std::move(b));
    Json out = level_doc_to_json(tmp)["brushes"][std::size_t(0)];
    if (noId) out.erase("id");
    out["path"] = path;
    return out;
}

Json level_set_brush_args(const std::string& path, const LevelBrush& brush) {
    Json out = level_brush_args(path, brush);
    // level.set_brush's schema takes null for the optional ones only; the others go back to their default by value
    for (const char* key : {"name", "flip", "params", "corners", "clips", "faceMaterials", "group", "tags"})
        if (!out.contains(key)) out[key] = nullptr;
    const std::pair<const char*, Json> defaults[] = {
        {"kind", "box"},
        {"mode", "add"},
        {"position", Json::array({0, 0, 0})},
        {"rotation", Json::array({0, 0, 0})},
        {"size", Json::array({1, 1, 1})},
        {"material", "default"},
        {"locked", false},
    };
    for (const auto& d : defaults)
        if (!out.contains(d.first)) out[d.first] = d.second;
    return out;
}

// --------------------------------------------------------------------------------------------------------- undo --
std::optional<Json> level_undo_entry(const Json& commandResult) {
    if (!commandResult.is_object() || !commandResult.contains("restore")) return std::nullopt;
    const Json& r = commandResult["restore"];
    if (!r.is_object() || !r.contains("command") || !r["command"].is_string() || !r.contains("args") ||
        !r["args"].is_object())
        return std::nullopt;
    if (r["command"].get<std::string>() != "level.restore") return std::nullopt;
    return Json::object({{"$level", r}});
}

Json level_undo_args(const Json& entry) {
    if (!entry.is_object() || !entry.contains("$level") || !entry["$level"].is_object() ||
        !entry["$level"].contains("args") || !entry["$level"]["args"].is_object())
        return nullptr;
    return entry["$level"]["args"];
}

std::string level_undo_command(const Json& entry) {
    if (level_undo_args(entry).is_null() || !entry["$level"].contains("command") ||
        !entry["$level"]["command"].is_string())
        return std::string();
    return entry["$level"]["command"].get<std::string>();
}

std::string level_no_undo_note(const Json& commandResult) {
    if (!commandResult.is_object() || !commandResult.contains("restoreSkipped")) return std::string();
    const Json& s = commandResult["restoreSkipped"];
    return "This edit cannot be undone" + (s.is_string() ? ": " + s.get<std::string>() : std::string("."));
}

}  // namespace fa::editor
