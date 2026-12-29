// See scene_shapes.h.

#include "scene_shapes.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <initializer_list>
#include <set>
#include <string_view>
#include <utility>

#include "fa/core/strings.h"
#include "fa/toolui/icons.h"
#include "scene_overlay.h"

namespace fa::editor {

using toolui::ColorRole;
using toolui::Theme;

Color SceneColor::in(const Theme& theme) const {
    const Color c = themed ? theme.color(role) : fixed;
    return c.with_alpha(c.a * alpha);
}

namespace {

constexpr float kFar = 1e7f;  // no coordinate or length is further than this
constexpr int kCircleSides = 48;

// One item of the list: its numbers read with the path that says which one is wrong.
struct Item {
    const Json& json;
    std::string at;  // "draw(ctx)[3]"
    std::string problem;

    bool ok() const { return problem.empty(); }
    void fail(std::string_view key, std::string_view what) {
        if (problem.empty()) problem = std::format("{}{}{}: {}", at, key.empty() ? "" : ".", key, what);
    }
    const Json* find(const char* key) const {
        const auto it = json.find(key);
        return it == json.end() || it->is_null() ? nullptr : &*it;
    }
    float number(const Json& v, std::string_view key) {
        if (!v.is_number() || !std::isfinite(v.get<double>())) {
            fail(key, "a number is expected");
            return 0.0f;
        }
        return float(std::clamp(v.get<double>(), double(-kFar), double(kFar)));
    }
    Vec3 vector(const Json& v, std::string_view key) {
        if (!v.is_array() || v.size() < 2 || v.size() > 3) {
            fail(key, "[x, y] or [x, y, z] is expected");
            return {};
        }
        Vec3 out;
        for (std::size_t i = 0; i < v.size(); ++i) out[int(i)] = number(v[i], key);
        return out;
    }
    Vec3 point(const char* key) {
        const Json* v = find(key);
        if (!v) {
            fail(key, "missing: [x, y] or [x, y, z]");
            return {};
        }
        return vector(*v, key);
    }
    float length_of(const char* key) {
        const Json* v = find(key);
        const float r = v ? number(*v, key) : 0.0f;
        if (!(r > 0.0f)) fail(key, "a number above 0 is expected");
        return r;
    }
    std::string word(const char* key, std::string_view otherwise) {
        const Json* v = find(key);
        if (!v) return std::string(otherwise);
        if (!v->is_string()) {
            fail(key, "a string is expected");
            return {};
        }
        return v->get<std::string>();
    }
    bool flag(const char* key) {
        const Json* v = find(key);
        if (v && !v->is_boolean()) fail(key, "true or false is expected");
        return v && v->is_boolean() && v->get<bool>();
    }
    SceneColor color(const char* key, ColorRole otherwise) {
        SceneColor out;
        out.role = otherwise;
        const Json* v = find(key);
        if (!v) return out;
        const std::string hint = "a colour of the theme (\"text\", \"ok\", \"danger\"...), \"#rrggbb\", \"#rrggbbaa\" "
                                 "or [r, g, b, a] from 0 to 1";
        if (v->is_string()) {
            const std::string& s = v->get_ref<const std::string&>();
            if (const auto role = toolui::role_from_name(s)) {
                out.role = *role;
                return out;
            }
            float channel[4] = {0, 0, 0, 1};
            bool hex = (s.size() == 7 || s.size() == 9) && s[0] == '#';
            for (std::size_t i = 1; hex && i < s.size(); ++i) {
                const char c = s[i];
                const int digit = c >= '0' && c <= '9'   ? c - '0'
                                  : c >= 'a' && c <= 'f' ? c - 'a' + 10
                                  : c >= 'A' && c <= 'F' ? c - 'A' + 10
                                                         : -1;
                if (digit < 0)
                    hex = false;
                else
                    channel[(i - 1) / 2] = i % 2 == 1 ? float(digit * 16) / 255.0f
                                                      : channel[(i - 1) / 2] + float(digit) / 255.0f;
            }
            if (!hex) {
                std::vector<std::string> names;
                for (std::size_t i = 0; i < toolui::kColorRoles; ++i)
                    names.emplace_back(toolui::role_name(ColorRole(i)));
                fail(key, "not " + hint + "." + did_you_mean(s, names));
                return out;
            }
            out.themed = false;
            out.fixed = {channel[0], channel[1], channel[2], channel[3]};
            return out;
        }
        if (!v->is_array() || v->size() < 3 || v->size() > 4) {
            fail(key, "expected " + hint);
            return out;
        }
        float channel[4] = {0, 0, 0, 1};
        for (std::size_t i = 0; i < v->size(); ++i) channel[i] = std::clamp(number((*v)[i], key), 0.0f, 1.0f);
        out.themed = false;
        out.fixed = {channel[0], channel[1], channel[2], channel[3]};
        return out;
    }
    void keys(std::initializer_list<std::string_view> own) {
        std::vector<std::string> known = {"kind", "color", "width", "of", "space"};
        for (const std::string_view k : own) known.emplace_back(k);
        for (const auto& [key, value] : json.items())
            if (std::find(known.begin(), known.end(), key) == known.end()) {
                fail(key, "unknown key." + did_you_mean(key, known));
                return;
            }
    }
};

// The two directions of the plane across `n`: the first is X as seen on it, and angles turn from it to the second,
// counterclockwise seen from the side n points to.
std::pair<Vec3, Vec3> plane_of(Vec3 n) {
    const Vec3 unit = normalize(n);
    const Vec3 toward = std::abs(unit.x) < 0.99f ? Vec3{1, 0, 0} : Vec3{0, 0, -1};
    const Vec3 u = normalize(toward - unit * dot(toward, unit));
    return {u, cross(unit, u)};
}

struct Builder {
    const SceneSpace& space;
    SceneShapeBudget& frame;
    SceneDrawing& out;
    std::set<std::pair<std::string, std::string>> ids;  // the handles named so far, with their entity

    // Whether `points` more, `labels` more and `handles` more fit the file and the frame.
    bool room(int points, int labels = 0, int handles = 0) {
        if (out.shapes >= kSceneShapesPerFile || frame.shapes <= 0 ||
            int(out.points.size()) + points > kScenePointsPerFile || points > frame.points || labels > frame.labels ||
            handles > frame.handles) {
            ++out.leftOut;
            return false;
        }
        ++out.shapes;
        --frame.shapes;
        frame.points -= points;
        frame.labels -= labels;
        frame.handles -= handles;
        return true;
    }

    // A polyline of points already in the space of `m`.
    void line(const Mat4& m, const std::vector<Vec3>& local, bool closed, const SceneColor& color, float width) {
        SceneLine l;
        l.first = std::uint32_t(out.points.size());
        l.count = std::uint32_t(local.size());
        l.closed = closed;
        l.width = width;
        l.color = color;
        for (const Vec3 p : local) out.points.push_back(m.transform_point(p));
        out.lines.push_back(l);
    }
    void fill(const Mat4& m, const std::vector<Vec3>& local, SceneColor color) {
        SceneFill f;
        f.first = std::uint32_t(out.points.size());
        f.count = std::uint32_t(local.size());
        f.color = color;
        for (const Vec3 p : local) out.points.push_back(m.transform_point(p));
        out.fills.push_back(f);
    }
    static std::vector<Vec3> arc(Vec3 at, Vec3 u, Vec3 v, float radius, float from, float span, int sides) {
        std::vector<Vec3> points;
        points.reserve(std::size_t(sides) + 2);
        const bool whole = std::abs(span) >= 2.0f * kPi - 1e-4f;
        for (int i = 0; i < (whole ? sides : sides + 1); ++i) {
            const float a = from + span * float(i) / float(sides);
            points.push_back(at + u * (std::cos(a) * radius) + v * (std::sin(a) * radius));
        }
        return points;
    }

    void item(Item& in);
};

void Builder::item(Item& in) {
    const std::string kind = in.word("kind", "");
    static const std::vector<std::string> kinds = {"line", "polyline", "circle", "arc",  "disc", "rect",
                                                   "box",  "sphere",   "cone",   "text", "icon", "handle"};
    if (std::find(kinds.begin(), kinds.end(), kind) == kinds.end()) {
        in.fail("kind", "not a shape." + did_you_mean(kind, kinds) +
                            " The shapes: line, polyline, circle, arc, disc, rect, box, sphere, cone, text, icon, "
                            "handle.");
        return;
    }
    // Whose space the numbers are in.
    const std::string of = in.word("of", space.primary);
    const std::string in_space = in.word("space", of.empty() ? "world" : "local");
    if (in_space != "local" && in_space != "world") in.fail("space", "\"local\" or \"world\" is expected");
    Mat4 m = Mat4::identity();
    if (!of.empty()) {
        const std::optional<Mat4> found = space.world ? space.world(of) : std::nullopt;
        if (!found) in.fail("of", "no entity has the id \"" + of + "\"");
        if (found && in_space == "local") m = *found;
    }
    float width = 1.0f;
    if (const Json* w = in.find("width")) width = std::clamp(in.number(*w, "width"), 1.0f, 8.0f);
    const SceneColor color = in.color("color", ColorRole::Text);
    const Vec3 up = space.flat ? Vec3{0, 0, 1} : Vec3{0, 1, 0};
    const auto normal = [&](const char* key) {
        const Json* v = in.find(key);
        const Vec3 n = v ? in.vector(*v, key) : up;
        if (length_sq(n) < 1e-12f) in.fail(key, "a direction is expected, not zero");
        return n;
    };

    if (kind == "line") {
        in.keys({"from", "to"});
        const std::vector<Vec3> p = {in.point("from"), in.point("to")};
        if (in.ok() && room(2)) line(m, p, false, color, width);
    } else if (kind == "polyline") {
        in.keys({"points", "closed"});
        const Json* list = in.find("points");
        if (!list || !list->is_array() || list->size() < 2) {
            in.fail("points", "a list of two points or more is expected");
            return;
        }
        const bool closed = in.flag("closed");
        // Counted before reading: a list too long for what is left costs nothing.
        const int count = int(std::min<std::size_t>(list->size(), std::size_t(kScenePointsPerFile) + 1));
        if (!in.ok() || !room(count)) return;
        std::vector<Vec3> p;
        p.reserve(std::size_t(count));
        for (std::size_t i = 0; i < list->size() && in.ok(); ++i)
            p.push_back(in.vector((*list)[i], std::format("points[{}]", i)));
        if (in.ok()) line(m, p, closed, color, width);
    } else if (kind == "circle" || kind == "disc" || kind == "arc") {
        if (kind == "arc")
            in.keys({"at", "radius", "normal", "from", "to"});
        else
            in.keys({"at", "radius", "normal"});
        const Vec3 at = in.point("at");
        const float radius = in.length_of("radius");
        const auto [u, v] = plane_of(normal("normal"));
        float from = 0.0f, span = 2.0f * kPi;
        int sides = kCircleSides;
        if (kind == "arc") {
            const Json* a = in.find("from");
            const Json* b = in.find("to");
            if (!a || !b) {
                in.fail(!a ? "from" : "to", "missing: an angle in degrees");
                return;
            }
            const float start = in.number(*a, "from"), end = in.number(*b, "to");
            const float degrees = std::clamp(end - start, -360.0f, 360.0f);
            from = std::fmod(start, 360.0f) * kDegToRad;
            span = degrees * kDegToRad;
            sides = std::max(2, int(std::ceil(std::abs(degrees) * float(kCircleSides) / 360.0f)));
        }
        if (!in.ok() || !room(sides + 1)) return;
        const std::vector<Vec3> p = arc(at, u, v, radius, from, span, sides);
        if (kind == "disc") {
            SceneColor area = color;
            area.alpha = 0.25f;
            fill(m, p, area);
        } else {
            line(m, p, std::abs(span) >= 2.0f * kPi - 1e-4f, color, width);
        }
    } else if (kind == "rect") {
        in.keys({"at", "size", "normal", "fill"});
        const Vec3 at = in.point("at");
        const Vec3 size = in.point("size");
        if (!(size.x > 0.0f && size.y > 0.0f)) in.fail("size", "[width, height] above 0 is expected");
        const auto [u, v] = plane_of(normal("normal"));
        const bool filled = in.find("fill") != nullptr;
        SceneColor area = in.color("fill", ColorRole::Text);
        if (filled) area.alpha = 0.25f;
        if (!in.ok() || !room(filled ? 8 : 4)) return;
        const Vec3 a = u * (size.x * 0.5f), b = v * (size.y * 0.5f);
        const std::vector<Vec3> p = {at - a - b, at + a - b, at + a + b, at - a + b};
        if (filled) fill(m, p, area);
        line(m, p, true, color, width);
    } else if (kind == "box") {
        in.keys({"at", "size"});
        const Vec3 at = in.point("at");
        const Vec3 size = in.point("size");
        if (!(size.x > 0.0f && size.y > 0.0f)) in.fail("size", "[x, y, z] above 0 is expected");
        if (!in.ok()) return;
        const Vec3 h = size * 0.5f;
        const float z = space.flat ? 0.0f : h.z;
        const auto face = [&](float dz) {
            return std::vector<Vec3>{at + Vec3{-h.x, -h.y, dz}, at + Vec3{h.x, -h.y, dz}, at + Vec3{h.x, h.y, dz},
                                     at + Vec3{-h.x, h.y, dz}};
        };
        if (space.flat) {
            if (room(4)) line(m, face(0.0f), true, color, width);
        } else if (room(16)) {
            const std::vector<Vec3> back = face(-z), front = face(z);
            line(m, back, true, color, width);
            line(m, front, true, color, width);
            for (std::size_t i = 0; i < 4; ++i) line(m, {back[i], front[i]}, false, color, width);
        }
    } else if (kind == "sphere") {
        in.keys({"at", "radius"});
        const Vec3 at = in.point("at");
        const float radius = in.length_of("radius");
        if (!in.ok() || !room(space.flat ? kCircleSides : 3 * kCircleSides)) return;
        const std::array<std::pair<Vec3, Vec3>, 3> planes = {
            {{{1, 0, 0}, {0, 1, 0}}, {{1, 0, 0}, {0, 0, 1}}, {{0, 0, 1}, {0, 1, 0}}}};
        for (std::size_t i = 0; i < (space.flat ? 1u : 3u); ++i)
            line(m, arc(at, planes[i].first, planes[i].second, radius, 0.0f, 2.0f * kPi, kCircleSides), true, color,
                 width);
    } else if (kind == "cone") {
        in.keys({"at", "direction", "angle", "length"});
        const Vec3 at = in.point("at");
        const Vec3 direction = in.point("direction");
        if (length_sq(direction) < 1e-12f) in.fail("direction", "a direction is expected, not zero");
        const Json* opening = in.find("angle");
        const float angle = opening ? in.number(*opening, "angle") : 0.0f;
        if (!(angle > 0.0f && angle < 360.0f)) in.fail("angle", "the whole opening in degrees, between 0 and 360");
        const float length = in.length_of("length");
        if (!in.ok()) return;
        const Vec3 d = normalize(direction);
        const float half = angle * 0.5f * kDegToRad;
        if (space.flat) {
            // A wedge in XY: the apex and the arc.
            const float middle = std::atan2(d.y, d.x);
            const int sides = std::max(2, int(std::ceil(angle * float(kCircleSides) / 360.0f)));
            if (!room(sides + 2)) return;
            std::vector<Vec3> p =
                arc(at, {1, 0, 0}, {0, 1, 0}, length, middle - half, 2.0f * half, sides);
            p.push_back(at);
            line(m, p, true, color, width);
        } else {
            if (!room(kCircleSides + 8)) return;
            const auto [u, v] = plane_of(d);
            const Vec3 centre = at + d * (length * std::cos(half));
            const float radius = length * std::sin(half);
            line(m, arc(centre, u, v, radius, 0.0f, 2.0f * kPi, kCircleSides), true, color, width);
            for (const Vec3 side : {u, v, u * -1.0f, v * -1.0f})
                line(m, {at, centre + side * radius}, false, color, width);
        }
    } else if (kind == "text" || kind == "icon") {
        SceneLabel label;
        label.color = color;
        if (kind == "text") {
            in.keys({"at", "text"});
            const Json* text = in.find("text");
            if (!text || !text->is_string()) {
                in.fail("text", "a string is expected");
                return;
            }
            label.text = text->get<std::string>();
            if (label.text.size() > kSceneTextBytes) {
                std::size_t end = kSceneTextBytes;
                while (end > 0 && (static_cast<unsigned char>(label.text[end]) & 0xC0) == 0x80) --end;
                label.text.resize(end);
            }
        } else {
            in.keys({"at", "icon", "size"});
            const std::string name = in.word("icon", "");
            const auto icon = toolui::icon_from_name(name);
            if (!icon) {
                in.fail("icon", "no icon has that name." + did_you_mean(name, toolui::icon_names()));
                return;
            }
            label.icon = int(*icon);
            label.size = 16.0f;
            if (const Json* s = in.find("size")) label.size = std::clamp(in.number(*s, "size"), 8.0f, 64.0f);
        }
        label.at = m.transform_point(in.point("at"));
        if (in.ok() && room(0, 1)) out.labels.push_back(std::move(label));
    } else {  // handle
        in.keys({"id", "at", "axis", "plane", "screen", "shape", "on", "surface"});
        SceneHandle handle;
        handle.id = in.word("id", "");
        if (handle.id.empty() || handle.id.size() > 64) in.fail("id", "a name of 1 to 64 characters is expected");
        handle.on = in.word("on", "move");
        handle.entity = of;
        handle.color = color;
        handle.surface = in.flag("surface");
        handle.at = m.transform_point(in.point("at"));
        const Json* axis = in.find("axis");
        const Json* plane = in.find("plane");
        if ((axis ? 1 : 0) + (plane ? 1 : 0) + (in.find("screen") ? 1 : 0) > 1)
            in.fail("", "one of axis, plane and screen: not two");
        const auto direction = [&](const Json& v, const char* key, bool isPlane) -> Vec3 {
            if (v.is_string()) {
                const std::string& s = v.get_ref<const std::string&>();
                if (!isPlane && (s == "x" || s == "y" || s == "z"))
                    return {s == "x" ? 1.0f : 0.0f, s == "y" ? 1.0f : 0.0f, s == "z" ? 1.0f : 0.0f};
                if (isPlane && (s == "xy" || s == "xz" || s == "yz"))
                    return {s == "yz" ? 1.0f : 0.0f, s == "xz" ? 1.0f : 0.0f, s == "xy" ? 1.0f : 0.0f};
                in.fail(key, isPlane ? "\"xy\", \"xz\", \"yz\" or a normal [x, y, z] is expected"
                                     : "\"x\", \"y\", \"z\" or a direction [x, y, z] is expected");
                return {0, 1, 0};
            }
            return in.vector(v, key);
        };
        if (axis || plane) {
            handle.move = axis ? HandleMove::Axis : HandleMove::Plane;
            const Vec3 local = direction(axis ? *axis : *plane, axis ? "axis" : "plane", !axis);
            const Vec3 world = m.transform_dir(local);
            if (length_sq(world) < 1e-12f) in.fail(axis ? "axis" : "plane", "a direction is expected, not zero");
            handle.axis = normalize(world);
        } else {
            handle.move = HandleMove::Screen;
            handle.axis = {0, 0, 1};
        }
        static const std::vector<std::string> looks = {"dot", "square", "diamond", "arrow"};
        const std::string look = in.word("shape", "dot");
        const auto found = std::find(looks.begin(), looks.end(), look);
        if (found == looks.end())
            in.fail("shape", "not a handle's shape." + did_you_mean(look, looks) + " dot, square, diamond or arrow.");
        else
            handle.look = HandleLook(found - looks.begin());
        if (in.ok() && !ids.emplace(handle.entity, handle.id).second)
            in.fail("id", "two handles of one entity are called \"" + handle.id + "\"");
        if (in.ok() && room(0, 0, 1)) out.handles.push_back(std::move(handle));
    }
}

}  // namespace

std::string resolve_scene_shapes(const Json& list, const SceneSpace& space, SceneShapeBudget& frame,
                                 SceneDrawing& out) {
    out = {};
    if (!list.is_array()) return "draw(ctx): a list of shapes is expected ([] for nothing)";
    Builder builder{space, frame, out, {}};
    for (std::size_t i = 0; i < list.size(); ++i) {
        if (out.shapes >= kSceneShapesPerFile || frame.shapes <= 0) {
            out.leftOut += int(std::min<std::size_t>(list.size() - i, 1000000u));
            break;
        }
        const std::string at = std::format("draw(ctx)[{}]", i);
        if (!list[i].is_object()) {
            out = {};
            return at + ": a shape {kind, ...} is expected";
        }
        Item item{list[i], at, {}};
        builder.item(item);
        if (!item.ok()) {
            out = {};
            return item.problem;
        }
    }
    return {};
}

namespace {

// The clip-space point of a world one.
Vec4 clip_of(const SceneProjector& camera, Vec3 p) { return camera.viewProj * Vec4{p, 1.0f}; }
constexpr float kNearW = 1e-3f;
Vec2 design_of(const SceneProjector& camera, const Vec4& c) {
    return {camera.center.x + c.x / c.w * camera.half.x, camera.center.y - c.y / c.w * camera.half.y};
}

}  // namespace

std::optional<Vec2> scene_on_screen(const SceneProjector& camera, Vec3 at) {
    const Vec4 c = clip_of(camera, at);
    if (!(c.w > kNearW)) return std::nullopt;
    return design_of(camera, c);
}

void paint_scene_drawing(const SceneDrawing& drawing, const SceneProjector& camera, const Theme& theme,
                         SceneOverlay& into) {
    std::vector<Vec2> area;
    for (const SceneFill& fill : drawing.fills) {
        area.clear();
        for (std::uint32_t i = 0; i < fill.count; ++i) {
            const auto p = scene_on_screen(camera, drawing.points[fill.first + i]);
            if (!p) break;
            area.push_back(*p);
        }
        if (area.size() == fill.count && area.size() >= 3) into.convex_filled(area, fill.color.in(theme));
    }
    for (const SceneLine& line : drawing.lines) {
        const Color color = line.color.in(theme);
        const std::uint32_t segments = line.closed ? line.count : line.count - 1;
        for (std::uint32_t i = 0; i < segments; ++i) {
            Vec4 a = clip_of(camera, drawing.points[line.first + i]);
            Vec4 b = clip_of(camera, drawing.points[line.first + (i + 1) % line.count]);
            if (!(a.w > kNearW) && !(b.w > kNearW)) continue;
            // What passes behind the camera is cut where it crosses.
            const auto cut = [](const Vec4& from, const Vec4& to) {
                const float t = (kNearW - from.w) / (to.w - from.w);
                return from + (to - from) * t;
            };
            if (!(a.w > kNearW)) a = cut(a, b);
            if (!(b.w > kNearW)) b = cut(b, a);
            into.line(design_of(camera, a), design_of(camera, b), color, line.width);
        }
    }
    for (const SceneLabel& label : drawing.labels) {
        const auto p = scene_on_screen(camera, label.at);
        if (!p) continue;
        if (label.icon >= 0)
            into.icon({p->x - label.size * 0.5f, p->y - label.size * 0.5f}, toolui::Icon(label.icon), label.size,
                      label.color.in(theme));
        else
            into.text(*p, label.color.in(theme), label.text);
    }
}

void paint_scene_handle(SceneOverlay& into, const Theme& theme, const SceneHandle& handle, Vec2 at, Vec2 along,
                        bool hot) {
    const Color fill = hot ? theme.color(ColorRole::SelectedLine) : handle.color.in(theme);
    const Color edge = theme.color(ColorRole::Surface);
    const float r = hot ? 6.0f : 5.0f;
    switch (handle.look) {
        case HandleLook::Dot:
            into.circle_filled(at, r + 1.5f, edge);
            into.circle_filled(at, r, fill);
            break;
        case HandleLook::Square:
            into.rect_filled({at.x - r - 1.0f, at.y - r - 1.0f}, {at.x + r + 1.0f, at.y + r + 1.0f}, edge);
            into.rect_filled({at.x - r + 0.5f, at.y - r + 0.5f}, {at.x + r - 0.5f, at.y + r - 0.5f}, fill);
            break;
        case HandleLook::Diamond: {
            const float big = r + 3.0f, small = r + 1.0f;
            into.quad_filled({at.x, at.y - big}, {at.x + big, at.y}, {at.x, at.y + big}, {at.x - big, at.y}, edge);
            into.quad_filled({at.x, at.y - small}, {at.x + small, at.y}, {at.x, at.y + small}, {at.x - small, at.y},
                             fill);
            break;
        }
        case HandleLook::Arrow: {
            Vec2 d = normalize(along);
            if (length_sq(d) < 0.5f) d = {0.0f, -1.0f};
            const Vec2 side{-d.y, d.x};
            const auto corner = [&](float ahead, float across) { return at + d * ahead + side * across; };
            into.triangle_filled(corner(r + 5.0f, 0.0f), corner(-r - 1.0f, r + 2.0f), corner(-r - 1.0f, -r - 2.0f),
                                 edge);
            into.triangle_filled(corner(r + 3.0f, 0.0f), corner(-r, r + 0.5f), corner(-r, -r - 0.5f), fill);
            break;
        }
    }
}

}  // namespace fa::editor
