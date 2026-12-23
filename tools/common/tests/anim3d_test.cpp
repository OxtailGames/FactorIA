// anim3d.* and ik3d.*: 3D bone clips as project files (docs/ANIMATION.md, "3D bone clips"). The clip format, the generators, the retargeting and the
// solvers are tested in fa_scene (engine/scene/tests/test_anim3d.cpp); here: the commands, the files they write and read back, the filmstrip
// picture, and the teaching errors.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <format>
#include <set>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

// A person of height proportional to `k` (legs, arms and trunk all scale), the same layout as rig_test.cpp's.
std::string person(double k) {
    auto n = [&](double v) { return std::format("{:.4f}", v * k); };
    return "{\"format\":\"factoria.model/1\",\"nodes\":[" + std::string("{\"op\":\"box\",\"size\":[") + n(0.36) + "," +
           n(0.2) + "," + n(0.2) + "],\"position\":[0," + n(0.95) + ",0],\"part\":\"pelvis\"}," +
           "{\"op\":\"box\",\"size\":[" + n(0.4) + "," + n(0.5) + "," + n(0.22) + "],\"position\":[0," + n(1.3) +
           ",0],\"part\":\"torso\"}," + "{\"op\":\"box\",\"size\":[" + n(0.1) + "," + n(0.1) + "," + n(0.1) +
           "],\"position\":[0," + n(1.6) + ",0],\"part\":\"neck\"}," + "{\"op\":\"box\",\"size\":[" + n(0.22) + "," +
           n(0.25) + "," + n(0.22) + "],\"position\":[0," + n(1.77) + "," + n(0.02) + "],\"part\":\"head\"}," +
           "{\"op\":\"box\",\"size\":[" + n(0.7) + "," + n(0.1) + "," + n(0.1) + "],\"position\":[" + n(0.55) + "," +
           n(1.5) + ",0],\"part\":\"arm_l\"}," + "{\"op\":\"box\",\"size\":[" + n(0.7) + "," + n(0.1) + "," + n(0.1) +
           "],\"position\":[" + n(-0.55) + "," + n(1.5) + ",0],\"part\":\"arm_r\"}," + "{\"op\":\"box\",\"size\":[" +
           n(0.14) + "," + n(0.9) + "," + n(0.14) + "],\"position\":[" + n(0.11) + "," + n(0.45) +
           ",0],\"part\":\"leg_l\"}," + "{\"op\":\"box\",\"size\":[" + n(0.14) + "," + n(0.9) + "," + n(0.14) +
           "],\"position\":[" + n(-0.11) + "," + n(0.45) + ",0],\"part\":\"leg_r\"}]}";
}

const char* kHero = "assets/models/hero.rig.glb";
const char* kGiant = "assets/models/giant.rig.glb";

// A project with two baked humanoids of different size.
struct RigProject : AssetsProject {
    RigProject() {
        write_all(file("assets/models/hero.model.json"), person(1.0));
        write_all(file("assets/models/giant.model.json"), person(1.5));
        ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                          {"model", "assets/models/hero.model.json"},
                          {"template", "humanoid"}});
        ok("rig.create", {{"path", "assets/models/giant.rig.json"},
                          {"model", "assets/models/giant.model.json"},
                          {"template", "humanoid"}});
    }
    Json clip(const std::string& rel) const { return parse_json(read_all(file(rel)), rel).value(); }
    std::string error_text(const std::string& name, const Json& args) const {
        const CommandResult r = call(name, args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
};

bool contains(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("anim3d.generators lists every kind with parameters, and the commands refuse unknown arguments") {
    AssetsProject p;
    const Json r = p.ok("anim3d.generators", Json::object());
    std::set<std::string> kinds;
    for (const Json& g : r["generators"]) {
        kinds.insert(g["kind"].get<std::string>());
        CHECK_FALSE(g["doc"].get<std::string>().empty());
        CHECK(g["params"].size() >= 2);
    }
    CHECK(kinds == std::set<std::string>{"walk",        "run",     "trot",   "gallop", "idle",  "swing",
                                         "hit",         "jump",    "attack", "crouch", "death", "fall",
                                         "wave",        "climb",   "sit",    "turn",   "push",  "get_up_front",
                                         "get_up_back", "breathe", "flinch", "recoil", "lean"});
    const CommandResult bad = p.call("anim3d.generators", {{"kind", "walk"}});
    REQUIRE_FALSE(bad.ok);
    for (const char* cmd :
         {"anim3d.create",    "anim3d.info",      "anim3d.set_keys",     "anim3d.remove_track",  "anim3d.generate",
          "anim3d.retarget",  "anim3d.clean",     "anim3d.preview",      "ik3d.check",           "ik3d.solve",
          "anim3d.restore",   "anim3d.move_keys", "anim3d.remove_keys",  "anim3d.set_interp",    "anim3d.set_clip",
          "anim3d.add_event", "anim3d.set_event", "anim3d.remove_event", "anim3d.mirror_pose",   "ik3d.key",
          "anim3d.pose",      "anim3d.poses",     "anim3d.motion_db",    "anim3d.motion_db_info"}) {
        REQUIRE(p.registry.has(cmd));
        CHECK_FALSE(p.registry.info(cmd)->description.empty());
        CHECK_FALSE(p.registry.info(cmd)->summary.empty());
    }
}

TEST_CASE("anim3d.generate writes the whole-body action kinds: jump, attack, crouch, death and fall") {
    RigProject p;
    for (const char* kind : {"jump", "attack", "crouch", "death", "fall"}) {
        const std::string out = std::string("anim/hero_") + kind + ".anim.json";
        const Json r = p.ok("anim3d.generate", {{"rig", kHero}, {"kind", kind}, {"out", out}});
        INFO(kind);
        CHECK(r["kind"] == kind);
        CHECK(r["tracks"].get<int>() > 3);
        const Json info = p.ok("anim3d.info", {{"path", out}, {"rig", kHero}});
        CHECK(info["rigCheck"]["ok"] == true);
    }
    const Json jump = p.clip("anim/hero_jump.anim.json");
    CHECK(jump["events"].size() == 2);
    CHECK(jump["contacts"].size() >= 4);
    const std::string badDir = p.error_text("anim3d.generate", {{"rig", kHero},
                                                                {"kind", "death"},
                                                                {"overwrite", true},
                                                                {"params", Json::object({{"direction", "sideways"}})}});
    INFO(badDir);
    CHECK(contains(badDir, "direction"));
}

TEST_CASE("anim3d.generate writes the kinds wave, climb, sit, turn and push, and records what the game needs") {
    RigProject p;
    for (const char* kind : {"wave", "climb", "sit", "turn", "push"}) {
        const std::string out = std::string("anim/hero_") + kind + ".anim.json";
        const Json r = p.ok("anim3d.generate", {{"rig", kHero}, {"kind", kind}, {"out", out}});
        INFO(kind);
        CHECK(r["kind"] == kind);
        CHECK(r["tracks"].get<int>() > 3);
        const Json info = p.ok("anim3d.info", {{"path", out}, {"rig", kHero}});
        CHECK(info["rigCheck"]["ok"] == true);
    }
    CHECK(p.clip("anim/hero_climb.anim.json")["generated"]["climbSpeed"].get<double>() > 0.1);
    CHECK(p.clip("anim/hero_turn.anim.json")["generated"]["yaw"].get<double>() == doctest::Approx(90.0));
    CHECK(p.clip("anim/hero_push.anim.json")["groundSpeed"].get<double>() > 0.05);
    CHECK(p.clip("anim/hero_sit.anim.json")["events"].size() == 1);
    CHECK_FALSE(p.clip("anim/hero_wave.anim.json")["loop"].get<bool>());
    const std::string bad = p.error_text(
        "anim3d.generate",
        {{"rig", kHero}, {"kind", "turn"}, {"overwrite", true}, {"params", Json::object({{"angle", 400}})}});
    INFO(bad);
    CHECK(contains(bad, "angle"));
}

TEST_CASE("anim3d.generate writes a walk clip that anim3d.info reads back, the same call writes the same bytes, and "
          "errors teach") {
    RigProject p;
    const Json r = p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    CHECK(r["path"] == "anim/hero_walk.anim.json");
    CHECK(r["kind"] == "walk");
    CHECK(r["groundSpeed"].get<double>() > 0.5);
    CHECK(r["tracks"].get<int>() > 10);
    CHECK(r["contactList"].size() >= 2);
    CHECK(r["generated"]["kind"] == "walk");
    CHECK(contains(r["nextSteps"][0].get<std::string>(), "Animator"));
    const std::string first = read_all(p.file("anim/hero_walk.anim.json"));

    const Json info = p.ok("anim3d.info", {{"path", "anim/hero_walk.anim.json"}, {"rig", kHero}});
    CHECK(info["rig"] == kHero);
    CHECK(info["template"] == "humanoid");
    CHECK(info["rigCheck"]["ok"] == true);
    CHECK(info["duration"] == r["duration"]);
    CHECK(info["trackList"].size() == r["tracks"].get<std::size_t>());

    // the same inputs, the same bytes; an existing file is not replaced without overwrite
    const std::string exists =
        p.error_text("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    CHECK(contains(exists, "overwrite"));
    p.ok("anim3d.generate",
         {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}, {"overwrite", true}});
    CHECK(read_all(p.file("anim/hero_walk.anim.json")) == first);

    // the recorded parameters reproduce it
    Json again = {
        {"rig", kHero}, {"kind", "walk"}, {"out", "anim/again.anim.json"}, {"params", r["generated"]["params"]}};
    p.ok("anim3d.generate", again);
    const Json a = p.clip("anim/hero_walk.anim.json"), b = p.clip("anim/again.anim.json");
    CHECK(a["duration"] == b["duration"]);
    CHECK(a["tracks"].size() == b["tracks"].size());

    // parameters change the clip; a typo teaches; a missing rig lists the baked ones
    const Json fast = p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "run"}, {"params", {{"strideLength", 2.2}}}});
    CHECK(fast["path"] == "anim/hero_run.anim.json");
    CHECK(fast["groundSpeed"].get<double>() > r["groundSpeed"].get<double>());
    const std::string typo = p.error_text(
        "anim3d.generate",
        {{"rig", kHero}, {"kind", "walk"}, {"params", {{"strideLenght", 1.0}}}, {"out", "anim/x.anim.json"}});
    CHECK(contains(typo, "strideLength"));
    CHECK_FALSE(p.exists("anim/x.anim.json"));
    const std::string kind =
        p.error_text("anim3d.generate", {{"rig", kHero}, {"kind", "wlak"}, {"out", "anim/x.anim.json"}});
    CHECK(contains(kind, "walk"));
    const std::string noRig =
        p.error_text("anim3d.generate", {{"rig", "assets/models/hero.rig.glb2"}, {"kind", "walk"}});
    CHECK(contains(noRig, "hero.rig.glb"));
    const std::string noTail =
        p.error_text("anim3d.generate", {{"rig", kHero}, {"kind", "gallop"}, {"out", "anim/x.anim.json"}});
    CHECK(contains(noTail, "quadruped"));
    CHECK_FALSE(p.exists("anim/x.anim.json"));
    // a rig document works as the rig too
    p.ok("anim3d.generate", {{"rig", "assets/models/hero.rig.json"}, {"kind", "idle"}});
    CHECK(p.exists("anim/hero_idle.anim.json"));
}

TEST_CASE("anim3d.create, set_keys and remove_track edit a clip file; a refused edit leaves the file untouched") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/wave.anim.json"}, {"duration", 1.0}, {"loop", false}, {"rig", kHero}});
    CHECK(p.clip("anim/wave.anim.json")["format"] == "factoria.anim3d/1");
    CHECK(p.clip("anim/wave.anim.json")["template"] == "humanoid");
    CHECK(contains(p.error_text("anim3d.create", {{"path", "anim/wave.anim.json"}}), "overwrite"));
    CHECK(contains(p.error_text("anim3d.create", {{"path", "anim/wave.json"}}), ".anim.json"));

    const Json r =
        p.ok("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                                 {"bone", "arm_upper_l"},
                                 {"rig", kHero},
                                 {"keys", Json::array({{{"t", 0.8}, {"value", {0, 0, 0}}},
                                                       {{"t", 0.0}, {"value", {0, 0, 0}}},
                                                       {{"t", 0.4}, {"value", {0, 0, 150}}, {"interp", "quadOut"}}})}});
    CHECK(r["added"] == 3);
    CHECK(r["keys"] == 3);
    Json doc = p.clip("anim/wave.anim.json");
    REQUIRE(doc["tracks"].size() == 1);
    CHECK(doc["tracks"][0]["bone"] == "arm_upper_l");
    CHECK(doc["tracks"][0]["keys"][1]["t"].get<double>() == doctest::Approx(0.4));  // sorted by time
    CHECK(doc["tracks"][0]["keys"][1]["interp"] == "quadOut");

    // a key at the time of an existing one replaces it; another channel makes another track
    const Json again = p.ok("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                                                {"bone", "arm_upper_l"},
                                                {"keys", Json::array({{{"t", 0.4}, {"value", {0, 0, 120}}}})}});
    CHECK(again["replaced"] == 1);
    CHECK(again["added"] == 0);
    CHECK(p.clip("anim/wave.anim.json")["tracks"][0]["keys"][1]["value"][2].get<double>() == doctest::Approx(120));
    p.ok("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                             {"bone", "root"},
                             {"channel", "translation"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {0, 0.1, 0}}}})}});
    CHECK(p.clip("anim/wave.anim.json")["tracks"].size() == 2);

    // refused edits: a ghost bone (with the rig), a key past the duration, a bad value; nothing is written
    const std::string before = read_all(p.file("anim/wave.anim.json"));
    const std::string ghost =
        p.error_text("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                                         {"bone", "arm_uper_l"},
                                         {"rig", kHero},
                                         {"keys", Json::array({{{"t", 0.0}, {"value", {0, 0, 0}}}})}});
    CHECK(contains(ghost, "arm_upper_l"));
    const std::string late =
        p.error_text("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                                         {"bone", "head"},
                                         {"keys", Json::array({{{"t", 5.0}, {"value", {0, 0, 0}}}})}});
    CHECK(contains(late, "/tracks/"));
    const std::string value = p.error_text(
        "anim3d.set_keys",
        {{"path", "anim/wave.anim.json"}, {"bone", "head"}, {"keys", Json::array({{{"t", 0.1}, {"value", {0, 0}}}})}});
    CHECK(contains(value, "value"));
    CHECK(read_all(p.file("anim/wave.anim.json")) == before);
    // the duration can grow in the same call
    p.ok("anim3d.set_keys", {{"path", "anim/wave.anim.json"},
                             {"bone", "head"},
                             {"duration", 6.0},
                             {"keys", Json::array({{{"t", 5.0}, {"value", {0, 10, 0}}}})}});
    CHECK(p.clip("anim/wave.anim.json")["duration"].get<double>() == doctest::Approx(6.0));

    // remove_track
    const Json removed = p.ok("anim3d.remove_track", {{"path", "anim/wave.anim.json"}, {"bone", "root"}});
    CHECK(removed["removed"].size() == 1);
    CHECK(contains(p.error_text("anim3d.remove_track", {{"path", "anim/wave.anim.json"}, {"bone", "haed"}}), "head"));
    CHECK(p.clip("anim/wave.anim.json")["tracks"].size() == 2);

    // a 2D clip is not a 3D one, and the listing finds only 3D clips
    write_all(p.file("anim/flat.anim.json"), R"({"format":"factoria.anim/1","duration":1,"tracks":[]})");
    CHECK(contains(p.error_text("anim3d.info", {{"path", "anim/flat.anim.json"}}), "2D"));
    const Json list = p.ok("anim3d.info", Json::object());
    CHECK(list["clips"] == Json::array({"anim/wave.anim.json"}));
    CHECK(contains(p.error_text("anim3d.info", {{"path", "anim/wav.anim.json"}}), "wave.anim.json"));
}

TEST_CASE("anim3d.info reports the root's travel, and anim3d.retarget scales it with the rig") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/run.anim.json"}, {"duration", 2.0}, {"loop", true}, {"rig", kHero}});
    // A clip with no root track has no rootMotion.
    CHECK_FALSE(p.ok("anim3d.info", {{"path", "anim/run.anim.json"}}).contains("rootMotion"));
    p.ok("anim3d.set_keys",
         {{"path", "anim/run.anim.json"},
          {"bone", "root"},
          {"channel", "translation"},
          {"keys", Json::array({{{"t", 0.0}, {"value", {0, 0, 0}}}, {{"t", 2.0}, {"value", {0.5, 0.25, 4}}}})}});
    const Json info = p.ok("anim3d.info", {{"path", "anim/run.anim.json"}});
    REQUIRE(info.contains("rootMotion"));
    CHECK(info["rootMotion"]["bone"] == "root");
    CHECK(info["rootMotion"]["displacement"][0].get<double>() == doctest::Approx(0.5));
    CHECK(info["rootMotion"]["displacement"][1].get<double>() == doctest::Approx(0.25));
    CHECK(info["rootMotion"]["displacement"][2].get<double>() == doctest::Approx(4.0));
    CHECK(info["rootMotion"]["groundSpeed"].get<double>() ==
          doctest::Approx(2.016));  // sqrt(0.5^2 + 4^2) / 2 s, rounded to 3 decimals

    // Carried to a rig with another leg length, the clip travels the ratio of the legs as far.
    const Json r =
        p.ok("anim3d.retarget", {{"path", "anim/run.anim.json"}, {"to", kGiant}, {"out", "anim/giant_run.anim.json"}});
    const double scale = r["scale"].get<double>();
    const Json big = p.ok("anim3d.info", {{"path", "anim/giant_run.anim.json"}});
    REQUIRE(big.contains("rootMotion"));
    CHECK(big["rootMotion"]["displacement"][2].get<double>() == doctest::Approx(4.0 * scale).epsilon(0.03));
    CHECK(big["rootMotion"]["groundSpeed"].get<double>() == doctest::Approx(2.016 * scale).epsilon(0.03));
    const Json twice =
        p.ok("anim3d.retarget",
             {{"path", "anim/run.anim.json"}, {"to", kGiant}, {"out", "anim/giant_run2.anim.json"}, {"scale", 2.0}});
    CHECK(p.ok("anim3d.info", {{"path", "anim/giant_run2.anim.json"}})["rootMotion"]["displacement"][2].get<double>() ==
          doctest::Approx(8.0).epsilon(0.03));
}

TEST_CASE("anim3d.retarget carries a walk to a bigger rig, scales the root motion and keeps the contacts") {
    RigProject p;
    const Json walk = p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    const Json r = p.ok("anim3d.retarget",
                        {{"path", "anim/hero_walk.anim.json"}, {"to", kGiant}, {"out", "anim/giant_walk.anim.json"}});
    CHECK(r["from"] == kHero);  // the clip names its rig
    CHECK(r["to"] == kGiant);
    CHECK(r["scale"].get<double>() == doctest::Approx(1.5).epsilon(0.05));
    CHECK(r["groundSpeed"].get<double>() ==
          doctest::Approx(walk["groundSpeed"].get<double>() * r["scale"].get<double>()).epsilon(0.02));
    CHECK(r["dropped"].size() == 0);
    CHECK(r["planted"].size() >= 2);
    CHECK(r["contacts"] == walk["contacts"]);
    CHECK(r["compensated"].is_array());  // two rig.bake humanoids of one shape rest alike
    CHECK(r["compensated"].empty());
    CHECK(p.ok("anim3d.retarget", {{"path", "anim/hero_walk.anim.json"},
                                   {"to", kGiant},
                                   {"out", "anim/giant_walk3.anim.json"},
                                   {"matchRest", false}})["compensated"]
              .empty());
    const Json out = p.clip("anim/giant_walk.anim.json");
    CHECK(out["rig"] == kGiant);
    CHECK(out["template"] == "humanoid");
    // the clip plays on the giant: no track names a bone it lacks
    CHECK(p.ok("anim3d.info", {{"path", "anim/giant_walk.anim.json"}, {"rig", kGiant}})["rigCheck"]["ok"] == true);

    // an explicit scale, no re-planting, and the refusals
    const Json plain = p.ok("anim3d.retarget", {{"path", "anim/hero_walk.anim.json"},
                                                {"to", kGiant},
                                                {"out", "anim/giant_walk2.anim.json"},
                                                {"scale", 2.0},
                                                {"plantFeet", false}});
    CHECK(plain["scale"].get<double>() == doctest::Approx(2.0));
    CHECK(plain["planted"].size() == 0);
    CHECK(contains(
        p.error_text("anim3d.retarget",
                     {{"path", "anim/hero_walk.anim.json"}, {"to", kGiant}, {"out", "anim/giant_walk.anim.json"}}),
        "overwrite"));
    CHECK(contains(p.error_text("anim3d.retarget", {{"path", "anim/hero_walk.anim.json"}, {"to", kGiant}}), "out"));
    CHECK(contains(p.error_text("anim3d.retarget", {{"path", "anim/hero_walk.anim.json"},
                                                    {"to", "assets/models/gaint.rig.glb"},
                                                    {"out", "anim/z.anim.json"}}),
                   "giant.rig.glb"));
    p.ok("anim3d.create", {{"path", "anim/blank.anim.json"}});
    CHECK(contains(p.error_text("anim3d.retarget",
                                {{"path", "anim/blank.anim.json"}, {"to", kGiant}, {"out", "anim/z.anim.json"}}),
                   "from"));
}

TEST_CASE(
    "anim3d.preview with springs draws the chains swung, deterministically, and refuses what it cannot simulate") {
    AssetsProject p;
    write_all(p.file("assets/models/tail.model.json"),
              R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.2,0.2,0.4],"position":[0,0.5,0.2],"part":"body"},
  {"op":"box","size":[0.1,0.1,2.0],"position":[0,0.5,-1.0],"part":"tail"}]})");
    p.ok("rig.create", {{"path", "assets/models/tail.rig.json"},
                        {"model", "assets/models/tail.model.json"},
                        {"template", "tail"},
                        {"options", {{"segments", 4}}}});
    const char* rig = "assets/models/tail.rig.glb";
    p.ok("anim3d.create", {{"path", "anim/still.anim.json"}, {"duration", 1.0}, {"rig", rig}});
    const Json plain = p.ok("anim3d.preview", {{"path", "anim/still.anim.json"}, {"frames", 4}, {"cell", 128}});
    CHECK_FALSE(plain.contains("springs"));
    const Json sprung = p.ok("anim3d.preview", {{"path", "anim/still.anim.json"},
                                                {"frames", 4},
                                                {"cell", 128},
                                                {"springs", {{"stiffness", 0.0}, {"damping", 0.3}, {"settle", 2.0}}}});
    REQUIRE(sprung.contains("springs"));
    CHECK(sprung["springs"]["chains"].size() == 1);
    CHECK(sprung["springs"]["chains"][0]["name"] == "tail");
    CHECK(sprung["springs"]["steps"] == 2 * 60 + 61);
    // the tail hangs instead of pointing straight back: other pixels
    CHECK(read_all(sprung["$image"]["path"].get<std::string>()) !=
          read_all(plain["$image"]["path"].get<std::string>()));
    const Json again = p.ok("anim3d.preview", {{"path", "anim/still.anim.json"},
                                               {"frames", 4},
                                               {"cell", 128},
                                               {"springs", {{"stiffness", 0.0}, {"damping", 0.3}, {"settle", 2.0}}}});
    CHECK(read_all(again["$image"]["path"].get<std::string>()) ==
          read_all(sprung["$image"]["path"].get<std::string>()));
    // `true` takes the defaults; `false` is the plain strip
    CHECK(p.ok("anim3d.preview", {{"path", "anim/still.anim.json"}, {"frames", 2}, {"springs", true}})
              .contains("springs"));
    CHECK_FALSE(p.ok("anim3d.preview", {{"path", "anim/still.anim.json"}, {"frames", 2}, {"springs", false}})
                    .contains("springs"));

    // mistakes name their JSON pointer
    auto err = [&](const char* name, const Json& args) {
        const CommandResult r = p.call(name, args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(contains(err("anim3d.preview", {{"path", "anim/still.anim.json"},
                                          {"springs", {{"chains", Json::array({{{"root", "tial"}}})}}}}),
                   "/springs/chains/0/root"));
    CHECK(contains(err("anim3d.preview", {{"path", "anim/still.anim.json"}, {"springs", {{"stifness", 0.5}}}}),
                   "stiffness"));
    CHECK(contains(err("anim3d.preview", {{"path", "anim/still.anim.json"}, {"springs", {{"gravity", 3}}}}),
                   "/springs/gravity"));
    p.ok("anim3d.create", {{"path", "anim/long.anim.json"}, {"duration", 300.0}, {"rig", rig}});
    CHECK(contains(err("anim3d.preview", {{"path", "anim/long.anim.json"}, {"springs", true}}), "7200"));
    // a root that is neither a chain nor a bone
    CHECK(contains(err("anim3d.preview", {{"path", "anim/still.anim.json"},
                                          {"springs", {{"chains", Json::array({{{"root", "nobody"}}})}}}}),
                   "neither a chain nor a bone"));
}

TEST_CASE("anim3d.preview draws the filmstrip: deterministic, one picture, the poses differ, and it can keep a PNG") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    const Json r = p.ok("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 6}, {"cell", 128}});
    CHECK(r["frames"] == 6);
    CHECK(r["times"].size() == 6);
    CHECK(r["picture"]["columns"] == 3);
    CHECK(r["picture"]["rows"] == 2);
    REQUIRE(r.contains("$image"));
    const Image pic = read_png(r["$image"]["path"].get<std::string>());
    CHECK(pic.width == r["picture"]["width"].get<int>());
    CHECK(pic.height == r["picture"]["height"].get<int>());
    const Json again = p.ok("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 6}, {"cell", 128}});
    CHECK(read_all(again["$image"]["path"].get<std::string>()) == read_all(r["$image"]["path"].get<std::string>()));

    // the first and the third cell hold different poses (the legs are somewhere else)
    const int cell = 128, pad = 8, header = 46;
    auto cell_pixels = [&](int index) {
        std::vector<std::uint8_t> out;
        const int col = index % 3, row = index / 3;
        const int x0 = pad + col * (cell + pad), y0 = header + pad + row * (cell + 34 + pad);
        for (int y = 0; y < cell; ++y)
            for (int x = 0; x < cell; ++x) {
                const std::uint8_t* px =
                    pic.rgba.data() + (std::size_t(y0 + y) * std::size_t(pic.width) + std::size_t(x0 + x)) * 4;
                out.insert(out.end(), px, px + 3);
            }
        return out;
    };
    CHECK(cell_pixels(0) != cell_pixels(1));
    // a cell is not empty: something other than the flat background is drawn
    const std::vector<std::uint8_t> c0 = cell_pixels(0);
    std::size_t nonBackground = 0;
    for (std::size_t i = 0; i + 2 < c0.size(); i += 3)
        if (c0[i] != c0[0] || c0[i + 1] != c0[1] || c0[i + 2] != c0[2]) ++nonBackground;
    CHECK(nonBackground > 800);

    // keep the PNG
    const Json kept =
        p.ok("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 4}, {"out", "docs/walk.png"}});
    CHECK(kept["written"] == "docs/walk.png");
    CHECK(p.exists("docs/walk.png"));
    CHECK(contains(
        p.error_text("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 4}, {"out", "docs/walk.png"}}),
        "overwrite"));
    CHECK(contains(p.error_text("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 40}}), "frames"));
    CHECK(contains(p.error_text("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"out", "docs/walk.jpg"}}),
                   ".png"));
    // a clip with no rig of its own needs one
    p.ok("anim3d.create", {{"path", "anim/blank.anim.json"}});
    CHECK(contains(p.error_text("anim3d.preview", {{"path", "anim/blank.anim.json"}}), "rig"));
    // a clip for another rig names the bones this one lacks only when they are missing: the hero's clip plays on the giant
    const Json onGiant =
        p.ok("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"rig", kGiant}, {"frames", 2}, {"cell", 96}});
    CHECK_FALSE(onGiant.contains("missingBones"));
}

TEST_CASE("ik3d.check and ik3d.solve work on a baked rig without a scene") {
    RigProject p;
    const Json good = p.ok(
        "ik3d.check",
        {{"rig", kHero},
         {"solvers", Json::array({{{"type", "lookAt"}, {"bone", "head"}, {"target", "player"}},
                                  {{"type", "foot"}, {"thigh", "thigh_l"}, {"shin", "shin_l"}, {"foot", "foot_l"}}})}});
    CHECK(good["ok"] == true);
    CHECK(good["issues"].size() == 0);
    CHECK(good["bones"].size() == 22);
    const Json bad =
        p.ok("ik3d.check",
             {{"rig", kHero},
              {"solvers", Json::array({{{"type", "twoBone"}, {"root", "thigh_l"}, {"mid", "shin_q"}, {"end", "foot_l"}},
                                       {{"type", "lookat"}}})}});
    CHECK(bad["ok"] == false);
    REQUIRE(bad["issues"].size() >= 2);
    CHECK(bad["issues"][0]["pointer"] == "/0/mid");
    CHECK(contains(bad["issues"][0]["hint"].get<std::string>(), "shin_l"));

    // an arm reaches a point inside its reach; one far away is "not reached" and the arm is straight towards it
    const Json reach = p.ok("ik3d.solve", {{"rig", kHero},
                                           {"solver",
                                            {{"type", "twoBone"},
                                             {"root", "arm_upper_l"},
                                             {"mid", "arm_lower_l"},
                                             {"end", "hand_l"},
                                             {"target", {0.45, 1.2, 0.35}}}}});
    CHECK(reach["reached"] == true);
    CHECK(reach["error"].get<double>() < 0.01);
    const Json far = p.ok("ik3d.solve", {{"rig", kHero},
                                         {"solver",
                                          {{"type", "twoBone"},
                                           {"root", "arm_upper_l"},
                                           {"mid", "arm_lower_l"},
                                           {"end", "hand_l"},
                                           {"target", {5, 1.2, 0}}}}});
    CHECK(far["reached"] == false);
    CHECK(far["error"].get<double>() > 3.0);
    // a look-at beyond its limits is clamped, and says how far it turned
    const Json look = p.ok(
        "ik3d.solve", {{"rig", kHero},
                       {"solver", {{"type", "lookAt"}, {"bone", "head"}, {"target", {0, 1.7, -4}}, {"yawLimit", 40}}}});
    CHECK(look["clamped"] == true);
    CHECK(std::fabs(look["yaw"].get<double>()) <= 40.5);
    // a foot solver on ground 0.1 higher raises the ankle
    const Json foot = p.ok(
        "ik3d.solve", {{"rig", kHero},
                       {"solver", {{"type", "foot"}, {"thigh", "thigh_l"}, {"shin", "shin_l"}, {"foot", "foot_l"}}},
                       {"groundHeight", 0.1}});
    CHECK(foot["bones"][2]["head"][1].get<double>() > 0.1);

    // errors: an entity target has no scene, a clip pose needs a clip, typos teach
    CHECK(
        contains(p.error_text("ik3d.solve", {{"rig", kHero},
                                             {"solver", {{"type", "lookAt"}, {"bone", "head"}, {"target", "player"}}}}),
                 "scene"));
    CHECK(
        contains(p.error_text("ik3d.solve", {{"rig", kHero},
                                             {"solver", {{"type", "lookAt"}, {"bone", "head"}, {"target", {0, 1, 1}}}},
                                             {"time", 0.5}}),
                 "clip"));
    CHECK(contains(
        p.error_text("ik3d.solve",
                     {{"rig", kHero}, {"solver", {{"type", "lookAt"}, {"bone", "haed"}, {"target", {0, 1, 1}}}}}),
        "head"));
    CHECK(contains(p.error_text("ik3d.check", {{"rig", kHero}}), "solvers"));

    // posed by a clip: the foot solver reads the walk's pose
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    const Json posed = p.ok(
        "ik3d.solve", {{"rig", kHero},
                       {"clip", "anim/hero_walk.anim.json"},
                       {"time", 0.3},
                       {"solver", {{"type", "foot"}, {"thigh", "thigh_l"}, {"shin", "shin_l"}, {"foot", "foot_l"}}}});
    CHECK(posed["pose"] == "anim/hero_walk.anim.json");
}

// ---- the commands behind the editor's Animation panel -------------------------------------------------------------------------------------------

namespace {
Json keys_of(const Json& clip, const std::string& bone, const std::string& channel = "rotation") {
    for (const Json& t : clip["tracks"])
        if (t["bone"] == bone && t.value("channel", "rotation") == channel) return t["keys"];
    return Json::array();
}
}  // namespace

TEST_CASE("anim3d edit commands move, remove and ease keys, edit events and clip settings, and every one returns an "
          "undo that restores the file") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/a.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    const Json made = p.ok("anim3d.set_keys", {{"path", "anim/a.anim.json"},
                                               {"bone", "thigh_l"},
                                               {"keys", Json::array({{{"t", 0.0}, {"value", {0, 0, 0}}},
                                                                     {{"t", 0.5}, {"value", {30, 0, 0}}},
                                                                     {{"t", 1.0}, {"value", {0, 0, 0}}}})}});
    REQUIRE(made.contains("undo"));
    CHECK(made["undo"]["command"] == "anim3d.restore");
    CHECK(made["undo"]["args"]["clip"]["tracks"].size() == 0);
    const Json start = p.clip("anim/a.anim.json");

    // move: the key goes to its new time, never out of the clip; a collision is refused, an unselected key at the target is replaced
    const Json moved =
        p.ok("anim3d.move_keys",
             {{"path", "anim/a.anim.json"}, {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.5}}})}, {"dt", 0.25}});
    CHECK(moved["moved"] == 1);
    CHECK(keys_of(p.clip("anim/a.anim.json"), "thigh_l")[1]["t"].get<double>() == doctest::Approx(0.75));
    CHECK(contains(p.error_text("anim3d.move_keys", {{"path", "anim/a.anim.json"},
                                                     {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.75}}})},
                                                     {"dt", 0.5}}),
                   "after the end"));
    CHECK(contains(p.error_text("anim3d.move_keys", {{"path", "anim/a.anim.json"},
                                                     {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.0}}})},
                                                     {"dt", -0.1}}),
                   "before the start"));
    CHECK(contains(p.error_text("anim3d.move_keys", {{"path", "anim/a.anim.json"},
                                                     {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.6}}})},
                                                     {"dt", 0.1}}),
                   "t=0.6"));
    p.ok("anim3d.move_keys", {{"path", "anim/a.anim.json"},
                              {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.75}}})},
                              {"dt", 0.25}});  // onto the key at 1.0: replaces it
    CHECK(keys_of(p.clip("anim/a.anim.json"), "thigh_l").size() == 2);
    const Json extended = p.ok("anim3d.move_keys", {{"path", "anim/a.anim.json"},
                                                    {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 1.0}}})},
                                                    {"dt", 0.5},
                                                    {"extendDuration", true}});
    CHECK(extended["duration"].get<double>() == doctest::Approx(1.5));

    // undo of a move is a restore of the whole previous document; the restore's own undo goes forward again
    const Json undo = extended["undo"];
    const Json back = p.ok(undo["command"].get<std::string>(), undo["args"]);
    CHECK(p.clip("anim/a.anim.json")["duration"].get<double>() == doctest::Approx(1.0));
    const Json redo = p.ok(back["undo"]["command"].get<std::string>(), back["undo"]["args"]);
    CHECK(p.clip("anim/a.anim.json")["duration"].get<double>() == doctest::Approx(1.5));
    (void)redo;

    // easing and removal
    p.ok("anim3d.set_interp", {{"path", "anim/a.anim.json"},
                               {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.0}}})},
                               {"interp", "quadInOut"}});
    CHECK(keys_of(p.clip("anim/a.anim.json"), "thigh_l")[0]["interp"] == "quadInOut");
    CHECK(contains(p.error_text("anim3d.set_interp", {{"path", "anim/a.anim.json"},
                                                      {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.0}}})},
                                                      {"interp", "quadInOu"}}),
                   "quadInOut"));
    CHECK(contains(p.error_text("anim3d.remove_keys", {{"path", "anim/a.anim.json"},
                                                       {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.3}}})}}),
                   "no key at"));
    const Json removed =
        p.ok("anim3d.remove_keys",
             {{"path", "anim/a.anim.json"},
              {"keys", Json::array({{{"bone", "thigh_l"}, {"t", 0.0}}, {{"bone", "thigh_l"}, {"t", 1.5}}})}});
    CHECK(removed["removed"] == 2);
    CHECK(removed["tracksRemoved"] == 1);  // the track had two keys
    CHECK(p.clip("anim/a.anim.json")["tracks"].size() == 0);
    p.ok(removed["undo"]["command"].get<std::string>(), removed["undo"]["args"]);
    CHECK(p.clip("anim/a.anim.json")["tracks"].size() == 1);

    // events
    p.ok("anim3d.add_event",
         {{"path", "anim/a.anim.json"}, {"t", 0.5}, {"name", "footstep"}, {"data", {{"foot", "left"}}}});
    p.ok("anim3d.add_event", {{"path", "anim/a.anim.json"}, {"t", 0.1}, {"name", "swish"}});
    Json doc = p.clip("anim/a.anim.json");
    REQUIRE(doc["events"].size() == 2);
    CHECK(doc["events"][0]["name"] == "swish");  // sorted by t
    CHECK(contains(p.error_text("anim3d.add_event", {{"path", "anim/a.anim.json"}, {"t", 9.0}, {"name", "late"}}),
                   "extendDuration"));
    p.ok("anim3d.set_event",
         {{"path", "anim/a.anim.json"}, {"event", {{"t", 0.5}, {"name", "footstep"}}}, {"t", 0.3}, {"name", "step"}});
    CHECK(p.clip("anim/a.anim.json")["events"][1]["name"] == "step");
    CHECK(p.clip("anim/a.anim.json")["events"][1]["data"]["foot"] == "left");
    // feel actions on an event: a valid one is stored, a typo teaches the right name, on add and on set
    p.ok("anim3d.add_event",
         {{"path", "anim/a.anim.json"}, {"t", 0.2}, {"feel", {{"action", "hitStop"}, {"duration", 0.05}}}});
    {
        const Json evs = p.clip("anim/a.anim.json")["events"];
        bool found = false;
        for (const Json& e : evs)
            if (e.contains("feel") && e["feel"].value("action", "") == "hitStop") found = true;
        CHECK(found);
    }
    const std::string addTypo =
        p.error_text("anim3d.add_event", {{"path", "anim/a.anim.json"}, {"t", 0.25}, {"feel", {{"action", "hitStp"}}}});
    CHECK(contains(addTypo, "hitStop"));
    CHECK(contains(addTypo, "Did you mean"));
    p.ok("anim3d.set_event", {{"path", "anim/a.anim.json"},
                              {"event", {{"t", 0.2}}},
                              {"feel", Json::array({{{"action", "shake"}, {"amount", 0.3}}})}});
    const std::string setTypo = p.error_text(
        "anim3d.set_event", {{"path", "anim/a.anim.json"}, {"event", {{"t", 0.2}}}, {"feel", {{"action", "shak"}}}});
    CHECK(contains(setTypo, "shake"));
    CHECK(contains(setTypo, "Did you mean"));
    p.ok("anim3d.remove_event",
         {{"path", "anim/a.anim.json"}, {"event", 1}});  // the hit-stop event is no longer needed
    doc = p.clip("anim/a.anim.json");
    REQUIRE(doc["events"].size() == 2);
    CHECK(contains(p.error_text("anim3d.remove_event", {{"path", "anim/a.anim.json"}, {"event", 5}}), "no event 5"));
    const Json gone = p.ok("anim3d.remove_event", {{"path", "anim/a.anim.json"}, {"event", 0}});
    CHECK(gone["removed"]["name"] == "swish");
    CHECK(p.clip("anim/a.anim.json")["events"].size() == 1);

    // clip settings
    p.ok("anim3d.set_clip", {{"path", "anim/a.anim.json"}, {"duration", 2.0}, {"loop", false}, {"groundSpeed", 1.5}});
    doc = p.clip("anim/a.anim.json");
    CHECK(doc["duration"].get<double>() == doctest::Approx(2.0));
    CHECK(doc["loop"] == false);
    CHECK(doc["groundSpeed"].get<double>() == doctest::Approx(1.5));
    CHECK(contains(p.error_text("anim3d.set_clip", {{"path", "anim/a.anim.json"}, {"duration", 0.1}}),
                   "/"));  // shorter than its last key
    CHECK(contains(p.error_text("anim3d.set_clip", {{"path", "anim/a.anim.json"}}), "nothing to change"));

    // restore can delete: the undo of a file a call created
    const Json created = p.ok("anim3d.create", {{"path", "anim/new.anim.json"}});
    CHECK(created["undo"]["args"]["clip"].is_null());
    p.ok("anim3d.restore", created["undo"]["args"].contains("path")
                               ? Json{{"path", created["undo"]["args"]["path"]}, {"clip", nullptr}}
                               : Json::object());
    CHECK_FALSE(p.exists("anim/new.anim.json"));
    // the original start is reachable through the first undo
    p.ok("anim3d.restore", {{"path", "anim/a.anim.json"}, {"clip", start}});
    CHECK(keys_of(p.clip("anim/a.anim.json"), "thigh_l").size() == 3);
    CHECK(contains(p.error_text("anim3d.restore", {{"path", "anim/a.anim.json"},
                                                   {"clip", Json::object({{"format", "factoria.anim/1"}})}}),
                   "3D clip"));
}

TEST_CASE(
    "anim3d.mirror_pose swaps or copies left and right by canonical name, and ik3d.key keys the bones a solver moved") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/m.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    p.ok("anim3d.set_keys", {{"path", "anim/m.anim.json"},
                             {"bone", "thigh_l"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {30, 10, 5}}}})}});
    p.ok("anim3d.set_keys", {{"path", "anim/m.anim.json"},
                             {"bone", "spine_1"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {4, 8, 6}}}})}});
    p.ok("anim3d.set_keys", {{"path", "anim/m.anim.json"},
                             {"bone", "root"},
                             {"channel", "translation"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {0.1, 0.2, 0.3}}}})}});

    // swap: the right thigh gets the mirrored left one (pitch stays, yaw and roll flip), the left one gets the (rest) right one; the spine mirrors in place
    p.ok("anim3d.mirror_pose", {{"path", "anim/m.anim.json"}, {"time", 0.0}, {"to", 0.5}});
    const Json doc = p.clip("anim/m.anim.json");
    const Json r = keys_of(doc, "thigh_r");
    REQUIRE(r.size() == 1);
    CHECK(r[0]["t"].get<double>() == doctest::Approx(0.5));
    CHECK(r[0]["value"][0].get<double>() == doctest::Approx(30).epsilon(0.001));
    CHECK(r[0]["value"][1].get<double>() == doctest::Approx(-10).epsilon(0.001));
    CHECK(r[0]["value"][2].get<double>() == doctest::Approx(-5).epsilon(0.001));
    const Json l = keys_of(doc, "thigh_l");
    REQUIRE(l.size() == 2);
    CHECK(std::abs(l[1]["value"][0].get<double>()) < 0.001);  // the right thigh was at rest
    const Json s = keys_of(doc, "spine_1");
    CHECK(s[1]["value"][1].get<double>() == doctest::Approx(-8).epsilon(0.001));
    CHECK(keys_of(doc, "root", "translation")[1]["value"][0].get<double>() == doctest::Approx(-0.1).epsilon(0.001));
    // copy left onto right leaves the left side and the spine alone
    p.ok("anim3d.create", {{"path", "anim/c.anim.json"}, {"duration", 1.0}, {"rig", kHero}, {"overwrite", true}});
    p.ok("anim3d.set_keys", {{"path", "anim/c.anim.json"},
                             {"bone", "thigh_l"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {30, 10, 5}}}})}});
    p.ok("anim3d.set_keys", {{"path", "anim/c.anim.json"},
                             {"bone", "spine_1"},
                             {"keys", Json::array({{{"t", 0.0}, {"value", {4, 8, 6}}}})}});
    p.ok("anim3d.mirror_pose", {{"path", "anim/c.anim.json"}, {"time", 0.0}, {"from", "left"}, {"to", 0.5}});
    const Json c = p.clip("anim/c.anim.json");
    CHECK(keys_of(c, "thigh_l").size() == 1);
    CHECK(keys_of(c, "spine_1").size() == 1);
    CHECK(keys_of(c, "thigh_r").size() == 1);
    CHECK(contains(p.error_text("anim3d.mirror_pose", {{"path", "anim/c.anim.json"}, {"time", 0.0}, {"from", "lefft"}}),
                   "left"));
    CHECK(contains(p.error_text("anim3d.mirror_pose", {{"path", "anim/c.anim.json"}, {"time", 7.0}}), "0 to"));

    // ik3d.key: a two-bone arm reaches a target at 0.5 s; keys appear for the bones it moved and the hand ends near the target
    p.ok("anim3d.create", {{"path", "anim/ik.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    const Json solver = {{"type", "twoBone"}, {"root", "arm_upper_r"},        {"mid", "arm_lower_r"},
                         {"end", "hand_r"},   {"target", {-0.55, 1.2, 0.35}}, {"pole", {-0.6, 1.0, -0.6}}};
    const Json keyed = p.ok("ik3d.key", {{"path", "anim/ik.anim.json"}, {"time", 0.5}, {"solver", solver}});
    CHECK(keyed["keyed"].size() >= 2);
    CHECK(keyed["solved"]["reached"] == true);
    CHECK(keyed["undo"]["command"] == "anim3d.restore");
    const Json ik = p.clip("anim/ik.anim.json");
    CHECK(keys_of(ik, "arm_upper_r").size() == 1);
    CHECK(keys_of(ik, "arm_lower_r").size() == 1);
    p.ok("anim3d.restore", keyed["undo"]["args"]);
    CHECK(p.clip("anim/ik.anim.json")["tracks"].size() == 0);
    CHECK(contains(p.error_text("ik3d.key", {{"path", "anim/ik.anim.json"}, {"solver", solver}}), "time"));
}

TEST_CASE(
    "anim3d.pose keys a named pose at a time, blends with amount, undoes to the same bytes and teaches on errors") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/w.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    const Json empty = p.clip("anim/w.anim.json");

    const Json r = p.ok("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arm_up"}, {"at", 0.5}, {"side", "r"}});
    CHECK(r["pose"] == "arm_up");
    CHECK(r["keys"].get<int>() >= 2);
    bool onlyRight = true;
    for (const Json& b : r["bones"]) onlyRight = onlyRight && b.get<std::string>().back() == 'r';
    CHECK(onlyRight);
    const Json upper = keys_of(p.clip("anim/w.anim.json"), "arm_upper_r");
    REQUIRE(upper.size() == 1);
    CHECK(upper[0]["t"].get<double>() == doctest::Approx(0.5));
    CHECK(keys_of(p.clip("anim/w.anim.json"), "arm_upper_l").empty());

    // undo puts the file back as it was
    p.ok(r["undo"]["command"].get<std::string>(), r["undo"]["args"]);
    CHECK(p.clip("anim/w.anim.json") == empty);

    // a crouch keys the root's translation too, other bones and times are left alone
    p.ok("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arms_up"}, {"at", 0.0}});
    p.ok("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "crouch"}, {"at", 1.0}});
    const Json clip = p.clip("anim/w.anim.json");
    CHECK(keys_of(clip, "root", "translation").size() == 1);
    CHECK(keys_of(clip, "arm_upper_l").size() == 1);

    // amount 0.5 on a bone the clip does not animate is half way between rest and the named pose
    p.ok("anim3d.create", {{"path", "anim/h.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    p.ok("anim3d.pose", {{"path", "anim/h.anim.json"}, {"pose", "crouch"}, {"at", 0.0}});
    const double fullX = keys_of(p.clip("anim/h.anim.json"), "thigh_l")[0]["value"][0].get<double>();
    p.ok("anim3d.create", {{"path", "anim/h2.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    p.ok("anim3d.pose", {{"path", "anim/h2.anim.json"}, {"pose", "crouch"}, {"at", 0.0}, {"amount", 0.5}});
    const double halfX = keys_of(p.clip("anim/h2.anim.json"), "thigh_l")[0]["value"][0].get<double>();
    CHECK(std::fabs(halfX) < std::fabs(fullX));
    CHECK(std::fabs(halfX) > 0.1);

    // rest puts back what the clip animates
    p.ok("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "rest"}, {"at", 0.25}});
    CHECK(keys_of(p.clip("anim/w.anim.json"), "arm_upper_l").size() == 2);

    // errors teach
    CHECK(contains(p.error_text("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arms_upp"}, {"at", 0.0}}),
                   "arms_up"));
    const std::string wings =
        p.error_text("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "wings_open"}, {"at", 0.0}});
    CHECK(contains(wings, "bird"));
    CHECK(contains(wings, "head_down"));
    CHECK(contains(p.error_text("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arms_up"}}), "at"));
    CHECK(contains(
        p.error_text("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arm_up"}, {"at", 0.0}, {"side", "x"}}),
        "side"));
    CHECK(contains(p.error_text("anim3d.pose", {{"path", "anim/w.anim.json"}, {"pose", "arm_up"}, {"at", 5.0}}),
                   "duration"));

    const Json list = p.ok("anim3d.poses", {{"rig", kHero}});
    CHECK(list["template"] == "humanoid");
    bool armsUp = false, wingsOff = false;
    for (const Json& e : list["poses"]) {
        if (e["name"] == "arms_up") armsUp = e["available"] == true && e["bones"].size() > 2;
        if (e["name"] == "wings_open") wingsOff = e["available"] == false && e.contains("why");
    }
    CHECK(armsUp);
    CHECK(wingsOff);
}

TEST_CASE("anim3d.pose: a key turned by whole turns to sit next to its neighbour, amount on a quaternion clip, the "
          "hint of a pose "
          "the rig cannot do") {
    RigProject p;
    p.ok("anim3d.create", {{"path", "anim/e.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    p.ok("anim3d.pose", {{"path", "anim/e.anim.json"}, {"pose", "arm_up"}, {"at", 0.5}, {"side", "r"}});
    const Json natural = keys_of(p.clip("anim/e.anim.json"), "arm_upper_r")[0]["value"];
    // A neighbour key one turn away on every axis: the next pose key follows it instead of spinning the bone back a whole turn.
    p.ok("anim3d.set_keys",
         {{"path", "anim/e.anim.json"},
          {"bone", "arm_upper_r"},
          {"keys", Json::array({{{"t", 0.0},
                                 {"value",
                                  {natural[0].get<double>() + 360.0, natural[1].get<double>() - 360.0,
                                   natural[2].get<double>() + 360.0}}}})}});
    p.ok("anim3d.pose", {{"path", "anim/e.anim.json"}, {"pose", "arm_up"}, {"at", 0.1}, {"side", "r"}});
    const Json keys = keys_of(p.clip("anim/e.anim.json"), "arm_upper_r");
    REQUIRE(keys.size() == 3);  // 0.0, 0.1, 0.5
    CHECK(keys[1]["t"].get<double>() == doctest::Approx(0.1));
    CHECK(keys[1]["value"][0].get<double>() == doctest::Approx(natural[0].get<double>() + 360.0).epsilon(1e-3));
    CHECK(keys[1]["value"][1].get<double>() == doctest::Approx(natural[1].get<double>() - 360.0).epsilon(1e-3));
    CHECK(keys[1]["value"][2].get<double>() == doctest::Approx(natural[2].get<double>() + 360.0).epsilon(1e-3));
    // the key at 0.5 was made first and has no other key to follow but the one at 0.0 (0.5 s away): left as it is
    CHECK(keys[2]["value"][0].get<double>() == doctest::Approx(natural[0].get<double>()));

    // amount on a quaternion clip: the half-way key is a unit quaternion between the rest and the full pose
    p.ok("anim3d.create", {{"path", "anim/q.anim.json"}, {"duration", 1.0}, {"rig", kHero}});
    Json q = p.clip("anim/q.anim.json");
    q["rotation"] = "quat";
    write_all(p.file("anim/q.anim.json"), q.dump(1));
    p.ok("anim3d.pose", {{"path", "anim/q.anim.json"}, {"pose", "arm_up"}, {"at", 0.2}, {"amount", 0.5}});
    p.ok("anim3d.pose", {{"path", "anim/q.anim.json"}, {"pose", "arm_up"}, {"at", 0.8}});
    const Json qa = keys_of(p.clip("anim/q.anim.json"), "arm_upper_l");
    REQUIRE(qa.size() == 2);
    REQUIRE(qa[0]["value"].size() == 4);
    REQUIRE(qa[1]["value"].size() == 4);
    auto angle = [](const Json& v) { return 2.0 * std::acos(std::min(1.0, std::fabs(v[3].get<double>()))); };
    auto norm = [](const Json& v) {
        double n = 0;
        for (int i = 0; i < 4; ++i) n += v[std::size_t(i)].get<double>() * v[std::size_t(i)].get<double>();
        return std::sqrt(n);
    };
    CHECK(norm(qa[0]["value"]) == doctest::Approx(1.0).epsilon(1e-3));
    CHECK(angle(qa[0]["value"]) > 0.1);
    CHECK(angle(qa[0]["value"]) == doctest::Approx(0.5 * angle(qa[1]["value"])).epsilon(0.02));

    // anim3d.poses: a pose the rig cannot do says why and what the rig can be given
    const Json list = p.ok("anim3d.poses", {{"rig", kHero}});
    bool checked = false;
    for (const Json& e : list["poses"])
        if (e["name"] == "wings_open") {
            CHECK(e["available"] == false);
            REQUIRE(e.contains("hint"));
            CHECK(contains(e["hint"].get<std::string>(), "arms_up"));
            checked = true;
        } else if (e["available"] == true) {
            CHECK_FALSE(e.contains("hint"));
        }
    CHECK(checked);
}

TEST_CASE("anim3d.preview draws several sides in one sheet: a row per yaw, the rows differ, errors teach") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    const Json r = p.ok("anim3d.preview",
                        {{"path", "anim/hero_walk.anim.json"}, {"frames", 4}, {"cell", 96}, {"yaws", {-70, 0, 90}}});
    CHECK(r["picture"]["columns"] == 4);
    CHECK(r["picture"]["rows"] == 3);
    CHECK(r["yaws"].size() == 3);
    const Image pic = read_png(r["$image"]["path"].get<std::string>());
    CHECK(pic.width == r["picture"]["width"].get<int>());
    CHECK(pic.height == r["picture"]["height"].get<int>());
    const int cell = 96, pad = 8, header = 46;
    auto cell_pixels = [&](int col, int row) {
        std::vector<std::uint8_t> out;
        const int x0 = pad + col * (cell + pad), y0 = header + pad + row * (cell + 34 + pad);
        for (int y = 0; y < cell; ++y)
            for (int x = 0; x < cell; ++x) {
                const std::uint8_t* px =
                    pic.rgba.data() + (std::size_t(y0 + y) * std::size_t(pic.width) + std::size_t(x0 + x)) * 4;
                out.insert(out.end(), px, px + 3);
            }
        return out;
    };
    CHECK(cell_pixels(0, 0) != cell_pixels(0, 1));  // the same time from another side
    CHECK(cell_pixels(0, 1) != cell_pixels(0, 2));
    // the single-yaw call still draws what it drew (its first row equals the same side of the sheet)
    const Json single =
        p.ok("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"frames", 4}, {"cell", 96}, {"yaw", 0}});
    CHECK(single["picture"]["rows"] == 1);
    CHECK(
        contains(p.error_text("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"yaw", 0}, {"yaws", {0, 90}}}),
                 "not both"));
    CHECK(contains(p.error_text("anim3d.preview", {{"path", "anim/hero_walk.anim.json"}, {"yaws", Json::array()}}),
                   "1 to 6"));
    CHECK(contains(p.error_text("anim3d.preview",
                                {{"path", "anim/hero_walk.anim.json"}, {"frames", 12}, {"yaws", {0, 1, 2, 3, 4}}}),
                   "48"));
}

TEST_CASE("anim3d.generate and anim3d.retarget record a recipe; assets.regenerate remakes the clips after a re-fit of "
          "the rig; edits drop the recipe") {
    RigProject p;
    const std::string walk = "anim/hero_walk.anim.json", giantWalk = "anim/giant_walk.anim.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    p.ok("anim3d.retarget", {{"path", walk}, {"to", kGiant}, {"out", giantWalk}});

    const Json m = p.manifest();
    const Json prov = m["assets"][walk]["provenance"];
    CHECK(prov["kind"] == "anim3d");
    CHECK(prov["origin"] == "original");
    CHECK(prov["recipe"]["command"] == "anim3d.generate");
    CHECK(prov["recipe"]["args"]["rig"] == kHero);
    CHECK(prov["recipe"]["args"]["out"] == walk);
    CHECK_FALSE(prov["recipe"]["args"].contains("overwrite"));
    CHECK(prov["recipe"]["inputs"].size() == 1);
    CHECK(prov["recipe"]["inputs"][0]["path"] == kHero);
    const Json retarget = m["assets"][giantWalk]["provenance"]["recipe"];
    CHECK(retarget["command"] == "anim3d.retarget");
    std::set<std::string> inputs;
    for (const Json& in : retarget["inputs"]) inputs.insert(in["path"].get<std::string>());
    CHECK(inputs == std::set<std::string>{walk, kHero, kGiant});
    for (const ValidationIssue& e : validate_project(p.dir).errors)
        CHECK_MESSAGE(e.file != "assets.json", e.to_string());

    // the hero is fitted again (a taller model): the clips are stale and one assets.regenerate remakes both, in order
    const std::string before = read_all(p.file(walk)), beforeGiant = read_all(p.file(giantWalk));
    write_all(p.file("assets/models/hero.model.json"), person(1.25));
    p.ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                        {"model", "assets/models/hero.model.json"},
                        {"template", "humanoid"},
                        {"overwrite", true}});
    const Json r = p.ok("assets.regenerate", {{"stale", true}});
    CHECK(r["count"].get<int>() >= 2);
    CHECK(read_all(p.file(walk)) != before);
    CHECK(read_all(p.file(giantWalk)) != beforeGiant);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    CHECK(p.manifest()["assets"][walk]["provenance"]["recipe"]["command"] == "anim3d.generate");

    // a hand edit keeps the record but drops the recipe, so regenerate never overwrites the edit
    p.ok("anim3d.set_keys",
         {{"path", walk}, {"bone", "spine_1"}, {"keys", Json::array({{{"t", 0}, {"value", {5, 0, 0}}}})}});
    const Json edited = p.manifest()["assets"][walk]["provenance"];
    CHECK_FALSE(edited.contains("recipe"));
    CHECK(edited["kind"] == "anim3d");
    CHECK(contains(edited["notes"].get<std::string>(), "Edited by hand"));

    // a clip made key by key gets an "original" record without a recipe
    p.ok("anim3d.create", {{"path", "anim/blank.anim.json"}});
    const Json blank = p.manifest()["assets"]["anim/blank.anim.json"]["provenance"];
    CHECK(blank["origin"] == "original");
    CHECK(blank["ai"] == false);
    CHECK_FALSE(blank.contains("recipe"));
}

TEST_CASE("anim3d writing commands are not read-only, check assets.json before they write, and restore puts the clip's "
          "record back too") {
    RigProject p;
    for (const char* cmd : {"anim3d.create", "anim3d.set_keys", "anim3d.remove_track", "anim3d.restore",
                            "anim3d.move_keys", "anim3d.remove_keys", "anim3d.set_interp", "anim3d.set_clip",
                            "anim3d.add_event", "anim3d.set_event", "anim3d.remove_event", "anim3d.mirror_pose",
                            "anim3d.generate", "anim3d.retarget", "ik3d.key", "anim3d.motion_db"})
        CHECK_MESSAGE(p.registry.info(cmd)->readOnly == false, cmd << " writes files");
    for (const char* cmd : {"anim3d.info", "anim3d.generators", "ik3d.check", "ik3d.solve", "anim3d.motion_db_info"})
        CHECK_MESSAGE(p.registry.info(cmd)->readOnly, cmd);
    // the preview may keep a picture at a caller's path: {read,state}, so not read-only (M92.1b2a)
    CHECK_FALSE(p.registry.info("anim3d.preview")->readOnly);

    // a broken assets.json: the command fails and no file changed
    const std::string walk = "anim/hero_walk.anim.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    const std::string clipBefore = read_all(p.file(walk));
    const std::string manifest = read_all(p.file("assets.json"));
    write_all(p.file("assets.json"), "[1, 2");
    const std::string err = p.error_text("anim3d.set_clip", {{"path", walk}, {"loop", false}});
    CHECK(contains(err, "assets.json"));
    CHECK(read_all(p.file(walk)) == clipBefore);
    CHECK(contains(p.error_text("anim3d.create", {{"path", "anim/x.anim.json"}}), "assets.json"));
    CHECK_FALSE(p.exists("anim/x.anim.json"));
    CHECK(contains(p.error_text("anim3d.restore", {{"path", walk}, {"clip", nullptr}}), "assets.json"));
    CHECK(p.exists(walk));
    write_all(p.file("assets.json"), manifest);

    // an edit drops the recipe; its undo puts the clip AND the record (recipe included) back, with no "Edited by hand" note
    const Json recorded = p.manifest()["assets"][walk]["provenance"];
    REQUIRE(recorded.contains("recipe"));
    const Json edit = p.ok("anim3d.set_clip", {{"path", walk}, {"loop", false}});
    CHECK_FALSE(p.manifest()["assets"][walk]["provenance"].contains("recipe"));
    const Json redo = p.ok("anim3d.restore", edit["undo"]["args"]);
    CHECK(read_all(p.file(walk)) == clipBefore);
    CHECK(p.manifest()["assets"][walk]["provenance"] == recorded);
    // and the redo goes forward again
    p.ok("anim3d.restore", redo["undo"]["args"]);
    CHECK_FALSE(p.manifest()["assets"][walk]["provenance"].contains("recipe"));
    CHECK(p.clip(walk)["loop"] == false);

    // deleting a clip (clip: null) removes its record; the undo of the delete brings both back
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "idle"}, {"out", "anim/hero_idle.anim.json"}});
    const Json idleRecord = p.manifest()["assets"]["anim/hero_idle.anim.json"]["provenance"];
    const Json deleted = p.ok("anim3d.restore", {{"path", "anim/hero_idle.anim.json"}, {"clip", nullptr}});
    CHECK_FALSE(p.exists("anim/hero_idle.anim.json"));
    CHECK_FALSE(p.manifest()["assets"].contains("anim/hero_idle.anim.json"));
    p.ok("anim3d.restore", deleted["undo"]["args"]);
    CHECK(p.exists("anim/hero_idle.anim.json"));
    CHECK(p.manifest()["assets"]["anim/hero_idle.anim.json"]["provenance"] == idleRecord);

    // `provenance` needs what assets.schema.json requires; with a null clip it is ignored and the result says so
    const Json clip = p.clip("anim/hero_idle.anim.json");
    CHECK(contains(p.error_text("anim3d.restore", {{"path", "anim/hero_idle.anim.json"},
                                                   {"clip", clip},
                                                   {"provenance", {{"origin", "madeup"}, {"date", "2026-01-01"}}}}),
                   "/provenance/origin"));
    CHECK(contains(
        p.error_text("anim3d.restore",
                     {{"path", "anim/hero_idle.anim.json"}, {"clip", clip}, {"provenance", {{"origin", "original"}}}}),
        "/provenance/date"));
    CHECK(p.manifest()["assets"]["anim/hero_idle.anim.json"]["provenance"] == idleRecord);
    const Json ignored =
        p.ok("anim3d.restore", {{"path", "anim/hero_idle.anim.json"}, {"clip", nullptr}, {"provenance", idleRecord}});
    CHECK(ignored.contains("warnings"));
    CHECK_FALSE(p.manifest()["assets"].contains("anim/hero_idle.anim.json"));
}

TEST_CASE(
    "anim.check reads a 3D clip: a sliding foot gives foot_skate with the anim3d.clean hint, a generated walk gives "
    "none, and a bone the rig lacks or a missing rig is reported") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    // anim.check is an authoring command: an Engine on the same project folder runs it.
    authoring::install();
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"Check","id":"com.example.check","mainScene":"scenes/main.scene.json"})");
    write_all(p.file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
    EngineConfig cfg;
    cfg.projectDir = p.dir;
    cfg.headless = true;
    cfg.hotReload = false;
    Engine engine;
    std::string initError;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &initError), initError);
    auto check = [&](const Json& args) {
        CommandResult r = engine.commands().call("anim.check", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };

    // A clean generated walk: no finding at all, and it is not an invalid_clip any more.
    const Json clean = check({{"path", "anim/hero_walk.anim.json"}, {"rig", kHero}});
    CHECK_MESSAGE(clean["findings"].empty(), clean.dump());
    CHECK(clean["ok"] == true);

    // Nor in the get-up clips, whose hands and feet carry contacts too.
    for (const char* kind : {"get_up_front", "get_up_back"}) {
        const std::string out = std::string("anim/hero_") + kind + ".anim.json";
        p.ok("anim3d.generate", {{"rig", kHero}, {"kind", kind}, {"out", out}});
        const Json got = check({{"path", out}, {"rig", kHero}});
        CHECK_MESSAGE(got["findings"].empty(), got.dump());
    }

    // The same clip with the ground not moving under the feet: every planted foot now slides.
    Json slide = p.clip("anim/hero_walk.anim.json");
    REQUIRE(slide["groundSpeed"].get<double>() > 0.5);
    slide["groundSpeed"] = 0.0;
    slide["rig"] = kHero;
    write_all(p.file("anim/slide.anim.json"), slide.dump(1));
    const Json r = check({{"path", "anim/slide.anim.json"}});  // the rig comes from the clip
    bool skate = false;
    for (const Json& f : r["findings"])
        if (f["kind"] == "foot_skate") {
            skate = true;
            CHECK(f["severity"] == "error");
            CHECK(f["part"].get<std::string>().rfind("foot", 0) == 0);
            const std::string hint = f["hint"].get<std::string>();
            CHECK(contains(hint, "anim3d.clean {\"path\":\"anim/slide.anim.json\""));
            CHECK(contains(hint, "lockFeet"));
            CHECK(contains(f["message"].get<std::string>(), "between t="));
        }
    CHECK_MESSAGE(skate, r.dump());
    CHECK(r["ok"] == false);

    // anim3d.clean's output is the fix: the check no longer finds foot_skate.
    const CommandResult fixed = p.call(
        "anim3d.clean", {{"path", "anim/slide.anim.json"}, {"out", "anim/slide_clean.anim.json"}, {"lockFeet", true}});
    REQUIRE_MESSAGE(fixed.ok, fixed.error.dump());
    {
        const Json again = check({{"path", "anim/slide_clean.anim.json"}, {"rig", kHero}});
        for (const Json& f : again["findings"]) CHECK(f["kind"] != "foot_skate");
    }

    // A contact on a bone the rig lacks is a note, never a misaligned finding; no rig at all is a note too.
    Json odd = p.clip("anim/hero_walk.anim.json");
    odd.erase("rig");
    odd["contacts"].push_back({{"bone", "tentacle_l"}, {"from", 0.1}, {"to", 0.3}});
    write_all(p.file("anim/odd.anim.json"), odd.dump(1));
    const Json norig = check({{"path", "anim/odd.anim.json"}});
    CHECK(contains(norig["notes"].dump(), "no rig found"));
    const Json unk = check({{"path", "anim/odd.anim.json"}, {"rig", kHero}});
    CHECK(contains(unk["notes"].dump(), "tentacle_l"));
    for (const Json& f : unk["findings"]) CHECK(f["kind"] != "foot_skate");

    // A rig argument that is not a rig teaches.
    const CommandResult bad =
        engine.commands().call("anim.check", {{"path", "anim/slide.anim.json"}, {"rig", "assets/models/nope.rig.glb"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(bad.error.dump(), "is not a baked rig"));
}

TEST_CASE("anim.check foot_skate: a toe contact is judged by its leg, a contact across the loop end says so, the hint "
          "asks to "
          "overwrite a cleaned file that exists, a .RIG.JSON resolves through its output path and a rig that fails to "
          "load is "
          "named") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    authoring::install();
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"Check","id":"com.example.check","mainScene":"scenes/main.scene.json"})");
    write_all(p.file("scenes/main.scene.json"),
              R"({"format":"factoria.scene/1","entities":[{"id":"hero","name":"hero","components":{
                  "Animator":{},"MeshRenderer":{"mesh":"assets/models/hero.rig.glb"}}}]})");
    EngineConfig cfg;
    cfg.projectDir = p.dir;
    cfg.headless = true;
    cfg.hotReload = false;
    Engine engine;
    std::string initError;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &initError), initError);
    auto check = [&](const Json& args) {
        CommandResult r = engine.commands().call("anim.check", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };
    auto skates = [](const Json& r) {
        std::vector<Json> out;
        for (const Json& f : r["findings"])
            if (f["kind"] == "foot_skate") out.push_back(f);
        return out;
    };

    const std::string bytesText = read_all(p.file(kHero));
    auto sk = parse_skeleton(std::vector<std::uint8_t>(bytesText.begin(), bytesText.end()), kHero);
    REQUIRE(sk.ok());
    const Rig3D rig = make_rig3d(*sk);
    const int toe = rig.find("toe_l"), foot = rig.find("foot_l"), shin = rig.find("shin_l"),
              thigh = rig.find("thigh_l");
    REQUIRE((toe >= 0 && foot >= 0 && shin >= 0 && thigh >= 0));
    auto dist = [&](int a, int b) { return length(rig.rest_head(a) - rig.rest_head(b)); };
    const double leg = double(dist(foot, shin) + dist(shin, thigh));

    // The ground does not move under the feet: whatever the contact says, the bone slides.
    Json slide = p.clip("anim/hero_walk.anim.json");
    const double d = slide["duration"].get<double>();
    slide["groundSpeed"] = 0.0;
    slide["rig"] = kHero;
    auto write_with = [&](const std::string& rel, const char* bone, double from, double to) {
        Json c = slide;
        c["contacts"] = Json::array({{{"bone", bone}, {"from", from}, {"to", to}}});
        write_all(p.file(rel), c.dump(1));
    };

    // 1. A toe: the slide is a part of the whole leg (thigh, shin, foot), not of the toe and the shin.
    write_with("anim/toe.anim.json", "toe_l", 0.0, d * 0.5);
    const auto toeSkate = skates(check({{"path", "anim/toe.anim.json"}}));
    REQUIRE(toeSkate.size() == 1);
    const std::string msg = toeSkate[0]["message"].get<std::string>();
    const std::size_t at = msg.find("slides up to ");
    REQUIRE(at != std::string::npos);
    double units = 0, percent = 0;
    REQUIRE(std::sscanf(msg.c_str() + at, "slides up to %lf units (%lf%% of its leg)", &units, &percent) == 2);
    REQUIRE(percent > 0.0);
    CHECK(units / (percent / 100.0) == doctest::Approx(leg).epsilon(0.02));

    // 2. A contact that runs across the loop end says so; one that does not, does not.
    write_with("anim/wrap.anim.json", "foot_l", d * 0.8, d * 0.3);
    const auto wrapSkate = skates(check({{"path", "anim/wrap.anim.json"}}));
    REQUIRE(wrapSkate.size() == 1);
    CHECK(contains(wrapSkate[0]["message"].get<std::string>(), "(the contact runs across the loop end)"));
    write_with("anim/plain.anim.json", "foot_l", d * 0.1, d * 0.4);
    const auto plainSkate = skates(check({{"path", "anim/plain.anim.json"}}));
    REQUIRE(plainSkate.size() == 1);
    CHECK_FALSE(contains(plainSkate[0]["message"].get<std::string>(), "loop end"));

    // 3. The hint writes the cleaned copy next to the clip; once it exists the hint says `overwrite`.
    CHECK_FALSE(contains(plainSkate[0]["hint"].get<std::string>(), "\"overwrite\""));
    write_all(p.file("anim/plain_clean.anim.json"), "{}");
    const auto again = skates(check({{"path", "anim/plain.anim.json"}}));
    REQUIRE(again.size() == 1);
    CHECK(contains(again[0]["hint"].get<std::string>(), "\"out\":\"anim/plain_clean.anim.json\""));
    CHECK(contains(again[0]["hint"].get<std::string>(), "\"overwrite\":true"));

    // 4. A rig document with the suffix in upper case resolves to the .rig.glb its `output.path` names.
    write_all(p.file("assets/models/alt.RIG.JSON"),
              R"({"format":"factoria.rig/1","model":"assets/models/hero.model.json","template":"humanoid","options":{},
                  "output":{"path":"assets/models/hero.rig.glb"}})");
    slide.erase("rig");
    write_all(p.file("anim/norig.anim.json"), slide.dump(1));
    {
        Json c = slide;
        c["contacts"] = Json::array({{{"bone", "foot_l"}, {"from", d * 0.1}, {"to", d * 0.4}}});
        write_all(p.file("anim/norig.anim.json"), c.dump(1));
    }
    const Json viaDoc = check({{"path", "anim/norig.anim.json"}, {"rig", "assets/models/alt.RIG.JSON"}});
    CHECK(viaDoc["notes"].empty());
    CHECK(skates(viaDoc).size() == 1);

    // 5. The rigs that are not asked for by name are tried in turn: one that fails to load is skipped for the next, and when none
    // loads the note lists each of them with its reason.
    {
        Json c = slide;
        c["rig"] = "assets/models/gone.rig.glb";
        c["contacts"] = Json::array({{{"bone", "foot_l"}, {"from", d * 0.1}, {"to", d * 0.4}}});
        write_all(p.file("anim/gone.anim.json"), c.dump(1));
    }
    const Json viaEntity = check({{"entity", "hero"}, {"path", "anim/gone.anim.json"}});
    CHECK(viaEntity["notes"].empty());  // the entity's mesh took over from the clip's missing rig
    CHECK(skates(viaEntity).size() == 1);
    const Json none = check({{"path", "anim/gone.anim.json"}});
    REQUIRE(none["notes"].size() == 1);
    const std::string note = none["notes"][0].get<std::string>();
    CHECK(contains(note, "no rig found"));
    CHECK(contains(note, "assets/models/gone.rig.glb"));
    CHECK(skates(none).empty());
}

TEST_CASE("anim.check on 3D clips: loop_jump across +-180 and with a flipped quaternion sign, no_change, unknown_part "
          "once per "
          "bone, the rig of an entity's mesh, a note when there is no rig, and a hint that parses as JSON") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    authoring::install();
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"Check","id":"com.example.check","mainScene":"scenes/main.scene.json"})");
    write_all(p.file("scenes/main.scene.json"),
              R"({"format":"factoria.scene/1","entities":[{"id":"hero","name":"hero","components":{
                  "Animator":{},"MeshRenderer":{"mesh":"assets/models/hero.rig.glb"}}}]})");
    EngineConfig cfg;
    cfg.projectDir = p.dir;
    cfg.headless = true;
    cfg.hotReload = false;
    Engine engine;
    std::string initError;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &initError), initError);
    auto check = [&](const Json& args) {
        CommandResult r = engine.commands().call("anim.check", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };
    auto kinds = [](const Json& r, const std::string& kind, const std::string& track = "") {
        int n = 0;
        for (const Json& f : r["findings"])
            if (f["kind"] == kind && (track.empty() || f["track"] == track)) ++n;
        return n;
    };

    const Json walk = p.clip("anim/hero_walk.anim.json");
    const std::string bone = walk["tracks"][0]["bone"].get<std::string>();
    const double d = walk["duration"].get<double>();
    auto track = [&](const std::string& channel, std::initializer_list<std::pair<double, Json>> keys) {
        Json k = Json::array();
        for (const auto& [t, v] : keys) k.push_back({{"t", t}, {"value", v}});
        return Json{{"bone", bone}, {"channel", channel}, {"keys", k}};
    };
    auto write_clip = [&](const std::string& rel, Json tracks, bool quat) {
        Json c = walk;
        c["tracks"] = tracks;
        c["contacts"] = Json::array();
        c["events"] = Json::array();
        c["groundSpeed"] = 0.0;
        c["loop"] = true;
        c.erase("rig");
        if (quat) c["rotation"] = "quat";
        write_all(p.file(rel), c.dump(1));
    };

    // euler: 178 -> -177 is a 5 degree jump across +-180; 180 -> -180 is none.
    write_clip("anim/euler.anim.json",
               Json::array({track("rotation", {{0.0, Json::array({178, 0, 0})},
                                               {d * 0.5, Json::array({-170, 0, 0})},
                                               {d, Json::array({-177, 0, 0})}})}),
               false);
    CHECK(kinds(check({{"path", "anim/euler.anim.json"}, {"rig", kHero}}), "loop_jump") == 1);
    write_clip("anim/euler_ok.anim.json",
               Json::array({track("rotation", {{0.0, Json::array({180, 0, 0})},
                                               {d * 0.5, Json::array({170, 0, 0})},
                                               {d, Json::array({-180, 0, 0})}})}),
               false);
    CHECK(kinds(check({{"path", "anim/euler_ok.anim.json"}, {"rig", kHero}}), "loop_jump") == 0);
    // quaternion: q and -q are the same rotation, so a sign flip at the end is no jump.
    write_clip("anim/quat.anim.json",
               Json::array({track("rotation", {{0.0, Json::array({0, 0, 0, 1})},
                                               {d * 0.5, Json::array({0, 0.38268343, 0, 0.92387953})},
                                               {d, Json::array({0, 0, 0, -1})}})}),
               true);
    CHECK(kinds(check({{"path", "anim/quat.anim.json"}, {"rig", kHero}}), "loop_jump") == 0);

    // no_change, and one unknown_part per bone however many tracks name it.
    Json tracks = Json::array({track("translation", {{0.0, Json::array({0, 1, 0})}, {d, Json::array({0, 1, 0})}}),
                               track("rotation", {{0.0, Json::array({0, 0, 0})}, {d, Json::array({0, 0, 0})}})});
    for (const char* channel : {"rotation", "translation"}) {
        Json t = track(channel, {{0.0, Json::array({0, 0, 0})}, {d, Json::array({1, 0, 0})}});
        t["bone"] = "tentacle";
        tracks.push_back(t);
    }
    write_clip("anim/odd.anim.json", tracks, false);
    const Json odd = check({{"path", "anim/odd.anim.json"}, {"rig", kHero}});
    CHECK(kinds(odd, "no_change") == 2);
    CHECK(kinds(odd, "unknown_part") == 1);
    for (const Json& f : odd["findings"])
        if (f["kind"] == "unknown_part") CHECK(f["part"] == "tentacle");

    // no rig anywhere: a note, also for a clip without contacts.
    const Json norig = check({{"path", "anim/odd.anim.json"}});
    CHECK(contains(norig["notes"].dump(), "no rig found"));
    CHECK(kinds(norig, "unknown_part") == 0);

    // The entity path: no rig argument, no rig in the clip, Animator.model empty: the MeshRenderer's model is the rig.
    Json slide = walk;
    slide.erase("rig");
    slide["groundSpeed"] = 0.0;
    write_all(p.file("anim/slide.anim.json"), slide.dump(1));
    const Json viaMesh = check({{"entity", "hero"}, {"path", "anim/slide.anim.json"}});
    CHECK(viaMesh["notes"].empty());
    REQUIRE(kinds(viaMesh, "foot_skate") > 0);
    for (const Json& f : viaMesh["findings"])
        if (f["kind"] == "foot_skate") {
            const std::string hint = f["hint"].get<std::string>();
            const std::size_t brace = hint.find('{');
            REQUIRE(brace != std::string::npos);
            const Json call = Json::parse(hint.substr(brace, hint.rfind('}') - brace + 1));
            CHECK(call["path"] == "anim/slide.anim.json");
            CHECK(call["rig"] == kHero);  // the rig that was measured, since the clip names none
            CHECK(call["lockFeet"] == true);
        }
}

namespace {

std::uint32_t read32(const std::string& s, std::size_t at) {
    std::uint32_t v = 0;
    for (int i = 3; i >= 0; --i) v = (v << 8) | std::uint8_t(s[at + std::size_t(i)]);
    return v;
}
void write32(std::string& s, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) s.push_back(char((v >> (8 * i)) & 0xff));
}
void write_floats(std::string& bin, const std::vector<float>& values) {
    for (float f : values) {
        std::uint32_t bits;
        std::memcpy(&bits, &f, 4);
        write32(bin, bits);
    }
}

// A copy of a baked rig .glb that also carries one glTF animation: a noisy 1 s swing of both thighs (30 fps, a rotation about X
// with noise of about a degree) and a root that bobs. Nodes are found by their names, which rig.bake sets to the bone names.
void add_gltf_walk(const std::filesystem::path& from, const std::filesystem::path& to, const std::string& animName) {
    const std::string glb = read_all(from);
    REQUIRE(glb.size() > 28);
    const std::uint32_t jsonLen = read32(glb, 12);
    Json doc = parse_json(glb.substr(20, jsonLen), "rig.glb").value();
    const std::size_t binAt = 20 + jsonLen;
    REQUIRE(binAt + 8 <= glb.size());
    const std::uint32_t binLen = read32(glb, binAt);
    std::string bin = glb.substr(binAt + 8, binLen);
    auto node_of = [&](const std::string& name) {
        for (std::size_t i = 0; i < doc["nodes"].size(); ++i)
            if (doc["nodes"][i].value("name", std::string()) == name) return int(i);
        FAIL("no node " << name);
        return -1;
    };
    const int frames = 31;
    std::vector<float> times, thighL, thighR, rootPos;
    for (int i = 0; i < frames; ++i) {
        const float t = float(i) / 30.0f;
        times.push_back(t);
        const float noiseL = 0.017f * std::sin(float(i) * 7.3f), noiseR = 0.017f * std::cos(float(i) * 5.1f);
        const float aL = 0.5f * std::sin(t * 6.2831853f) + noiseL, aR = -0.5f * std::sin(t * 6.2831853f) + noiseR;
        thighL.insert(thighL.end(), {std::sin(aL / 2), 0, 0, std::cos(aL / 2)});
        thighR.insert(thighR.end(), {std::sin(aR / 2), 0, 0, std::cos(aR / 2)});
        const float y = 0.02f * std::sin(t * 12.566371f);
        rootPos.insert(rootPos.end(), {0, y, 0});
    }
    Json animation = {{"name", animName}, {"channels", Json::array()}, {"samplers", Json::array()}};
    auto add_accessor = [&](const std::vector<float>& values, const char* type, int comps) {
        while (bin.size() % 4) bin.push_back('\0');
        doc["bufferViews"].push_back({{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", values.size() * 4}});
        write_floats(bin, values);
        doc["accessors"].push_back({{"bufferView", doc["bufferViews"].size() - 1},
                                    {"componentType", 5126},
                                    {"count", values.size() / std::size_t(comps)},
                                    {"type", type}});
        return int(doc["accessors"].size() - 1);
    };
    const int timeAcc = add_accessor(times, "SCALAR", 1);
    auto add_channel = [&](const std::string& bone, const char* path, const std::vector<float>& values,
                           const char* type, int comps) {
        const int out = add_accessor(values, type, comps);
        animation["samplers"].push_back({{"input", timeAcc}, {"output", out}, {"interpolation", "LINEAR"}});
        animation["channels"].push_back(
            {{"sampler", animation["samplers"].size() - 1}, {"target", {{"node", node_of(bone)}, {"path", path}}}});
    };
    add_channel("thigh_l", "rotation", thighL, "VEC4", 4);
    add_channel("thigh_r", "rotation", thighR, "VEC4", 4);
    const Json rest = doc["nodes"][std::size_t(node_of("root"))];
    std::vector<float> rootAbs;
    for (std::size_t i = 0; i < rootPos.size(); i += 3) {
        const Json t = rest.value("translation", Json::array({0, 0, 0}));
        rootAbs.insert(rootAbs.end(),
                       {t[0].get<float>() + rootPos[i], t[1].get<float>() + rootPos[i + 1], t[2].get<float>()});
    }
    add_channel("root", "translation", rootAbs, "VEC3", 3);
    doc["animations"] = Json::array({animation});
    if (!doc.contains("buffers") || doc["buffers"].empty()) doc["buffers"] = Json::array({Json::object()});
    while (bin.size() % 4) bin.push_back('\0');
    doc["buffers"][0] = {{"byteLength", bin.size()}};
    std::string json = doc.dump();
    while (json.size() % 4) json.push_back(' ');
    std::string out = "glTF";
    write32(out, 2);
    write32(out, std::uint32_t(12 + 8 + json.size() + 8 + bin.size()));
    write32(out, std::uint32_t(json.size()));
    write32(out, 0x4E4F534Au);
    out += json;
    write32(out, std::uint32_t(bin.size()));
    write32(out, 0x004E4942u);
    out += bin;
    write_all(to, out);
}

}  // namespace

TEST_CASE("anim3d.clean cleans a noisy clip file: a report, a clip that reads back, the same bytes twice, undo and "
          "regenerate") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
    Json noisy = p.clip("anim/hero_walk.anim.json");
    int n = 0;
    for (Json& track : noisy["tracks"])
        if (track.value("channel", std::string("rotation")) == "rotation")
            for (Json& key : track["keys"])
                for (Json& v : key["value"]) v = v.get<double>() + 1.2 * std::sin(double(++n) * 1.7);
    write_all(p.file("anim/noisy.anim.json"), noisy.dump());

    const Json r = p.ok(
        "anim3d.clean",
        {{"path", "anim/noisy.anim.json"}, {"rig", kHero}, {"jitter", 0.6}, {"lockFeet", true}, {"errorBudget", 1.0}});
    CHECK(r["path"] == "anim/noisy_clean.anim.json");
    CHECK(r["report"]["keysBefore"].get<int>() > 0);
    CHECK(r["report"]["keysAfter"].get<int>() > 0);
    CHECK(r["report"].contains("footSkateBefore"));
    REQUIRE(r.contains("$image"));
    const Image pic = read_png(r["$image"]["path"].get<std::string>());
    CHECK(pic.width == r["picture"]["width"].get<int>());
    CHECK(pic.height == r["picture"]["height"].get<int>());
    CHECK(p.clip("anim/noisy_clean.anim.json")["rig"] == kHero);
    CHECK(p.manifest()["assets"]["anim/noisy_clean.anim.json"]["provenance"]["recipe"]["command"] == "anim3d.clean");

    // the same call writes the same bytes (and the picture is the same too)
    const std::string first = read_all(p.file("anim/noisy_clean.anim.json"));
    const Json again = p.ok("anim3d.clean", {{"path", "anim/noisy.anim.json"},
                                             {"rig", kHero},
                                             {"jitter", 0.6},
                                             {"lockFeet", true},
                                             {"errorBudget", 1.0},
                                             {"overwrite", true}});
    CHECK(read_all(p.file("anim/noisy_clean.anim.json")) == first);
    CHECK(read_all(again["$image"]["path"].get<std::string>()) == read_all(r["$image"]["path"].get<std::string>()));
    CHECK(contains(p.error_text("anim3d.clean", {{"path", "anim/noisy.anim.json"}, {"rig", kHero}}), "overwrite"));

    // the recipe makes it again
    write_all(p.file("anim/noisy_clean.anim.json"), "spoiled");
    p.ok("assets.regenerate", {{"path", "anim/noisy_clean.anim.json"}});
    CHECK(read_all(p.file("anim/noisy_clean.anim.json")) == first);

    // undo of a first write deletes the file
    const Json fresh =
        p.ok("anim3d.clean", {{"path", "anim/noisy.anim.json"}, {"rig", kHero}, {"out", "anim/other.anim.json"}});
    CHECK(p.exists("anim/other.anim.json"));
    p.ok(fresh["undo"]["command"].get<std::string>(), fresh["undo"]["args"]);
    CHECK_FALSE(p.exists("anim/other.anim.json"));

    // a clip with no contacts cannot lock feet; a glb needs `clip`; a clip file does not take one
    p.ok("anim3d.create", {{"path", "anim/blank.anim.json"}, {"rig", kHero}});
    CHECK(contains(p.error_text("anim3d.clean", {{"path", "anim/blank.anim.json"}, {"lockFeet", true}}), "contact"));
    CHECK(contains(p.error_text("anim3d.clean", {{"path", kHero}}), "clip"));
    CHECK(contains(p.error_text("anim3d.clean", {{"path", "anim/noisy.anim.json"}, {"clip", "Walk"}}), "clip"));
}

TEST_CASE("anim3d.clean turns a glTF animation of a .glb into a clip, with a teaching error for a wrong name") {
    RigProject p;
    add_gltf_walk(p.file(kHero), p.file("assets/models/hero_anim.glb"), "Walk");
    const std::string glb = "assets/models/hero_anim.glb";
    const Json r = p.ok("anim3d.clean", {{"path", glb}, {"clip", "Walk"}, {"jitter", 0.4}, {"errorBudget", 1.0}});
    CHECK(r["path"] == "anim/hero_anim_Walk.anim.json");
    CHECK(r["rotation"] == "quat");
    CHECK(r["report"]["keysBefore"].get<int>() >= 3 * 31);  // 2 thigh tracks of 31 keys, the root's translation, ...
    CHECK(r["report"]["keysAfter"].get<int>() < r["report"]["keysBefore"].get<int>());
    const Json clip = p.clip("anim/hero_anim_Walk.anim.json");
    CHECK(clip["rotation"] == "quat");
    CHECK(clip["rig"] == glb);
    REQUIRE(r.contains("$image"));
    CHECK_FALSE(read_all(r["$image"]["path"].get<std::string>()).empty());

    const std::string first = read_all(p.file("anim/hero_anim_Walk.anim.json"));
    p.ok("anim3d.clean", {{"path", glb}, {"clip", "Walk"}, {"jitter", 0.4}, {"errorBudget", 1.0}, {"overwrite", true}});
    CHECK(read_all(p.file("anim/hero_anim_Walk.anim.json")) == first);
    write_all(p.file("anim/hero_anim_Walk.anim.json"), "spoiled");
    p.ok("assets.regenerate", {{"path", "anim/hero_anim_Walk.anim.json"}});
    CHECK(read_all(p.file("anim/hero_anim_Walk.anim.json")) == first);

    // the animation name is checked with did-you-mean and the list of animations
    const std::string wrong = p.error_text("anim3d.clean", {{"path", glb}, {"clip", "Wlak"}});
    CHECK(contains(wrong, "Walk"));
    // a glTF animation has no contacts: locking feet asks for detectContacts
    CHECK(contains(p.error_text("anim3d.clean",
                                {{"path", glb}, {"clip", "Walk"}, {"lockFeet", true}, {"out", "anim/z.anim.json"}}),
                   "detectContacts"));
}

TEST_CASE(
    "anim3d.clean reads the animation from `path` and carries it onto another baked rig (`rig`), recipe included") {
    RigProject p;
    add_gltf_walk(p.file(kHero), p.file("assets/models/hero_anim.glb"), "Walk");
    const std::string glb = "assets/models/hero_anim.glb";
    // the giant's .glb has no animations: the clip is found in `path` all the same
    const Json r = p.ok("anim3d.clean", {{"path", glb},
                                         {"rig", kGiant},
                                         {"clip", "Walk"},
                                         {"out", "anim/giant_walk.anim.json"},
                                         {"jitter", 0.4},
                                         {"errorBudget", 1.0},
                                         {"frames", 3}});
    const Json clip = p.clip("anim/giant_walk.anim.json");
    CHECK(clip["rig"] == kGiant);
    CHECK(clip["rotation"] == "quat");
    CHECK(r["report"]["keysBefore"].get<int>() >= 3 * 31);
    {
        const Json m = p.manifest();  // kept alive: a range-for over a part of a temporary would dangle
        std::set<std::string> inputs;
        for (const Json& in : m["assets"]["anim/giant_walk.anim.json"]["provenance"]["recipe"]["inputs"])
            inputs.insert(in["path"].get<std::string>());
        CHECK(inputs == std::set<std::string>{glb, kGiant});  // the .glb and the target rig are both inputs
    }
    CHECK(p.manifest().dump().find("previewOut") == std::string::npos);
    CHECK(p.manifest().dump().find("\"frames\"") == std::string::npos);
    const std::string first = read_all(p.file("anim/giant_walk.anim.json"));
    write_all(p.file("anim/giant_walk.anim.json"), "spoiled");
    p.ok("assets.regenerate", {{"path", "anim/giant_walk.anim.json"}});
    CHECK(read_all(p.file("anim/giant_walk.anim.json")) == first);
}

TEST_CASE(
    "anim3d edit commands address a weights track by node and target: set, move, ease, remove keys and the track, "
    "each with an undo") {
    RigProject p;
    const std::string rel = "anim/shapes.anim.json";
    p.ok("anim3d.create", {{"path", rel}, {"duration", 1.0}, {"rig", kHero}});
    auto weights_keys = [&](const std::string& target) {
        const Json clip = p.clip(rel);
        for (const Json& t : clip["tracks"])
            if (t.value("channel", "") == "weights" && t.value("target", "") == target) return t["keys"];
        return Json::array();
    };
    // a weights track needs `target`; the other channels refuse it
    CHECK(contains(p.error_text("anim3d.set_keys", {{"path", rel},
                                                    {"bone", "face"},
                                                    {"channel", "weights"},
                                                    {"keys", Json::array({{{"t", 0.0}, {"value", 0.5}}})}}),
                   "needs the name of one morph target"));
    CHECK(contains(p.error_text("anim3d.set_keys", {{"path", rel},
                                                    {"bone", "thigh_l"},
                                                    {"target", "smile"},
                                                    {"keys", Json::array({{{"t", 0.0}, {"value", {0, 0, 0}}}})}}),
                   "only applies to the weights channel"));
    // the node that carries the mesh is not a bone of the rig: `rig` does not check it for a weights track
    const Json made = p.ok(
        "anim3d.set_keys",
        {{"path", rel},
         {"bone", "face"},
         {"channel", "weights"},
         {"target", "smile"},
         {"rig", kHero},
         {"keys",
          Json::array({{{"t", 0.0}, {"value", 0.0}}, {{"t", 0.5}, {"value", 1.0}}, {{"t", 1.0}, {"value", 0.25}}})}});
    CHECK(made["added"] == 3);
    CHECK(made["keys"] == 3);
    CHECK(made["undo"]["command"] == "anim3d.restore");
    p.ok("anim3d.set_keys", {{"path", rel},
                             {"bone", "face"},
                             {"channel", "weights"},
                             {"target", "blink"},
                             {"keys", Json::array({{{"t", 0.2}, {"value", 1.0}}})}});
    // two targets of one node are two tracks, told apart by `target`
    CHECK(weights_keys("smile").size() == 3);
    CHECK(weights_keys("blink").size() == 1);
    CHECK(weights_keys("smile")[1]["value"].get<double>() == doctest::Approx(1.0));
    const Json info = p.ok("anim3d.info", {{"path", rel}});
    int shown = 0;
    for (const Json& t : info["trackList"])
        if (t["channel"] == "weights") {
            ++shown;
            CHECK(t.contains("target"));
        }
    CHECK(shown == 2);

    // move: only the key of the named target moves
    const Json moved =
        p.ok("anim3d.move_keys",
             {{"path", rel},
              {"keys", Json::array({{{"bone", "face"}, {"channel", "weights"}, {"target", "smile"}, {"t", 0.5}}})},
              {"dt", 0.25}});
    CHECK(moved["moved"] == 1);
    CHECK(weights_keys("smile")[1]["t"].get<double>() == doctest::Approx(0.75));
    CHECK(weights_keys("blink")[0]["t"].get<double>() == doctest::Approx(0.2));
    CHECK(contains(
        p.error_text(
            "anim3d.move_keys",
            {{"path", rel},
             {"keys", Json::array({{{"bone", "face"}, {"channel", "weights"}, {"target", "smile"}, {"t", 0.2}}})},
             {"dt", 0.1}}),
        "no key at t=0.2"));
    CHECK(contains(p.error_text("anim3d.move_keys",
                                {{"path", rel},
                                 {"keys", Json::array({{{"bone", "face"}, {"channel", "weights"}, {"t", 0.5}}})},
                                 {"dt", 0.1}}),
                   "needs the name of one morph target"));
    // ease and remove
    p.ok("anim3d.set_interp",
         {{"path", rel},
          {"keys", Json::array({{{"bone", "face"}, {"channel", "weights"}, {"target", "blink"}, {"t", 0.2}}})},
          {"interp", "step"}});
    CHECK(weights_keys("blink")[0]["interp"] == "step");
    const Json removed =
        p.ok("anim3d.remove_keys",
             {{"path", rel},
              {"keys", Json::array({{{"bone", "face"}, {"channel", "weights"}, {"target", "blink"}, {"t", 0.2}}})}});
    CHECK(removed["tracksRemoved"] == 1);  // a track with no key goes away
    CHECK(weights_keys("blink").empty());
    CHECK(weights_keys("smile").size() == 3);
    // an undo puts the whole document back
    const Json undone = removed["undo"];
    p.ok(undone["command"].get<std::string>(), undone["args"]);
    CHECK(weights_keys("blink").size() == 1);
    // remove_track: one target, then (no target) every weights track of the node
    p.ok("anim3d.remove_track", {{"path", rel}, {"bone", "face"}, {"channel", "weights"}, {"target", "blink"}});
    CHECK(weights_keys("blink").empty());
    CHECK(weights_keys("smile").size() == 3);
    CHECK(contains(p.error_text("anim3d.remove_track", {{"path", rel}, {"bone", "face"}, {"target", "smile"}}),
                   "`target` needs `channel`"));
    p.ok("anim3d.remove_track", {{"path", rel}, {"bone", "face"}, {"channel", "weights"}});
    CHECK(weights_keys("smile").empty());
    CHECK(p.clip(rel)["tracks"].size() == 0);
}

TEST_CASE("anim3d.motion_db writes the database, lists the holes with ready generate calls, and notices a stale clip") {
    RigProject p;
    const std::string walk = "anim/hero_walk.anim.json", db = "anim/hero.motiondb.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    const Json r = p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"tags", {"locomotion"}}});
    CHECK(r["path"] == db);  // default: anim/<rig name>.motiondb.json
    CHECK(r["rows"].get<int>() > 20);
    CHECK(r["clips"][0]["path"] == walk);
    CHECK(r["clips"][0]["rows"] == r["rows"]);
    CHECK(r["undo"]["command"] == "anim3d.restore");

    // the file: the format, the rig, `scale` (27 positive numbers), one row of 27 numbers per entry, the tag we gave
    const Json file = p.clip(db);
    CHECK(file["format"] == "factoria.motiondb/1");
    CHECK(file["rig"] == kHero);
    REQUIRE(file["scale"].size() == 27);
    for (const Json& s : file["scale"]) CHECK(s.get<double>() >= 1e-4);
    CHECK(file["features"].size() == file["entries"]["clip"].size() * 27);
    CHECK(file["tagSets"][0].dump().find("locomotion") != std::string::npos);
    CHECK(file["clips"][0]["hash"].get<std::string>().size() == 64);
    // the same call gives the same bytes
    const std::string bytes = read_all(p.file(db));
    p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"tags", {"locomotion"}}, {"overwrite", true}});
    CHECK(read_all(p.file(db)) == bytes);

    // the record: a recipe that assets.regenerate can run again, so the file is a tracked asset
    const Json recipe = p.manifest()["assets"][db]["provenance"]["recipe"];
    CHECK(recipe["command"] == "anim3d.motion_db");
    CHECK(recipe["args"]["clips"][0] == walk);
    CHECK(recipe["inputs"].size() == 2);
    for (const ValidationIssue& e : validate_project(p.dir).errors)
        CHECK_MESSAGE(e.file != "assets.json", e.to_string());

    // the holes: every ready generate call runs and writes a clip
    const Json info = p.ok("anim3d.motion_db_info", {{"path", db}});
    CHECK(info["stale"] == false);
    CHECK(info["clips"][0]["state"] == "current");
    CHECK(info["holes"] == r["holes"]);
    std::set<std::string> kinds;
    std::vector<std::string> outs{walk};
    for (const Json& h : r["holes"]) {
        kinds.insert(h["kind"].get<std::string>());
        if (!h.contains("generate")) {
            CHECK_FALSE(h["note"].get<std::string>().empty());
            continue;
        }
        const Json made = p.ok("anim3d.generate", h["generate"]);
        outs.push_back(made["path"].get<std::string>());
    }
    CHECK(kinds.count("idle"));
    CHECK(kinds.count("run"));
    CHECK(kinds.count("turn"));
    CHECK(kinds.count("start"));
    CHECK(kinds.count("stop"));
    // with those clips in the database, no hole with a generate call is left
    const Json full = p.ok("anim3d.motion_db", {{"clips", outs}, {"rig", kHero}, {"overwrite", true}});
    for (const Json& h : full["holes"]) CHECK_FALSE(h.contains("generate"));
    CHECK(full["rows"].get<int>() > r["rows"].get<int>());

    // a clip changed after the database was built: the info and project.validate say so
    p.ok("anim3d.set_clip", {{"path", walk}, {"loop", false}});
    const Json stale = p.ok("anim3d.motion_db_info", {{"path", db}});
    CHECK(stale["stale"] == true);
    bool named = false;
    for (const Json& c : stale["clips"])
        if (c["path"] == walk) named = c["state"] == "changed";
    CHECK(named);
    bool warned = false;
    for (const ValidationIssue& w : validate_project(p.dir).warnings)
        if (w.file == db && contains(w.message, "Stale motion database") && contains(w.message, walk.c_str())) {
            warned = true;
            CHECK(contains(w.hint, "anim3d.motion_db"));
        }
    CHECK(warned);
    // a clip that is gone too
    std::filesystem::remove(p.file(walk));
    CHECK(p.ok("anim3d.motion_db_info", {{"path", db}})["clips"][0]["state"] == "missing");
    // and a damaged database is an error that names the file and the pointer
    Json broken = p.clip(db);
    broken["features"].erase(broken["features"].begin());
    write_all(p.file(db), broken.dump());
    bool errored = false;
    for (const ValidationIssue& e : validate_project(p.dir).errors)
        if (e.file == db && contains(e.message, "/features")) errored = true;
    CHECK(errored);
}

TEST_CASE("anim3d.motion_db: undo puts the previous file back, and bad arguments say what to change") {
    RigProject p;
    const std::string walk = "anim/hero_walk.anim.json", run = "anim/hero_run.anim.json",
                      db = "anim/hero.motiondb.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "run"}, {"out", run}});
    const Json first = p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}});
    const std::string firstBytes = read_all(p.file(db));
    const Json second = p.ok("anim3d.motion_db", {{"clips", {walk, run}}, {"rig", kHero}, {"overwrite", true}});
    CHECK(read_all(p.file(db)) != firstBytes);
    // undoing the second call brings the first database back, byte for byte, with its recipe
    p.ok(second["undo"]["command"].get<std::string>(), second["undo"]["args"]);
    CHECK(read_all(p.file(db)) == firstBytes);
    CHECK(p.manifest()["assets"][db]["provenance"]["recipe"]["args"]["clips"].size() == 1);
    // undoing the first deletes the file it created
    p.ok(first["undo"]["command"].get<std::string>(), first["undo"]["args"]);
    CHECK_FALSE(p.exists(db));

    CHECK(contains(p.error_text("anim3d.motion_db", {{"rig", kHero}}), "clips"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", Json::array()}, {"rig", kHero}}), "clips"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk, walk}}, {"rig", kHero}}), "/clips/1"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {"anim/nope.anim.json"}}, {"rig", kHero}}), "nope"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"out", "anim/x.json"}}),
                   ".motiondb.json"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"fps", 1000}}), "fps"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"tags", {1}}}), "/tags/0"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}, {"mirrors", true}}), "mirror"));
    p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}});
    CHECK(contains(p.error_text("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}}), "overwrite"));
}

TEST_CASE("anim3d.motion_db: assets.regenerate builds the database again after a clip changed") {
    RigProject p;
    const std::string walk = "anim/hero_walk.anim.json", db = "anim/hero.motiondb.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}});
    const std::string before = read_all(p.file(db));
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);  // nothing changed: nothing to do
    p.ok("anim3d.set_clip", {{"path", walk}, {"loop", false}});
    CHECK(p.ok("anim3d.motion_db_info", {{"path", db}})["stale"] == true);
    const Json re = p.ok("assets.regenerate", {{"stale", true}});
    CHECK(re["count"].get<int>() >= 1);
    CHECK(read_all(p.file(db)) != before);
    CHECK(p.clip(db)["clips"][0]["loop"] == false);
    CHECK(p.ok("anim3d.motion_db_info", {{"path", db}})["stale"] == false);
}

TEST_CASE(
    "anim3d.motion_db: clip paths that differ only by case are one clip, and the info skips hidden and build folders") {
    RigProject p;
    const std::string walk = "anim/hero_walk.anim.json", db = "anim/hero.motiondb.json";
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", walk}});
    const std::string err =
        p.error_text("anim3d.motion_db", {{"clips", {walk, "anim/Hero_Walk.anim.json"}}, {"rig", kHero}});
    CHECK(contains(err, "/clips/1"));
    CHECK(contains(err, "Hero_Walk"));
    CHECK(contains(err, "hero_walk"));
    p.ok("anim3d.motion_db", {{"clips", {walk}}, {"rig", kHero}});
    const std::string bytes = read_all(p.file(db));
    for (const char* extra :
         {"build/x.motiondb.json", ".hidden/y.motiondb.json", "anim/node_modules/z.motiondb.json"}) {
        std::filesystem::create_directories(std::filesystem::path(p.file(extra)).parent_path());
        write_all(p.file(extra), bytes);
    }
    const Json list = p.ok("anim3d.motion_db_info", Json::object());
    REQUIRE(list["databases"].size() == 1);
    CHECK(list["databases"][0] == db);
}
TEST_CASE("anim3d.make_additive writes a clip of its own, over the reference asked for, and refuses what cannot be") {
    RigProject p;
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/walk.anim.json"}});
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "idle"}, {"out", "anim/idle.anim.json"}});
    const Json reference = {{"clip", "anim/idle.anim.json"}, {"time", 0}};
    const std::string before = read_all(p.file("anim/walk.anim.json"));

    const Json dry =
        p.ok("anim3d.make_additive", {{"clip", "anim/walk.anim.json"}, {"reference", reference}, {"dryRun", true}});
    CHECK(dry["path"] == "anim/walk_additive.anim.json");
    CHECK(dry["report"]["bones"].get<int>() > 3);
    CHECK(dry["report"]["maxRotationError"].get<double>() < 0.3);  // the default tolerance is 0.25
    CHECK(dry["report"]["maxTranslationError"].get<double>() < 0.01);
    CHECK_FALSE(p.exists("anim/walk_additive.anim.json"));

    const Json made = p.ok("anim3d.make_additive", {{"clip", "anim/walk.anim.json"}, {"reference", reference}});
    CHECK(read_all(p.file("anim/walk.anim.json")) == before);
    const Json written = p.clip("anim/walk_additive.anim.json");
    CHECK(written["additive"]["reference"]["clip"] == "anim/idle.anim.json");
    CHECK(written["additive"]["source"] == "anim/walk.anim.json");
    const Json info = p.ok("anim3d.info", {{"path", "anim/walk_additive.anim.json"}, {"rig", kHero}});
    CHECK(info.dump().find("\"additive\"") != std::string::npos);
    const Json preview = p.ok("anim3d.preview", {{"path", "anim/walk_additive.anim.json"}, {"frames", 3}});
    CHECK_FALSE(preview.contains("warnings"));

    // The tools that read poses refuse it or keep the mark.
    const std::string extra = "anim/walk_additive.anim.json";
    CHECK(contains(p.error_text("anim3d.make_additive", {{"clip", extra}}), "additive already"));
    CHECK(contains(
        p.error_text("anim3d.make_additive", {{"clip", "anim/walk.anim.json"}, {"reference", {{"clip", extra}}}}),
        "/reference/clip"));
    CHECK(contains(p.error_text("anim3d.make_additive", {{"clip", "anim/walk.anim.json"}, {"reference", "frist"}}),
                   "first"));
    CHECK(contains(p.error_text("anim3d.make_additive",
                                {{"clip", "anim/walk.anim.json"}, {"out", "anim/Walk.anim.json"}, {"overwrite", true}}),
                   "never changed"));
    CHECK(contains(p.error_text("anim3d.sync_markers", {{"path", extra}, {"detect", true}}), "additive"));
    CHECK(contains(p.error_text("anim3d.motion_db", {{"rig", kHero}, {"clips", {extra}}}), "additive"));
    CHECK(contains(p.error_text("ik3d.key", {{"path", extra}, {"time", 0}, {"solver", Json::object()}}), "additive"));
    p.ok("anim3d.mirror", {{"path", extra}, {"rig", kHero}, {"out", "anim/mirrored.anim.json"}});
    CHECK(p.clip("anim/mirrored.anim.json")["additive"].is_object());

    CHECK(made["undo"]["command"] == "anim3d.restore");
    p.ok("anim3d.restore", made["undo"]["args"]);
    CHECK_FALSE(p.exists("anim/walk_additive.anim.json"));
}

TEST_CASE("anim3d.aim_offset writes the poses and their layer, into a graph that may already have states") {
    RigProject p;
    write_all(p.file("anim/hero.animgraph.json"),
              R"({"format":"factoria.animgraph/1","states":{"idle":{"clip":"Idle"}},"params":{"speed":0}})");
    Json args = {{"model", kHero}, {"out", "anim/hero.animgraph.json"}, {"poses", {3, 3}}};
    Json dryArgs = args;
    dryArgs["dryRun"] = true;
    const Json dry = p.ok("anim3d.aim_offset", dryArgs);
    CHECK(dry["poses"].size() == 9);
    CHECK_FALSE(p.exists("anim/aim_y0_p0.anim.json"));
    CHECK(p.clip("anim/hero.animgraph.json").value("layers", Json()).is_null());

    const Json made = p.ok("anim3d.aim_offset", args);
    const Json graph = p.clip("anim/hero.animgraph.json");
    CHECK(graph["states"].contains("idle"));
    CHECK(graph["params"].contains("speed"));
    CHECK(graph["params"].contains("aimYaw"));
    CHECK(graph["params"].contains("aimPitch"));
    REQUIRE(graph["layers"].size() == 1);
    CHECK(graph["layers"][0]["mode"] == "additive");
    CHECK(graph["layers"][0]["space"] == "model");
    CHECK(graph["layers"][0]["blend"]["space"] == "grid");
    CHECK(graph["layers"][0]["blend"]["points"].size() == 9);
    CHECK(made["animator"]["clips"].size() == 9);
    for (const auto& [name, path] : made["animator"]["clips"].items()) {
        INFO(name);
        CHECK(p.clip(path.get<std::string>())["additive"]["reference"] == "rest");
    }
    CHECK(made["nextSteps"].dump().find("animator.aim") != std::string::npos);

    // Again: the same layer is replaced, not doubled; another one is another layer.
    args["overwrite"] = true;
    args["poses"] = Json::array({5, 3});
    p.ok("anim3d.aim_offset", args);
    CHECK(p.clip("anim/hero.animgraph.json")["layers"].size() == 1);
    CHECK(p.clip("anim/hero.animgraph.json")["layers"][0]["blend"]["points"].size() == 15);

    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"model", kHero}}), "/model"));
    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"bones", {"haed"}}}), "head"));
    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"poses", {1, 3}}}), "poses"));
    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"poses", {100, 100}}}), "2 to 9"));
    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"poses", {9, 9}}}), "64"));
    CHECK(contains(p.error_text("anim3d.aim_offset", {{"rig", kHero}, {"yaw", {90, -90}}}), "yaw"));
}

TEST_CASE("validate: an additive clip played as a pose is a warning, on an additive layer it is not") {
    RigProject p;
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"A","id":"com.example.a","mainScene":"scenes/main.scene.json"})");
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "breathe"}, {"out", "anim/breathe.anim.json"}});
    auto warnings = [&](const std::string& animator) {
        write_all(p.file("scenes/main.scene.json"),
                  R"({"format":"factoria.scene/1","entities":[{"id":"hero","components":{"Transform":{},"Animator":)" +
                      animator + R"(,"MeshRenderer":{"mesh":"assets/models/hero.rig.glb"}}}]})");
        std::string out;
        for (const ValidationIssue& w : validate_project(p.dir).warnings)
            if (contains(w.message, "additive")) out += w.message + " | " + w.hint + "\n";
        return out;
    };
    const std::string clips = R"("clips":{"breathe":"anim/breathe.anim.json"})";
    CHECK(contains(warnings("{" + clips + R"(,"clip":"breathe"})"), "played as a pose"));
    CHECK(contains(warnings("{" + clips + R"(,"layers":[{"name":"a","clip":"breathe"}]})"), "played as a pose"));
    CHECK(warnings("{" + clips + R"(,"clip":"breathe","layers":[]})").find("mode") != std::string::npos);
    CHECK(warnings("{" + clips + R"(,"layers":[{"name":"a","mode":"additive","clip":"breathe"}]})").empty());
    // An ordinary clip on an additive layer is still noted, and the note names the command that makes the other kind.
    p.ok("anim3d.generate", {{"rig", kHero}, {"kind", "idle"}, {"out", "anim/idle.anim.json"}});
    CHECK(contains(
        warnings(R"({"clips":{"idle":"anim/idle.anim.json"},"layers":[{"name":"a","mode":"additive","clip":"idle"}]})"),
        "anim3d.make_additive"));
}

TEST_CASE("the locomotion and combat recipe of ANIMATION_GRAPH_COMMANDS.md runs as written and does what it says") {
    RigProject p;
    authoring::install();
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"Recipe","id":"com.example.recipe","mainScene":"scenes/main.scene.json"})");
    write_all(p.file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
    EngineConfig cfg;
    cfg.projectDir = p.dir;
    cfg.headless = true;
    cfg.hotReload = false;
    Engine engine;
    std::string initError;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &initError), initError);

    const std::string page =
        read_all(std::filesystem::path(FA_REPO_ROOT) / "docs" / "animation" / "ANIMATION_GRAPH_COMMANDS.md");
    const std::size_t marker = page.find("<!-- recipe: locomotion-combat -->");
    REQUIRE(marker != std::string::npos);
    const std::size_t begin = page.find('[', page.find("```json", marker));
    const std::size_t end = page.find("```", begin);
    const Json recipe = parse_json(page.substr(begin, end - begin), "recipe").value();

    std::vector<Json> states;
    Json checked, scrubbed, preview;
    for (const Json& step : recipe) {
        const std::string name = step[0].get<std::string>();
        INFO(name, " ", step[1].dump());
        if (name.starts_with("anim3d.")) {
            const Json r = p.ok(name, step[1]);
            if (name == "anim3d.preview") preview = r;
            continue;
        }
        const CommandResult r = engine.commands().call(name, step[1]);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        if (name == "animator.state") states.push_back(r.result);
        if (name == "animator.scrub") scrubbed = r.result;
        if (name == "anim.check") checked = r.result;
    }

    REQUIRE(states.size() == 2);
    INFO(states[0].dump(1));
    CHECK(states[0]["state"] == "locomotion");
    CHECK(states[0]["sources"][0]["blend"]["clips"].dump().find("\"walk\"") != std::string::npos);
    CHECK(states[0]["layers"][0]["name"] == "upper");
    CHECK(states[0]["layers"][0]["state"] == "slash");
    INFO(states[1].dump(1));
    CHECK(states[1]["state"] == "combat/first");
    CHECK(states[1]["transitions"].back()["reason"] == "when heavy");
    CHECK_FALSE(scrubbed["bones"].empty());
    CHECK(p.exists(preview["path"].get<std::string>()));
    INFO(checked["findings"].dump(1));
    CHECK(checked["findings"].empty());
}
