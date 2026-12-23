// anim3d.sync_markers, anim3d.mirror and anim3d.blend_space (docs/animation/ANIMATION_3D_BLEND.md): the markers found
// against the plants the generator knows, what the other anim3d commands do with them, and a generated walk/run blend
// that validates and plays without a jump in the feet.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <format>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/anim3d.h"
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

// The generated walk as an animation that travels: from `shift` of its length (a part of it) for `length` of it, the
// hips moving forward with the ground under the feet, so a planted foot stays where it is and the pose does not close.
Anim3DClip travelling(const Anim3DClip& walk, float shift, float length) {
    Anim3DClip out = walk;
    out.duration = walk.duration * length;
    out.loop = false;
    out.quat = true;
    out.groundSpeed = 0;
    out.tracks.clear();
    out.contacts.clear();
    out.markers.clear();
    out.events.clear();
    const int frames = static_cast<int>(std::lround(30.0f * length));
    bool moved = false;
    for (const Anim3DTrack& track : walk.tracks) {
        if (track.channel != Anim3DChannel::Rotation && track.channel != Anim3DChannel::Translation) continue;
        Anim3DTrack made;
        made.bone = track.bone;
        made.channel = track.channel;
        const bool carries = track.bone == "root" && track.channel == Anim3DChannel::Translation;
        moved = moved || carries;
        for (int i = 0; i <= frames; ++i) {
            ClipKey key;
            key.t = out.duration * float(i) / float(frames);
            key.interp = ClipInterp::Linear;
            key.value = sample_anim3d_track(track, walk.quat, std::fmod(walk.duration * shift + key.t, walk.duration));
            if (track.channel == Anim3DChannel::Rotation && !walk.quat) {
                const Quat q = Quat::from_euler_deg({key.value[0], key.value[1], key.value[2]});
                key.value = {q.x, q.y, q.z, q.w};
            }
            if (carries) key.value[2] += walk.groundSpeed * key.t;
            made.keys.push_back(key);
        }
        out.tracks.push_back(std::move(made));
    }
    if (!moved) {  // hips that never leave their place in the clip still travel
        Anim3DTrack made;
        made.bone = "root";
        made.channel = Anim3DChannel::Translation;
        for (int i = 0; i <= frames; ++i) {
            ClipKey key;
            key.t = out.duration * float(i) / float(frames);
            key.interp = ClipInterp::Linear;
            key.value = {0, 0, walk.groundSpeed * key.t, 0};
            made.keys.push_back(key);
        }
        out.tracks.push_back(std::move(made));
    }
    return out;
}

// The .glb as another program names its bones: the hips are "Hips" and no bone has a role for them (both words are as long as
// the ones they replace, so the chunk sizes stand).
std::string with_foreign_hips(std::string bytes) {
    std::size_t renamed = 0;
    for (const auto& [from, to] : {std::pair<std::string, std::string>{"\"name\":\"root\"", "\"name\":\"Hips\""},
                                   {"\"role\":\"root\"", "\"role\":\"none\""}})
        for (std::size_t at = bytes.find(from); at != std::string::npos; at = bytes.find(from, at + 1)) {
            bytes.replace(at, from.size(), to);
            ++renamed;
        }
    CHECK(renamed >= 2);
    return bytes;
}

// The .glb `bytes` with `clip` as one more animation called `name`.
std::string with_animation(const std::string& bytes, const Anim3DClip& clip, const std::string& name) {
    const auto u32 = [&](std::size_t at) {
        std::uint32_t v = 0;
        std::memcpy(&v, bytes.data() + at, 4);
        return v;
    };
    const std::size_t jsonSize = u32(12);
    Json doc = Json::parse(bytes.substr(20, jsonSize));
    std::string bin = bytes.substr(28 + jsonSize, u32(20 + jsonSize));
    const auto accessor = [&](const std::vector<float>& values, const char* type, std::size_t count) {
        Json view = {{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", values.size() * 4}};
        doc["bufferViews"].push_back(std::move(view));
        bin.append(reinterpret_cast<const char*>(values.data()), values.size() * 4);
        Json made = {
            {"bufferView", doc["bufferViews"].size() - 1}, {"componentType", 5126}, {"count", count}, {"type", type}};
        if (std::string_view(type) == "SCALAR") {
            made["min"] = Json::array({values.front()});
            made["max"] = Json::array({values.back()});
        }
        doc["accessors"].push_back(std::move(made));
        return doc["accessors"].size() - 1;
    };
    Json animation = {{"name", name}, {"samplers", Json::array()}, {"channels", Json::array()}};
    for (const Anim3DTrack& track : clip.tracks) {
        std::size_t node = 0;
        while (node < doc["nodes"].size() && doc["nodes"][node].value("name", "") != track.bone) ++node;
        INFO(track.bone);
        REQUIRE(node < doc["nodes"].size());
        const bool turns = track.channel == Anim3DChannel::Rotation;
        const Json rest = doc["nodes"][node].value("translation", Json::array({0, 0, 0}));
        std::vector<float> times, values;
        for (const ClipKey& key : track.keys) {
            times.push_back(key.t);
            for (std::size_t c = 0; c < (turns ? 4u : 3u); ++c)
                values.push_back(key.value[c] + (turns ? 0.0f : rest[c].get<float>()));
        }
        const std::size_t in = accessor(times, "SCALAR", times.size());
        const std::size_t out = accessor(values, turns ? "VEC4" : "VEC3", times.size());
        animation["samplers"].push_back({{"input", in}, {"output", out}, {"interpolation", "LINEAR"}});
        animation["channels"].push_back({{"sampler", animation["samplers"].size() - 1},
                                         {"target", {{"node", node}, {"path", turns ? "rotation" : "translation"}}}});
    }
    doc["animations"].push_back(std::move(animation));
    doc["buffers"][0]["byteLength"] = bin.size();
    std::string json = doc.dump();
    json.resize((json.size() + 3) / 4 * 4, ' ');
    bin.resize((bin.size() + 3) / 4 * 4, '\0');
    std::string out = "glTF";
    const auto put = [&](std::size_t v) {
        const auto w = static_cast<std::uint32_t>(v);
        out.append(reinterpret_cast<const char*>(&w), 4);
    };
    put(2);
    put(28 + json.size() + bin.size());
    put(json.size());
    out += "JSON" + json;
    put(bin.size());
    out.append("BIN\0", 4);
    return out + bin;
}

// The hero playing the graph anim3d.blend_space wrote, and how far its feet go in each fixed step.
struct Playing {
    ProjectRoot root;
    World world;
    Entity entity;
    std::shared_ptr<const SkeletonAsset> skeleton;
    int feet[2] = {-1, -1};
    Vec3 previous[2];

    Playing(const std::string& dir, const Json& clips) : root(dir) {
        entity = world.create("hero", "hero");
        world.add<MeshRenderer>(entity).mesh = kRig;
        const Json fields = {{"graph", kGraph}, {"clips", clips}};
        REQUIRE(object_patch_from_json(*TypeRegistry::global().find("Animator"), &world.add<Animator>(entity), fields)
                    .ok());
        auto loaded = load_skeleton(kRig);
        REQUIRE(loaded.ok());
        skeleton = *loaded;
        for (std::size_t i = 0; i < skeleton->nodes.size(); ++i) {
            if (skeleton->nodes[i].name == "foot_l") feet[0] = int(i);
            if (skeleton->nodes[i].name == "foot_r") feet[1] = int(i);
        }
        REQUIRE(feet[0] >= 0);
        REQUIRE(feet[1] >= 0);
        update_animators(world, 1.0f / 60.0f);  // the Animator starts
        REQUIRE(world.get<Animator>(entity)->state == "locomotion");
    }
    void set(const char* param, double value) { REQUIRE(animator_set(world, entity, param, value).ok()); }
    double step() {
        world.events().clear();
        update_animators(world, 1.0f / 60.0f);
        world.advance_clock(1.0f / 60.0f);
        world.flush();
        const std::vector<Mat4> globals = pose_globals(*skeleton, world.get<Animator>(entity)->rt.pose);
        double moved = 0;
        for (int side = 0; side < 2; ++side) {
            const Vec3 at = globals[std::size_t(feet[side])].transform_point({0, 0, 0});
            moved = std::max(moved, double(length(at - previous[side])));
            previous[side] = at;
        }
        return moved;
    }
};

// A scene that uses the graph, so the names it gives are checked against the Animator's clips too, and what validate
// says about them (the bare project has its own complaints, no AGENTS.md and no tests; none is about the blend).
std::string complaints_about_blend(const MarkerProject& p, const Json& blend) {
    write_all(p.file("factoria.json"), R"({"format":"factoria.project/1","name":"Blend","id":"com.example.blend",)"
                                       R"("mainScene":"scenes/main.scene.json"})");
    const Json scene = {
        {"format", "factoria.scene/1"},
        {"entities", Json::array({{{"name", "hero"},
                                   {"components",
                                    {{"MeshRenderer", {{"mesh", kRig}}},
                                     {"Animator", {{"graph", kGraph}, {"clips", blend["animator"]["clips"]}}}}}}})}};
    write_all(p.file("scenes/main.scene.json"), scene.dump(2));
    const ValidationReport report = validate_project(p.dir);
    CHECK(report.scenesChecked == 1);
    std::string out;
    for (const auto* list : {&report.errors, &report.warnings})
        for (const ValidationIssue& issue : *list)
            if (has(issue.file, "anim") || has(issue.file, "scenes/")) out += issue.to_string() + "\n";
    return out;
}

}  // namespace

TEST_CASE("anim3d.sync_markers reads a walk that travels as a cycle, and a part of one as no cycle") {
    MarkerProject p;
    p.generate(kWalk, "walk");
    const Json doc = p.doc(kWalk);
    const auto walk = parse_anim3d(doc, kWalk);
    REQUIRE(walk.ok());
    const double d = double((*walk)->duration);
    const double shift = 0.05;  // starts with both feet down: footL has just landed, footR has not left yet

    // The whole cycle, as a .glb animation and as a clip file that says it does not loop.
    const Anim3DClip cycle = travelling(**walk, float(shift), 1.0f);
    write_all(p.file("assets/models/walking.rig.glb"), with_animation(read_all(p.file(kRig)), cycle, "Travel"));
    write_all(p.file("anim/travel.anim.json"), anim3d_to_json(cycle).dump(2));
    const Json asGltf = {{"path", "assets/models/walking.rig.glb"}, {"clip", "Travel"}, {"dryRun", true}};
    const Json asFile = {{"path", "anim/travel.anim.json"}, {"detect", true}, {"dryRun", true}};
    for (const Json& args : {asGltf, asFile}) {
        const Json r = p.ok("anim3d.sync_markers", args);
        INFO(args.dump(), " ", r.dump());
        const Json list = r.contains("markerList") ? r["markerList"] : Json::array();
        for (const char* side : {"footL", "footR"}) {
            std::vector<double> expected = times_of(doc["markers"], side);
            for (double& t : expected) t = std::fmod(t - shift * d + d, d);
            REQUIRE(expected.size() == 1);
            CHECK(same_times(expected, times_of(list, side), d, 1.0 / 30.0));
        }
        REQUIRE(times_of(list, "footL").size() == 1);
        REQUIRE(times_of(list, "footR").size() == 1);
        CHECK(std::fabs(times_of(list, "footL")[0] - times_of(list, "footR")[0]) ==
              doctest::Approx(0.5 * d).epsilon(0.1));
    }

    // The same walk on a skeleton whose hips have another program's name.
    write_all(p.file("assets/models/walking.rig.glb"),
              with_foreign_hips(with_animation(read_all(p.file(kRig)), cycle, "Travel")));
    const Json foreign = p.ok("anim3d.sync_markers", asGltf);
    INFO(foreign.dump());
    CHECK(times_of(foreign["markerList"], "footL").size() == 1);
    CHECK(times_of(foreign["markerList"], "footR").size() == 1);

    // Seven tenths of it is no cycle: footL is down from the first frame and did not land there.
    const Anim3DClip part = travelling(**walk, float(shift), 0.7f);
    write_all(p.file("assets/models/walking.rig.glb"), with_animation(read_all(p.file(kRig)), part, "Travel"));
    const Json r = p.ok("anim3d.sync_markers", asGltf);
    INFO(r.dump());
    CHECK(times_of(r["markerList"], "footL").empty());
    REQUIRE(times_of(r["markerList"], "footR").size() == 1);
    CHECK(times_of(r["markerList"], "footR")[0] == doctest::Approx(0.45 * d).epsilon(0.08));
}

TEST_CASE("a turn on the spot is no cycle, a walk that turns as it goes is one") {
    MarkerProject p;
    const ProjectRoot root(p.dir);
    const auto rig = load_skeleton(kRig);
    REQUIRE(rig.ok());
    for (const bool walks : {false, true}) {
        Anim3DClip clip;
        clip.duration = 1.0f;
        clip.quat = false;
        clip.loop = false;
        Anim3DTrack turn, move;
        turn.bone = move.bone = "root";
        turn.channel = Anim3DChannel::Rotation;
        move.channel = Anim3DChannel::Translation;
        for (const float t : {0.0f, 1.0f}) {
            ClipKey key;
            key.t = t;
            key.value = {0, 90.0f * t, 0, 0};
            turn.keys.push_back(key);
            key.value = {0, 0, walks ? t : 0.0f, 0};
            move.keys.push_back(key);
        }
        clip.tracks = {turn, move};
        INFO(walks);
        CHECK(anim3d_is_cycle(clip, rig->get()) == walks);
    }
}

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
    const Json r = p.ok("anim3d.blend_space", {{"rig", kRig}});
    INFO(r.dump());
    CHECK(r["type"] == "1d");
    REQUIRE(r["points"].size() == 4);  // idle, walk, jog, run
    double last = -1;
    for (const Json& point : r["points"]) {
        CHECK(point["speed"].get<double>() > last);
        last = point["speed"].get<double>();
    }
    const Json graph = p.doc(kGraph);
    CHECK(graph["states"]["locomotion"]["blend"]["points"].size() == 4);
    CHECK(complaints_about_blend(p, r) == "");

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

    // A graph that already had an error is replaced on request and its undo brings it back as it was.
    const Json broken = Json::parse(R"({"format":"factoria.animgraph/1","states":{"a":{}}})");
    write_all(p.file(kGraph), broken.dump(2));
    const Json replaced = p.ok("anim3d.blend_space", {{"rig", kRig}, {"overwrite", true}});
    for (const Json& undo : replaced["undos"]) p.ok("anim3d.restore", undo["args"]);
    CHECK(p.doc(kGraph) == broken);
}

TEST_CASE("anim3d.blend_space takes back the clips it wrote when a later file cannot be written") {
    MarkerProject p;
    std::filesystem::create_directories(p.file("anim/hero_run.anim.json"));  // the last clip has nowhere to go
    const std::string error = p.error("anim3d.blend_space", {{"rig", kRig}, {"overwrite", true}});
    INFO(error);
    CHECK(has(error, "hero_run"));
    CHECK(has(error, "Nothing of this call was left written."));
    CHECK_FALSE(p.exists(kWalk));
    CHECK_FALSE(p.exists("anim/hero_idle.anim.json"));
    CHECK_FALSE(p.exists(kGraph));
    CHECK(std::filesystem::is_directory(p.file("anim/hero_run.anim.json")));
    if (p.exists("assets.json")) CHECK_FALSE(has(read_all(p.file("assets.json")), "anim/hero_walk.anim.json"));
}

TEST_CASE("anim3d.blend_space that fails half way puts back the clips it had replaced, and their records") {
    MarkerProject p;
    p.generate(kWalk, "walk", Json::object({{"direction", 90}}));
    const Json walk = p.doc(kWalk);
    const std::string records = read_all(p.file("assets.json"));
    std::filesystem::create_directories(p.file("anim/hero_run.anim.json"));
    const std::string error = p.error("anim3d.blend_space", {{"rig", kRig}, {"overwrite", true}});
    INFO(error);
    CHECK(has(error, "Nothing of this call was left written."));
    CHECK(p.doc(kWalk) == walk);
    CHECK(Json::parse(read_all(p.file("assets.json"))) == Json::parse(records));
}

TEST_CASE("anim3d.sync_markers that finds nothing answers with the markers the graph has") {
    MarkerProject p;
    p.generate("anim/hero_idle.anim.json", "idle");
    const auto idle = parse_anim3d(p.doc("anim/hero_idle.anim.json"), "anim/hero_idle.anim.json");
    REQUIRE(idle.ok());
    write_all(p.file("assets/models/idle.rig.glb"),
              with_animation(read_all(p.file(kRig)), travelling(**idle, 0.0f, 1.0f), "Idle"));
    const Json old = Json::parse(R"([{"name":"footL","time":0.1},{"name":"footR","time":0.6}])");
    const Json graph = {
        {"format", "factoria.animgraph/1"}, {"states", {{"idle", {{"clip", "Idle"}}}}}, {"markers", {{"Idle", old}}}};
    write_all(p.file(kGraph), graph.dump(2));
    const Json r =
        p.ok("anim3d.sync_markers", {{"path", "assets/models/idle.rig.glb"}, {"clip", "Idle"}, {"graph", kGraph}});
    INFO(r.dump());
    CHECK(r["written"] == false);
    CHECK(r["markerList"].size() == 2);
    CHECK(r["block"]["markers"]["Idle"].size() == 2);
    CHECK(p.doc(kGraph) == graph);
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
    CHECK(complaints_about_blend(p, r) == "");
    {
        Playing hero(p.dir, r["animator"]["clips"]);
        const double speed = 1.2, turn = 6.283185307179586;
        auto head = [&](double angle) {  // 0 forward, a quarter turn to the right
            hero.set("moveX", speed * std::sin(angle));
            hero.set("moveY", speed * std::cos(angle));
        };
        // The furthest a foot goes in one step holding each of the eight ways: what turning may not exceed by much.
        double steady = 0;
        for (int way = 0; way < 8; ++way) {
            head(turn * way / 8.0);
            for (int i = 0; i < 90; ++i) hero.step();
            for (int i = 0; i < 90; ++i) steady = std::max(steady, hero.step());
        }
        CHECK(steady > 0.01);
        head(0);
        for (int i = 0; i < 90; ++i) hero.step();
        double worst = 0, worstAt = 0;
        for (int i = 0; i <= 960; ++i) {  // once round in sixteen seconds
            const double angle = turn * i / 960.0;
            head(angle);
            if (const double moved = hero.step(); moved > worst) worst = moved, worstAt = angle;
        }
        INFO("worst step ", worst, " at angle ", worstAt, ", steady ", steady);
        CHECK(worst <= steady * 1.5);
    }
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"speeds", {-1}}}), "speeds"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"speeds", Json::array()}}), "speeds"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"directions", {0, 400}}}), "directions"));
    CHECK(has(p.error("anim3d.blend_space", {{"rig", kRig}, {"out", "anim/x.json"}}), ".animgraph.json"));
}

TEST_CASE("the generated walk and run blend plays from standing to running without a jump in the feet") {
    MarkerProject p;
    const Json r = p.ok("anim3d.blend_space", {{"rig", kRig}});
    const double run = r["points"].back()["speed"].get<double>();
    Playing hero(p.dir, r["animator"]["clips"]);
    auto step = [&](double speed) {
        hero.set("speed", speed);
        return hero.step();
    };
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
