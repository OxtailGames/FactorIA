// The scene's wind (fa/scene/wind.h, M109.4): the helper, the SceneSettings fields and how the particles read it.
#include <doctest.h>

#include <cmath>
#include <cstring>
#include <limits>
#include <string_view>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/serialize.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

bool same_bits(Vec3 a, Vec3 b) { return std::memcmp(&a, &b, sizeof a) == 0; }

}  // namespace

TEST_CASE("wind: zero wind is zero everywhere, at any time and with any gust") {
    SceneSettings s;
    CHECK(scene_wind_field(s, 5.0).calm());
    s.windGust = 1.0f;
    s.windGustFrequency = 3.0f;
    for (int i = 0; i < 50; ++i) {
        const Vec3 w = scene_wind_at(s, {float(i) * 7.0f, float(i), -float(i) * 3.0f}, double(i) * 0.37);
        CHECK(w.x == 0.0f);
        CHECK(w.y == 0.0f);
        CHECK(w.z == 0.0f);
    }
    // a default scene has no wind, no gust: nothing existing changes
    const SceneSettings fresh;
    CHECK(fresh.wind.x == 0.0f);
    CHECK(fresh.wind.y == 0.0f);
    CHECK(fresh.wind.z == 0.0f);
    CHECK(fresh.windGust == 0.0f);
}

TEST_CASE("wind: a steady wind is the same everywhere, gusts vary it within their range and are deterministic") {
    SceneSettings s;
    s.wind = {6.0f, 0.0f, 3.0f};
    const float speed = length(s.wind);
    CHECK(same_bits(scene_wind_at(s, {1, 2, 3}, 0.0), s.wind));
    CHECK(same_bits(scene_wind_at(s, {500, 0, -90}, 77.0), s.wind));  // windGust 0: no variation at all

    s.windGust = 0.8f;
    s.windGustFrequency = 0.5f;
    float lo = 1e9f, hi = -1e9f;
    for (int i = 0; i < 400; ++i) {
        const Vec3 p{float(i % 20) * 9.0f, 1.0f, float(i / 20) * 13.0f};
        const double t = double(i) * 0.31;
        const Vec3 w = scene_wind_at(s, p, t);
        CHECK(same_bits(w, scene_wind_at(s, p, t)));  // a function of its inputs only
        // the direction never changes, only the speed: between (1 - gust) and (1 + gust) times the wind
        const float k = length(w) / speed;
        CHECK(k >= 0.2f - 1e-3f);
        CHECK(k <= 1.8f + 1e-3f);
        CHECK(dot(normalize(w), normalize(s.wind)) > 0.999f);
        lo = std::min(lo, k);
        hi = std::max(hi, k);
    }
    CHECK(hi - lo > 0.4f);  // the gusts do vary the wind
    // over time at one place, and over a place at one time
    CHECK_FALSE(same_bits(scene_wind_at(s, {0, 0, 0}, 0.0), scene_wind_at(s, {0, 0, 0}, 3.1)));
    CHECK_FALSE(same_bits(scene_wind_at(s, {0, 0, 0}, 1.0), scene_wind_at(s, {60, 0, 40}, 1.0)));
    // a gust travels along the wind: the noise is a function of (position along the wind - speed * time)
    const Vec3 dir = normalize(s.wind);
    const float a = wind_gust_noise({4, 0, 2}, dir, 1.0, 0.5f);
    CHECK(wind_gust_noise({4, 0, 2}, dir, 1.0, 0.5f) == a);
    CHECK(std::fabs(a) <= 1.0f);
}

TEST_CASE("wind: bad values count as zero or are clamped, the 2D wind reads x and y in world units") {
    SceneSettings s;
    s.wind = {std::numeric_limits<float>::quiet_NaN(), 5000.0f, -std::numeric_limits<float>::infinity()};
    s.windGust = std::numeric_limits<float>::quiet_NaN();
    const WindField f = scene_wind_field(s, 1.0);
    CHECK(f.wind.x == 0.0f);
    CHECK(f.wind.y == 1000.0f);
    CHECK(f.wind.z == 0.0f);
    CHECK(f.gust == 0.0f);
    s.windGust = 7.0f;
    CHECK(scene_wind_field(s, 1.0).gust == 1.0f);

    SceneSettings d;
    d.wind = {2.0f, -1.0f, 9.0f};  // z is the depth axis of 3D: a 2D scene never reads it
    const Vec3 w2 = scene_wind_field(d, 0.0).at_2d({10, 20, 0});
    CHECK(w2.x == doctest::Approx(2.0f * kWind2DUnitsPerMetre));
    CHECK(w2.y == doctest::Approx(-1.0f * kWind2DUnitsPerMetre));
    CHECK(w2.z == 0.0f);
    d.wind = {0.0f, 0.0f, 9.0f};
    CHECK(length(scene_wind_field(d, 0.0).at_2d({10, 20, 0})) == 0.0f);
}

TEST_CASE(
    "wind: the SceneSettings fields and the sceneWind multipliers are registered with a doc string and round-trip") {
    ensure_builtin_components();
    const TypeInfo* ss = TypeRegistry::global().find("SceneSettings");
    REQUIRE(ss);
    for (const char* name : {"wind", "windGust", "windGustFrequency"}) {
        const FieldInfo* fi = nullptr;
        for (const FieldInfo& f : ss->fields)
            if (f.name == name) fi = &f;
        REQUIRE_MESSAGE(fi, name);
        CHECK_FALSE(fi->doc.empty());
    }
    for (const char* type : {"Foliage", "SpriteFx", "ParticleEmitter", "SpringBones", "SpringBones2D"}) {
        const bool is3d = std::string_view(type) == "Foliage" || std::string_view(type) == "SpringBones";
        if (is3d && !player_features().has(Feature::Mesh3D)) continue;  // a playable tree has no 3D components
        const TypeInfo* ti = TypeRegistry::global().find(type);
        REQUIRE_MESSAGE(ti, type);
        const FieldInfo* fi = nullptr;
        for (const FieldInfo& f : ti->fields)
            if (f.name == "sceneWind") fi = &f;
        REQUIRE_MESSAGE(fi, type);
        CHECK_FALSE(fi->doc.empty());
    }
    World w;
    w.settings().wind = {3.0f, 0.5f, -2.0f};
    w.settings().windGust = 0.4f;
    w.settings().windGustFrequency = 1.5f;
    const Json j = save_scene(w);
    World again;
    REQUIRE(load_scene(again, j, "wind.scene.json").ok());
    CHECK(again.settings().wind.x == 3.0f);
    CHECK(again.settings().wind.z == -2.0f);
    CHECK(again.settings().windGust == doctest::Approx(0.4f));
    CHECK(again.settings().windGustFrequency == doctest::Approx(1.5f));
}

TEST_CASE("wind: a scene with no wind saves no wind field") {
    World w;
    const Json j = save_scene(w);
    const std::string text = j.dump();
    CHECK(text.find("wind") == std::string::npos);
    CHECK(text.find("windGust") == std::string::npos);
}

// ---------------------------------------------------------------------------------------------------- the particles --
namespace {

ParticleEmitter drifter(bool is3D) {
    ParticleEmitter e;
    e.rate = 0.0f;
    e.burst = 0;
    e.speed = 0.0f;
    e.speedVariance = 0.0f;
    e.lifetime = 10.0f;
    e.lifetimeVariance = 0.0f;
    e.gravity = {0, 0, 0};
    e.maxParticles = 100;
    e.drag = 2.0f;
    e.is3D = is3D;
    return e;
}

ParticleSim run_in_wind(const ParticleEmitter& em, const WindField& wind, int steps) {
    ParticleSim s;
    s.seed(3);
    ParticleEnv env;
    env.is3D = em.is3D;
    env.wind = wind;
    s.spawn(em, env, 1);
    for (int i = 0; i < steps; ++i) s.step(em, env, 1.0f / 60.0f);
    return s;
}

}  // namespace

TEST_CASE("wind: particles with drag drift with the scene wind, through the drag only") {
    SceneSettings ss;
    ss.wind = {6.0f, 0.0f, 2.0f};
    const WindField wind = scene_wind_field(ss, 0.0);

    ParticleEmitter em = drifter(true);
    const ParticleSim s = run_in_wind(em, wind, 120);  // two seconds, drag 2: well on its way to the wind's speed
    REQUIRE(s.particles.size() == 1);
    CHECK(s.particles[0].vel.x > 4.5f);
    CHECK(s.particles[0].vel.x <= 6.0f + 1e-3f);
    CHECK(s.particles[0].vel.z > 1.5f);
    CHECK(s.particles[0].vel.y == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(s.particles[0].pos.x > 5.0f);

    // sceneWind scales it, 0 ignores it
    em.sceneWind = 0.0f;
    const ParticleSim off = run_in_wind(em, wind, 120);
    CHECK(off.particles[0].pos.x == 0.0f);
    CHECK(off.particles[0].vel.x == 0.0f);
    em.sceneWind = 0.5f;
    const ParticleSim half = run_in_wind(em, wind, 120);
    CHECK(half.particles[0].vel.x == doctest::Approx(s.particles[0].vel.x * 0.5f).epsilon(1e-3));

    // no drag: the wind has nothing to act through
    em = drifter(true);
    em.drag = 0.0f;
    CHECK(run_in_wind(em, wind, 120).particles[0].vel.x == 0.0f);

    // a local-space emitter moves with its emitter, not with the wind
    em = drifter(true);
    em.worldSpace = false;
    CHECK(run_in_wind(em, wind, 120).particles[0].vel.x == 0.0f);

    // a 2D emitter reads x and y in world units: 6 m/s is 600 units/s
    em = drifter(false);
    const ParticleSim flat = run_in_wind(em, wind, 240);
    CHECK(flat.particles[0].vel.x > 500.0f);
    CHECK(flat.particles[0].vel.x <= 600.0f + 1e-2f);
    CHECK(flat.particles[0].vel.z == 0.0f);
}

TEST_CASE("wind: an emitter in a scene with no wind moves exactly as before") {
    ParticleEmitter em = drifter(true);
    em.speed = 5.0f;
    em.rate = 20.0f;
    em.noiseStrength = 3.0f;
    em.noiseScale = 4.0f;
    em.lifetime = 2.0f;
    const ParticleSim calm = run_in_wind(em, WindField{}, 90);
    em.sceneWind = 0.0f;
    const ParticleSim off = run_in_wind(em, WindField{}, 90);
    REQUIRE(calm.particles.size() == off.particles.size());
    REQUIRE(!calm.particles.empty());
    for (std::size_t i = 0; i < calm.particles.size(); ++i) {
        CHECK(same_bits(calm.particles[i].pos, off.particles[i].pos));
        CHECK(same_bits(calm.particles[i].vel, off.particles[i].vel));
    }
}

TEST_CASE("wind: the particle store reads the wind of the world's settings and its clock") {
    World w;
    w.settings().wind = {8.0f, 0.0f, 0.0f};
    const Entity e = w.create("dust");
    auto& em = w.add<ParticleEmitter>(e);
    em = drifter(true);
    em.burst = 1;
    em.emitting = false;
    for (int i = 0; i < 90; ++i) {
        w.particles().update(w, 1.0f / 60.0f);
        w.advance_clock(1.0 / 60.0);
    }
    const ParticleEmitterState* st = w.particles().find(e);
    REQUIRE(st);
    REQUIRE(st->sim.particles.size() == 1);
    CHECK(st->sim.particles[0].vel.x > 4.0f);
}
