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
    // the card is a screen-space Text on an entity of its own (a root, not a child of the Timeline entity), drawn like any other
    const Entity timeline = e.world().find_by_id(id);
    CHECK(e.world().children(timeline).empty());
    Entity card = kNullEntity;
    for (Entity c2 : e.world().entities_with(&World::type_of<Text>()))
        if (e.world().alive(c2) && e.world().info(c2).name == "timeline card") card = c2;
    REQUIRE_FALSE(card.is_null());
    CHECK(e.world().parent(card).is_null());
    CHECK(e.world().info(card).scriptSpawned);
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
        CHECK(e.world().get<Transform>(e.world().find_by_id("hero"))->position.x ==
              doctest::Approx(75.0f).epsilon(0.02));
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
    CHECK(
        error_of(e, "timeline.play", R"({"path":"assets/timelines/nope.timeline.json"})").find("nope.timeline.json") !=
        std::string::npos);
    CHECK(error_of(e, "timeline.play", R"({"entity":"hero"})").find("no Timeline component") != std::string::npos);
    CHECK(error_of(e, "timeline.play", R"({"entity":"hreo"})").find("hero") != std::string::npos);  // did you mean
    CHECK(error_of(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json","from":-1})").find("/from") !=
          std::string::npos);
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
    const Json state = call_ok(e, "timeline.state", "{}");
    for (const Json& t : state["timelines"]) CHECK(t["playing"] == false);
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
    auto r = c.call(
        "script.eval",
        Json::parse(
            R"j({"code":"const s = timeline.play('assets/timelines/clip.timeline.json', { from: 0.5 }); [s.playing, s.time, timeline.state().length]"})j"));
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
    auto bad =
        c.call("script.eval", Json::parse(R"j({"code":"timeline.play('assets/timelines/nope.timeline.json')"})j"));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("nope.timeline.json") != std::string::npos);
    auto wrong = c.call("script.eval", Json::parse(R"j({"code":"timeline.play(3)"})j"));
    REQUIRE_FALSE(wrong.ok);
    auto wrongSeek = c.call("script.eval", Json::parse(R"j({"code":"timeline.seek('now')"})j"));
    REQUIRE_FALSE(wrongSeek.ok);
    e.shutdown();
}

namespace {

const char* kSongFile = R"({
  "format": "factoria.song/1", "tempo": 120, "volume": 1.0,
  "mixer": {"master": {"loudness": "off", "limiter": false}},
  "tracks": {"pad": {"instrument": "pad", "patterns": {"a": "(Am@3):1 | (F@3):1"}}},
  "sections": [{"name": "main", "kind": "loop", "play": {"pad": "a"}}]})";

// A card with a background and a song, both lasting 4 s of a 5 s timeline.
const char* kShowClip = R"({
  "format": "factoria.timeline/1", "duration": 5,
  "tracks": [
    {"kind": "card", "name": "titles", "items": [{"at": 0, "duration": 4, "text": "Hello", "fadeIn": 0.5,
       "style": {"size": 0.1, "background": "#ff000080"}}]},
    {"kind": "music", "name": "theme", "items": [{"at": 0, "duration": 4, "music": "assets/music/test.song.json", "volume": 0.7}]}
  ]})";

const char* kDirectorScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "director", "name": "director", "components": { "Transform": { "position": [500, 300], "scale": [3, 3, 3] },
        "Timeline": { "path": "assets/timelines/show.timeline.json", "autoplay": true } } }
  ]})";

Entity find_named(const World& w, const std::string& name) {
    for (Entity e : w.entities_with(&World::type_of<EntityInfo>()))
        if (w.alive(e) && w.info(e).name == name) return e;
    return kNullEntity;
}

Json eval_js(Engine& e, const std::string& code) {
    auto r = e.commands().call("script.eval", Json::object({{"code", code}}));
    REQUIRE_MESSAGE(r.ok, code << ": " << r.error.dump());
    return r.result["value"];
}

}  // namespace

TEST_CASE("timeline cards: a style background is a Panel one layer below the text, sized from it, with the card's "
          "opacity; the overlay is roots") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("assets/music/test.song.json", kSongFile);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(16);  // 0.25 s into the 0.5 s fade in: the card is half opaque
    const Entity card = find_named(e.world(), "timeline card");
    const Entity box = find_named(e.world(), "timeline card box");
    REQUIRE_FALSE(card.is_null());
    REQUIRE_FALSE(box.is_null());
    const Text* t = e.world().get<Text>(card);
    const Panel* pn = e.world().get<Panel>(box);
    REQUIRE(t);
    REQUIRE(pn);
    CHECK(pn->layer == t->layer - 1);
    // the colour of the style, with its alpha (0.5) times the opacity of the card (about half)
    CHECK(pn->color.r == doctest::Approx(1.0f).epsilon(0.01));
    CHECK(pn->color.a > 0.15f);
    CHECK(pn->color.a < 0.35f);
    // the size is the measured text plus a margin of 0.4 and 0.2 font sizes
    CHECK(pn->size.x > 0.8f * t->fontSize);
    CHECK(pn->size.y >= 1.2f * t->fontSize * 0.99f);
    CHECK(pn->anchor.x == doctest::Approx(0.5f));
    // the overlay does not belong to the Timeline entity: roots, so its moved and scaled transform changes nothing
    CHECK(e.world().parent(card).is_null());
    CHECK(e.world().parent(box).is_null());
    CHECK(e.world().info(box).scriptSpawned);
    CHECK(e.world().get<Transform>(card)->position.x == doctest::Approx(0.0f));
    CHECK(e.world().get<Transform>(card)->scale.x == doctest::Approx(1.0f));
    e.step(60);  // fully in
    CHECK(e.world().get<Panel>(find_named(e.world(), "timeline card box"))->color.a ==
          doctest::Approx(0.5f).epsilon(0.02));
    e.shutdown();
}

TEST_CASE("timeline cards: the background is measured and padded at the text size and the interface scale the text is "
          "drawn at") {
    // The panel is in UI units: at ui.scale 2 the text is laid out in the same UI units (drawn twice as big), so the panel stays the
    // size it has at ui.scale 1; at text size 2 the text and its margin (0.4 / 0.2 of the font size as drawn) are twice as big.
    struct Size {
        Vec2 panel, text;
        float fontSize;
    };
    const auto run = [](float uiScale, float textScale) {
        TempProject p(kDirectorScene);
        p.put("assets/timelines/show.timeline.json", kShowClip);
        p.put("assets/music/test.song.json", kSongFile);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        e.set_ui_scale(uiScale);
        e.set_text_scale(textScale);
        e.step(16);
        const Entity card = find_named(e.world(), "timeline card");
        const Entity box = find_named(e.world(), "timeline card box");
        REQUIRE_FALSE(card.is_null());
        REQUIRE_FALSE(box.is_null());
        const Text* t = e.world().get<Text>(card);
        const Panel* pn = e.world().get<Panel>(box);
        REQUIRE(t);
        REQUIRE(pn);
        Size s{pn->size, e.text_measurer()->measure_text(*t), t->fontSize};
        e.shutdown();
        return s;
    };
    const Size base = run(1.0f, 1.0f);
    const Size ui2 = run(2.0f, 1.0f);
    const Size big = run(1.0f, 2.0f);
    // the panel is the measured text plus the margin, at every scale
    CHECK(base.panel.x == doctest::Approx(base.text.x + 0.8f * base.fontSize).epsilon(0.001));
    CHECK(base.panel.y == doctest::Approx(base.text.y + 0.4f * base.fontSize).epsilon(0.001));
    CHECK(ui2.panel.x == doctest::Approx(ui2.text.x + 0.8f * ui2.fontSize).epsilon(0.001));
    // text size 2: the text is twice as big and so is the margin (0.4 and 0.2 of the font size as drawn, not of `fontSize`)
    CHECK(big.panel.x - 1.6f * big.fontSize ==
          doctest::Approx(2.0f * (base.panel.x - 0.8f * base.fontSize)).epsilon(0.05));
    CHECK(big.panel.y - 0.8f * big.fontSize ==
          doctest::Approx(2.0f * (base.panel.y - 0.4f * base.fontSize)).epsilon(0.05));
    // ui.scale does not change the size in UI units (the glyphs are rasterized finer, a few per cent at most)
    CHECK(ui2.panel.x == doctest::Approx(base.panel.x).epsilon(0.1));
    CHECK(ui2.panel.y == doctest::Approx(base.panel.y).epsilon(0.1));
}

TEST_CASE("timeline: the ended event reaches a script, end to end") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    eval_js(e, "globalThis.endedCount = 0; globalThis.endedPath = ''; "
               "world.on('timeline.ended', (d) => { endedCount++; endedPath = d.path; })");
    call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json"})");
    e.step(60);
    CHECK(eval_js(e, "endedCount").get<int>() == 0);
    e.step(80);
    CHECK(eval_js(e, "endedCount").get<int>() == 1);
    CHECK(eval_js(e, "endedPath").get<std::string>() == "assets/timelines/clip.timeline.json");
    e.step(30);
    CHECK(eval_js(e, "endedCount").get<int>() == 1);  // once
    e.shutdown();
}

TEST_CASE("timeline.play: a failure leaves no entity behind and keeps the path of the Timeline it was asked to play") {
    TempProject p;
    p.put("assets/timelines/bad.timeline.json", R"({"format":"factoria.timeline/1","duration":4,"tracks":[
        {"kind":"command","items":[{"at":1,"command":"audio.bake"}]}]})");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const std::size_t before = e.world().entity_count();
    CHECK_FALSE(error_of(e, "timeline.play", R"({"path":"assets/timelines/bad.timeline.json"})").empty());
    e.step(1);
    CHECK(e.world().entity_count() == before);
    CHECK(call_ok(e, "timeline.state", "{}")["count"] == 0);
    CHECK(
        error_of(e, "timeline.play", R"({"path":"assets/timelines/nope.timeline.json"})").find("nope.timeline.json") !=
        std::string::npos);
    e.step(1);
    CHECK(call_ok(e, "timeline.state", "{}")["count"] == 0);
    // a Timeline that exists keeps what it played when the new path is bad
    const Json ok = call_ok(e, "timeline.play", R"({"path":"assets/timelines/clip.timeline.json"})");
    const std::string id = ok["id"];
    const std::string bad = R"({"entity":")" + id + R"(","path":"assets/timelines/bad.timeline.json"})";
    CHECK_FALSE(error_of(e, "timeline.play", bad.c_str()).empty());
    CHECK(e.world().get<Timeline>(e.world().find_by_id(id))->path == "assets/timelines/clip.timeline.json");
    const std::string gone = R"({"entity":")" + id + R"(","path":"assets/timelines/nope.timeline.json"})";
    CHECK_FALSE(error_of(e, "timeline.play", gone.c_str()).empty());
    CHECK(e.world().get<Timeline>(e.world().find_by_id(id))->path == "assets/timelines/clip.timeline.json");
    CHECK(call_ok(e, "timeline.state", "{}")["timelines"][0]["playing"] == true);
    e.shutdown();
}

TEST_CASE("timeline: a scene reload with a card and music active leaves nothing behind, and the song plays again") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("assets/music/test.song.json", kSongFile);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(20);
    CHECK(count_named(e.world(), "timeline card") == 1);
    CHECK(count_named(e.world(), "timeline music") == 1);
    call_ok(e, "scene.reload", "{}");
    e.step(1);
    // the new scene starts its own timeline (autoplay): one card, one song player, not two
    e.step(20);
    CHECK(count_named(e.world(), "timeline card") == 1);
    CHECK(count_named(e.world(), "timeline music") == 1);
    CHECK(count_named(e.world(), "timeline card box") == 1);
    const Entity music = find_named(e.world(), "timeline music");
    REQUIRE_FALSE(music.is_null());
    CHECK(e.world().get<MusicPlayer>(music)->song == "assets/music/test.song.json");
    // a scene without the Timeline: no overlay, no music
    p.put("scenes/empty.scene.json",
          R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}}]})");
    call_ok(e, "scene.load", R"({"path":"scenes/empty.scene.json"})");
    e.step(5);
    CHECK(count_named(e.world(), "timeline card") == 0);
    CHECK(count_named(e.world(), "timeline card box") == 0);
    CHECK(count_named(e.world(), "timeline music") == 0);
    e.shutdown();
}

TEST_CASE("timeline: destroying the Timeline entity takes its overlay and music with it") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("assets/music/test.song.json", kSongFile);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(20);
    REQUIRE(count_named(e.world(), "timeline card") == 1);
    REQUIRE(count_named(e.world(), "timeline music") == 1);
    e.world().destroy(e.world().find_by_id("director"));
    e.step(3);
    CHECK(count_named(e.world(), "timeline card") == 0);
    CHECK(count_named(e.world(), "timeline card box") == 0);
    CHECK(count_named(e.world(), "timeline music") == 0);
    e.shutdown();
}

TEST_CASE("timeline.play on a Timeline that already has an overlay: the new run replaces it, one card and one box") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("assets/music/test.song.json", kSongFile);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(30);
    REQUIRE(count_named(e.world(), "timeline card") == 1);
    call_ok(e, "timeline.play", R"({"entity":"director","from":0})");
    e.step(30);
    CHECK(count_named(e.world(), "timeline card") == 1);
    CHECK(count_named(e.world(), "timeline card box") == 1);
    CHECK(count_named(e.world(), "timeline music") == 1);
    // a second play on the same entity into a timeline with no card: the old card goes
    p.put("assets/timelines/empty.timeline.json", R"({"format":"factoria.timeline/1","duration":3,"tracks":[]})");
    call_ok(e, "timeline.play", R"({"entity":"director","path":"assets/timelines/empty.timeline.json"})");
    e.step(3);
    CHECK(count_named(e.world(), "timeline card") == 0);
    CHECK(count_named(e.world(), "timeline card box") == 0);
    CHECK(count_named(e.world(), "timeline music") == 0);
    e.shutdown();
}

namespace {
// The music_state entry of the song the timeline plays (null when no player has it).
Json song_player(Engine& e) {
    auto r = e.commands().call("audio.music_state", Json::object());
    if (!r.ok) return Json(nullptr);
    for (const Json& pl : r.result["players"])
        if (pl.value("song", std::string()).find("test.song.json") != std::string::npos) return pl;
    return Json(nullptr);
}
}  // namespace

TEST_CASE("timeline: a play from and a seek into a song music item start the song at that position") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("assets/music/test.song.json", kSongFile);
    p.put("scenes/quiet.scene.json",
          R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}}]})");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    call_ok(e, "scene.load", R"({"path":"scenes/quiet.scene.json"})");
    e.step(2);
    call_ok(e, "timeline.play", R"({"path":"assets/timelines/show.timeline.json","from":2.5})");
    e.step(3);
    Json pl = song_player(e);
    REQUIRE_FALSE(pl.is_null());
    CHECK(pl["playing"] == true);
    // 2.5 s into a 120 BPM song is bar 2 (2 s a bar) and not the start of the song.
    CHECK(pl["positionSeconds"].get<double>() >= 2.5);
    CHECK(pl["positionSeconds"].get<double>() < 3.5);
    CHECK(pl["bar"].get<int>() >= 1);
    // A seek back to 0.5 s starts it again from there.
    call_ok(e, "timeline.seek", R"({"t":0.5})");
    e.step(3);
    pl = song_player(e);
    REQUIRE_FALSE(pl.is_null());
    CHECK(pl["positionSeconds"].get<double>() >= 0.5);
    CHECK(pl["positionSeconds"].get<double>() < 1.5);
    e.shutdown();
}

TEST_CASE("timeline: a song that is missing when the music item starts is tried again by the next step, not given up") {
    TempProject p(kDirectorScene);
    p.put("assets/timelines/show.timeline.json", kShowClip);
    p.put("scenes/quiet.scene.json",
          R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}}]})");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    call_ok(e, "scene.load", R"({"path":"scenes/quiet.scene.json"})");
    e.step(2);
    call_ok(e, "timeline.play", R"({"path":"assets/timelines/show.timeline.json"})");
    e.step(5);
    const Json none = song_player(e);
    CHECK((none.is_null() || none["playing"] == false));  // no song file: nothing plays, and the run goes on
    CHECK(call_ok(e, "timeline.state", "{}")["timelines"][0]["playing"] == true);
    p.put("assets/music/test.song.json", kSongFile);  // the file arrives: the next steps start it
    e.step(5);
    const Json now = song_player(e);
    REQUIRE_FALSE(now.is_null());
    CHECK(now["playing"] == true);
    e.shutdown();
}
