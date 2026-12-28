// M110 P0: the Spline and SplineFollower components (reflection, scene save and load, spline_problems) and the spline maths
// (fa/scene/spline.h): lengths, sampling, Bezier handles, corners, frames, closed loops, 2D, the nearest point, degenerate input and
// determinism.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline.h"
#include "fa/scene/state_hash.h"

using namespace fa;

namespace {

SplineCurve curve_of(const char* points, bool closed = false, SplineSpace space = SplineSpace::Space3D,
                     Vec3 up = {0, 1, 0}) {
    return build_spline_curve(spline_points_from_json(Json::parse(points), 4.0f), closed, space, up);
}

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }
bool finite(const SplineSample& s) {
    return finite(s.position) && finite(s.tangent) && finite(s.up) && finite(s.right) && std::isfinite(s.roll) &&
           std::isfinite(s.width) && std::isfinite(s.distance);
}
float dist3(Vec3 a, Vec3 b) { return length(a - b); }

std::string problem_text(const std::vector<WorldProblem>& issues) {
    std::string text;
    for (const WorldProblem& p : issues)
        text += std::string(p.error ? "error " : "warning ") + p.pointer + ": " + p.message + " | " + p.hint + "\n";
    return text;
}
bool has(const std::string& text, const char* needle) { return text.find(needle) != std::string::npos; }

// A circle of radius r as four Bezier points (handle length 0.5523 r): its length is 2 pi r within 0.03 %.
const char* kCircle10 = R"([
  {"position":[10,0,0],  "mode":"bezier","tangentIn":[0,-5.523,0], "tangentOut":[0,5.523,0]},
  {"position":[0,10,0],  "mode":"bezier","tangentIn":[5.523,0,0],  "tangentOut":[-5.523,0,0]},
  {"position":[-10,0,0], "mode":"bezier","tangentIn":[0,5.523,0],  "tangentOut":[0,-5.523,0]},
  {"position":[0,-10,0], "mode":"bezier","tangentIn":[-5.523,0,0], "tangentOut":[5.523,0,0]}])";

}  // namespace

TEST_CASE("spline: Spline and SplineFollower are reflected with a doc string on every field") {
    ensure_builtin_components();
    const std::vector<std::pair<const char*, std::vector<std::string>>> expected = {
        {"Spline", {"points", "closed", "space", "width", "up"}},
        {"SplineFollower",
         {"spline", "speed", "mode", "orient", "offset", "startDistance", "playing", "distance", "direction"}}};
    for (const auto& [type, names] : expected) {
        const TypeInfo* t = TypeRegistry::global().find(type);
        REQUIRE_MESSAGE(t != nullptr, type);
        CHECK_FALSE(t->doc.empty());
        for (const std::string& n : names) {
            const FieldInfo* f = nullptr;
            for (const FieldInfo& fi : t->fields)
                if (fi.name == n) f = &fi;
            REQUIRE_MESSAGE(f != nullptr, type, ".", n);
            CHECK_MESSAGE(!f->doc.empty(), type, ".", n);
        }
    }
    const TypeInfo* follower = TypeRegistry::global().find("SplineFollower");
    for (const FieldInfo& f : follower->fields) {
        if (f.name == "distance" || f.name == "direction")
            CHECK_FALSE(f.serialized);
        else
            CHECK(f.serialized);
    }
    CHECK(has(follower->doc, "Transform"));
    CHECK(has(follower->doc, "velocity"));
}

TEST_CASE("spline: components save and load unchanged, and the runtime fields are neither saved nor lost to the hash") {
    ensure_builtin_components();
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"road","components":{"Spline":{"closed":true,"space":"3d","width":6.5,"up":[0,0,1],
         "points":[{"position":[0,0,0],"roll":10,"width":8},
                   {"position":[10,0,0],"mode":"corner"},
                   {"position":[10,0,10],"mode":"bezier","tangentIn":[-2,0,0],"tangentOut":[2,0,0]}]}}},
      {"id":"cart","components":{"SplineFollower":{"spline":"road","speed":-3.5,"mode":"pingPong","orient":"tangentAndRoll",
         "offset":[1,2,3],"startDistance":4,"playing":false}}}]})");
    const LoadReport report = load_scene(w, scene, "spline.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    CHECK(report.messages.empty());

    const Entity road = w.find_by_id("road"), cart = w.find_by_id("cart");
    const Spline* sp = w.get<Spline>(road);
    REQUIRE(sp != nullptr);
    CHECK(sp->closed);
    CHECK(sp->width == 6.5f);
    CHECK(sp->up.z == 1.0f);
    REQUIRE(sp->points.size() == 3);
    CHECK(sp->points[2]["mode"] == "bezier");
    const SplineFollower* fo = w.get<SplineFollower>(cart);
    REQUIRE(fo != nullptr);
    CHECK(fo->spline == road);
    CHECK(fo->speed == -3.5f);
    CHECK(fo->mode == SplineFollowMode::PingPong);
    CHECK(fo->orient == SplineOrient::TangentAndRoll);
    CHECK(fo->offset.z == 3.0f);
    CHECK(fo->startDistance == 4.0f);
    CHECK_FALSE(fo->playing);
    CHECK(fo->distance == 0.0f);
    CHECK(fo->direction == 1);

    // save -> load -> save is the same file
    w.get<SplineFollower>(cart)->distance = 7.0f;  // runtime state: not saved
    const Json saved = save_scene(w);
    for (const Json& e : saved["entities"])
        if (e["id"] == "cart") CHECK_FALSE(e["components"]["SplineFollower"].contains("distance"));
    World w2;
    REQUIRE(load_scene(w2, saved, "spline2.scene.json").ok());
    CHECK(save_scene(w2) == saved);

    // the hash sees the runtime fields
    const std::uint64_t before = world_state_hash(w).hash;
    w.get<SplineFollower>(cart)->distance = 8.0f;
    CHECK(world_state_hash(w).hash != before);
    w.get<SplineFollower>(cart)->distance = 7.0f;
    w.get<SplineFollower>(cart)->direction = -1;
    CHECK(world_state_hash(w).hash != before);
}

TEST_CASE("spline: a bad spline in a scene file is reported with the pointer of the value") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"road","components":{"Spline":{"points":[
        {"position":[0,0,0]},
        {"position":[1,0,0],"mode":"smoth"},
        {"position":[2,0]},
        {"mod":"corner","position":[3,0,0]}]}}}]})");
    const LoadReport report = load_scene(w, scene, "bad.scene.json");
    std::string text;
    for (const LoadMessage& m : report.messages) text += m.pointer + ": " + m.message + " " + m.hint + "\n";
    INFO(text);
    CHECK_FALSE(report.ok());
    CHECK(has(text, "/Spline/points/1/mode"));
    CHECK(has(text, "smooth"));  // did you mean
    CHECK(has(text, "/Spline/points/3/mod"));
    CHECK(has(text, "mode"));
}

TEST_CASE("spline_problems: teaching messages with a JSON pointer") {
    CHECK(spline_problems(
              Json::parse(R"([{"position":[0,0,0]},{"position":[1,2,3],"roll":15,"width":2,"mode":"corner"}])"))
              .empty());
    CHECK(spline_problems(Json::parse(R"([])")).empty());

    SUBCASE("not a list") {
        const std::string t = problem_text(spline_problems(Json::parse(R"({"position":[0,0,0]})")));
        CHECK(has(t, "error /points:"));
        CHECK(has(t, "must be an array"));
    }
    SUBCASE("a point that is not an object, or has no position") {
        const std::string t = problem_text(spline_problems(Json::parse(R"([[0,0,0], {"mode":"corner"}])")));
        CHECK(has(t, "error /points/0:"));
        CHECK(has(t, "error /points/1/position:"));
        CHECK(has(t, "no \"position\""));
    }
    SUBCASE("wrong values") {
        const std::string t = problem_text(spline_problems(Json::parse(R"([
          {"position":[0,0,0]},
          {"position":[1,"x",0]},
          {"position":[0,0,0],"tangentOut":[1,2,3,4],"mode":"bezier"},
          {"position":[0,0,0],"roll":99999},
          {"position":[0,0,0],"width":-1},
          {"position":[1e9,0,0]}])")));
        CHECK(has(t, "error /points/1/position:"));
        CHECK(has(t, "error /points/2/tangentOut:"));
        CHECK(has(t, "error /points/3/roll:"));
        CHECK(has(t, "error /points/4/width:"));
        CHECK(has(t, "error /points/5/position:"));
    }
    SUBCASE("modes and keys: did you mean") {
        const std::string t = problem_text(spline_problems(Json::parse(R"([
          {"position":[0,0,0],"mode":"Corner "},
          {"position":[0,0,0],"mode":"bezeir"},
          {"position":[0,0,0],"mode":3},
          {"position":[0,0,0],"tangentOut":[1,0,0]},
          {"position":[0,0,0],"widht":3}])")));
        INFO(t);
        CHECK(has(t, "error /points/0/mode:"));
        CHECK(has(t, "error /points/1/mode:"));
        CHECK(has(t, "bezier"));
        CHECK(has(t, "error /points/2/mode:"));
        CHECK(has(t, "warning /points/3/tangentOut:"));
        CHECK(has(t, "warning /points/4/widht:"));
        CHECK(has(t, "width"));
    }
    SUBCASE("too many points") {
        Json many = Json::array();
        for (int i = 0; i < kSplineMaxPoints + 3; ++i) many.push_back(Json{{"position", Json::array({i, 0, 0})}});
        const std::string t = problem_text(spline_problems(many));
        CHECK(has(t, "error /points:"));
        CHECK(has(t, "1024"));
        CHECK(spline_points_from_json(many, 1.0f).size() == std::size_t(kSplineMaxPoints));
    }
    SUBCASE("what depends on other fields") {
        Spline s;
        s.closed = true;
        s.points = Json::parse(R"([{"position":[0,0,0]},{"position":[1,0,0]}])");
        s.up = {0, 0, 0};
        const std::string t = problem_text(spline_problems(s));
        CHECK(has(t, "warning /closed:"));
        CHECK(has(t, "warning /up:"));
    }
}

TEST_CASE("spline: points are read with their defaults and a wrong entry is skipped, never a crash") {
    const std::vector<SplinePoint> pts = spline_points_from_json(
        Json::parse(
            R"([{"position":[1,2]}, 5, {"mode":"corner"}, {"position":[0,0,0],"roll":"x","width":3,"mode":"?"}])"),
        7.0f);
    REQUIRE(pts.size() == 2);
    CHECK(pts[0].position.z == 0.0f);
    CHECK(pts[0].width == 7.0f);
    CHECK(pts[0].roll == 0.0f);
    CHECK(pts[0].mode == SplineMode::Smooth);
    CHECK(pts[1].width == 3.0f);
    CHECK(pts[1].roll == 0.0f);
    CHECK(pts[1].mode == SplineMode::Smooth);
    CHECK(spline_points_from_json(Json::parse("5"), 1.0f).empty());
}

TEST_CASE("spline: a straight line has exactly its length, and distances give positions") {
    const SplineCurve c = curve_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[10,0,0],"mode":"corner"},
                                       {"position":[10,0,10],"mode":"corner"}])");
    CHECK(spline_length(c) == doctest::Approx(20.0).epsilon(1e-9));
    CHECK(dist3(spline_sample(c, 5.0).position, {5, 0, 0}) < 1e-5f);
    CHECK(dist3(spline_sample(c, 15.0).position, {10, 0, 5}) < 1e-5f);
    CHECK(dist3(spline_sample(c, 15.0).tangent, {0, 0, 1}) < 1e-5f);
    CHECK(dist3(spline_sample(c, 3.0).tangent, {1, 0, 0}) < 1e-5f);
    // beyond the ends an open curve clamps
    CHECK(dist3(spline_sample(c, 100.0).position, {10, 0, 10}) < 1e-5f);
    CHECK(spline_sample(c, 100.0).distance == doctest::Approx(20.0));
    CHECK(dist3(spline_sample(c, -5.0).position, {0, 0, 0}) < 1e-5f);
    CHECK(spline_sample(c, -5.0).distance == 0.0);
    CHECK(dist3(spline_sample(c, std::nan("")).position, {0, 0, 0}) < 1e-5f);
    // smooth points on a straight line stay straight, and uneven spacing does not overshoot
    const SplineCurve s =
        curve_of(R"([{"position":[0,0,0]},{"position":[1,0,0]},{"position":[11,0,0]},{"position":[12,0,0]}])");
    CHECK(spline_length(s) == doctest::Approx(12.0).epsilon(1e-6));
    for (double d = 0; d <= 12.0; d += 0.37) {
        const SplineSample q = spline_sample(s, d);
        CHECK(std::fabs(q.position.y) < 1e-5f);
        CHECK(q.position.x >= -1e-4f);
        CHECK(q.position.x <= 12.0001f);
    }
}

TEST_CASE("spline: the length of a circle of Bezier spans, and its samples lie on the circle") {
    const SplineCurve c = curve_of(kCircle10, true);
    const double expected = 2.0 * 3.14159265358979 * 10.0;
    CHECK(spline_length(c) == doctest::Approx(expected).epsilon(5e-4));
    const double len = spline_length(c);
    for (int i = 0; i < 40; ++i) {
        const SplineSample q = spline_sample(c, len * double(i) / 40.0);
        CHECK(length(q.position) == doctest::Approx(10.0).epsilon(5e-4));
        // the tangent of a circle is perpendicular to the radius
        CHECK(std::fabs(dot(q.tangent, normalize(q.position))) < 5e-3f);
    }
    // a quarter of the way round is the second point
    CHECK(dist3(spline_sample(c, len / 4.0).position, {0, 10, 0}) < 0.02f);
    // a smooth closed curve through 8 points of a circle is close to the circle
    std::string pts = "[";
    for (int i = 0; i < 8; ++i) {
        const double a = 6.283185307179586 * i / 8.0;
        pts += std::string(i ? "," : "") + "{\"position\":[" + std::to_string(10.0 * std::cos(a)) + "," +
               std::to_string(10.0 * std::sin(a)) + ",0]}";
    }
    pts += "]";
    const SplineCurve smooth = curve_of(pts.c_str(), true);
    CHECK(spline_length(smooth) == doctest::Approx(expected).epsilon(5e-3));
}

TEST_CASE("spline: Bezier handles are honoured, corners are exactly straight, smooth points are continuous") {
    // an arch: both handles point up, so the middle of the curve is at (5, 7.5, 0)
    const SplineCurve arch = curve_of(R"([{"position":[0,0,0],"mode":"bezier","tangentOut":[0,10,0]},
                                          {"position":[10,0,0],"mode":"bezier","tangentIn":[0,10,0]}])");
    const SplineSample mid = spline_sample(arch, spline_length(arch) * 0.5);
    CHECK(dist3(mid.position, {5, 7.5f, 0}) < 1e-3f);
    CHECK(dist3(spline_sample(arch, 0.0).tangent, {0, 1, 0}) < 1e-5f);
    CHECK(dist3(spline_sample(arch, spline_length(arch)).tangent, {0, -1, 0}) < 1e-5f);
    const SplineBounds b = spline_bounds(arch);
    CHECK(b.max.y == doctest::Approx(7.5).epsilon(1e-6));
    CHECK(b.min.y == doctest::Approx(0.0).epsilon(1e-6));
    CHECK(b.min.x == doctest::Approx(0.0).epsilon(1e-6));
    CHECK(b.max.x == doctest::Approx(10.0).epsilon(1e-6));

    // corner: the segment between two corners is straight even next to smooth points
    const SplineCurve mixed = curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0],"mode":"corner"},
                                           {"position":[20,5,0],"mode":"corner"},{"position":[30,5,10]}])");
    const double d1 = 10.0 - 1e-9;  // the span between the two corners starts here
    const double spanLen = std::sqrt(125.0);
    for (int i = 0; i <= 10; ++i) {
        const SplineSample q = spline_sample(mixed, d1 + spanLen * i / 10.0);
        const float x = 10.0f + 10.0f * float(i) / 10.0f;
        CHECK(q.position.x == doctest::Approx(x).epsilon(1e-3));
        CHECK(q.position.y == doctest::Approx(5.0f * float(i) / 10.0f).epsilon(1e-3).scale(1.0));
        CHECK(std::fabs(q.position.z) < 1e-4f);
    }
    // a smooth point: the tangent is the same just before and just after
    const SplineCurve sm = curve_of(R"([{"position":[0,0,0]},{"position":[10,3,0]},{"position":[20,0,0]}])");
    const SplineSample before = spline_sample(sm, 10.5), after = spline_sample(sm, 10.5 + 1e-3);
    CHECK(dist3(before.tangent, after.tangent) < 1e-2f);
}

TEST_CASE("spline: the nearest point is the global minimum") {
    const SplineCurve line =
        curve_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[10,0,0],"mode":"corner"}])");
    const SplineNearest n = spline_nearest(line, {4, 3, 0});
    CHECK(n.distance == doctest::Approx(4.0).epsilon(1e-6));
    CHECK(dist3(n.position, {4, 0, 0}) < 1e-4f);
    CHECK(n.squaredDistance == doctest::Approx(9.0).epsilon(1e-6));
    CHECK(spline_nearest(line, {-5, 0, 0}).distance == 0.0);
    CHECK(spline_nearest(line, {50, 1, 0}).distance == doctest::Approx(10.0));

    // an S-curve whose branches come close: the answer matches a brute-force scan, for points all around it
    const SplineCurve s =
        curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0]},{"position":[10,8,0]},{"position":[0,8,0]},
                                       {"position":[0,16,0]},{"position":[10,16,3]}])");
    const std::vector<SplineSample> dense = spline_samples_uniform(s, 0.002);
    for (const Vec3 q : {Vec3{5, 4, 0}, Vec3{12, 4, 0}, Vec3{-3, 12, 1}, Vec3{5, 20, 0}, Vec3{5, 8, 0}, Vec3{10, 4, 0},
                         Vec3{1, 1, 1}}) {
        double brute = 1e30;
        for (const SplineSample& d : dense) brute = std::min(brute, double(length_sq(d.position - q)));
        const SplineNearest r = spline_nearest(s, q);
        INFO("query " << q.x << " " << q.y << " " << q.z);
        CHECK(r.squaredDistance <= brute + 1e-4);  // the samples are floats
        CHECK(r.squaredDistance >= brute - 1e-3);
        CHECK(length_sq(r.position - q) == doctest::Approx(r.squaredDistance).epsilon(1e-4).scale(1.0));
        // the distance names the same place
        CHECK(dist3(spline_sample(s, r.distance).position, r.position) < 1e-3f);
    }
    // the same query twice gives the same answer
    const SplineNearest a = spline_nearest(s, {5, 4, 0}), b = spline_nearest(s, {5, 4, 0});
    CHECK(a.distance == b.distance);
    CHECK(a.position == b.position);
    CHECK(a.squaredDistance == b.squaredDistance);
}

TEST_CASE("spline: the frame does not flip on a helix or in a vertical loop, and stays perpendicular and unit") {
    auto check_frames = [](const SplineCurve& c, double step, float minDot) {
        const std::vector<SplineSample> samples = spline_samples_uniform(c, step);
        REQUIRE(samples.size() > 10);
        for (std::size_t i = 0; i < samples.size(); ++i) {
            const SplineSample& q = samples[i];
            REQUIRE(finite(q));
            CHECK(length(q.tangent) == doctest::Approx(1.0).epsilon(1e-4));
            CHECK(length(q.up) == doctest::Approx(1.0).epsilon(1e-4));
            CHECK(length(q.right) == doctest::Approx(1.0).epsilon(1e-4));
            CHECK(std::fabs(dot(q.tangent, q.up)) < 1e-3f);
            CHECK(std::fabs(dot(q.right, q.up)) < 1e-3f);
            if (i > 0) CHECK(dot(q.up, samples[i - 1].up) > minDot);
        }
    };
    std::string helix = "[";
    for (int i = 0; i <= 64; ++i) {
        const double a = 6.283185307179586 * i / 16.0;  // 4 turns, 16 points a turn
        helix += std::string(i ? "," : "") + "{\"position\":[" + std::to_string(5.0 * std::cos(a)) + "," +
                 std::to_string(5.0 * std::sin(a)) + "," + std::to_string(0.4 * a) + "]}";
    }
    helix += "]";
    check_frames(curve_of(helix.c_str()), 0.1, 0.999f);
    // the same helix turned so its axis is the up direction of the reference (the start frame has to pick another reference)
    std::string vertical = "[";
    for (int i = 0; i <= 64; ++i) {
        const double a = 6.283185307179586 * i / 16.0;
        vertical += std::string(i ? "," : "") + "{\"position\":[" + std::to_string(5.0 * std::cos(a)) + "," +
                    std::to_string(0.4 * a) + "," + std::to_string(5.0 * std::sin(a)) + "]}";
    }
    vertical += "]";
    check_frames(curve_of(vertical.c_str()), 0.1, 0.999f);
    // a vertical loop (1.5 turns in the XY plane): the up vector turns with the curve, smoothly
    std::string loop = "[";
    for (int i = 0; i <= 24; ++i) {
        const double a = 6.283185307179586 * i / 16.0 - 1.5707963267948966;
        loop += std::string(i ? "," : "") + "{\"position\":[" + std::to_string(5.0 * std::cos(a)) + "," +
                std::to_string(5.0 * std::sin(a)) + ",0]}";
    }
    loop += "]";
    check_frames(curve_of(loop.c_str(), false, SplineSpace::Space3D, {0, 0, 1}), 0.1, 0.999f);
    // a straight road going up the reference up direction: a frame is picked, nothing is NaN
    const SplineCurve up = curve_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[0,10,0],"mode":"corner"}])");
    const SplineSample q = spline_sample(up, 5.0);
    CHECK(finite(q));
    CHECK(std::fabs(dot(q.tangent, q.up)) < 1e-5f);
}

TEST_CASE("spline: the road stays level on a hill and roll banks it") {
    const SplineCurve hill =
        curve_of(R"([{"position":[0,0,0]},{"position":[10,2,0]},{"position":[20,6,0]},{"position":[30,6,0]}])");
    for (double d = 0; d < spline_length(hill); d += 1.0) {
        const SplineSample q = spline_sample(hill, d);
        CHECK(std::fabs(q.right.y) < 1e-4f);  // no roll: the right vector is level
        CHECK(q.up.y > 0.5f);
    }
    // roll from 0 to 90 degrees along +X: at the end up has turned towards `right` (+Z)
    const SplineCurve c =
        curve_of(R"([{"position":[0,0,0],"mode":"corner","roll":0},{"position":[10,0,0],"mode":"corner","roll":90}])");
    const SplineSample start = spline_sample(c, 0.0), mid = spline_sample(c, 5.0), end = spline_sample(c, 10.0);
    CHECK(start.roll == 0.0f);
    CHECK(mid.roll == doctest::Approx(45.0f));
    CHECK(end.roll == doctest::Approx(90.0f));
    CHECK(dist3(start.up, {0, 1, 0}) < 1e-5f);
    CHECK(dist3(start.right, {0, 0, 1}) < 1e-5f);
    CHECK(dist3(end.up, {0, 0, 1}) < 1e-4f);
    CHECK(dist3(end.right, {0, -1, 0}) < 1e-4f);
    CHECK(mid.up.y == doctest::Approx(0.7071f).epsilon(1e-3));
    // width: the spline's default, or the point's own, interpolated in distance
    const SplineCurve w =
        curve_of(R"([{"position":[0,0,0],"mode":"corner","width":2},{"position":[10,0,0],"mode":"corner"}])");
    CHECK(spline_sample(w, 0.0).width == doctest::Approx(2.0f));
    CHECK(spline_sample(w, 5.0).width == doctest::Approx(3.0f));
    CHECK(spline_sample(w, 10.0).width == doctest::Approx(4.0f));
}

TEST_CASE("spline: a closed loop wraps its distances and its frame meets at the seam") {
    const SplineCurve sq = curve_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[10,0,0],"mode":"corner"},
                                        {"position":[10,0,10],"mode":"corner"},{"position":[0,0,10],"mode":"corner"}])",
                                    true);
    CHECK(spline_length(sq) == doctest::Approx(40.0));
    CHECK(dist3(spline_sample(sq, 45.0).position, spline_sample(sq, 5.0).position) < 1e-4f);
    CHECK(dist3(spline_sample(sq, -5.0).position, spline_sample(sq, 35.0).position) < 1e-4f);
    CHECK(dist3(spline_sample(sq, 85.0).position, {5, 0, 0}) < 1e-4f);
    CHECK(spline_sample(sq, 45.0).distance == doctest::Approx(5.0));
    CHECK(dist3(spline_sample(sq, 35.0).position, {0, 0, 5}) < 1e-4f);
    // the last piece joins the first
    CHECK(dist3(spline_sample(sq, 39.999).position, {0, 0, 0}) < 1e-2f);
    // a twisted, tilted loop: the frame at the end of the loop equals the one at the start (the residual twist is spread out)
    const SplineCurve tilt =
        curve_of(R"([{"position":[0,0,0]},{"position":[8,3,1]},{"position":[10,6,9]},{"position":[2,2,12]},
                                          {"position":[-4,5,6]}])",
                 true, SplineSpace::Space3D, {0.3f, 1, 0.1f});
    const double len = spline_length(tilt);
    const SplineSample a = spline_sample(tilt, 1e-6), b = spline_sample(tilt, len - 1e-6);
    CHECK(dist3(a.position, b.position) < 1e-3f);
    CHECK(dot(a.up, b.up) > 0.9999f);
    CHECK(dot(a.tangent, b.tangent) > 0.9999f);
    // and it is smooth all along (no jump bigger than the turn of the curve)
    const std::vector<SplineSample> all = spline_samples_uniform(tilt, 0.05);
    for (std::size_t i = 1; i < all.size(); ++i) CHECK(dot(all[i].up, all[i - 1].up) > 0.99f);
    // the seam sample is not repeated by the uniform sampling of a closed curve
    CHECK(spline_samples_uniform(sq, 10.0).size() == 4);
    CHECK(spline_samples_uniform(sq, 15.0).size() == 3);
}

TEST_CASE("spline: uniform samples include the end of an open curve and are bounded") {
    const SplineCurve c = curve_of(R"([{"position":[0,0,0],"mode":"corner"},{"position":[10,0,0],"mode":"corner"}])");
    const std::vector<SplineSample> s = spline_samples_uniform(c, 3.0);
    REQUIRE(s.size() == 5);
    CHECK(s[1].distance == doctest::Approx(3.0));
    CHECK(s[4].distance == doctest::Approx(10.0));
    CHECK(spline_samples_uniform(c, 2.5).size() == 5);  // 0, 2.5, 5, 7.5, 10: the end is not repeated
    CHECK(spline_samples_uniform(c, 0.0).empty());
    CHECK(spline_samples_uniform(c, -1.0).empty());
    CHECK(spline_samples_uniform(c, std::nan("")).empty());
    const std::vector<SplineSample> tiny = spline_samples_uniform(c, 1e-9);
    CHECK(tiny.size() <= std::size_t(kSplineMaxSamples));
    CHECK(tiny.size() > 1000);
    CHECK(tiny.back().distance == doctest::Approx(10.0));
}

TEST_CASE("spline: a 2D curve stays in the XY plane") {
    const SplineCurve c =
        curve_of(R"([{"position":[0,0,5]},{"position":[10,4,-7]},{"position":[20,0,9]},{"position":[30,5,3]}])", false,
                 SplineSpace::Space2D);
    CHECK(c.twoD);
    for (const SplineSample& q : spline_samples_uniform(c, 0.5)) {
        REQUIRE(finite(q));
        CHECK(q.position.z == 0.0f);
        CHECK(q.tangent.z == 0.0f);
        CHECK(q.up.z == 1.0f);
        CHECK(q.right.z == 0.0f);
        CHECK(length(q.right) == doctest::Approx(1.0).epsilon(1e-4));
        CHECK(dot(q.right, q.tangent) == doctest::Approx(0.0).scale(1.0).epsilon(1e-4));
    }
    // the right of a line along +X is -Y
    const SplineCurve line = curve_of(R"([{"position":[0,0,3],"mode":"corner"},{"position":[10,0,3],"mode":"corner"}])",
                                      false, SplineSpace::Space2D);
    CHECK(dist3(spline_sample(line, 5.0).right, {0, -1, 0}) < 1e-5f);
    CHECK(spline_length(line) == doctest::Approx(10.0));
    // the query point's z does not count
    const SplineNearest n = spline_nearest(line, {5, 2, 100});
    CHECK(n.squaredDistance == doctest::Approx(4.0));
    CHECK(n.position.z == 0.0f);
    CHECK(spline_bounds(line).max.z == 0.0f);
}

TEST_CASE("spline: degenerate curves give defined results, never NaN") {
    // no points
    const SplineCurve none = curve_of("[]");
    CHECK(spline_length(none) == 0.0);
    const SplineSample s0 = spline_sample(none, 3.0);
    CHECK(finite(s0));
    CHECK(s0.position == Vec3{});
    CHECK(s0.distance == 0.0);
    CHECK(dist3(s0.tangent, {1, 0, 0}) < 1e-6f);
    CHECK(dist3(s0.up, {0, 1, 0}) < 1e-6f);
    const SplineNearest n0 = spline_nearest(none, {3, 4, 0});
    CHECK(n0.squaredDistance == doctest::Approx(25.0));
    CHECK(n0.distance == 0.0);
    CHECK(spline_samples_uniform(none, 1.0).size() == 1);
    CHECK(spline_bounds(none).max == Vec3{});

    // one point (closed or not)
    for (bool closed : {false, true}) {
        const SplineCurve one = curve_of(R"([{"position":[1,2,3],"width":9,"roll":20}])", closed);
        CHECK(spline_length(one) == 0.0);
        const SplineSample s1 = spline_sample(one, 5.0);
        CHECK(finite(s1));
        CHECK(s1.position == Vec3{1, 2, 3});
        CHECK(s1.width == 9.0f);
        CHECK(s1.roll == 20.0f);
        CHECK(std::fabs(dot(s1.tangent, s1.up)) < 1e-5f);
        CHECK(spline_nearest(one, {1, 2, 5}).squaredDistance == doctest::Approx(4.0));
        CHECK(spline_nearest(one, {1, 2, 5}).position == Vec3{1, 2, 3});
        CHECK(spline_bounds(one).min == Vec3{1, 2, 3});
        CHECK(spline_samples_uniform(one, 1.0).size() == 1);
    }

    // coincident points, a zero-length span in the middle, everything in one place
    const SplineCurve dup =
        curve_of(R"([{"position":[0,0,0]},{"position":[5,0,0]},{"position":[5,0,0]},{"position":[10,0,0]}])");
    CHECK(spline_length(dup) == doctest::Approx(10.0).epsilon(1e-3));
    for (double d = -1; d < 12; d += 0.5) CHECK(finite(spline_sample(dup, d)));
    const SplineCurve same = curve_of(R"([{"position":[2,2,2]},{"position":[2,2,2]},{"position":[2,2,2]}])");
    CHECK(spline_length(same) == 0.0);
    for (double d : {-1.0, 0.0, 1.0}) {
        const SplineSample q = spline_sample(same, d);
        CHECK(finite(q));
        CHECK(q.position == Vec3{2, 2, 2});
    }
    CHECK(spline_nearest(same, {2, 2, 4}).squaredDistance == doctest::Approx(4.0));
    CHECK(finite(spline_sample(curve_of(R"([{"position":[2,2,2]},{"position":[2,2,2]}])", true), 0.5)));
    CHECK(spline_bounds(same).max == Vec3{2, 2, 2});
    // huge and infinite distances
    const SplineCurve c = curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0]}])");
    CHECK(finite(spline_sample(c, 1e300)));
    CHECK(finite(spline_sample(c, -INFINITY)));
    CHECK(spline_sample(c, INFINITY).distance == doctest::Approx(10.0));
    const SplineCurve loop = curve_of(kCircle10, true);
    CHECK(finite(spline_sample(loop, 1e300)));
    CHECK(finite(spline_sample(loop, INFINITY)));
    // a zero reference up
    CHECK(finite(spline_sample(
        curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0]}])", false, SplineSpace::Space3D, {0, 0, 0}), 3.0)));
}

TEST_CASE("spline: the same input gives bit-identical curves and samples") {
    const char* pts =
        R"([{"position":[0,0,0],"roll":5},{"position":[8,3,1],"mode":"bezier","tangentIn":[-2,0,0],"tangentOut":[2,1,0]},
                          {"position":[10,6,9],"width":2},{"position":[2,2,12],"mode":"corner"},{"position":[-4,5,6]}])";
    const SplineCurve a = curve_of(pts, true), b = curve_of(pts, true);
    REQUIRE(a.table.size() == b.table.size());
    CHECK(std::memcmp(&a.length, &b.length, sizeof(double)) == 0);
    for (std::size_t i = 0; i < a.table.size(); ++i) {
        CHECK(std::memcmp(&a.table[i].dist, &b.table[i].dist, sizeof(double)) == 0);
        CHECK(std::memcmp(a.table[i].pos, b.table[i].pos, sizeof a.table[i].pos) == 0);
        CHECK(a.table[i].up == b.table[i].up);
        CHECK(a.table[i].tangent == b.table[i].tangent);
    }
    const std::vector<SplineSample> sa = spline_samples_uniform(a, 0.31), sb = spline_samples_uniform(b, 0.31);
    REQUIRE(sa.size() == sb.size());
    CHECK(std::memcmp(sa.data(), sb.data(), sa.size() * sizeof(SplineSample)) == 0);
    // through the component too
    Spline comp;
    comp.points = Json::parse(pts);
    comp.closed = true;
    const SplineCurve c = build_spline_curve(comp);
    CHECK(c.length == a.length);
    CHECK(c.table.size() == a.table.size());
}

namespace {

// A deterministic stream of numbers in [0, 1) (no rand(): the test must give the same points everywhere).
struct Lcg {
    std::uint64_t s = 0x9e3779b97f4a7c15ull;
    double next() {
        s = s * 6364136223846793005ull + 1442695040888963407ull;
        return double(s >> 11) / double(1ull << 53);
    }
};

std::string wiggly_points(int n) {
    Lcg r;
    std::string out = "[";
    for (int i = 0; i < n; ++i) {
        if (i) out += ",";
        out += "{\"position\":[" + std::to_string(i * 3.0 + r.next() * 4.0) + "," + std::to_string(r.next() * 20.0) +
               "," + std::to_string(r.next() * 30.0 - 15.0) + "]}";
    }
    return out + "]";
}

void fnv(std::uint64_t& h, const void* data, std::size_t n) {
    const unsigned char* b = static_cast<const unsigned char*>(data);
    for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
}

}  // namespace

TEST_CASE(
    "spline_nearest: the box tree gives what a scan of the whole table gives, also in a window and on closed curves") {
    for (bool closed : {false, true}) {
        const SplineCurve c = curve_of(wiggly_points(40).c_str(), closed);
        REQUIRE(c.table.size() > 1000);
        CHECK_FALSE(c.boxes.empty());
        Lcg r;
        for (int i = 0; i < 400; ++i) {
            const Vec3 q{float(r.next() * 140.0 - 10.0), float(r.next() * 40.0 - 10.0), float(r.next() * 60.0 - 30.0)};
            const SplineNearest a = spline_nearest(c, q);
            const SplineNearest b = spline_nearest_scan(c, q, 0.0, c.length);
            CHECK(a.distance == b.distance);
            CHECK(a.squaredDistance == b.squaredDistance);
            CHECK(a.position == b.position);
            // a window
            const double d0 = r.next() * c.length, d1 = r.next() * c.length;
            const SplineNearest w = spline_nearest(c, q, d0, d1);
            const SplineNearest ws = spline_nearest_scan(c, q, d0, d1);
            CHECK(w.distance == ws.distance);
            CHECK(w.squaredDistance == ws.squaredDistance);
            CHECK(w.distance >= std::min(d0, d1) - 1e-9);
            CHECK(w.distance <= std::max(d0, d1) + 1e-9);
            CHECK(w.squaredDistance >= a.squaredDistance - 1e-9);
        }
    }
    // a window of one point, and NaN ends
    const SplineCurve line = curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0]}])");
    CHECK(spline_nearest(line, {9, 1, 0}, 2.0, 2.0).distance == doctest::Approx(2.0));
    CHECK(spline_nearest(line, {9, 1, 0}, 0.0, 4.0).distance == doctest::Approx(4.0));
    CHECK(spline_nearest(line, {9, 1, 0}, 5.0, 0.0).distance == doctest::Approx(5.0));  // swapped
    CHECK(spline_nearest(line, {9, 1, 0}, std::nan(""), std::nan("")).distance == doctest::Approx(9.0));
}

TEST_CASE("spline_nearest: a million queries on a 1024-point spline (timing is printed, never asserted)") {
    const SplineCurve c = curve_of(wiggly_points(1024).c_str());
    REQUIRE(c.table.size() > 100000);
    Lcg r;
    const auto t0 = std::chrono::steady_clock::now();
    double sink = 0.0;
#ifdef NDEBUG
    const int n = 1000000;
#else
    const int n = 100000;  // an unoptimized build (MSVC /Od on a small VM) takes tens of seconds for a million
#endif
    for (int i = 0; i < n; ++i) {
        const Vec3 q{float(r.next() * 3000.0), float(r.next() * 40.0 - 10.0), float(r.next() * 60.0 - 30.0)};
        sink += spline_nearest(c, q).squaredDistance;
    }
    const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    std::printf("spline_nearest: %d queries on %zu table entries took %.0f ms (%.2f us each)\n", n, c.table.size(), ms,
                ms * 1000.0 / n);
    CHECK(sink > 0.0);
}

TEST_CASE("spline: a sample moved by a matrix, and the world helper") {
    const SplineCurve c = curve_of(R"([{"position":[0,0,0]},{"position":[10,0,0]}])");
    const Mat4 m = Mat4::translate({1, 2, 3}) * Mat4::rotate_y_deg(90.0f) * Mat4::scale({2, 2, 2});
    const SplineSample local = spline_sample(c, 4.0);
    const SplineSample w = spline_sample_world(c, m, 4.0);
    CHECK(w.position.x == doctest::Approx(1.0f).epsilon(1e-4));
    CHECK(w.position.z == doctest::Approx(3.0f - 8.0f).epsilon(1e-4));  // +X turned 90 degrees about Y points to -Z
    CHECK(length(w.tangent) == doctest::Approx(1.0f));
    CHECK(length(w.up) == doctest::Approx(1.0f));
    CHECK(length(w.right) == doctest::Approx(1.0f));
    CHECK(w.tangent.z == doctest::Approx(-1.0f).epsilon(1e-4));
    CHECK(w.distance == local.distance);
    CHECK(w.width == local.width);
}

TEST_CASE("spline: the length of a long tight span is within 1e-5 of the true one (the pieces follow the turning)") {
    // a half circle of radius 80 m in one span: 250 m with a tight curvature
    const SplineCurve c = curve_of(
        R"([{"position":[0,0,0],"mode":"bezier","tangentOut":[0,106.67,0]},{"position":[160,0,0],"mode":"bezier","tangentIn":[0,106.67,0]}])");
    REQUIRE(c.spans.size() == 1);
    const SplineSpan& sp = c.spans[0];
    double ref = 0.0, px = sp.p0[0], py = sp.p0[1], pz = sp.p0[2];
    const int steps = 400000;
    for (int i = 1; i <= steps; ++i) {
        const double t = double(i) / steps, u = 1.0 - t;
        const double b0 = u * u * u, b1 = 3 * u * u * t, b2 = 3 * u * t * t, b3 = t * t * t;
        const double x = sp.p0[0] * b0 + sp.c1[0] * b1 + sp.c2[0] * b2 + sp.p3[0] * b3;
        const double y = sp.p0[1] * b0 + sp.c1[1] * b1 + sp.c2[1] * b2 + sp.p3[1] * b3;
        const double z = sp.p0[2] * b0 + sp.c1[2] * b1 + sp.c2[2] * b2 + sp.p3[2] * b3;
        ref += std::sqrt((x - px) * (x - px) + (y - py) * (y - py) + (z - pz) * (z - pz));
        px = x, py = y, pz = z;
    }
    CHECK(ref > 200.0);
    CHECK(std::fabs(c.length - ref) / ref < 1e-5);
    CHECK(c.table.size() <= 257);
}

TEST_CASE(
    "spline: cross-machine golden hash of a fixed curve (a different hash means the maths diverged on this compiler)") {
    const SplineCurve c = curve_of(
        R"([{"position":[0,0,0],"roll":5},{"position":[8,3,1],"mode":"bezier","tangentIn":[-2,0,0],"tangentOut":[2,1,0]},
            {"position":[10,6,9],"width":2},{"position":[2,2,12],"mode":"corner"},{"position":[-4,5,6]}])",
        true);
    std::uint64_t h = 1469598103934665603ull;  // FNV-1a over the bytes
    fnv(h, &c.length, sizeof c.length);
    for (const SplineTableEntry& e : c.table) {
        fnv(h, &e.dist, sizeof e.dist);
        fnv(h, e.pos, sizeof e.pos);
        fnv(h, &e.tangent, sizeof e.tangent);
        fnv(h, &e.up, sizeof e.up);
    }
    for (const SplineSample& s : spline_samples_uniform(c, 0.37)) {
        fnv(h, &s.position, sizeof s.position);
        fnv(h, &s.tangent, sizeof s.tangent);
        fnv(h, &s.up, sizeof s.up);
        fnv(h, &s.right, sizeof s.right);
        fnv(h, &s.roll, sizeof s.roll);
        fnv(h, &s.width, sizeof s.width);
        fnv(h, &s.distance, sizeof s.distance);
    }
    const SplineNearest n = spline_nearest(c, {3, 3, 3});
    fnv(h, &n.distance, sizeof n.distance);
    fnv(h, &n.squaredDistance, sizeof n.squaredDistance);
    std::printf("spline golden hash: 0x%016llx\n", static_cast<unsigned long long>(h));
    CHECK(h == 0x5a425f36a204f78aull);
}

TEST_CASE("spline: the biggest curve (1024 points of 64 m) takes about 23 MB, the figure the docs give") {
    std::vector<SplinePoint> pts;
    for (int i = 0; i < kSplineMaxPoints; ++i) {
        SplinePoint p;
        p.position = {float(i) * 64.0f, 0.0f, 0.0f};
        p.mode = SplineMode::Corner;
        pts.push_back(p);
    }
    const SplineCurve c = build_spline_curve(pts, false, SplineSpace::Space3D, Vec3{0, 1, 0});
    REQUIRE(c.pointCount == std::size_t(kSplineMaxPoints));
    // the same sum as SplineRuntime::curve_bytes (a vector's capacity, which is its size here: the table is resized once)
    const std::size_t bytes = sizeof(SplineCurve) + c.points.capacity() * sizeof(SplinePoint) +
                              c.spans.capacity() * sizeof(SplineSpan) + c.table.capacity() * sizeof(SplineTableEntry) +
                              c.boxes.capacity() * sizeof(SplineBox);
    MESSAGE("table ", c.table.size(), " entries, boxes ", c.boxes.size(), ", total ", bytes, " bytes");
    CHECK(c.table.size() <= std::size_t(kSplineMaxPoints) * 256 + 1);
    CHECK(bytes > 22000000u);
    CHECK(bytes < 24000000u);
}

TEST_CASE("spline: a preview curve has the full curve's spans and points, about its length, and answers nearest") {
    Spline s;
    s.points = Json::parse(R"([{"position":[0,0,0]},{"position":[10,3,2],"roll":20,"width":2},{"position":[18,0,9]},
                              {"position":[25,5,4]}])");
    for (const bool closed : {false, true}) {
        s.closed = closed;
        const SplineCurve full = build_spline_curve(s), preview = build_spline_curve(s, SplineDetail::Preview);
        REQUIRE(preview.spans.size() == full.spans.size());
        for (std::size_t i = 0; i < full.spans.size(); ++i)
            for (int a = 0; a < 3; ++a) {
                CHECK(preview.spans[i].c1[a] == full.spans[i].c1[a]);
                CHECK(preview.spans[i].c2[a] == full.spans[i].c2[a]);
            }
        CHECK(preview.pointCount == full.pointCount);
        CHECK(preview.length == doctest::Approx(full.length).epsilon(0.001));
        CHECK(preview.table.size() < full.table.size() * 3 / 4);
        CHECK(preview.boxes.size() == 1);
        const Vec3 at{14.0f, 6.0f, 6.0f};
        CHECK(spline_nearest(preview, at).distance == doctest::Approx(spline_nearest(full, at).distance).epsilon(0.01));
        for (const SplineTableEntry& e : preview.table) {
            CHECK(length(e.up) == doctest::Approx(1.0f).epsilon(0.001));
            CHECK(std::fabs(dot(e.up, e.tangent)) < 0.001f);
        }
    }
}
