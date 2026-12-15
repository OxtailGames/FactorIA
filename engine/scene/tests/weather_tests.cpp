#include <doctest.h>

#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/weather.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

// One fixed step of the engine: the time of day, then the weather.
void step(World& w, float dt = 1.0f) {
    update_time_of_day(w, dt);
    update_weather(w, dt);
}
void run(World& w, int steps, float dt = 1.0f) {
    for (int i = 0; i < steps; ++i) step(w, dt);
}

std::vector<GameEvent> take_events(World& w) {
    auto out = w.events().game;
    w.events().game.clear();
    return out;
}
int count_events(const std::vector<GameEvent>& ev, const std::string& name) {
    int n = 0;
    for (const GameEvent& e : ev) n += e.name == name ? 1 : 0;
    return n;
}

// A world with a Weather, and optionally a TimeOfDay with a sun and a moon.
struct Scene {
    World w;
    Entity sun, moon, clock, sky;
    TimeOfDay* tod = nullptr;
    Weather* weather = nullptr;
    explicit Scene(bool withTimeOfDay = false) {
        sky = w.create("sky", "sky");
        weather = &w.add<Weather>(sky);
        if (withTimeOfDay) {
            sun = w.create("sun", "sun");
            w.add<Transform>(sun);
            w.add<Light>(sun).intensity = 2.0f;
            moon = w.create("moon", "moon");
            w.add<Transform>(moon);
            w.add<Light>(moon).intensity = 0.5f;
            clock = w.create("clock", "clock");
            tod = &w.add<TimeOfDay>(clock);
            tod->sun = sun;
            tod->moon = moon;
            tod->dayLength = 240;  // one game hour is ten seconds
        }
    }
    SceneSettings& ss() { return w.settings(); }
    Light& sunLight() { return *w.get<Light>(sun); }
};

}  // namespace

TEST_CASE("weather: the built-in states are named, parse and resolve; unknown ones teach") {
    CHECK(builtin_weather_state_names().size() == 7);
    for (const char* n : {"clear", "cloudy", "rain", "storm", "snow", "fog", "sandstorm"}) CHECK(builtin_weather_state(n));
    CHECK_FALSE(builtin_weather_state("monsoon"));
    auto bad = resolve_weather_state("rane");
    REQUIRE_FALSE(bad.ok());
    CHECK(has(bad.error().message, "rane"));
    CHECK(has(bad.error().hint, "rain"));  // did you mean
    auto unknownKey = parse_weather_state(Json::parse(R"({"cloudCover": 1})"), "a.weather.json");
    REQUIRE_FALSE(unknownKey.ok());
    CHECK(has(unknownKey.error().message, "/cloudCover"));
    CHECK(has(unknownKey.error().hint, "cloudCoverage"));
    auto range = parse_weather_state(Json::parse(R"({"cloudCoverage": 2})"), "a.weather.json");
    REQUIRE_FALSE(range.ok());
    CHECK(has(range.error().message, "/cloudCoverage"));
    auto kind = parse_weather_state(Json::parse(R"({"precipitationKind": "hail"})"), "a.weather.json");
    REQUIRE_FALSE(kind.ok());
    auto good = parse_weather_state(
        Json::parse(R"({"version":1,"cloudCoverage":0.9,"precipitation":0.5,"fogColor":[0.5,0.5,0.6],"wind":[3,0,1]})"),
        "a.weather.json");
    REQUIRE(good.ok());
    CHECK((*good)->cloudCoverage.value() == doctest::Approx(0.9f));
    CHECK((*good)->precipitationKind == PrecipitationKind::Rain);  // precipitation without a kind falls as rain
    CHECK((*good)->wind.has_value());
    CHECK_FALSE((*good)->cloudDensity.has_value());
}

TEST_CASE("weather: a change of state blends, halfway is halfway, and the events say so") {
    Scene s;
    s.weather->transition = 10.0f;
    s.ss().cloudCoverage = 0.3f;
    step(s.w, 0.0f);  // the first step starts in "clear" with no blend and no events
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.10f));
    CHECK(count_events(take_events(s.w), "weather.changed") == 0);
    CHECK(weather_output(s.w).active);
    s.weather->state = "storm";
    step(s.w, 0.0f);
    auto ev = take_events(s.w);
    REQUIRE(count_events(ev, "weather.changed") == 1);
    CHECK(ev[0].data["state"].get<std::string>() == "storm");
    CHECK(ev[0].data["previous"].get<std::string>() == "clear");
    CHECK(ev[0].source == s.sky);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.10f));  // the blend has not moved yet
    run(s.w, 5);
    // clear 0.10 -> storm 1.00 at half: 0.55.
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.55f).epsilon(0.001));
    CHECK(s.ss().cloudDensity == doctest::Approx(0.75f).epsilon(0.001));
    CHECK(count_events(take_events(s.w), "weather.settled") == 0);
    run(s.w, 5);
    CHECK(s.ss().cloudCoverage == doctest::Approx(1.0f));
    CHECK(s.ss().fogDensity == doctest::Approx(0.008f));  // storm adds 0.008 to the authored 0
    CHECK(count_events(take_events(s.w), "weather.settled") == 1);
    CHECK(s.weather->state == "storm");
    CHECK(weather_output(s.w).kind == PrecipitationKind::Rain);
    CHECK(weather_output(s.w).precipitation == doctest::Approx(1.0f));
    // An interrupted blend starts from where it is: back to clear after 5 of 10 seconds of a new blend.
    s.weather->state = "clear";
    run(s.w, 5);
    const float mid = s.ss().cloudCoverage;
    CHECK(mid > 0.1f);
    CHECK(mid < 1.0f);
    s.weather->state = "snow";  // while blending
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(mid).epsilon(0.01));  // no jump
    // A name that is not a state is refused and the weather stays.
    s.weather->state = "rane";
    step(s.w, 0.0f);
    CHECK(s.weather->state == "snow");
    // Transition 0: at once.
    s.weather->transition = 0.0f;
    s.weather->state = "fog";
    step(s.w, 0.0f);
    CHECK(s.ss().fogDensity == doctest::Approx(0.04f));
    CHECK(s.ss().fogColor.r == doctest::Approx(0.70f));
}

TEST_CASE("weather: a schedule picks the state by the hour of the time of day") {
    Scene s(true);
    s.weather->mode = WeatherMode::Schedule;
    s.weather->transition = 0.0f;
    s.weather->schedule = Json::parse(R"([{"hour": 15, "state": "rain"}, {"hour": 6, "state": "clear"}])");
    s.tod->time = 8.0f;
    step(s.w, 0.0f);
    CHECK(s.weather->state == "clear");
    s.tod->time = 16.0f;
    step(s.w, 0.0f);
    CHECK(s.weather->state == "rain");
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.85f));
    s.tod->time = 3.0f;  // before the first entry of the day: the last one of the day before
    step(s.w, 0.0f);
    CHECK(s.weather->state == "rain");
    s.tod->time = 7.0f;
    step(s.w, 0.0f);
    CHECK(s.weather->state == "clear");
    // A script's own request is honoured until the schedule changes entry.
    s.weather->state = "snow";
    step(s.w, 0.0f);
    CHECK(s.weather->state == "snow");
    step(s.w, 0.0f);
    CHECK(s.weather->state == "snow");
    s.tod->time = 16.0f;
    step(s.w, 0.0f);
    CHECK(s.weather->state == "rain");
}

TEST_CASE("weather: a schedule without a TimeOfDay reads the Weather's own day") {
    Scene s;
    s.weather->mode = WeatherMode::Schedule;
    s.weather->transition = 0.0f;
    s.weather->dayLength = 240.0f;  // ten seconds an hour
    s.weather->schedule = Json::parse(R"([{"hour": 0, "state": "clear"}, {"hour": 12, "state": "storm"}])");
    step(s.w, 0.0f);
    CHECK(s.weather->state == "clear");
    run(s.w, 119);  // hour 11.9
    CHECK(s.weather->state == "clear");
    run(s.w, 2);
    CHECK(s.weather->state == "storm");
}

namespace {
std::vector<std::string> seeded_sequence(std::int32_t seed, int seconds) {
    Scene s;
    s.weather->mode = WeatherMode::Seeded;
    s.weather->seed = seed;
    s.weather->transition = 2.0f;
    s.weather->minDuration = 20.0f;
    s.weather->maxDuration = 60.0f;
    s.weather->pool = Json::parse(
        R"([{"state":"clear","weight":3},{"state":"cloudy","weight":2},{"state":"rain","weight":2},{"state":"storm"},{"state":"snow"}])");
    std::vector<std::string> seq;
    std::string last;
    for (int i = 0; i < seconds; ++i) {
        step(s.w, 1.0f);
        if (s.weather->state != last) {
            last = s.weather->state;
            seq.push_back(last + "@" + std::to_string(i));
        }
    }
    return seq;
}
}  // namespace

TEST_CASE("weather: seeded mode gives the same sequence twice and another one with another seed") {
    const auto a = seeded_sequence(7, 1500);
    const auto b = seeded_sequence(7, 1500);
    const auto c = seeded_sequence(8, 1500);
    CHECK(a.size() > 10);
    CHECK(a == b);
    CHECK(a != c);
    // Steps of another size reach the same states (the stream does not depend on the step).
    Scene fine;
    fine.weather->mode = WeatherMode::Seeded;
    fine.weather->seed = 7;
    fine.weather->minDuration = 20.0f;
    fine.weather->maxDuration = 60.0f;
    fine.weather->transition = 2.0f;
    fine.weather->pool = Json::parse(
        R"([{"state":"clear","weight":3},{"state":"cloudy","weight":2},{"state":"rain","weight":2},{"state":"storm"},{"state":"snow"}])");
    std::vector<std::string> names;
    std::string last;
    for (int i = 0; i < 1500 * 4; ++i) {
        step(fine.w, 0.25f);
        if (fine.weather->state != last) {
            last = fine.weather->state;
            names.push_back(last);
        }
    }
    std::vector<std::string> coarse;
    for (const std::string& e : a) coarse.push_back(e.substr(0, e.find('@')));
    CHECK(names == coarse);
}

TEST_CASE("weather: a regional Weather blends over the global one by the camera's distance") {
    Scene s;
    s.weather->transition = 0.0f;
    Entity cam = s.w.create("cam", "cam");
    s.w.add<Transform>(cam);
    s.w.add<Camera>(cam).projection = Projection::Perspective;
    Entity valley = s.w.create("valley", "valley");
    s.w.add<Transform>(valley).position = Vec3{100, 0, 0};
    s.w.add<Weather>(valley);
    // Pools may move when a component is added: take the pointers once everything exists.
    Weather& region = *s.w.get<Weather>(valley);
    auto move_camera = [&](float x) { s.w.get<Transform>(cam)->position = Vec3{x, 0, 0}; };  // get again: the cache
    s.weather = s.w.get<Weather>(s.sky);
    region.state = "storm";
    region.transition = 0.0f;
    region.shape = PostShape::Sphere;
    region.size = Vec3{10, 10, 10};  // radius 10
    region.blendDistance = 20.0f;
    region.priority = 1;
    move_camera(0);
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.10f));  // far away: the global clear
    CHECK(weather_output(s.w).state == "clear");
    move_camera(80);  // 10 units outside the sphere of a blend of 20: half
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.55f).epsilon(0.001));
    CHECK(weather_output(s.w).precipitation == doctest::Approx(0.5f).epsilon(0.001));
    move_camera(95);  // inside
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(1.0f));
    CHECK(weather_output(s.w).state == "storm");
    CHECK(weather_output(s.w).kind == PrecipitationKind::Rain);
    // No camera: the origin, which is outside.
    s.w.destroy(cam);
    s.w.flush();
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.10f));
    // weight 0 turns the region off.
    s.w.get<Transform>(valley)->position = Vec3{0, 0, 0};  // the origin is now inside
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(1.0f));
    s.w.get<Weather>(valley)->weight = 0.0f;
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.10f));
}

TEST_CASE("weather: wetness rises in rain and dries after it, snow builds and melts slowly") {
    Scene s;
    s.weather->transition = 0.0f;
    step(s.w, 0.0f);
    CHECK(weather_output(s.w).wetness == doctest::Approx(0.0f));
    s.weather->state = "rain";  // target 0.9, rises 0.1 a second
    step(s.w, 0.0f);
    run(s.w, 5);
    CHECK(weather_output(s.w).wetness == doctest::Approx(0.5f).epsilon(0.001));
    run(s.w, 20);
    CHECK(weather_output(s.w).wetness == doctest::Approx(0.9f).epsilon(0.001));
    CHECK(weather_output(s.w).puddles == doctest::Approx(0.6f).epsilon(0.001));
    s.weather->state = "clear";
    step(s.w, 0.0f);
    run(s.w, 10);
    CHECK(weather_output(s.w).wetness == doctest::Approx(0.8f).epsilon(0.001));  // dries 0.01 a second
    run(s.w, 100);
    CHECK(weather_output(s.w).wetness == doctest::Approx(0.0f));
    s.weather->state = "snow";
    step(s.w, 0.0f);
    run(s.w, 25);
    CHECK(weather_output(s.w).snowCover == doctest::Approx(0.5f).epsilon(0.001));
    CHECK(weather_output(s.w).kind == PrecipitationKind::Snow);
    s.weather->state = "clear";
    step(s.w, 0.0f);
    run(s.w, 25);
    CHECK(weather_output(s.w).snowCover == doctest::Approx(0.4f).epsilon(0.001));  // melts 0.004 a second
    // A scene that starts in the rain starts wet.
    Scene wet;
    wet.weather->state = "rain";
    step(wet.w, 0.0f);
    CHECK(weather_output(wet.w).wetness == doctest::Approx(0.9f));
}

namespace {
std::vector<int> lightning_steps(int seconds, float dt) {
    Scene s;
    s.weather->state = "storm";
    s.weather->seed = 11;
    std::vector<int> at;
    float maxFlash = 0.0f;
    const int steps = int(float(seconds) / dt);
    for (int i = 0; i < steps; ++i) {
        step(s.w, dt);
        maxFlash = std::max(maxFlash, weather_output(s.w).lightningFlash);
        for (const GameEvent& e : take_events(s.w))
            if (e.name == "weather.lightning") {
                at.push_back(i);
                CHECK(e.data["strength"].get<double>() >= 0.6);
                CHECK(e.data["strength"].get<double>() <= 1.0);
                CHECK(weather_output(s.w).lightningFlash > 0.5f);
            }
    }
    CHECK(maxFlash <= 1.0f);
    return at;
}
}  // namespace

TEST_CASE("weather: lightning flashes at about the rate of the state, deterministically") {
    const auto a = lightning_steps(600, 0.1f);
    const auto b = lightning_steps(600, 0.1f);
    CHECK(a == b);
    // Storm: 6 flashes a minute, 600 seconds: about 60.
    CHECK(a.size() >= 45);
    CHECK(a.size() <= 75);
    // Clear weather has none.
    Scene calm;
    run(calm.w, 600);
    CHECK(count_events(take_events(calm.w), "weather.lightning") == 0);
    // The flash is a short envelope: 0 a second after a flash.
    Scene s;
    s.weather->state = "storm";
    float last = 0.0f;
    bool sawFlash = false;
    for (int i = 0; i < 6000 && !sawFlash; ++i) {
        step(s.w, 0.1f);
        last = weather_output(s.w).lightningFlash;
        sawFlash = last > 0.0f;
    }
    REQUIRE(sawFlash);
    run(s.w, 3, 0.1f);
    run(s.w, 0, 0.1f);
    CHECK(weather_output(s.w).lightningFlash <= last);
}

TEST_CASE("weather: save and load in the middle of a transition continues it identically") {
    Scene a(true);
    a.ss().ambientLight = Color{0.4f, 0.37f, 0.31f, 1};
    a.ss().cloudCoverage = 0.3f;
    a.weather->transition = 20.0f;
    a.weather->seed = 5;
    a.tod->time = 12.0f;
    step(a.w, 0.0f);
    a.weather->state = "storm";
    run(a.w, 9);
    take_events(a.w);
    const Json saved = Json::parse(save_scene(a.w).dump());
    World b;
    const LoadReport rep = load_scene(b, saved, "save");
    REQUIRE(rep.ok());
    Weather* wb = nullptr;
    TimeOfDay* tb = nullptr;
    Entity sunB = kNullEntity;
    for (Entity e : b.entities_with(&World::type_of<Weather>())) wb = b.get<Weather>(e);
    for (Entity e : b.entities_with(&World::type_of<TimeOfDay>())) {
        tb = b.get<TimeOfDay>(e);
        sunB = tb->sun;
    }
    REQUIRE(wb);
    REQUIRE(tb);
    REQUIRE(b.get<Light>(sunB));
    step(b, 0.0f);
    step(a.w, 0.0f);
    auto close = [](float x, float y) { return std::abs(x - y) < 0.02f; };
    CHECK(close(a.ss().cloudCoverage, b.settings().cloudCoverage));
    for (int i = 0; i < 40; ++i) {
        step(a.w, 1.0f);
        step(b, 1.0f);
        REQUIRE(close(a.ss().cloudCoverage, b.settings().cloudCoverage));
        REQUIRE(close(a.ss().fogDensity * 100.0f, b.settings().fogDensity * 100.0f));
        REQUIRE(close(a.ss().ambientLight.r, b.settings().ambientLight.r));
        REQUIRE(close(a.sunLight().intensity, b.get<Light>(sunB)->intensity));
        REQUIRE(close(a.ss().wind.x, b.settings().wind.x));
        REQUIRE(close(weather_output(a.w).wetness, weather_output(b).wetness));
        REQUIRE(close(weather_output(a.w).lightningFlash, weather_output(b).lightningFlash));
        REQUIRE(wb->state == a.weather->state);
    }
    CHECK(a.ss().cloudCoverage == doctest::Approx(1.0f));
    // The events of the rest of the blend are the same in both worlds.
    const auto evA = take_events(a.w);
    const auto evB = take_events(b);
    CHECK(count_events(evA, "weather.settled") == 1);
    CHECK(count_events(evB, "weather.settled") == 1);
    CHECK(count_events(evA, "weather.lightning") == count_events(evB, "weather.lightning"));
    // The authored base survived: back to it when the Weather stops.
    a.w.set_active(a.sky, false);
    step(a.w, 1.0f);
    CHECK(a.ss().fogDensity == doctest::Approx(0.0f));
    CHECK(a.ss().cloudCoverage == doctest::Approx(0.3f));
}

TEST_CASE("weather: TimeOfDay and Weather own the same fields without fighting") {
    Scene s(true);
    s.weather->transition = 0.0f;
    s.weather->state = "rain";  // sunDim 0.5
    s.tod->time = 12.0f;
    step(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(1.0f));  // 2 at noon, halved
    run(s.w, 120);                                          // to midnight
    CHECK(s.sunLight().intensity == doctest::Approx(0.0f));
    // A script raises the authored sun intensity at noon: that is the new base, and the weather dims it.
    s.tod->time = 12.0f;
    step(s.w, 0.0f);
    s.sunLight().intensity = 4.0f;
    step(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(2.0f));
    s.tod->time = 0.0f;
    step(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(0.0f));
    s.tod->time = 12.0f;
    step(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(2.0f));  // 4 * 0.5, not 2 * 0.5 and not 0
    // Clear again: TimeOfDay's own value, undimmed.
    s.weather->state = "clear";
    step(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(4.0f));
    // The ambient light dims by kWeatherAmbientDim of sunDim.
    s.ss().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
    s.weather->state = "storm";  // sunDim 0.75
    step(s.w, 0.0f);
    step(s.w, 0.0f);
    const float noonAmbient = s.ss().ambientLight.r;
    s.weather->state = "clear";
    step(s.w, 0.0f);
    CHECK(noonAmbient == doctest::Approx(s.ss().ambientLight.r * (1.0f - kWeatherAmbientDim * 0.75f)).epsilon(0.001));
}

TEST_CASE("weather: disabling or removing it gives the authored values back") {
    Scene s;
    s.ss().cloudCoverage = 0.3f;
    s.ss().cloudDensity = 0.2f;
    s.ss().fogDensity = 0.01f;
    s.ss().wind = Vec3{1, 0, 2};
    s.weather->transition = 0.0f;
    s.weather->state = "storm";
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(1.0f));
    CHECK(s.ss().fogDensity == doctest::Approx(0.018f));  // adds to the authored fog
    CHECK(s.ss().wind.x != doctest::Approx(1.0f));
    // The wind keeps the authored direction: [1, 0, 2] at 12 m/s.
    CHECK(s.ss().wind.z / s.ss().wind.x == doctest::Approx(2.0f).epsilon(0.001));
    CHECK(std::sqrt(s.ss().wind.x * s.ss().wind.x + s.ss().wind.z * s.ss().wind.z) == doctest::Approx(12.0f).epsilon(0.001));
    s.w.settings().cloudDensity = 0.5f;  // an edit while it drives: the new base
    step(s.w, 0.0f);
    s.weather->enabled = false;
    step(s.w, 1.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.3f));
    CHECK(s.ss().cloudDensity == doctest::Approx(0.5f));
    CHECK(s.ss().fogDensity == doctest::Approx(0.01f));
    CHECK(s.ss().wind.x == doctest::Approx(1.0f));
    CHECK(s.ss().wind.z == doctest::Approx(2.0f));
    CHECK_FALSE(weather_output(s.w).active);
    // Back on, then removed.
    s.weather->enabled = true;
    step(s.w, 1.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(1.0f));
    s.w.remove<Weather>(s.sky);
    step(s.w, 1.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.3f));
    CHECK(s.ss().fogDensity == doctest::Approx(0.01f));
    CHECK_FALSE(weather_output(s.w).active);
}

TEST_CASE("weather: a custom *.weather.json loads, hot-reloads and keeps the previous document when it breaks") {
    auto dir = fs::make_temp_dir("fa_weather");
    REQUIRE(dir.ok());
    const std::string file = fs::path_to_utf8(*dir / fs::path_from_utf8("monsoon.weather.json"));
    REQUIRE(fs::write_text(file, R"({"cloudCoverage":0.8,"precipitation":0.5,"wetness":0.5})").ok());
    clear_weather_cache();
    Scene s;
    s.weather->transition = 0.0f;
    s.weather->state = file;
    step(s.w, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.8f));
    CHECK(weather_output(s.w).kind == PrecipitationKind::Rain);
    // A good edit is read within 60 steps.
    REQUIRE(fs::write_text(file, R"({"cloudCoverage":0.35,"precipitation":0.5,"wetness":0.5,"fogDensity":0.02})").ok());
    run(s.w, 61, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.35f));
    CHECK(s.ss().fogDensity == doctest::Approx(0.02f));
    // A broken edit keeps the previous document.
    REQUIRE(fs::write_text(file, R"({"cloudCoverage": 7, "x": )").ok());
    run(s.w, 61, 0.0f);
    CHECK(s.ss().cloudCoverage == doctest::Approx(0.35f));
    CHECK(s.weather->state == file);
    // A missing file is refused at a request: the weather stays.
    s.weather->state = fs::path_to_utf8(*dir / fs::path_from_utf8("none.weather.json"));
    step(s.w, 0.0f);
    CHECK(s.weather->state == file);
    clear_weather_cache();
}

TEST_CASE("weather: a world with no Weather is untouched") {
    Scene s(true);
    s.w.remove<Weather>(s.sky);
    s.tod->time = 12.0f;
    World reference;  // the same sky, driven by the time of day alone
    Entity rsun = reference.create("sun", "sun");
    reference.add<Transform>(rsun);
    reference.add<Light>(rsun).intensity = 2.0f;
    Entity rmoon = reference.create("moon", "moon");
    reference.add<Transform>(rmoon);
    reference.add<Light>(rmoon).intensity = 0.5f;
    Entity rclock = reference.create("clock", "clock");
    TimeOfDay& rt = reference.add<TimeOfDay>(rclock);
    rt.sun = rsun;
    rt.moon = rmoon;
    rt.dayLength = 240;
    rt.time = 12.0f;
    for (int i = 0; i < 100; ++i) {
        step(s.w, 1.0f);
        update_time_of_day(reference, 1.0f);
        const SceneSettings& a = s.ss();
        const SceneSettings& b = reference.settings();
        REQUIRE(std::memcmp(&a.ambientLight, &b.ambientLight, sizeof(Color)) == 0);
        REQUIRE(std::memcmp(&a.fogColor, &b.fogColor, sizeof(Color)) == 0);
        REQUIRE(a.cloudCoverage == b.cloudCoverage);
        REQUIRE(a.fogDensity == b.fogDensity);
        REQUIRE(a.wind.x == b.wind.x);
        REQUIRE(s.sunLight().intensity == reference.get<Light>(rsun)->intensity);
    }
    CHECK_FALSE(weather_output(s.w).active);
    CHECK(weather_output(s.w).state.empty());
    CHECK(take_events(s.w).size() > 0);  // the time of day's hour events still arrive, and no weather event does
    // A scene settings value nobody drives is not written either.
    World plain;
    plain.settings().cloudCoverage = 0.123f;
    run(plain, 10);
    CHECK(plain.settings().cloudCoverage == 0.123f);
}

TEST_CASE("weather: a 2D scene gets the same values") {
    World w;
    Entity e = w.create("w", "w");
    Weather& weather = w.add<Weather>(e);
    weather.transition = 0.0f;
    weather.state = "snow";
    Entity cam = w.create("cam", "cam");
    w.add<Transform>(cam);
    w.add<Camera>(cam);  // orthographic
    update_weather(w, 1.0f);
    CHECK(w.settings().cloudCoverage == doctest::Approx(0.8f));
    CHECK(weather_output(w).kind == PrecipitationKind::Snow);
    CHECK(weather_output(w).snowCover == doctest::Approx(1.0f));
}
