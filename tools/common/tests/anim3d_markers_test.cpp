// anim3d.sync_markers, anim3d.mirror and anim3d.blend_space (docs/animation/ANIMATION_3D_BLEND.md): the markers found
// against the plants the generator knows, what the other anim3d commands do with them, and a generated walk/run blend
// that validates and plays without a jump in the feet.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

std::string mannequin() {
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

constexpr const char* kRig = "assets/models/hero.rig.glb";
constexpr const char* kWalk = "anim/hero_walk.anim.json";
constexpr const char* kGraph = "anim/hero_locomotion.animgraph.json";

struct MarkerProject : AssetsProject {
    MarkerProject() {
        write_all(file("assets/models/hero.model.json"), mannequin());
        ok("rig.create", {{"path", "assets/models/hero.rig.json"},
                          {"model", "assets/models/hero.model.json"},
                          {"template", "humanoid"}});
    }
    Json generate(const std::string& out, const std::string& kind, const Json& params = Json::object()) {
        return ok("anim3d.generate",
                  {{"rig", kRig}, {"kind", kind}, {"out", out}, {"params", params}, {"markers", true}});
    }
    Json doc(const std::string& rel) const { return parse_json(read_all(file(rel)), rel).value(); }
    std::string error(const std::string& name, const Json& args) const {
        const CommandResult r = call(name, args);
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
};

std::vector<double> times_of(const Json& markers, const std::string& name) {
    std::vector<double> out;
    for (const Json& m : markers)
        if (m["name"] == name) out.push_back(m["time"].get<double>());
    std::sort(out.begin(), out.end());
    return out;
}

// Every time of `a` has one of `b` within `tolerance` seconds, going round a loop of `duration`.
bool same_times(const std::vector<double>& a, const std::vector<double>& b, double duration, double tolerance) {
    if (a.size() != b.size()) return false;
    return std::all_of(a.begin(), a.end(), [&](double t) {
        return std::any_of(b.begin(), b.end(), [&](double u) {
            const double d = std::fabs(t - u);
            return std::min(d, std::fabs(duration - d)) <= tolerance;
        });
    });
}

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

struct ProjectRoot {
    std::filesystem::path saved = fs::project_root();
    explicit ProjectRoot(const std::string& dir) { fs::set_project_root(dir); }
    ~ProjectRoot() { fs::set_project_root(saved); }
};

}  // namespace

TEST_CASE("anim3d.sync_markers finds the plants of generated clips within a frame of the generator's own") {
    MarkerProject p;
    const std::pair<const char*, Json> clips[] = {
        {"walk", Json::object()}, {"run", Json::object()}, {"walk", Json::object({{"direction", 90}})}};
    int n = 0;
    for (const auto& [kind, params] : clips) {
        const std::string out = std::format("anim/clip{}.anim.json", n++);
        const Json made = p.generate(out, kind, params);
        INFO(kind, " ", params.dump(), " ", made.dump());
        const Json truth = made["markerList"];
        const double duration = p.doc(out)["duration"].get<double>();
        const std::string before = read_all(p.file(out));
        const Json found = p.ok("anim3d.sync_markers", {{"path", out}, {"detect", true}, {"dryRun", true}});
        CHECK(found["source"] == "detected");
        CHECK(found["confidence"] != "low");
        CHECK(read_all(p.file(out)) == before);
        for (const char* side : {"footL", "footR"}) {
            INFO(side, " ", found.dump());
            REQUIRE_FALSE(times_of(truth, side).empty());
            CHECK(same_times(times_of(truth, side), times_of(found["markerList"], side), duration, 1.0 / 30.0));
        }
    }
}

TEST_CASE("sync markers follow the clip through mirror, stretch, a shorter duration, retarget and clean") {
    MarkerProject p;
    p.generate(kWalk, "walk");
    const Json walk = p.doc(kWalk);
    const double duration = walk["duration"].get<double>();
    REQUIRE(walk["markers"].size() >= 2);

    p.ok("anim3d.mirror", {{"path", kWalk}, {"rig", kRig}, {"out", "anim/mirrored.anim.json"}});
    const Json mirrored = p.doc("anim/mirrored.anim.json");
    CHECK(same_times(times_of(walk["markers"], "footL"), times_of(mirrored["markers"], "footR"), duration, 1e-4));
    CHECK(same_times(times_of(walk["markers"], "footR"), times_of(mirrored["markers"], "footL"), duration, 1e-4));
    p.ok("anim3d.mirror", {{"path", "anim/mirrored.anim.json"}, {"rig", kRig}});  // and back, in place
    const Json back = p.doc("anim/mirrored.anim.json");
    CHECK(back["markers"] == walk["markers"]);
    CHECK(back["contacts"] == walk["contacts"]);

    p.ok("anim3d.retarget", {{"path", kWalk}, {"to", kRig}, {"out", "anim/retargeted.anim.json"}});
    CHECK(p.doc("anim/retargeted.anim.json")["markers"] == walk["markers"]);
    p.ok("anim3d.clean", {{"path", kWalk}, {"out", "anim/cleaned.anim.json"}});
    CHECK(p.doc("anim/cleaned.anim.json")["markers"] == walk["markers"]);

    p.ok("anim3d.set_clip", {{"path", kWalk}, {"duration", duration * 2}, {"stretch", true}});
    const Json slow = p.doc(kWalk);
    REQUIRE(slow["markers"].size() == walk["markers"].size());
    for (std::size_t i = 0; i < walk["markers"].size(); ++i)
        CHECK(slow["markers"][i]["time"].get<double>() ==
              doctest::Approx(walk["markers"][i]["time"].get<double>() * 2).epsilon(1e-3));

    // A shorter duration (the keys end before it) drops the markers past it.
    write_all(p.file("anim/short.anim.json"),
              R"({"format":"factoria.anim3d/1","duration":2,"tracks":[{"bone":"hips","channel":"translation",)"
              R"("keys":[{"t":0,"value":[0,1,0]},{"t":0.5,"value":[0,1,0]}]}],)"
              R"("markers":[{"name":"footL","time":0.2},{"name":"footR","time":1.5}]})");
    const Json cut = p.ok("anim3d.set_clip", {{"path", "anim/short.anim.json"}, {"duration", 1}});
    CHECK(cut["droppedMarkers"] == 1);
    CHECK(times_of(p.doc("anim/short.anim.json")["markers"], "footL") == std::vector<double>{0.2});
    CHECK(p.doc("anim/short.anim.json")["markers"].size() == 1);
}

TEST_CASE("anim3d.sync_markers writes markers given by hand, reads them back and undoes them") {
    MarkerProject p;
    p.generate(kWalk, "walk");
    const std::string before = read_all(p.file(kWalk));
    const Json list = Json::parse(R"([{"name":"footR","time":0.5},{"name":"footL","time":0.1},
                                      {"name":"handL","time":0.3}])");
    const Json r = p.ok("anim3d.sync_markers", {{"path", kWalk}, {"markers", list}});
    CHECK(r["source"] == "given");
    CHECK(r["markerList"][0]["name"] == "footL");  // in time order
    CHECK(p.doc(kWalk)["markers"].size() == 3);
    CHECK(p.ok("anim3d.info", {{"path", kWalk}})["markerList"] == r["markerList"]);
    // Detection replaces the feet and keeps the hand.
    const Json again = p.ok("anim3d.sync_markers", {{"path", kWalk}, {"detect", true}});
    CHECK(times_of(again["markerList"], "handL") == std::vector<double>{0.3});
    p.ok("anim3d.restore", again["undo"]["args"]);
    p.ok("anim3d.restore", r["undo"]["args"]);
    CHECK(p.doc(kWalk) == parse_json(before, kWalk).value());
    // [] removes them.
    p.ok("anim3d.sync_markers", {{"path", kWalk}, {"markers", Json::array()}});
    CHECK_FALSE(p.doc(kWalk).contains("markers"));
}

TEST_CASE("anim3d.sync_markers refuses hostile and contradictory arguments and leaves the file alone") {
    MarkerProject p;
    p.generate(kWalk, "walk");
    const std::string before = read_all(p.file(kWalk));
    Json many = Json::array();
    for (int i = 0; i < 300; ++i) many.push_back(Json::object({{"name", "footL"}, {"time", 0.1}}));
    const std::pair<Json, const char*> cases[] = {
        {{{"markers", "footL"}}, "/markers"},
        {{{"markers", many}}, "at most"},
        {{{"markers", Json::parse(R"([{"name":"footL","time":99}])")}}, "/markers/0/time"},
        {{{"markers", Json::parse(R"([{"name":"footL","time":-1}])")}}, "/markers/0/time"},
        {{{"markers", Json::parse(R"([{"name":"","time":0.1}])")}}, "/markers/0/name"},
        {{{"markers", Json::parse(R"([{"name":"footL","time":0.1,"tme":2}])")}}, "time"},
        {{{"markers", Json::parse("[7]")}}, "/markers/0"},
        {{{"markers", Json::array()}, {"detect", true}}, "contradict"},
        {{{"limbs", Json::array({"tail"})}}, "/limbs/0"},
        {{{"limbs", 3}}, "/limbs"},
        {{{"detect", true}, {"contactHeight", -4}}, "contactHeight"},
        {{{"graph", "anim/x.animgraph.json"}}, "graph"},
        {{{"clip", "Walk"}}, "clip"},
        {{{"nope", 1}}, "nope"}};
    for (const auto& [extra, expected] : cases) {
        Json args = extra;
        args["path"] = kWalk;
        const std::string error = p.error("anim3d.sync_markers", args);
        INFO(extra.dump().substr(0, 200), " -> ", error);
        CHECK(has(error, expected));
    }
    CHECK(has(p.error("anim3d.sync_markers", {{"path", "../out.anim.json"}}), "path"));
    CHECK(has(p.error("anim3d.sync_markers", {{"path", kRig}}), "clip"));
    CHECK(has(p.error("anim3d.sync_markers", {{"path", "anim/none.anim.json"}}), "none.anim.json"));
    CHECK(read_all(p.file(kWalk)) == before);
}

TEST_CASE("anim3d.sync_markers on an animation of a .glb gives the graph's markers block and writes it") {
    MarkerProject p;
    std::filesystem::create_directories(p.file("assets/models"));
    std::filesystem::copy_file(std::filesystem::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                               p.file("assets/models/two.gltf"));
    const Json graph = Json::parse(R"({"format":"factoria.animgraph/1",
        "states":{"walk":{"clip":"Slide"}}})");
    write_all(p.file(kGraph), graph.dump(2));
    const Json list = Json::parse(R"([{"name":"footL","time":0.1},{"name":"footR","time":0.6}])");
    const Json args = {{"path", "assets/models/two.gltf"}, {"clip", "Slide"}, {"markers", list}, {"graph", kGraph}};
    const Json r = p.ok("anim3d.sync_markers", args);
    CHECK(r["block"]["markers"]["Slide"].size() == 2);
    CHECK(p.doc(kGraph)["markers"]["Slide"].size() == 2);
    p.ok("anim3d.restore", r["undo"]["args"]);
    CHECK(p.doc(kGraph) == graph);
}

TEST_CASE("anim3d.blend_space writes clips and a graph that validates, and never replaces another one") {
    MarkerProject p;
    write_all(p.file("factoria.json"), R"({"format":"factoria.project/1","name":"Blend","id":"com.example.blend",)"
                                       R"("mainScene":"scenes/main.scene.json"})");

    const Json r = p.ok("anim3d.blend_space", {{"rig", kRig}});
    INFO(r.dump());
    // A scene that uses it, so the names the graph gives are checked against the Animator's clips too.
    const Json scene = {
        {"format", "factoria.scene/1"},
        {"entities", Json::array({{{"name", "hero"},
                                   {"components",
                                    {{"MeshRenderer", {{"mesh", kRig}}},
                                     {"Animator", {{"graph", kGraph}, {"clips", r["animator"]["clips"]}}}}}}})}};
    write_all(p.file("scenes/main.scene.json"), scene.dump(2));
    CHECK(r["type"] == "1d");
    REQUIRE(r["points"].size() == 4);  // idle, walk, jog, run
    double last = -1;
    for (const Json& point : r["points"]) {
        CHECK(point["speed"].get<double>() > last);
        last = point["speed"].get<double>();
    }
    const Json graph = p.doc(kGraph);
    CHECK(graph["states"]["locomotion"]["blend"]["points"].size() == 4);
    const ValidationReport report = validate_project(p.dir);
    // The bare project has its own complaints (no AGENTS.md, no tests); none is about the blend.
    CHECK(report.scenesChecked == 1);
    auto about_blend = [](const std::vector<ValidationIssue>& issues) {
        std::string out;
        for (const ValidationIssue& issue : issues)
            if (has(issue.file, "anim") || has(issue.file, "scenes/")) out += issue.to_string() + "\n";
        return out;
    };
    CHECK(about_blend(report.errors) == "");
    CHECK(about_blend(report.warnings) == "");

    // The same call again reuses what is there; a graph that differs is not replaced unasked.
    const std::string before = read_all(p.file(kGraph));
    p.ok("anim3d.blend_space", {{"rig", kRig}});
    CHECK(read_all(p.file(kGraph)) == before);
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"speeds", {0, 1.2}}}), "overwrite"));
    CHECK(read_all(p.file(kGraph)) == before);

    // The undos take everything it wrote back.
    for (const Json& undo : r["undos"]) p.ok("anim3d.restore", undo["args"]);
    CHECK_FALSE(p.exists(kGraph));
    CHECK_FALSE(p.exists(kWalk));
}

TEST_CASE("anim3d.blend_space with directions writes a 2D blend of strafes") {
    MarkerProject p;
    const Json r = p.ok("anim3d.blend_space", {{"rig", kRig}, {"directions", true}, {"speeds", {0, 1.2}}});
    INFO(r.dump());
    CHECK(r["type"] == "2d");
    CHECK(r["points"].size() == 9);  // idle and the eight ways
    std::set<std::string> clips;
    for (const Json& point : r["points"]) clips.insert(point["clip"].get<std::string>());
    CHECK(clips.size() == 9);
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"speeds", {-1}}}), "speeds"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"speeds", Json::array()}}), "speeds"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"directions", {0, 400}}}), "directions"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"out", "anim/x.json"}}), ".animgraph.json"));
}

TEST_CASE("the generated walk and run blend plays from standing to running without a jump in the feet") {
    MarkerProject p;
    const Json r = p.ok("anim3d.blend_space", {{"rig", kRig}});
    const double run = r["points"].back()["speed"].get<double>();
    const ProjectRoot root(p.dir);

    World w;
    const Entity e = w.create("hero", "hero");
    w.add<MeshRenderer>(e).mesh = kRig;
    const Json fields = {{"graph", kGraph}, {"clips", r["animator"]["clips"]}};
    REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &w.add<Animator>(e), fields).ok());
    auto skeleton = load_skeleton(kRig);
    REQUIRE(skeleton.ok());
    const SkeletonAsset& sk = **skeleton;
    int feet[2] = {-1, -1};
    for (std::size_t i = 0; i < sk.nodes.size(); ++i) {
        if (sk.nodes[i].name == "foot_l") feet[0] = int(i);
        if (sk.nodes[i].name == "foot_r") feet[1] = int(i);
    }
    REQUIRE(feet[0] >= 0);
    REQUIRE(feet[1] >= 0);

    Vec3 previous[2];
    auto step = [&](double speed) {
        REQUIRE(animator_set(w, e, "speed", speed).ok());
        w.events().clear();
        update_animators(w, 1.0f / 60.0f);
        w.advance_clock(1.0f / 60.0f);
        w.flush();
        const std::vector<Mat4> globals = pose_globals(sk, w.get<Animator>(e)->rt.pose);
        double moved = 0;
        for (int side = 0; side < 2; ++side) {
            const Vec3 at = globals[std::size_t(feet[side])].transform_point({0, 0, 0});
            moved = std::max(moved, double(length(at - previous[side])));
            previous[side] = at;
        }
        return moved;
    };
    update_animators(w, 1.0f / 60.0f);  // the Animator starts
    REQUIRE(w.get<Animator>(e)->state == "locomotion");
    // How far a foot goes in one frame at full speed: what no frame of the way there may exceed by much.
    for (int i = 0; i < 120; ++i) step(run);
    double running = 0;
    for (int i = 0; i < 120; ++i) running = std::max(running, step(run));
    CHECK(running > 0.03);
    for (int i = 0; i < 120; ++i) step(0);
    double worst = 0, worstAt = 0;
    for (int i = 0; i <= 600; ++i) {  // ten seconds from standing to running
        const double speed = run * i / 600.0;
        if (const double moved = step(speed); moved > worst) worst = moved, worstAt = speed;
    }
    INFO("worst step ", worst, " at speed ", worstAt, ", running ", running);
    CHECK(worst <= running * 1.5);
}
