// timeline.play, timeline.stop, timeline.seek and timeline.state, the `timeline` API of scripts, and the Timeline component: a
// timeline document played through the engine, headless. It follows the fixed step, so what happens at which frame does not depend on
// the machine. This executable does not link fa_authoring, so its Engine has exactly the commands of the player (timeline.create and
// the other editing commands are tested in tools/authoring/tests).
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <memory>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"  // Engine::Impl::timelineHost
#include "fa/scene/timeline.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Timeline Test",
  "id": "com.example.timeline",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "hero", "name": "hero", "components": { "Transform": { "position": [0, 0] } } }
  ]
})";

// A move of the hero over 2 s, a sound at 0.5 s, a card from 0.5 s to 1.5 s, and a fade.
const char* kClip = R"({
  "format": "factoria.timeline/1",
  "doc": "A test clip",
  "duration": 2,
  "tracks": [
    {"kind": "property", "name": "move", "entity": "hero", "component": "Transform", "field": "position",
     "keys": [{"t": 0, "value": [0, 0, 0]}, {"t": 2, "value": [100, 40, 0]}]},
    {"kind": "sound", "name": "beep", "items": [{"at": 0.5, "sound": "assets/sfx/beep.wav", "volume": 0.5, "bus": "ui"}]},
    {"kind": "card", "name": "titles", "items": [{"at": 0.5, "duration": 1, "text": "Hello"}]},
    {"kind": "fade", "name": "fades", "items": [{"at": 1.5, "duration": 0.5, "from": 0, "to": 1}]}
  ]})";

std::string wav() {  // 0.1 s of silence, 16-bit mono PCM
    const std::uint32_t n = 4410;
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char((v >> (8 * i)) & 0xff));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v & 0xff));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(36 + n * 2);
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(44100);
    u32(88200);
    u16(2);
    u16(16);
    b += "data";
    u32(n * 2);
    b.append(std::size_t(n) * 2, '\0');
    return b;
}

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const char* scene = kScene) {
        dir = fs::make_temp_dir("fa_timelinecmd_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", scene);
        put("assets/timelines/clip.timeline.json", kClip);
        put("assets/sfx/beep.wav", wav());
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
        clear_timeline_cache();
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

EngineConfig cfg(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    return c;
}

Json call_ok(Engine& e, const char* name, const char* args) {
    auto r = e.commands().call(name, Json::parse(args));
    REQUIRE_MESSAGE(r.ok, name << " " << args << ": " << r.error.dump());
    return r.result;
}

std::string error_of(Engine& e, const char* name, const char* args) {
    auto r = e.commands().call(name, Json::parse(args));
    REQUIRE_MESSAGE(!r.ok, name << " " << args << " should fail");
    return r.error.dump();
}

int count_named(const World& w, const std::string& name) {
    int n = 0;
    for (Entity e : w.entities_with(&World::type_of<EntityInfo>()))
        if (w.alive(e) && w.info(e).name == name) ++n;
    return n;
}

}  // namespace

TEST_CASE("timeline commands: documented, closed and registered") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    for (const char* name : {"timeline.play", "timeline.stop", "timeline.seek", "timeline.state"}) {
        INFO(name);
        const CommandInfo* info = e.commands().info(name);
        REQUIRE(info != nullptr);
        CHECK(info->description.find("Example") != std::string::npos);
        CHECK(info->inputSchema["additionalProperties"] == false);
        for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), it.key());
    }
    CHECK(e.commands().info("timeline.state")->readOnly);
    CHECK_FALSE(e.commands().info("timeline.play")->readOnly);
    // the player has them; the editing commands are not in this executable
    const std::vector<std::string> names = e.runtime_command_names();
    for (const char* n : {"timeline.play", "timeline.stop", "timeline.seek", "timeline.state"})
        CHECK_MESSAGE(std::find(names.begin(), names.end(), n) != names.end(), n);
    CHECK_FALSE(e.commands().has("timeline.create"));
    REQUIRE(e.runtime_impl().timelineHost.play_sound);
    REQUIRE(e.runtime_impl().timelineHost.present);
    e.shutdown();
}

TEST_CASE("timeline.play: a path makes the Timeline entity; the tracks, sound and cards happen at their frames") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const Json started = call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json"})");
    CHECK(started["playing"] == true);
    CHECK(started["duration"].get<double>() == doctest::Approx(2.0));
    const std::string id = started["id"];
    REQUIRE_FALSE(e.world().find_by_id(id).is_null());
    CHECK(e.world().info(e.world().find_by_id(id)).scriptSpawned);
    // a second play of the same path uses the same entity
    CHECK(call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json"})")["id"] == id);

    e.step(1);
    const Entity hero = e.world().find_by_id("hero");
    CHECK(e.world().get<Transform>(hero)->position.x == doctest::Approx(100.0f / 120.0f).epsilon(0.01));
    CHECK(c.call("audio.log", Json::object()).result["count"] == 0);
    CHECK(count_named(e.world(), "timeline card") == 0);
    e.step(29);  // 0.5 s: the sound plays in the 30th step, the card shows
    auto log = c.call("audio.log", Json::object());
    REQUIRE(log.ok);
    REQUIRE(log.result["count"] == 1);
    CHECK(log.result["plays"][0]["path"] == "assets/sfx/beep.wav");
    CHECK(log.result["plays"][0]["bus"] == "ui");
    CHECK(count_named(e.world(), "timeline card") == 1);
    // the card is a screen-space Text child of the Timeline entity, drawn like any other
    const Entity timeline = e.world().find_by_id(id);
    REQUIRE(e.world().children(timeline).size() >= 1);
    const Entity card = e.world().children(timeline)[0];
    REQUIRE(e.world().get<Text>(card));
    CHECK(e.world().get<Text>(card)->text == "Hello");
    CHECK(e.world().get<Text>(card)->space == RenderSpace::Screen);
    CHECK(e.world().get<Text>(card)->fontSize == doctest::Approx(0.06f * 180.0f));

    const Json mid = call_ok(e, "timeline.state", "{}");
    CHECK(mid["count"] == 1);
    CHECK(mid["timelines"][0]["playing"] == true);
    CHECK(mid["timelines"][0]["time"].get<double>() == doctest::Approx(0.5).epsilon(0.01));

    e.step(60);  // 1.5 s: the card is gone, the fade starts
    CHECK(count_named(e.world(), "timeline card") == 0);
    CHECK(count_named(e.world(), "timeline fade") == 1);
    e.step(40);  // past the end at 2 s
    const Json done = call_ok(e, "timeline.state", "{}");
    CHECK(done["timelines"][0]["playing"] == false);
    CHECK(done["timelines"][0]["ended"] == true);
    CHECK(e.world().get<Transform>(hero)->position.x == doctest::Approx(100.0f));
    CHECK(c.call("audio.log", Json::object()).result["count"] == 1);  // the sound played once
    CHECK(count_named(e.world(), "timeline fade") == 1);              // the last picture stays
    e.shutdown();
}

TEST_CASE("timeline.seek, timeline.stop and the same calls at the same frames give the same result twice") {
    auto run = []() {
        TempProject p;
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        auto& c = e.commands();
        Json trace = Json::array();
        e.step(3);
        call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json","from":0.25})");
        for (int i = 0; i < 20; ++i) {
            e.step(1);
            trace.push_back(Json::array({e.world().entity_count(), c.call("audio.log", Json::object()).result["count"],
                                         e.world().get<Transform>(e.world().find_by_id("hero"))->position.x}));
        }
        // seek: the tracks show that time at the next step, nothing in between fires
        const Json sought = call_ok(e, "timeline.seek", R"({"t":1.5})");
        CHECK(sought["time"].get<double>() == doctest::Approx(1.5));
        e.step(1);
        CHECK(e.world().get<Transform>(e.world().find_by_id("hero"))->position.x == doctest::Approx(75.0f).epsilon(0.02));
        CHECK(count_named(e.world(), "timeline card") == 0);  // the card ended at 1.5 s
        call_ok(e, "timeline.stop", "{}");
        e.step(2);
        const Json stopped = call_ok(e, "timeline.state", "{}");
        CHECK(stopped["timelines"][0]["playing"] == false);
        CHECK(stopped["timelines"][0]["ended"] == false);
        CHECK(count_named(e.world(), "timeline fade") == 0);
        e.shutdown();
        return trace;
    };
    CHECK(run() == run());
}

TEST_CASE("timeline.play: errors name the problem and the fix") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    CHECK(error_of(e, "timeline.play", "{}").find("no Timeline entity") != std::string::npos);
    CHECK(error_of(e, "timeline.seek", R"({"t":1})").find("no Timeline entity") != std::string::npos);
    CHECK(error_of(e, "timeline.play", R"({"path":"assets/timelines/nope.timeline.json"})").find("nope.timeline.json") != std::string::npos);
    CHECK(error_of(e, "timeline.play", R"({"entity":"hero"})").find("no Timeline component") != std::string::npos);
    CHECK(error_of(e, "timeline.play", R"({"entity":"hreo"})").find("hero") != std::string::npos);  // did you mean
    CHECK(error_of(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json","from":-1})").find("/from") != std::string::npos);
    CHECK(error_of(e, "timeline.seek", "{}").find("'t'") != std::string::npos);
    CHECK(error_of(e, "timeline.seek", R"({"t":"soon"})").find("/t") != std::string::npos);
    // an invalid file names the JSON pointer
    p.put("assets/timelines/bad.timeline.json", R"({"format":"factoria.timeline/1","duration":4,"tracks":[
        {"kind":"command","items":[{"at":1,"command":"audio.bake"}]}]})");
    const std::string bad = error_of(e, "timeline.play", R"({"path":"assets/timelines/bad.timeline.json"})");
    CHECK(bad.find("/tracks/0/items/0/command") != std::string::npos);
    // with two Timelines, which one must be said
    call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json"})");
    p.put("assets/timelines/other.timeline.json", kClip);
    call_ok(e, "timeline.play", R"({"path":"assets/timelines/other.timeline.json"})");
    CHECK(error_of(e, "timeline.seek", R"({"t":1})").find("say which one") != std::string::npos);
    CHECK(call_ok(e, "timeline.state", "{}")["count"] == 2);
    call_ok(e, "timeline.stop", "{}");  // every one
    for (const Json& t : call_ok(e, "timeline.state", "{}")["timelines"]) CHECK(t["playing"] == false);
    e.shutdown();
}

TEST_CASE("Timeline component: autoplay plays it at the start; the host checks the command name again") {
    const char* scene = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "cam", "components": { "Camera": {} } },
        { "id": "hero", "name": "hero", "components": { "Transform": { "position": [0, 0] } } },
        { "id": "director", "components": { "Timeline": { "path": "assets/timelines/clip.timeline.json", "autoplay": true } } }
      ]})";
    TempProject p(scene);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(60);
    const Entity director = e.world().find_by_id("director");
    REQUIRE_FALSE(director.is_null());
    CHECK(e.world().get<Timeline>(director)->playing);
    CHECK(e.world().get<Timeline>(director)->time == doctest::Approx(1.0f).epsilon(0.02));
    CHECK(e.world().get<Transform>(e.world().find_by_id("hero"))->position.x == doctest::Approx(50.0f).epsilon(0.02));
    e.step(80);
    CHECK_FALSE(e.world().get<Timeline>(director)->playing);

    const TimelineHost& host = e.runtime_impl().timelineHost;
    REQUIRE(host.call);
    for (const char* name : {"audio.bake", "audio.create", "feel.settings", "fs.write", "game.quit"}) {
        INFO(name);
        const std::string why = host.call(name, Json::object());
        CHECK(why.find("may not call") != std::string::npos);
    }
    CHECK(host.call("feel.shake", Json::parse(R"({"amount":0.1,"duration":0.1})")).empty());
    e.shutdown();
}

TEST_CASE("timeline: scripts play timelines with the timeline API") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("script.eval",
                    Json::parse(R"j({"code":"const s = timeline.play('assets/timelines/clip.timeline.json', { from: 0.5 }); [s.playing, s.time, timeline.state().length]"})j"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["value"][0] == true);
    CHECK(r.result["value"][1].get<double>() == doctest::Approx(0.5));
    CHECK(r.result["value"][2].get<int>() == 1);
    e.step(2);
    auto seek = c.call("script.eval", Json::parse(R"j({"code":"timeline.seek(1.5).time"})j"));
    REQUIRE_MESSAGE(seek.ok, seek.error.dump());
    CHECK(seek.result["value"].get<double>() == doctest::Approx(1.5));
    auto stop = c.call("script.eval", Json::parse(R"j({"code":"timeline.stop(); timeline.state()[0].playing"})j"));
    REQUIRE_MESSAGE(stop.ok, stop.error.dump());
    CHECK(stop.result["value"] == false);
    auto bad = c.call("script.eval", Json::parse(R"j({"code":"timeline.play('assets/timelines/nope.timeline.json')"})j"));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("nope.timeline.json") != std::string::npos);
    auto wrong = c.call("script.eval", Json::parse(R"j({"code":"timeline.play(3)"})j"));
    REQUIRE_FALSE(wrong.ok);
    auto wrongSeek = c.call("script.eval", Json::parse(R"j({"code":"timeline.seek('now')"})j"));
    REQUIRE_FALSE(wrongSeek.ok);
    e.shutdown();
}
