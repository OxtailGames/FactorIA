// timeline.* authoring commands (tools/authoring/src/timeline_commands.cpp): every edit, a refused edit leaves the file byte for byte,
// undo and redo through timeline.restore, "did you mean" on a track name, timeline.check.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <set>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/timeline.h"
#include "fa/scene/weather.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Timeline Commands Test",
  "id": "com.example.timelinecommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#202020" } } },
    { "id": "director", "name": "director", "components": { "Timeline": { "path": "assets/t.timeline.json" } },
      "children": [ { "id": "hero", "name": "hero", "components": { "Transform": { "position": [0, 0, 0] } } } ] }
  ]
})";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name) {
        dir = fs::make_temp_dir("fa_tlcmd_test_" + name).value();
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

std::string read_text_file(const TempProject& p, const std::string& rel) {
    std::ifstream in(p.dir / rel, std::ios::binary);
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}
Json read_file_json(const TempProject& p, const std::string& rel) { return Json::parse(read_text_file(p, rel)); }
bool file_exists(const TempProject& p, const std::string& rel) { return stdfs::exists(p.dir / rel); }

constexpr const char* kPath = "assets/t.timeline.json";

Json card(double at, double duration, const char* text) {
    return Json::object({{"at", at}, {"duration", duration}, {"text", text}});
}

// An engine with a 30 s timeline holding a card track "titles" and a property track "cam move".
struct Fixture {
    TempProject p;
    Engine e;
    explicit Fixture(const std::string& name) : p(name) {
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        auto& c = e.commands();
        auto r = c.call("timeline.create", Json{{"path", kPath}, {"duration", 30.0}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        r = c.call("timeline.add_track",
                   Json{{"path", kPath},
                        {"kind", "card"},
                        {"name", "titles"},
                        {"items", Json::array({card(8, 3, "Find the light"), card(2, 4, "Coming 2027")})}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        r = c.call("timeline.add_track",
                   Json{{"path", kPath},
                        {"kind", "property"},
                        {"name", "cam move"},
                        {"entity", "cam"},
                        {"component", "Transform"},
                        {"field", "position"},
                        {"keys", Json::array({Json::object({{"t", 0.0}, {"value", Json::array({0, 0, 10})}}),
                                              Json::object({{"t", 10.0}, {"value", Json::array({20, 0, 10})}})})}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    CommandResult call(const char* cmd, Json args) {
        args["path"] = kPath;
        return e.commands().call(cmd, args);
    }
};

}  // namespace

TEST_CASE("timeline.create writes a valid file, refuses to replace it, and undoes by deleting it") {
    TempProject p("create");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("timeline.create", Json{{"path", kPath}, {"duration", 12.5}, {"doc", "trailer"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["undo"]["command"] == "timeline.restore");
    Json doc = read_file_json(p, kPath);
    CHECK(doc["format"] == "factoria.timeline/1");
    CHECK(doc["duration"] == 12.5);
    CHECK(doc["tracks"].is_array());

    const std::string text = read_text_file(p, kPath);
    CHECK_FALSE(c.call("timeline.create", Json{{"path", kPath}, {"duration", 1.0}}).ok);
    CHECK_FALSE(c.call("timeline.create", Json{{"path", "assets/t.json"}, {"duration", 1.0}}).ok);
    CHECK_FALSE(c.call("timeline.create", Json{{"path", "assets/x.timeline.json"}, {"duration", -1}}).ok);
    CHECK_FALSE(file_exists(p, "assets/x.timeline.json"));
    auto bad = c.call("timeline.create", Json{{"path", "assets/y.timeline.json"},
                                              {"duration", 5.0},
                                              {"tracks", Json::array({Json::object({{"kind", "cardd"}})})}});
    CHECK_FALSE(bad.ok);
    CHECK_FALSE(file_exists(p, "assets/y.timeline.json"));
    CHECK(read_text_file(p, kPath) == text);

    auto undo = c.call("timeline.restore", r.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK_FALSE(file_exists(p, kPath));
    auto redo = c.call("timeline.restore", undo.result["undo"]["args"]);
    REQUIRE_MESSAGE(redo.ok, redo.error.dump());
    CHECK(read_file_json(p, kPath)["duration"] == 12.5);
}

TEST_CASE("timeline tracks: add, rename and mute, remove, with a did-you-mean on a bad name") {
    Fixture f("tracks");
    Json doc = read_file_json(f.p, kPath);
    REQUIRE(doc["tracks"].size() == 2);
    CHECK(doc["tracks"][0]["items"][0]["at"] == 2);  // sorted by `at`

    auto bad = f.call("timeline.remove_track", Json{{"track", "titels"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("titles") != std::string::npos);

    auto fade = f.call(
        "timeline.add_track",
        Json{{"kind", "fade"},
             {"name", "fades"},
             {"items", Json::array({Json::object({{"at", 0.0}, {"duration", 2.0}, {"from", 1.0}, {"to", 0.0}})})},
             {"index", 0}});
    REQUIRE_MESSAGE(fade.ok, fade.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"][0]["name"] == "fades");
    CHECK_FALSE(f.call("timeline.add_track", Json{{"kind", "fade"}, {"name", "fades"}}).ok);  // name must be unique

    auto set = f.call("timeline.set_track", Json{{"track", "fades"}, {"name", "black"}, {"muted", true}});
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][0]["name"] == "black");
    CHECK(doc["tracks"][0]["muted"] == true);

    auto rm = f.call("timeline.remove_track", Json{{"track", "black"}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"].size() == 2);
    auto undo = f.e.commands().call("timeline.restore", rm.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"].size() == 3);
}

TEST_CASE("timeline.set_keys / remove_keys / move_keys edit a property track and undo") {
    Fixture f("keys");
    auto s = f.call(
        "timeline.set_keys",
        Json{{"track", "cam move"},
             {"keys",
              Json::array({Json::object({{"t", 5.0}, {"value", Json::array({10, 0, 10})}, {"interp", "quadOut"}}),
                           Json::object({{"t", 10.0}, {"value", Json::array({30, 0, 10})}})})}});
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    CHECK(s.result["added"] == 1);
    CHECK(s.result["replaced"] == 1);
    Json doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][1]["keys"].size() == 3);
    CHECK(doc["tracks"][1]["keys"][1]["t"] == 5);
    CHECK(doc["tracks"][1]["keys"][2]["value"][0] == 30);

    // Past the duration: refused with nothing written, accepted with extendDuration.
    const std::string before = read_text_file(f.p, kPath);
    auto late = f.call(
        "timeline.set_keys",
        Json{{"track", 1}, {"keys", Json::array({Json::object({{"t", 40.0}, {"value", Json::array({0, 0, 0})}})})}});
    CHECK_FALSE(late.ok);
    CHECK(read_text_file(f.p, kPath) == before);
    auto ext = f.call("timeline.set_keys",
                      Json{{"track", 1},
                           {"extendDuration", true},
                           {"keys", Json::array({Json::object({{"t", 40.0}, {"value", Json::array({0, 0, 0})}})})}});
    REQUIRE_MESSAGE(ext.ok, ext.error.dump());
    CHECK(read_file_json(f.p, kPath)["duration"] == 40);

    // Keys on a card track, a time with no key and a key of the wrong shape are refused.
    CHECK_FALSE(f.call("timeline.set_keys",
                       Json{{"track", "titles"}, {"keys", Json::array({Json::object({{"t", 1.0}, {"value", 1}})})}})
                    .ok);
    auto nokey = f.call("timeline.remove_keys", Json{{"track", 1}, {"times", Json::array({3.0})}});
    REQUIRE_FALSE(nokey.ok);
    CHECK(nokey.error.dump().find("5") != std::string::npos);
    CHECK_FALSE(f.call("timeline.set_keys",
                       Json{{"track", 1}, {"keys", Json::array({Json::object({{"t", 1.0}, {"valu", 1}})})}})
                    .ok);

    auto rm = f.call("timeline.remove_keys", Json{{"track", 1}, {"times", Json::array({5.0, 40.0})}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"][1]["keys"].size() == 2);

    auto mv = f.call("timeline.move_keys", Json{{"track", 1}, {"offset", 2.0}});
    REQUIRE_MESSAGE(mv.ok, mv.error.dump());
    doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][1]["keys"][0]["t"] == 2);
    CHECK(doc["tracks"][1]["keys"][1]["t"] == 12);
    const std::string moved = read_text_file(f.p, kPath);
    CHECK_FALSE(f.call("timeline.move_keys", Json{{"track", 1}, {"offset", -5.0}}).ok);  // before 0
    CHECK(read_text_file(f.p, kPath) == moved);

    auto undo = f.e.commands().call("timeline.restore", mv.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"][1]["keys"][0]["t"] == 0);
    auto redo = f.e.commands().call("timeline.restore", undo.result["undo"]["args"]);
    REQUIRE_MESSAGE(redo.ok, redo.error.dump());
    CHECK(read_text_file(f.p, kPath) == moved);
}

TEST_CASE("timeline items: add, set, move and remove for cards, fades, sounds, music, events and commands") {
    Fixture f("items");
    auto add = f.call("timeline.add_item", Json{{"track", "titles"}, {"item", card(5, 2, "Middle")}});
    REQUIRE_MESSAGE(add.ok, add.error.dump());
    CHECK(add.result["item"] == 1);  // between 2 and 8
    CHECK(read_file_json(f.p, kPath)["tracks"][0]["items"][1]["text"] == "Middle");

    // set_item moves the item (at) and changes its text; the new index is reported.
    auto set = f.call("timeline.set_item",
                      Json{{"track", "titles"}, {"item", 1}, {"set", Json::object({{"at", 9.0}, {"text", "Late"}})}});
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    CHECK(set.result["item"] == 2);
    Json doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][0]["items"][2]["text"] == "Late");
    // null removes a key.
    REQUIRE(
        f.call("timeline.set_item", Json{{"track", "titles"}, {"item", 2}, {"set", Json::object({{"fadeIn", 1.0}})}})
            .ok);
    REQUIRE(f.call("timeline.set_item",
                   Json{{"track", "titles"}, {"item", 2}, {"set", Json::object({{"fadeIn", nullptr}})}})
                .ok);
    CHECK_FALSE(read_file_json(f.p, kPath)["tracks"][0]["items"][2].contains("fadeIn"));

    // Refusals leave the file as it was, with the parser's pointer.
    const std::string before = read_text_file(f.p, kPath);
    auto past = f.call("timeline.add_item", Json{{"track", "titles"}, {"item", card(29, 5, "Too long")}});
    CHECK_FALSE(past.ok);
    auto typo =
        f.call("timeline.add_item",
               Json{{"track", "titles"}, {"item", Json::object({{"at", 1.0}, {"duration", 1.0}, {"txt", "x"}})}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find("/tracks/0/items/") != std::string::npos);
    CHECK_FALSE(f.call("timeline.add_item", Json{{"track", "cam move"}, {"item", card(1, 1, "x")}})
                    .ok);  // a property track has no items
    CHECK_FALSE(f.call("timeline.remove_item", Json{{"track", "titles"}, {"item", 9}}).ok);
    CHECK(read_text_file(f.p, kPath) == before);

    // The other kinds.
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "fade"}, {"name", "fades"}}).ok);
    REQUIRE(f.call("timeline.add_item",
                   Json{{"track", "fades"},
                        {"item", Json::object({{"at", 0.0}, {"duration", 2.0}, {"from", 1.0}, {"to", 0.0}})}})
                .ok);
    CHECK_FALSE(f.call("timeline.add_item",
                       Json{{"track", "fades"}, {"item", Json::object({{"at", 1.0}, {"duration", 2.0}, {"to", 1.0}})}})
                    .ok);  // overlap
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "sound"}, {"name", "sfx"}}).ok);
    REQUIRE(f.call("timeline.add_item",
                   Json{{"track", "sfx"}, {"item", Json::object({{"at", 3.0}, {"sound", "assets/sfx/whoosh.wav"}})}})
                .ok);
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "event"}, {"name", "cues"}}).ok);
    REQUIRE(f.call("timeline.add_item",
                   Json{{"track", "cues"}, {"item", Json::object({{"at", 12.0}, {"name", "title_shown"}})}})
                .ok);
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "command"}, {"name", "shakes"}}).ok);
    REQUIRE(f.call("timeline.add_item", Json{{"track", "shakes"},
                                             {"item", Json::object({{"at", 5.0},
                                                                    {"command", "feel.shake"},
                                                                    {"args", Json::object({{"amount", 0.5}})}})}})
                .ok);
    auto notAllowed =
        f.call("timeline.add_item",
               Json{{"track", "shakes"}, {"item", Json::object({{"at", 6.0}, {"command", "fs.delete"}})}});
    REQUIRE_FALSE(notAllowed.ok);
    CHECK(notAllowed.error.dump().find("fs.delete") != std::string::npos);
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "music"}, {"name", "score"}}).ok);
    REQUIRE(
        f.call("timeline.add_item",
               Json{{"track", "score"},
                    {"item", Json::object({{"at", 0.0}, {"music", "assets/music/theme.song.json"}, {"fadeIn", 2.0}})}})
            .ok);

    const std::string full = read_text_file(f.p, kPath);
    auto rm = f.call("timeline.remove_item", Json{{"track", "shakes"}, {"item", 0}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK(read_file_json(f.p, kPath)["tracks"][5]["items"].empty());
    REQUIRE(f.e.commands().call("timeline.restore", rm.result["undo"]["args"]).ok);
    CHECK(read_text_file(f.p, kPath) == full);

    // The duration cannot shrink under an item.
    const auto shrink = f.call("timeline.set", Json{{"duration", 10.0}});
    CHECK_FALSE(shrink.ok);
    CHECK(read_text_file(f.p, kPath) == full);
    REQUIRE(f.call("timeline.set", Json{{"duration", 60.0},
                                        {"doc", "trailer"},
                                        {"markers", Json::array({Json::object({{"t", 12.0}, {"name", "drop"}})})}})
                .ok);
    doc = read_file_json(f.p, kPath);
    CHECK(doc["duration"] == 60);
    CHECK(doc["markers"][0]["name"] == "drop");
    // What the commands wrote is what the game's loader reads.
    auto loaded = load_timeline(std::string(kPath));
    REQUIRE_MESSAGE(loaded.ok(), loaded.error().message);
    CHECK((*loaded)->tracks.size() == 7);
}

TEST_CASE("timeline.check lists parse errors, missing files and entities that do not resolve") {
    Fixture f("check");
    auto ok = f.call("timeline.check", Json::object());
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    // "cam" exists in the scene; the Timeline of the scene plays this file.
    CHECK(ok.result["ok"] == true);
    CHECK(ok.result["entities"]["checked"] == true);

    REQUIRE(f.call("timeline.add_track", Json{{"kind", "sound"}, {"name", "sfx"}}).ok);
    REQUIRE(f.call("timeline.add_item",
                   Json{{"track", "sfx"}, {"item", Json::object({{"at", 1.0}, {"sound", "assets/sfx/absent.wav"}})}})
                .ok);
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "animation"},
                                              {"name", "anim"},
                                              {"entity", "heroo"},
                                              {"items", Json::array({Json::object({{"at", 1.0}, {"clip", "walk"}})})}})
                .ok);
    auto bad = f.call("timeline.check", Json::object());
    REQUIRE_MESSAGE(bad.ok, bad.error.dump());
    CHECK(bad.result["ok"] == false);
    bool sound = false, entity = false;
    for (const Json& e : bad.result["errors"]) {
        CHECK_FALSE(e["fix"].get<std::string>().empty());
        if (e["pointer"] == "/tracks/2/items/0/sound") sound = true;
        if (e["pointer"] == "/tracks/3/items/0/entity") entity = true;
    }
    CHECK(sound);
    CHECK_MESSAGE(entity, bad.result.dump());

    // A broken file is reported, not thrown.
    std::ofstream(f.p.dir / "assets/broken.timeline.json", std::ios::binary)
        << R"({"format":"factoria.timeline/1","duration":5,"trax":[]})";
    auto broken = f.e.commands().call("timeline.check", Json{{"path", "assets/broken.timeline.json"}});
    REQUIRE_MESSAGE(broken.ok, broken.error.dump());
    CHECK(broken.result["ok"] == false);
    CHECK(broken.result["errors"].size() >= 1);
    CHECK(broken.result["entities"]["checked"] == false);
}

TEST_CASE("timeline.set_item keeps the order of items that start together when `at` does not change") {
    Fixture f("setitemorder");
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "event"}, {"name", "beats"}}).ok);
    auto ev = [](const char* name) { return Json::object({{"at", 4.0}, {"name", name}}); };
    REQUIRE(f.call("timeline.add_item", Json{{"track", "beats"}, {"item", ev("first")}}).ok);
    REQUIRE(f.call("timeline.add_item", Json{{"track", "beats"}, {"item", ev("second")}}).ok);
    auto set =
        f.call("timeline.set_item", Json{{"track", "beats"}, {"item", 0}, {"set", Json::object({{"name", "edited"}})}});
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    CHECK(set.result["item"] == 0);
    Json doc = read_file_json(f.p, kPath);
    Json items = doc["tracks"][2]["items"];
    REQUIRE(items.size() == 2);
    CHECK(items[0]["name"] == "edited");
    CHECK(items[1]["name"] == "second");
    // A changed `at` still re-sorts.
    auto moved =
        f.call("timeline.set_item", Json{{"track", "beats"}, {"item", 0}, {"set", Json::object({{"at", 6.0}})}});
    REQUIRE_MESSAGE(moved.ok, moved.error.dump());
    CHECK(moved.result["item"] == 1);
}

TEST_CASE("timeline commands refuse a hand-corrupted file with a CommandError, and never empty its tracks") {
    Fixture f("corrupt");
    auto write = [&](const char* text) { std::ofstream(f.p.dir / kPath, std::ios::binary | std::ios::trunc) << text; };
    write(R"({"format":"factoria.timeline/1","duration":"long","tracks":[]})");
    auto r = f.call("timeline.set_track", Json{{"track", 0}, {"name", "x"}});
    CHECK_FALSE(r.ok);
    r = f.call("timeline.add_track", Json{{"kind", "fade"}, {"name", "fades"}});
    CHECK_FALSE(r.ok);
    write(R"({"format":"factoria.timeline/1","duration":5,"tracks":7})");
    const std::string before = read_text_file(f.p, kPath);
    r = f.call("timeline.add_track", Json{{"kind", "fade"}, {"name", "fades"}});
    CHECK_FALSE(r.ok);
    CHECK(read_text_file(f.p, kPath) == before);
    write(R"({"format":"factoria.timeline/1","duration":5,"tracks":["oops"]})");
    r = f.call("timeline.remove_track", Json{{"track", 0}});
    CHECK_FALSE(r.ok);
    // overwrite replaces an unreadable file.
    write("{ not json");
    r = f.call("timeline.create", Json{{"duration", 3.0}, {"overwrite", true}});
    CHECK_MESSAGE(r.ok, r.error.dump());
}

TEST_CASE("timeline.check says so when no scene is loaded, and matches the Timeline path as a project path") {
    Fixture f("checknoscene");
    // ./ and backslashes spell the same file.
    auto spelled = f.e.commands().call("timeline.check", Json{{"path", "./assets\\t.timeline.json"}});
    REQUIRE_MESSAGE(spelled.ok, spelled.error.dump());
    CHECK(spelled.result["entities"]["checked"] == true);
}

TEST_CASE("timeline.check names the reason when no entity was checked: no scene, or a scene with no entities") {
    TempProject p("checknoscene2");
    stdfs::remove(p.dir / "scenes/main.scene.json");
    std::ofstream(p.dir / "factoria.json", std::ios::binary | std::ios::trunc)
        << R"({"format":"factoria.project/1","name":"T","id":"com.example.t","display":{"width":320,"height":180}})";
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    stdfs::create_directories(p.dir / "assets");
    REQUIRE(e.commands().call("timeline.create", Json{{"path", kPath}, {"duration", 5.0}}).ok);
    auto r = e.commands().call("timeline.check", Json{{"path", kPath}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["entities"]["checked"] == false);
    CHECK(r.result["entities"]["reason"].get<std::string>().find("No scene is loaded") != std::string::npos);

    // A scene that is loaded but has no entity is another reason.
    std::ofstream(p.dir / "scenes/empty.scene.json", std::ios::binary)
        << R"({"format":"factoria.scene/1","entities":[]})";
    auto loaded = e.commands().call("scene.load", Json{{"path", "scenes/empty.scene.json"}});
    REQUIRE_MESSAGE(loaded.ok, loaded.error.dump());
    auto empty = e.commands().call("timeline.check", Json{{"path", kPath}});
    REQUIRE_MESSAGE(empty.ok, empty.error.dump());
    CHECK(empty.result["entities"]["checked"] == false);
    const std::string reason = empty.result["entities"]["reason"].get<std::string>();
    CHECK(reason.find("has no entities") != std::string::npos);
    CHECK(reason.find("No scene is loaded") == std::string::npos);
}

TEST_CASE(
    "timeline.check: a missing file has a did-you-mean, a path outside the project is refused, other spellings work") {
    Fixture f("checkpath");
    auto missing = f.e.commands().call("timeline.check", Json{{"path", "assets/t.timelin.json"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error["code"] == "not_found");
    CHECK(missing.error["message"].get<std::string>().find("assets/t.timeline.json") != std::string::npos);
    auto outside = f.e.commands().call("timeline.check", Json{{"path", "../t.timeline.json"}});
    REQUIRE_FALSE(outside.ok);
    CHECK(outside.error["code"] == "invalid_argument");

    // CRLF line ends, a file name in another case (where the disk ignores case), explicit scene and root.
    std::string text = read_text_file(f.p, kPath);
    std::string crlf;
    for (char c : text) crlf += c == '\n' ? std::string("\r\n") : std::string(1, c);
    std::ofstream(f.p.dir / kPath, std::ios::binary | std::ios::trunc) << crlf;
    auto explicitArgs = f.e.commands().call(
        "timeline.check", Json{{"path", kPath}, {"scene", "scenes/main.scene.json"}, {"root", "director"}});
    REQUIRE_MESSAGE(explicitArgs.ok, explicitArgs.error.dump());
    CHECK(explicitArgs.result["ok"] == true);
    CHECK(explicitArgs.result["entities"]["checked"] == true);
    CHECK(explicitArgs.result["entities"]["root"] == "director");
    auto badRoot = f.e.commands().call("timeline.check", Json{{"path", kPath}, {"root", "nobody"}});
    CHECK_FALSE(badRoot.ok);
    std::error_code ec;
    if (stdfs::exists(f.p.dir / "ASSETS/T.TIMELINE.JSON",
                      ec)) {  // a case-insensitive disk: the same file in the scene's spelling
        auto upper = f.e.commands().call("timeline.check", Json{{"path", "ASSETS/T.TIMELINE.JSON"}});
        REQUIRE_MESSAGE(upper.ok, upper.error.dump());
        CHECK(upper.result["entities"]["checked"] == true);
    }
}

TEST_CASE("timeline.set_item and remove_item index the sorted items of a hand-written, unsorted file") {
    Fixture f("unsorted");
    // The file lists the later item first; the docs say `item` is the index in the items sorted by `at`.
    std::ofstream(f.p.dir / kPath, std::ios::binary | std::ios::trunc)
        << R"({"format":"factoria.timeline/1","duration":30,"tracks":[{"kind":"card","name":"titles","items":[
              {"at":8,"duration":3,"text":"late"},{"at":2,"duration":4,"text":"early"}]}]})";
    auto set = f.call("timeline.set_item", Json{{"track", "titles"}, {"item", 0}, {"set", Json{{"text", "EARLY"}}}});
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    Json doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][0]["items"][0]["text"] == "EARLY");
    CHECK(doc["tracks"][0]["items"][1]["text"] == "late");
    std::ofstream(f.p.dir / kPath, std::ios::binary | std::ios::trunc)
        << R"({"format":"factoria.timeline/1","duration":30,"tracks":[{"kind":"card","name":"titles","items":[
              {"at":8,"duration":3,"text":"late"},{"at":2,"duration":4,"text":"early"}]}]})";
    auto removed = f.call("timeline.remove_item", Json{{"track", "titles"}, {"item", 0}});
    REQUIRE_MESSAGE(removed.ok, removed.error.dump());
    CHECK(removed.result["removed"]["text"] == "early");
    CHECK(read_file_json(f.p, kPath)["tracks"][0]["items"].size() == 1);
}

TEST_CASE("timeline.add_track with an index and remove_track keep the names of the unnamed tracks they move") {
    Fixture f("implicitnames");
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "fade"}}).ok);   // fade2, unnamed
    REQUIRE(f.call("timeline.add_track", Json{{"kind", "sound"}}).ok);  // sound3, unnamed
    // At index 2 the new fade would be "fade2", the name the unnamed fade (now at 3) has to keep: it gets the first free one.
    auto added = f.call("timeline.add_track", Json{{"kind", "fade"}, {"index", 2}});
    REQUIRE_MESSAGE(added.ok, added.error.dump());
    CHECK(added.result["pinnedNames"] == Json::array({"fade2", "sound3"}));
    CHECK(added.result["name"] == "fade4");
    // The tracks that moved are still found by the names they had.
    CHECK(f.call("timeline.set_track", Json{{"track", "fade2"}, {"muted", true}}).ok);
    CHECK(f.call("timeline.set_track", Json{{"track", "sound3"}, {"muted", true}}).ok);
    auto front = f.call("timeline.add_track", Json{{"kind", "sound"}, {"index", 0}});
    REQUIRE_MESSAGE(front.ok, front.error.dump());
    std::set<std::string> names;
    const Json written = read_file_json(f.p, kPath);
    for (std::size_t i = 0; i < written["tracks"].size(); ++i) {
        const Json& t = written["tracks"][i];
        // The track in front is the only one still unnamed: its name is its kind and index, as the parser gives it.
        const std::string n = t.value("name", t.value("kind", std::string()) + std::to_string(i));
        CHECK_FALSE(n.empty());
        CHECK(names.insert(n).second);
    }

    auto removed = f.call("timeline.remove_track", Json{{"track", "titles"}});
    REQUIRE_MESSAGE(removed.ok, removed.error.dump());
    CHECK(f.call("timeline.set_track", Json{{"track", "fade2"}, {"muted", false}}).ok);
    CHECK(f.call("timeline.set_track", Json{{"track", "sound3"}, {"muted", false}}).ok);
}

TEST_CASE("timeline.move_keys finds a collision among thousands of keys, and writes nothing") {
    Fixture f("manykeys");
    Json keys = Json::array();
    for (int i = 0; i < 2000; ++i)
        keys.push_back(Json::object({{"t", i * 0.5}, {"value", Json::array({double(i), 0, 0})}}));
    auto made = f.call("timeline.add_track", Json{{"kind", "property"},
                                                  {"name", "many"},
                                                  {"entity", "cam"},
                                                  {"component", "Transform"},
                                                  {"field", "scale"},
                                                  {"keys", keys},
                                                  {"extendDuration", true}});
    REQUIRE_MESSAGE(made.ok, made.error.dump());
    const std::string before = read_text_file(f.p, kPath);
    auto meet = f.call("timeline.move_keys", Json{{"track", "many"}, {"times", Json::array({0.0})}, {"offset", 0.5}});
    REQUIRE_FALSE(meet.ok);
    CHECK(meet.error["message"].get<std::string>().find("Two keys would land on t=0.5") != std::string::npos);
    CHECK(read_text_file(f.p, kPath) == before);
    auto fine = f.call("timeline.move_keys", Json{{"track", "many"}, {"offset", 0.25}, {"extendDuration", true}});
    CHECK_MESSAGE(fine.ok, fine.error.dump());
}

TEST_CASE("timeline commands refuse a path outside the project, and restore writes a non-canonical document in order") {
    Fixture f("paths");
    auto outside = f.e.commands().call("timeline.create", Json{{"path", "../escape.timeline.json"}, {"duration", 3.0}});
    CHECK_FALSE(outside.ok);
    auto backslash =
        f.e.commands().call("timeline.create", Json{{"path", "assets\\b.timeline.json"}, {"duration", 3.0}});
    CHECK_MESSAGE(backslash.ok, backslash.error.dump());
    CHECK(file_exists(f.p, "assets/b.timeline.json"));

    Json messy = Json::parse(R"({"duration":30,"format":"factoria.timeline/1","tracks":[{"items":[
        {"text":"b","duration":1,"at":9},{"text":"a","duration":1,"at":1}],"name":"titles","kind":"card"}]})");
    auto restored = f.call("timeline.restore", Json{{"timeline", messy}});
    REQUIRE_MESSAGE(restored.ok, restored.error.dump());
    const Json doc = read_file_json(f.p, kPath);
    CHECK(doc["tracks"][0]["items"][0]["text"] == "a");
    CHECK(doc["tracks"][0]["items"][1]["text"] == "b");
}

TEST_CASE("daycycle.create writes a document from every preset that loads and evaluates; it teaches on a wrong name") {
    TempProject p("daycycle");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const CommandInfo* info = c.info("daycycle.create");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());
    for (const char* preset : {"temperate", "desert", "arctic", "alien"}) {
        INFO(preset);
        const std::string rel = std::string("assets/cycles/") + preset + ".daycycle.json";
        auto r = c.call("daycycle.create", Json{{"path", rel}, {"preset", preset}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["curves"].size() >= 6);
        REQUIRE(file_exists(p, rel));
        auto loaded = load_daycycle((p.dir / rel).generic_string());
        CHECK_MESSAGE(loaded.ok(), (loaded.ok() ? "" : loaded.error().message));
    }
    // the default preset, refusing to replace, overwrite
    auto r = c.call("daycycle.create", Json{{"path", "assets/cycles/d.daycycle.json"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["preset"] == "temperate");
    r = c.call("daycycle.create", Json{{"path", "assets/cycles/d.daycycle.json"}, {"preset", "alien"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    r = c.call("daycycle.create",
               Json{{"path", "assets/cycles/d.daycycle.json"}, {"preset", "alien"}, {"overwrite", true}});
    CHECK(r.ok);
    // errors that teach
    r = c.call("daycycle.create", Json{{"path", "assets/cycles/x.daycycle.json"}, {"preset", "desrt"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("desert") != std::string::npos);
    r = c.call("daycycle.create", Json{{"path", "assets/cycles/x.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find(".daycycle.json") != std::string::npos);
    CHECK_FALSE(file_exists(p, "assets/cycles/x.daycycle.json"));
}

TEST_CASE("weather.create writes a document from every built-in state that parses; it teaches on a wrong name") {
    TempProject p("weather");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const CommandInfo* info = c.info("weather.create");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());
    for (const std::string& preset : builtin_weather_state_names()) {
        INFO(preset);
        const std::string rel = "assets/weather/" + preset + ".weather.json";
        auto r = c.call("weather.create", Json{{"path", rel}, {"preset", preset}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        REQUIRE(file_exists(p, rel));
        auto loaded = load_weather_state((p.dir / rel).generic_string());
        REQUIRE_MESSAGE(loaded.ok(), (loaded.ok() ? "" : loaded.error().message));
        const auto builtin = builtin_weather_state(preset);
        CHECK((*loaded)->precipitationKind == builtin->precipitationKind);
        CHECK((*loaded)->precipitation == doctest::Approx(builtin->precipitation));
        CHECK((*loaded)->lightning == doctest::Approx(builtin->lightning));
        CHECK((*loaded)->cloudCoverage.has_value());
    }
    // the default preset is rain; refusing to replace; overwrite
    auto r = c.call("weather.create", Json{{"path", "assets/weather/w.weather.json"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["preset"] == "rain");
    r = c.call("weather.create", Json{{"path", "assets/weather/w.weather.json"}, {"preset", "snow"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    r = c.call("weather.create",
               Json{{"path", "assets/weather/w.weather.json"}, {"preset", "snow"}, {"overwrite", true}});
    CHECK(r.ok);
    // errors that teach
    r = c.call("weather.create", Json{{"path", "assets/weather/x.weather.json"}, {"preset", "strom"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("storm") != std::string::npos);
    r = c.call("weather.create", Json{{"path", "assets/weather/x.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find(".weather.json") != std::string::npos);
    CHECK_FALSE(file_exists(p, "assets/weather/x.weather.json"));
}

TEST_CASE("weather.create and daycycle.create refuse a path that leaves the project, and a preset that is not text") {
    TempProject p("create_outside");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const std::filesystem::path outside = p.dir.parent_path() / "fa_weather_escape.weather.json";
    std::error_code ec;
    std::filesystem::remove(outside, ec);
    auto r = c.call("weather.create", Json{{"path", "../fa_weather_escape.weather.json"}});
    CHECK_FALSE(r.ok);
    // (An absolute path is the caller's business: a call from C++ is trusted; the MCP and CLI callers need writeAnywhere.)
    CHECK_FALSE(std::filesystem::exists(outside));
    const std::filesystem::path outsideCycle = p.dir.parent_path() / "fa_cycle_escape.daycycle.json";
    r = c.call("daycycle.create", Json{{"path", "../fa_cycle_escape.daycycle.json"}});
    CHECK_FALSE(r.ok);
    CHECK_FALSE(std::filesystem::exists(outsideCycle));

    // A preset that is not text is an error, not the default one.
    for (const Json& bad : {Json(5), Json(true), Json::array({"storm"}), Json::object()}) {
        INFO(bad.dump());
        r = c.call("weather.create", Json{{"path", "assets/weather/np.weather.json"}, {"preset", bad}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("preset") !=
              std::string::npos);  // the schema names the field (the handler lists the presets)
        CHECK_FALSE(file_exists(p, "assets/weather/np.weather.json"));
        r = c.call("daycycle.create", Json{{"path", "assets/cycles/np.daycycle.json"}, {"preset", bad}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("temperate") != std::string::npos);
        CHECK_FALSE(file_exists(p, "assets/cycles/np.daycycle.json"));
    }
}
