#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

std::shared_ptr<const DayCycleDoc> parse_ok(const char* json) {
    auto r = parse_daycycle(Json::parse(json), "day.daycycle.json");
    if (!r.ok()) MESSAGE(r.error().message);
    REQUIRE(r.ok());
    return *r;
}

SkyInput sky(double hour, double lat, double day, double north = 0) {
    SkyInput in;
    in.hour = hour;
    in.latitude = lat;
    in.dayOfYear = day;
    in.northDeg = north;
    return in;
}

struct Scene {
    World w;
    Entity clock, sun, moon;
    TimeOfDay* tod = nullptr;
    Scene() {
        sun = w.create("sun", "sun");
        w.add<Transform>(sun);
        moon = w.create("moon", "moon");
        w.add<Transform>(moon);
        // A playable tree has no Light (a 3D component): its cases that pose the sun and moon are in
        // cmake/playable_skip.txt, and the 2D ones run with the two entities and no light.
        if (player_features().has(Feature::Mesh3D)) {
            w.add<Light>(sun).intensity = 2.0f;
            w.add<Light>(moon).intensity = 0.5f;
        }
        clock = w.create("clock", "clock");
        tod = &w.add<TimeOfDay>(clock);
        tod->sun = sun;
        tod->moon = moon;
        tod->dayLength = 240;  // one game hour is ten seconds
    }
    Light& sunLight() { return *w.get<Light>(sun); }
    Light& moonLight() { return *w.get<Light>(moon); }
    std::vector<GameEvent> take_events() {
        auto out = w.events().game;
        w.events().game.clear();
        return out;
    }
};

}  // namespace

TEST_CASE("time of day: the sun's elevation at noon and midnight follows latitude and season") {
    // Equinox (day 80): noon elevation is 90 - latitude, and the sun is below the horizon at midnight.
    for (double lat : {0.0, 30.0, 52.0, -35.0}) {
        const SkyBodies noon = evaluate_sky_bodies(sky(12, lat, 80));
        CHECK(noon.sunElevation == doctest::Approx(90.0 - std::abs(lat)).epsilon(0.02));
        const SkyBodies midnight = evaluate_sky_bodies(sky(0, lat, 80));
        CHECK(midnight.sunElevation == doctest::Approx(-(90.0 - std::abs(lat))).epsilon(0.02));
        CHECK(midnight.stars == doctest::Approx(1.0f));
        CHECK(noon.stars == doctest::Approx(0.0f));
    }
    // Midsummer in the north is higher than midwinter, and the other way round in the south.
    CHECK(evaluate_sky_bodies(sky(12, 50, 172)).sunElevation >
          evaluate_sky_bodies(sky(12, 50, 355)).sunElevation + 40.0f);
    CHECK(evaluate_sky_bodies(sky(12, -50, 355)).sunElevation >
          evaluate_sky_bodies(sky(12, -50, 172)).sunElevation + 40.0f);
    // The polar night: the sun never rises at 80 degrees north in midwinter.
    CHECK(evaluate_sky_bodies(sky(12, 80, 355)).sunElevation < 0.0f);
    double sr = 0, ss = 0;
    CHECK_FALSE(sun_rise_set_hours(80, 355, sr, ss));
    REQUIRE(sun_rise_set_hours(0, 80, sr, ss));
    CHECK(sr == doctest::Approx(6.0).epsilon(0.01));
    CHECK(ss == doctest::Approx(18.0).epsilon(0.01));
}

TEST_CASE("time of day: the sun rises in the east, noon is due south in the north, and `north` turns the world") {
    // Default north is -Z, east +X. At 6 the sun is east (+X), at 18 west (-X), at noon south (+Z) for a northern latitude.
    const SkyBodies dawn = evaluate_sky_bodies(sky(6, 40, 80));
    CHECK(dawn.sunDir.x > 0.9f);
    const SkyBodies dusk = evaluate_sky_bodies(sky(18, 40, 80));
    CHECK(dusk.sunDir.x < -0.9f);
    const SkyBodies noon = evaluate_sky_bodies(sky(12, 40, 80));
    CHECK(noon.sunDir.z > 0.5f);
    CHECK(std::abs(noon.sunDir.x) < 0.01f);
    // north = 90 turns the compass a quarter: the noon sun (south) is then towards -X or +X, not along Z.
    const SkyBodies turned = evaluate_sky_bodies(sky(12, 40, 80, 90));
    CHECK(std::abs(turned.sunDir.z) < 0.01f);
    CHECK(std::abs(turned.sunDir.x) > 0.5f);
}

TEST_CASE("time of day: the direction round-trips through the light's rotation") {
    for (double h : {3.0, 9.0, 12.0, 15.5, 22.0}) {
        const SkyBodies b = evaluate_sky_bodies(sky(h, 35, 200, 25));
        const Vec3 rot = light_rotation_toward(b.sunDir);
        const Vec3 fwd = Quat::from_euler_deg(rot).rotate(Vec3{0, 0, -1});  // the light travels along its forward
        CHECK(fwd.x == doctest::Approx(-b.sunDir.x).epsilon(0.001).scale(1.0));
        CHECK(fwd.y == doctest::Approx(-b.sunDir.y).epsilon(0.001).scale(1.0));
        CHECK(fwd.z == doctest::Approx(-b.sunDir.z).epsilon(0.001).scale(1.0));
    }
}

TEST_CASE("time of day: the moon has a 29.53-day phase") {
    // Day 1 is a new moon; half a month later it is full and sits opposite the sun.
    CHECK(evaluate_sky_bodies(sky(0, 40, 1)).moonPhase < 0.001f);
    const SkyBodies full = evaluate_sky_bodies(sky(0, 40, 1 + 29.53 / 2.0));
    CHECK(full.moonPhase > 0.99f);
    CHECK(full.moonElevation == doctest::Approx(-full.sunElevation).epsilon(0.2).scale(1.0));
    const SkyBodies q = evaluate_sky_bodies(sky(0, 40, 1 + 29.53 / 4.0));
    CHECK(q.moonPhase == doctest::Approx(0.5f).epsilon(0.02));
    // After a whole month it repeats.
    CHECK(evaluate_sky_bodies(sky(7, 40, 40)).moonAge ==
          doctest::Approx(evaluate_sky_bodies(sky(7, 40, 40 + 29.53)).moonAge).epsilon(0.001));
}

TEST_CASE("time of day: the evaluator is deterministic") {
    const SkyInput in = sky(17.123456, 48.85, 211.5, 13);
    DayCycleDoc none;
    const OutdoorBase base;
    const TimeOfDayValues a = evaluate_time_of_day(in, nullptr, base, false);
    const TimeOfDayValues b = evaluate_time_of_day(in, nullptr, base, false);
    CHECK(std::memcmp(&a.sky, &b.sky, sizeof(SkyBodies)) == 0);
    CHECK(a.sunIntensity == b.sunIntensity);
    CHECK(a.ambientLight.r == b.ambientLight.r);
    // Two worlds stepped the same way end in the same bits.
    Scene s1, s2;
    for (int i = 0; i < 500; ++i) {
        update_time_of_day(s1.w, 1.0f / 60.0f);
        update_time_of_day(s2.w, 1.0f / 60.0f);
    }
    CHECK(std::memcmp(&s1.tod->time, &s2.tod->time, sizeof(float)) == 0);
    CHECK(s1.sunLight().intensity == s2.sunLight().intensity);
    CHECK(s1.w.get<Transform>(s1.sun)->rotation.y == s2.w.get<Transform>(s2.sun)->rotation.y);
}

TEST_CASE("time of day: built-in curves fade the sun below the horizon and warm it near it") {
    const OutdoorBase base;
    const TimeOfDayValues noon = evaluate_time_of_day(sky(12, 40, 172), nullptr, base, false);
    const TimeOfDayValues night = evaluate_time_of_day(sky(0, 40, 172), nullptr, base, false);
    CHECK(noon.sunIntensity == doctest::Approx(1.0f));
    CHECK(noon.sunColor.b == doctest::Approx(1.0f));
    CHECK(night.sunIntensity == doctest::Approx(0.0f));
    CHECK(night.ambientLight.r < noon.ambientLight.r * 0.5f);
    CHECK(night.skyStars > 0.99f);
    const TimeOfDayValues low =
        evaluate_time_of_day(sky(6.1, 40, 80), nullptr, base, false);  // sun just above the horizon
    CHECK(low.sunColor.b < low.sunColor.r);
    // The renderer's own tint (skyTintsSun) means the built-in colour stays white.
    const TimeOfDayValues tinted = evaluate_time_of_day(sky(6.1, 40, 80), nullptr, base, true);
    CHECK(tinted.sunColor.b == doctest::Approx(1.0f));
}

TEST_CASE("time of day: curves of a cycle override the built-in ones, by the hour") {
    auto doc = parse_ok(R"({"version":1,"curves":{"sunIntensity":[[0,5],[24,5]],"fogDensity":[[0,0],[12,0.1],[24,0]],
        "ambientLight":[[0,"#000000"],[24,"#ffffff"]]}})");
    const OutdoorBase base;
    const TimeOfDayValues v = evaluate_time_of_day(sky(12, 40, 172), doc.get(), base, false);
    CHECK(v.sunIntensity == doctest::Approx(5.0f));  // absolute, not base * fade
    const TimeOfDayValues n = evaluate_time_of_day(sky(0, 40, 172), doc.get(), base, false);
    CHECK(n.sunIntensity == doctest::Approx(5.0f));  // even at night: the curve says so
    REQUIRE(v.fogDensity.has_value());
    CHECK(*v.fogDensity == doctest::Approx(0.1f));
    CHECK(v.ambientLight.r == doctest::Approx(0.5f));
    CHECK_FALSE(v.skyExposure.has_value());  // not in the file: the authored value stays
    CHECK(v.moonIntensity < 0.5f);           // not in the file: the built-in curve
}

TEST_CASE("time of day: the system drives the sun, the moon and the settings, and adopts an edited base") {
    Scene s;
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);                           // the first step: it only reads
    CHECK(s.sunLight().intensity == doctest::Approx(2.0f));  // the base 2 at full day
    CHECK(s.w.settings().skyStars == doctest::Approx(0.0f));
    const Vec3 rot = s.w.get<Transform>(s.sun)->rotation;
    CHECK(rot.x < -10.0f);  // pointing down
    // Midnight: no sun, stars out.
    s.tod->time = 0.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(0.0f));
    CHECK(s.w.settings().skyStars > 0.99f);
    // A script raises the sun's intensity at noon: the new value is the base from then on, and what the system wrote does not
    // become the base of itself.
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);
    s.sunLight().intensity = 4.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(4.0f));
    s.tod->time = 0.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(0.0f));
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(4.0f));  // 4, not 2 and not 0
    // The ambient light is adopted the same way.
    s.w.settings().ambientLight = Color{0.5f, 0.5f, 0.5f, 1};
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().ambientLight.r == doctest::Approx(0.5f));
    // The clock advances with dt: 10 seconds is one hour here.
    update_time_of_day(s.w, 10.0f);
    CHECK(s.tod->time == doctest::Approx(13.0f).epsilon(0.001));
}

TEST_CASE("time of day: a second TimeOfDay is ignored, dayLength 0 stops the clock, a day wraps dayOfYear") {
    Scene s;
    Entity other = s.w.create("other", "other");
    TimeOfDay& second = s.w.add<TimeOfDay>(other);
    second.time = 3.0f;
    update_time_of_day(s.w, 0.0f);
    update_time_of_day(s.w, 10.0f);
    CHECK(second.time == doctest::Approx(3.0f));  // untouched
    CHECK(s.tod->time == doctest::Approx(13.0f).epsilon(0.001));
    CHECK(second.rt.warnedSecond);
    s.tod->dayLength = 0;
    update_time_of_day(s.w, 100.0f);
    CHECK(s.tod->time == doctest::Approx(13.0f).epsilon(0.001));
    s.tod->dayLength = 240;
    s.tod->time = 23.0f;
    s.tod->dayOfYear = 365;
    update_time_of_day(s.w, 0.0f);
    update_time_of_day(s.w, 20.0f);  // two hours: 23 -> 25 = 1 of the next day
    CHECK(s.tod->time == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(s.tod->dayOfYear == 1);
}

TEST_CASE("time of day: the events crossed, in order, also past 24") {
    auto doc = parse_ok(R"({"version":1,"events":[{"hour":6,"name":"dawn"},{"hour":23.5,"name":"lateShift"}]})");
    const auto ev = time_of_day_events_between(5.5, 7.2, 80, 0, doc.get());
    // Hour 6 and the cycle's dawn are the same instant; the sunrise at the equator is at 6 within the rounding of the sky maths, so
    // the order between it and those two is not asserted: the events come in time order, hour before dawn, and the sunrise is near 6.
    REQUIRE(ev.size() == 4);
    int hourEvents = 0, sunrises = 0, hourSix = -1, dawn = -1;
    for (std::size_t i = 0; i < ev.size(); ++i) {
        if (i > 0) CHECK(ev[i].at >= ev[i - 1].at);
        if (ev[i].kind == TimeOfDayEventKind::Hour) {
            ++hourEvents;
            if (ev[i].hour == doctest::Approx(6.0)) hourSix = int(i);
        }
        if (ev[i].kind == TimeOfDayEventKind::Sunrise) {
            ++sunrises;
            CHECK(ev[i].hour == doctest::Approx(6.0).epsilon(0.001));
        }
        if (ev[i].name == "dawn") dawn = int(i);
    }
    CHECK(hourEvents == 2);
    CHECK(sunrises == 1);
    REQUIRE(hourSix >= 0);
    REQUIRE(dawn >= 0);
    CHECK(hourSix < dawn);
    CHECK(ev[3].kind == TimeOfDayEventKind::Hour);
    CHECK(ev[3].hour == doctest::Approx(7.0));
    // A moment exactly at the start is not sent again; one exactly at the end is (counted by kind: the sunrise is at 6 within rounding).
    const auto edge = time_of_day_events_between(6.0, 7.0, 80, 0, nullptr);
    int edgeHours = 0;
    for (const auto& e : edge)
        if (e.kind == TimeOfDayEventKind::Hour) {
            ++edgeHours;
            CHECK(e.hour == doctest::Approx(7.0));
        }
    CHECK(edgeHours == 1);

    // Across midnight: 22.5 -> 26.5 sends hours 23, 0, 1, 2 and the cycle's 23.5.
    const auto wrap = time_of_day_events_between(22.5, 26.5, 80, 0, doc.get());
    int hours = 0;
    bool late = false;
    double last = 0;
    for (const auto& e : wrap) {
        CHECK(e.at >= last);
        last = e.at;
        if (e.kind == TimeOfDayEventKind::Hour) ++hours;
        if (e.name == "lateShift") late = true;
    }
    CHECK(hours == 4);
    CHECK(late);

    // Through the system: a step of three hours sends every hour, with data {hour}.
    Scene s;
    s.tod->time = 10.5f;
    s.tod->latitude = 0;
    update_time_of_day(s.w, 0.0f);
    s.take_events();
    update_time_of_day(s.w, 30.0f);  // 10.5 -> 13.5
    const auto sent = s.take_events();
    REQUIRE(sent.size() == 3);
    CHECK(sent[0].name == "timeOfDay.hour");
    CHECK(sent[0].data["hour"].get<double>() == doctest::Approx(11.0));
    CHECK(sent[2].data["hour"].get<double>() == doctest::Approx(13.0));
    // Sunset: an equatorial sun sets at 18.
    s.tod->time = 17.5f;
    update_time_of_day(s.w, 0.0f);
    s.take_events();
    update_time_of_day(s.w, 10.0f);
    const auto dusk = s.take_events();
    bool sunset = false;
    for (const auto& e : dusk) sunset = sunset || e.name == "timeOfDay.sunset";
    CHECK(sunset);
    // A script that sets the time sends no events for the hours it skips.
    s.tod->time = 2.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.take_events().empty());
}

TEST_CASE("daycycle: parse errors name the file and the pointer and teach") {
    auto bad = [](const char* json) {
        auto r = parse_daycycle(Json::parse(json), "forest.daycycle.json");
        REQUIRE_FALSE(r.ok());
        return r.error().message + " | " + r.error().hint;
    };
    std::string m = bad(R"({"version":1,"curves":{"sunIntensty":[[0,1]]}})");
    CHECK(has(m, "forest.daycycle.json"));
    CHECK(has(m, "/curves/sunIntensty"));
    CHECK(has(m, "sunIntensity"));  // did you mean
    m = bad(R"({"version":2})");
    CHECK(has(m, "/version"));
    m = bad(R"({"version":1,"curves":{"sunIntensity":[[0,1],[30,2]]}})");
    CHECK(has(m, "/curves/sunIntensity"));
    CHECK(has(m, "0..24"));
    m = bad(R"({"version":1,"curves":{"sunColor":[[0,"notacolour"]]}})");
    CHECK(has(m, "/curves/sunColor"));
    m = bad(R"({"version":1,"events":[{"hour":25,"name":"x"}]})");
    CHECK(has(m, "/events/0/hour"));
    m = bad(R"({"version":1,"events":[{"hour":5}]})");
    CHECK(has(m, "/events/0/name"));
    m = bad(R"({"version":1,"evnts":[]})");
    CHECK(has(m, "events"));
    m = bad(R"([])");
    CHECK(has(m, "object"));
}

TEST_CASE("daycycle: the loader caches by path, mtime and size and reads a changed file again") {
    auto dir = fs::make_temp_dir("fa_daycycle");
    REQUIRE(dir.ok());
    const std::string file = fs::path_to_utf8(*dir / fs::path_from_utf8("a.daycycle.json"));
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"skyStars":[[0,1],[24,1]]}})").ok());
    clear_daycycle_cache();
    auto a = load_daycycle(file);
    REQUIRE(a.ok());
    auto b = load_daycycle(file);
    REQUIRE(b.ok());
    CHECK(a->get() == b->get());  // the same parsed document
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"skyStars":[[0,0],[24,0]],"fogDensity":[[0,0.5]]}})").ok());
    auto c = load_daycycle(file);
    REQUIRE(c.ok());
    CHECK((*c)->skyStars.eval(3.0f) == doctest::Approx(0.0f));
    CHECK_FALSE((*c)->fogDensity.empty());
    auto missing = load_daycycle(fs::path_to_utf8(*dir / fs::path_from_utf8("none.daycycle.json")));
    REQUIRE_FALSE(missing.ok());
    CHECK(has(missing.error().message, "none.daycycle.json"));
    clear_daycycle_cache();
}

namespace {
void run_seconds(World& w, int seconds) {
    for (int i = 0; i < seconds; ++i) update_time_of_day(w, 1.0f);
}
}  // namespace

TEST_CASE("time of day: a saved game keeps the base, so the morning sun is not the night's") {
    Scene a;
    a.w.settings().ambientLight = Color{0.4f, 0.37f, 0.31f, 1};
    a.tod->time = 12.0f;
    update_time_of_day(a.w, 0.0f);
    run_seconds(a.w, 120);  // noon -> midnight
    REQUIRE(a.sunLight().intensity == doctest::Approx(0.0f));
    // Save to JSON text and load into a new world.
    const Json saved = Json::parse(save_scene(a.w).dump());
    World b;
    const LoadReport rep = load_scene(b, saved, "save");
    REQUIRE(rep.ok());
    TimeOfDay* tb = nullptr;
    Entity sunB = kNullEntity;
    for (Entity e : b.entities_with(&World::type_of<TimeOfDay>())) {
        tb = b.get<TimeOfDay>(e);
        sunB = tb->sun;
    }
    REQUIRE(tb);
    REQUIRE(b.get<Light>(sunB));
    update_time_of_day(b, 0.0f);
    run_seconds(a.w, 120);
    run_seconds(b, 120);
    CHECK(b.get<Light>(sunB)->intensity == doctest::Approx(a.sunLight().intensity));
    CHECK(a.sunLight().intensity == doctest::Approx(2.0f));
    CHECK(b.settings().ambientLight.r == doctest::Approx(a.w.settings().ambientLight.r));
    CHECK(b.settings().ambientLight.r == doctest::Approx(0.4f));
    CHECK(b.settings().fogColor.b == doctest::Approx(a.w.settings().fogColor.b));
}

TEST_CASE("time of day: a disabled TimeOfDay gives the authored values back") {
    Scene s;
    s.w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);
    run_seconds(s.w, 120);  // midnight
    CHECK(s.sunLight().intensity == doctest::Approx(0.0f));
    CHECK(s.w.settings().ambientLight.r < 0.2f);
    s.w.set_active(s.clock, false);
    update_time_of_day(s.w, 1.0f);
    CHECK(s.sunLight().intensity == doctest::Approx(2.0f));
    CHECK(s.w.settings().ambientLight.r == doctest::Approx(0.4f));
    CHECK(s.tod->outdoorBase.empty());
}

TEST_CASE(
    "time of day: a cycle that is edited on disk is read again, errors are kept quiet and the old document stays") {
    auto dir = fs::make_temp_dir("fa_daycycle_hot");
    REQUIRE(dir.ok());
    const std::string file = fs::path_to_utf8(*dir / fs::path_from_utf8("hot.daycycle.json"));
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"fogDensity":[[0,0.3],[24,0.3]]}})").ok());
    clear_daycycle_cache();
    auto warnings = std::make_shared<std::atomic<int>>(0);
    const int sink = add_log_sink([warnings](const LogEntry& en) {
        if (en.level == LogLevel::Warn && en.category == "timeOfDay") ++*warnings;
    });
    Scene s;
    s.w.settings().fogDensity = 0.05f;
    s.tod->cycle = file;
    update_time_of_day(s.w, 0.0f);
    update_time_of_day(s.w, 1.0f);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.3f));
    // A hot edit adds a curve of another size: it is read within 60 steps.
    REQUIRE(
        fs::write_text(file, R"({"version":1,"curves":{"fogDensity":[[0,0.6],[24,0.6]],"skyExposure":[[0,3],[24,3]]}})")
            .ok());
    run_seconds(s.w, 61);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.6f));
    CHECK(s.w.settings().skyExposure == doctest::Approx(3.0f));
    // A hot edit that breaks the file keeps the previous document.
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"fogDensty":[[0,0.9]]}})").ok());
    run_seconds(s.w, 61);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.6f));
    CHECK(warnings->load() == 1);  // reported once, with its pointer...
    const int loadsBroken = s.tod->rt.cycleLoads;
    run_seconds(s.w, 600);  // ...and quiet while the broken file stays as it is, and not read nor parsed again
    CHECK(warnings->load() == 1);
    CHECK(s.tod->rt.cycleLoads == loadsBroken);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.6f));
    // A fix that no longer has the fogDensity and skyExposure curves gives their authored values back.
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"skyStars":[[0,0.5],[24,0.5]]}})").ok());
    run_seconds(s.w, 61);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.05f));
    CHECK(s.w.settings().skyExposure == doctest::Approx(1.0f));
    CHECK(s.w.settings().skyStars == doctest::Approx(0.5f));
    CHECK(warnings->load() == 1);  // the valid edits warned about nothing
    remove_log_sink(sink);
    clear_daycycle_cache();
}

TEST_CASE("time of day: a cycle file that is gone is read and warned about once over 600 steps") {
    auto dir = fs::make_temp_dir("fa_daycycle_gone");
    REQUIRE(dir.ok());
    const std::string file = fs::path_to_utf8(*dir / fs::path_from_utf8("gone.daycycle.json"));
    clear_daycycle_cache();
    auto warnings = std::make_shared<std::atomic<int>>(0);
    const int sink = add_log_sink([warnings](const LogEntry& en) {
        if (en.level == LogLevel::Warn && en.category == "timeOfDay") ++*warnings;
    });
    Scene s;
    s.tod->cycle = file;  // never written: its time and size are -1
    update_time_of_day(s.w, 0.0f);
    run_seconds(s.w, 600);
    CHECK(warnings->load() == 1);
    CHECK(s.tod->rt.cycleLoads == 1);
    // The file appears: it is read again within 60 steps.
    REQUIRE(fs::write_text(file, R"({"version":1,"curves":{"fogDensity":[[0,0.3],[24,0.3]]}})").ok());
    run_seconds(s.w, 61);
    CHECK(s.tod->rt.cycleLoads == 2);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.3f));
    CHECK(warnings->load() == 1);
    remove_log_sink(sink);
    clear_daycycle_cache();
}

TEST_CASE("time of day: a jump of more than kTimeOfDayMaxDaysPerStep days sends only the last days' events") {
    const double hours = 24.0 * 100;
    const auto ev = time_of_day_events_between(0.5, hours, 80, 0, nullptr);
    int hourEvents = 0;
    for (const auto& e : ev) {
        CHECK(e.at > hours - 24.0 * kTimeOfDayMaxDaysPerStep - 1e-9);
        if (e.kind == TimeOfDayEventKind::Hour) ++hourEvents;
    }
    CHECK(hourEvents == 24 * (kTimeOfDayMaxDaysPerStep - 1) + 1);  // 29 whole days and the hour 0 at the end
    // Through the system: the clock still ends where it should (100 days later) and dayOfYear moved by 100.
    Scene s;
    s.tod->time = 0.5f;
    update_time_of_day(s.w, 0.0f);
    s.take_events();
    s.tod->dayLength = 24;  // one game hour per second
    update_time_of_day(s.w, float(hours));
    CHECK(s.tod->time == doctest::Approx(0.5f).epsilon(0.001));
    CHECK(s.tod->dayOfYear == ((80 - 1 + 100) % 365) + 1);
    CHECK(s.take_events().size() < size_t(24 * kTimeOfDayMaxDaysPerStep * 3 + 10));
}

TEST_CASE("time of day 2D: the ambient light of lit sprites and the scene tint follow the hour") {
    Scene s;
    s.w.settings().ambientLight = Color{0.8f, 0.8f, 0.8f, 1};  // the day's light of a lit 2D scene
    s.w.settings().tint2D = Color{1.0f, 0.9f, 0.8f, 0.7f};     // the day's tint (the alpha stays the authored one)
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().ambientLight.r == doctest::Approx(0.8f));
    CHECK(s.w.settings().tint2D.r == doctest::Approx(1.0f));
    CHECK(s.w.settings().tint2D.g == doctest::Approx(0.9f));
    CHECK(s.w.settings().tint2D.b == doctest::Approx(0.8f));
    s.tod->time = 0.0f;
    update_time_of_day(s.w, 0.0f);
    const SceneSettings& n = s.w.settings();
    CHECK(n.ambientLight.r < 0.2f);  // the same field the 2D renderer reads as the base light of lit visuals
    CHECK(n.tint2D.r == doctest::Approx(0.42f).epsilon(0.01));
    CHECK(n.tint2D.g == doctest::Approx(0.45f).epsilon(0.01));
    CHECK(n.tint2D.b == doctest::Approx(0.624f).epsilon(0.01));
    CHECK(n.tint2D.a == doctest::Approx(0.7f));
    // Dusk is between the two.
    s.tod->time = 18.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().tint2D.r > n.tint2D.r - 1e-6f);
    CHECK(s.w.settings().tint2D.r <= 1.0f);
}

TEST_CASE("time of day 2D: a cycle's tint2D curve replaces the built-in tint, and tint2D off leaves it alone") {
    Scene s;
    s.tod->cycle = "";
    auto doc = parse_ok(R"({"version": 1, "curves": {"tint2D": [[0, "#000000"], [12, "#ffffff"], [24, "#000000"]]}})");
    // The evaluator takes the document directly.
    OutdoorBase base;
    const TimeOfDayValues noon = evaluate_time_of_day(sky(12, 40, 80), doc.get(), base, true);
    const TimeOfDayValues midnight = evaluate_time_of_day(sky(0, 40, 80), doc.get(), base, true);
    CHECK(noon.tint2D.r == doctest::Approx(1.0f));
    CHECK(midnight.tint2D.r == doctest::Approx(0.0f));
    const TimeOfDayValues builtIn = evaluate_time_of_day(sky(0, 40, 80), nullptr, base, true);
    CHECK(builtIn.tint2D.r > 0.3f);
    CHECK(std::find(daycycle_curve_names().begin(), daycycle_curve_names().end(), "tint2D") !=
          daycycle_curve_names().end());
    // tint2D = false: the field is never written.
    s.tod->tint2D = false;
    s.w.settings().tint2D = Color{0.9f, 0.9f, 0.9f, 1};
    s.tod->time = 0.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().tint2D.r == doctest::Approx(0.9f));
    CHECK(s.w.settings().ambientLight.r < 0.2f);  // the ambient light is still driven
}

TEST_CASE("time of day 2D: disabling the TimeOfDay or turning tint2D off gives the authored tint back; no TimeOfDay, "
          "no change") {
    Scene s;
    const Color authored{1.0f, 0.95f, 0.9f, 1.0f};
    s.w.settings().tint2D = authored;
    s.tod->time = 0.0f;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().tint2D.r < 0.5f);
    s.tod->tint2D = false;
    update_time_of_day(s.w, 0.0f);
    CHECK(std::memcmp(&s.w.settings().tint2D, &authored, sizeof authored) == 0);
    s.tod->tint2D = true;
    update_time_of_day(s.w, 0.0f);
    CHECK(s.w.settings().tint2D.r < 0.5f);
    s.w.set_active(s.clock, false);
    update_time_of_day(s.w, 1.0f);
    CHECK(std::memcmp(&s.w.settings().tint2D, &authored, sizeof authored) == 0);
    CHECK(s.tod->outdoorBase.empty());

    // A world with no TimeOfDay keeps every setting as it was.
    World w;
    w.settings().tint2D = Color{0.3f, 0.4f, 0.5f, 1};
    w.settings().ambientLight = Color{0.6f, 0.6f, 0.6f, 1};
    const SceneSettings before = w.settings();
    update_time_of_day(w, 1.0f);
    CHECK(std::memcmp(&w.settings().tint2D, &before.tint2D, sizeof before.tint2D) == 0);
    CHECK(std::memcmp(&w.settings().ambientLight, &before.ambientLight, sizeof before.ambientLight) == 0);
    CHECK(SceneSettings{}.tint2D.r == 1.0f);  // the default is white: nothing changes in an existing scene
}

TEST_CASE(
    "daycycle: a save of the same size right after the first one is read again, in the loader and in the system") {
    auto dir = fs::make_temp_dir("fa_daycycle_same_size");
    REQUIRE(dir.ok());
    const std::string file = fs::path_to_utf8(*dir / fs::path_from_utf8("same.daycycle.json"));
    // The two texts have the same length: only the content tells them apart (a file's time moves in steps, so a second save
    // within the step keeps the time as well).
    const std::string a = R"({"version":1,"curves":{"fogDensity":[[0,0.2],[24,0.2]]}})";
    const std::string b = R"({"version":1,"curves":{"fogDensity":[[0,0.7],[24,0.7]]}})";
    REQUIRE(a.size() == b.size());
    REQUIRE(fs::write_text(file, a).ok());
    clear_daycycle_cache();
    auto first = load_daycycle(file);
    REQUIRE(first.ok());
    CHECK((*first)->fogDensity.eval(3.0f) == doctest::Approx(0.2f));
    REQUIRE(fs::write_text(file, b).ok());
    auto second = load_daycycle(file);
    REQUIRE(second.ok());
    CHECK((*second)->fogDensity.eval(3.0f) == doctest::Approx(0.7f));

    Scene s;
    s.tod->cycle = file;
    update_time_of_day(s.w, 0.0f);
    update_time_of_day(s.w, 1.0f);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.7f));
    REQUIRE(fs::write_text(file, a).ok());
    run_seconds(s.w, 61);
    CHECK(s.w.settings().fogDensity == doctest::Approx(0.2f));
    clear_daycycle_cache();
}

TEST_CASE("time of day: a steady day does not rewrite TimeOfDay.outdoorBase, a changing one does") {
    Scene s;
    s.tod->time = 12.0f;
    update_time_of_day(s.w, 0.0f);
    REQUIRE(s.tod->outdoorBase.is_object());
    REQUIRE_FALSE(s.tod->outdoorBase.empty());
    // A marker only the system's rewrite would remove: with no time passing every slot is the same, so the Json is left alone.
    s.tod->outdoorBase["marker"] = 1;
    for (int i = 0; i < 5; ++i) update_time_of_day(s.w, 0.0f);
    CHECK(s.tod->outdoorBase.contains("marker"));
    // Six hours later (dusk) the written values changed: it is stored again.
    update_time_of_day(s.w, 60.0f);
    CHECK_FALSE(s.tod->outdoorBase.contains("marker"));
    CHECK(s.tod->outdoorBase.contains("sunIntensity"));
}

TEST_CASE("time of day: after a load, a value within 0.01 of the written one is still the system's, a larger one is an "
          "edit") {
    for (const bool edited : {false, true}) {
        INFO((edited ? "edited by 0.05" : "rounded by 0.005"));
        Scene a;
        a.w.settings().ambientLight = Color{0.4f, 0.37f, 0.31f, 1};
        a.tod->time = 12.0f;
        update_time_of_day(a.w, 0.0f);
        run_seconds(a.w, 120);  // midnight: the ambient light is the night's
        const Json saved = Json::parse(save_scene(a.w).dump());
        World b;
        REQUIRE(load_scene(b, saved, "save").ok());
        // What a file with 8 bits per channel does (a little), or what somebody edited (a lot), before the first step.
        b.settings().ambientLight.r += edited ? 0.05f : 0.005f;
        update_time_of_day(b, 0.0f);
        run_seconds(b, 120);  // noon: the ambient light is the base
        if (edited)
            CHECK(b.settings().ambientLight.r < 0.3f);  // the edit became the base: the night value plus 0.05, not 0.4
        else
            CHECK(b.settings().ambientLight.r == doctest::Approx(0.4f));
    }
}
