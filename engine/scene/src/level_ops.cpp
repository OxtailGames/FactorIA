#include "fa/scene/level_ops.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/level_brush.h"

namespace fa {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kClipEpsilon = 1.0e-4;  // metres: a plane this close to the brush's far side does not cut it

double q4(double v) {
    const double r = std::round(v * 10000.0) / 10000.0;
    return r == 0.0 ? 0.0 : r;
}
float r4(double v) { return float(q4(v)); }

Error op_error(const std::string& pointer, const std::string& message, const std::string& hint) {
    return Error{pointer.empty() ? message : pointer + ": " + message, hint};
}

std::string brush_label(const LevelBrush& b) { return "brush '" + b.id + "'"; }

std::vector<std::string> slot_names(const LevelDoc& doc) {
    std::vector<std::string> out;
    out.reserve(doc.materials.size());
    for (const LevelMaterial& m : doc.materials) out.push_back(m.name);
    return out;
}

// The check every operation ends with: the rules of a parse. The first issue is the error.
Result<void> commit(LevelDoc& doc, LevelDoc&& work) {
    const std::vector<LevelIssue> issues = level_doc_issues(work, 1);
    if (!issues.empty()) return op_error(issues.front().pointer, issues.front().message, issues.front().hint);
    doc = std::move(work);
    return {};
}

// ---- rotations: R = Ry(yaw) * Rx(pitch) * Rz(roll), the convention of level_brush_matrix ----
struct M3 {
    double m[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
};

M3 euler_matrix(const Vec3& e) {
    const double p = double(e.x) * kPi / 180.0, y = double(e.y) * kPi / 180.0, r = double(e.z) * kPi / 180.0;
    const double cp = det::f64::cos(p), sp = det::f64::sin(p), cy = det::f64::cos(y), sy = det::f64::sin(y),
                 cr = det::f64::cos(r), sr = det::f64::sin(r);
    M3 out;
    out.m[0][0] = cy * cr + sy * sp * sr;
    out.m[0][1] = -cy * sr + sy * sp * cr;
    out.m[0][2] = sy * cp;
    out.m[1][0] = cp * sr;
    out.m[1][1] = cp * cr;
    out.m[1][2] = -sp;
    out.m[2][0] = -sy * cr + cy * sp * sr;
    out.m[2][1] = sy * sr + cy * sp * cr;
    out.m[2][2] = cy * cp;
    return out;
}

M3 mul(const M3& a, const M3& b) {
    M3 out;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) out.m[i][j] = a.m[i][0] * b.m[0][j] + a.m[i][1] * b.m[1][j] + a.m[i][2] * b.m[2][j];
    return out;
}

Vec3 matrix_euler(const M3& r) {
    const double sp = std::clamp(-r.m[1][2], -1.0, 1.0);
    const double pitch = det::f64::asin(sp);
    double yaw = 0, roll = 0;
    if (std::fabs(sp) < 0.999999) {
        yaw = det::f64::atan2(r.m[0][2], r.m[2][2]);
        roll = det::f64::atan2(r.m[1][0], r.m[1][1]);
    } else {  // looking straight up or down: yaw and roll turn the same axis, the roll is kept 0
        yaw = det::f64::atan2(-r.m[2][0], r.m[0][0]);
    }
    const double toDeg = 180.0 / kPi;
    return Vec3{r4(pitch * toDeg), r4(yaw * toDeg), r4(roll * toDeg)};
}

struct DVec {
    double x = 0, y = 0, z = 0;
};

// The points of the brush's local solid whose extremes bound it (the bounds with the corner offsets, a polygon's outline), clips ignored.
std::vector<DVec> local_hull(const LevelBrush& b) {
    std::vector<DVec> hull;
    const double hx = double(b.size.x) * 0.5, hy = double(b.size.y) * 0.5, hz = double(b.size.z) * 0.5;
    if (b.kind == LevelBrushKind::Box || b.kind == LevelBrushKind::Wedge) {
        for (int i = 0; i < 8; ++i) {
            if (!level_corner_valid(b.kind, i)) continue;
            const Vec3& o = b.corners[std::size_t(i)];
            hull.push_back(DVec{((i & 1) ? hx : -hx) + double(o.x), ((i & 2) ? hy : -hy) + double(o.y),
                                ((i & 4) ? hz : -hz) + double(o.z)});
        }
        return hull;
    }
    if (b.kind == LevelBrushKind::Polygon) {
        for (const Vec2& p : b.points) {
            hull.push_back(DVec{double(p.x), -hy, double(p.y)});
            hull.push_back(DVec{double(p.x), hy, double(p.y)});
        }
        return hull;
    }
    for (int i = 0; i < 8; ++i) hull.push_back(DVec{(i & 1) ? hx : -hx, (i & 2) ? hy : -hy, (i & 4) ? hz : -hz});
    return hull;
}

bool is_uniform(const Vec3& s) {
    const double scale = std::max({std::fabs(double(s.x)), std::fabs(double(s.y)), std::fabs(double(s.z))});
    return std::fabs(double(s.x) - double(s.y)) <= 1e-6 * scale && std::fabs(double(s.y) - double(s.z)) <= 1e-6 * scale;
}

Result<std::vector<std::size_t>> checked_indices(const LevelDoc& doc, std::span<const std::size_t> indices) {
    std::vector<std::size_t> out(indices.begin(), indices.end());
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
    for (std::size_t i : out)
        if (i >= doc.brushes.size())
            return op_error(
                "", std::format("brush index {} does not exist: the level has {} brushes", i, doc.brushes.size()),
                "Select brushes with level_select_brushes (or their ids in the commands).");
    return out;
}

Error too_many_brushes(std::size_t wanted) {
    return op_error("/brushes", std::format("{} brushes, at most {}", wanted, kLevelMaxBrushes),
                    "Split the level into several documents, each on its own LevelGeometry entity.");
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- numbers ----
void level_round_brush(LevelBrush& b) {
    auto round3 = [](Vec3& v) { v = Vec3{r4(v.x), r4(v.y), r4(v.z)}; };
    round3(b.position);
    round3(b.rotation);
    round3(b.size);
    for (Vec3& c : b.corners) round3(c);
    for (Vec2& p : b.points) p = Vec2{r4(p.x), r4(p.y)};
    for (LevelClip& c : b.clips) {
        round3(c.normal);
        c.offset = r4(c.offset);
    }
    b.openingWidth = r4(b.openingWidth);
    b.openingHeight = r4(b.openingHeight);
}

// ------------------------------------------------------------------------------------------------------ selecting ----
Result<std::vector<std::size_t>> level_select_brushes(const LevelDoc& doc, std::span<const std::string> ids,
                                                      std::string_view group) {
    std::vector<std::string> allIds;
    allIds.reserve(doc.brushes.size());
    for (const LevelBrush& b : doc.brushes) allIds.push_back(b.id);
    std::vector<bool> picked(doc.brushes.size(), false);
    for (std::size_t i = 0; i < ids.size(); ++i) {
        const int at = level_brush_index(doc, ids[i]);
        if (at < 0)
            return op_error("/ids/" + std::to_string(i), "there is no brush with the id '" + ids[i] + "'",
                            did_you_mean(ids[i], allIds) + " level.info lists the brushes.");
        picked[std::size_t(at)] = true;
    }
    if (!group.empty()) {
        if (level_group_index(doc, group) < 0) {
            std::vector<std::string> names;
            for (const LevelGroup& g : doc.groups) names.push_back(g.id);
            return op_error("/group", "there is no group '" + std::string(group) + "'",
                            names.empty() ? "The level has no groups: level.group makes one."
                                          : did_you_mean(group, names));
        }
        std::set<std::string> inside{std::string(group)};  // a parent is listed before its children
        for (const LevelGroup& g : doc.groups)
            if (!g.parent.empty() && inside.count(g.parent)) inside.insert(g.id);
        for (std::size_t i = 0; i < doc.brushes.size(); ++i)
            if (!doc.brushes[i].group.empty() && inside.count(doc.brushes[i].group)) picked[i] = true;
    }
    std::vector<std::size_t> out;
    for (std::size_t i = 0; i < picked.size(); ++i)
        if (picked[i]) out.push_back(i);
    return out;
}

// ------------------------------------------------------------------------------------------------------- brushes ----
Result<std::size_t> level_add_brush(LevelDoc& doc, LevelBrush brush, long long at) {
    if (doc.brushes.size() >= std::size_t(kLevelMaxBrushes)) return too_many_brushes(doc.brushes.size() + 1);
    LevelDoc work = doc;
    if (brush.id.empty()) brush.id = level_new_brush_id(work);
    level_round_brush(brush);
    const std::size_t index = (at < 0 || at >= (long long)work.brushes.size()) ? work.brushes.size() : std::size_t(at);
    work.brushes.insert(work.brushes.begin() + std::ptrdiff_t(index), std::move(brush));
    if (auto r = commit(doc, std::move(work)); !r) return r.error();
    return index;
}

Result<void> level_replace_brush(LevelDoc& doc, std::size_t index, LevelBrush brush) {
    if (index >= doc.brushes.size())
        return op_error(
            "", std::format("brush index {} does not exist: the level has {} brushes", index, doc.brushes.size()),
            "Use level.info to list the brushes.");
    LevelDoc work = doc;
    level_round_brush(brush);
    work.brushes[index] = std::move(brush);
    return commit(doc, std::move(work));
}

Result<void> level_remove_brushes(LevelDoc& doc, std::span<const std::size_t> indices) {
    auto sorted = checked_indices(doc, indices);
    if (!sorted) return sorted.error();
    LevelDoc work = doc;
    for (auto it = sorted->rbegin(); it != sorted->rend(); ++it)
        work.brushes.erase(work.brushes.begin() + std::ptrdiff_t(*it));
    return commit(doc, std::move(work));
}

// -------------------------------------------------------------------------------------------------------- moving ----
Result<LevelBrush> level_transformed_brush(const LevelBrush& in, const LevelTransform& t) {
    const Vec3 s = t.scale;
    for (int a = 0; a < 3; ++a)
        if (!(s[a] > 0.0f) || !std::isfinite(s[a]) || s[a] > 1.0e6f)
            return op_error(
                "/scale/" + std::to_string(a), std::format("the scale {} must be a positive number", s[a]),
                "A scale of 1 keeps the size; to mirror a brush use level.mirror (a negative scale would turn it "
                "inside out).");
    LevelBrush b = in;
    const bool rotates = !(t.rotate == Vec3{0, 0, 0});
    const bool scales = !(s == Vec3{1, 1, 1});
    Vec3 local = s;  // the scale along the brush's own axes
    if (scales && !is_uniform(s)) {
        if (rotates)
            return op_error("/scale", "a scale that differs per axis cannot be combined with a rotation in one move",
                            "Scale first, then rotate (two calls), or use the same number on every axis.");
        const auto multiple = [](double v, double step) {
            const double k = std::round(v / step);
            return std::fabs(v - k * step) <= 1e-3;
        };
        if (!multiple(in.rotation.x, 360.0) || !multiple(in.rotation.z, 360.0) || !multiple(in.rotation.y, 90.0))
            return op_error(
                "/scale",
                std::format("{} is turned [{}, {}, {}] degrees: a scale that differs per axis would shear it",
                            brush_label(in), in.rotation.x, in.rotation.y, in.rotation.z),
                "Use the same scale on every axis, or turn the brush to a multiple of 90 degrees around Y first (its "
                "size "
                "then changes along the right sides).");
        const long long quarter = std::llround(in.rotation.y / 90.0);
        if ((quarter % 2) != 0) std::swap(local.x, local.z);  // its local x lies along the world z
    }
    // position
    {
        const M3 rop = euler_matrix(t.rotate);
        DVec d{(double(in.position.x) - double(t.pivot.x)) * double(s.x),
               (double(in.position.y) - double(t.pivot.y)) * double(s.y),
               (double(in.position.z) - double(t.pivot.z)) * double(s.z)};
        if (rotates) {
            const DVec r{rop.m[0][0] * d.x + rop.m[0][1] * d.y + rop.m[0][2] * d.z,
                         rop.m[1][0] * d.x + rop.m[1][1] * d.y + rop.m[1][2] * d.z,
                         rop.m[2][0] * d.x + rop.m[2][1] * d.y + rop.m[2][2] * d.z};
            d = r;
        }
        b.position = Vec3{r4(double(t.pivot.x) + d.x + double(t.translate.x)),
                          r4(double(t.pivot.y) + d.y + double(t.translate.y)),
                          r4(double(t.pivot.z) + d.z + double(t.translate.z))};
        if (rotates) b.rotation = matrix_euler(mul(rop, euler_matrix(in.rotation)));
    }
    // size and what is measured in the brush's own frame
    if (scales) {
        b.size = Vec3{in.size.x * local.x, in.size.y * local.y, in.size.z * local.z};
        for (Vec3& c : b.corners) c = Vec3{c.x * local.x, c.y * local.y, c.z * local.z};
        for (Vec2& p : b.points) p = Vec2{p.x * local.x, p.y * local.z};
        b.openingWidth = in.openingWidth * local.x;
        b.openingHeight = in.openingHeight * local.y;
        for (LevelClip& c : b.clips) {
            const double nx = double(c.normal.x) / double(local.x), ny = double(c.normal.y) / double(local.y),
                         nz = double(c.normal.z) / double(local.z);
            const double len = std::sqrt(nx * nx + ny * ny + nz * nz);
            if (len > 0.0) {
                c.normal = Vec3{float(nx / len), float(ny / len), float(nz / len)};
                c.offset = float(double(c.offset) / len);
            }
        }
    }
    level_round_brush(b);
    return b;
}

Result<void> level_transform_brushes(LevelDoc& doc, std::span<const std::size_t> indices, const LevelTransform& t) {
    auto sorted = checked_indices(doc, indices);
    if (!sorted) return sorted.error();
    LevelDoc work = doc;
    for (std::size_t i : *sorted) {
        auto moved = level_transformed_brush(work.brushes[i], t);
        if (!moved) return moved.error();
        work.brushes[i] = std::move(*moved);
    }
    return commit(doc, std::move(work));
}

// ------------------------------------------------------------------------------------------------------- clipping ----
Result<std::vector<std::size_t>> level_clip_brush(LevelDoc& doc, std::size_t index, Vec3 normal, float offset,
                                                  LevelClipKeep keep) {
    if (index >= doc.brushes.size())
        return op_error(
            "", std::format("brush index {} does not exist: the level has {} brushes", index, doc.brushes.size()),
            "Use level.info to list the brushes.");
    const LevelBrush& src = doc.brushes[index];
    const double len =
        std::sqrt(double(normal.x) * normal.x + double(normal.y) * normal.y + double(normal.z) * normal.z);
    if (!std::isfinite(len) || len < 1e-6)
        return op_error("/normal", "the plane's normal has no direction",
                        "Give the direction the plane faces as [x, y, z], e.g. [0, 1, 0] for a horizontal cut.");
    if (src.clips.size() >= std::size_t(kLevelMaxClips))
        return op_error(
            "/id", std::format("{} already has {} clip planes, the most a brush has", brush_label(src), kLevelMaxClips),
            "Cut the brush into two brushes first (clip with keep \"both\" on a brush with fewer planes), or "
            "remove a plane with level.set_brush.");
    // The plane in the brush's local frame: world = position + R * flip(p), so n_l = flip(R^T n_w), d_l = d_w - n_w . position.
    const M3 r = euler_matrix(src.rotation);
    const double nw[3] = {double(normal.x) / len, double(normal.y) / len, double(normal.z) / len};
    double nl[3];
    for (int j = 0; j < 3; ++j) {
        nl[j] = r.m[0][j] * nw[0] + r.m[1][j] * nw[1] + r.m[2][j] * nw[2];
        if (src.flip[std::size_t(j)]) nl[j] = -nl[j];
    }
    const double dl = double(offset) / len - (nw[0] * double(src.position.x) + nw[1] * double(src.position.y) +
                                              nw[2] * double(src.position.z));
    double lo = std::numeric_limits<double>::max(), hi = std::numeric_limits<double>::lowest();
    for (const DVec& p : local_hull(src)) {
        const double v = nl[0] * p.x + nl[1] * p.y + nl[2] * p.z;
        lo = std::min(lo, v);
        hi = std::max(hi, v);
    }
    // The cut is measured against the shape the brush really is (round brushes, stairs and arches fill less than their bounds; the clips
    // it already has count), not its bounds: a plane that touches only the empty corners of the bounds cuts nothing and would use up
    // one of the 8 clips. A brush the kernel cannot build keeps the bounds' measure.
    if (auto mesh = brush_mesh(doc, index); mesh.ok() && !mesh->positions.empty()) {
        const double base =
            nw[0] * double(src.position.x) + nw[1] * double(src.position.y) + nw[2] * double(src.position.z);
        double mlo = std::numeric_limits<double>::max(), mhi = std::numeric_limits<double>::lowest();
        for (const Vec3& p : mesh->positions) {
            const double v = nw[0] * double(p.x) + nw[1] * double(p.y) + nw[2] * double(p.z) - base;
            mlo = std::min(mlo, v);
            mhi = std::max(mhi, v);
        }
        lo = mlo;
        hi = mhi;
    }
    if (dl >= hi - kClipEpsilon)
        return op_error(
            "/offset",
            std::format("the plane does not cut {}: it passes beyond the brush, on the side that is kept",
                        brush_label(src)),
            std::format("The brush spans {:.3f} to {:.3f} along the plane's normal; use an offset inside that "
                        "(measured from the world origin along the normal).",
                        lo + (nw[0] * src.position.x + nw[1] * src.position.y + nw[2] * src.position.z),
                        hi + (nw[0] * src.position.x + nw[1] * src.position.y + nw[2] * src.position.z)));
    if (dl <= lo + kClipEpsilon)
        return op_error("/offset", std::format("the plane would cut away the whole of {}", brush_label(src)),
                        "Use level.remove_brush to delete a brush, or move the plane into the brush.");
    LevelDoc work = doc;
    std::vector<std::size_t> result{index};
    auto make_clip = [&](bool flipSide) {
        LevelClip c;
        const double sgn = flipSide ? -1.0 : 1.0;
        c.normal = Vec3{float(sgn * nl[0]), float(sgn * nl[1]), float(sgn * nl[2])};
        c.offset = float(sgn * dl);
        return c;
    };
    const bool below = keep != LevelClipKeep::Above;
    if (keep == LevelClipKeep::Both) {
        LevelBrush other = work.brushes[index];
        other.clips.push_back(make_clip(true));
        level_round_brush(other);
        work.brushes[index].clips.push_back(make_clip(false));
        level_round_brush(work.brushes[index]);
        if (work.brushes.size() >= std::size_t(kLevelMaxBrushes)) return too_many_brushes(work.brushes.size() + 1);
        other.id = level_new_brush_id(work);
        work.brushes.insert(work.brushes.begin() + std::ptrdiff_t(index) + 1, std::move(other));
        result.push_back(index + 1);
    } else {
        work.brushes[index].clips.push_back(make_clip(!below));
        level_round_brush(work.brushes[index]);
    }
    if (auto c = commit(doc, std::move(work)); !c) return c.error();
    return result;
}

// -------------------------------------------------------------------------------------------------------- hollow ----
Result<std::size_t> level_hollow_brush(LevelDoc& doc, std::size_t index, const LevelHollowOptions& options) {
    if (index >= doc.brushes.size())
        return op_error(
            "", std::format("brush index {} does not exist: the level has {} brushes", index, doc.brushes.size()),
            "Use level.info to list the brushes.");
    const LevelBrush& src = doc.brushes[index];
    if (src.kind != LevelBrushKind::Box && src.kind != LevelBrushKind::Cylinder)
        return op_error(
            "/id",
            std::format("{} is a {}: hollow makes rooms out of boxes and cylinders", brush_label(src),
                        level_kind_name(src.kind)),
            "For a wedge, stairs, arch or polygon add a smaller \"subtract\" brush by hand with level.add_brush.");
    if (src.mode != LevelBrushMode::Add)
        return op_error("/id", std::format("{} is a \"subtract\" brush: it has no walls to hollow", brush_label(src)),
                        "Hollow the brush that adds the solid.");
    if (std::any_of(src.corners.begin(), src.corners.end(), [](const Vec3& c) { return !(c == Vec3{}); }))
        return op_error("/id", std::format("{} has moved corners: its inside is not an inset of it", brush_label(src)),
                        "Hollow a plain brush, or cut the inside out with a \"subtract\" brush by hand.");
    const float t = options.thickness;
    if (!(t > 0.0f) || !std::isfinite(t) || t > kLevelMaxSize)
        return op_error("/thickness", std::format("the wall thickness {} must be a positive number of metres", t),
                        "Use a thickness like 0.25.");
    bool open[6] = {false, false, false, false, false, false};  // -x +x -y +y -z +z
    static const std::vector<std::string> sides = {"+x", "-x", "+y", "-y", "+z", "-z"};
    const std::vector<std::string> allowed =
        src.kind == LevelBrushKind::Box ? sides : std::vector<std::string>{"+y", "-y"};
    for (std::size_t i = 0; i < options.open.size(); ++i) {
        const std::string& s = options.open[i];
        if (std::find(allowed.begin(), allowed.end(), s) == allowed.end())
            return op_error("/open/" + std::to_string(i),
                            std::format("a {} cannot leave '{}' open", level_kind_name(src.kind), s),
                            did_you_mean(s, allowed) + " Name the side to leave without a wall.");
        const int axis = s[1] == 'x' ? 0 : (s[1] == 'y' ? 1 : 2);
        open[axis * 2 + (s[0] == '+' ? 1 : 0)] = true;
    }
    // The inner solid in the brush's local frame: per axis from lo to hi.
    double lo[3], hi[3];
    const double half[3] = {double(src.size.x) * 0.5, double(src.size.y) * 0.5, double(src.size.z) * 0.5};
    for (int a = 0; a < 3; ++a) {
        const bool horizontalCylinder = src.kind == LevelBrushKind::Cylinder && a != 1;
        lo[a] = -half[a] + (open[a * 2] ? 0.0 : double(t));
        hi[a] = half[a] - (open[a * 2 + 1] ? 0.0 : double(t));
        if (horizontalCylinder) {  // the wall of a cylinder is all around it
            lo[a] = -half[a] + double(t);
            hi[a] = half[a] - double(t);
        }
        if (hi[a] - lo[a] < double(kLevelMinSize))
            return op_error("/thickness",
                            std::format("a wall of {} m leaves nothing inside {}: it is {} m {}", t, brush_label(src),
                                        a == 0 ? src.size.x : (a == 1 ? src.size.y : src.size.z),
                                        a == 0 ? "wide" : (a == 1 ? "high" : "deep")),
                            "Use a thinner wall, or make the brush larger.");
    }
    LevelBrush inner;
    inner.kind = src.kind;
    inner.mode = LevelBrushMode::Subtract;
    inner.rotation = src.rotation;
    inner.flip = src.flip;
    inner.sides = src.sides;
    inner.material = src.material;
    inner.group = src.group;
    inner.size = Vec3{float(hi[0] - lo[0]), float(hi[1] - lo[1]), float(hi[2] - lo[2])};
    // The centre of the inner solid, local -> world: position + R * flip(centre).
    DVec c{(lo[0] + hi[0]) * 0.5, (lo[1] + hi[1]) * 0.5, (lo[2] + hi[2]) * 0.5};
    // A clip plane of the brush moves in by the wall (the inset of a convex solid is its planes moved in), in the inner brush's
    // frame, which is the brush's shifted by the centre c.
    for (LevelClip clip : src.clips) {
        const double nlen = std::sqrt(double(clip.normal.x) * clip.normal.x + double(clip.normal.y) * clip.normal.y +
                                      double(clip.normal.z) * clip.normal.z);
        clip.offset = float(double(clip.offset) -
                            (double(clip.normal.x) * c.x + double(clip.normal.y) * c.y + double(clip.normal.z) * c.z) -
                            double(t) * nlen);
        inner.clips.push_back(clip);
    }
    if (src.flip[0]) c.x = -c.x;
    if (src.flip[1]) c.y = -c.y;
    if (src.flip[2]) c.z = -c.z;
    const M3 r = euler_matrix(src.rotation);
    inner.position = Vec3{float(double(src.position.x) + r.m[0][0] * c.x + r.m[0][1] * c.y + r.m[0][2] * c.z),
                          float(double(src.position.y) + r.m[1][0] * c.x + r.m[1][1] * c.y + r.m[1][2] * c.z),
                          float(double(src.position.z) + r.m[2][0] * c.x + r.m[2][1] * c.y + r.m[2][2] * c.z)};
    LevelDoc work = doc;
    if (work.brushes.size() >= std::size_t(kLevelMaxBrushes)) return too_many_brushes(work.brushes.size() + 1);
    inner.id = level_new_brush_id(work);
    level_round_brush(inner);
    work.brushes.insert(work.brushes.begin() + std::ptrdiff_t(index) + 1, std::move(inner));
    if (!src.clips
             .empty()) {  // a cut the walls would eat entirely leaves no inside: the kernel says so before the document does
        if (auto m = brush_mesh(work, index + 1); !m.ok() || m->empty())
            return op_error("/thickness",
                            std::format("a wall of {} m leaves nothing inside {} once its clip planes are counted", t,
                                        brush_label(src)),
                            "Use a thinner wall, or move the clip planes out (level.set_brush clips).");
    }
    if (auto c2 = commit(doc, std::move(work)); !c2) return c2.error();
    return index + 1;
}

// -------------------------------------------------------------------------------------------------------- mirror ----
Result<LevelBrush> level_mirrored_brush(const LevelBrush& in, int axis, float at) {
    if (axis < 0 || axis > 2)
        return op_error("/axis", "the axis must be x, y or z", "Mirror across the plane x = at, y = at or z = at.");
    LevelBrush b = in;
    // world' = S(world), S = reflection across the plane: R F -> (S R S)(S F), so the brush keeps its local frame, turns by S R S and
    // toggles its flip on the axis.
    b.position[axis] = r4(2.0 * double(at) - double(in.position[axis]));
    M3 r = euler_matrix(in.rotation);
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j)
            if ((i == axis) != (j == axis)) r.m[i][j] = -r.m[i][j];
    b.rotation = matrix_euler(r);
    b.flip[std::size_t(axis)] = !in.flip[std::size_t(axis)];
    level_round_brush(b);
    return b;
}

Result<std::vector<std::size_t>> level_mirror_brushes(LevelDoc& doc, std::span<const std::size_t> indices, int axis,
                                                      float at, bool copy) {
    auto sorted = checked_indices(doc, indices);
    if (!sorted) return sorted.error();
    if (sorted->empty()) return op_error("/ids", "no brush to mirror", "Name brushes with `ids` or a `group`.");
    if (copy && doc.brushes.size() + sorted->size() > std::size_t(kLevelMaxBrushes))
        return too_many_brushes(doc.brushes.size() + sorted->size());
    LevelDoc work = doc;
    std::vector<std::size_t> result;
    for (std::size_t i : *sorted) {
        auto m = level_mirrored_brush(doc.brushes[i], axis, at);
        if (!m) return m.error();
        if (copy) {
            m->id = level_new_brush_id(work);
            work.brushes.push_back(std::move(*m));
            result.push_back(work.brushes.size() - 1);
        } else {
            work.brushes[i] = std::move(*m);
            result.push_back(i);
        }
    }
    if (auto c = commit(doc, std::move(work)); !c) return c.error();
    return result;
}

// --------------------------------------------------------------------------------------------------------- array ----
Result<std::vector<std::size_t>> level_array_brushes(LevelDoc& doc, std::span<const std::size_t> indices, int count,
                                                     const LevelTransform& step, std::string_view group) {
    auto sorted = checked_indices(doc, indices);
    if (!sorted) return sorted.error();
    if (sorted->empty()) return op_error("/ids", "no brush to repeat", "Name brushes with `ids` or a `group`.");
    if (count < 1 || count > kLevelMaxArrayCount)
        return op_error("/count", std::format("count is {}, outside 1 to {}", count, kLevelMaxArrayCount),
                        "Repeat in several calls, each taking the last copies.");
    if (std::uint64_t(sorted->size()) * std::uint64_t(count) + doc.brushes.size() > std::uint64_t(kLevelMaxBrushes))
        return too_many_brushes(std::size_t(std::min<std::uint64_t>(
            std::uint64_t(sorted->size()) * std::uint64_t(count) + doc.brushes.size(), 1u << 30)));
    const int turned =
        (step.rotate.x != 0.0f ? 1 : 0) + (step.rotate.y != 0.0f ? 1 : 0) + (step.rotate.z != 0.0f ? 1 : 0);
    if (turned > 1)
        return op_error("/rotate", "an array turns around one axis: give only one of pitch, yaw and roll",
                        "Turn around Y for a ring of walls or a spiral stair: \"rotate\": [0, 22.5, 0].");
    LevelDoc work = doc;
    std::string commonGroup;  // the group of the originals, when they share one
    for (std::size_t n = 0; n < sorted->size(); ++n) {
        const std::string& g = doc.brushes[(*sorted)[n]].group;
        if (n == 0)
            commonGroup = g;
        else if (g != commonGroup)
            commonGroup.clear();
    }
    if (!group.empty() && level_group_index(work, group) < 0) {
        if (work.groups.size() >= std::size_t(kLevelMaxGroups))
            return op_error("/groups", std::format("{} groups, at most {}", work.groups.size() + 1, kLevelMaxGroups),
                            "Pass an existing group.");
        LevelGroup g;
        g.id = std::string(group);
        g.parent = commonGroup;
        work.groups.push_back(std::move(g));
    }
    std::vector<std::size_t> result;
    for (int k = 1; k <= count; ++k) {
        LevelTransform t = step;
        t.translate = Vec3{step.translate.x * float(k), step.translate.y * float(k), step.translate.z * float(k)};
        t.rotate = Vec3{step.rotate.x * float(k), step.rotate.y * float(k), step.rotate.z * float(k)};
        t.scale = Vec3{float(det::f64::pow(double(step.scale.x), k)), float(det::f64::pow(double(step.scale.y), k)),
                       float(det::f64::pow(double(step.scale.z), k))};
        for (std::size_t i : *sorted) {
            auto copy = level_transformed_brush(doc.brushes[i], t);
            if (!copy) return copy.error();
            copy->id = level_new_brush_id(work);
            if (!group.empty()) copy->group = std::string(group);
            work.brushes.push_back(std::move(*copy));
            result.push_back(work.brushes.size() - 1);
        }
    }
    if (auto c = commit(doc, std::move(work)); !c) return c.error();
    return result;
}

// -------------------------------------------------------------------------------------------------------- groups ----
Result<bool> level_edit_group(LevelDoc& doc, const LevelGroupEdit& edit, std::span<const std::size_t> assign) {
    for (std::size_t i : assign)
        if (i >= doc.brushes.size())
            return op_error(
                "", std::format("brush index {} does not exist: the level has {} brushes", i, doc.brushes.size()),
                "Select brushes with level_select_brushes.");
    LevelDoc work = doc;
    int at = level_group_index(work, edit.id);
    const bool created = at < 0;
    if (created) {
        if (work.groups.size() >= std::size_t(kLevelMaxGroups))
            return op_error("/groups", std::format("{} groups, at most {}", work.groups.size() + 1, kLevelMaxGroups),
                            "Merge groups: they are folders for the editor.");
        LevelGroup g;
        g.id = edit.id;
        work.groups.push_back(std::move(g));
        at = int(work.groups.size()) - 1;
    }
    LevelGroup& g = work.groups[std::size_t(at)];
    if (edit.name) g.name = *edit.name;
    if (edit.visible) g.visible = *edit.visible;
    if (edit.locked) g.locked = *edit.locked;
    if (edit.parent) {
        if (!edit.parent->empty()) {
            const int p = level_group_index(work, *edit.parent);
            if (p < 0 || p >= at) {
                std::vector<std::string> before;
                for (int i = 0; i < at; ++i) before.push_back(work.groups[std::size_t(i)].id);
                return op_error("/parent",
                                p < 0 ? "there is no group '" + *edit.parent + "'"
                                      : "the group '" + *edit.parent + "' is listed after '" + edit.id +
                                            "', and a parent must come first",
                                before.empty() ? "Make the parent group first with level.group."
                                               : did_you_mean(*edit.parent, before));
            }
        }
        g.parent = *edit.parent;
    }
    for (std::size_t i : assign) work.brushes[i].group = edit.id;
    if (auto c = commit(doc, std::move(work)); !c) return c.error();
    return created;
}

Result<void> level_ungroup(LevelDoc& doc, std::string_view id) {
    const int at = level_group_index(doc, id);
    if (at < 0) {
        std::vector<std::string> names;
        for (const LevelGroup& g : doc.groups) names.push_back(g.id);
        return op_error("/group", "there is no group '" + std::string(id) + "'",
                        names.empty() ? "The level has no groups." : did_you_mean(id, names));
    }
    LevelDoc work = doc;
    const std::string parent = work.groups[std::size_t(at)].parent;
    for (LevelBrush& b : work.brushes)
        if (b.group == id) b.group = parent;
    for (LevelGroup& g : work.groups)
        if (g.parent == id) g.parent = parent;
    work.groups.erase(work.groups.begin() + at);
    return commit(doc, std::move(work));
}

// ----------------------------------------------------------------------------------------------------- materials ----
Result<void> level_assign_face_material(LevelDoc& doc, std::size_t index, std::span<const std::string> faces,
                                        std::string_view slot) {
    if (index >= doc.brushes.size())
        return op_error(
            "", std::format("brush index {} does not exist: the level has {} brushes", index, doc.brushes.size()),
            "Use level.info to list the brushes.");
    if (!slot.empty() && level_material_index(doc, slot) < 0) {
        const std::vector<std::string> names = slot_names(doc);
        return op_error("/slot", "there is no material slot '" + std::string(slot) + "'",
                        did_you_mean(slot, names) + " level.set_materials makes a slot.");
    }
    LevelDoc work = doc;
    LevelBrush& b = work.brushes[index];
    if (faces.empty()) {
        if (slot.empty()) return op_error("/slot", "a whole brush needs a slot", "Name the slot, e.g. \"brick\".");
        b.material = std::string(slot);
        b.faceMaterials.clear();
    } else {
        std::vector<std::string> valid = level_face_keys(b);
        for (const std::string& w : level_face_wildcards(b)) valid.push_back(w);
        for (std::size_t i = 0; i < faces.size(); ++i) {
            if (std::find(valid.begin(), valid.end(), faces[i]) == valid.end())
                return op_error(
                    "/faces/" + std::to_string(i),
                    std::format("{} is a {}: it has no face '{}'", brush_label(b), level_kind_name(b.kind), faces[i]),
                    did_you_mean(faces[i], valid) + " (docs/modeling/MODELING_LEVELS.md lists the faces.)");
            auto entry = std::find_if(b.faceMaterials.begin(), b.faceMaterials.end(),
                                      [&](const auto& kv) { return kv.first == faces[i]; });
            if (slot.empty()) {
                if (entry != b.faceMaterials.end()) b.faceMaterials.erase(entry);
            } else if (entry != b.faceMaterials.end()) {
                entry->second = std::string(slot);
            } else {
                b.faceMaterials.emplace_back(faces[i], std::string(slot));
            }
        }
    }
    return commit(doc, std::move(work));
}

Result<void> level_set_material_slot(LevelDoc& doc, const LevelMaterial& slot) {
    LevelDoc work = doc;
    const int at = level_material_index(work, slot.name);
    if (at >= 0)
        work.materials[std::size_t(at)] = slot;
    else
        work.materials.push_back(slot);
    return commit(doc, std::move(work));
}

namespace {
bool brush_uses_slot(const LevelBrush& b, std::string_view name) {
    if (b.material == name) return true;
    return std::any_of(b.faceMaterials.begin(), b.faceMaterials.end(),
                       [&](const auto& kv) { return kv.second == name; });
}
}  // namespace

Result<void> level_remove_material_slot(LevelDoc& doc, std::string_view name, std::string_view replacement) {
    const int at = level_material_index(doc, name);
    if (at < 0) {
        const std::vector<std::string> names = slot_names(doc);
        return op_error("/materials", "there is no material slot '" + std::string(name) + "'",
                        did_you_mean(name, names));
    }
    if (name == "default")
        return op_error("/materials/default", "the slot \"default\" cannot be removed",
                        "Brushes use it unless they name another slot; change its look instead.");
    std::vector<std::string> users;
    for (const LevelBrush& b : doc.brushes)
        if (brush_uses_slot(b, name)) users.push_back(b.id);
    if (!users.empty() && replacement.empty()) {
        std::string list;
        for (std::size_t i = 0; i < users.size() && i < 8; ++i) list += (i ? ", " : "") + users[i];
        return op_error("/materials/" + std::string(name),
                        std::format("{} brush(es) use the slot '{}' ({}{})", users.size(), name, list,
                                    users.size() > 8 ? ", ..." : ""),
                        "Pass `replaceWith` with the slot they should use instead.");
    }
    if (!replacement.empty()) {
        if (replacement == name || level_material_index(doc, replacement) < 0) {
            const std::vector<std::string> names = slot_names(doc);
            return op_error("/replaceWith",
                            replacement == name ? "the replacement is the slot being removed"
                                                : "there is no material slot '" + std::string(replacement) + "'",
                            did_you_mean(replacement, names));
        }
    }
    LevelDoc work = doc;
    for (LevelBrush& b : work.brushes) {
        if (b.material == name) b.material = std::string(replacement);
        for (auto& kv : b.faceMaterials)
            if (kv.second == name) kv.second = std::string(replacement);
    }
    work.materials.erase(work.materials.begin() + at);
    return commit(doc, std::move(work));
}

Result<void> level_rename_material_slot(LevelDoc& doc, std::string_view from, std::string_view to) {
    const int at = level_material_index(doc, from);
    if (at < 0) {
        const std::vector<std::string> names = slot_names(doc);
        return op_error("/materials", "there is no material slot '" + std::string(from) + "'",
                        did_you_mean(from, names));
    }
    if (from == "default")
        return op_error("/materials/default", "the slot \"default\" cannot be renamed",
                        "Brushes use it unless they name another slot; add a new slot instead.");
    if (level_material_index(doc, to) >= 0)
        return op_error("/rename", "the slot '" + std::string(to) + "' exists already", "Choose a name no slot has.");
    LevelDoc work = doc;
    work.materials[std::size_t(at)].name = std::string(to);
    for (LevelBrush& b : work.brushes) {
        if (b.material == from) b.material = std::string(to);
        for (auto& kv : b.faceMaterials)
            if (kv.second == from) kv.second = std::string(to);
    }
    return commit(doc, std::move(work));
}

}  // namespace fa
