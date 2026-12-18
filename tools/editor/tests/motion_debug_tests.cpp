// The text rows and the paths of the motion matching debug view (motion_debug_model.h), from the JSON anim3d.motion_debug returns.
// No window or ImGui.
#include "doctest.h"
#include "motion_debug_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

Json ready_debug() {
    return Json::parse(R"({
        "entity": "hero", "position": [1, 0, 2], "database": "assets/hero.motiondb.json", "footLock": true, "ready": true,
        "steps": 40, "searches": 7, "jumps": 2, "rowsVisited": 120,
        "desired": {"velocity": [0, 0, 1.4], "facing": 90,
                    "trajectory": [{"t": 0.2, "local": [0, 0.28], "world": [1, 0, 2.28], "facing": 90},
                                   {"t": 0.4, "local": [0, 0.56], "world": [1, 0, 2.56], "facing": 90}]},
        "matched": {"trajectory": [{"t": 0.2, "local": [0, 0.3], "world": [1, 0, 2.3], "facing": 80},
                                   {"t": 0.4, "local": [0, 0.6], "world": [1, 0, 2.6], "facing": 70}]},
        "playing": {"row": 17, "clip": "assets/walk.anim.json", "clipIndex": 1, "frame": 12, "time": 0.4, "duration": 1.0,
                    "mirrored": true, "tags": ["walk"]},
        "recentJumps": [{"step": 10, "from": 3, "fromClip": "assets/idle.anim.json", "to": 17, "toClip": "assets/walk.anim.json",
                         "cost": 0.31, "stayCost": 0.52},
                        {"step": 30, "from": 17, "fromClip": "assets/walk.anim.json", "to": 5, "toClip": "assets/idle.anim.json",
                         "cost": 0.2}],
        "cost": {"trajectory": 0.2, "feet": 0.05, "hips": 0.01, "total": 0.26},
        "feet": [{"foot": "l", "contact": true, "pinned": true, "weight": 1.0, "target": [0, 0, 0]},
                 {"foot": "r", "contact": false, "pinned": false, "weight": 0.5, "target": [0, 0, 0]}]})");
}

}  // namespace

TEST_CASE("motion debug rows say what plays, the cost and the feet") {
    const std::vector<std::string> lines = motion_debug_lines(ready_debug());
    REQUIRE(lines.size() >= 6);
    CHECK(lines[0] == "hero: assets/hero.motiondb.json");
    CHECK(lines[1].find("Playing walk.anim.json (mirrored)") == 0);
    CHECK(lines[1].find("row 17") != std::string::npos);
    bool cost = false, feet = false;
    for (const std::string& l : lines) {
        if (l.find("Cost 0.260 = trajectory 0.200 + feet 0.050 + hips 0.010") == 0) cost = true;
        if (l.find("Foot lock: left pinned; right free (letting go 50%);") == 0) feet = true;
    }
    CHECK(cost);
    CHECK(feet);
}

TEST_CASE("motion debug rows of a matcher that is not ready give the reason only") {
    Json d = Json::object({{"entity", "hero"}, {"database", "a.json"}, {"ready", false}, {"hint", "Press Play."}});
    std::vector<std::string> lines = motion_debug_lines(d);
    REQUIRE(lines.size() == 2);
    CHECK(lines[1] == "Press Play.");
    d["error"] = "no such file";
    lines = motion_debug_lines(d);
    CHECK(lines[1] == "The database does not load: no such file");
    CHECK(motion_debug_lines(Json::object()).size() == 2);  // a missing key never throws
}

TEST_CASE("motion debug jumps are listed newest first") {
    const std::vector<std::string> lines = motion_debug_jump_lines(ready_debug());
    REQUIRE(lines.size() == 2);
    CHECK(lines[0] == "step 30: walk.anim.json row 17 -> idle.anim.json row 5, cost 0.200");
    CHECK(lines[1] == "step 10: idle.anim.json row 3 -> walk.anim.json row 17, cost 0.310 (staying 0.520)");
    CHECK(motion_debug_jump_lines(Json::object()).empty());
}

TEST_CASE("motion debug paths start at the entity and follow the samples") {
    const MotionDebugPath want = motion_debug_path(ready_debug(), "desired");
    REQUIRE(want.points.size() == 3);
    CHECK(want.points[0].x == doctest::Approx(1.0f));
    CHECK(want.points[0].z == doctest::Approx(2.0f));
    CHECK(want.points[2].z == doctest::Approx(2.56f));
    CHECK(want.facing[1] == doctest::Approx(90.0f));
    const MotionDebugPath got = motion_debug_path(ready_debug(), "matched");
    REQUIRE(got.points.size() == 3);
    CHECK(got.points[1].z == doctest::Approx(2.3f));
    CHECK(motion_debug_path(Json::object(), "matched").points.empty());
    CHECK(motion_debug_path(ready_debug(), "nothing").points.empty());
}
