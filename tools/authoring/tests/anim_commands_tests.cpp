// anim.* clip commands (create, edit, undo, list, pose, check, filmstrip) and bones.create / skin.* (M42.3).
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Anim Commands Test",
  "id": "com.example.animcommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#202020" } } },
    { "id": "hero", "name": "hero", "components": {
        "Transform": { "position": [0, 0, 0] },
        "Animator": { "clips": { "walk": "anim/walk.anim.json" } } },
      "children": [
        { "id": "body", "name": "body", "components": { "Shape2D": { "size": [20, 40], "color": "#4080ff" } },
          "children": [
            { "id": "arm", "name": "arm", "components": { "Transform": { "position": [10, 10, 0] },
                                                          "Shape2D": { "size": [6, 24], "color": "#ffc040" } } } ] } ] },
    { "id": "leg", "name": "leg", "components": { "Transform": { "position": [100, 0, 0] },
        "Sprite": { "size": [20, 40], "pivot": [0.5, 1.0] } } }
  ]
})";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name) {
        dir = fs::make_temp_dir("fa_animcmd_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

EngineConfig cfg(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    return c;
}

Json read_file_json(const TempProject& p, const std::string& rel) {
    std::ifstream in(p.dir / rel, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    return Json::parse(text);
}

bool file_exists(const TempProject& p, const std::string& rel) { return stdfs::exists(p.dir / rel); }

constexpr const char* kWalk = "anim/walk.anim.json";

Json track(const char* path, const char* field) { return Json::object({{"path", path}, {"field", field}}); }

Json key(double t, double v) { return Json::object({{"t", t}, {"value", v}}); }

}  // namespace

TEST_CASE("anim.create_clip writes a valid file, refuses to replace it, and undoes by deleting it") {
    TempProject p("create");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 0.8}, {"loop", true}, {"doc", "walk"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["duration"] == 0.8);
    CHECK(r.result["undo"]["command"] == "anim.restore");
    Json doc = read_file_json(p, kWalk);
    CHECK(doc["format"] == "factoria.anim/1");
    CHECK(doc["duration"] == 0.8);
    CHECK(doc["tracks"].is_array());

    auto again = c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}});
    CHECK_FALSE(again.ok);
    CHECK(again.error.dump().find("overwrite") != std::string::npos);

    auto bad_ext = c.call("anim.create_clip", Json{{"path", "anim/walk.json"}, {"duration", 1.0}});
    CHECK_FALSE(bad_ext.ok);
    auto neg = c.call("anim.create_clip", Json{{"path", "anim/x.anim.json"}, {"duration", -1}});
    CHECK_FALSE(neg.ok);
    CHECK_FALSE(file_exists(p, "anim/x.anim.json"));
    auto bad_track =
        c.call("anim.create_clip",
               Json{{"path", "anim/y.anim.json"},
                    {"duration", 1.0},
                    {"tracks", Json::array({Json::object({{"field", "nope"}, {"keys", Json::array({key(0, 1)})}})})}});
    CHECK_FALSE(bad_track.ok);
    CHECK_FALSE(file_exists(p, "anim/y.anim.json"));

    auto undo = c.call("anim.restore", r.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK_FALSE(file_exists(p, kWalk));
    auto redo = c.call("anim.restore", undo.result["undo"]["args"]);
    REQUIRE_MESSAGE(redo.ok, redo.error.dump());
    CHECK(file_exists(p, kWalk));
    CHECK(read_file_json(p, kWalk)["duration"] == 0.8);
    auto over = c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 2.0}, {"overwrite", true}});
    CHECK(over.ok);
    CHECK(read_file_json(p, kWalk)["duration"] == 2.0);
}

TEST_CASE("anim.set_keys / remove_keys / move_keys / set_interp edit a track and undo") {
    TempProject p("keys");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    auto s = c.call("anim.set_keys", Json{{"path", kWalk},
                                          {"track", track("body/arm", "rotation.z")},
                                          {"keys", Json::array({key(0.5, 30), key(0, -30), key(1, -30)})},
                                          {"entity", "hero"}});
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    CHECK(s.result["added"] == 3);
    CHECK(s.result["track"] == 0);
    Json doc = read_file_json(p, kWalk);
    REQUIRE(doc["tracks"].size() == 1);
    CHECK(doc["tracks"][0]["keys"][0]["t"] == 0);  // sorted
    CHECK(doc["tracks"][0]["keys"][1]["t"] == 0.5);

    // Replace a key; a key past the duration is refused unless extendDuration.
    auto rep = c.call("anim.set_keys", Json{{"path", kWalk}, {"track", 0}, {"keys", Json::array({key(0.5, 45)})}});
    if (!rep.ok)
        rep = c.call(
            "anim.set_keys",
            Json{{"path", kWalk}, {"track", track("body/arm", "rotation.z")}, {"keys", Json::array({key(0.5, 45)})}});
    REQUIRE_MESSAGE(rep.ok, rep.error.dump());
    CHECK(rep.result["replaced"] == 1);
    auto past =
        c.call("anim.set_keys",
               Json{{"path", kWalk}, {"track", track("body/arm", "rotation.z")}, {"keys", Json::array({key(2, 0)})}});
    CHECK_FALSE(past.ok);
    auto ext = c.call("anim.set_keys", Json{{"path", kWalk},
                                            {"track", track("body/arm", "rotation.z")},
                                            {"keys", Json::array({key(2, 0)})},
                                            {"extendDuration", true}});
    REQUIRE_MESSAGE(ext.ok, ext.error.dump());
    CHECK(read_file_json(p, kWalk)["duration"] == 2.0);

    // A part that does not exist on the entity: teaching error.
    auto unk = c.call("anim.set_keys", Json{{"path", kWalk},
                                            {"track", track("body/arn", "rotation.z")},
                                            {"keys", Json::array({key(0, 0)})},
                                            {"entity", "hero"}});
    CHECK_FALSE(unk.ok);
    CHECK(unk.error.dump().find("arm") != std::string::npos);  // did you mean

    // set_interp
    auto in = c.call("anim.set_interp", Json{{"path", kWalk},
                                             {"keys", Json::array({Json::object({{"track", 0}, {"t", 0.5}})})},
                                             {"interp", "quadOut"}});
    REQUIRE_MESSAGE(in.ok, in.error.dump());
    CHECK(read_file_json(p, kWalk)["tracks"][0]["keys"][1]["interp"] == "quadOut");
    auto badin = c.call("anim.set_interp", Json{{"path", kWalk},
                                                {"keys", Json::array({Json::object({{"track", 0}, {"t", 0.5}})})},
                                                {"interp", "quadOutt"}});
    CHECK_FALSE(badin.ok);

    // move_keys: scale about the first key; refused when landing on another key.
    auto mv = c.call(
        "anim.move_keys",
        Json{{"path", kWalk}, {"keys", Json::array({Json::object({{"track", 0}, {"t", 0.5}})})}, {"offset", 0.1}});
    REQUIRE_MESSAGE(mv.ok, mv.error.dump());
    CHECK(read_file_json(p, kWalk)["tracks"][0]["keys"][1]["t"] == doctest::Approx(0.6));
    auto clash = c.call(
        "anim.move_keys",
        Json{{"path", kWalk}, {"keys", Json::array({Json::object({{"track", 0}, {"t", 0.6}})})}, {"offset", 0.4}});
    CHECK_FALSE(clash.ok);
    auto neg = c.call(
        "anim.move_keys",
        Json{{"path", kWalk}, {"keys", Json::array({Json::object({{"track", 0}, {"t", 0.6}})})}, {"offset", -5}});
    CHECK_FALSE(neg.ok);

    // remove_keys, then undo brings the key back.
    auto rm = c.call("anim.remove_keys", Json{{"path", kWalk}, {"track", 0}, {"times", Json::array({0.6})}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK(rm.result["removed"] == 1);
    CHECK(read_file_json(p, kWalk)["tracks"][0]["keys"].size() == 3);
    auto missing = c.call("anim.remove_keys", Json{{"path", kWalk}, {"track", 0}, {"times", Json::array({0.33})}});
    CHECK_FALSE(missing.ok);
    CHECK(c.call("anim.restore", rm.result["undo"]["args"]).ok);
    CHECK(read_file_json(p, kWalk)["tracks"][0]["keys"].size() == 4);
    auto all = c.call("anim.remove_keys", Json{{"path", kWalk}, {"track", 0}, {"all", true}});
    REQUIRE(all.ok);
    CHECK(all.result["trackRemoved"] == true);
    CHECK(read_file_json(p, kWalk)["tracks"].empty());
    auto both = c.call("anim.remove_keys", Json{{"path", kWalk}, {"track", 0}});
    CHECK_FALSE(both.ok);
}

TEST_CASE("anim tracks, events and clip settings") {
    TempProject p("events");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);

    auto at =
        c.call("anim.add_track", Json{{"path", kWalk}, {"track", track("body", "rotation.z")}, {"entity", "hero"}});
    REQUIRE_MESSAGE(at.ok, at.error.dump());
    CHECK(read_file_json(p, kWalk)["tracks"].size() == 1);
    auto rt = c.call("anim.remove_track", Json{{"path", kWalk}, {"track", 0}});
    REQUIRE_MESSAGE(rt.ok, rt.error.dump());
    CHECK(read_file_json(p, kWalk)["tracks"].empty());
    CHECK(c.call("anim.restore", rt.result["undo"]["args"]).ok);
    CHECK(read_file_json(p, kWalk)["tracks"].size() == 1);
    CHECK_FALSE(c.call("anim.remove_track", Json{{"path", kWalk}, {"track", 5}}).ok);

    auto ev = c.call("anim.add_event",
                     Json{{"path", kWalk}, {"t", 0.5}, {"name", "footstep"}, {"data", Json{{"foot", "left"}}}});
    REQUIRE_MESSAGE(ev.ok, ev.error.dump());
    CHECK(ev.result["event"] == 0);
    REQUIRE(c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.1}, {"name", "start"}}).ok);
    CHECK(read_file_json(p, kWalk)["events"][0]["name"] == "start");  // sorted
    CHECK_FALSE(c.call("anim.add_event", Json{{"path", kWalk}, {"t", 3.0}, {"name", "late"}}).ok);
    CHECK_FALSE(c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.2}, {"name", ""}}).ok);

    auto mv = c.call("anim.move_event",
                     Json{{"path", kWalk}, {"event", Json{{"t", 0.5}, {"name", "footstep"}}}, {"to", 0.05}});
    REQUIRE_MESSAGE(mv.ok, mv.error.dump());
    CHECK(read_file_json(p, kWalk)["events"][0]["name"] == "footstep");
    auto se = c.call("anim.set_event", Json{{"path", kWalk}, {"event", 0}, {"name", "step"}});
    REQUIRE_MESSAGE(se.ok, se.error.dump());
    CHECK(read_file_json(p, kWalk)["events"][0]["name"] == "step");
    auto re = c.call("anim.remove_event", Json{{"path", kWalk}, {"event", 0}});
    REQUIRE_MESSAGE(re.ok, re.error.dump());
    CHECK(read_file_json(p, kWalk)["events"].size() == 1);
    CHECK_FALSE(c.call("anim.remove_event", Json{{"path", kWalk}, {"event", 9}}).ok);

    auto sc = c.call("anim.set_clip", Json{{"path", kWalk}, {"duration", 2.0}, {"loop", false}});
    REQUIRE_MESSAGE(sc.ok, sc.error.dump());
    Json doc = read_file_json(p, kWalk);
    CHECK(doc["duration"] == 2.0);
    CHECK(doc["loop"] == false);
    CHECK_FALSE(c.call("anim.set_clip", Json{{"path", kWalk}}).ok);
    // Shorter than the last event/key is refused.
    REQUIRE(c.call("anim.set_keys",
                   Json{{"path", kWalk}, {"track", track("body", "rotation.z")}, {"keys", Json::array({key(1.5, 10)})}})
                .ok);
    CHECK_FALSE(c.call("anim.set_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    CHECK(c.call("anim.restore", sc.result["undo"]["args"]).ok);  // undo is whole-document
}

TEST_CASE(
    "anim events carry game feel actions: add, replace, remove, undo, and a typo is refused with the option names") {
    TempProject p("eventfeel");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);

    // a feel-only event: no name needed, one action object or an array
    auto add = c.call("anim.add_event", Json{{"path", kWalk},
                                             {"t", 0.3},
                                             {"feel", Json::array({Json{{"action", "hitStop"}, {"duration", 0.06}},
                                                                   Json{{"action", "shake"}, {"amount", 0.3}}})}});
    REQUIRE_MESSAGE(add.ok, add.error.dump());
    Json doc = read_file_json(p, kWalk);
    REQUIRE(doc["events"].size() == 1);
    CHECK_FALSE(doc["events"][0].contains("name"));
    CHECK(doc["events"][0]["feel"].size() == 2);
    // the clip loads with them
    auto loaded = load_anim_clip((p.dir / kWalk).generic_string());
    REQUIRE_MESSAGE(loaded.ok(), (loaded.ok() ? std::string() : loaded.error().message));
    CHECK((*loaded)->events[0].feel.size() == 2);

    // a typo is refused and nothing is written
    auto bad = c.call("anim.add_event",
                      Json{{"path", kWalk}, {"t", 0.5}, {"feel", Json{{"action", "shake"}, {"amout", 0.3}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("amount") != std::string::npos);
    CHECK(read_file_json(p, kWalk)["events"].size() == 1);
    // neither name nor feel
    auto empty = c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.5}});
    REQUIRE_FALSE(empty.ok);
    CHECK(empty.error.dump().find("feel") != std::string::npos);

    // set_event replaces the feel and can name the event; a nameless, feel-less event is refused
    auto named = c.call(
        "anim.set_event",
        Json{{"path", kWalk}, {"event", 0}, {"name", "swing"}, {"feel", Json{{"action", "flash"}, {"duration", 0.1}}}});
    REQUIRE_MESSAGE(named.ok, named.error.dump());
    doc = read_file_json(p, kWalk);
    CHECK(doc["events"][0]["name"] == "swing");
    CHECK(doc["events"][0]["feel"]["action"] == "flash");
    auto both_gone =
        c.call("anim.set_event", Json{{"path", kWalk}, {"event", 0}, {"name", nullptr}, {"feel", nullptr}});
    CHECK_FALSE(both_gone.ok);
    auto no_feel = c.call("anim.set_event", Json{{"path", kWalk}, {"event", 0}, {"feel", nullptr}});
    REQUIRE_MESSAGE(no_feel.ok, no_feel.error.dump());
    CHECK_FALSE(read_file_json(p, kWalk)["events"][0].contains("feel"));
    // undo brings the feel back
    CHECK(c.call("anim.restore", no_feel.result["undo"]["args"]).ok);
    CHECK(read_file_json(p, kWalk)["events"][0].contains("feel"));
    // a nameless event is moved and removed by index
    auto only_feel = c.call("anim.set_event", Json{{"path", kWalk}, {"event", 0}, {"name", nullptr}});
    REQUIRE_MESSAGE(only_feel.ok, only_feel.error.dump());
    auto mv = c.call("anim.move_event", Json{{"path", kWalk}, {"event", 0}, {"to", 0.6}});
    REQUIRE_MESSAGE(mv.ok, mv.error.dump());
    CHECK(mv.result["event"] == 0);
    CHECK(read_file_json(p, kWalk)["events"][0]["t"] == 0.6);
    CHECK(c.call("anim.remove_event", Json{{"path", kWalk}, {"event", 0}}).ok);
    CHECK(read_file_json(p, kWalk)["events"].empty());
}

TEST_CASE("anim.list, anim.pose and anim.check") {
    TempProject p("check");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    // A clip with a swinging arm that does not return (loop_jump), a constant track (no_change), and a part that is not there.
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}, {"loop", true}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body/arm", "rotation.z")},
                                         {"keys", Json::array({key(0, 0), key(1, 90)})}})
                .ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body", "position.y")},
                                         {"keys", Json::array({key(0, 5), key(1, 5)})}})
                .ok);

    auto list = c.call("anim.list", Json{{"entity", "hero"}});
    REQUIRE_MESSAGE(list.ok, list.error.dump());
    CHECK(list.result.dump().find("walk") != std::string::npos);
    auto by_path = c.call("anim.list", Json{{"path", kWalk}, {"full", true}});
    REQUIRE_MESSAGE(by_path.ok, by_path.error.dump());
    CHECK(by_path.result.dump().find("source") != std::string::npos);
    CHECK(c.call("anim.list", Json::object()).ok);
    CHECK_FALSE(c.call("anim.list", Json{{"path", "anim/none.anim.json"}}).ok);

    auto pose = c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "walk"}, {"t", 0.5}});
    REQUIRE_MESSAGE(pose.ok, pose.error.dump());
    const Entity arm = e.world().find("arm");
    REQUIRE(arm != kNullEntity);
    CHECK(e.world().get<Transform>(arm)->rotation.z == doctest::Approx(45).epsilon(0.02));
    CHECK_FALSE(c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "wak"}}).ok);
    CHECK_FALSE(c.call("anim.pose", Json{{"entity", "nobody"}, {"clip", "walk"}}).ok);

    // A track that names a part the character does not have: anim.list shows it as a problem, anim.pose refuses, anim.check finds it.
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body/hand", "rotation.z")},
                                         {"keys", Json::array({key(0, 0), key(1, 10)})}})
                .ok);
    CHECK(c.call("anim.list", Json{{"entity", "hero"}}).result.dump().find("body/hand") != std::string::npos);
    CHECK_FALSE(c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "walk"}, {"t", 0.5}}).ok);

    auto chk = c.call("anim.check", Json{{"entity", "hero"}});
    REQUIRE_MESSAGE(chk.ok, chk.error.dump());
    std::set<std::string> kinds;
    for (const Json& f : chk.result["findings"]) kinds.insert(f["kind"].get<std::string>());
    CHECK(kinds.count("loop_jump"));
    CHECK(kinds.count("no_change"));
    CHECK(kinds.count("unknown_part"));
    CHECK(chk.result["ok"] == false);
    for (const Json& f : chk.result["findings"]) CHECK_FALSE(f["hint"].get<std::string>().empty());
    // The check puts the entity back as it was.
    auto alone = c.call("anim.check", Json{{"path", kWalk}});
    REQUIRE_MESSAGE(alone.ok, alone.error.dump());
    CHECK(alone.result["findings"].size() >= 2);
    CHECK_FALSE(c.call("anim.check", Json::object()).ok);

    // A clean clip passes.
    REQUIRE(c.call("anim.create_clip", Json{{"path", "anim/ok.anim.json"}, {"duration", 1.0}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", "anim/ok.anim.json"},
                                         {"track", track("body/arm", "rotation.z")},
                                         {"keys", Json::array({key(0, -20), key(0.5, 20), key(1, -20)})}})
                .ok);
    auto ok = c.call("anim.check", Json{{"path", "anim/ok.anim.json"}});
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    CHECK(ok.result["ok"] == true);

    // A broken file is an invalid_clip finding, not a command failure.
    stdfs::create_directories(p.dir / "anim");
    std::ofstream(p.dir / "anim/broken.anim.json", std::ios::binary)
        << R"({"format":"factoria.anim/1","duration":1,"tracks":[{"field":"nope","keys":[]}]})";
    auto broken = c.call("anim.check", Json{{"path", "anim/broken.anim.json"}});
    REQUIRE_MESSAGE(broken.ok, broken.error.dump());
    CHECK(broken.result["findings"][0]["kind"] == "invalid_clip");
}

TEST_CASE("anim.list and anim.check tell a 3D clip's sync markers") {
    TempProject p("markers3d");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    stdfs::create_directories(p.dir / "anim");
    const std::string head = R"({"format":"factoria.anim3d/1","duration":1,"loop":true,"tracks":[
        {"bone":"hips","channel":"translation","keys":[{"t":0,"value":[0,1,0]},{"t":0.5,"value":[0,1.05,0]},
        {"t":1,"value":[0,1,0]}]}],
        "contacts":[{"bone":"foot_l","from":0.1,"to":0.4},{"bone":"foot_r","from":0.6,"to":0.9}])";
    std::ofstream(p.dir / "anim/derived.anim.json", std::ios::binary) << head << "}";
    std::ofstream(p.dir / "anim/written.anim.json", std::ios::binary)
        << head << R"(,"markers":[{"name":"footL","time":0.7}]})";

    auto derived = c.call("anim.list", Json{{"path", "anim/derived.anim.json"}});
    REQUIRE_MESSAGE(derived.ok, derived.error.dump());
    CHECK(derived.result["format"] == "factoria.anim3d/1");
    CHECK(derived.result["markersFrom"] == "contacts");
    REQUIRE(derived.result["markers"].size() == 2);
    CHECK(derived.result["markers"][0]["name"] == "footL");
    CHECK(derived.result["markers"][0]["time"] == 0.1);
    CHECK(derived.result["markers"][1]["name"] == "footR");
    auto written = c.call("anim.list", Json{{"path", "anim/written.anim.json"}});
    REQUIRE_MESSAGE(written.ok, written.error.dump());
    CHECK(written.result["markersFrom"] == "clip");
    CHECK(written.result["markers"].size() == 1);

    auto fine = c.call("anim.check", Json{{"path", "anim/derived.anim.json"}});
    REQUIRE_MESSAGE(fine.ok, fine.error.dump());
    for (const Json& f : fine.result["findings"]) CHECK(f["kind"] != "sync_markers");
    CHECK(fine.result["syncMarkers"].size() == 1);
    // One foot only, and a mark while that foot is in the air.
    auto bad = c.call("anim.check", Json{{"path", "anim/written.anim.json"}});
    REQUIRE_MESSAGE(bad.ok, bad.error.dump());
    int found = 0;
    for (const Json& f : bad.result["findings"])
        if (f["kind"] == "sync_markers") {
            ++found;
            CHECK(f["hint"].get<std::string>().find("anim3d.sync_markers") != std::string::npos);
        }
    CHECK(found == 2);
}

TEST_CASE("anim.check: a part that leaves the view, and an IK target out of reach") {
    TempProject p("view");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    // The body walks 1000 px to the right: out of the 320 px view.
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body", "position.x")},
                                         {"keys", Json::array({key(0, 0), key(1, 1000)})}})
                .ok);
    auto chk = c.call("anim.check", Json{{"entity", "hero"}});
    REQUIRE_MESSAGE(chk.ok, chk.error.dump());
    bool leaves = false;
    for (const Json& f : chk.result["findings"]) leaves |= f["kind"] == "leaves_view";
    CHECK(leaves);

    // IK: a two-bone chain of 2 x 20 px with a target that the clip drags 100 px away.
    REQUIRE(c.call("bones.create",
                   Json{{"parent", "leg"},
                        {"points", Json::array({Json::array({0, 0}), Json::array({0, -20}), Json::array({0, -40})})},
                        {"names", Json::array({"thigh", "shin"})}})
                .ok);
    REQUIRE_MESSAGE(c.call("scene.spawn", Json{{"name", "foot_target"}, {"id", "foot_target"}, {"parent", "leg"}}).ok,
                    "spawn");
    REQUIRE_MESSAGE(c.call("scene.set_component",
                           Json{{"id", "shin"}, {"component", "IK2D"}, {"fields", Json{{"target", "foot_target"}}}})
                        .ok,
                    "ik");
    REQUIRE_MESSAGE(
        c.call("scene.set_component", Json{{"id", "leg"},
                                           {"component", "Animator"},
                                           {"fields", Json{{"clips", Json{{"reach", "anim/reach.anim.json"}}}}}})
            .ok,
        "animator");
    REQUIRE(c.call("anim.create_clip", Json{{"path", "anim/reach.anim.json"}, {"duration", 1.0}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", "anim/reach.anim.json"},
                                         {"track", track("foot_target", "position.y")},
                                         {"keys", Json::array({key(0, -30), key(1, -300)})}})
                .ok);
    auto ik = c.call("anim.check", Json{{"entity", "leg"}});
    REQUIRE_MESSAGE(ik.ok, ik.error.dump());
    bool unreachable = false;
    for (const Json& f : ik.result["findings"]) unreachable |= f["kind"] == "ik_out_of_reach";
    CHECK_MESSAGE(unreachable, ik.result.dump());
}

TEST_CASE("bones.create, skin.bind, skin.auto_weights and skin.set_weights") {
    TempProject p("skin");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto bones =
        c.call("bones.create",
               Json{{"parent", "leg"},
                    {"points", Json::array({Json::array({0, 0}), Json::array({0, -20}), Json::array({0, -40})})},
                    {"names", Json::array({"thigh", "shin"})}});
    REQUIRE_MESSAGE(bones.ok, bones.error.dump());
    REQUIRE(bones.result["bones"].size() == 2);
    CHECK(bones.result["bones"][0]["length"].get<double>() == doctest::Approx(20));
    const Entity thigh = e.world().find("thigh"), shin = e.world().find("shin");
    REQUIRE(thigh != kNullEntity);
    REQUIRE(shin != kNullEntity);
    CHECK(e.world().has<Bone2D>(thigh));
    CHECK(e.world().parent(shin) == thigh);
    CHECK(e.world().get<Transform>(thigh)->rotation.z == doctest::Approx(-90).epsilon(0.05));  // faces down

    CHECK_FALSE(c.call("bones.create", Json{{"parent", "leg"}, {"points", Json::array({Json::array({0, 0})})}}).ok);
    CHECK_FALSE(c.call("bones.create", Json{{"parent", "leg"},
                                            {"points", Json::array({Json::array({0, 0}), Json::array({0, 5})})},
                                            {"names", Json::array({"thigh"})}})
                    .ok);  // duplicate name
    CHECK_FALSE(c.call("bones.create",
                       Json{{"parent", "legg"}, {"points", Json::array({Json::array({0, 0}), Json::array({0, 5})})}})
                    .ok);

    CHECK_FALSE(c.call("skin.bind", Json{{"entity", "hero"}, {"root", "thigh"}}).ok);  // no Sprite
    CHECK_FALSE(c.call("skin.bind", Json{{"entity", "leg"}}).ok);
    auto bind = c.call("skin.bind", Json{{"entity", "leg"}, {"root", "thigh"}, {"mesh", Json::array({2, 4})}});
    REQUIRE_MESSAGE(bind.ok, bind.error.dump());
    CHECK(bind.result["bones"].size() == 2);
    const Entity leg = e.world().find("leg");
    REQUIRE(e.world().has<SpriteSkin>(leg));
    CHECK(e.world().get<Sprite>(leg)->meshColumns == 2);
    CHECK(e.world().get<Sprite>(leg)->meshRows == 4);

    CHECK_FALSE(c.call("skin.auto_weights", Json{{"entity", "hero"}}).ok);
    auto aw = c.call("skin.auto_weights", Json{{"entity", "leg"}});
    REQUIRE_MESSAGE(aw.ok, aw.error.dump());
    CHECK(aw.result["vertices"] == 15);  // (2+1) * (4+1)
    CHECK(e.world().get<SpriteSkin>(leg)->weights.is_array());
    CHECK(e.world().get<SpriteSkin>(leg)->weights.size() == 15);

    auto set = c.call("skin.set_weights",
                      Json{{"entity", "leg"}, {"vertices", Json::array({0, 1})}, {"bone", "shin"}, {"weight", 1.0}});
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    const Json w0 = e.world().get<SpriteSkin>(leg)->weights[0];
    REQUIRE(w0.size() == 2);
    CHECK(w0[0] == 1);  // bone index of shin
    CHECK(w0[1].get<double>() == doctest::Approx(1.0));
    auto add = c.call("skin.set_weights",
                      Json{{"entity", "leg"}, {"vertices", "all"}, {"bone", 0}, {"weight", 0.25}, {"mode", "add"}});
    REQUIRE_MESSAGE(add.ok, add.error.dump());
    for (const Json& v : e.world().get<SpriteSkin>(leg)->weights) {
        double sum = 0;
        for (std::size_t i = 1; i < v.size(); i += 2) sum += v[i].get<double>();
        CHECK(sum == doctest::Approx(1.0).epsilon(0.01));
        CHECK(v.size() <= 8);
    }
    auto smooth = c.call(
        "skin.set_weights",
        Json{{"entity", "leg"}, {"vertices", Json{{"rect", Json::array({-10, -40, 10, 0})}}}, {"mode", "smooth"}});
    CHECK_MESSAGE(smooth.ok, smooth.error.dump());
    CHECK_FALSE(c.call("skin.set_weights",
                       Json{{"entity", "leg"}, {"vertices", Json::array({999})}, {"bone", 0}, {"weight", 1}})
                    .ok);
    CHECK_FALSE(
        c.call("skin.set_weights", Json{{"entity", "leg"}, {"vertices", "all"}, {"bone", "thig"}, {"weight", 1}}).ok);
    CHECK_FALSE(c.call("skin.set_weights",
                       Json{{"entity", "leg"}, {"vertices", "all"}, {"bone", 0}, {"weight", 1}, {"mode", "paint"}})
                    .ok);
}

TEST_CASE("anim.filmstrip draws the poses of a clip into one picture") {
    TempProject p("film");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body/arm", "rotation.z")},
                                         {"keys", Json::array({key(0, -40), key(0.5, 40), key(1, -40)})}})
                .ok);
    const std::string png = (p.dir / "film.png").generic_string();
    auto r = c.call("anim.filmstrip",
                    Json{{"entity", "hero"}, {"clip", "walk"}, {"frames", 4}, {"onionSkin", true}, {"path", png}});
    if (!r.ok && r.error.dump().find("unavailable") != std::string::npos) return;  // no graphics on this machine
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["frames"].size() == 4);
    CHECK(stdfs::exists(png));
    CHECK(r.result["width"].get<int>() > 0);
    CHECK_FALSE(c.call("anim.filmstrip", Json{{"entity", "hero"}, {"clip", "walk"}, {"frames", 65}}).ok);
    // The entity is put back: the arm is where the scene had it.
    CHECK(e.world().get<Transform>(e.world().find("arm"))->rotation.z == doctest::Approx(0.0f));
}

// ------------------------------------------------------------------------------------------------------ anim.exposure --
namespace {

// Pixels of the picture above its legend bar (the bottom 40 rows) with a saturated colour, and the darkest luma there.
struct Stats {
    int coloured = 0;
    int darkest = 255;
};
Stats picture_stats(const Image& img) {
    Stats s;
    for (int y = 0; y < img.height - 40; ++y)
        for (int x = 0; x < img.width; ++x) {
            const std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
            const int hi = std::max({p[0], p[1], p[2]}), lo = std::min({p[0], p[1], p[2]});
            if (hi - lo > 120) ++s.coloured;
            s.darkest = std::min(s.darkest, (p[0] + p[1] + p[2]) / 3);
        }
    return s;
}

Image exposure_image(Engine& e, const TempProject& p, const std::string& file, Json args) {
    args["path"] = (p.dir / file).generic_string();
    auto r = e.commands().call("anim.exposure", args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    auto img = load_image((p.dir / file).generic_string());
    REQUIRE(img.ok());
    return *img;
}

}  // namespace

TEST_CASE("anim.exposure draws trails, ghosts and the skeleton of a 2D clip, reports a pop, and is deterministic") {
    TempProject p("exposure2d");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    // The arm drifts right, then jumps 100 units between t=0.5 and t=0.51.
    REQUIRE(
        c.call("anim.set_keys", Json{{"path", kWalk},
                                     {"track", track("body/arm", "position.x")},
                                     {"keys", Json::array({key(0, 10), key(0.5, 20), key(0.51, 120), key(1, 130)})}})
            .ok);
    const Json base = Json{{"entity", "hero"}, {"clip", "walk"}, {"step", 0.1}, {"width", 400}};
    Json all = base;
    Json trails = base, ghosts = base, skeleton = base;
    trails["mode"] = "trails";
    ghosts["mode"] = "ghosts";
    skeleton["mode"] = "skeleton";
    const Image imgAll = exposure_image(e, p, "all.png", all);
    const Image imgTrails = exposure_image(e, p, "trails.png", trails);
    const Image imgGhosts = exposure_image(e, p, "ghosts.png", ghosts);
    const Image imgSkeleton = exposure_image(e, p, "skeleton.png", skeleton);
    CHECK(picture_stats(imgTrails).coloured > 20);
    CHECK(picture_stats(imgAll).coloured > 20);
    CHECK(picture_stats(imgSkeleton).coloured == 0);
    // A ghost is fainter (lighter) than the solid final pose.
    CHECK(picture_stats(imgGhosts).darkest > picture_stats(imgSkeleton).darkest + 40);

    auto r = c.call("anim.exposure", base);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["samples"] == 11);
    CHECK(r.result["popCount"].get<int>() >= 1);
    bool popAtJump = false;
    for (const Json& pop : r.result["pops"])
        if (pop["joint"] == "body/arm" && std::fabs(pop["t"].get<double>() - 0.6) < 1e-6) {
            popAtJump = true;
            CHECK(pop["distance"].get<double>() > 90);
        }
    CHECK_MESSAGE(popAtJump, r.result["pops"].dump());
    // Same input, same bytes and numbers.
    const Image again = exposure_image(e, p, "all2.png", all);
    CHECK(again.rgba == imgAll.rgba);
    auto r2 = c.call("anim.exposure", base);
    CHECK(r2.result["pops"] == r.result["pops"]);
    // The entity is put back.
    CHECK(e.world().get<Transform>(e.world().find("arm"))->position.x == doctest::Approx(10.0f));

    // Errors teach.
    auto bad = [&](Json args) {
        auto res = c.call("anim.exposure", args);
        REQUIRE_FALSE(res.ok);
        return res.error.dump();
    };
    Json args = base;
    args["step"] = 0;
    CHECK(bad(args).find("/step") != std::string::npos);
    args = base;
    args["from"] = 0.8;
    args["to"] = 0.2;
    CHECK(bad(args).find("/from") != std::string::npos);
    args = base;
    args["step"] = 0.001;
    CHECK(bad(args).find("Raise `step`") != std::string::npos);
    args = base;
    args["entity"] = "hreo";
    CHECK(bad(args).find("hero") != std::string::npos);
    args = base;
    args["clip"] = "wlak";
    CHECK(bad(args).find("walk") != std::string::npos);
    args = base;
    args["mode"] = "trial";
    CHECK(bad(args).find("trails") != std::string::npos);
}

TEST_CASE("anim.exposure reports a Bone2D driven past its angle limits") {
    TempProject p("exposurelimit");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("scene.set_component", Json{{"id", "arm"},
                                               {"component", "Bone2D"},
                                               {"fields", Json{{"length", 20}, {"minAngle", -10}, {"maxAngle", 10}}}})
                .ok);
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("body/arm", "rotation.z")},
                                         {"keys", Json::array({key(0, 0), key(0.5, 40), key(1, 0)})}})
                .ok);
    auto r = c.call("anim.exposure", Json{{"entity", "hero"}, {"clip", "walk"}, {"step", 0.25}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result["limitCount"] == 1);
    CHECK(r.result["notes"].dump().find("A 2D clip has no foot contacts") != std::string::npos);
    const Json& hit = r.result["limits"][0];
    CHECK(hit["joint"] == "body/arm");
    CHECK(hit["t"].get<double>() == doctest::Approx(0.5));
    CHECK(hit["by"].get<double>() == doctest::Approx(30.0));
}

TEST_CASE("anim.* edits keep the `generated` record of a clip") {
    TempProject p("generated");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    const Json gen = Json::parse(R"({"kind":"walk","params":{"speed":1.5},"rig":"prefabs/hero.prefab.json"})");
    Json doc = read_file_json(p, kWalk);
    doc["generated"] = gen;
    {
        std::ofstream out(p.dir / kWalk, std::ios::binary);
        out << doc.dump(2);
    }
    auto at =
        c.call("anim.add_track", Json{{"path", kWalk}, {"track", track("body", "rotation.z")}, {"entity", "hero"}});
    REQUIRE_MESSAGE(at.ok, at.error.dump());
    auto ev = c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.5}, {"name", "footstep"}});
    REQUIRE_MESSAGE(ev.ok, ev.error.dump());
    Json after = read_file_json(p, kWalk);
    CHECK(after["tracks"].size() == 1);
    CHECK(after["generated"] == gen);  // an edit does not mark or drop it (3D clips behave the same)
    CHECK(c.call("anim.restore", at.result["undo"]["args"]).ok);
    CHECK(read_file_json(p, kWalk)["generated"] == gen);
}

TEST_CASE("anim.* edits of a generated clip: no assets.json is made, a recipe's notes are kept, a record without a "
          "recipe is left alone") {
    TempProject p("generated_manifest");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    Json doc = read_file_json(p, kWalk);
    doc["generated"] = Json::parse(R"({"kind":"walk","params":{"speed":1.5},"rig":"prefabs/hero.prefab.json"})");
    {
        std::ofstream out(p.dir / kWalk, std::ios::binary);
        out << doc.dump(2);
    }
    // no assets.json: a hand edit has no recipe to remove and must not create the file
    auto first = c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.25}, {"name", "a"}});
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    CHECK_FALSE(file_exists(p, "assets.json"));

    // a record without a recipe: the manifest is not rewritten (the text stays byte for byte)
    const std::string plain =
        R"({"format":"factoria.assets/1",   "assets":{"anim/walk.anim.json":{"provenance":{"origin":"original","date":"2026-01-01"}}}})";
    {
        std::ofstream out(p.dir / "assets.json", std::ios::binary);
        out << plain;
    }
    auto second = c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.5}, {"name", "b"}});
    REQUIRE_MESSAGE(second.ok, second.error.dump());
    std::ifstream in(p.dir / "assets.json", std::ios::binary);
    CHECK(std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()) == plain);
    in.close();

    // a recipe: it goes, the notes that were there stay and the new one follows
    const Json withRecipe = Json::parse(
        R"({"format":"factoria.assets/1","assets":{"anim/walk.anim.json":{"provenance":{"origin":"generated","date":"2026-01-01","notes":"Made for the test.","recipe":{"command":"anim2d.generate","args":{}}}}}})");
    {
        std::ofstream out(p.dir / "assets.json", std::ios::binary);
        out << withRecipe.dump(2);
    }
    auto third = c.call("anim.add_event", Json{{"path", kWalk}, {"t", 0.75}, {"name", "c"}});
    REQUIRE_MESSAGE(third.ok, third.error.dump());
    const Json pv = read_file_json(p, "assets.json")["assets"]["anim/walk.anim.json"]["provenance"];
    CHECK_FALSE(pv.contains("recipe"));
    const std::string notes = pv["notes"].get<std::string>();
    CHECK(notes.rfind("Made for the test. ", 0) == 0);
    CHECK(notes.find("Edited by hand") != std::string::npos);
    // the undo puts the recipe (and the old notes) back
    CHECK(c.call("anim.restore", third.result["undo"]["args"]).ok);
    const Json back = read_file_json(p, "assets.json")["assets"]["anim/walk.anim.json"]["provenance"];
    CHECK(back.contains("recipe"));
    CHECK(back["notes"] == "Made for the test.");
}

TEST_CASE("anim.restore that deletes a clip and cannot update assets.json says the clip is already deleted") {
    TempProject p("restore_bad_manifest");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    {
        std::ofstream out(p.dir / "assets.json", std::ios::binary);
        out << "{ this is not json";
    }
    auto r = c.call("anim.restore", Json{{"path", kWalk}, {"clip", nullptr}});
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("was deleted") != std::string::npos);
    CHECK_FALSE(file_exists(p, kWalk));
}

namespace {

// Position, rotation and scale of an entity, to compare exactly.
std::array<float, 7> transform_of(Engine& e, const char* id) {
    const Transform* t = e.world().get<Transform>(e.world().find_by_id(id));
    return {t->position.x, t->position.y, t->rotation.z, t->scale.x, t->scale.y, t->scale.z, t->position.z};
}

}  // namespace

TEST_CASE(
    "anim.pose and anim.check run the puppets of the character between the clip and the IK, and put the bones back") {
    TempProject p("puppet");
    const char* scene = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "stage", "name": "stage", "children": [
          { "id": "hero", "name": "hero", "components": {
              "Animator": { "clips": { "walk": "anim/walk.anim.json" } },
              "Puppet2D": { "headTurn": 0, "deformations": [
                  { "param": "headTurn", "bone": "head", "at": [ {"value": 0}, {"value": 1, "position": [4, 0], "scale": [2, 1]} ] },
                  { "param": "headTurn", "bone": "base", "at": [ {"value": 0}, {"value": 1, "position": [0, 8]} ] } ] } },
            "children": [
              { "id": "hip", "name": "hip", "components": { "Bone2D": { "length": 10 } }, "children": [
                { "id": "head", "name": "head", "components": { "Transform": { "position": [0, 10, 0] }, "Bone2D": { "length": 10 } } } ] },
              { "id": "base", "name": "base", "components": { "Bone2D": { "length": 1 } }, "children": [
                { "id": "upper", "name": "upper", "components": { "Bone2D": { "length": 10 } }, "children": [
                  { "id": "lower", "name": "lower", "components": { "Transform": { "position": [10, 0, 0] },
                      "Bone2D": { "length": 10 }, "IK2D": { "target": "tgt" } } } ] } ] },
              { "id": "holder", "name": "holder", "components": {
                  "Puppet2D": { "headTurn": 0, "deformations": [
                    { "param": "headTurn", "bone": "sbone", "at": [ {"value": 0}, {"value": 1, "position": [0, 3], "scale": [1.5, 1]} ] } ] } } } ] },
          { "id": "sbone", "name": "sbone", "components": { "Bone2D": { "length": 5 } } },
          { "id": "tgt", "name": "tgt", "components": { "Transform": { "position": [15, 2, 0] } } } ] },
        { "id": "other", "name": "other", "components": {
            "Puppet2D": { "headTurn": 1, "deformations": [
              { "param": "headTurn", "bone": "ohead", "at": [ {"value": 0}, {"value": 1, "position": [7, 0], "scale": [3, 1]} ] } ] } },
          "children": [ { "id": "ohead", "name": "ohead", "components": { "Bone2D": { "length": 5 } } } ] }
      ]
    })";
    std::ofstream(p.dir / "scenes/main.scene.json", std::ios::binary) << scene;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("anim.create_clip", Json{{"path", kWalk}, {"duration", 1.0}}).ok);
    REQUIRE(c.call("anim.set_keys", Json{{"path", kWalk},
                                         {"track", track("hip/head", "scale.x")},
                                         {"keys", Json::array({key(0, 3), key(1, 3)})}})
                .ok);
    const std::vector<const char*> ids = {"hip", "head", "base", "upper", "lower", "sbone", "ohead"};
    std::vector<std::array<float, 7>> rest;
    for (const char* id : ids) rest.push_back(transform_of(e, id));
    World& w = e.world();
    auto set_turn = [&](const char* id, float v) { w.get<Puppet2D>(w.find_by_id(id))->headTurn = v; };
    set_turn("hero", 1);
    set_turn("holder", 1);

    // anim.check poses the clip with the puppets on and puts every Transform back, scale included, to the exact value; the
    // puppet of another character is not run
    auto chk = c.call("anim.check", Json{{"entity", "hero"}});
    REQUIRE_MESSAGE(chk.ok, chk.error.dump());
    for (std::size_t i = 0; i < ids.size(); ++i) {
        INFO(ids[i]);
        CHECK(transform_of(e, ids[i]) == rest[i]);
    }

    // anim.pose without the puppets' offsets, then with: the clip first (scale 3), then the puppet (x2), then the IK
    set_turn("hero", 0);
    set_turn("holder", 0);
    REQUIRE(c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "walk"}, {"t", 0.5}}).ok);
    const auto head0 = transform_of(e, "head");
    const auto lower0 = transform_of(e, "lower");
    const auto upper0 = transform_of(e, "upper");
    CHECK(head0[3] == doctest::Approx(3.0f));
    set_turn("hero", 1);
    set_turn("holder", 1);
    REQUIRE(c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "walk"}, {"t", 0.5}}).ok);
    CHECK(transform_of(e, "head")[3] == doctest::Approx(6.0f));
    CHECK(transform_of(e, "head")[0] == doctest::Approx(4.0f));
    CHECK(transform_of(e, "base")[1] == doctest::Approx(8.0f));
    CHECK(transform_of(e, "sbone")[1] ==
          doctest::Approx(3.0f));  // a bone outside the subtree, deformed by a puppet inside it
    const auto lower1 = transform_of(e, "lower");
    const auto upper1 = transform_of(e, "upper");
    // the IK ran after the puppet: the chain moved with its deformed base
    CHECK((std::fabs(lower1[2] - lower0[2]) + std::fabs(upper1[2] - upper0[2])) > 1.0f);
    // posing again does not pile the offsets up
    REQUIRE(c.call("anim.pose", Json{{"entity", "hero"}, {"clip", "walk"}, {"t", 0.5}}).ok);
    CHECK(transform_of(e, "head")[3] == doctest::Approx(6.0f));
    CHECK(transform_of(e, "sbone")[3] == doctest::Approx(1.5f));
    // the puppet of the other character kept its rest pose: nothing posed it
    CHECK(transform_of(e, "ohead") == rest[6]);

    // anim.check on the posed rig: the bone a puppet deforms outside the subtree keeps the posed value it had
    // (the Animator samples its clip again afterwards, so the clip's own fields are the clip's, not the puppet's)
    const auto posedSbone = transform_of(e, "sbone");
    REQUIRE(c.call("anim.check", Json{{"entity", "hero"}}).ok);
    CHECK(transform_of(e, "sbone") == posedSbone);
    CHECK(transform_of(e, "ohead") == rest[6]);
}
