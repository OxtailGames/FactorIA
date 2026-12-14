// anim.exposure on a 3D bone clip: the picture, the planted feet that slide, pops, limits and the teaching errors (the 2D clip is
// tested in tools/authoring/tests/anim_commands_tests.cpp).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <format>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"

using namespace fa;
using namespace fa::testing;

namespace {

std::string person() {
    return R"({"format":"factoria.model/1","nodes":[
      {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
      {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
      {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
      {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
      {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
      {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
      {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
      {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
}

bool contains(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

const char* kHero = "assets/models/hero.rig.glb";

struct ExposureProject : AssetsProject {
    Engine engine;
    ExposureProject() {
        write_all(file("assets/models/hero.model.json"), person());
        ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                          {"model", "assets/models/hero.model.json"},
                          {"template", "humanoid"}});
        ok("anim3d.generate", {{"rig", kHero}, {"kind", "walk"}, {"out", "anim/hero_walk.anim.json"}});
        authoring::install();
        write_all(
            file("factoria.json"),
            R"({"format":"factoria.project/1","name":"Exposure","id":"com.example.exposure","mainScene":"scenes/main.scene.json"})");
        write_all(file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[]})");
        EngineConfig cfg;
        cfg.projectDir = dir;
        cfg.headless = true;
        cfg.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    }
    Json clip(const std::string& rel) const { return parse_json(read_all(file(rel)), rel).value(); }
    CommandResult run(Json args) { return engine.commands().call("anim.exposure", args); }
    Image picture(Json args, const std::string& png) {
        args["path"] = file(png).generic_string();
        CommandResult r = run(args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        auto img = load_image(file(png).generic_string());
        REQUIRE(img.ok());
        return *img;
    }
};

int coloured_pixels(const Image& img) {
    int n = 0;
    for (int y = 0; y < img.height - 40; ++y)
        for (int x = 0; x < img.width; ++x) {
            const std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
            if (std::max({p[0], p[1], p[2]}) - std::min({p[0], p[1], p[2]}) > 120) ++n;
        }
    return n;
}

int darkest(const Image& img) {
    int d = 255;
    for (int y = 0; y < img.height - 40; ++y)
        for (int x = 0; x < img.width; ++x) {
            const std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
            d = std::min(d, (p[0] + p[1] + p[2]) / 3);
        }
    return d;
}

}  // namespace

TEST_CASE("anim.exposure draws a 3D clip with its layers, reports sliding feet and joints past their limits") {
    ExposureProject p;
    const Json base = {{"clip", "anim/hero_walk.anim.json"}, {"rig", kHero}, {"width", 600}};
    // A walk whose ground does not move under the feet: every planted foot slides.
    Json slide = p.clip("anim/hero_walk.anim.json");
    REQUIRE(slide["groundSpeed"].get<double>() > 0.5);
    slide["groundSpeed"] = 0.0;
    write_all(p.file("anim/slide.anim.json"), slide.dump(1));
    Json slideArgs = base;
    slideArgs["clip"] = "anim/slide.anim.json";

    const Image all = p.picture(slideArgs, "all.png");
    Json trails = slideArgs, ghosts = slideArgs, skeleton = slideArgs, contacts = slideArgs;
    trails["mode"] = "trails";
    ghosts["mode"] = "ghosts";
    skeleton["mode"] = "skeleton";
    contacts["mode"] = "contacts";
    CHECK(coloured_pixels(p.picture(trails, "trails.png")) > 100);
    CHECK(coloured_pixels(p.picture(skeleton, "skeleton.png")) == 0);
    CHECK(coloured_pixels(p.picture(contacts, "contacts.png")) > 20);
    // The oldest ghost (alone, over a two-pose window) is fainter than the solid final pose.
    ghosts["step"] = slide["duration"];
    skeleton["step"] = slide["duration"];
    const int faint = darkest(p.picture(ghosts, "ghosts.png"));
    const int solid = darkest(p.picture(skeleton, "skeleton.png"));
    CHECK(faint > solid + 40);
    CHECK(coloured_pixels(all) > 100);
    // Deterministic: the same input gives the same bytes.
    CHECK(p.picture(slideArgs, "all2.png").rgba == all.rgba);

    CommandResult r = p.run(slideArgs);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["joints"].get<int>() > 10);
    bool skates = false;
    for (const Json& foot : r.result["feet"])
        if (foot["known"] == true && foot["skates"] == true) {
            skates = true;
            CHECK(foot["slide"].get<double>() > 0.05);
            CHECK(foot["to"].get<double>() != foot["from"].get<double>());
        }
    CHECK_MESSAGE(skates, r.result["feet"].dump());
    // With the ground moving, the planted feet do not slide.
    CommandResult walk = p.run(base);
    REQUIRE_MESSAGE(walk.ok, walk.error.dump());
    for (const Json& foot : walk.result["feet"]) CHECK(foot["skates"] == false);
    CHECK(contains(walk.result["notes"].dump(), "limits were not checked"));

    // A joint past its limit: the first rotation track's bone, asked to stay in an impossible range.
    std::string bone;
    for (const Json& tr : slide["tracks"])
        if (tr["channel"] == "rotation") {
            bone = tr["bone"].get<std::string>();
            break;
        }
    REQUIRE_FALSE(bone.empty());
    Json limited = base;
    limited["limits"] = Json::object({{bone, Json::object({{"x", Json::array({1000, 1001})}})}});
    CommandResult lim = p.run(limited);
    REQUIRE_MESSAGE(lim.ok, lim.error.dump());
    REQUIRE(lim.result["limitCount"].get<int>() >= 1);
    CHECK(lim.result["limits"][0]["joint"] == bone);
    CHECK(lim.result["limits"][0]["by"].get<double>() > 100);
    CHECK(lim.result["limits"][0]["axis"] == "x");
}

TEST_CASE("anim.exposure finds a one-frame jump of a 3D clip and teaches on bad input") {
    ExposureProject p;
    Json jump = p.clip("anim/hero_walk.anim.json");
    const double duration = jump["duration"].get<double>();
    const double mid = duration * 0.5;
    Json tracks = Json::array();
    for (const Json& tr : jump["tracks"])
        if (!(tr["bone"] == "root" && tr["channel"] == "translation")) tracks.push_back(tr);
    tracks.push_back(Json{{"bone", "root"},
                          {"channel", "translation"},
                          {"keys", Json::array({Json{{"t", 0.0}, {"value", Json::array({0, 0, 0})}},
                                                Json{{"t", mid}, {"value", Json::array({0, 0, 0})}},
                                                Json{{"t", mid + 0.001}, {"value", Json::array({0, 0, 3})}},
                                                Json{{"t", duration}, {"value", Json::array({0, 0, 3})}}})}});
    jump["tracks"] = tracks;
    write_all(p.file("anim/jump.anim.json"), jump.dump(1));
    const double step = duration / 20.0;
    CommandResult r = p.run({{"clip", "anim/jump.anim.json"}, {"rig", kHero}, {"step", step}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    bool found = false;
    for (const Json& pop : r.result["pops"])
        if (std::fabs(pop["t"].get<double>() - (mid + step)) < 0.01) {
            found = true;
            CHECK(pop["distance"].get<double>() > 2.0);
        }
    CHECK_MESSAGE(found, r.result["pops"].dump());
    // A clean walk has no pop and no crash.
    CommandResult clean = p.run({{"clip", "anim/hero_walk.anim.json"}, {"rig", kHero}});
    REQUIRE_MESSAGE(clean.ok, clean.error.dump());
    CHECK(clean.result["popCount"] == 0);

    auto error = [&](Json args) {
        CommandResult e = p.run(args);
        REQUIRE_FALSE(e.ok);
        return e.error.dump();
    };
    const Json base = {{"clip", "anim/hero_walk.anim.json"}, {"rig", kHero}};
    Json bad = base;
    bad["step"] = -1;
    CHECK(contains(error(bad), "/step"));
    bad = base;
    bad["from"] = 1.0;
    bad["to"] = 0.5;
    CHECK(contains(error(bad), "/from"));
    bad = base;
    bad["step"] = 0.0001;
    CHECK(contains(error(bad), "Raise `step`"));
    bad = base;
    bad["limits"] = Json::object({{"kne_l", Json::object({{"x", Json::array({0, 1})}})}});
    CHECK(contains(error(bad), "kne_l"));
    bad = base;
    bad["rig"] = "assets/models/nope.rig.glb";
    CHECK_FALSE(p.run(bad).ok);
    CHECK(contains(error({{"clip", "anim/nope.anim.json"}}), "does not exist"));
}

TEST_CASE(
    "anim.exposure: the 600-pose cap counts the closing pose, and limits are validated before they are measured") {
    ExposureProject p;
    const Json base = {{"clip", "anim/hero_walk.anim.json"}, {"rig", kHero}, {"width", 256}};
    const double duration = p.clip("anim/hero_walk.anim.json")["duration"].get<double>();
    Json args = base;
    args["step"] = duration / 599.0;  // exactly 600 poses, the last one at `to`
    CommandResult r = p.run(args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["samples"] == 600);
    args["step"] = duration / 598.5;  // 599 on the grid + the closing pose = 600
    r = p.run(args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["samples"] == 600);
    args["step"] = duration / 599.5;  // 600 on the grid + the closing pose = 601
    r = p.run(args);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(r.error.dump(), "over the cap of 600"));
    // The default is 24 steps: 25 poses.
    r = p.run(base);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["samples"] == 25);

    auto error = [&](Json limits) {
        Json a = base;
        a["limits"] = limits;
        CommandResult e = p.run(a);
        REQUIRE_FALSE(e.ok);
        return e.error.dump();
    };
    CHECK(contains(error(Json::array()), "/limits"));
    CHECK(contains(error(Json::object({{"root", 5}})), "/limits/root"));
    const std::string axis = error(Json::object({{"root", Json::object({{"w", Json::array({0, 1})}})}}));
    CHECK(contains(axis, "/limits/root/w"));
    CHECK(contains(axis, "not an axis"));
    // A malformed range of a bone the clip has no rotation track for is still an error, not a silent skip.
    CHECK(contains(error(Json::object({{"root", Json::object({{"x", Json::array({1})}})}})), "[min, max]"));
    // A bone with no rotation track: a note. (The generated walk sways its root, so a copy drops that track.)
    Json still = p.clip("anim/hero_walk.anim.json");
    Json kept = Json::array();
    for (const Json& tr : still["tracks"])
        if (!(tr["bone"] == "root" && tr["channel"] == "rotation")) kept.push_back(tr);
    REQUIRE(kept.size() < still["tracks"].size());
    still["tracks"] = kept;
    write_all(p.file("anim/still_root.anim.json"), still.dump(1));
    Json noTrack = base;
    noTrack["clip"] = "anim/still_root.anim.json";
    noTrack["limits"] = Json::object({{"root", Json::object({{"x", Json::array({0, 1})}})}});
    r = p.run(noTrack);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(contains(r.result["notes"].dump(), "no rotation track for 'root'"));
}

TEST_CASE("anim.exposure: notes for an unknown contact bone and for quaternion clips, capped at 10 and 'and N more'") {
    ExposureProject p;
    Json clip = p.clip("anim/hero_walk.anim.json");
    const double duration = clip["duration"].get<double>();
    Json contacts = Json::array();
    for (int i = 0; i < 12; ++i)
        contacts.push_back(Json{{"bone", std::format("ghost_{}", i)}, {"from", 0.0}, {"to", duration * 0.5}});
    clip["contacts"] = contacts;
    write_all(p.file("anim/ghost.anim.json"), clip.dump(1));
    CommandResult r = p.run({{"clip", "anim/ghost.anim.json"}, {"rig", kHero}, {"width", 256}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& notes = r.result["notes"];
    CHECK(contains(notes.dump(), "ghost_0"));
    REQUIRE(notes.size() == 11);
    CHECK(contains(notes[10].get<std::string>().c_str(), "more"));

    // A quaternion clip cannot check euler limits: a note, no error.
    Json quat = p.clip("anim/hero_walk.anim.json");
    quat["rotation"] = "quat";
    for (Json& tr : quat["tracks"])
        if (tr["channel"] == "rotation")
            for (Json& k : tr["keys"]) {
                k["value"] = Json::array({0, 0, 0, 1});
                k.erase("interp");
            }
    write_all(p.file("anim/quat.anim.json"), quat.dump(1));
    r = p.run({{"clip", "anim/quat.anim.json"},
               {"rig", kHero},
               {"width", 256},
               {"limits", Json::object({{"root", Json::object({{"x", Json::array({0, 1})}})}})}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(contains(r.result["notes"].dump(), "quaternion"));
}
