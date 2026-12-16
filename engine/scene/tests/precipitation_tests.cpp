// The precipitation of a Weather (fa/scene/precipitation.h): the emitter that follows the camera, its rate, the cover map, the drops
// that die under a roof, the 2D form, and a world with no Weather left alone.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/serialize.h"
#include "fa/scene/weather.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr Vec2 kDesign{1280, 720};

struct Scene {
    World w;
    Entity cam, sky;
    Weather* weather = nullptr;
    explicit Scene(bool perspective = true, const char* state = "rain") {
        cam = w.create("cam", "cam");
        w.get<Transform>(cam)->position = {0, 2, 0};
        Camera& c = w.add<Camera>(cam);
        c.projection = perspective ? Projection::Perspective : Projection::Orthographic;
        if (state) {
            sky = w.create("sky", "sky");
            weather = &w.add<Weather>(sky);
            weather->state = state;
            weather->transition = 0.0f;
        }
    }
    // One fixed step of the engine: weather, precipitation, particles.
    void step(float dt = 0.05f) {
        update_weather(w, dt);
        update_precipitation(w, kDesign);
        w.particles().update(w, dt);
    }
    void run(int n, float dt = 0.05f) {
        for (int i = 0; i < n; ++i) step(dt);
    }
    PrecipitationState& precip() { return weather_store(w).precip; }
    Entity emitter() { return precip().emitter; }
    ParticleEmitter* em() { return emitter().is_null() ? nullptr : w.get<ParticleEmitter>(emitter()); }
    std::size_t drops() const {
        const ParticleStore& ps = w.particles();
        return ps.particle_count();
    }
    void set_camera(Vec3 p) { w.get<Transform>(cam)->position = p; }
};

// Marks every cell of the window covered by a roof at `roofY` (what the rays of the runtime do for a big roof).
void cover_all(PrecipitationCover& cover, float roofY) {
    for (int i = 0; i < kPrecipGridSide * kPrecipGridSide; ++i) {
        int ix = 0, iz = 0;
        cover.next_origin(ix, iz);
        cover.record(ix, iz, roofY);
    }
}

// Gives every cell of the window the ground at `groundY` and no roof (what the down rays of the runtime do over a flat floor).
void ground_all(PrecipitationCover& cover, float groundY) {
    for (int i = 0; i < kPrecipGridSide * kPrecipGridSide; ++i) {
        int ix = 0, iz = 0;
        cover.next_origin(ix, iz);
        cover.record(ix, iz, std::nanf(""), groundY);
    }
}

}  // namespace

TEST_CASE("precipitation: a world with no Weather is left alone") {
    Scene s(true, nullptr);
    const std::size_t entities = s.w.entity_count();
    s.run(40);
    CHECK(s.w.entity_count() == entities);
    CHECK(s.emitter().is_null());
    CHECK(s.drops() == 0);
    CHECK_FALSE(s.precip().cover.active());
}

TEST_CASE("precipitation: nothing falls at precipitation 0, and the opt-out makes no emitter") {
    Scene clear(true, "clear");
    clear.run(20);
    CHECK(clear.emitter().is_null());
    CHECK(clear.drops() == 0);

    Scene off(true, "rain");
    off.weather->precipitationParticles = false;
    off.run(40);
    CHECK(off.emitter().is_null());
    CHECK(off.drops() == 0);
    CHECK_FALSE(off.precip().cover.active());  // no cover rays either
}

TEST_CASE("precipitation: the emitter follows the camera, is never saved, and its rate follows the precipitation") {
    Scene s(true, "rain");  // precipitation 0.6
    s.run(2);
    REQUIRE_FALSE(s.emitter().is_null());
    const ParticleEmitter* em = s.em();
    REQUIRE(em != nullptr);
    CHECK(em->emitting);
    CHECK(em->is3D);
    CHECK(em->worldSpace);
    CHECK(s.w.info(s.emitter()).streamedProxy);
    CHECK(em->maxParticles <= kPrecipMaxParticles);
    const float rainRate = em->rate;
    CHECK(rainRate > 0.0f);
    const Vec3 at0 = s.w.world_matrix(s.emitter()).translation();
    CHECK(at0.y > 2.0f + 5.0f);  // born above the camera

    s.set_camera({40, 2, -25});
    s.step();
    const Vec3 at1 = s.w.world_matrix(s.emitter()).translation();
    CHECK(at1.x - at0.x == doctest::Approx(40.0f).epsilon(0.5));  // the wind's offset is small next to it
    CHECK(at1.z - at0.z == doctest::Approx(-25.0f).epsilon(0.5));

    // The scene file does not hold it.
    const Json saved = save_scene(s.w);
    CHECK(saved.dump().find("ParticleEmitter") == std::string::npos);

    // storm = precipitation 1: the rate follows 1 / 0.6.
    s.weather->state = "storm";
    s.run(2);
    CHECK(s.em()->rate == doctest::Approx(rainRate / 0.6f).epsilon(0.01));
}

TEST_CASE("precipitation: the drops stay where they fall when the camera moves, and they are capped") {
    Scene s(true, "storm");
    s.run(60);  // three seconds
    const ParticleEmitterState* st = s.w.particles().find(s.emitter());
    REQUIRE(st != nullptr);
    REQUIRE(st->sim.particles.size() > 100);
    CHECK(st->sim.particles.size() <= std::size_t(kPrecipMaxParticles));
    const Vec3 first = st->sim.particles.front().pos;
    s.set_camera({100, 2, 0});
    s.w.particles().update(s.w, 0.0f);
    CHECK(s.w.particles().find(s.emitter())->sim.particles.front().pos.x == doctest::Approx(first.x));
    // 20 seconds later the number of live drops is still under the cap
    s.run(400);
    CHECK(s.drops() <= std::size_t(kPrecipMaxParticles));
}

TEST_CASE("precipitation: stopping the rain ends the emitter once its last drop is gone") {
    Scene s(true, "storm");
    s.run(30);
    const Entity e = s.emitter();
    REQUIRE_FALSE(e.is_null());
    s.weather->state = "clear";
    s.run(2);
    CHECK_FALSE(s.em()->emitting);
    s.run(100);  // five seconds: the rain's drops live under two
    s.w.flush();
    CHECK_FALSE(s.w.alive(e));
    CHECK(s.drops() == 0);
}

TEST_CASE("precipitation: the cover map marks a cell under a box and not one in the open") {
    PrecipitationCover cover;
    CHECK_FALSE(cover.active());
    CHECK(cover.state_at({0, 0, 0}) == CoverState::Unknown);
    cover.begin({0.5f, 2.0f, 0.5f}, 0);
    CHECK(cover.active());
    CHECK(cover.state_at({0.2f, 1, 0.2f}) == CoverState::Unknown);  // not measured yet
    // The walk visits every cell of the window once in kPrecipGridSide^2 / kPrecipRaysPerStep steps of kPrecipRaysPerStep rays.
    constexpr int kFullPass = kPrecipGridSide * kPrecipGridSide / kPrecipRaysPerStep;
    for (int step = 0; step < kFullPass; ++step)
        for (int i = 0; i < kPrecipRaysPerStep; ++i) {
            int ix = 0, iz = 0;
            const Vec3 o = cover.next_origin(ix, iz);
            CHECK(o.y == doctest::Approx(2.0f));
            // a box roof at 6 m over x, z in [0, 3)
            const bool under = o.x > 0.0f && o.x < 3.0f && o.z > 0.0f && o.z < 3.0f;
            cover.record(ix, iz, under ? 6.0f : std::nanf(""));
        }
    CHECK(cover.known_cells() == kPrecipGridSide * kPrecipGridSide);
    CHECK(cover.state_at({1.5f, 1.0f, 1.5f}) == CoverState::Covered);
    CHECK(cover.covered_at({1.5f, 1.0f, 1.5f}));
    CHECK_FALSE(cover.covered_at({1.5f, 7.0f, 1.5f}));  // above the roof
    CHECK(cover.state_at({10.5f, 1.0f, 10.5f}) == CoverState::Open);
    CHECK_FALSE(cover.covered_at({10.5f, 1.0f, 10.5f}));
    CHECK(cover.state_at({40.0f, 1.0f, 0.0f}) == CoverState::Unknown);  // outside the window
    float roof = 0.0f;
    cover.state_at({1.5f, 1.0f, 1.5f}, &roof);
    CHECK(roof == doctest::Approx(6.0f));

    // The camera moves 5 cells: the cells that stay are known, the ones that came in are not until measured.
    cover.begin({5.5f, 2.0f, 0.5f}, 0);
    CHECK(cover.state_at({1.5f, 1.0f, 1.5f}) == CoverState::Covered);
    CHECK(cover.state_at({20.5f, 1.0f, 0.5f}) == CoverState::Unknown);
    CHECK(cover.known_cells() < kPrecipGridSide * kPrecipGridSide);
    // A floating-origin rebase empties the map (its cells are positions of the old origin).
    cover.begin({5.5f, 2.0f, 0.5f}, 1);
    CHECK(cover.known_cells() == 0);
    cover.deactivate();
    CHECK(cover.state_at({1.5f, 1.0f, 1.5f}) == CoverState::Unknown);
}

TEST_CASE("precipitation: export_window gives the roof of the covered cells in ring slots, -1e30 elsewhere") {
    PrecipitationCover cover;
    std::vector<float> out(std::size_t(kPrecipGridSide) * kPrecipGridSide, -1.0f);
    int ox = 99, oz = 99;
    CHECK_FALSE(cover.export_window(out.data(), ox, oz));
    CHECK(ox == 99);  // untouched while not active
    CHECK(out[0] == -1.0f);
    cover.begin({0.5f, 2.0f, 0.5f}, 0);
    REQUIRE(cover.export_window(out.data(), ox, oz));
    CHECK(ox == -16);
    CHECK(oz == -16);
    for (const float v : out) CHECK(v == -1.0e30f);  // nothing measured yet
    cover.record(2, 3, 6.5f);                        // covered
    cover.record(-4, -5, std::nanf(""));             // open
    cover.record(-16, 15, 4.0f);                     // the corners of the window
    cover.record(15, -16, 5.0f);
    cover.record(16, 0, 7.0f);  // outside the window: not kept
    REQUIRE(cover.export_window(out.data(), ox, oz));
    auto slot = [](int ix, int iz) { return ((ix % 32 + 32) % 32) * 32 + ((iz % 32 + 32) % 32); };
    CHECK(out[std::size_t(slot(2, 3))] == 6.5f);
    CHECK(out[std::size_t(slot(-4, -5))] == -1.0e30f);
    CHECK(out[std::size_t(slot(-16, 15))] == 4.0f);
    CHECK(out[std::size_t(slot(15, -16))] == 5.0f);
    int covered = 0;
    for (const float v : out) covered += v > -1.0e29f ? 1 : 0;
    CHECK(covered == 3);
    // The window slides 4 cells in x: the cell (-16, 15) left it and its slot is the one of (16, 15), unmeasured: -1e30, not a stale roof.
    cover.begin({4.5f, 2.0f, 0.5f}, 0);
    REQUIRE(cover.export_window(out.data(), ox, oz));
    CHECK(ox == -12);
    CHECK(out[std::size_t(slot(-16, 15))] == -1.0e30f);
    CHECK(out[std::size_t(slot(2, 3))] == 6.5f);
    CHECK(out[std::size_t(slot(15, -16))] == 5.0f);
    cover.deactivate();
    CHECK_FALSE(cover.export_window(out.data(), ox, oz));
}

TEST_CASE("precipitation: a camera far from the origin and a non-finite one do not break the map") {
    PrecipitationCover cover;
    cover.begin({-1.0e7f, 3.0f, 2.5e7f}, 0);
    int ix = 0, iz = 0;
    const Vec3 o = cover.next_origin(ix, iz);
    cover.record(ix, iz, 8.0f);
    CHECK(cover.state_at({o.x, 1.0f, o.z}) == CoverState::Covered);
    cover.begin({std::nanf(""), 0.0f, 0.0f}, 0);
    CHECK_FALSE(cover.active());
}

TEST_CASE("precipitation: the drops die under a roof, deterministically") {
    auto run_world = [](bool roof) {
        Scene s(true, "storm");
        s.step();  // the first step activates the map
        if (roof) cover_all(s.precip().cover, 7.0f);
        s.run(80);
        std::vector<Vec3> out;
        const ParticleEmitterState* st = s.w.particles().find(s.emitter());
        for (const Particle& p : st->sim.particles) out.push_back(p.pos);
        return out;
    };
    const std::vector<Vec3> open = run_world(false);
    const std::vector<Vec3> roofed = run_world(true);
    REQUIRE_FALSE(open.empty());
    REQUIRE_FALSE(roofed.empty());
    float lowestOpen = 1e9f, lowestRoofed = 1e9f;
    for (const Vec3& p : open) lowestOpen = std::min(lowestOpen, p.y);
    for (const Vec3& p : roofed)
        if (std::fabs(p.x) < 14.0f && std::fabs(p.z) < 14.0f)
            lowestRoofed = std::min(lowestRoofed, p.y);  // inside the map's window
    CHECK(lowestOpen < 7.0f);                            // in the open they fall past the roof's height
    CHECK(lowestRoofed >= 7.0f);                         // under the roof every one of them died on it
    // Same scene, same steps: the same drops, bit for bit.
    const std::vector<Vec3> again = run_world(true);
    REQUIRE(again.size() == roofed.size());
    for (std::size_t i = 0; i < again.size(); ++i) {
        CHECK(again[i].x == roofed[i].x);
        CHECK(again[i].y == roofed[i].y);
        CHECK(again[i].z == roofed[i].z);
    }
}

TEST_CASE("precipitation: a cell the map has not measured, or an uncovered one, lets the drops through") {
    Scene s(true, "storm");
    s.step();
    cover_all(s.precip().cover, 7.0f);
    // Open the cells of the strip x in [-16, 0): half of the window.
    PrecipitationCover& cover = s.precip().cover;
    for (int i = 0; i < kPrecipGridSide * kPrecipGridSide; ++i) {
        int ix = 0, iz = 0;
        cover.next_origin(ix, iz);
        if (ix < 0) cover.record(ix, iz, std::nanf(""));
    }
    s.run(80);
    const ParticleEmitterState* st = s.w.particles().find(s.emitter());
    REQUIRE(st != nullptr);
    bool openLow = false;
    for (const Particle& p : st->sim.particles) {
        if (p.pos.x >= 0.0f && p.pos.x < float(kPrecipGridSide / 2) && std::fabs(p.pos.z) < 15.0f)
            CHECK(p.pos.y >= 7.0f);  // under the roof
        if (p.pos.x < -1.0f && p.pos.y < 7.0f) openLow = true;
    }
    CHECK(openLow);
}

TEST_CASE("precipitation: the 2D form fills the view, follows the 2D camera and has no cover map") {
    Scene s(false, "storm");
    s.run(2);
    REQUIRE_FALSE(s.emitter().is_null());
    const ParticleEmitter* em = s.em();
    REQUIRE(em != nullptr);
    CHECK_FALSE(em->is3D);
    CHECK(em->worldSpace);
    CHECK(em->shape == ParticleShape::Box);
    CHECK(em->shapeSize.x >= 1280.0f);  // as wide as the view (design 1280 x 720, orthoSize 0)
    CHECK_FALSE(s.precip().cover.active());
    Vec3 at = s.w.world_matrix(s.emitter()).translation();
    CHECK(at.y > 2.0f + 360.0f);  // above the top edge of the view
    s.set_camera({500, 100, 0});
    s.step();
    const Vec3 at2 = s.w.world_matrix(s.emitter()).translation();
    CHECK(at2.x - at.x == doctest::Approx(500.0f).epsilon(0.2));
    CHECK(at2.y - at.y == doctest::Approx(98.0f).epsilon(0.05));
    s.run(100);
    CHECK(s.drops() > 100);
    CHECK(s.drops() <= std::size_t(kPrecipMaxParticles));
    // Zooming (orthoSize) changes the area it covers
    s.w.get<Camera>(s.cam)->orthoSize = 100.0f;
    s.step();
    CHECK(s.em()->shapeSize.x < 1280.0f);
}

TEST_CASE("precipitation: a look from a prefab keeps its appearance, the system keeps the place and the cap") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fs::make_temp_dir("fa_precip_look").value();
    const stdfs::path file = dir / "rain.prefab.json";
    std::ofstream(file, std::ios::binary)
        << R"({"format":"factoria.prefab/1","entity":{"id":"r","components":{"ParticleEmitter":{
            "rate":500,"texture":"assets/drop.png","startSize":0.5,"lifetime":2,"maxParticles":99999,"worldSpace":false,
            "shape":"point","emitting":false,"is3D":false}}}})";
    {
        Scene s(true, "rain");
        s.weather->precipitationLooks = Json::object({{"rain", file.generic_string()}});
        s.run(2);
        const ParticleEmitter* em = s.em();
        REQUIRE(em != nullptr);
        CHECK(em->texture == "assets/drop.png");
        CHECK(em->startSize == doctest::Approx(0.5f));
        CHECK(em->rate == doctest::Approx(500.0f * 0.6f).epsilon(0.01));  // 500 at precipitation 1
        CHECK(em->maxParticles == kPrecipMaxParticles);
        CHECK(em->worldSpace);
        CHECK(em->is3D);
        CHECK(em->emitting);
        CHECK(em->shape == ParticleShape::Box);
    }
    {
        // A prefab that cannot be read falls back to the built-in look
        Scene s(true, "rain");
        s.weather->precipitationLooks = Json::object({{"rain", (dir / "missing.prefab.json").generic_string()}});
        s.run(2);
        REQUIRE(s.em() != nullptr);
        CHECK(s.em()->texture.empty());
        CHECK(s.em()->rate > 0.0f);
    }
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE("precipitation: every kind has a look, and the kind follows the weather") {
    Scene s(true, "snow");
    s.run(2);
    REQUIRE(s.em() != nullptr);
    const float snowLife = s.em()->lifetime;
    CHECK(snowLife > 5.0f);  // snow floats down slowly
    s.weather->state = "sandstorm";
    s.run(2);
    CHECK(s.em()->lifetime < snowLife);
    CHECK(s.em()->startColor.r > s.em()->startColor.b);  // sand is warm
    s.weather->state = "rain";
    s.run(2);
    CHECK(s.em()->lifetime < 3.0f);
}

TEST_CASE("precipitation: the cover map keeps a ground per cell, and the roof wins where both stop a drop") {
    PrecipitationCover cover;
    cover.begin({0.5f, 2.0f, 0.5f}, 0);
    int ix = 0, iz = 0;
    const Vec3 o = cover.next_origin(ix, iz);
    const Vec3 inCell{o.x, 1.0f, o.z};
    float y = -1.0f;
    CHECK_FALSE(cover.ground_at(inCell));  // not measured yet
    CHECK_FALSE(cover.stops_at(inCell, &y));
    // The old form records no ground: the roof alone answers, as it always did.
    cover.record(ix, iz, 6.0f);
    CHECK_FALSE(cover.ground_at(inCell));
    CHECK(cover.stops_at(inCell, &y));
    CHECK(y == doctest::Approx(6.0f));
    CHECK(cover.covered_at(inCell));
    // A ground and no roof.
    cover.record(ix, iz, std::nanf(""), 0.4f);
    float g = 0.0f;
    CHECK(cover.ground_at(inCell, &g));
    CHECK(g == doctest::Approx(0.4f));
    CHECK(cover.below_ground_at({o.x, 0.3f, o.z}));
    CHECK(cover.below_ground_at({o.x, 0.4f, o.z}));  // on it
    CHECK_FALSE(cover.below_ground_at({o.x, 0.5f, o.z}));
    CHECK_FALSE(cover.covered_at({o.x, 0.3f, o.z}));
    CHECK(cover.stops_at({o.x, 0.3f, o.z}, &y));
    CHECK(y == doctest::Approx(0.4f));
    CHECK_FALSE(cover.stops_at({o.x, 1.0f, o.z}));
    // A roof over the ground: a drop between them stops at the roof, one above the roof falls on.
    cover.record(ix, iz, 3.0f, 0.4f);
    CHECK(cover.stops_at({o.x, 2.0f, o.z}, &y));
    CHECK(y == doctest::Approx(3.0f));
    CHECK_FALSE(cover.stops_at({o.x, 3.5f, o.z}));
    // Outside the window and with a NaN position nothing is known.
    CHECK_FALSE(cover.ground_at({500.0f, 0.0f, 0.0f}));
    CHECK_FALSE(cover.stops_at({std::nanf(""), 0.0f, 0.0f}));
    cover.deactivate();
    CHECK_FALSE(cover.ground_at(inCell));
}

TEST_CASE("precipitation: the drops die on the ground the map knows instead of falling through it") {
    auto run_world = [](bool ground) {
        Scene s(true, "storm");
        s.step();  // the first step activates the map
        if (ground) ground_all(s.precip().cover, 0.5f);
        s.run(80);
        std::vector<Vec3> out;
        const ParticleEmitterState* st = s.w.particles().find(s.emitter());
        for (const Particle& p : st->sim.particles)
            if (p.group == 0) out.push_back(p.pos);
        return out;
    };
    const std::vector<Vec3> open = run_world(false), floor = run_world(true);
    REQUIRE_FALSE(open.empty());
    REQUIRE_FALSE(floor.empty());
    float lowestOpen = 1e9f, lowestFloor = 1e9f;
    for (const Vec3& p : open) lowestOpen = std::min(lowestOpen, p.y);
    for (const Vec3& p : floor)
        if (std::fabs(p.x) < 14.0f && std::fabs(p.z) < 14.0f)
            lowestFloor = std::min(lowestFloor, p.y);  // inside the window
    CHECK(lowestOpen < 0.5f);                          // with no ground they fall below the camera's feet
    CHECK(lowestFloor > 0.5f);                         // with it, every drop that reached it is gone
    CHECK(lowestFloor < 4.0f);                         // and drops did fall most of the way down
    const std::vector<Vec3> again = run_world(true);
    REQUIRE(again.size() == floor.size());
    for (std::size_t i = 0; i < again.size(); ++i) CHECK(again[i].y == floor[i].y);
}

TEST_CASE("precipitation: a drop that lands splashes, and nothing splashes in the air or without a ground") {
    Scene s(true, "storm");
    s.step();
    const ParticleEmitterState* st = s.w.particles().find(s.emitter());
    REQUIRE(st != nullptr);
    CHECK(st->sim.group_count() == 2);  // the splash is the built-in rain's sub-emitter
    s.run(30);
    CHECK(st->sim.live(1) == 0);  // no ground known: no drop hit anything
    ground_all(s.precip().cover, 0.5f);
    int splashes = 0;
    for (int i = 0; i < 40; ++i) {
        s.step();
        splashes = std::max(splashes, st->sim.live(1));
    }
    CHECK(splashes > 20);
    CHECK(splashes <= 1500);
    for (const Particle& p : st->sim.particles)
        if (p.group == 1 && std::fabs(p.pos.x) < 14.0f && std::fabs(p.pos.z) < 14.0f)
            CHECK(p.pos.y >= 0.5f - 1e-3f);  // thrown up from the ground, never below it (in the window)
}

TEST_CASE("precipitation: the rain and the snow start with a full sky, the rain as streaks") {
    Scene rain(true, "storm");
    rain.step();  // ONE step: a prewarm has simulated the rest
    const ParticleEmitter* em = rain.em();
    REQUIRE(em != nullptr);
    CHECK(em->prewarm == doctest::Approx(em->lifetime));
    CHECK(em->velocityStretch > 0.0f);
    CHECK(rain.drops() > 1500);  // 1800 a second, 1.6 s each: about 2900 live
    // The prewarmed drops are spread over the whole fall, not all at the top.
    const ParticleEmitterState* st = rain.w.particles().find(rain.emitter());
    REQUIRE(st != nullptr);
    float lo = 1e9f, hi = -1e9f;
    for (const Particle& p : st->sim.particles) {
        lo = std::min(lo, p.pos.y);
        hi = std::max(hi, p.pos.y);
    }
    CHECK(hi - lo > 8.0f);

    Scene snow(true, "snow");
    snow.step();
    REQUIRE(snow.em() != nullptr);
    CHECK(snow.em()->prewarm == doctest::Approx(snow.em()->lifetime));
    CHECK(snow.em()->velocityStretch == 0.0f);  // a flake is a dot
    CHECK(snow.drops() > 1000);

    // The same scene fills the same way.
    Scene again(true, "storm");
    again.step();
    REQUIRE(again.drops() == rain.drops());
    const ParticleEmitterState* st2 = again.w.particles().find(again.emitter());
    for (std::size_t i = 0; i < st->sim.particles.size(); ++i) {
        CHECK(st->sim.particles[i].pos.x == st2->sim.particles[i].pos.x);
        CHECK(st->sim.particles[i].pos.y == st2->sim.particles[i].pos.y);
    }

    // The 2D look streaks too, and a look from a prefab keeps what it says (no prewarm unless it asks).
    Scene flat(false, "storm");
    flat.step();
    REQUIRE(flat.em() != nullptr);
    CHECK(flat.em()->velocityStretch > 0.0f);
    CHECK(flat.em()->subEmitters.empty());  // a 2D scene has no ground to splash on
}

namespace {

// The warnings of the "weather" category while `fn` runs.
template <class Fn>
std::vector<std::string> weather_warnings(Fn&& fn) {
    std::vector<std::string> out;
    const int sink = add_log_sink([&out](const LogEntry& e) {
        if (e.category == "weather" && e.level == LogLevel::Warn) out.push_back(e.message);
    });
    fn();
    remove_log_sink(sink);
    return out;
}

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("precipitation: precipitationLooks that does nothing warns once per key, with a did-you-mean") {
    Scene s(true, "rain");
    s.weather->precipitationLooks =
        Json::object({{"hail", "prefabs/h.prefab.json"}, {"snw", "prefabs/s.prefab.json"}, {"rain", 5}});
    const auto warnings = weather_warnings([&] { s.run(60); });
    REQUIRE(warnings.size() == 3);  // 60 steps, one warning each
    int hail = 0, snw = 0, rain = 0;
    for (const std::string& w : warnings) {
        if (has(w, "precipitationLooks.hail")) ++hail;
        if (has(w, "precipitationLooks.snw")) {
            ++snw;
            CHECK(has(w, "Did you mean 'snow'"));
        }
        if (has(w, "precipitationLooks.rain")) {
            ++rain;
            CHECK(has(w, "number"));
            CHECK(has(w, "prefabs/rain.prefab.json"));
        }
    }
    CHECK(hail == 1);
    CHECK(snw == 1);
    CHECK(rain == 1);
    REQUIRE(s.em() != nullptr);
    CHECK(s.em()->texture.empty());  // the built-in look went on

    // Not an object: one warning that says so.
    Scene t(true, "rain");
    t.weather->precipitationLooks = Json::array({"prefabs/rain.prefab.json"});
    const auto notObject = weather_warnings([&] { t.run(40); });
    REQUIRE(notObject.size() == 1);
    CHECK(has(notObject[0], "must be an object"));
    CHECK(has(notObject[0], "array"));

    // A prefab that cannot be read says what is wrong with the file, once, and not "sub-emitter".
    Scene u(true, "rain");
    u.weather->precipitationLooks = Json::object({{"rain", "prefabs/missing.prefab.json"}});
    const auto missing = weather_warnings([&] { u.run(40); });
    REQUIRE(missing.size() == 1);
    CHECK(has(missing[0], "prefabs/missing.prefab.json"));
    CHECK(has(missing[0], "cannot be read"));
    CHECK_FALSE(has(missing[0], "sub-emitter"));
}

TEST_CASE("precipitation: a new kind starts a new emitter and the drops in the air keep their look") {
    Scene s(true, "rain");
    s.run(10);
    const Entity rain = s.emitter();
    REQUIRE_FALSE(rain.is_null());
    const std::size_t rainDrops = s.drops();
    REQUIRE(rainDrops > 100);
    const float rainGravity = s.w.get<ParticleEmitter>(rain)->gravity.y;
    s.weather->state = "snow";
    s.run(2);
    const Entity snow = s.emitter();
    REQUIRE_FALSE(snow.is_null());
    CHECK(snow != rain);
    REQUIRE(s.w.alive(rain));
    CHECK_FALSE(s.w.get<ParticleEmitter>(rain)->emitting);            // it only lets its drops fall out
    CHECK(s.w.get<ParticleEmitter>(rain)->gravity.y == rainGravity);  // with the gravity they were born with
    CHECK(s.w.get<ParticleEmitter>(snow)->gravity.y > rainGravity);   // snow falls slower
    CHECK(s.w.find_by_id("weatherPrecipitation") == snow);
    s.run(100);  // five seconds: the rain's drops live under two
    s.w.flush();
    CHECK_FALSE(s.w.alive(rain));
    CHECK(s.w.alive(snow));
    // Several changes in a row do not pile up emitters.
    s.weather->state = "rain";
    s.run(1);
    s.weather->state = "snow";
    s.run(1);
    s.weather->state = "rain";
    s.run(1);
    s.w.flush();
    int emitters = 0;
    s.w.each<ParticleEmitter>([&](Entity, ParticleEmitter&) { ++emitters; });
    CHECK(emitters <= 2);  // the current one and at most one that is falling out
}

TEST_CASE("precipitation: a 2D zoom rebuilds the same emitter, in steps, not at every small change") {
    Scene s(false, "storm");
    s.run(2);
    const Entity first = s.emitter();
    s.w.get<Camera>(s.cam)->orthoSize = 100.0f;
    s.run(2);
    const float size0 = s.em()->startSize;
    CHECK(s.emitter() == first);                 // a zoom keeps the entity
    s.w.get<Camera>(s.cam)->orthoSize = 101.0f;  // 1% more: below one step, nothing is rebuilt
    s.run(2);
    CHECK(s.em()->startSize == size0);
    s.w.get<Camera>(s.cam)->orthoSize = 200.0f;  // twice as tall: rebuilt, the drops are twice as big
    s.run(2);
    CHECK(s.emitter() == first);
    CHECK(s.em()->startSize == doctest::Approx(2.0f * size0).epsilon(0.05));
}

TEST_CASE("precipitation: removing the Weather or the camera with a live emitter stops it and breaks nothing") {
    for (const bool removeCamera : {false, true}) {
        INFO((removeCamera ? "camera removed" : "Weather removed"));
        Scene s(true, "storm");
        s.run(30);
        const Entity e = s.emitter();
        REQUIRE_FALSE(e.is_null());
        REQUIRE(s.drops() > 100);
        CHECK(s.precip().cover.active());
        s.w.destroy(removeCamera ? s.cam : s.sky);
        s.w.flush();
        s.run(2);
        CHECK_FALSE(s.precip().cover.active());
        REQUIRE(s.w.alive(e));
        CHECK_FALSE(s.w.get<ParticleEmitter>(e)->emitting);
        s.run(100);  // the drops fall out and autoDestroy removes it
        s.w.flush();
        CHECK_FALSE(s.w.alive(e));
        CHECK(s.drops() == 0);
        // Back again: a new emitter is made.
        if (removeCamera) {
            s.cam = s.w.create("cam2", "cam2");
            s.w.add<Camera>(s.cam);
        } else {
            s.sky = s.w.create("sky2", "sky2");
            s.weather = &s.w.add<Weather>(s.sky);
            s.weather->state = "storm";
            s.weather->transition = 0.0f;
        }
        s.run(5);
        CHECK(s.w.alive(s.emitter()));
        CHECK(s.w.alive(s.w.find_by_id("weatherPrecipitation")));
    }
}

TEST_CASE("precipitation: a scene reload with a live emitter makes one new emitter and a fresh map") {
    Scene s(true, "storm");
    s.run(30);
    REQUIRE_FALSE(s.emitter().is_null());
    CHECK(s.precip().cover.active());
    s.w.clear();  // what a scene load does
    s.cam = s.w.create("cam", "cam");
    s.w.get<Transform>(s.cam)->position = {0, 2, 0};
    s.w.add<Camera>(s.cam);
    s.sky = s.w.create("sky", "sky");
    s.weather = &s.w.add<Weather>(s.sky);
    s.weather->state = "storm";
    s.weather->transition = 0.0f;
    s.run(5);
    REQUIRE_FALSE(s.emitter().is_null());
    CHECK(s.w.alive(s.emitter()));
    int emitters = 0;
    s.w.each<ParticleEmitter>([&](Entity, ParticleEmitter&) { ++emitters; });
    CHECK(emitters == 1);
    CHECK(s.w.find_by_id("weatherPrecipitation") == s.emitter());
    CHECK(s.drops() > 0);
}

TEST_CASE("precipitation: an origin rebase with an active map empties it, and it fills again") {
    Scene s(true, "storm");
    s.run(2);
    cover_all(s.precip().cover, 6.0f);
    CHECK(s.precip().cover.known_cells() == kPrecipGridSide * kPrecipGridSide);
    s.w.rebase({1024.0f, 0.0f, 0.0f});
    s.step();
    CHECK(s.precip().cover.active());
    CHECK(s.precip().cover.known_cells() == 0);  // the cells were positions of the old origin
    cover_all(s.precip().cover, 6.0f);
    CHECK(s.precip().cover.known_cells() == kPrecipGridSide * kPrecipGridSide);
    s.step();
    CHECK(s.precip().cover.known_cells() == kPrecipGridSide * kPrecipGridSide);  // the same origin: kept
}
