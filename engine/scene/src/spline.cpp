// Spline and SplineFollower: reflection (the doc strings are the documentation AIs read), the parsing of Spline.points and the validator
// the scene loader calls. The maths is in spline_curve.cpp; the data in fa/scene/spline.h.
#include "fa/scene/spline.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <string>

#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr std::array<const char*, 3> kModeNames = {"smooth", "bezier", "corner"};

// A vector of 2 or 3 finite numbers (z = 0 for 2) within the coordinate limit.
bool read_vec3(const Json& j, Vec3& out) {
    if (!j.is_array() || (j.size() != 2 && j.size() != 3)) return false;
    float v[3] = {0.0f, 0.0f, 0.0f};
    for (std::size_t i = 0; i < j.size(); ++i) {
        if (!j[i].is_number()) return false;
        const double d = j[i].get<double>();
        if (!std::isfinite(d) || std::fabs(d) > double(kSplineMaxCoordinate)) return false;
        v[i] = float(d);
    }
    out = {v[0], v[1], v[2]};
    return true;
}

bool read_mode(const Json& j, SplineMode& out) {
    if (!j.is_string()) return false;
    const std::string s = j.get<std::string>();
    for (std::size_t i = 0; i < kModeNames.size(); ++i)
        if (s == kModeNames[i]) {
            out = SplineMode(i);
            return true;
        }
    return false;
}

void problem(std::vector<WorldProblem>& out, bool error, std::string pointer, std::string message, std::string hint) {
    out.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
}

const std::vector<std::string>& point_keys() {
    static const std::vector<std::string> keys = {"position", "tangentIn", "tangentOut", "roll", "width", "mode"};
    return keys;
}

}  // namespace

std::vector<SplinePoint> spline_points_from_json(const Json& points, float defaultWidth) {
    std::vector<SplinePoint> out;
    if (!points.is_array()) return out;
    for (const Json& e : points) {
        if (out.size() >= std::size_t(kSplineMaxPoints)) break;
        if (!e.is_object()) continue;
        SplinePoint p;
        p.width = defaultWidth;
        auto it = e.find("position");
        if (it == e.end() || !read_vec3(*it, p.position)) continue;
        if (auto h = e.find("tangentIn"); h != e.end()) read_vec3(*h, p.tangentIn);
        if (auto h = e.find("tangentOut"); h != e.end()) read_vec3(*h, p.tangentOut);
        if (auto r = e.find("roll"); r != e.end() && r->is_number()) {
            const double d = r->get<double>();
            if (std::isfinite(d)) p.roll = float(std::clamp(d, -double(kSplineMaxRoll), double(kSplineMaxRoll)));
        }
        if (auto w = e.find("width"); w != e.end() && w->is_number()) {
            const double d = w->get<double>();
            if (std::isfinite(d)) p.width = float(std::clamp(d, 0.0, double(kSplineMaxWidth)));
        }
        if (auto m = e.find("mode"); m != e.end()) read_mode(*m, p.mode);
        out.push_back(p);
    }
    return out;
}

std::vector<WorldProblem> spline_problems(const Json& points) {
    std::vector<WorldProblem> out;
    if (!points.is_array()) {
        problem(out, true, "/points", "Spline.points must be an array of points, got " + describe_json_value(points),
                "Example: [{\"position\": [0, 0, 0]}, {\"position\": [10, 0, 5], \"mode\": \"corner\"}].");
        return out;
    }
    if (points.size() > std::size_t(kSplineMaxPoints))
        problem(out, true, "/points",
                std::format("Spline.points has {} points, but the most is {}; the rest are ignored", points.size(),
                            kSplineMaxPoints),
                "Use fewer points (a smooth curve needs far fewer than a polyline), or split the road or river into "
                "several "
                "Spline entities.");
    const std::vector<std::string> modes(kModeNames.begin(), kModeNames.end());
    for (std::size_t i = 0; i < points.size() && i < std::size_t(kSplineMaxPoints) + 8; ++i) {
        const std::string at = "/points/" + std::to_string(i);
        const std::string what = "Spline.points[" + std::to_string(i) + "]";
        const Json& e = points[i];
        if (!e.is_object()) {
            problem(
                out, true, at,
                what + " must be an object like {\"position\": [x, y, z]}, got " + describe_json_value(e),
                "Each point is {\"position\": [x, y, z]} plus optional \"mode\", \"roll\", \"width\", \"tangentIn\", "
                "\"tangentOut\".");
            continue;
        }
        for (auto it = e.begin(); it != e.end(); ++it)
            if (std::find(point_keys().begin(), point_keys().end(), it.key()) == point_keys().end())
                problem(out, false, at + "/" + it.key(),
                        what + " has an unknown key \"" + it.key() + "\", which is ignored",
                        did_you_mean(it.key(), point_keys()));
        Vec3 v;
        if (!e.contains("position")) {
            problem(out, true, at + "/position", what + " has no \"position\", so the point is ignored",
                    "Add \"position\": [x, y, z] (metres, in the entity's local space).");
        } else if (!read_vec3(e["position"], v)) {
            problem(out, true, at + "/position",
                    what + ".position must be [x, y, z] (or [x, y]) with finite numbers within +-10000000, got " +
                        describe_json_value(e["position"]),
                    "Write three numbers in metres, e.g. [12.5, 0, -3].");
        }
        for (const char* key : {"tangentIn", "tangentOut"})
            if (e.contains(key) && !read_vec3(e[key], v))
                problem(out, true, at + "/" + key,
                        what + "." + key +
                            " must be [x, y, z] (or [x, y]) with finite numbers within +-10000000, got " +
                            describe_json_value(e[key]),
                        "It is a handle offset from the point, in metres, e.g. [2, 0, 0].");
        if (e.contains("roll")) {
            const Json& r = e["roll"];
            if (!r.is_number() || std::fabs(r.get<double>()) > double(kSplineMaxRoll))
                problem(out, true, at + "/roll",
                        what + ".roll must be a number of degrees between -3600 and 3600, got " +
                            describe_json_value(r),
                        "Example: 15 tilts the frame by 15 degrees about the curve (a banked road).");
        }
        if (e.contains("width")) {
            const Json& w = e["width"];
            if (!w.is_number() || w.get<double>() < 0.0 || w.get<double>() > double(kSplineMaxWidth))
                problem(out, true, at + "/width",
                        what + ".width must be a number of metres between 0 and 10000, got " + describe_json_value(w),
                        "Leave it out to use Spline.width.");
        }
        SplineMode mode = SplineMode::Smooth;
        if (e.contains("mode")) {
            if (!read_mode(e["mode"], mode))
                problem(out, true, at + "/mode",
                        what + ".mode is " + describe_json_value(e["mode"]) + ", which is not a mode",
                        e["mode"].is_string() ? did_you_mean(e["mode"].get<std::string>(), modes)
                                              : "Use \"smooth\", \"bezier\" or \"corner\".");
        }
        if (mode != SplineMode::Bezier)
            for (const char* key : {"tangentIn", "tangentOut"})
                if (e.contains(key))
                    problem(out, false, at + "/" + key,
                            what + "." + key + " is ignored because its mode is \"" + kModeNames[std::size_t(mode)] +
                                "\"",
                            "Set \"mode\": \"bezier\" to use the handles, or remove them.");
    }
    return out;
}

std::vector<WorldProblem> spline_problems(const Spline& s) {
    std::vector<WorldProblem> out = spline_problems(s.points);
    if (s.points.is_array() && s.closed && s.points.size() < 3)
        problem(out, false, "/closed",
                "Spline.closed is set but there are " + std::to_string(s.points.size()) +
                    " points; a loop needs at least 3 to enclose anything",
                "Add points, or set closed to false.");
    if (!(length_sq(s.up) > 1e-12f) && s.space == SplineSpace::Space3D)
        problem(out, false, "/up", "Spline.up is a zero vector, so +Y is used",
                "Give a direction, e.g. [0, 1, 0] (the way is up for the frames of the curve).");
    return out;
}

void register_spline_components(TypeRegistry& r) {
    r.add<Spline>(
         "Spline",
         "A curve through points, in the entity's local space (so the entity's Transform moves, turns and scales the "
         "whole "
         "curve). The base of roads, rivers, fences, paths and moving platforms: a SplineFollower moves an entity "
         "along "
         "one, and the spline.* commands sample and edit it. `points` is a list of objects, only `position` is "
         "required: "
         "{\"position\": [x, y, z], \"mode\": \"smooth\", \"roll\": 0, \"width\": 4, \"tangentIn\": [0, 0, 0], "
         "\"tangentOut\": [0, 0, 0]}. A \"smooth\" point (the default) makes the curve pass through it as a gentle "
         "curve "
         "(centripetal Catmull-Rom: no loops or overshoot when the points are unevenly spaced); a \"corner\" point "
         "makes "
         "sharp angles, and between two corners the curve is an exactly straight segment; a \"bezier\" point uses its "
         "`tangentIn` and `tangentOut` as handle offsets from the position (the handles of a Bezier curve). `roll` is "
         "a "
         "number of degrees that tilts the frame about the curve (a banked road), `width` metres (default: the "
         "Spline's "
         "`width`), both interpolated linearly in distance between the points. At most 1024 points. A scene file with "
         "a "
         "wrong point is reported with the JSON pointer of the value (e.g. /points/3/mode). Deterministic: the maths "
         "uses no clock or random numbers.",
         "Scene")
        .field(
            "points", &Spline::points,
            "The points, in order: a list of objects {\"position\": [x, y, z] (metres, local space; [x, y] is z = 0), "
            "\"mode\": \"smooth\" | \"bezier\" | \"corner\" (default smooth), \"roll\": degrees (default 0), "
            "\"width\": metres (default the Spline's width), \"tangentIn\": [x, y, z], \"tangentOut\": [x, y, z] "
            "(bezier handle offsets from the position, default [0, 0, 0])}. At most 1024. Default: two points 10 m "
            "apart along +X. Change it with scene.set_component or entity.set, or in the editor; whoever caches the "
            "curve rebuilds it when World::entity_revision of the entity changes.")
        .elements("object")
        .field("closed", &Spline::closed,
               "true: the last point joins the first (a loop: a ring road, a lake shore). Needs at least 3 points to "
               "enclose anything. Default false.")
        .enum_field(
            "space", &Spline::space, {"3d", "2d"},
            "3d (default): the curve is in 3D. 2d: the z of every point is ignored and the curve stays in the XY "
            "plane (a 2D scene's road or path); the frame is then in the plane: `right` is the normal on the right of "
            "the travel direction, `up` is +Z, and roll does not apply.")
        .field("width", &Spline::width,
               "Metres: the width of a point that has no \"width\" of its own (a road's or river's width). Default 4.")
        .range(0, kSplineMaxWidth)
        .field(
            "up", &Spline::up,
            "3D only: the reference up of the curve's frames, in the entity's local space. The frame at the start is "
            "this "
            "direction made perpendicular to the curve, and it is carried along with minimal twisting, so a road stays "
            "level on the hills and a rail does not flip over loops. Default [0, 1, 0]; a zero vector means +Y.");

    r.add<SplineFollower>(
         "SplineFollower",
         "Moves its own entity along the curve of a Spline (another entity's `spline`), `speed` metres per second, "
         "until the end (`once`), round again (`loop`) or back and forth (`pingPong`). Every fixed step, before "
         "physics, it "
         "writes the entity's Transform: the position on the curve (with `offset` in the frame of the curve) and, with "
         "`orient`, the rotation that faces the tangent (and banks with the roll). The first step a follower runs it "
         "is put "
         "at `startDistance` (a teleport). With no spline (the `spline` entity is missing or has no Spline) it logs "
         "one "
         "warning and stays where it is. The spline's own Transform is applied, "
         "so a moved spline carries its followers' path with it. An entity with a kinematic RigidBody3D is moved "
         "through "
         "its `velocity` and `angularVelocity` (the velocity that reaches the next position in one step), not by "
         "teleporting it, so what stands on it is carried (a RigidBody2D that is kinematic likewise, in the plane); "
         "any other "
         "entity (a mesh, a camera, a light, a sprite) has its "
         "Transform written directly. `distance` and `direction` are the runtime state: they are not saved, but they "
         "are part of the state hash, so a replay or a lockstep game stays in sync. Deterministic: the same spline, "
         "speed and steps always give the same places.",
         "Scene")
        .field("spline", &SplineFollower::spline,
               "The entity with the Spline to follow (a different entity from this one: the follower moves, the spline "
               "stays).")
        .field("speed", &SplineFollower::speed,
               "Metres per second along the curve. Negative = backwards. Scripts change it to accelerate or stop. "
               "Default 5.")
        .range(-100000, 100000)
        .enum_field(
            "mode", &SplineFollower::mode, {"once", "loop", "pingPong"},
            "once (default): stop at the end of the curve and set `playing` to false (set it true again, with a new "
            "`distance` or a negative speed, to go on). loop: start again from the start (on a closed spline: go round "
            "and round; an open spline jumps back to its start). pingPong: turn back at each end, keeping the distance "
            "it went past the end.")
        .enum_field(
            "orient", &SplineFollower::orient, {"none", "tangent", "tangentAndRoll"},
            "none (default): the entity keeps its own rotation. tangent: it faces along the curve, with the frame's "
            "up (the frame stays level on hills, see Spline.up): its forward (-Z) points along the direction of travel "
            "and its +X to the right. tangentAndRoll: the same, banked by the roll of the points. On a 2d spline only "
            "the rotation about Z is written, so that the entity's +X axis points along the curve (roll does not "
            "apply).")
        .field(
            "offset", &SplineFollower::offset,
            "Metres, in the frame of the curve at the follower's place: x = to the right of the travel direction, y = "
            "up, z = along it. On a 2d spline y is ignored and the entity keeps its own z (its layer). Default [0, 0, "
            "0]: a "
            "rider on the line, a lane is [1.8, 0, 0].")
        .field("startDistance", &SplineFollower::startDistance,
               "Metres along the curve where the follower starts: it is `distance` on the first step the follower runs "
               "(a new entity, or a scene just loaded). Clamped to the length (wrapped on a closed spline). Default 0.")
        .range(0, 10000000)
        .field("playing", &SplineFollower::playing,
               "false: the follower stands still where it is (distance is kept); true (default) moves it.")
        .field("distance", &SplineFollower::distance,
               "Runtime: metres travelled along the curve now. Not saved: a follower starts from `startDistance`. "
               "Writing it "
               "moves the follower there on the next step (a jump: a kinematic body gets the speed that covers it).")
        .range(0, 10000000)
        .runtime_only()
        .field(
            "direction", &SplineFollower::direction,
            "Runtime: +1 or -1; the follower moves `speed` * `direction` metres per second along the curve, so -1 is "
            "the way back of a pingPong (a negative `speed` goes backwards on its own, and on the way back of a "
            "pingPong "
            "it goes forwards). Not saved.")
        .range(-1, 1)
        .runtime_only();
}

}  // namespace fa
