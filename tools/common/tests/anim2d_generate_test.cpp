// anim2d.generate and the cycle kinds (idle, breath, blink, walk, run) of M106 P5.
#include <doctest.h>

#include <array>
#include <cmath>
#include <functional>
#include <map>
#include <set>

#include "anim2d_internal.h"
#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/components.h"
#include "rig2d_internal.h"

using namespace fa;
using namespace fa::testing;
using namespace fa::assets_detail;

namespace {

// A prefab of the template at height 10 world units: bones nested as the template says, IK2D on the template's chains (when
// `withIk`; also the hands' when `handIk`), their targets as children of the root, a Puppet2D on the root when `puppet`.
Json prefab_of(const Rig2DTemplate& t, bool withIk, bool puppet = false, bool handIk = false) {
    const double H = 10.0, W = t.aspect * H;
    auto wx = [&](const Rig2DBoneDef& b) { return (b.x - 0.5) * W; };
    auto wy = [&](const Rig2DBoneDef& b) { return (1.0 - b.y) * H; };
    std::map<std::string, Json> nodes;
    for (const Rig2DBoneDef& b : t.bones) {
        double px = 0, py = 0, pa = 0;
        if (!b.parent.empty()) {
            const Rig2DBoneDef& p = *t.find(b.parent);
            px = wx(p);
            py = wy(p);
            pa = p.angle;
        }
        const double rad = pa * 3.14159265358979 / 180.0;
        const double dx = wx(b) - px, dy = wy(b) - py;
        const double lx = std::cos(rad) * dx + std::sin(rad) * dy, ly = -std::sin(rad) * dx + std::cos(rad) * dy;
        Json comps = Json::object(
            {{"Transform",
              Json::object({{"position", Json::array({lx, ly, 0})}, {"rotation", Json::array({0, 0, b.angle - pa})}})},
             {"Bone2D", Json::object({{"length", b.length * H}, {"minAngle", b.minAngle}, {"maxAngle", b.maxAngle}})}});
        if (withIk)
            for (const Rig2DIkDef& d : t.ik)
                if (d.bone == b.name && (d.byDefault || (handIk && d.kind == "hand")))
                    comps["IK2D"] =
                        Json::object({{"target", d.target}, {"bend", d.bendNegative ? "negative" : "positive"}});
        nodes[b.name] = Json::object({{"name", b.name}, {"components", comps}});
    }
    std::function<Json(const std::string&)> build = [&](const std::string& name) {
        Json n = nodes[name];
        Json c = Json::array();
        for (const Rig2DBoneDef& b : t.bones)
            if (b.parent == name) c.push_back(build(b.name));
        if (!c.empty()) n["children"] = c;
        return n;
    };
    Json rootComps = Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})}});
    if (puppet) rootComps["Puppet2D"] = Json::object();
    Json root = Json::object({{"name", "hero"}, {"components", rootComps}});
    Json kids = Json::array();
    for (const Rig2DBoneDef& b : t.bones)
        if (b.parent.empty()) kids.push_back(build(b.name));
    if (withIk)
        for (const Rig2DIkDef& d : t.ik)
            if (d.byDefault || (handIk && d.kind == "hand")) {
                const Rig2DBoneDef& tip = *t.find(d.bone);
                // the target sits at the tip of the chain: its x is the joint of the foot, its y the ground (a hand of a humanoid:
                // where the hand bone starts)
                double tx = wx(tip), ty = 0;
                if (!d.byDefault)
                    for (const Rig2DBoneDef& c : t.bones)
                        if (c.parent == d.bone) {
                            tx = wx(c);
                            ty = wy(c);
                        }
                kids.push_back(Json::object(
                    {{"name", d.target},
                     {"components",
                      Json::object({{"Transform", Json::object({{"position", Json::array({tx, ty, 0})}})}})}}));
            }
    root["children"] = kids;
    return Json::object({{"format", "factoria.prefab/1"}, {"entity", root}});
}

struct Gen : AssetsProject {
    void rig(const std::string& id, bool withIk = true, bool puppet = false, const std::string& name = "hero",
             bool handIk = false) {
        write_all(file("prefabs/" + name + ".prefab.json"),
                  prefab_of(*find_rig2d_template(id), withIk, puppet, handIk).dump(2));
    }
    Json clip(const std::string& rel) const { return parse_json(read_all(file(rel)), rel).value(); }
    CommandResult make(const std::string& kind, const Json& params = Json::object(), const std::string& out = "",
                       bool overwrite = true) const {
        Json a = {{"rig", "prefabs/hero.prefab.json"}, {"kind", kind}, {"overwrite", overwrite}};
        if (!params.is_null()) a["params"] = params;
        a["out"] = out.empty() ? "anim/hero_" + kind + ".anim.json" : out;
        return call("anim2d.generate", a);
    }
    Json made(const std::string& kind, const Json& params = Json::object()) const {
        CommandResult r = make(kind, params);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
};

const Json* find_track(const Json& clip, const std::string& path, const std::string& field) {
    for (const Json& t : clip["tracks"])
        if (t["path"] == path && t["field"] == field) return &t;
    return nullptr;
}

// Every track closes: the last key is the first.
void check_loops_close(const Json& clip) {
    for (const Json& t : clip["tracks"]) {
        CAPTURE(t["path"]);
        CAPTURE(t["field"]);
        REQUIRE(t["keys"].size() >= 2);
        CHECK(t["keys"].front()["value"] == t["keys"].back()["value"]);
        CHECK(t["keys"].front()["t"].get<double>() == 0.0);
        CHECK(t["keys"].back()["t"].get<double>() == clip["duration"].get<double>());
    }
}

// The clip loads through the engine's parser.
void check_parses(const Json& clip) {
    ensure_builtin_components();
    std::vector<ClipIssue> issues;
    auto parsed = parse_anim_clip(clip, "anim/test.anim.json", &issues);
    REQUIRE_MESSAGE(parsed.ok(), parsed.error().message << " " << parsed.error().hint);
}

// Rotations stay inside the bone's template limits (an offset from the rest when the rest is outside them).
void check_limits(const Json& clip, const std::string& templateId) {
    const Rig2DTemplate& t = *find_rig2d_template(templateId);
    for (const Json& track : clip["tracks"]) {
        if (track["field"] != "rotation.z") continue;
        const std::string path = track["path"].get<std::string>();
        const std::string name = path.substr(path.rfind('/') == std::string::npos ? 0 : path.rfind('/') + 1);
        const Rig2DBoneDef* b = t.find(name);
        REQUIRE(b != nullptr);
        CAPTURE(name);
        const Rig2DBoneDef* p = b->parent.empty() ? nullptr : t.find(b->parent);
        const double rest = b->angle - (p ? p->angle : 0.0);
        for (const Json& k : track["keys"]) {
            const double v = k["value"].get<double>();
            if (rest >= b->minAngle - 1e-3 && rest <= b->maxAngle + 1e-3) {
                CHECK(v >= b->minAngle - 1e-3);
                CHECK(v <= b->maxAngle + 1e-3);
            } else {
                CHECK(v - rest >= b->minAngle - 1e-3);
                CHECK(v - rest <= b->maxAngle + 1e-3);
            }
        }
    }
}

}  // namespace

TEST_CASE("anim2d.generate walk and run: a side humanoid strides on its IK2D foot targets, loops close, same call same "
          "bytes") {
    Gen p;
    p.rig("humanoid_side");
    const Json r = p.made("walk");
    CHECK(r["clip"] == "anim/hero_walk.anim.json");
    CHECK(r["kind"] == "walk");
    CHECK(r["loop"] == true);
    CHECK(r["duration"].get<double>() == doctest::Approx(0.8));
    CHECK(r["params"]["stride"].get<double>() == doctest::Approx(0.7));
    CHECK(r["undo"]["command"] == "anim.restore");
    CHECK(r["undo"]["args"]["clip"].is_null());
    CHECK(r["generated"]["groundSpeed"].get<double>() > 0);
    CHECK(r["tracks"].size() > 5);

    const Json clip = p.clip("anim/hero_walk.anim.json");
    check_parses(clip);
    check_loops_close(clip);
    check_limits(clip, "humanoid_side");
    CHECK(clip["generated"]["kind"] == "walk");
    CHECK(clip["generated"]["template"] == "humanoid_side");
    CHECK(clip["generated"]["rig"] == "prefabs/hero.prefab.json");
    CHECK(clip["generated"]["params"]["duration"].get<double>() == doctest::Approx(0.8));
    // the feet are planted through IK2D: the target entities move, the leg bones are left to the solver
    for (const char* target : {"ik_foot_l", "ik_foot_r"}) {
        CAPTURE(target);
        const Json* x = find_track(clip, target, "position.x");
        REQUIRE(x != nullptr);
        CHECK(find_track(clip, target, "position.y") != nullptr);
        double lo = 1e9, hi = -1e9;
        for (const Json& k : (*x)["keys"]) {
            lo = std::min(lo, k["value"].get<double>());
            hi = std::max(hi, k["value"].get<double>());
        }
        // the foot travels one step: stride 0.7 of the leg (4.4 units for a 10 unit figure)
        CHECK(hi - lo == doctest::Approx(0.7 * 4.4).epsilon(0.05));
    }
    CHECK(find_track(clip, "hips", "position.y") != nullptr);
    CHECK(find_track(clip, "hips/spine/chest/arm_upper_l", "rotation.z") != nullptr);
    CHECK(find_track(clip, "hips/leg_upper_l", "rotation.z") == nullptr);

    // the far foot is half a cycle behind: its x is the near foot's x shifted by half the keys
    const Json& l = (*find_track(clip, "ik_foot_l", "position.x"))["keys"];
    const Json& rr = (*find_track(clip, "ik_foot_r", "position.x"))["keys"];
    CHECK(l[0]["value"] == rr[10]["value"]);

    // the same call writes the same bytes
    const std::string once = read_all(p.file("anim/hero_walk.anim.json"));
    p.made("walk");
    CHECK(read_all(p.file("anim/hero_walk.anim.json")) == once);

    // a run has a flight phase and more lean: the hips rise above the walk's highest point and the spine leans more
    p.made("run");
    const Json run = p.clip("anim/hero_run.anim.json");
    check_parses(run);
    check_loops_close(run);
    check_limits(run, "humanoid_side");
    CHECK(run["duration"].get<double>() == doctest::Approx(0.55));
    CHECK(run["loop"] == true);
    CHECK(run["generated"]["groundSpeed"].get<double>() > clip["generated"]["groundSpeed"].get<double>());
    auto spine_lean = [](const Json& c) {
        return (*find_track(c, "hips/spine", "rotation.z"))["keys"][0]["value"].get<double>();
    };
    CHECK(spine_lean(run) < spine_lean(clip));  // 90 - lean/2
}

TEST_CASE("anim2d.generate walk: speed sets the stride and is reported; bad params say where and what") {
    Gen p;
    p.rig("humanoid_side");
    const double leg = 4.4;
    // speed 3 units/s over 0.8 s at a duty of 0.6: a step of 3 * 0.6 * 0.8 = 1.44 units
    const Json r = p.made("walk", {{"speed", 3.0}});
    CHECK(r["generated"]["groundSpeed"].get<double>() == doctest::Approx(3.0).epsilon(0.001));
    CHECK(r["generated"]["stepLength"].get<double>() == doctest::Approx(1.44).epsilon(0.001));
    const Json clip = p.clip("anim/hero_walk.anim.json");
    const auto& keys = (*find_track(clip, "ik_foot_l", "position.x"))["keys"];
    double lo = 1e9, hi = -1e9;
    for (const Json& k : keys) {
        lo = std::min(lo, k["value"].get<double>());
        hi = std::max(hi, k["value"].get<double>());
    }
    CHECK(hi - lo == doctest::Approx(1.44).epsilon(0.01));
    // planted: while the foot is on the ground it slides back at the ground speed (0.6 of the cycle = 12 keys of 0.04 s)
    const double slide = (keys[0]["value"].get<double>() - keys[12]["value"].get<double>()) / (12 * 0.8 / 20);
    CHECK(slide == doctest::Approx(3.0).epsilon(0.01));

    CommandResult bad = p.make("walk", {{"strid", 1.0}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/params/strid") != std::string::npos);
    CHECK(bad.error.dump().find("stride") != std::string::npos);  // did you mean
    bad = p.make("walk", {{"stride", 9.0}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/params/stride") != std::string::npos);
    bad = p.make("walk", {{"speed", 90.0}});  // a step of 54 units for a leg of 4.4
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/params/speed") != std::string::npos);
    CHECK(bad.error.dump().find("units per second") != std::string::npos);
    bad = p.make("wak");
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("walk") != std::string::npos);
    (void)leg;
}

TEST_CASE("anim2d.generate walk without IK keys the legs: swing, knee bend, flat feet, inside the limits") {
    Gen p;
    p.rig("humanoid_side", false);
    p.made("walk");
    const Json clip = p.clip("anim/hero_walk.anim.json");
    check_parses(clip);
    check_loops_close(clip);
    check_limits(clip, "humanoid_side");
    CHECK(find_track(clip, "ik_foot_l", "position.x") == nullptr);
    const Json* thigh = find_track(clip, "hips/leg_upper_l", "rotation.z");
    const Json* knee = find_track(clip, "hips/leg_upper_l/leg_lower_l", "rotation.z");
    REQUIRE(thigh != nullptr);
    REQUIRE(knee != nullptr);
    CHECK(find_track(clip, "hips/leg_upper_l/leg_lower_l/foot_l", "rotation.z") != nullptr);
    double hi = -1e9, lo = 1e9, kneeLo = 0, kneeHi = -1e9;
    for (const Json& k : (*thigh)["keys"]) {
        hi = std::max(hi, k["value"].get<double>());
        lo = std::min(lo, k["value"].get<double>());
    }
    for (const Json& k : (*knee)["keys"]) {
        kneeLo = std::min(kneeLo, k["value"].get<double>());
        kneeHi = std::max(kneeHi, k["value"].get<double>());
    }
    CHECK(hi > -180 + 5);  // the thigh swings forward of its rest (-180 in the hips' frame)
    CHECK(lo < -180 - 5);
    CHECK(hi - lo > 20);
    CHECK(kneeLo < -5);  // a knee folds clockwise only
    CHECK(kneeHi <= 1e-3);
    // arms swing against the legs: the near arm is forward when the near leg is back
    const Json& arm = (*find_track(clip, "hips/spine/chest/arm_upper_l", "rotation.z"))["keys"];
    const double armRest = arm[0]["value"].get<double>();
    const double thighRest = (*thigh)["keys"][0]["value"].get<double>();
    // first key of the cycle: the near foot is front (thigh forward of its rest) and the arm back of its rest
    const double thighMid = (*thigh)["keys"][5]["value"].get<double>();
    CHECK(thighRest > thighMid);
    CHECK(armRest < (arm[12]["value"].get<double>()));
}

TEST_CASE("anim2d.generate: a front humanoid bobs and sways, a quadruped moves four legs, a chain says what it lacks") {
    Gen p;
    p.rig("humanoid_front");
    p.made("walk");
    const Json front = p.clip("anim/hero_walk.anim.json");
    check_parses(front);
    check_loops_close(front);
    CHECK(front["generated"]["template"] == "humanoid_front");
    CHECK(find_track(front, "hips", "position.x") != nullptr);  // sway
    CHECK(find_track(front, "hips", "position.y") != nullptr);  // bob
    CHECK(find_track(front, "ik_foot_l", "position.x") == nullptr);
    CHECK(find_track(front, "ik_foot_l", "position.y") != nullptr);  // only the lift: no stride in a front view

    Gen q;
    q.rig("quadruped");
    q.made("walk");
    const Json quad = q.clip("anim/hero_walk.anim.json");
    check_parses(quad);
    check_loops_close(quad);
    for (const char* target : {"ik_foot_l", "ik_foot_r", "ik_hand_l", "ik_hand_r"}) {
        CAPTURE(target);
        CHECK(find_track(quad, target, "position.x") != nullptr);
        CHECK(find_track(quad, target, "position.y") != nullptr);
    }
    CHECK(find_track(quad, "hips/tail_1", "rotation.z") != nullptr);
    // a lateral sequence: the four feet touch down at four different steps
    std::set<double> firstFront;
    for (const char* target : {"ik_foot_l", "ik_foot_r", "ik_hand_l", "ik_hand_r"}) {
        const Json& keys = (*find_track(quad, target, "position.y"))["keys"];
        int swingStart = -1;
        for (int i = 0; i < int(keys.size()) - 1; ++i)
            if (swingStart < 0 && keys[i]["value"].get<double>() > keys[0]["value"].get<double>() + 1e-3)
                swingStart = i;
        firstFront.insert(swingStart);
    }
    CHECK(firstFront.size() >= 2);

    Gen n;  // no IK: four legs keyed by rotation
    n.rig("quadruped", false);
    n.made("run");
    const Json noik = n.clip("anim/hero_run.anim.json");
    check_parses(noik);
    check_limits(noik, "quadruped");
    int legTracks = 0;
    for (const char* leg : {"leg_lower_l", "leg_lower_r", "arm_lower_l", "arm_lower_r"})
        for (const Json& t : noik["tracks"])
            if (t["field"] == "rotation.z" && t["path"].get<std::string>().find(leg) != std::string::npos &&
                t["path"].get<std::string>().size() ==
                    t["path"].get<std::string>().rfind(leg) + std::string(leg).size())
                ++legTracks;
    CHECK(legTracks == 4);

    Gen c;
    c.rig("chain");
    const CommandResult bad = c.make("walk");
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("hips") != std::string::npos);
    CHECK_FALSE(c.exists("anim/hero_walk.anim.json"));
}

TEST_CASE("anim2d.generate idle, breath and blink") {
    Gen p;
    p.rig("humanoid_side");
    for (const char* kind : {"idle", "breath"}) {
        CAPTURE(std::string(kind));
        p.made(kind);
        const Json clip = p.clip(std::string("anim/hero_") + kind + ".anim.json");
        check_parses(clip);
        check_loops_close(clip);
        check_limits(clip, "humanoid_side");
        CHECK(clip["loop"] == true);
        CHECK(find_track(clip, "hips/spine/chest", "rotation.z") != nullptr);
    }
    const Json idle = p.clip("anim/hero_idle.anim.json");
    CHECK(find_track(idle, "hips", "position.y") != nullptr);
    CHECK(p.clip("anim/hero_breath.anim.json")["duration"].get<double>() == doctest::Approx(3.0));
    // `amplitude` scales the movement
    auto spread = [](const Json& c) {
        double lo = 1e9, hi = -1e9;
        for (const Json& k : (*find_track(c, "hips", "position.y"))["keys"]) {
            lo = std::min(lo, k["value"].get<double>());
            hi = std::max(hi, k["value"].get<double>());
        }
        return hi - lo;
    };
    p.made("idle", {{"amplitude", 2.0}});
    CHECK(spread(p.clip("anim/hero_idle.anim.json")) == doctest::Approx(2.0 * spread(idle)).epsilon(0.02));

    // a rig with no eye and no Puppet2D: the error says what to add; nothing is written
    const CommandResult bad = p.make("blink");
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("Puppet2D") != std::string::npos);
    CHECK_FALSE(p.exists("anim/hero_blink.anim.json"));

    // a Puppet2D on the root: blink keys its eyeOpen field. The component is registered by M106 P1; the command (which loads what
    // it wrote) runs where it is, the generator alone runs everywhere.
    Gen e;
    e.rig("humanoid_side", true, true);
    ensure_builtin_components();
    Json blink;
    if (TypeRegistry::global().find("Puppet2D")) {
        const Json r = e.made("blink");
        CHECK(r["loop"] == false);
        blink = e.clip("anim/hero_blink.anim.json");
        check_parses(blink);
    } else {
        auto rig = read_rig2d(e.dir, "prefabs/hero.prefab.json", std::nullopt);
        REQUIRE(rig.ok());
        auto made = generate_anim2d("blink", *rig, *find_rig2d_template(rig->templateId), Json::object());
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        blink = *made;
        CHECK(blink["loop"] == false);
    }
    check_loops_close(blink);
    REQUIRE(blink["tracks"].size() == 1);
    CHECK(blink["tracks"][0]["component"] == "Puppet2D");
    CHECK(blink["tracks"][0]["field"] == "eyeOpen");
    CHECK(blink["tracks"][0]["path"] == "");
    double lo = 1e9;
    for (const Json& k : blink["tracks"][0]["keys"]) lo = std::min(lo, k["value"].get<double>());
    CHECK(lo == 0.0);
    CHECK(blink["tracks"][0]["keys"].front()["value"].get<double>() == 1.0);

    // eye bones: an eyelid bone is flattened instead
    Json prefab = prefab_of(*find_rig2d_template("humanoid_side"), false);
    prefab["entity"]["children"][0]["children"][0]["children"][0]["children"][0]["children"][0]["children"].push_back(
        Json::object(
            {{"name", "eyelid_l"}, {"components", Json::object({{"Bone2D", Json::object({{"length", 0.2}})}})}}));
    write_all(e.file("prefabs/eyes.prefab.json"), prefab.dump(2));
    auto eyes = read_rig2d(e.dir, "prefabs/eyes.prefab.json", std::string("humanoid_side"));
    REQUIRE_MESSAGE(eyes.ok(), eyes.error().message);
    auto lids = generate_anim2d("blink", *eyes, *find_rig2d_template("humanoid_side"), Json::object({{"closed", 0.2}}));
    REQUIRE_MESSAGE(lids.ok(), lids.error().message);
    REQUIRE(lids->at("tracks").size() == 1);
    CHECK(lids->at("tracks")[0]["field"] == "scale.y");
    CHECK(lids->at("tracks")[0]["path"].get<std::string>().find("eyelid_l") != std::string::npos);
    check_parses(*lids);
}

TEST_CASE(
    "anim2d.generate records a recipe: assets.regenerate remakes the clip after the rig changes; undo puts it back") {
    Gen p;
    p.rig("humanoid_side");
    const Json r = p.made("walk", {{"stride", 0.8}});
    const Json prov = p.manifest()["assets"]["anim/hero_walk.anim.json"]["provenance"];
    CHECK(prov["recipe"]["command"] == "anim2d.generate");
    CHECK(prov["recipe"]["args"]["rig"] == "prefabs/hero.prefab.json");
    CHECK(prov["recipe"]["args"]["params"]["stride"].get<double>() == 0.8);
    CHECK_FALSE(prov["recipe"]["args"].contains("overwrite"));
    CHECK(prov["recipe"]["inputs"][0]["path"] == "prefabs/hero.prefab.json");
    (void)r;

    // the rig changes (taller legs): the clip is stale and one regenerate remakes it
    const std::string before = read_all(p.file("anim/hero_walk.anim.json"));
    Json prefab = prefab_of(*find_rig2d_template("humanoid_side"), true);
    std::function<void(Json&)> stretch = [&](Json& n) {
        if (n.contains("components") && n["components"].contains("Bone2D") &&
            n["name"].get<std::string>().rfind("leg_", 0) == 0)
            n["components"]["Bone2D"]["length"] = n["components"]["Bone2D"]["length"].get<double>() * 1.5;
        if (n.contains("children"))
            for (Json& c : n["children"]) stretch(c);
    };
    stretch(prefab["entity"]);
    write_all(p.file("prefabs/hero.prefab.json"), prefab.dump(2));
    const Json re = p.ok("assets.regenerate", {{"stale", true}});
    CHECK(re["count"].get<int>() >= 1);
    CHECK(read_all(p.file("anim/hero_walk.anim.json")) != before);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);

    // without overwrite an existing clip is kept; the undo of an overwrite carries the old document
    const CommandResult exists = p.make("walk", Json::object(), "", false);
    REQUIRE_FALSE(exists.ok);
    CHECK(exists.error.dump().find("overwrite") != std::string::npos);
    const Json old = p.clip("anim/hero_walk.anim.json");
    const Json again = p.made("walk", {{"duration", 1.0}});
    CHECK(again["undo"]["args"]["clip"] == old);
    CHECK(again["undo"]["args"]["path"] == "anim/hero_walk.anim.json");

    // paths outside the project and a missing rig are refused before anything is written
    CommandResult out = p.make("walk", Json::object(), "../outside.anim.json");
    REQUIRE_FALSE(out.ok);
    Json missing = {{"rig", "prefabs/none.prefab.json"}, {"kind", "walk"}, {"out", "anim/none.anim.json"}};
    CHECK_FALSE(p.call("anim2d.generate", missing).ok);
    CHECK_FALSE(p.exists("anim/none.anim.json"));
}

TEST_CASE("anim2d.generate walk and run: the hips sink enough that every planted foot reaches the ground") {
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    const double H = 10.0, L = (t.find("leg_upper_l")->length + t.find("leg_lower_l")->length) * H;
    const double restY = (1.0 - t.find("hips")->y) * H;
    for (const char* kind : {"walk", "run"})
        for (const double stride : {-1.0, 1.5})
            for (const double bounce : {1.0, 0.0}) {  // bounce 0: the hips still sink as far as a planted foot needs
                Gen p;
                p.rig("humanoid_side");
                Json params = Json::object({{"bounce", bounce}});
                if (stride > 0) params["stride"] = stride;
                p.made(kind, params);
                const Json clip = p.clip(std::string("anim/hero_") + kind + ".anim.json");
                const Json* hips = find_track(clip, "hips", "position.y");
                REQUIRE(hips != nullptr);
                int planted = 0;
                for (const char* target : {"ik_foot_l", "ik_foot_r"}) {
                    const Json& xs = (*find_track(clip, target, "position.x"))["keys"];
                    const Json& ys = (*find_track(clip, target, "position.y"))["keys"];
                    double lo = 1e9, hi = -1e9;
                    for (const Json& k : xs) {
                        lo = std::min(lo, k["value"].get<double>());
                        hi = std::max(hi, k["value"].get<double>());
                    }
                    for (std::size_t i = 0; i < xs.size(); ++i) {
                        if (ys[i]["value"].get<double>() > 1e-6) continue;  // swinging: in the air
                        ++planted;
                        const double x = xs[i]["value"].get<double>() - (lo + hi) * 0.5;
                        const double drop = restY - (*hips)["keys"][i]["value"].get<double>();
                        CAPTURE(std::string(kind));
                        CAPTURE(stride);
                        CAPTURE(bounce);
                        CAPTURE(i);
                        CHECK(std::sqrt(x * x + (L - drop) * (L - drop)) <= L + 2e-3);
                    }
                }
                CHECK(planted > 10);
            }
}

TEST_CASE("anim2d.generate: the undo restores the file and the assets.json record (a new clip, an overwrite)") {
    Gen p;
    p.rig("humanoid_side");
    // anim.restore and anim.set_clip are authoring commands: an Engine on the same project folder runs them
    authoring::install();
    write_all(
        p.file("factoria.json"),
        R"({"format":"factoria.project/1","name":"Undo","id":"com.example.undo","mainScene":"scenes/main.scene.json"})");
    write_all(p.file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
    EngineConfig cfg;
    cfg.projectDir = p.dir;
    cfg.headless = true;
    cfg.hotReload = false;
    Engine engine;
    std::string initError;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &initError), initError);
    auto call = [&](const char* name, const Json& args) { return engine.commands().call(name, args); };
    const char* rel = "anim/hero_walk.anim.json";
    // a new clip: undo deletes the file and its record, so assets.regenerate has no recipe to run
    const Json first = p.made("walk");
    REQUIRE(p.exists(rel));
    CHECK(p.manifest()["assets"][rel]["provenance"]["recipe"]["command"] == "anim2d.generate");
    CHECK(p.manifest()["assets"][rel]["provenance"]["kind"] == "anim2d");
    const CommandResult undo1 = call("anim.restore", first["undo"]["args"]);
    REQUIRE_MESSAGE(undo1.ok, undo1.error.dump());
    CHECK_FALSE(p.exists(rel));
    CHECK_FALSE(p.manifest()["assets"].contains(rel));
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    CHECK_FALSE(p.exists(rel));
    // the redo brings the clip and its record back
    const CommandResult redo = call("anim.restore", undo1.result["undo"]["args"]);
    REQUIRE_MESSAGE(redo.ok, redo.error.dump());
    CHECK(p.exists(rel));
    CHECK(p.manifest()["assets"][rel]["provenance"]["recipe"]["command"] == "anim2d.generate");

    // an overwrite: undo puts the previous file and the previous recipe back
    const Json oldClip = p.clip(rel);
    const Json oldProv = p.manifest()["assets"][rel]["provenance"];
    const Json second = p.made("walk", {{"stride", 1.2}});
    CHECK(p.clip(rel) != oldClip);
    const CommandResult undo2 = call("anim.restore", second["undo"]["args"]);
    REQUIRE_MESSAGE(undo2.ok, undo2.error.dump());
    CHECK(p.clip(rel) == oldClip);
    CHECK(p.manifest()["assets"][rel]["provenance"] == oldProv);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    CHECK(p.clip(rel) == oldClip);

    // a hand edit of the generated clip ends its recipe, and its undo brings it back
    const CommandResult edit = call("anim.set_clip", {{"path", rel}, {"loop", false}});
    REQUIRE_MESSAGE(edit.ok, edit.error.dump());
    CHECK_FALSE(p.manifest()["assets"][rel]["provenance"].contains("recipe"));
    const CommandResult undo3 = call("anim.restore", edit.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo3.ok, undo3.error.dump());
    CHECK(p.manifest()["assets"][rel]["provenance"] == oldProv);

    // a malformed provenance is refused before anything changes
    CHECK_FALSE(call("anim.restore", {{"path", rel}, {"clip", oldClip}, {"provenance", "x"}}).ok);
    CHECK(p.exists(rel));
}

// ---- the action kinds: jump, attack, hit, death (M106 P6) ----

namespace {

double key_value(const Json& clip, const std::string& path, const std::string& field, std::size_t i) {
    const Json* t = find_track(clip, path, field);
    REQUIRE(t != nullptr);
    return (*t)["keys"][i]["value"].get<double>();
}

// The rotation tracks start at the template's rest rotation.
void check_starts_at_rest(const Json& clip, const std::string& templateId) {
    const Rig2DTemplate& t = *find_rig2d_template(templateId);
    for (const Json& track : clip["tracks"]) {
        if (track["field"] != "rotation.z") continue;
        const std::string path = track["path"].get<std::string>();
        const std::string name = path.substr(path.rfind('/') == std::string::npos ? 0 : path.rfind('/') + 1);
        const Rig2DBoneDef* b = t.find(name);
        REQUIRE(b != nullptr);
        const Rig2DBoneDef* p = b->parent.empty() ? nullptr : t.find(b->parent);
        CAPTURE(name);
        CHECK(track["keys"][0]["value"].get<double>() ==
              doctest::Approx(b->angle - (p ? p->angle : 0.0)).epsilon(1e-4));
    }
}

}  // namespace

TEST_CASE("anim2d.generate actions: every kind on every template plays once, starts at rest and ends as it should") {
    const double durations[] = {0.8, 0.5, 0.35, 1.2};
    const char* kinds[] = {"jump", "attack", "hit", "death"};
    for (const char* templ : {"humanoid_side", "humanoid_front", "quadruped", "bird"})
        for (const bool ik : {true, false})
            for (int k = 0; k < 4; ++k) {
                CAPTURE(std::string(templ));
                CAPTURE(ik);
                CAPTURE(kinds[k]);
                Gen p;
                p.rig(templ, ik);
                const Json r = p.made(kinds[k]);
                CHECK(r["loop"] == false);
                CHECK(r["duration"].get<double>() == doctest::Approx(durations[k]));
                const Json clip = p.clip(std::string("anim/hero_") + kinds[k] + ".anim.json");
                check_parses(clip);
                check_limits(clip, templ);
                check_starts_at_rest(clip, templ);
                CHECK(clip["loop"] == false);
                CHECK(clip["duration"].get<double>() == doctest::Approx(durations[k]));
                CHECK(clip["tracks"].size() >= 4);
                CHECK(clip["generated"]["kind"] == kinds[k]);
                CHECK(clip["generated"]["template"] == templ);
                int moved = 0, same = 0;
                for (const Json& t : clip["tracks"]) {
                    CHECK(t["keys"].front()["t"].get<double>() == 0.0);
                    CHECK(t["keys"].back()["t"].get<double>() == doctest::Approx(durations[k]));
                    const bool back = t["keys"].front()["value"] == t["keys"].back()["value"];
                    (back ? same : moved)++;
                    if (std::string(kinds[k]) != "death") CHECK(back);  // ends in the rest pose
                }
                if (std::string(kinds[k]) == "death") CHECK(moved > 3);  // the last key is not the rest pose
                (void)same;
                const std::string once = read_all(p.file(std::string("anim/hero_") + kinds[k] + ".anim.json"));
                p.made(kinds[k]);  // the same call writes the same bytes
                CHECK(read_all(p.file(std::string("anim/hero_") + kinds[k] + ".anim.json")) == once);
            }
}

TEST_CASE("anim2d.generate death: the last key stays, the figure sinks to the ground") {
    Gen p;
    p.rig("humanoid_side");
    p.made("death");
    const Json clip = p.clip("anim/hero_death.anim.json");
    const Json& keys = (*find_track(clip, "hips", "position.y"))["keys"];
    const double rest = keys[0]["value"].get<double>();
    CHECK(keys[keys.size() - 1]["value"].get<double>() < rest - 3.0);  // a 10 unit figure: the hips go down
    // still from 85% of the clip on: the last three keys are the same
    for (std::size_t i = keys.size() - 3; i < keys.size(); ++i) CHECK(keys[i]["value"] == keys.back()["value"]);
    // the direction decides the sign of the fall
    CHECK(key_value(clip, "hips", "rotation.z", 20) < 90.0);
    p.made("death", {{"direction", "backward"}});
    const Json back = p.clip("anim/hero_death.anim.json");
    CHECK(key_value(back, "hips", "rotation.z", 20) > 90.0);
    CHECK(key_value(back, "hips", "position.x", 20) < 0.0);
    CHECK(key_value(clip, "hips", "position.x", 20) > 0.0);
    // the feet are planted while it staggers: the hips never go above the rest height
    for (const char* templ : {"humanoid_side", "humanoid_front", "quadruped", "bird"}) {
        CAPTURE(std::string(templ));
        Gen d;
        d.rig(templ);
        d.made("death");
        const Json dead = d.clip("anim/hero_death.anim.json");
        const Json& ys = (*find_track(dead, "hips", "position.y"))["keys"];
        for (const Json& k : ys) CHECK(k["value"].get<double>() <= ys[0]["value"].get<double>() + 1e-9);
    }
}

TEST_CASE("anim2d.generate jump: the hips rise by the height, and a foot on the ground always reaches its target") {
    const Rig2DTemplate& t = *find_rig2d_template("humanoid_side");
    const double L = (t.find("leg_upper_l")->length + t.find("leg_lower_l")->length) * 10.0;
    for (const char* templ : {"humanoid_side", "humanoid_front", "quadruped", "bird"}) {
        CAPTURE(std::string(templ));
        Gen p;
        p.rig(templ);
        const Json r = p.made("jump", {{"height", 1.0}, {"crouch", 0.3}});
        const Json clip = p.clip("anim/hero_jump.anim.json");
        const Json& hips = (*find_track(clip, "hips", "position.y"))["keys"];
        const double rest = hips[0]["value"].get<double>();
        double top = -1e9, bottom = 1e9;
        for (const Json& k : hips) {
            top = std::max(top, k["value"].get<double>() - rest);
            bottom = std::min(bottom, k["value"].get<double>() - rest);
        }
        CHECK(top == doctest::Approx(r["generated"]["jumpHeight"].get<double>()).epsilon(1e-3));
        CHECK(bottom < -0.1);
        CHECK(r["generated"]["jumpHeight"].get<double>() > 0.5);
        int planted = 0;
        for (const char* target : {"ik_foot_l", "ik_foot_r"}) {
            const Json& ys = (*find_track(clip, target, "position.y"))["keys"];
            for (std::size_t i = 0; i < ys.size(); ++i) {
                if (ys[i]["value"].get<double>() > 1e-6 + ys[0]["value"].get<double>()) continue;
                ++planted;
                CHECK(hips[i]["value"].get<double>() <= rest + 1e-6);  // the leg is never stretched past its length
            }
        }
        CHECK(planted > 10);
    }
    // the human leg (4.4 units): height 0.5 = 2.2 units
    Gen q;
    q.rig("humanoid_side");
    const Json r = q.made("jump", {{"height", 0.5}});
    CHECK(r["generated"]["jumpHeight"].get<double>() == doctest::Approx(0.5 * L).epsilon(0.01));
    // without IK the legs fold in the crouch and the knees bend more than at rest
    Gen n;
    n.rig("humanoid_side", false);
    n.made("jump");
    const Json clip = n.clip("anim/hero_jump.anim.json");
    CHECK(key_value(clip, "hips/leg_upper_l/leg_lower_l", "rotation.z", 4) <
          key_value(clip, "hips/leg_upper_l/leg_lower_l", "rotation.z", 0) - 20.0);
}

TEST_CASE("anim2d.generate attack and hit: side, from and swing change the direction of the movement") {
    Gen p;
    p.rig("humanoid_side");
    const double rest = [&] {
        p.made("attack", {{"side", "right"}});
        return key_value(p.clip("anim/hero_attack.anim.json"), "hips/spine/chest/arm_upper_r", "rotation.z", 0);
    }();
    const Json right = p.clip("anim/hero_attack.anim.json");
    // right arm: wound back at 30%, through the strike at 50%
    CHECK(key_value(right, "hips/spine/chest/arm_upper_r", "rotation.z", 6) < rest - 30.0);
    CHECK(key_value(right, "hips/spine/chest/arm_upper_r", "rotation.z", 10) > rest + 60.0);
    CHECK(key_value(right, "hips/spine/chest/arm_upper_l", "rotation.z", 10) < rest);  // the other arm counterbalances
    p.made("attack", {{"side", "left"}, {"swing", 60}});
    const Json left = p.clip("anim/hero_attack.anim.json");
    CHECK(key_value(left, "hips/spine/chest/arm_upper_l", "rotation.z", 10) > rest + 40.0);
    CHECK(key_value(left, "hips/spine/chest/arm_upper_l", "rotation.z", 10) <
          key_value(right, "hips/spine/chest/arm_upper_r", "rotation.z", 10));
    CHECK(key_value(left, "hips/spine/chest/arm_upper_r", "rotation.z", 10) < rest);
    CHECK(left["generated"]["params"]["side"] == "left");

    // a quadruped and a bird strike with the neck
    for (const char* templ : {"quadruped", "bird"}) {
        Gen q;
        q.rig(templ);
        q.made("attack");
        const Json clip = q.clip("anim/hero_attack.anim.json");
        CHECK(find_track(clip, "hips/spine/chest/neck", "rotation.z") != nullptr);
        CHECK(find_track(clip, "hips/spine/chest/neck/head", "rotation.z") != nullptr);
        const double neckRest = key_value(clip, "hips/spine/chest/neck", "rotation.z", 0);
        CHECK(key_value(clip, "hips/spine/chest/neck", "rotation.z", 10) < neckRest - 10.0);  // forward and down
    }

    // hit: from the front pushes the spine back (counter-clockwise), from the back forwards
    p.made("hit");
    const Json hitFront = p.clip("anim/hero_hit.anim.json");
    p.made("hit", {{"from", "back"}, {"force", 2.0}});
    const Json hitBack = p.clip("anim/hero_hit.anim.json");
    const double spineRest = key_value(hitFront, "hips/spine", "rotation.z", 0);
    CHECK(key_value(hitFront, "hips/spine", "rotation.z", 4) > spineRest + 5.0);
    CHECK(key_value(hitBack, "hips/spine", "rotation.z", 4) < spineRest - 10.0);
    CHECK(key_value(hitFront, "hips", "position.x", 4) < key_value(hitFront, "hips", "position.x", 0));
    CHECK(key_value(hitBack, "hips", "position.x", 4) > key_value(hitBack, "hips", "position.x", 0));
    CHECK(hitBack["generated"]["params"]["from"] == "back");
    // the head lags behind the torso: it peaks later
    CHECK(key_value(hitFront, "hips/spine/chest/neck/head", "rotation.z", 4) <
          key_value(hitFront, "hips/spine/chest/neck/head", "rotation.z", 6));

    // a front view mirrors the arm: the left and right arm go to opposite sides of the figure
    Gen f;
    f.rig("humanoid_front");
    f.made("attack", {{"side", "left"}});
    const Json fclip = f.clip("anim/hero_attack.anim.json");
    CHECK(key_value(fclip, "hips/spine/chest/arm_upper_l", "rotation.z", 6) >
          key_value(fclip, "hips/spine/chest/arm_upper_l", "rotation.z", 0) + 50.0);
    f.made("attack", {{"side", "right"}});
    const Json fright = f.clip("anim/hero_attack.anim.json");
    CHECK(key_value(fright, "hips/spine/chest/arm_upper_r", "rotation.z", 6) <
          key_value(fright, "hips/spine/chest/arm_upper_r", "rotation.z", 0) - 50.0);
}

// ---- the geometry of a clip: where a shoulder or hip is at a key, from the rest pose and the keyed tracks ----
struct Fk {
    const Rig2D& rig;
    const Json& clip;
    double val(const std::string& path, const char* field, int k, double rest) const {
        const Json* t = k < 0 ? nullptr : find_track(clip, path, field);  // k -1: the rest pose
        return t ? (*t)["keys"][std::size_t(k)]["value"].get<double>() : rest;
    }
    std::array<double, 3> joint(const Rig2DBoneInfo& b, int k) const {
        std::vector<const Rig2DBoneInfo*> chain;
        for (const Rig2DBoneInfo* c = &b; c;
             c = c->parentIndex >= 0 ? &rig.bones[std::size_t(c->parentIndex)] : nullptr)
            chain.push_back(c);
        double x = 0, y = 0, a = 0;
        for (auto it = chain.rbegin(); it != chain.rend(); ++it) {
            const double lx = val((*it)->path, "position.x", k, (*it)->x),
                         ly = val((*it)->path, "position.y", k, (*it)->y);
            const double r = a * 3.14159265358979 / 180.0;
            x += std::cos(r) * lx - std::sin(r) * ly;
            y += std::sin(r) * lx + std::cos(r) * ly;
            a += val((*it)->path, "rotation.z", k, (*it)->rotation);
        }
        return {x, y, a};
    }
    // How far the target of an IK chain is beyond the reach of its two bones (negative: inside it), at key k.
    double overreach(const Rig2DIkChain& ik, int k) const {
        const Rig2DBoneInfo& low = rig.bones[std::size_t(ik.boneIndex)];
        const Rig2DBoneInfo& up = rig.bones[std::size_t(low.parentIndex)];
        const auto sh = joint(up, k);
        const double tx = val(ik.targetPath, "position.x", k, ik.targetX),
                     ty = val(ik.targetPath, "position.y", k, ik.targetY);
        return std::hypot(tx - sh[0], ty - sh[1]) - (up.length + low.length);
    }
};

// Every IK chain of the rig (`kind` "" = all) reaches its target at every key of the clip.
void check_reach(const std::string& dir, const Json& clip, const std::string& kind, double eps = 0.02) {
    auto rig = read_rig2d(dir, "prefabs/hero.prefab.json", std::nullopt);
    REQUIRE_MESSAGE(rig.ok(), rig.error().message);
    const Fk fk{rig.value(), clip};
    const Rig2D& r = rig.value();
    int checked = 0;
    for (const Rig2DIkChain& ik : r.ik) {
        if (!kind.empty() && ik.kind != kind) continue;
        CAPTURE(ik.target);
        for (int k = 0; k <= 20; ++k) {
            CAPTURE(k);
            CHECK(fk.overreach(ik, k) <= std::max(0.0, fk.overreach(ik, -1)) + eps);
        }
        ++checked;
    }
    CHECK(checked > 0);
}

TEST_CASE("anim2d.generate actions: a hand IK target follows the shoulder, so the arm never has to stretch") {
    for (const char* templ : {"humanoid_side", "humanoid_front"})
        for (const char* kind : {"walk", "run", "jump", "attack", "hit", "death"}) {
            CAPTURE(std::string(templ));
            CAPTURE(std::string(kind));
            Gen p;
            p.rig(templ, true, false, "hero", true);
            p.made(kind);
            const Json clip = p.clip(std::string("anim/hero_") + kind + ".anim.json");
            if (std::string(kind) == "walk" || std::string(kind) == "run") {
                // the cycles key 16 or 24 steps: check the arms at their own keys
                auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
                REQUIRE(rig.ok());
                const Fk fk{rig.value(), clip};
                const std::size_t n = (*find_track(clip, "hips", "position.y"))["keys"].size();
                for (const Rig2DIkChain& ik : rig.value().ik)
                    if (ik.kind == "hand")
                        for (std::size_t k = 0; k < n; ++k)
                            CHECK(fk.overreach(ik, int(k)) <= std::max(0.0, fk.overreach(ik, -1)) + 0.02);
            } else {
                check_reach(p.dir, clip, "hand");
            }
        }
}

TEST_CASE(
    "anim2d.generate attack and hit: every foot and paw on its IK target reaches it, the quadruped's front legs too") {
    for (const char* templ : {"humanoid_side", "humanoid_front", "quadruped", "bird"})
        for (const char* kind : {"attack", "hit"}) {
            CAPTURE(std::string(templ));
            CAPTURE(std::string(kind));
            Gen p;
            p.rig(templ);
            p.made(kind, std::string(kind) == "hit" ? Json({{"force", 2.0}}) : Json::object());
            check_reach(p.dir, p.clip(std::string("anim/hero_") + kind + ".anim.json"), "");
            if (std::string(kind) == "hit") {
                p.made(kind, {{"from", "back"}, {"force", 2.0}});
                check_reach(p.dir, p.clip("anim/hero_hit.anim.json"), "");
            }
        }
}

TEST_CASE("anim2d.generate attack and hit without IK: the folded legs keep every foot on the ground") {
    for (const char* templ : {"humanoid_side", "humanoid_front", "quadruped", "bird"})
        for (const char* kind : {"attack", "hit"}) {
            CAPTURE(std::string(templ));
            CAPTURE(std::string(kind));
            Gen p;
            p.rig(templ, false);
            p.made(kind, std::string(kind) == "hit" ? Json({{"force", 2.0}}) : Json::object());
            const Json clip = p.clip(std::string("anim/hero_") + kind + ".anim.json");
            auto rig = read_rig2d(p.dir, "prefabs/hero.prefab.json", std::nullopt);
            REQUIRE(rig.ok());
            const Fk fk{rig.value(), clip};
            const Rig2D& r = rig.value();
            int checked = 0;
            for (const char* name : {"foot_l", "foot_r", "hand_l", "hand_r"}) {
                const int bi = r.find_bone(name);
                // the paws of a quadruped count (hand_*), the hands of a humanoid swing
                if (bi < 0 ||
                    (r.templateId == "humanoid_side" || r.templateId == "humanoid_front" ? name[0] == 'h' : false))
                    continue;
                const double restY = fk.joint(r.bones[std::size_t(bi)], -1)[1];
                for (int k = 0; k <= 20; ++k) {
                    CAPTURE(std::string(name));
                    CAPTURE(k);
                    // the keys are rounded to 1e-4: anything past that is a foot that sinks or lifts
                    CHECK(std::abs(fk.joint(r.bones[std::size_t(bi)], k)[1] - restY) < 0.002);
                }
                ++checked;
            }
            CHECK(checked >= 2);
        }
}

TEST_CASE("anim2d.generate without IK: a front view keeps its legs straight, whatever the action") {
    for (const char* kind : {"jump", "attack", "hit", "death"}) {
        CAPTURE(std::string(kind));
        Gen p;
        p.rig("humanoid_front", false);
        p.made(kind);
        const Json clip = p.clip(std::string("anim/hero_") + kind + ".anim.json");
        for (const char* path : {"hips/leg_upper_l/leg_lower_l", "hips/leg_upper_r/leg_lower_r"}) {
            const Json* t = find_track(clip, path, "rotation.z");
            if (!t) continue;
            for (const Json& k : (*t)["keys"]) CHECK(k["value"] == (*t)["keys"][0]["value"]);
        }
    }
}

TEST_CASE("anim2d.generate actions: a chain and a rig without legs get errors that say what the kind accepts") {
    Gen c;
    c.rig("chain");
    for (const char* kind : {"jump", "attack", "hit", "death"}) {
        CAPTURE(std::string(kind));
        const CommandResult bad = c.make(kind);
        REQUIRE_FALSE(bad.ok);
        const std::string e = bad.error.dump();
        CHECK(e.find("humanoid_side, humanoid_front, quadruped and bird") != std::string::npos);
        CHECK(e.find("chain") != std::string::npos);
        CHECK_FALSE(c.exists(std::string("anim/hero_") + kind + ".anim.json"));
    }
    // legs missing: the reader or the kind says which bones to add
    Gen n;
    Json prefab = prefab_of(*find_rig2d_template("humanoid_side"), false);
    std::function<void(Json&)> strip = [&](Json& node) {
        if (!node.contains("children")) return;
        Json kept = Json::array();
        for (Json& ch : node["children"]) {
            if (ch["name"].get<std::string>().rfind("leg_", 0) == 0) continue;
            strip(ch);
            kept.push_back(ch);
        }
        node["children"] = kept;
    };
    strip(prefab["entity"]);
    write_all(n.file("prefabs/hero.prefab.json"), prefab.dump(2));
    const CommandResult bad = n.make("jump");
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("leg_") != std::string::npos);
    CHECK_FALSE(n.exists("anim/hero_jump.anim.json"));
}
