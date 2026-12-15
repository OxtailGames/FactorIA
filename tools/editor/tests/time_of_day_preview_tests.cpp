// The editor's Time of day preview (time_of_day_preview.h) on a bare World: the pose moves the sun, the sky and the 2D tint, and unpose
// gives every authored value back bit for bit, so a scene that was previewed saves exactly as before.
#include <cstring>
#include <string>

#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world.h"
#include "time_of_day_preview.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Day {
    World w;
    Entity sun, moon, clock;
    Day() {
        sun = w.create("sun", "sun");
        w.add<Transform>(sun).rotation = Vec3{-35.0f, 20.0f, 0.0f};
        Light& s = w.add<Light>(sun);
        s.type = LightType::Directional;
        s.intensity = 2.5f;
        s.color = Color{1.0f, 0.97f, 0.9f, 1.0f};
        moon = w.create("moon", "moon");
        w.add<Transform>(moon).rotation = Vec3{-60.0f, 0.0f, 0.0f};
        Light& m = w.add<Light>(moon);
        m.type = LightType::Directional;
        m.intensity = 0.4f;
        clock = w.create("clock", "clock");
        TimeOfDay& t = w.add<TimeOfDay>(clock);
        t.sun = sun;
        t.moon = moon;
        t.time = 9.25f;
        t.latitude = 47.0f;
        w.settings().ambientLight = Color{0.61f, 0.58f, 0.52f, 1.0f};
        w.settings().fogColor = Color{0.4f, 0.5f, 0.6f, 1.0f};
        w.settings().fogDensity = 0.013f;
        w.settings().tint2D = Color{1.0f, 0.93f, 0.85f, 1.0f};
        w.settings().skyStars = 0.0f;
    }
    Light& sunLight() { return *w.get<Light>(sun); }
};

bool same_bits(const void* a, const void* b, std::size_t n) { return std::memcmp(a, b, n) == 0; }

}  // namespace

TEST_CASE("time of day preview: the pose moves the sun, the ambient light, the fog and the 2D tint") {
    Day d;
    TimeOfDayPreview p;
    CHECK_FALSE(p.posed());
    std::string err;
    REQUIRE(p.pose(d.w, 12.0, &err));
    CHECK(p.posed());
    CHECK(d.w.get<TimeOfDay>(d.clock)->time == doctest::Approx(12.0f));
    const Vec3 noonRot = d.w.get<Transform>(d.sun)->rotation;
    const float noonIntensity = d.sunLight().intensity;
    const float noonAmbient = d.w.settings().ambientLight.r;
    const float noonTint = d.w.settings().tint2D.r;
    CHECK(noonIntensity == doctest::Approx(2.5f));  // the authored intensity is the sun's at full day
    REQUIRE(p.pose(d.w, 0.0, &err));
    const Vec3 nightRot = d.w.get<Transform>(d.sun)->rotation;
    CHECK(std::abs(nightRot.x - noonRot.x) > 20.0f);  // the sun moved
    CHECK(d.sunLight().intensity == doctest::Approx(0.0f));
    CHECK(d.w.settings().ambientLight.r < noonAmbient * 0.5f);
    CHECK(d.w.settings().tint2D.r < noonTint * 0.6f);
    CHECK(d.w.settings().skyStars > 0.9f);
    CHECK(d.w.events().game.empty());  // a preview sends no hour event to scripts, whatever hours it jumps over
    REQUIRE(p.pose(d.w, 6.5, &err));
    REQUIRE(p.pose(d.w, 23.9, &err));
    CHECK(d.w.events().game.empty());
}

TEST_CASE("time of day preview: unpose gives every authored value back, bit for bit") {
    Day d;
    const std::string before = save_scene(d.w).dump();
    const Light sunBefore = d.sunLight();
    const Light moonBefore = *d.w.get<Light>(d.moon);
    const Vec3 sunRot = d.w.get<Transform>(d.sun)->rotation;
    const Vec3 moonRot = d.w.get<Transform>(d.moon)->rotation;
    const SceneSettings settingsBefore = d.w.settings();
    const TimeOfDay todBefore = *d.w.get<TimeOfDay>(d.clock);

    TimeOfDayPreview p;
    for (double h : {3.0, 6.1, 12.0, 18.75, 0.0, 22.0}) REQUIRE(p.pose(d.w, h));
    CHECK(save_scene(d.w).dump() != before);  // the world really holds the pose
    p.unpose(d.w);
    CHECK_FALSE(p.posed());

    CHECK(save_scene(d.w).dump() == before);
    const Light& s = d.sunLight();
    CHECK(same_bits(&s.color, &sunBefore.color, sizeof s.color));
    CHECK(same_bits(&s.intensity, &sunBefore.intensity, sizeof s.intensity));
    const Light& m = *d.w.get<Light>(d.moon);
    CHECK(same_bits(&m.color, &moonBefore.color, sizeof m.color));
    CHECK(same_bits(&m.intensity, &moonBefore.intensity, sizeof m.intensity));
    CHECK(same_bits(&d.w.get<Transform>(d.sun)->rotation, &sunRot, sizeof sunRot));
    CHECK(same_bits(&d.w.get<Transform>(d.moon)->rotation, &moonRot, sizeof moonRot));
    const SceneSettings& after = d.w.settings();
    CHECK(same_bits(&after.ambientLight, &settingsBefore.ambientLight, sizeof after.ambientLight));
    CHECK(same_bits(&after.fogColor, &settingsBefore.fogColor, sizeof after.fogColor));
    CHECK(same_bits(&after.tint2D, &settingsBefore.tint2D, sizeof after.tint2D));
    CHECK(same_bits(&after.fogDensity, &settingsBefore.fogDensity, sizeof after.fogDensity));
    CHECK(same_bits(&after.skyStars, &settingsBefore.skyStars, sizeof after.skyStars));
    CHECK(same_bits(&after.skyMoonDirection, &settingsBefore.skyMoonDirection, sizeof after.skyMoonDirection));
    CHECK(after.skyMoonPhase == settingsBefore.skyMoonPhase);
    const TimeOfDay& t = *d.w.get<TimeOfDay>(d.clock);
    CHECK(same_bits(&t.time, &todBefore.time, sizeof t.time));
    CHECK(t.dayOfYear == todBefore.dayOfYear);
    CHECK(t.outdoorBase == todBefore.outdoorBase);  // the base the system keeps is the authored one again: empty
    CHECK_FALSE(t.rt.seen);
    CHECK(t.rt.outdoor.empty());

    // Previewing again after the unpose starts from the same rest values (the system's base is the authored one).
    REQUIRE(p.pose(d.w, 12.0));
    CHECK(d.sunLight().intensity == doctest::Approx(2.5f));
    p.unpose(d.w);
    CHECK(save_scene(d.w).dump() == before);
    // A second unpose does nothing.
    p.unpose(d.w);
    CHECK(save_scene(d.w).dump() == before);
}

TEST_CASE("time of day preview: a world with no TimeOfDay is left alone, and a replaced world is not written to") {
    {
        World w;
        w.settings().tint2D = Color{0.5f, 0.5f, 0.5f, 1.0f};
        const std::string before = save_scene(w).dump();
        TimeOfDayPreview p;
        std::string err;
        CHECK_FALSE(p.pose(w, 12.0, &err));
        CHECK(err.find("TimeOfDay") != std::string::npos);
        CHECK_FALSE(p.posed());
        CHECK(save_scene(w).dump() == before);
    }
    {
        Day d;
        TimeOfDayPreview p;
        REQUIRE(p.pose(d.w, 0.0));
        d.w.bump_scene_generation();  // the world was replaced by another scene: the saved values belong to the old one
        const std::string posedScene = save_scene(d.w).dump();
        p.unpose(d.w);
        CHECK_FALSE(p.posed());
        CHECK(save_scene(d.w).dump() == posedScene);
    }
}

TEST_CASE("time of day preview: a TimeOfDay that is switched off is not previewed") {
    Day d;
    d.w.set_active(d.clock, false);
    TimeOfDayPreview p;
    CHECK(TimeOfDayPreview::driver(d.w).is_null());
    CHECK_FALSE(p.pose(d.w, 12.0));
    d.w.set_active(d.clock, true);
    CHECK(TimeOfDayPreview::driver(d.w) == d.clock);
}
