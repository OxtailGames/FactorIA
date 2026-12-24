// The sound of the weather through the whole engine: a Weather's beds loop on the mixer, fade out when it is disabled, and a flash
// is answered with thunder (fa/runtime/weather_audio.h).
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/snapshot.h"
#include "fa/runtime/weather_audio.h"
#include "fa/scene/weather.h"
#include "script_arena_env.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name, bool withWeather = true) {
        dir = fs::make_temp_dir("fa_weather_audio_" + name).value();
        write("factoria.json", R"({
  "format": "factoria.project/1",
  "name": "Weather Audio Test",
  "id": "com.example.weatheraudio",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})");
        // A state with a bed, thunder and 120 flashes a minute (about two a second, 0.25 to 0.75 s apart).
        write(
            "weather/thunder.weather.json",
            R"({"precipitation":1,"lightning":120,"ambience":"assets/sfx/rain.wav","thunder":["assets/sfx/thunder.wav"]})");
        const std::string state = (dir / "weather/thunder.weather.json").generic_string();
        std::string scene =
            R"({ "format": "factoria.scene/1", "entities": [ { "id": "cam", "components": { "Camera": {} } })";
        if (withWeather)
            scene +=
                R"(, { "id": "sky", "components": { "Weather": { "state": ")" + state + R"(", "transition": 0 } } })";
        scene += " ] }";
        write("scenes/main.scene.json", scene);
        std::string b;
        const std::uint32_t n = 22050;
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
        write("assets/sfx/rain.wav", b);
        write("assets/sfx/thunder.wav", b);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        return c;
    }
};

int loops_of(Engine& e, const std::string& clip, const std::string& bus = "") {
    int n = 0;
    const Json v = e.audio().active_voices();
    for (const Json& voice : v)
        if (voice.value("loop", false) && voice.value("path", std::string()) == clip &&
            (bus.empty() || voice.value("bus", std::string()) == bus))
            ++n;
    return n;
}

int thunder_plays(Engine& e) {
    int n = 0;
    for (const AudioEvent& ev : e.audio().play_log())
        if (ev.kind == "play" && ev.path == "assets/sfx/thunder.wav" && !ev.loop) ++n;
    return n;
}

}  // namespace

TEST_CASE("weather audio: the bed loops on the bus, thunder follows the flashes, and a disabled Weather goes quiet") {
    TempProject p("bed");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav", "sfx") == 1);
    e.step(300);                                     // five seconds: about ten flashes
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);  // one voice, however many steps
    CHECK(thunder_plays(e) >= 4);
    CHECK(thunder_plays(e) <= 14);
    e.world().each<Weather>([](Entity, Weather& w) { w.enabled = false; });
    e.step(150);  // a second to fade out, then it stops
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 0);
    const int after = thunder_plays(e);
    e.step(300);
    CHECK(thunder_plays(e) == after);
    e.shutdown();
}

TEST_CASE("weather audio: the Weather's own bus, ambience off and the volume") {
    TempProject p("opts");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.world().each<Weather>([](Entity, Weather& w) { w.ambience = false; });
    e.step(300);
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 0);
    CHECK(thunder_plays(e) == 0);
    e.world().each<Weather>([](Entity, Weather& w) {
        w.ambience = true;
        w.ambienceBus = "music";
    });
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav", "music") == 1);
    e.shutdown();
}

TEST_CASE("weather audio: a scene with no Weather plays nothing") {
    TempProject p("none", false);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(300);
    CHECK(e.audio().play_log().empty());
    e.shutdown();
}

TEST_CASE("weather audio: a lightning event a script sent with fields of other types is answered without throwing") {
    TempProject p("script_event");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    World& world = e.world();
    const Entity sky = world.find_by_id("sky");
    REQUIRE(world.alive(sky));
    auto& events = world.events().game;
    const std::size_t from = events.size();
    events.push_back(GameEvent{"weather.lightning", Json::array({1, 2}), sky});
    events.push_back(
        GameEvent{"weather.lightning", Json{{"strength", "loud"}, {"distance", nullptr}, {"state", 3}}, sky});
    const std::string state = world.get<Weather>(sky)->state;
    events.push_back(GameEvent{"weather.lightning",
                               Json{{"strength", 0.5}, {"distance", 0.25}, {"pick", 0.0}, {"state", state}}, sky});
    WeatherAudio bridge;
    CHECK_NOTHROW(bridge.play_thunder(world, e.audio(), from));
    // The first two name no state (so no document and no clip); the well-formed one plays the document's thunder.
    CHECK(thunder_plays(e) == 1);
    e.shutdown();
}

TEST_CASE("weather audio: a bed whose voice was stopped from outside starts again every few seconds, not at once") {
    TempProject p("retry");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    REQUIRE(loops_of(e, "assets/sfx/rain.wav") == 1);
    e.audio().stop_all();  // what a script's audio.stop_all does
    e.step(120);           // two seconds
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 0);
    e.step(240);  // six seconds after the stop: asked again (5 s of real step time, unscaled)
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);  // one voice, not a second one
    e.shutdown();
}

TEST_CASE("weather audio: a changed ambienceBus restarts the bed on the new bus") {
    TempProject p("bus");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    REQUIRE(loops_of(e, "assets/sfx/rain.wav", "sfx") == 1);
    e.world().each<Weather>([](Entity, Weather& w) { w.ambienceBus = "music"; });
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav", "music") == 1);
    CHECK(loops_of(e, "assets/sfx/rain.wav", "sfx") == 0);
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);
    e.shutdown();
}

TEST_CASE("weather audio: a bed that is no longer wanted stops also at time.scale 0") {
    TempProject p("scale0");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(30);
    REQUIRE(loops_of(e, "assets/sfx/rain.wav") == 1);
    REQUIRE(e.scripts().eval("game.paused = true").ok());
    e.world().each<Weather>([](Entity, Weather& w) { w.enabled = false; });
    e.step(150);  // the mixer fades in real time: the voice is closed after about a second
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 0);
    e.shutdown();
}

TEST_CASE("weather audio: the thunder follows the Weather's strength at the camera, like its beds") {
    TempProject p("regional");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    World& world = e.world();
    const Entity sky = world.find_by_id("sky");
    REQUIRE(world.alive(sky));
    const std::string state = world.get<Weather>(sky)->state;
    WeatherAudio bridge;
    auto thunder_volume = [&](float strength) {
        world.get<Weather>(sky)->rt.strength = strength;  // what update_weather leaves for the step
        auto& events = world.events().game;
        const std::size_t from = events.size();
        events.push_back(GameEvent{"weather.lightning",
                                   Json{{"strength", 1.0}, {"distance", 0.0}, {"pick", 0.0}, {"state", state}}, sky});
        e.audio().clear_play_log();
        bridge.play_thunder(world, e.audio(), from);
        float volume = -1.0f;
        for (const AudioEvent& ev : e.audio().play_log())
            if (ev.kind == "play" && ev.path == "assets/sfx/thunder.wav") volume = ev.volume;
        return volume;
    };
    CHECK(thunder_volume(1.0f) == doctest::Approx(1.0f));
    CHECK(thunder_volume(0.25f) == doctest::Approx(0.25f));
    CHECK(thunder_volume(0.0f) == doctest::Approx(0.0f));
    e.shutdown();
}

TEST_CASE("weather audio: a restore neither doubles the bed nor takes it for a sound of the game's") {
    const ScriptArenaOn arena;
    TempProject p("restore");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const auto enable = [&e](bool on) { e.world().each<Weather>([on](Entity, Weather& w) { w.enabled = on; }); };
    e.step(90);
    EngineSnapshot snap;
    REQUIRE(e.capture(snap).ok());
    // The bed that played at the capture is gone, and nothing owns it: it must not come back on its own.
    enable(false);
    e.step(150);
    REQUIRE(loops_of(e, "assets/sfx/rain.wav") == 0);
    REQUIRE(e.restore(snap).ok());
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);
    // And with another bed playing in its place.
    enable(false);
    e.step(150);
    enable(true);
    e.step(90);
    REQUIRE(loops_of(e, "assets/sfx/rain.wav") == 1);
    REQUIRE(e.restore(snap).ok());
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);
    e.step(30);
    CHECK(loops_of(e, "assets/sfx/rain.wav") == 1);
    e.shutdown();
}
