#include "fa/scene/level_doc.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <limits>
#include <set>
#include <string_view>
#include <unordered_map>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

const char* kLevelForm =
    "A level document is {\"format\": \"factoria.level/1\", \"cellSize\": 16, \"materials\": {\"default\": {}}, "
    "\"brushes\": [{\"id\": \"b1\", \"kind\": \"box\", \"mode\": \"add\", \"position\": [0, 1.5, 0], \"size\": [8, 3, "
    "6]}]}; "
    "only \"format\" is required (see the header fa/scene/level_doc.h and schemas/level.schema.json).";

// ------------------------------------------------------------------------------------------------------ numbers ----
// Numbers are kept to 4 decimals (0.1 mm): the same text on arm64 and x86, and a parse of what was written is equal.
double q4(double v) {
    const double r = std::round(v * 10000.0) / 10000.0;
    return r == 0.0 ? 0.0 : r;  // never "-0.0"
}
float qf(double v) { return float(q4(v)); }
Json num(float v) { return Json(q4(double(v))); }
Json vec2_json(Vec2 v) { return Json::array({num(v.x), num(v.y)}); }
Json vec3_json(Vec3 v) { return Json::array({num(v.x), num(v.y), num(v.z)}); }

bool in_range(double v, double lo, double hi) { return v >= lo && v <= hi; }  // false for NaN

Error doc_error(std::string_view file, const std::string& pointer, const std::string& message,
                const std::string& hint) {
    return Error{std::format("{}: {}: {}", file, pointer.empty() ? "/" : pointer, message), hint};
}

// A JSON pointer segment: "~" and "/" are escaped.
std::string seg(std::string_view key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

Result<void> check_keys(const Json& obj, const std::string& base, const std::vector<std::string>& known,
                        std::string_view file, const char* what) {
    for (auto it = obj.begin(); it != obj.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return doc_error(file, base + "/" + seg(it.key()), std::format("unknown key '{}' in {}", it.key(), what),
                             did_you_mean(it.key(), known) + " " + kLevelForm);
    return {};
}

Result<void> read_num(const Json& v, const std::string& ptr, std::string_view file, const char* what, float& out) {
    if (!v.is_number() || !std::isfinite(v.get<double>()))
        return doc_error(file, ptr, std::format("{} must be a number", what), "Write a plain number of metres.");
    const double d = v.get<double>();
    if (std::fabs(d) > 1.0e9)
        return doc_error(file, ptr, std::format("{} is {}, far outside any level", what, d),
                         "Positions and sizes are metres: use a number below 100000.");
    out = qf(d);
    return {};
}

Result<void> read_int(const Json& v, const std::string& ptr, std::string_view file, const char* what,
                      std::int32_t& out) {
    if (!v.is_number_integer())
        return doc_error(file, ptr, std::format("{} must be an integer", what), "Write a whole number, like 8.");
    const double d = v.get<double>();
    if (!in_range(d, -1.0e9, 1.0e9))
        return doc_error(file, ptr, std::format("{} is {}, far outside its range", what, d),
                         "Use a small whole number.");
    out = std::int32_t(v.get<long long>());
    return {};
}

Result<void> read_string(const Json& v, const std::string& ptr, std::string_view file, const char* what,
                         std::string& out) {
    if (!v.is_string())
        return doc_error(file, ptr, std::format("{} must be a string", what), "Write it between double quotes.");
    out = v.get<std::string>();
    return {};
}

Result<void> read_bool(const Json& v, const std::string& ptr, std::string_view file, const char* what, bool& out) {
    if (!v.is_boolean())
        return doc_error(file, ptr, std::format("{} must be true or false", what), "Write true or false.");
    out = v.get<bool>();
    return {};
}

Result<void> read_vec(const Json& v, const std::string& ptr, std::string_view file, const char* what, std::size_t n,
                      float* out) {
    if (!v.is_array() || v.size() != n)
        return doc_error(file, ptr, std::format("{} must be an array of {} numbers", what, n),
                         n == 2 ? "Write it like [1, 2]." : "Write it like [1, 2, 3].");
    for (std::size_t i = 0; i < n; ++i)
        if (auto r = read_num(v[i], ptr + "/" + std::to_string(i), file, what, out[i]); !r) return r.error();
    return {};
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool parse_color(const std::string& s, LevelColor& out) {
    if ((s.size() != 7 && s.size() != 9) || s[0] != '#') return false;
    int v[8] = {0, 0, 0, 0, 0, 0, 15, 15};
    for (std::size_t i = 1; i < s.size(); ++i) {
        v[i - 1] = hex_digit(s[i]);
        if (v[i - 1] < 0) return false;
    }
    out = LevelColor{std::uint8_t(v[0] * 16 + v[1]), std::uint8_t(v[2] * 16 + v[3]), std::uint8_t(v[4] * 16 + v[5]),
                     std::uint8_t(v[6] * 16 + v[7])};
    return true;
}

std::string color_text(const LevelColor& c) {
    return c.a == 255 ? std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b)
                      : std::format("#{:02x}{:02x}{:02x}{:02x}", c.r, c.g, c.b, c.a);
}

bool valid_name(std::string_view s) {
    if (s.empty() || s.size() > std::size_t(kLevelMaxIdLength)) return false;
    for (char c : s) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
                        c == '-' || c == '.';
        if (!ok) return false;
    }
    return true;
}

bool has_digits_suffix(std::string_view key, std::string_view prefix) {
    if (key.size() <= prefix.size() || key.substr(0, prefix.size()) != prefix) return false;
    for (std::size_t i = prefix.size(); i < key.size(); ++i)
        if (key[i] < '0' || key[i] > '9') return false;
    return true;
}

bool has_params(LevelBrushKind k) { return k != LevelBrushKind::Box && k != LevelBrushKind::Wedge; }
bool has_corners(LevelBrushKind k) { return k == LevelBrushKind::Box || k == LevelBrushKind::Wedge; }

std::vector<std::string> param_keys(LevelBrushKind k) {
    switch (k) {
        case LevelBrushKind::Cylinder: return {"sides"};
        case LevelBrushKind::Stairs: return {"steps"};
        case LevelBrushKind::Arch: return {"segments", "openingWidth", "openingHeight"};
        case LevelBrushKind::Polygon: return {"points"};
        default: return {};
    }
}

}  // namespace

// --------------------------------------------------------------------------------------------------------- names ----
const char* level_kind_name(LevelBrushKind kind) {
    switch (kind) {
        case LevelBrushKind::Box: return "box";
        case LevelBrushKind::Wedge: return "wedge";
        case LevelBrushKind::Cylinder: return "cylinder";
        case LevelBrushKind::Stairs: return "stairs";
        case LevelBrushKind::Arch: return "arch";
        case LevelBrushKind::Polygon: return "polygon";
    }
    return "box";
}

const char* level_mode_name(LevelBrushMode mode) { return mode == LevelBrushMode::Subtract ? "subtract" : "add"; }

std::vector<std::string> level_kind_names() { return {"box", "wedge", "cylinder", "stairs", "arch", "polygon"}; }
std::vector<std::string> level_mode_names() { return {"add", "subtract"}; }

std::string level_corner_key(int index) {
    if (index < 0 || index > 7) return {};
    std::string key;
    key += (index & 1) ? "+x" : "-x";
    key += (index & 2) ? "+y" : "-y";
    key += (index & 4) ? "+z" : "-z";
    return key;
}

int level_corner_index(std::string_view key) {
    for (int i = 0; i < 8; ++i)
        if (key == level_corner_key(i)) return i;
    return -1;
}

bool level_corner_valid(LevelBrushKind kind, int index) {
    if (index < 0 || index > 7) return false;
    if (kind == LevelBrushKind::Box) return true;
    if (kind == LevelBrushKind::Wedge) return !((index & 2) && (index & 4));
    return false;
}

std::vector<std::string> level_face_keys(const LevelBrush& b) {
    std::vector<std::string> keys;
    auto numbered = [&](const char* prefix, std::int32_t n) {
        for (std::int32_t i = 0; i < n; ++i) keys.push_back(prefix + std::to_string(i));
    };
    switch (b.kind) {
        case LevelBrushKind::Box: keys = {"+x", "-x", "+y", "-y", "+z", "-z"}; break;
        case LevelBrushKind::Wedge: keys = {"slope", "-z", "-y", "+x", "-x"}; break;
        case LevelBrushKind::Cylinder:
            keys = {"+y", "-y"};
            numbered("side", std::clamp(b.sides, 0, kLevelMaxSides));
            break;
        case LevelBrushKind::Stairs:
            keys = {"-y", "-z", "+x", "-x"};
            numbered("tread", std::clamp(b.steps, 0, kLevelMaxSteps));
            numbered("riser", std::clamp(b.steps, 0, kLevelMaxSteps));
            break;
        case LevelBrushKind::Arch: keys = {"+z", "-z", "+y", "-y", "+x", "-x", "inner"}; break;
        case LevelBrushKind::Polygon:
            keys = {"+y", "-y"};
            numbered("side", std::int32_t(std::min<std::size_t>(b.points.size(), std::size_t(kLevelMaxPolygonPoints))));
            break;
    }
    numbered("clip", std::int32_t(std::min<std::size_t>(b.clips.size(), std::size_t(kLevelMaxClips))));
    return keys;
}

std::vector<std::string> level_face_wildcards(const LevelBrush& b) {
    std::vector<std::string> out;
    if (b.kind == LevelBrushKind::Cylinder || b.kind == LevelBrushKind::Polygon) out.push_back("side");
    if (b.kind == LevelBrushKind::Stairs) {
        out.push_back("tread");
        out.push_back("riser");
    }
    if (!b.clips.empty()) out.push_back("clip");
    return out;
}

std::string level_face_material(const LevelBrush& b, std::string_view key) {
    for (const auto& [k, slot] : b.faceMaterials)
        if (k == key) return slot;
    for (const char* wildcard : {"side", "tread", "riser", "clip"})
        if (has_digits_suffix(key, wildcard))
            for (const auto& [k, slot] : b.faceMaterials)
                if (k == wildcard) return slot;
    return b.material;
}

// ------------------------------------------------------------------------------------------------------ lookups ----
LevelDoc make_level_doc() {
    LevelDoc doc;
    LevelMaterial def;
    def.name = "default";
    doc.materials.push_back(def);
    return doc;
}

int level_material_index(const LevelDoc& doc, std::string_view name) {
    for (std::size_t i = 0; i < doc.materials.size(); ++i)
        if (doc.materials[i].name == name) return int(i);
    return -1;
}

int level_group_index(const LevelDoc& doc, std::string_view id) {
    for (std::size_t i = 0; i < doc.groups.size(); ++i)
        if (doc.groups[i].id == id) return int(i);
    return -1;
}

int level_brush_index(const LevelDoc& doc, std::string_view id) {
    for (std::size_t i = 0; i < doc.brushes.size(); ++i)
        if (doc.brushes[i].id == id) return int(i);
    return -1;
}

std::string level_new_brush_id(const LevelDoc& doc) {
    long long largest = 0;
    for (const LevelBrush& b : doc.brushes) {
        if (b.id.size() < 2 || b.id.size() > 10 || b.id[0] != 'b') continue;
        bool digits = true;
        for (std::size_t i = 1; i < b.id.size(); ++i) digits = digits && b.id[i] >= '0' && b.id[i] <= '9';
        if (digits) largest = std::max(largest, std::stoll(b.id.substr(1)));
    }
    return "b" + std::to_string(largest + 1);
}

// ------------------------------------------------------------------------------------------------------- geometry ----
namespace {

struct DVec {
    double x = 0, y = 0, z = 0;
};

constexpr double kPi = 3.14159265358979323846;

// R = Ry(yaw) * Rx(pitch) * Rz(roll), the columns of the matrix in double precision.
void rotation_matrix(const Vec3& euler, double m[3][3]) {
    const double p = double(euler.x) * kPi / 180.0, y = double(euler.y) * kPi / 180.0,
                 r = double(euler.z) * kPi / 180.0;
    const double cp = det::f64::cos(p), sp = det::f64::sin(p), cy = det::f64::cos(y), sy = det::f64::sin(y),
                 cr = det::f64::cos(r), sr = det::f64::sin(r);
    const double ry[3][3] = {{cy, 0, sy}, {0, 1, 0}, {-sy, 0, cy}};
    const double rx[3][3] = {{1, 0, 0}, {0, cp, -sp}, {0, sp, cp}};
    const double rz[3][3] = {{cr, -sr, 0}, {sr, cr, 0}, {0, 0, 1}};
    double t[3][3];
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) t[i][j] = rx[i][0] * rz[0][j] + rx[i][1] * rz[1][j] + rx[i][2] * rz[2][j];
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) m[i][j] = ry[i][0] * t[0][j] + ry[i][1] * t[1][j] + ry[i][2] * t[2][j];
}

struct BoundsD {
    DVec min, max;
};

BoundsD brush_bounds_d(const LevelBrush& b) {
    std::vector<DVec> hull;
    const double hx = double(b.size.x) * 0.5, hy = double(b.size.y) * 0.5, hz = double(b.size.z) * 0.5;
    if (has_corners(b.kind)) {
        for (int i = 0; i < 8; ++i) {
            if (!level_corner_valid(b.kind, i)) continue;
            const Vec3& o = b.corners[std::size_t(i)];
            hull.push_back(DVec{((i & 1) ? hx : -hx) + double(o.x), ((i & 2) ? hy : -hy) + double(o.y),
                                ((i & 4) ? hz : -hz) + double(o.z)});
        }
    } else {
        double x0 = -hx, x1 = hx, z0 = -hz, z1 = hz;
        if (b.kind == LevelBrushKind::Polygon && !b.points.empty()) {
            x0 = z0 = std::numeric_limits<double>::max();
            x1 = z1 = std::numeric_limits<double>::lowest();
            for (const Vec2& p : b.points) {
                x0 = std::min(x0, double(p.x));
                x1 = std::max(x1, double(p.x));
                z0 = std::min(z0, double(p.y));
                z1 = std::max(z1, double(p.y));
            }
        }
        for (int i = 0; i < 8; ++i) hull.push_back(DVec{(i & 1) ? x1 : x0, (i & 2) ? hy : -hy, (i & 4) ? z1 : z0});
    }
    double m[3][3];
    rotation_matrix(b.rotation, m);
    BoundsD out;
    out.min = DVec{std::numeric_limits<double>::max(), std::numeric_limits<double>::max(),
                   std::numeric_limits<double>::max()};
    out.max = DVec{std::numeric_limits<double>::lowest(), std::numeric_limits<double>::lowest(),
                   std::numeric_limits<double>::lowest()};
    for (DVec p : hull) {
        if (b.flip[0]) p.x = -p.x;
        if (b.flip[1]) p.y = -p.y;
        if (b.flip[2]) p.z = -p.z;
        const double wx = double(b.position.x) + m[0][0] * p.x + m[0][1] * p.y + m[0][2] * p.z;
        const double wy = double(b.position.y) + m[1][0] * p.x + m[1][1] * p.y + m[1][2] * p.z;
        const double wz = double(b.position.z) + m[2][0] * p.x + m[2][1] * p.y + m[2][2] * p.z;
        out.min = DVec{std::min(out.min.x, wx), std::min(out.min.y, wy), std::min(out.min.z, wz)};
        out.max = DVec{std::max(out.max.x, wx), std::max(out.max.y, wy), std::max(out.max.z, wz)};
    }
    return out;
}

std::int32_t clamp_cell(double v) { return std::int32_t(std::clamp(v, -1.0e9, 1.0e9)); }

}  // namespace

Mat4 level_brush_matrix(const LevelBrush& b) {
    const Vec3 s{b.flip[0] ? -1.0f : 1.0f, b.flip[1] ? -1.0f : 1.0f, b.flip[2] ? -1.0f : 1.0f};
    return Mat4::trs(b.position, b.rotation, s);
}

LevelBounds level_brush_bounds(const LevelBrush& b) {
    const BoundsD d = brush_bounds_d(b);
    return LevelBounds{Vec3{float(d.min.x), float(d.min.y), float(d.min.z)},
                       Vec3{float(d.max.x), float(d.max.y), float(d.max.z)}};
}

void level_cell_of(float cellSize, float x, float z, std::int32_t& cx, std::int32_t& cz) {
    const double cs = std::max(double(cellSize), 1.0e-3);
    cx = clamp_cell(std::floor(double(x) / cs));
    cz = clamp_cell(std::floor(double(z) / cs));
}

LevelCellRange level_brush_cell_range(const LevelBrush& b, float cellSize) {
    const BoundsD d = brush_bounds_d(b);
    const double cs = std::max(double(cellSize), 1.0e-3), eps = double(kLevelBoundsEpsilon);
    LevelCellRange r;
    r.empty = false;
    r.x0 = clamp_cell(std::floor((d.min.x + eps) / cs));
    r.z0 = clamp_cell(std::floor((d.min.z + eps) / cs));
    r.x1 = std::max(r.x0, clamp_cell(std::ceil((d.max.x - eps) / cs) - 1.0));
    r.z1 = std::max(r.z0, clamp_cell(std::ceil((d.max.z - eps) / cs) - 1.0));
    return r;
}

namespace {
void merge_range(LevelCellRange& acc, const LevelCellRange& r) {
    if (acc.empty) {
        acc = r;
        return;
    }
    acc.x0 = std::min(acc.x0, r.x0);
    acc.z0 = std::min(acc.z0, r.z0);
    acc.x1 = std::max(acc.x1, r.x1);
    acc.z1 = std::max(acc.z1, r.z1);
}
}  // namespace

LevelCellRange level_cell_range(const LevelDoc& doc) {
    LevelCellRange acc;
    for (const LevelBrush& b : doc.brushes) merge_range(acc, level_brush_cell_range(b, doc.cellSize));
    return acc;
}

// ------------------------------------------------------------------------------------------------------ polygons ----
namespace {

using I64 = std::int64_t;
struct IPt {
    I64 x = 0, z = 0;
};

IPt to_units(Vec2 p) { return IPt{I64(std::llround(double(p.x) * 10000.0)), I64(std::llround(double(p.y) * 10000.0))}; }

// The cross product of (b - a) and (c - a): at most 8e18 for points within +-100000 m (in 0.1 mm units), inside an int64.
I64 orient(IPt a, IPt b, IPt c) { return (b.x - a.x) * (c.z - a.z) - (b.z - a.z) * (c.x - a.x); }
int sign_of(I64 v) { return v > 0 ? 1 : (v < 0 ? -1 : 0); }
bool on_segment(IPt a, IPt b, IPt p) {  // p is collinear with a-b: is it between them
    return std::min(a.x, b.x) <= p.x && p.x <= std::max(a.x, b.x) && std::min(a.z, b.z) <= p.z &&
           p.z <= std::max(a.z, b.z);
}
bool segments_touch(IPt a, IPt b, IPt c, IPt d) {
    const int o1 = sign_of(orient(a, b, c)), o2 = sign_of(orient(a, b, d));
    const int o3 = sign_of(orient(c, d, a)), o4 = sign_of(orient(c, d, b));
    if (o1 != o2 && o3 != o4) return true;
    if (o1 == 0 && on_segment(a, b, c)) return true;
    if (o2 == 0 && on_segment(a, b, d)) return true;
    if (o3 == 0 && on_segment(c, d, a)) return true;
    if (o4 == 0 && on_segment(c, d, b)) return true;
    return false;
}

bool points_in_range(std::span<const Vec2> pts) {
    for (const Vec2& p : pts)
        if (!in_range(p.x, -kLevelMaxPosition, kLevelMaxPosition) ||
            !in_range(p.y, -kLevelMaxPosition, kLevelMaxPosition))
            return false;
    return true;
}

}  // namespace

double level_polygon_area(std::span<const Vec2> points) {
    if (points.size() < 3 || !points_in_range(points)) return 0.0;
    double twice = 0.0;  // in units^2 (0.1 mm squared): each term is exact in an int64, the sum is only additions
    for (std::size_t i = 0; i < points.size(); ++i) {
        const IPt a = to_units(points[i]), b = to_units(points[(i + 1) % points.size()]);
        twice += double(a.x * b.z - b.x * a.z);
    }
    return -twice * 0.5 / 1.0e8;
}

std::optional<LevelPolygonProblem> level_polygon_check(std::span<const Vec2> points) {
    const std::size_t n = points.size();
    if (n < std::size_t(kLevelMinPolygonPoints) || n > std::size_t(kLevelMaxPolygonPoints))
        return LevelPolygonProblem{0,
                                   std::format("a polygon has {} points, it needs {} to {}", n, kLevelMinPolygonPoints,
                                               kLevelMaxPolygonPoints),
                                   "List the corners of the outline once each, in order: [[x, z], ...]."};
    if (!points_in_range(points))
        return LevelPolygonProblem{0, std::format("a point of the polygon is outside +-{} metres", kLevelMaxPosition),
                                   "Give the points in metres from the brush's position."};
    std::vector<IPt> p(n);
    for (std::size_t i = 0; i < n; ++i) p[i] = to_units(points[i]);
    for (std::size_t i = 0; i < n; ++i) {
        const IPt a = p[i], b = p[(i + 1) % n];
        const I64 dx = b.x - a.x, dz = b.z - a.z;
        if (dx * dx + dz * dz < 100)  // shorter than 1 mm
            return LevelPolygonProblem{i,
                                       std::format("the edge from point {} to point {} is shorter than 1 mm (the "
                                                   "points are the same)",
                                                   i, (i + 1) % n),
                                       "Remove the repeated point: each corner of the outline is listed once."};
    }
    for (std::size_t i = 0; i < n; ++i) {
        for (std::size_t j = i + 1; j < n; ++j) {
            const bool adjacent = j == i + 1 || (i == 0 && j == n - 1);
            const IPt a = p[i], b = p[(i + 1) % n], c = p[j], d = p[(j + 1) % n];
            if (adjacent) {
                // they share a corner: only an edge that folds back over its neighbour is wrong
                const std::size_t first = (j == i + 1) ? i : j;  // the edge that comes first around the outline
                const IPt s0 = p[first], s1 = p[(first + 1) % n], s2 = p[(first + 2) % n];
                const I64 cross = orient(s0, s1, s2);
                const I64 dot = (s1.x - s0.x) * (s2.x - s1.x) + (s1.z - s0.z) * (s2.z - s1.z);
                if (cross == 0 && dot < 0)
                    return LevelPolygonProblem{
                        (first + 1) % n, std::format("the outline folds back on itself at point {}", (first + 1) % n),
                        "Two neighbouring edges must not run over each other: remove the point "
                        "or move it."};
                continue;
            }
            if (segments_touch(a, b, c, d))
                return LevelPolygonProblem{
                    i,
                    std::format("the edge from point {} to point {} crosses or touches the edge from point {} to "
                                "point {}",
                                i, (i + 1) % n, j, (j + 1) % n),
                    "The outline of a polygon must not cross itself: reorder the points around the shape (a "
                    "bow tie is two shapes)."};
        }
    }
    const double area = level_polygon_area(points);
    if (std::fabs(area) < 1.0e-4)
        return LevelPolygonProblem{0, std::format("the polygon has no area ({} m2): its points lie on a line", area),
                                   "Move the points apart so they enclose a surface."};
    if (area < 0.0)
        return LevelPolygonProblem{
            0, "the points run clockwise seen from above; they must run counter-clockwise",
            "Reverse the order of `points`: seen from above (+X to the right, +Z towards the bottom of the "
            "picture) they must go counter-clockwise, like [0, 0], [0, 3], [4, 3], [4, 0]."};
    return std::nullopt;
}

// ---------------------------------------------------------------------------------------------------- the issues ----
namespace {

struct Collector {
    std::vector<LevelIssue>& out;
    std::size_t max;
    bool full() const { return out.size() >= max; }
    void add(std::string pointer, std::string message, std::string hint) {
        if (!full()) out.push_back(LevelIssue{std::move(pointer), std::move(message), std::move(hint)});
    }
    void range(const std::string& pointer, const char* what, double v, double lo, double hi, const char* hint) {
        if (!in_range(v, lo, hi)) add(pointer, std::format("{} is {}, outside {} to {}", what, v, lo, hi), hint);
    }
};

void check_material(Collector& c, const LevelMaterial& m, const std::string& ptr, const std::string& name) {
    if (!valid_name(name))
        c.add(ptr, std::format("'{}' is not a valid slot name", name),
              std::format("Use 1 to {} characters of A-Z a-z 0-9 _ - . (no spaces, no slash).", kLevelMaxIdLength));
    if (!m.material.empty() && !(m.material.size() > 14 && m.material.ends_with(".material.json")))
        c.add(ptr + "/material", std::format("'{}' is not a *.material.json file", m.material),
              "Name a material document (assets/materials/brick.material.json) or leave `material` empty and use "
              "`texture` and `color`.");
    if (m.material.size() > 260 || m.texture.size() > 260)
        c.add(ptr + (m.material.size() > 260 ? "/material" : "/texture"), "a path is longer than 260 characters",
              "Use a project-relative path.");
    c.range(ptr + "/roughness", "\"roughness\"", m.roughness, 0, 1, "Use a number from 0 (a mirror) to 1.");
    c.range(ptr + "/metalness", "\"metalness\"", m.metalness, 0, 1, "Use a number from 0 to 1.");
    c.range(ptr + "/metresPerTile", "\"metresPerTile\"", m.metresPerTile, 0.01, 1000,
            "It is the metres of surface one repeat of the texture covers: 2 shows the picture once per 2 metres.");
    c.range(ptr + "/offset/0", "the offset", m.offset.x, -kLevelMaxPosition, kLevelMaxPosition, "Use metres.");
    c.range(ptr + "/offset/1", "the offset", m.offset.y, -kLevelMaxPosition, kLevelMaxPosition, "Use metres.");
    c.range(ptr + "/rotation", "\"rotation\"", m.rotation, -360, 360, "Use degrees from -360 to 360.");
    for (int i = 0; i < 2; ++i) {
        const float s = i == 0 ? m.scale.x : m.scale.y;
        if (!(std::fabs(s) >= 0.01f && std::fabs(s) <= 100.0f))
            c.add(ptr + "/scale/" + std::to_string(i),
                  std::format("the scale is {}, it must be 0.01 to 100 (or negative to mirror)", s),
                  "Scale multiplies metresPerTile: 2 makes the texture twice as large on the surface.");
    }
}

void check_brush(Collector& c, const LevelDoc& doc, std::size_t index, const std::vector<std::string>& slotNames,
                 const std::vector<std::string>& groupIds,
                 const std::unordered_map<std::string_view, std::size_t>& firstOfId) {
    const LevelBrush& b = doc.brushes[index];
    const std::string ptr = "/brushes/" + std::to_string(index);
    if (!valid_name(b.id))
        c.add(ptr + "/id", std::format("'{}' is not a valid brush id", b.id),
              std::format("Use 1 to {} characters of A-Z a-z 0-9 _ - . (no spaces, no slash), like \"b12\".",
                          kLevelMaxIdLength));
    else if (auto first = firstOfId.find(b.id); first != firstOfId.end() && first->second < index)
        c.add(ptr + "/id", std::format("two brushes have the id '{}' (the first is /brushes/{})", b.id, first->second),
              "Give every brush its own id: commands and errors name a brush by it. level_new_brush_id makes "
              "one.");
    if (b.name.size() > std::size_t(kLevelMaxNameLength))
        c.add(ptr + "/name", std::format("the name has {} characters, at most {}", b.name.size(), kLevelMaxNameLength),
              "Shorten the label.");
    for (int i = 0; i < 3; ++i) {
        const float v = i == 0 ? b.position.x : (i == 1 ? b.position.y : b.position.z);
        c.range(ptr + "/position/" + std::to_string(i), "the position", v, -kLevelMaxPosition, kLevelMaxPosition,
                "Positions are metres from the level's origin.");
        const float r = i == 0 ? b.rotation.x : (i == 1 ? b.rotation.y : b.rotation.z);
        c.range(ptr + "/rotation/" + std::to_string(i), "the rotation", r, -3600, 3600,
                "Rotation is [pitch, yaw, roll] in degrees.");
    }
    // size
    if (b.kind == LevelBrushKind::Polygon) {
        if (b.size.x != 0.0f || b.size.z != 0.0f)
            c.add(ptr + (b.size.x != 0.0f ? "/size/0" : "/size/2"),
                  std::format("a polygon's size is [0, height, 0], not [{}, {}, {}]", b.size.x, b.size.y, b.size.z),
                  "The outline comes from params.points; size[1] is how tall the extrusion is.");
        c.range(ptr + "/size/1", "the height", b.size.y, kLevelMinSize, kLevelMaxSize,
                "The height is metres, at least 0.01.");
    } else {
        for (int i = 0; i < 3; ++i) {
            const float v = i == 0 ? b.size.x : (i == 1 ? b.size.y : b.size.z);
            c.range(ptr + "/size/" + std::to_string(i), "the size", v, kLevelMinSize, kLevelMaxSize,
                    "A side of a brush is 0.01 to 10000 metres (a thinner brush gives a mesh that cannot be cut).");
        }
    }
    // the kinds' parameters
    switch (b.kind) {
        case LevelBrushKind::Cylinder:
            if (b.sides < kLevelMinSides || b.sides > kLevelMaxSides)
                c.add(ptr + "/params/sides",
                      std::format("sides is {}, outside {} to {}", b.sides, kLevelMinSides, kLevelMaxSides),
                      "A cylinder is a prism with that many sides; 16 looks round, 6 makes a hexagon.");
            break;
        case LevelBrushKind::Stairs:
            if (b.steps < 1 || b.steps > kLevelMaxSteps)
                c.add(ptr + "/params/steps", std::format("steps is {}, outside 1 to {}", b.steps, kLevelMaxSteps),
                      "Each step is size.y / steps high and size.z / steps deep.");
            break;
        case LevelBrushKind::Arch:
            if (b.segments < kLevelMinArchSegments || b.segments > kLevelMaxArchSegments)
                c.add(ptr + "/params/segments",
                      std::format("segments is {}, outside {} to {}", b.segments, kLevelMinArchSegments,
                                  kLevelMaxArchSegments),
                      "The half circle at the top of the doorway is made of that many straight pieces.");
            c.range(ptr + "/params/openingWidth", "openingWidth", b.openingWidth, 0.01,
                    std::max(0.01, double(b.size.x) - 0.02),
                    "The doorway must be narrower than the wall (size[0]) by at least 2 cm.");
            c.range(ptr + "/params/openingHeight", "openingHeight", b.openingHeight,
                    std::max(0.01, double(b.openingWidth) * 0.5), std::max(0.01, double(b.size.y) - 0.01),
                    "The doorway's height is measured from the bottom: at least half its width (the half circle at the "
                    "top) and less than the wall's height (size[1]).");
            break;
        case LevelBrushKind::Polygon: {
            if (b.points.size() < std::size_t(kLevelMinPolygonPoints) ||
                b.points.size() > std::size_t(kLevelMaxPolygonPoints)) {
                c.add(ptr + "/params/points",
                      std::format("a polygon has {} points, it needs {} to {}", b.points.size(), kLevelMinPolygonPoints,
                                  kLevelMaxPolygonPoints),
                      "List the corners of the outline once each, in order: [[x, z], ...].");
                break;
            }
            if (auto p = level_polygon_check(b.points))
                c.add(ptr + "/params/points/" + std::to_string(p->index), p->message, p->hint);
            break;
        }
        default: break;
    }
    // corners and clips
    for (int i = 0; i < 8; ++i) {
        const Vec3& o = b.corners[std::size_t(i)];
        if (o == Vec3{}) continue;
        const std::string cp = ptr + "/corners/" + level_corner_key(i);
        if (!has_corners(b.kind) || !level_corner_valid(b.kind, i))
            c.add(cp, std::format("a {} has no corner {}", level_kind_name(b.kind), level_corner_key(i)),
                  "Only a box (8 corners) and a wedge (6: the ones under the slope and the high edge) have corners.");
        for (int a = 0; a < 3; ++a)
            c.range(cp + "/" + std::to_string(a), "a corner offset", o[a], -10000, 10000, "Offsets are metres.");
    }
    if (b.clips.size() > std::size_t(kLevelMaxClips))
        c.add(ptr + "/clips", std::format("{} clips, at most {}", b.clips.size(), kLevelMaxClips),
              "Cut the brush into several brushes or use fewer planes.");
    for (std::size_t i = 0; i < b.clips.size() && i < std::size_t(kLevelMaxClips); ++i) {
        const std::string cp = ptr + "/clips/" + std::to_string(i);
        const LevelClip& cl = b.clips[i];
        const double len = std::sqrt(double(cl.normal.x) * cl.normal.x + double(cl.normal.y) * cl.normal.y +
                                     double(cl.normal.z) * cl.normal.z);
        if (!in_range(len, 0.999, 1.001))
            c.add(cp + "/normal", std::format("the plane's normal has length {}, it must be 1", len),
                  "Divide the normal by its length, e.g. [0, 0.7071, 0.7071] for a 45 degree plane.");
        c.range(cp + "/offset", "the plane's offset", cl.offset, -kLevelMaxPosition, kLevelMaxPosition,
                "The distance of the plane from the brush's centre, metres, along the normal.");
    }
    // materials, faces, group, tags
    auto slot_exists = [&](const std::string& name) {
        return std::find(slotNames.begin(), slotNames.end(), name) != slotNames.end();
    };
    if (!slot_exists(b.material))
        c.add(ptr + "/material",
              std::format("the brush uses the material slot '{}', which is not in \"materials\"", b.material),
              did_you_mean(b.material, slotNames) + " Add the slot to \"materials\" or use one of these.");
    std::vector<std::string> faces = level_face_keys(b);
    for (const std::string& w : level_face_wildcards(b)) faces.push_back(w);
    for (std::size_t i = 0; i < b.faceMaterials.size(); ++i) {
        const auto& [key, slot] = b.faceMaterials[i];
        const std::string fp = ptr + "/faceMaterials/" + seg(key);
        if (std::find(faces.begin(), faces.end(), key) == faces.end())
            c.add(fp, std::format("a {} has no face '{}'", level_kind_name(b.kind), key),
                  did_you_mean(key, faces) + " (docs/modeling/MODELING_LEVELS.md lists the faces of each kind.)");
        for (std::size_t j = 0; j < i; ++j)
            if (b.faceMaterials[j].first == key) {
                c.add(fp, std::format("the face '{}' is listed twice", key), "Keep one entry per face.");
                break;
            }
        if (!slot_exists(slot))
            c.add(fp,
                  std::format("the face '{}' uses the material slot '{}', which is not in \"materials\"", key, slot),
                  did_you_mean(slot, slotNames) + " Add the slot to \"materials\" or use one of these.");
    }
    if (!b.group.empty() && std::find(groupIds.begin(), groupIds.end(), b.group) == groupIds.end())
        c.add(ptr + "/group", std::format("the brush is in the group '{}', which is not in \"groups\"", b.group),
              (groupIds.empty()
                   ? std::string("The level has no groups: add {\"id\": \"") + b.group + "\"} to \"groups\"."
                   : did_you_mean(b.group, groupIds)));
    if (b.tags.size() > std::size_t(kLevelMaxTags))
        c.add(ptr + "/tags", std::format("{} tags, at most {}", b.tags.size(), kLevelMaxTags),
              "Keep the few labels tools read.");
    for (std::size_t i = 0; i < b.tags.size() && i < std::size_t(kLevelMaxTags); ++i)
        if (b.tags[i].empty() || b.tags[i].size() > std::size_t(kLevelMaxIdLength))
            c.add(ptr + "/tags/" + std::to_string(i), "a tag is 1 to 48 characters",
                  "Write a short word like \"room\".");
}

}  // namespace

std::vector<LevelIssue> level_doc_issues(const LevelDoc& doc, std::size_t maxIssues) {
    std::vector<LevelIssue> out;
    Collector c{out, maxIssues};
    c.range("/cellSize", "\"cellSize\"", doc.cellSize, 1, 1024,
            "The level is built in columns of this many metres; 16 is a good default.");
    c.range("/gridSize", "\"gridSize\"", doc.gridSize, 0.001, 100, "The editor snaps to this many metres.");
    c.range("/texelsPerMetre", "\"texelsPerMetre\"", doc.texelsPerMetre, 1, 8192,
            "Texels per metre of generated textures; 128 is a good default.");
    // materials
    if (doc.materials.empty() || doc.materials.size() > std::size_t(kLevelMaxMaterials))
        c.add("/materials",
              std::format("{} material slots, it needs 1 to {}", doc.materials.size(), kLevelMaxMaterials),
              "Keep one slot per look: faces choose a slot by name.");
    std::vector<std::string> slotNames;
    for (std::size_t i = 0; i < doc.materials.size() && i < std::size_t(kLevelMaxMaterials) + 1; ++i) {
        const std::string& name = doc.materials[i].name;
        if (std::find(slotNames.begin(), slotNames.end(), name) != slotNames.end())
            c.add("/materials/" + seg(name), std::format("two material slots are named '{}'", name),
                  "Give every slot its own name.");
        slotNames.push_back(name);
        check_material(c, doc.materials[i], "/materials/" + seg(name), name);
    }
    if (level_material_index(doc, "default") < 0)
        c.add("/materials", "the slot \"default\" is missing",
              "Add \"default\": {} to \"materials\": brushes use it unless they name another slot.");
    // groups
    if (doc.groups.size() > std::size_t(kLevelMaxGroups))
        c.add("/groups", std::format("{} groups, at most {}", doc.groups.size(), kLevelMaxGroups),
              "Merge groups: they are folders for the editor.");
    std::vector<std::string> groupIds;
    for (std::size_t i = 0; i < doc.groups.size() && i < std::size_t(kLevelMaxGroups); ++i) {
        const LevelGroup& g = doc.groups[i];
        const std::string gp = "/groups/" + std::to_string(i);
        if (!valid_name(g.id))
            c.add(gp + "/id", std::format("'{}' is not a valid group id", g.id),
                  std::format("Use 1 to {} characters of A-Z a-z 0-9 _ - . (no spaces, no slash).", kLevelMaxIdLength));
        else if (std::find(groupIds.begin(), groupIds.end(), g.id) != groupIds.end())
            c.add(gp + "/id", std::format("two groups have the id '{}'", g.id), "Give every group its own id.");
        if (g.name.size() > std::size_t(kLevelMaxNameLength))
            c.add(gp + "/name",
                  std::format("the name has {} characters, at most {}", g.name.size(), kLevelMaxNameLength),
                  "Shorten the label.");
        if (!g.parent.empty() && std::find(groupIds.begin(), groupIds.end(), g.parent) == groupIds.end())
            c.add(gp + "/parent", std::format("the parent '{}' is not a group listed BEFORE this one", g.parent),
                  groupIds.empty() ? "List the parent group first, or leave `parent` empty."
                                   : did_you_mean(g.parent, groupIds) + " A parent comes earlier in the list.");
        groupIds.push_back(g.id);
    }
    // guides
    if (doc.guides) {
        c.range("/guides/jumpHeight", "\"jumpHeight\"", doc.guides->jumpHeight, 0, 20,
                "Metres the character can jump up.");
        c.range("/guides/reach", "\"reach\"", doc.guides->reach, 0, 100, "Metres the character can jump across.");
        if (doc.guides->height)
            c.range("/guides/height", "\"height\"", *doc.guides->height, 0.01, 100,
                    "Metres the character is tall (1.8).");
        if (doc.guides->radius)
            c.range("/guides/radius", "\"radius\"", *doc.guides->radius, 0.01, 50,
                    "Metres of the capsule's radius (0.4).");
        if (doc.guides->stepHeight)
            c.range("/guides/stepHeight", "\"stepHeight\"", *doc.guides->stepHeight, 0.01, 50,
                    "Metres of the highest step the character walks up (0.3).");
        if (doc.guides->slopeLimit)
            c.range("/guides/slopeLimit", "\"slopeLimit\"", *doc.guides->slopeLimit, 0.1, 89,
                    "Degrees of the steepest slope the character walks up (45).");
    }
    if (!doc.texturing.is_null() && !doc.texturing.is_object())
        c.add("/texturing", "\"texturing\" must be an object",
              "It holds the recipe of level.texture; leave it out when unused.");
    if (!doc.kit.is_null() && !doc.kit.is_object())
        c.add("/kit", "\"kit\" must be an object",
              "It holds the kit pieces of level.kit_fit; leave it out when unused.");
    // brushes
    if (doc.brushes.size() > std::size_t(kLevelMaxBrushes)) {
        c.add("/brushes", std::format("{} brushes, at most {}", doc.brushes.size(), kLevelMaxBrushes),
              "Split the level into several documents, each on its own LevelGeometry entity.");
        return out;
    }
    // The first brush of each id, so the duplicate check is linear (8192 brushes are checked on every save and drag).
    std::unordered_map<std::string_view, std::size_t> firstOfId;
    firstOfId.reserve(doc.brushes.size());
    for (std::size_t i = 0; i < doc.brushes.size(); ++i) firstOfId.emplace(doc.brushes[i].id, i);
    for (std::size_t i = 0; i < doc.brushes.size() && !c.full(); ++i)
        check_brush(c, doc, i, slotNames, groupIds, firstOfId);
    // the columns of the level
    if (out.empty()) {
        LevelCellRange acc;
        for (std::size_t i = 0; i < doc.brushes.size(); ++i) {
            merge_range(acc, level_brush_cell_range(doc.brushes[i], doc.cellSize));
            if (acc.count() > kLevelMaxCells) {
                c.add("/brushes/" + std::to_string(i),
                      std::format(
                          "with this brush the level covers {} x {} columns of {} m, more than the {} a level may have",
                          acc.x1 - acc.x0 + 1, acc.z1 - acc.z0 + 1, doc.cellSize, kLevelMaxCells),
                      "Make \"cellSize\" larger, bring the brush closer to the others, or split the level into several "
                      "documents, each on its own LevelGeometry entity.");
                break;
            }
        }
    }
    return out;
}

Error level_issue_error(const LevelIssue& issue, std::string_view file) {
    return doc_error(file, issue.pointer, issue.message, issue.hint);
}

// ------------------------------------------------------------------------------------------------------- parsing ----
namespace {

Result<void> parse_material(const Json& j, const std::string& ptr, std::string_view file, LevelMaterial& m) {
    if (!j.is_object())
        return doc_error(file, ptr, "a material slot is an object {\"color\": \"#b0b0b0\", \"metresPerTile\": 2}",
                         "Write {} for a slot with the defaults.");
    static const std::vector<std::string> keys = {"material",      "texture", "color",    "roughness", "metalness",
                                                  "metresPerTile", "offset",  "rotation", "scale"};
    if (auto r = check_keys(j, ptr, keys, file, "a material slot"); !r) return r.error();
    if (j.contains("material"))
        if (auto r = read_string(j["material"], ptr + "/material", file, "\"material\"", m.material); !r)
            return r.error();
    if (j.contains("texture"))
        if (auto r = read_string(j["texture"], ptr + "/texture", file, "\"texture\"", m.texture); !r) return r.error();
    if (j.contains("color")) {
        if (!j["color"].is_string() || !parse_color(j["color"].get<std::string>(), m.color))
            return doc_error(file, ptr + "/color", "\"color\" must be \"#rrggbb\" or \"#rrggbbaa\"",
                             "Write the colour in hexadecimal, for example \"#b0b0b0\" (grey).");
    }
    if (j.contains("roughness"))
        if (auto r = read_num(j["roughness"], ptr + "/roughness", file, "\"roughness\"", m.roughness); !r)
            return r.error();
    if (j.contains("metalness"))
        if (auto r = read_num(j["metalness"], ptr + "/metalness", file, "\"metalness\"", m.metalness); !r)
            return r.error();
    if (j.contains("metresPerTile"))
        if (auto r = read_num(j["metresPerTile"], ptr + "/metresPerTile", file, "\"metresPerTile\"", m.metresPerTile);
            !r)
            return r.error();
    float v2[2] = {};
    if (j.contains("offset")) {
        if (auto r = read_vec(j["offset"], ptr + "/offset", file, "\"offset\"", 2, v2); !r) return r.error();
        m.offset = Vec2{v2[0], v2[1]};
    }
    if (j.contains("rotation"))
        if (auto r = read_num(j["rotation"], ptr + "/rotation", file, "\"rotation\"", m.rotation); !r) return r.error();
    if (j.contains("scale")) {
        if (auto r = read_vec(j["scale"], ptr + "/scale", file, "\"scale\"", 2, v2); !r) return r.error();
        m.scale = Vec2{v2[0], v2[1]};
    }
    return {};
}

Result<void> parse_group(const Json& j, const std::string& ptr, std::string_view file, LevelGroup& g) {
    if (!j.is_object())
        return doc_error(file, ptr, "a group is an object {\"id\": \"g1\", \"name\": \"Hall\"}", kLevelForm);
    static const std::vector<std::string> keys = {"id", "name", "parent", "visible", "locked"};
    if (auto r = check_keys(j, ptr, keys, file, "a group"); !r) return r.error();
    if (!j.contains("id"))
        return doc_error(file, ptr + "/id", "every group needs an \"id\"",
                         "Write \"id\": \"g1\"; brushes name the group by it.");
    if (auto r = read_string(j["id"], ptr + "/id", file, "\"id\"", g.id); !r) return r.error();
    if (j.contains("name"))
        if (auto r = read_string(j["name"], ptr + "/name", file, "\"name\"", g.name); !r) return r.error();
    if (j.contains("parent"))
        if (auto r = read_string(j["parent"], ptr + "/parent", file, "\"parent\"", g.parent); !r) return r.error();
    if (j.contains("visible"))
        if (auto r = read_bool(j["visible"], ptr + "/visible", file, "\"visible\"", g.visible); !r) return r.error();
    if (j.contains("locked"))
        if (auto r = read_bool(j["locked"], ptr + "/locked", file, "\"locked\"", g.locked); !r) return r.error();
    return {};
}

Result<void> parse_brush(const Json& j, const std::string& ptr, std::string_view file, LevelBrush& b) {
    if (!j.is_object())
        return doc_error(file, ptr, "a brush is an object {\"id\": \"b1\", \"kind\": \"box\", \"size\": [4, 3, 4]}",
                         kLevelForm);
    static const std::vector<std::string> keys = {
        "id",     "name",    "kind",  "mode",     "position",      "rotation", "size",   "flip",
        "params", "corners", "clips", "material", "faceMaterials", "group",    "locked", "tags"};
    if (auto r = check_keys(j, ptr, keys, file, "a brush"); !r) return r.error();
    if (!j.contains("id"))
        return doc_error(
            file, ptr + "/id", "every brush needs an \"id\"",
            "Write \"id\": \"b1\": it names the brush in commands and errors and stays when the brush moves.");
    if (auto r = read_string(j["id"], ptr + "/id", file, "\"id\"", b.id); !r) return r.error();
    if (j.contains("name"))
        if (auto r = read_string(j["name"], ptr + "/name", file, "\"name\"", b.name); !r) return r.error();
    // kind and mode
    {
        const std::vector<std::string> kinds = level_kind_names();
        if (!j.contains("kind"))
            return doc_error(file, ptr + "/kind", "every brush needs a \"kind\"",
                             "Write one of: " + did_you_mean("", kinds));
        std::string name;
        if (auto r = read_string(j["kind"], ptr + "/kind", file, "\"kind\"", name); !r) return r.error();
        const auto it = std::find(kinds.begin(), kinds.end(), name);
        if (it == kinds.end())
            return doc_error(file, ptr + "/kind", std::format("'{}' is not a brush kind", name),
                             did_you_mean(name, kinds));
        b.kind = LevelBrushKind(it - kinds.begin());
        if (j.contains("mode")) {
            const std::vector<std::string> modes = level_mode_names();
            if (auto r = read_string(j["mode"], ptr + "/mode", file, "\"mode\"", name); !r) return r.error();
            const auto mi = std::find(modes.begin(), modes.end(), name);
            if (mi == modes.end())
                return doc_error(file, ptr + "/mode", std::format("'{}' is not a brush mode", name),
                                 did_you_mean(name, modes));
            b.mode = LevelBrushMode(mi - modes.begin());
        }
    }
    float v3[3] = {};
    if (j.contains("position")) {
        if (auto r = read_vec(j["position"], ptr + "/position", file, "\"position\"", 3, v3); !r) return r.error();
        b.position = Vec3{v3[0], v3[1], v3[2]};
    }
    if (j.contains("rotation")) {
        if (auto r = read_vec(j["rotation"], ptr + "/rotation", file, "\"rotation\"", 3, v3); !r) return r.error();
        b.rotation = Vec3{v3[0], v3[1], v3[2]};
    }
    if (!j.contains("size"))
        return doc_error(file, ptr + "/size", "\"size\" is missing",
                         b.kind == LevelBrushKind::Polygon
                             ? "Write \"size\": [0, 3, 0]: a polygon's size is [0, height, 0]."
                             : "Write \"size\": [x, y, z], the metres along each axis, like [8, 3, 6].");
    if (auto r = read_vec(j["size"], ptr + "/size", file, "\"size\"", 3, v3); !r) return r.error();
    b.size = Vec3{v3[0], v3[1], v3[2]};
    if (j.contains("flip")) {
        const Json& f = j["flip"];
        if (!f.is_array() || f.size() > 3)
            return doc_error(file, ptr + "/flip", "\"flip\" must be a list of axis names",
                             "Write \"flip\": [\"x\"] to mirror along x.");
        for (std::size_t i = 0; i < f.size(); ++i) {
            const std::string fp = ptr + "/flip/" + std::to_string(i);
            const std::vector<std::string> axes = {"x", "y", "z"};
            std::string axis;
            if (auto r = read_string(f[i], fp, file, "an axis", axis); !r) return r.error();
            const auto it = std::find(axes.begin(), axes.end(), axis);
            if (it == axes.end())
                return doc_error(file, fp, std::format("'{}' is not an axis", axis), did_you_mean(axis, axes));
            if (b.flip[std::size_t(it - axes.begin())])
                return doc_error(file, fp, std::format("the axis '{}' is listed twice", axis), "List each axis once.");
            b.flip[std::size_t(it - axes.begin())] = true;
        }
    }
    // params
    if (j.contains("params") || b.kind == LevelBrushKind::Polygon) {
        const std::vector<std::string> allowed = param_keys(b.kind);
        const std::string pp = ptr + "/params";
        if (!j.contains("params"))
            return doc_error(file, pp, "a polygon needs \"params\": {\"points\": [[x, z], ...]}",
                             "List the corners of the outline in metres from the brush's position, counter-clockwise "
                             "seen from above.");
        const Json& p = j["params"];
        if (!p.is_object())
            return doc_error(file, pp, "\"params\" must be an object",
                             has_params(b.kind) ? "Write it like {\"sides\": 8}." : "Leave it out.");
        for (auto it = p.begin(); it != p.end(); ++it)
            if (std::find(allowed.begin(), allowed.end(), it.key()) == allowed.end())
                return doc_error(file, pp + "/" + seg(it.key()),
                                 std::format("a {} has no parameter '{}'", level_kind_name(b.kind), it.key()),
                                 allowed.empty() ? std::string("A ") + level_kind_name(b.kind) +
                                                       " has no parameters: leave \"params\" out."
                                                 : did_you_mean(it.key(), allowed));
        if (p.contains("sides"))
            if (auto r = read_int(p["sides"], pp + "/sides", file, "sides", b.sides); !r) return r.error();
        if (p.contains("steps"))
            if (auto r = read_int(p["steps"], pp + "/steps", file, "steps", b.steps); !r) return r.error();
        if (p.contains("segments"))
            if (auto r = read_int(p["segments"], pp + "/segments", file, "segments", b.segments); !r) return r.error();
        if (p.contains("openingWidth"))
            if (auto r = read_num(p["openingWidth"], pp + "/openingWidth", file, "openingWidth", b.openingWidth); !r)
                return r.error();
        if (p.contains("openingHeight"))
            if (auto r = read_num(p["openingHeight"], pp + "/openingHeight", file, "openingHeight", b.openingHeight);
                !r)
                return r.error();
        if (b.kind == LevelBrushKind::Polygon) {
            if (!p.contains("points") || !p["points"].is_array())
                return doc_error(file, pp + "/points", "a polygon needs \"points\": [[x, z], ...]",
                                 "List the corners of the outline once each, in metres from the brush's position.");
            const Json& pts = p["points"];
            if (pts.size() > std::size_t(kLevelMaxPolygonPoints))
                return doc_error(file, pp + "/points",
                                 std::format("{} points, at most {}", pts.size(), kLevelMaxPolygonPoints),
                                 "Use fewer corners, or build the shape from several polygons.");
            for (std::size_t i = 0; i < pts.size(); ++i) {
                float xz[2] = {};
                if (auto r = read_vec(pts[i], pp + "/points/" + std::to_string(i), file, "a point", 2, xz); !r)
                    return r.error();
                b.points.push_back(Vec2{xz[0], xz[1]});
            }
        }
    }
    // corners
    if (j.contains("corners")) {
        const Json& cs = j["corners"];
        const std::string cp = ptr + "/corners";
        if (!has_corners(b.kind))
            return doc_error(
                file, cp, std::format("a {} has no corners to move", level_kind_name(b.kind)),
                "Only a box and a wedge take \"corners\"; change `size`, or use a polygon for a free outline.");
        if (!cs.is_object())
            return doc_error(file, cp, "\"corners\" must be an object {\"+x+y+z\": [dx, dy, dz]}",
                             "The offset moves the corner.");
        std::vector<std::string> valid;
        for (int i = 0; i < 8; ++i)
            if (level_corner_valid(b.kind, i)) valid.push_back(level_corner_key(i));
        for (auto it = cs.begin(); it != cs.end(); ++it) {
            const int idx = level_corner_index(it.key());
            if (idx < 0 || !level_corner_valid(b.kind, idx))
                return doc_error(file, cp + "/" + seg(it.key()),
                                 std::format("a {} has no corner '{}'", level_kind_name(b.kind), it.key()),
                                 did_you_mean(it.key(), valid));
            if (auto r = read_vec(it.value(), cp + "/" + seg(it.key()), file, "a corner offset", 3, v3); !r)
                return r.error();
            b.corners[std::size_t(idx)] = Vec3{v3[0], v3[1], v3[2]};
        }
    }
    // clips
    if (j.contains("clips")) {
        const Json& cl = j["clips"];
        if (!cl.is_array() || cl.size() > std::size_t(kLevelMaxClips))
            return doc_error(file, ptr + "/clips",
                             std::format("\"clips\" must be a list of at most {} planes", kLevelMaxClips),
                             "Each plane is {\"normal\": [0, 1, 0], \"offset\": 0.5}.");
        for (std::size_t i = 0; i < cl.size(); ++i) {
            const std::string cp = ptr + "/clips/" + std::to_string(i);
            if (!cl[i].is_object() || !cl[i].contains("normal") || !cl[i].contains("offset"))
                return doc_error(file, cp, "a clip is {\"normal\": [x, y, z], \"offset\": metres}",
                                 "The part of the brush with dot(normal, p) <= offset stays.");
            static const std::vector<std::string> clipKeys = {"normal", "offset"};
            if (auto r = check_keys(cl[i], cp, clipKeys, file, "a clip"); !r) return r.error();
            LevelClip clip;
            if (auto r = read_vec(cl[i]["normal"], cp + "/normal", file, "\"normal\"", 3, v3); !r) return r.error();
            clip.normal = Vec3{v3[0], v3[1], v3[2]};
            if (auto r = read_num(cl[i]["offset"], cp + "/offset", file, "\"offset\"", clip.offset); !r)
                return r.error();
            b.clips.push_back(clip);
        }
    }
    if (j.contains("material"))
        if (auto r = read_string(j["material"], ptr + "/material", file, "\"material\"", b.material); !r)
            return r.error();
    if (j.contains("faceMaterials")) {
        const Json& fm = j["faceMaterials"];
        if (!fm.is_object())
            return doc_error(file, ptr + "/faceMaterials",
                             "\"faceMaterials\" must be an object {\"<face>\": \"<slot>\"}",
                             "Write {\"+y\": \"floor\"}: the face key, then the material slot.");
        if (fm.size() > 4 * std::size_t(kLevelMaxPolygonPoints) + 64)
            return doc_error(file, ptr + "/faceMaterials",
                             std::format("{} entries, more than any brush has faces", fm.size()),
                             "Use the wildcards (\"side\", \"tread\", \"riser\") instead of one entry per face.");
        for (auto it = fm.begin(); it != fm.end(); ++it) {
            std::string slot;
            if (auto r = read_string(it.value(), ptr + "/faceMaterials/" + seg(it.key()), file, "a material slot name",
                                     slot);
                !r)
                return r.error();
            b.faceMaterials.emplace_back(it.key(), std::move(slot));
        }
    }
    if (j.contains("group"))
        if (auto r = read_string(j["group"], ptr + "/group", file, "\"group\"", b.group); !r) return r.error();
    if (j.contains("locked"))
        if (auto r = read_bool(j["locked"], ptr + "/locked", file, "\"locked\"", b.locked); !r) return r.error();
    if (j.contains("tags")) {
        const Json& t = j["tags"];
        if (!t.is_array() || t.size() > std::size_t(kLevelMaxTags))
            return doc_error(file, ptr + "/tags",
                             std::format("\"tags\" must be a list of at most {} words", kLevelMaxTags),
                             "Write \"tags\": [\"room\"].");
        for (std::size_t i = 0; i < t.size(); ++i) {
            std::string tag;
            if (auto r = read_string(t[i], ptr + "/tags/" + std::to_string(i), file, "a tag", tag); !r)
                return r.error();
            b.tags.push_back(std::move(tag));
        }
    }
    return {};
}

}  // namespace

Result<LevelDoc> parse_level_doc(const Json& json, std::string_view file) {
    if (!json.is_object()) return doc_error(file, "", "a level document is a JSON object", kLevelForm);
    static const std::vector<std::string> topKeys = {"$schema",        "format",    "cellSize", "gridSize",
                                                     "texelsPerMetre", "materials", "groups",   "brushes",
                                                     "guides",         "texturing", "kit"};
    if (auto r = check_keys(json, "", topKeys, file, "a level document"); !r) return r.error();
    if (!json.contains("format") || !json["format"].is_string() || json["format"].get<std::string>() != kLevelFormat)
        return doc_error(file, "/format", std::format("\"format\" must be \"{}\"", kLevelFormat),
                         std::string("Add \"format\": \"") + kLevelFormat + "\". " + kLevelForm);
    LevelDoc doc;
    if (json.contains("$schema")) {
        if (!json["$schema"].is_string())
            return doc_error(file, "/$schema", "\"$schema\" must be a string (a schema URL or path)",
                             "Write \"$schema\": \"https://factoria.dev/schemas/level.schema.json\" or leave it out.");
        doc.schemaRef = json["$schema"].get<std::string>();
    }
    if (json.contains("cellSize"))
        if (auto r = read_num(json["cellSize"], "/cellSize", file, "\"cellSize\"", doc.cellSize); !r) return r.error();
    if (json.contains("gridSize"))
        if (auto r = read_num(json["gridSize"], "/gridSize", file, "\"gridSize\"", doc.gridSize); !r) return r.error();
    if (json.contains("texelsPerMetre"))
        if (auto r =
                read_num(json["texelsPerMetre"], "/texelsPerMetre", file, "\"texelsPerMetre\"", doc.texelsPerMetre);
            !r)
            return r.error();
    if (json.contains("materials")) {
        const Json& ms = json["materials"];
        if (!ms.is_object())
            return doc_error(file, "/materials", "\"materials\" must be an object {\"<slot>\": {...}}",
                             "Write \"materials\": {\"default\": {}, \"brick\": {\"texture\": \"assets/brick.png\"}}.");
        if (ms.size() > std::size_t(kLevelMaxMaterials))
            return doc_error(file, "/materials",
                             std::format("{} material slots, at most {}", ms.size(), kLevelMaxMaterials),
                             "Keep one slot per look: faces choose a slot by name.");
        for (auto it = ms.begin(); it != ms.end(); ++it) {
            LevelMaterial m;
            m.name = it.key();
            if (auto r = parse_material(it.value(), "/materials/" + seg(it.key()), file, m); !r) return r.error();
            doc.materials.push_back(std::move(m));
        }
    }
    if (level_material_index(doc, "default") < 0) {
        LevelMaterial def;
        def.name = "default";
        doc.materials.push_back(std::move(def));
    }
    if (json.contains("groups")) {
        const Json& gs = json["groups"];
        if (!gs.is_array() || gs.size() > std::size_t(kLevelMaxGroups))
            return doc_error(file, "/groups",
                             std::format("\"groups\" must be an array of at most {} groups", kLevelMaxGroups),
                             "Write \"groups\": [{\"id\": \"g1\", \"name\": \"Hall\"}].");
        for (std::size_t i = 0; i < gs.size(); ++i) {
            LevelGroup g;
            if (auto r = parse_group(gs[i], "/groups/" + std::to_string(i), file, g); !r) return r.error();
            doc.groups.push_back(std::move(g));
        }
    }
    if (json.contains("brushes")) {
        const Json& bs = json["brushes"];
        if (!bs.is_array() || bs.size() > std::size_t(kLevelMaxBrushes))
            return doc_error(file, "/brushes",
                             std::format("\"brushes\" must be an array of at most {} brushes", kLevelMaxBrushes),
                             "Split a larger level into several documents, each on its own LevelGeometry entity.");
        doc.brushes.reserve(bs.size());
        for (std::size_t i = 0; i < bs.size(); ++i) {
            LevelBrush b;
            if (auto r = parse_brush(bs[i], "/brushes/" + std::to_string(i), file, b); !r) return r.error();
            doc.brushes.push_back(std::move(b));
        }
    }
    if (json.contains("guides")) {
        const Json& g = json["guides"];
        if (!g.is_object())
            return doc_error(file, "/guides", "\"guides\" must be an object {\"jumpHeight\": 1.2, \"reach\": 4}",
                             "Leave it out for the editor's defaults.");
        static const std::vector<std::string> gk = {"jumpHeight", "reach",      "height",
                                                    "radius",     "stepHeight", "slopeLimit"};
        if (auto r = check_keys(g, "/guides", gk, file, "\"guides\""); !r) return r.error();
        LevelGuides guides;
        if (g.contains("jumpHeight"))
            if (auto r = read_num(g["jumpHeight"], "/guides/jumpHeight", file, "\"jumpHeight\"", guides.jumpHeight); !r)
                return r.error();
        if (g.contains("reach"))
            if (auto r = read_num(g["reach"], "/guides/reach", file, "\"reach\"", guides.reach); !r) return r.error();
        const std::pair<const char*, std::optional<float>*> optional[] = {{"height", &guides.height},
                                                                          {"radius", &guides.radius},
                                                                          {"stepHeight", &guides.stepHeight},
                                                                          {"slopeLimit", &guides.slopeLimit}};
        for (const auto& [key, field] : optional) {
            if (!g.contains(key)) continue;
            float v = 0;
            const std::string quoted = std::string("\"") + key + "\"";
            if (auto r = read_num(g[key], std::string("/guides/") + key, file, quoted.c_str(), v); !r) return r.error();
            *field = v;
        }
        doc.guides = guides;
    }
    for (const char* key : {"texturing", "kit"}) {
        if (!json.contains(key)) continue;
        if (!json[key].is_object())
            return doc_error(file, std::string("/") + key, std::format("\"{}\" must be an object", key),
                             "It is kept as it is: write {} or leave it out.");
        (std::string_view(key) == "texturing" ? doc.texturing : doc.kit) = json[key];
    }
    const std::vector<LevelIssue> issues = level_doc_issues(doc, 1);
    if (!issues.empty()) return level_issue_error(issues.front(), file);
    return doc;
}

// ------------------------------------------------------------------------------------------------------- writing ----
Json level_doc_to_json(const LevelDoc& doc) {
    Json out = Json::object();
    if (!doc.schemaRef.empty()) out["$schema"] = doc.schemaRef;
    out["format"] = kLevelFormat;
    out["cellSize"] = num(doc.cellSize);
    out["gridSize"] = num(doc.gridSize);
    out["texelsPerMetre"] = num(doc.texelsPerMetre);
    Json mats = Json::object();
    const LevelMaterial defaults;
    for (const LevelMaterial& m : doc.materials) {
        Json o = Json::object();
        if (!m.material.empty()) o["material"] = m.material;
        if (!m.texture.empty()) o["texture"] = m.texture;
        o["color"] = color_text(m.color);
        if (m.roughness != defaults.roughness) o["roughness"] = num(m.roughness);
        if (m.metalness != defaults.metalness) o["metalness"] = num(m.metalness);
        o["metresPerTile"] = num(m.metresPerTile);
        if (!(m.offset == defaults.offset)) o["offset"] = vec2_json(m.offset);
        if (m.rotation != defaults.rotation) o["rotation"] = num(m.rotation);
        if (!(m.scale == defaults.scale)) o["scale"] = vec2_json(m.scale);
        mats[m.name] = std::move(o);
    }
    out["materials"] = std::move(mats);
    Json groups = Json::array();
    for (const LevelGroup& g : doc.groups) {
        Json o = Json::object();
        o["id"] = g.id;
        if (!g.name.empty()) o["name"] = g.name;
        if (!g.parent.empty()) o["parent"] = g.parent;
        if (!g.visible) o["visible"] = false;
        if (g.locked) o["locked"] = true;
        groups.push_back(std::move(o));
    }
    out["groups"] = std::move(groups);
    Json brushes = Json::array();
    for (const LevelBrush& b : doc.brushes) {
        Json o = Json::object();
        o["id"] = b.id;
        if (!b.name.empty()) o["name"] = b.name;
        o["kind"] = level_kind_name(b.kind);
        o["mode"] = level_mode_name(b.mode);
        o["position"] = vec3_json(b.position);
        o["rotation"] = vec3_json(b.rotation);
        o["size"] = vec3_json(b.size);
        if (b.flip[0] || b.flip[1] || b.flip[2]) {
            Json f = Json::array();
            if (b.flip[0]) f.push_back("x");
            if (b.flip[1]) f.push_back("y");
            if (b.flip[2]) f.push_back("z");
            o["flip"] = std::move(f);
        }
        if (has_params(b.kind)) {
            Json p = Json::object();
            if (b.kind == LevelBrushKind::Cylinder) p["sides"] = b.sides;
            if (b.kind == LevelBrushKind::Stairs) p["steps"] = b.steps;
            if (b.kind == LevelBrushKind::Arch) {
                p["segments"] = b.segments;
                p["openingWidth"] = num(b.openingWidth);
                p["openingHeight"] = num(b.openingHeight);
            }
            if (b.kind == LevelBrushKind::Polygon) {
                Json pts = Json::array();
                for (const Vec2& pt : b.points) pts.push_back(vec2_json(pt));
                p["points"] = std::move(pts);
            }
            o["params"] = std::move(p);
        }
        if (has_corners(b.kind)) {
            Json cs = Json::object();
            for (int i = 0; i < 8; ++i)
                if (level_corner_valid(b.kind, i) && !(b.corners[std::size_t(i)] == Vec3{}))
                    cs[level_corner_key(i)] = vec3_json(b.corners[std::size_t(i)]);
            if (!cs.empty()) o["corners"] = std::move(cs);
        }
        if (!b.clips.empty()) {
            Json cl = Json::array();
            for (const LevelClip& c : b.clips)
                cl.push_back(Json{{"normal", vec3_json(c.normal)}, {"offset", num(c.offset)}});
            o["clips"] = std::move(cl);
        }
        if (b.material != "default") o["material"] = b.material;
        if (!b.faceMaterials.empty()) {
            Json fm = Json::object();
            for (const auto& [key, slot] : b.faceMaterials) fm[key] = slot;
            o["faceMaterials"] = std::move(fm);
        }
        if (!b.group.empty()) o["group"] = b.group;
        if (b.locked) o["locked"] = true;
        if (!b.tags.empty()) {
            Json t = Json::array();
            for (const std::string& tag : b.tags) t.push_back(tag);
            o["tags"] = std::move(t);
        }
        brushes.push_back(std::move(o));
    }
    out["brushes"] = std::move(brushes);
    if (doc.guides) {
        Json g = Json{{"jumpHeight", num(doc.guides->jumpHeight)}, {"reach", num(doc.guides->reach)}};
        if (doc.guides->height) g["height"] = num(*doc.guides->height);
        if (doc.guides->radius) g["radius"] = num(*doc.guides->radius);
        if (doc.guides->stepHeight) g["stepHeight"] = num(*doc.guides->stepHeight);
        if (doc.guides->slopeLimit) g["slopeLimit"] = num(*doc.guides->slopeLimit);
        out["guides"] = std::move(g);
    }
    if (doc.texturing.is_object()) out["texturing"] = doc.texturing;
    if (doc.kit.is_object()) out["kit"] = doc.kit;
    return out;
}

// ------------------------------------------------------------------------------------------------------- files ----
Result<LevelDoc> load_level_doc(std::string_view path) {
    const std::int64_t size = fs::file_size(path);
    if (size > kLevelMaxFileBytes)
        return make_error(
            std::format("{}: the level document is {} MiB, more than the {} MiB a level document may have", path,
                        size >> 20, kLevelMaxFileBytes >> 20),
            "Split the level into several documents, each on its own LevelGeometry entity; the limits are in "
            "fa/scene/level_doc.h.");
    auto text = fs::read_text(path);
    if (!text)
        return make_error(std::string(path) + ": cannot read the level document: " + text.error().message,
                          "Level documents are *.level.json files; check the path. " + text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    return parse_level_doc(*json, path);
}

Result<void> save_level_doc(std::string_view path, const LevelDoc& doc) {
    const std::vector<LevelIssue> issues = level_doc_issues(doc, 1);
    if (!issues.empty()) return level_issue_error(issues.front(), path);
    return fs::write_text(path, level_doc_to_json(doc).dump(2) + "\n");
}

// ------------------------------------------------------------------------------------------------------- schema ----
Json level_schema() {
    auto number = [](const char* description, double lo, double hi) {
        return Json{{"type", "number"}, {"minimum", lo}, {"maximum", hi}, {"description", description}};
    };
    auto vec = [](const char* description, std::size_t n, double lo, double hi) {
        return Json{{"type", "array"},
                    {"minItems", n},
                    {"maxItems", n},
                    {"items", Json{{"type", "number"}, {"minimum", lo}, {"maximum", hi}}},
                    {"description", description}};
    };
    auto integer = [](const char* description, int lo, int hi) {
        return Json{{"type", "integer"}, {"minimum", lo}, {"maximum", hi}, {"description", description}};
    };
    const Json name = Json{{"type", "string"}, {"pattern", "^[A-Za-z0-9_.-]{1,48}$"}};
    Json s = Json::object();
    s["$schema"] = "https://json-schema.org/draft/2020-12/schema";
    s["$id"] = "https://factoria.dev/schemas/level.schema.json";
    s["title"] = "FactorIA level (*.level.json)";
    s["description"] =
        "A greybox level made of brushes (boxes, wedges, cylinders, stairs, arches, extruded polygons) that add solid "
        "or "
        "cut it away, in list order, with a material slot per surface. Edited by the level.* commands and the editor's "
        "Level tools; drawn, collided and occluded by a LevelGeometry component. Errors name the file and the JSON "
        "pointer. See fa/scene/level_doc.h for the frame of a brush and docs/modeling/MODELING_LEVELS.md for the faces "
        "of each kind.";
    s["type"] = "object";
    s["required"] = Json::array({"format"});
    s["additionalProperties"] = false;
    Json p = Json::object();
    p["$schema"] = Json{{"type", "string"}, {"description", "Optional schema reference for editors."}};
    p["format"] =
        Json{{"const", kLevelFormat}, {"description", "File format identifier. Always \"factoria.level/1\"."}};
    p["cellSize"] =
        number("Metres: the level is built in columns of cellSize x cellSize on the XZ plane, full height. At "
               "most 4096 columns hold one level. Default 16.",
               1, 1024);
    p["gridSize"] = number("Metres: the snap step of the editor tools. Default 0.25.", 0.001, 100);
    p["texelsPerMetre"] = number("The texel density generated textures aim at: a slot's texture is metresPerTile x "
                                 "texelsPerMetre texels wide. Default 128.",
                                 1, 8192);
    p["materials"] =
        Json{{"type", "object"},
             {"maxProperties", kLevelMaxMaterials},
             {"additionalProperties", Json{{"$ref", "#/$defs/material"}}},
             {"propertyNames", name},
             {"description", "The material slots by name, at most 64. The order is the slot index (the part "
                             "id of the built triangles). The slot \"default\" always exists: a parse adds "
                             "it when it is missing."}};
    p["groups"] =
        Json{{"type", "array"},
             {"maxItems", kLevelMaxGroups},
             {"items", Json{{"$ref", "#/$defs/group"}}},
             {"description", "Folders of brushes for the editor, at most 256. A group's parent is listed before it."}};
    p["brushes"] =
        Json{{"type", "array"},
             {"maxItems", kLevelMaxBrushes},
             {"items", Json{{"$ref", "#/$defs/brush"}}},
             {"description", "The brushes in build order, at most 8192: a subtract brush cuts what the brushes "
                             "before it made."}};
    p["guides"] = Json{{"$ref", "#/$defs/guides"}};
    p["texturing"] =
        Json{{"type", "object"},
             {"description", "The recipe of level.texture (M113.3): the brief, the choices and the seeds that made "
                             "the material slots. Kept exactly as it is; nothing else reads it."}};
    p["kit"] = Json{{"type", "object"},
                    {"description", "The kit pieces level.kit_fit placed (M113.4). Kept exactly as it is; nothing else "
                                    "reads it."}};
    s["properties"] = std::move(p);

    Json defs = Json::object();
    defs["material"] = Json{
        {"type", "object"},
        {"additionalProperties", false},
        {"description", "What a surface with this slot looks like and how the texture is laid on it."},
        {"properties",
         Json{{"material",
               Json{{"type", "string"},
                    {"pattern", "\\.material\\.json$"},
                    {"description", "Project path of a *.material.json. Empty = none: texture, color, roughness "
                                    "and metalness are used."}}},
              {"texture",
               Json{{"type", "string"}, {"description", "Project path of the base colour image. Empty = none."}}},
              {"color",
               Json{{"type", "string"},
                    {"pattern", "^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$"},
                    {"default", "#b0b0b0"},
                    {"description", "\"#rrggbb\" or \"#rrggbbaa\": the colour (multiplied with the texture). Default a "
                                    "mid grey."}}},
              {"roughness", Json{{"type", "number"},
                                 {"minimum", 0},
                                 {"maximum", 1},
                                 {"default", 0.8},
                                 {"description", "0..1: 0 = a mirror, 1 = fully rough."}}},
              {"metalness",
               Json{{"type", "number"}, {"minimum", 0}, {"maximum", 1}, {"default", 0}, {"description", "0..1."}}},
              {"metresPerTile", Json{{"type", "number"},
                                     {"minimum", 0.01},
                                     {"maximum", 1000},
                                     {"default", 2},
                                     {"description", "Metres of surface per repeat of the texture."}}},
              {"offset", vec("Metres the texture slides along its u and v.", 2, -kLevelMaxPosition, kLevelMaxPosition)},
              {"rotation", Json{{"type", "number"},
                                {"minimum", -360},
                                {"maximum", 360},
                                {"default", 0},
                                {"description", "Degrees the texture turns around the face normal."}}},
              {"scale",
               vec("Multiplies metresPerTile along u and v; each 0.01..100, or negative to mirror. Default [1, 1].", 2,
                   -100, 100)}}}};
    defs["group"] = Json{
        {"type", "object"},
        {"required", Json::array({"id"})},
        {"additionalProperties", false},
        {"description", "A folder of brushes in the editor."},
        {"properties",
         Json{{"id", Json{{"type", "string"},
                          {"pattern", "^[A-Za-z0-9_.-]{1,48}$"},
                          {"description", "Unique; brushes name the group by it."}}},
              {"name", Json{{"type", "string"}, {"maxLength", kLevelMaxNameLength}, {"description", "A label."}}},
              {"parent",
               Json{{"type", "string"}, {"description", "The id of a group listed BEFORE this one, or empty."}}},
              {"visible", Json{{"type", "boolean"},
                               {"default", true},
                               {"description",
                                "The editor draws the brushes of the group (the built level always has them all)."}}},
              {"locked", Json{{"type", "boolean"},
                              {"default", false},
                              {"description", "The editor does not edit the brushes of the group."}}}}}};
    defs["clip"] =
        Json{{"type", "object"},
             {"required", Json::array({"normal", "offset"})},
             {"additionalProperties", false},
             {"description", "A plane that cuts the brush: the part with dot(normal, p) <= offset stays (p in the "
                             "brush's local frame). The new face is clip<i>."},
             {"properties",
              Json{{"normal", vec("The plane's unit normal [x, y, z] (length 0.999..1.001).", 3, -1.001, 1.001)},
                   {"offset", number("Metres from the brush's centre along the normal.", -kLevelMaxPosition,
                                     kLevelMaxPosition)}}}};
    Json brush = Json::object();
    brush["type"] = "object";
    brush["required"] = Json::array({"id", "kind", "size"});
    brush["additionalProperties"] = false;
    brush["description"] =
        "One brush: a solid shape in the frame of its bounds (the box of `size` centred on `position`, turned by "
        "`rotation`), added to the level or cut out of it.";
    Json bp = Json::object();
    bp["id"] = Json{{"type", "string"},
                    {"pattern", "^[A-Za-z0-9_.-]{1,48}$"},
                    {"description", "Unique and stable: commands and errors name the brush by it."}};
    bp["name"] = Json{{"type", "string"}, {"maxLength", kLevelMaxNameLength}, {"description", "An optional label."}};
    bp["kind"] =
        Json{{"enum", level_kind_names()},
             {"description", "box, wedge (a ramp rising towards -Z), cylinder (params.sides), stairs (params.steps, "
                             "climbing towards -Z), arch (a wall with a doorway: params.segments, openingWidth, "
                             "openingHeight) or polygon (params.points extruded along Y; size is [0, height, 0])."}};
    bp["mode"] =
        Json{{"enum", level_mode_names()},
             {"default", "add"},
             {"description", "add: the brush is solid. subtract: it cuts away what the brushes before it made."}};
    bp["position"] = vec("The centre of the brush's bounds, metres [x, y, z]. Default [0, 0, 0].", 3,
                         -kLevelMaxPosition, kLevelMaxPosition);
    bp["rotation"] = vec("[pitch, yaw, roll] in degrees, applied as Ry * Rx * Rz around the centre. Default [0, 0, 0].",
                         3, -3600, 3600);
    bp["size"] =
        vec("The bounds [x, y, z] in metres, 0.01 to 10000. A polygon's is [0, height, 0].", 3, 0, kLevelMaxSize);
    bp["flip"] = Json{
        {"type", "array"},
        {"maxItems", 3},
        {"uniqueItems", true},
        {"items", Json{{"enum", Json::array({"x", "y", "z"})}}},
        {"description", "Local axes the brush is mirrored along, before the rotation (a mirrored copy of a brush)."}};
    bp["params"] = Json{
        {"type", "object"},
        {"additionalProperties", false},
        {"description",
         "Parameters of the kind: cylinder {sides}, stairs {steps}, arch {segments, openingWidth, openingHeight}, "
         "polygon {points}. A box and a wedge have none."},
        {"properties",
         Json{{"sides", integer("Cylinder: sides of the prism, 3..64. Default 16.", kLevelMinSides, kLevelMaxSides)},
              {"steps", integer("Stairs: number of steps, 1..128. Default 8.", 1, kLevelMaxSteps)},
              {"segments",
               integer("Arch: straight pieces in the half circle at the top of the doorway, 3..32. Default 12.",
                       kLevelMinArchSegments, kLevelMaxArchSegments)},
              {"openingWidth",
               number("Arch: width of the doorway, 0.01 to size.x - 0.02. Default 1.", 0.01, kLevelMaxSize)},
              {"openingHeight", number("Arch: height of the doorway from the bottom, at least half its width and less "
                                       "than size.y. Default 1.8.",
                                       0.01, kLevelMaxSize)},
              {"points", Json{{"type", "array"},
                              {"minItems", kLevelMinPolygonPoints},
                              {"maxItems", kLevelMaxPolygonPoints},
                              {"items", vec("A corner [x, z] in metres from the brush's position.", 2,
                                            -kLevelMaxPosition, kLevelMaxPosition)},
                              {"description", "Polygon: the outline, 3..64 points, a simple polygon (no crossing "
                                              "edges, an area) running counter-clockwise seen from above."}}}}}};
    {
        Json cornerProps = Json::object();
        for (int i = 0; i < 8; ++i)
            cornerProps[level_corner_key(i)] =
                vec("The offset [dx, dy, dz] of this corner, metres, in the brush's local frame.", 3, -10000, 10000);
        bp["corners"] =
            Json{{"type", "object"},
                 {"properties", std::move(cornerProps)},
                 {"additionalProperties", false},
                 {"description", "Box and wedge: move corners off the bounds, keyed by their signs (\"+x+y-z\"). A "
                                 "wedge has no corner with y + and z +. The editor keeps each face flat."}};
    }
    bp["clips"] = Json{{"type", "array"},
                       {"maxItems", kLevelMaxClips},
                       {"items", Json{{"$ref", "#/$defs/clip"}}},
                       {"description", "Planes that cut the brush, at most 8."}};
    bp["material"] = Json{{"type", "string"},
                          {"default", "default"},
                          {"description", "The slot of every face without an entry in faceMaterials."}};
    bp["faceMaterials"] = Json{{"type", "object"},
                               {"additionalProperties", Json{{"type", "string"}}},
                               {"description", "Face key (or the wildcards side, tread, riser, clip) -> slot name. The "
                                               "faces of each kind are in docs/modeling/MODELING_LEVELS.md."}};
    bp["group"] = Json{{"type", "string"}, {"description", "The id of a group of the document, or empty."}};
    bp["locked"] =
        Json{{"type", "boolean"}, {"default", false}, {"description", "The editor does not edit this brush."}};
    bp["tags"] = Json{{"type", "array"},
                      {"maxItems", kLevelMaxTags},
                      {"items", Json{{"type", "string"}, {"minLength", 1}, {"maxLength", kLevelMaxIdLength}}},
                      {"description", "Labels like \"room\" or \"door\" that level.check and level.kit_fit read."}};
    brush["properties"] = std::move(bp);
    defs["brush"] = std::move(brush);
    defs["guides"] = Json{
        {"type", "object"},
        {"additionalProperties", false},
        {"description", "What the character can do: the editor draws it and level.check fits the level to it. "
                        "Absent = the editor's defaults (jump 1.2, reach 4; body height 1.8, radius 0.4, step 0.3, "
                        "slope 45)."},
        {"properties",
         Json{{"jumpHeight", number("Metres: the highest ledge the character can jump onto, 0..20.", 0, 20)},
              {"reach", number("Metres: the widest gap the character can jump across, 0..100.", 0, 100)},
              {"height", number("Metres: how tall the character is, 0.01..100; absent = 1.8.", 0.01, 100)},
              {"radius", number("Metres: the capsule's radius, 0.01..50; absent = 0.4.", 0.01, 50)},
              {"stepHeight", number("Metres: the highest step it walks up, 0.01..50; absent = 0.3.", 0.01, 50)},
              {"slopeLimit", number("Degrees: the steepest slope it walks up, 0.1..89; absent = 45.", 0.1, 89)}}}};
    s["$defs"] = std::move(defs);
    return s;
}

}  // namespace fa
