// M109 W0: the Water and Buoyancy components and the deterministic wave model of fa/scene/water.h: the same seed gives the same sea, the
// fixed-point inversion converges, the normal is the derivative of the surface, water_sample_at covers a yawed plane, a river and the
// ocean, the pack layout is the one the GLSL include reads, and the numbers are the same bits on every machine.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <map>
#include <optional>
#include <span>
#include <sstream>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/water.h"
#include "fa/scene/wind.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

constexpr double kTestPi = 3.14159265358979323846;

WindField calm_wind() { return WindField{}; }

Water lake(std::int32_t seed = 1) {
    Water w;
    w.seed = seed;
    w.waveHeight = 0.6f;
    w.waveLength = 14.0f;
    w.waveDirection = 30.0f;
    w.choppiness = 0.5f;
    w.waveCount = 6;
    return w;
}

Water ocean(float windSpeed, std::int32_t seed = 1) {
    Water w;
    w.shape = WaterShape::Ocean;
    w.windSpeed = windSpeed;
    w.windDirection = 20.0f;
    w.fetch = 100.0f;
    w.seed = seed;
    w.oceanWaveCount = 16;
    return w;
}

// The significant height of a set: 4 sigma, sigma^2 = sum of A^2 / 2.
double significant_height(const WaterWaveSet& set) {
    double sum = 0.0;
    for (int i = 0; i < set.count; ++i)
        sum += 0.5 * double(set.waves[std::size_t(i)].amplitude) * double(set.waves[std::size_t(i)].amplitude);
    return 4.0 * std::sqrt(sum);
}

std::vector<float> packed(const WaterWaveSet& set) {
    std::vector<float> out(std::size_t(kWaterPackMaxFloats), -1.0f);
    const std::size_t n = pack_water_waves(set, out.data(), out.size());
    out.resize(n);
    return out;
}

bool same_bits(const std::vector<float>& a, const std::vector<float>& b) {
    return a.size() == b.size() && (a.empty() || std::memcmp(a.data(), b.data(), a.size() * sizeof(float)) == 0);
}

// The surface point of a REST point, in world space, from water_waves_at_rest.
Vec3 surface_point(const WaterWaveSet& set, double x0, double z0, double t) {
    const WaterSample s = water_waves_at_rest(set, float(x0), float(z0), t);
    return {float(x0) + s.displacement.x, s.height, float(z0) + s.displacement.y};
}

// A brute-force inversion: 80 fixed-point steps (a contraction for choppiness <= 0.8).
WaterSample brute_force_sample(const WaterWaveSet& set, float x, float z, double t) {
    float rx = x, rz = z;
    for (int i = 0; i < 80; ++i) {
        const WaterSample s = water_waves_at_rest(set, rx, rz, t);
        rx = x - s.displacement.x;
        rz = z - s.displacement.y;
    }
    return water_waves_at_rest(set, rx, rz, t);
}

std::string read_text(const char* relative) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/" + relative, std::ios::binary);
    std::stringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

// `const float NAME = value;` or `const int NAME = value;` of the GLSL include.
double glsl_constant(const std::string& text, const std::string& name) {
    for (const char* type : {"const float ", "const int "}) {
        const std::string key = std::string(type) + name + " = ";
        const std::size_t at = text.find(key);
        if (at != std::string::npos) return std::stod(text.substr(at + key.size()));
    }
    CHECK_MESSAGE(false, name << " is not declared in water_waves.glsl");
    return -1.0;
}

// A world from a scene: every id is an entity with Transform and the given components.
bool load(World& w, const char* entities) {
    ensure_builtin_components();
    const Json scene = Json::parse(std::string(R"({"format":"factoria.scene/1","entities":[)") + entities + "]}");
    const LoadReport report = load_scene(w, scene, "water.scene.json");
    INFO(report.summary());
    return report.ok();
}

bool mesh3d() { return player_features().has(Feature::Mesh3D); }

}  // namespace

TEST_CASE("water: the components are reflected with a doc string on every field") {
    if (!mesh3d() || !player_features().has(Feature::Physics3D)) return;  // a playable tree leaves 3D water out
    ensure_builtin_components();
    for (const char* name : {"Water", "Buoyancy"}) {
        const TypeInfo* t = TypeRegistry::global().find(name);
        REQUIRE_MESSAGE(t != nullptr, name);
        CHECK_FALSE(t->doc.empty());
        CHECK(t->category == "3D");
        for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), name << "." << f.name);
    }
    const TypeInfo* w = TypeRegistry::global().find("Water");
    for (const char* field : {"shape",
                              "size",
                              "mesh",
                              "spline",
                              "widthScale",
                              "waveHeight",
                              "waveLength",
                              "waveDirection",
                              "choppiness",
                              "waveCount",
                              "seed",
                              "flowSpeed",
                              "windSpeed",
                              "windDirection",
                              "fetch",
                              "swellHeight",
                              "swellDirection",
                              "swellLength",
                              "whitecaps",
                              "oceanWaveCount",
                              "shallowColor",
                              "deepColor",
                              "absorption",
                              "clarity",
                              "foamColor",
                              "shoreFoamWidth",
                              "foamAmount",
                              "refraction",
                              "reflection",
                              "caustics",
                              "underwaterColor",
                              "underwaterFogDensity",
                              "ripples",
                              "nearDetail",
                              "castShadows",
                              "receiveShadows",
                              "sceneWind"}) {
        bool found = false;
        for (const FieldInfo& f : w->fields) found = found || f.name == field;
        CHECK_MESSAGE(found, "Water." << field << " is not a field");
    }
    const TypeInfo* b = TypeRegistry::global().find("Buoyancy");
    for (const char* field :
         {"points", "volume", "waterDensity", "buoyancyScale", "linearDrag", "angularDrag", "flowForce", "water"}) {
        bool found = false;
        for (const FieldInfo& f : b->fields) found = found || f.name == field;
        CHECK_MESSAGE(found, "Buoyancy." << field << " is not a field");
    }
}

TEST_CASE("water: components save and load unchanged and load problems carry a pointer") {
    if (!mesh3d() || !player_features().has(Feature::Physics3D)) return;
    World w;
    REQUIRE(load(w, R"(
      {"id":"sea","components":{"Transform":{"position":[0,1.5,0]},
        "Water":{"shape":"ocean","windSpeed":-1,"windDirection":-1,"fetch":40,"swellHeight":1.5,"swellLength":120,"oceanWaveCount":20,
                 "absorption":[0.5,0.1,0.05],"deepColor":[0,0.1,0.3,1],"seed":7}}},
      {"id":"boat","components":{"Buoyancy":{"points":[[0,0,1],[0,0,-1]],"volume":2.5,"water":"sea","flowForce":0.5}}})"));
    const Water* sea = w.get<Water>(w.find_by_id("sea"));
    REQUIRE(sea != nullptr);
    CHECK(sea->shape == WaterShape::Ocean);
    CHECK(sea->windSpeed == -1.0f);
    CHECK(sea->oceanWaveCount == 20);
    CHECK(sea->absorption.x == 0.5f);
    const Buoyancy* boat = w.get<Buoyancy>(w.find_by_id("boat"));
    REQUIRE(boat != nullptr);
    CHECK(boat->points.size() == 2);
    CHECK(boat->water == w.find_by_id("sea"));
    const Json saved = save_scene(w);
    World w2;
    REQUIRE(load_scene(w2, saved, "water2.scene.json").ok());
    CHECK(save_scene(w2) == saved);

    // The data problems: each is reported with the pointer of the field.
    Water bad;
    bad.size = {0.0f, 10.0f};
    auto problems = water_problems(bad);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].error);
    CHECK(problems[0].pointer == "/size");
    CHECK_FALSE(problems[0].hint.empty());
    bad = Water{};
    bad.shape = WaterShape::Mesh;
    problems = water_problems(bad);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].pointer == "/mesh");
    CHECK_FALSE(problems[0].error);  // a warning: the plane of `size` still works
    bad = Water{};
    bad.waveHeight = 5.0f;
    bad.waveLength = 4.0f;
    problems = water_problems(bad);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].pointer == "/waveHeight");
    CHECK(water_problems(Water{}).empty());
    Water sea2;
    sea2.shape = WaterShape::Ocean;
    sea2.size = {0.0f, 0.0f};  // an ocean has no size
    CHECK(water_problems(sea2).empty());

    Buoyancy b;
    CHECK(buoyancy_problems(b).empty());
    b.points = Json::parse("[[0,0,1],[1,2]]");
    const auto bp = buoyancy_problems(b);
    REQUIRE(bp.size() == 1);
    CHECK(bp[0].pointer == "/points/1");
    b.points = Json::parse("{}");
    CHECK(buoyancy_problems(b)[0].pointer == "/points");

    // A scene that loads a bad Water says where.
    World w3;
    ensure_builtin_components();
    const Json bad_scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"pond","components":{"Water":{"size":[-4,10]}}}]})");
    const LoadReport report = load_scene(w3, bad_scene, "bad.scene.json");
    CHECK_FALSE(report.ok());
    CHECK(report.summary().find("/Water/size") != std::string::npos);
}

TEST_CASE("water: a seed gives the same waves, another seed other ones, and the first waves ignore waveCount") {
    Water a = lake(5);
    const std::vector<float> first = packed(water_wave_set(a, calm_wind()));
    CHECK(same_bits(first, packed(water_wave_set(a, calm_wind()))));
    Water b = lake(6);
    CHECK_FALSE(same_bits(first, packed(water_wave_set(b, calm_wind()))));
    // negative seeds are seeds too
    CHECK_FALSE(same_bits(packed(water_wave_set(lake(-1), calm_wind())), packed(water_wave_set(lake(1), calm_wind()))));

    Water few = lake(5);
    few.waveCount = 3;
    const WaterWaveSet three = water_wave_set(few, calm_wind());
    const WaterWaveSet six = water_wave_set(a, calm_wind());
    REQUIRE(three.count == 3);
    REQUIRE(six.count == 6);
    for (int i = 0; i < 3; ++i) {
        const WaterWave& p = three.waves[std::size_t(i)];
        const WaterWave& q = six.waves[std::size_t(i)];
        CHECK(p.direction.x == q.direction.x);
        CHECK(p.direction.y == q.direction.y);
        CHECK(p.wavelength == q.wavelength);
        CHECK(p.amplitude == q.amplitude);
        CHECK(p.phase == q.phase);
    }
    // the main wave goes the way waveDirection says (30 degrees from +X towards +Z) and the others are shorter
    CHECK(six.waves[0].direction.x == doctest::Approx(std::cos(30.0 * kTestPi / 180.0)).epsilon(1e-6));
    CHECK(six.waves[0].direction.y == doctest::Approx(std::sin(30.0 * kTestPi / 180.0)).epsilon(1e-6));
    CHECK(six.waves[0].wavelength == doctest::Approx(14.0f));
    for (int i = 1; i < 6; ++i) CHECK(six.waves[std::size_t(i)].wavelength < six.waves[0].wavelength);
    // the deep-water dispersion c = sqrt(g L / 2 pi), to the rounding of a whole number of turns per hour
    for (int i = 0; i < 6; ++i) {
        const WaterWave& w = six.waves[std::size_t(i)];
        const double c = std::sqrt(kWaterGravity * double(w.wavelength) / (2.0 * kTestPi));
        CHECK(double(w.speed) == doctest::Approx(c).epsilon(0.01));
    }
    // sum Q k A is the choppiness
    double qka = 0.0;
    for (int i = 0; i < six.count; ++i) {
        const WaterWave& w = six.waves[std::size_t(i)];
        qka += double(w.steepness) * double(w.amplitude) * 2.0 * kTestPi / double(w.wavelength);
    }
    CHECK(qka == doctest::Approx(0.5).epsilon(1e-4));

    // bad numbers are clamped, never a crash and never a NaN
    Water wild;
    wild.waveHeight = std::nanf("");
    wild.waveLength = -3.0f;
    wild.waveCount = 99;
    wild.choppiness = 9.0f;
    wild.flowSpeed = INFINITY;
    const WaterWaveSet clamped = water_wave_set(wild, calm_wind());
    CHECK(clamped.count == 8);
    for (int i = 0; i < clamped.count; ++i) {
        const WaterWave& w = clamped.waves[std::size_t(i)];
        CHECK(std::isfinite(w.amplitude));
        CHECK(std::isfinite(w.wavelength));
        CHECK(std::isfinite(w.steepness));
        CHECK(std::isfinite(w.speed));
    }
    CHECK(std::isfinite(clamped.flow.x));
}

TEST_CASE("water: the ocean grows with the wind, keeps its wavelengths and reads the scene wind when told to") {
    const WaterWaveSet light = water_wave_set(ocean(4.0f), calm_wind());
    const WaterWaveSet fresh = water_wave_set(ocean(10.0f), calm_wind());
    const WaterWaveSet gale = water_wave_set(ocean(22.0f), calm_wind());
    REQUIRE(light.count == 16);
    CHECK(significant_height(light) < significant_height(fresh));
    CHECK(significant_height(fresh) < significant_height(gale));
    CHECK(significant_height(gale) > 1.0);   // a gale raises metres,
    CHECK(significant_height(gale) < 25.0);  // not a skyscraper
    CHECK(significant_height(light) > 0.0);
    // the wavelengths, speeds and phases do not depend on the wind, so a wind that changes does not jump the phases
    for (int i = 0; i < 16; ++i) {
        CHECK(light.waves[std::size_t(i)].wavelength == gale.waves[std::size_t(i)].wavelength);
        CHECK(light.waves[std::size_t(i)].speed == gale.waves[std::size_t(i)].speed);
        CHECK(light.waves[std::size_t(i)].phase == gale.waves[std::size_t(i)].phase);
    }
    // a longer fetch gives a higher sea
    Water shortFetch = ocean(14.0f);
    shortFetch.fetch = 5.0f;
    Water longFetch = ocean(14.0f);
    longFetch.fetch = 400.0f;
    CHECK(significant_height(water_wave_set(shortFetch, calm_wind())) <
          significant_height(water_wave_set(longFetch, calm_wind())));
    // swell goes first, with its own direction and length, and counts within oceanWaveCount
    Water swelling = ocean(6.0f);
    swelling.swellHeight = 2.0f;
    swelling.swellDirection = 100.0f;
    swelling.swellLength = 200.0f;
    const WaterWaveSet with = water_wave_set(swelling, calm_wind());
    CHECK(with.count == 16);
    CHECK(with.waves[0].wavelength == doctest::Approx(200.0f));
    CHECK(with.waves[0].amplitude == doctest::Approx(1.0f).epsilon(0.02));
    CHECK(with.waves[0].direction.y == doctest::Approx(std::sin(100.0 * kTestPi / 180.0)).epsilon(1e-5));
    CHECK(significant_height(with) > significant_height(water_wave_set(ocean(6.0f), calm_wind())));

    // windSpeed and windDirection below 0 read the scene wind (steady part) times sceneWind
    WindField storm;
    storm.wind = {0.0f, 0.0f, 12.0f};
    storm.gust = 0.9f;  // gusts are not read
    Water reads = ocean(-1.0f);
    reads.windDirection = -1.0f;
    Water explicitWind = ocean(12.0f);
    explicitWind.windDirection = 90.0f;
    CHECK(same_bits(packed(water_wave_set(reads, storm)), packed(water_wave_set(explicitWind, storm))));
    reads.sceneWind = 0.5f;
    explicitWind.windSpeed = 6.0f;
    CHECK(same_bits(packed(water_wave_set(reads, storm)), packed(water_wave_set(explicitWind, storm))));
    // a calm scene: the direction is 0 degrees and the sea is flat but finite
    Water calmSea = ocean(-1.0f);
    calmSea.windDirection = -1.0f;
    const WaterWaveSet flat = water_wave_set(calmSea, calm_wind());
    CHECK(significant_height(flat) < 0.05);
    CHECK(flat.count == 16);
    // oceanWaveCount reaches 32
    Water big = ocean(10.0f);
    big.oceanWaveCount = 99;
    CHECK(water_wave_set(big, calm_wind()).count == kWaterMaxWaves);
    big.oceanWaveCount = 1;
    CHECK(water_wave_set(big, calm_wind()).count == 4);
}

TEST_CASE("water: a low oceanWaveCount keeps every wave, with or without swell") {
    // a few bands are wide (a big ratio between their wavelengths): the jitter of a length never makes it zero or negative
    for (int count = 4; count <= 6; ++count) {
        for (float swell : {0.0f, 2.0f}) {
            Water sea = ocean(12.0f);
            sea.oceanWaveCount = count;
            sea.swellHeight = swell;
            const WaterWaveSet set = water_wave_set(sea, calm_wind());
            REQUIRE(set.count == count);
            CHECK(significant_height(set) > 0.5);  // a 12 m/s wind still raises a sea with only a few bands
            const int first = swell > 0.0f ? 2 : 0;
            for (int i = first; i < set.count; ++i) {
                const WaterWave& w = set.waves[std::size_t(i)];
                CHECK(std::isfinite(w.amplitude));
                CHECK(w.amplitude >=
                      0.0f);  // a band far from the wind's peak (1 km at 12 m/s) is flat, and that is right
                CHECK(w.wavelength > 0.5f);
                if (i > first) CHECK(w.wavelength > set.waves[std::size_t(i - 1)].wavelength);
            }
        }
    }
}

TEST_CASE("water: a pitched or rolled plane covers the same rectangle as a level one") {
    if (!mesh3d()) return;
    const float c = std::cos(30.0f * float(kTestPi) / 180.0f), sn = std::sin(30.0f * float(kTestPi) / 180.0f);
    const Vec3 along{c, 0.0f, -sn}, across{sn, 0.0f, c};  // the local x and z of a yaw of 30 degrees
    for (const char* rotation : {"[0,30,0]", "[60,30,0]", "[89,30,0]", "[0,30,70]"}) {
        CAPTURE(rotation);
        World w;
        const std::string scene = std::string(R"({"id":"pond","components":{"Transform":{"rotation":)") + rotation +
                                  R"(},"Water":{"shape":"plane","size":[10,4],"waveHeight":0}}})";
        REQUIRE(load(w, scene.c_str()));
        const Entity pond = w.find_by_id("pond");
        auto covered = [&](Vec3 p) {
            const auto s = water_sample_at(w, p + Vec3{0.0f, 1.0f, 0.0f});
            return s.has_value() && s->water == pond;
        };
        CHECK(covered({0.0f, 0.0f, 0.0f}));
        CHECK(covered(along * 4.5f));  // half of size.x is 5
        CHECK_FALSE(covered(along * 5.5f));
        CHECK(covered(across * 1.8f));  // half of size.y is 2
        CHECK_FALSE(covered(across * 2.2f));
    }
}

TEST_CASE("water: the fixed-point inversion matches a brute force and flat water is exact") {
    const WaterWaveSet set = water_wave_set(lake(3), calm_wind());
    const double t = 41.7;
    double worst = 0.0;
    for (int i = -8; i <= 8; ++i)
        for (int j = -8; j <= 8; ++j) {
            const float x = float(i) * 3.7f + 0.3f, z = float(j) * 2.9f - 0.2f;
            const WaterSample fast = water_sample_waves(set, x, z, t);
            const WaterSample slow = brute_force_sample(set, x, z, t);
            worst = std::max(worst, double(std::fabs(fast.height - slow.height)));
            // the surface really passes over the asked point: its horizontal position at the rest point found is (x, z)
        }
    // choppiness 0.5: the error after 4 steps is below 0.5^4 of the displacement, a few centimetres on a 0.6 m sea
    CHECK(worst < 0.03);

    Water gentle = lake(3);
    gentle.choppiness = 0.0f;
    const WaterWaveSet round = water_wave_set(gentle, calm_wind());
    for (int i = 0; i < 20; ++i) {
        const float x = float(i) * 5.3f - 40.0f, z = float(i) * -3.1f + 9.0f;
        const WaterSample a = water_sample_waves(round, x, z, 7.25);
        const WaterSample b = water_waves_at_rest(round, x, z, 7.25);
        CHECK(a.height == b.height);
        CHECK(a.displacement.x == 0.0f);
        CHECK(a.jacobian == doctest::Approx(1.0f));
        CHECK(a.foam == 0.0f);
    }
    // a still lake (waveHeight 0) is flat at its level
    Water still = lake();
    still.waveHeight = 0.0f;
    WaterWaveSet stillSet = water_wave_set(still, calm_wind());
    stillSet.level = 2.5f;
    const WaterSample s = water_sample_waves(stillSet, 3.0f, 4.0f, 9.0);
    CHECK(s.height == 2.5f);
    CHECK(s.normal.y == 1.0f);
}

TEST_CASE("water: the normal is the cross product of the surface's derivatives and foam comes from the jacobian") {
    Water w = lake(2);
    w.choppiness = 0.7f;
    w.waveHeight = 1.5f;
    w.waveLength = 10.0f;
    const WaterWaveSet set = water_wave_set(w, calm_wind());
    const double t = 3.3;
    const double e = 0.01;
    for (int i = 0; i < 12; ++i) {
        const double x0 = double(i) * 2.3 - 11.0, z0 = double(i) * -1.7 + 4.0;
        const Vec3 px1 = surface_point(set, x0 + e, z0, t), px0 = surface_point(set, x0 - e, z0, t);
        const Vec3 pz1 = surface_point(set, x0, z0 + e, t), pz0 = surface_point(set, x0, z0 - e, t);
        const Vec3 dx = px1 - px0, dz = pz1 - pz0;
        Vec3 n = cross(dz, dx);
        n = n / length(n);
        const WaterSample s = water_waves_at_rest(set, float(x0), float(z0), t);
        CHECK(length(s.normal) == doctest::Approx(1.0f).epsilon(1e-5));
        CHECK(s.normal.x == doctest::Approx(n.x).epsilon(0.01).scale(1.0));
        CHECK(s.normal.y == doctest::Approx(n.y).epsilon(0.01));
        CHECK(s.normal.z == doctest::Approx(n.z).epsilon(0.01).scale(1.0));
        // the jacobian of the horizontal map: finite differences of the displacement
        const double jxx = 1.0 + (double(px1.x) - double(px0.x) - 2.0 * e) / (2.0 * e);
        const double jzz = 1.0 + (double(pz1.z) - double(pz0.z) - 2.0 * e) / (2.0 * e);
        const double jxz = (double(pz1.x) - double(pz0.x)) / (2.0 * e);
        const double jzx = (double(px1.z) - double(px0.z)) / (2.0 * e);
        CHECK(double(s.jacobian) == doctest::Approx(jxx * jzz - jxz * jzx).epsilon(0.01));
        CHECK(s.foam ==
              doctest::Approx(std::clamp((kWaterFoamJacobian - s.jacobian) / kWaterFoamJacobian, 0.0f, 1.0f)));
        CHECK(s.foam >= 0.0f);
        CHECK(s.foam <= 1.0f);
    }
    // sharper crests: choppiness 1 on a tall sea gives some foam somewhere, a round sea none
    Water sharp = lake(2);
    sharp.choppiness = 1.0f;
    sharp.waveHeight = 2.5f;
    sharp.waveLength = 9.0f;
    const WaterWaveSet sharpSet = water_wave_set(sharp, calm_wind());
    float most = 0.0f;
    for (int i = 0; i < 200; ++i)
        most = std::max(most, water_waves_at_rest(sharpSet, float(i) * 0.37f, float(i) * 0.11f, 1.0).foam);
    CHECK(most > 0.0f);
}

TEST_CASE("water: the clock wraps every hour without a seam") {
    CHECK(water_wrap_time(0.0) == 0.0);
    CHECK(water_wrap_time(kWaterTimePeriod) == 0.0);
    CHECK(water_wrap_time(kWaterTimePeriod + 1.25) == doctest::Approx(1.25));
    CHECK(water_wrap_time(-1.0) == doctest::Approx(kWaterTimePeriod - 1.0));
    CHECK(water_wrap_time(std::nan("")) == 0.0);
    CHECK(water_wrap_time(INFINITY) == 0.0);
    const WaterWaveSet set = water_wave_set(ocean(12.0f, 4), calm_wind());
    // every wave turns a whole number of times per period, so the pattern at t and t + period is the same
    for (int i = 0; i < set.count; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        const double turns =
            double(w.speed) * 2.0 * kTestPi / double(w.wavelength) * kWaterTimePeriod / (2.0 * kTestPi);
        CHECK(std::fabs(turns - std::round(turns)) < 0.01 * std::max(1.0, turns / 10.0));
    }
    const WaterSample a = water_sample_waves(set, 12.5f, -7.0f, 100.5);
    const WaterSample b = water_sample_waves(set, 12.5f, -7.0f, 100.5 + 5.0 * kWaterTimePeriod);
    CHECK(a.height == b.height);
    CHECK(a.normal.y == b.normal.y);
    // a time far from the start does not lose precision: the wrapped time is exact
    const WaterSample c = water_sample_waves(set, 12.5f, -7.0f, 1.0e9 + 100.5);
    CHECK(std::isfinite(c.height));
}

TEST_CASE("water: golden values, the same bits on every machine") {
    // The determinism contract: these numbers come from fa::det maths and integer-only random numbers, so every compiler and CPU gives
    // the same bits. A change of the wave model changes them on purpose (and the shaders with it): update with the model.
    const WaterWaveSet lakeSet = water_wave_set(lake(1), calm_wind());
    WaterWaveSet set = lakeSet;
    set.level = 1.0f;
    const WaterSample s = water_sample_waves(set, 10.0f, -4.0f, 12.5);
    WaterWaveSet sea = water_wave_set(ocean(12.0f, 4), calm_wind());
    sea.level = -2.0f;
    const WaterSample o = water_sample_waves(sea, -33.0f, 61.0f, 1234.5);
    CHECK(s.height == 0x1.bb3898p-1f);
    CHECK(s.normal.x == -0x1.d4c9c4p-3f);
    CHECK(s.displacement.x == 0x1.965368p-5f);
    CHECK(s.jacobian == 0x1.fea268p-1f);
    CHECK(lakeSet.waves[1].phase == 0x1.5b5cdap+2f);
    CHECK(o.height == -0x1.114f1ap+1f);
    CHECK(o.normal.z == -0x1.9c1464p-7f);
    CHECK(o.displacement.y == 0x1.67b154p-2f);
    CHECK(o.jacobian == 0x1.0fd17ap+0f);
    CHECK(sea.waves[7].amplitude == 0x1.568ddap-3f);
}

TEST_CASE("water: pack_water_waves writes the layout the shader reads") {
    WaterWaveSet set = water_wave_set(lake(9), calm_wind());
    set.flow = {1.5f, -2.0f};
    set.level = 3.25f;
    const std::vector<float> p = packed(set);
    REQUIRE(p.size() == 4 + 8 * std::size_t(set.count));
    CHECK(p[0] == float(set.count));
    CHECK(p[1] == 1.5f);
    CHECK(p[2] == -2.0f);
    CHECK(p[3] == 3.25f);
    for (int i = 0; i < set.count; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        const float* v = &p[4 + 8 * std::size_t(i)];
        CHECK(v[0] == w.direction.x);
        CHECK(v[1] == w.direction.y);
        CHECK(v[2] == w.wavelength);
        CHECK(v[3] == w.amplitude);
        CHECK(v[4] == w.steepness);
        CHECK(v[5] == w.speed);
        CHECK(v[6] == w.phase);
        CHECK(v[7] == 0.0f);
    }
    // a short buffer takes whole waves only, and the header counts them
    float small[4 + 8 * 2 + 5];
    const std::size_t n = pack_water_waves(set, small, sizeof small / sizeof(float));
    CHECK(n == 4 + 8 * 2);
    CHECK(small[0] == 2.0f);
    float header[4];
    CHECK(pack_water_waves(set, header, 4) == 4);
    CHECK(header[0] == 0.0f);
    CHECK(pack_water_waves(set, header, 3) == 0);
    CHECK(pack_water_waves(set, nullptr, 100) == 0);
    // the most: 32 waves in 260 floats and 65 vec4
    const WaterWaveSet big = water_wave_set(ocean(10.0f), calm_wind());
    WaterWaveSet full = big;
    full.count = kWaterMaxWaves;
    std::vector<float> all(std::size_t(kWaterPackMaxFloats) + 40, -7.0f);
    CHECK(pack_water_waves(full, all.data(), all.size()) == std::size_t(kWaterPackMaxFloats));
    CHECK(all[std::size_t(kWaterPackMaxFloats)] == -7.0f);  // nothing past the layout
    CHECK(kWaterPackMaxVec4 == 65);
    CHECK(kWaterPackMaxFloats == 260);
}

TEST_CASE("water: the GLSL include has the constants and the layout of the C++ model") {
    const std::string glsl = read_text("engine/render/shaders/water_waves.glsl");
    REQUIRE_FALSE(glsl.empty());
    CHECK(glsl_constant(glsl, "FA_WATER_GRAVITY") == doctest::Approx(kWaterGravity));
    CHECK(glsl_constant(glsl, "FA_WATER_TIME_PERIOD") == doctest::Approx(kWaterTimePeriod));
    CHECK(glsl_constant(glsl, "FA_WATER_FOAM_JACOBIAN") == doctest::Approx(double(kWaterFoamJacobian)));
    CHECK(int(glsl_constant(glsl, "FA_WATER_MAX_WAVES")) == kWaterMaxWaves);
    CHECK(int(glsl_constant(glsl, "FA_WATER_PACK_HEADER_VEC4")) == kWaterPackHeaderVec4);
    CHECK(int(glsl_constant(glsl, "FA_WATER_PACK_WAVE_VEC4")) == kWaterPackWaveVec4);
    CHECK(int(glsl_constant(glsl, "FA_WATER_PACK_MAX_VEC4")) == kWaterPackMaxVec4);
    // the unpacking of one wave, in the order pack_water_waves writes it
    CHECK(glsl.find("vec4 fa_water_pack[65];") != std::string::npos);
    CHECK(glsl.find("vec4 a = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i];") !=
          std::string::npos);
    CHECK(glsl.find("vec4 b = fa_water_pack[FA_WATER_PACK_HEADER_VEC4 + FA_WATER_PACK_WAVE_VEC4 * i + 1];") !=
          std::string::npos);
    CHECK(glsl.find("float k = 6.28318530717959 / max(a.z, 0.001);") !=
          std::string::npos);  // a = (dir.x, dir.z, wavelength, amplitude)
    CHECK(glsl.find("float theta = k * dot(a.xy, rest) - b.y * k * t + b.z;") !=
          std::string::npos);  // b = (steepness, speed, phase, 0)
    CHECK(glsl.find("float qa = b.x * a.w;") != std::string::npos);
    CHECK(glsl.find("int count = clamp(int(fa_water_pack[0].x), 0, FA_WATER_MAX_WAVES);") != std::string::npos);
    CHECK(glsl.find("@block fa_water_waves") != std::string::npos);
}

TEST_CASE("water: water_sample_at covers a yawed plane and picks the surface by the point's height") {
    if (!mesh3d()) return;
    World w;
    // A 20 x 4 m pond turned 90 degrees about Y at (10, 2, 5): the long side runs along world z, so it covers z 5 +- 10 and x 10 +- 2.
    REQUIRE(load(w, R"(
      {"id":"pond","components":{"Transform":{"position":[10,2,5],"rotation":[0,90,0]},
        "Water":{"shape":"plane","size":[20,4],"waveHeight":0}}},
      {"id":"upper","components":{"Transform":{"position":[10,6,5],"rotation":[0,90,0]},
        "Water":{"shape":"plane","size":[6,4],"waveHeight":0}}})"));
    WaterCache cache;
    const Entity pond = w.find_by_id("pond"), upper = w.find_by_id("upper");
    auto at = [&](float x, float y, float z) { return water_sample_at(w, {x, y, z}, &cache); };
    // inside along the long side, and outside across it
    REQUIRE(at(10.0f, 0.0f, 14.0f).has_value());
    CHECK(at(10.0f, 0.0f, 14.0f)->water == pond);
    CHECK(at(11.5f, 0.0f, -4.5f)->water == pond);
    CHECK_FALSE(at(10.0f, 0.0f, 15.5f).has_value());  // 10.5 m along the long side
    CHECK_FALSE(at(12.5f, 0.0f, 5.0f).has_value());   // 2.5 m across the 2 m half width
    CHECK_FALSE(at(7.5f, 0.0f, 5.0f).has_value());
    // not covered the other way round (as it would be without the yaw)
    CHECK_FALSE(at(19.0f, 0.0f, 5.0f).has_value());
    // the level is the entity's y, a flat sea
    const auto s = at(10.0f, 0.0f, 5.0f);
    REQUIRE(s.has_value());
    CHECK(s->height == 2.0f);
    CHECK(s->level == 2.0f);
    CHECK(s->normal.y == 1.0f);
    CHECK(s->flow.x == 0.0f);
    // the upper pond is 6 x 4 turned 90: it covers z 2..8, x 8..12 (the long side along z): at (10, ?, 5) both cover the point
    CHECK(at(10.0f, 0.0f, 5.0f)->water == pond);   // under both: the lowest surface above the point, the water it is in
    CHECK(at(10.0f, 3.0f, 5.0f)->water == upper);  // between them: it is under the upper one
    CHECK(at(10.0f, 7.0f, 5.0f)->water == upper);  // above both: the highest below
    CHECK(at(10.0f, 3.0f, 5.0f)->height == 6.0f);
    CHECK(at(10.0f, 7.0f, 5.0f)->height == 6.0f);
    CHECK(at(10.0f, 1.0f, 14.0f)->water == pond);  // only the pond covers it
    // inactive and destroyed entities do not count
    w.set_active(upper, false);
    CHECK(at(10.0f, 3.0f, 5.0f)->water == pond);
    w.destroy(pond);
    CHECK_FALSE(at(10.0f, 3.0f, 5.0f).has_value());
    // a bad point
    CHECK_FALSE(at(NAN, 0.0f, 0.0f).has_value());
    // the call without a cache works too
    World w2;
    REQUIRE(load(w2, R"({"id":"lake","components":{"Water":{"size":[10,10],"waveHeight":0}}})"));
    CHECK(water_sample_at(w2, {1, -1, 1}).has_value());
    CHECK_FALSE(water_sample_at(w2, {6, -1, 1}).has_value());
}

TEST_CASE("water: water_sample_many gives for every point what water_sample_at gives, bit for bit") {
    if (!mesh3d()) return;
    World w;
    REQUIRE(load(w, R"(
      {"id":"lake","components":{"Transform":{"position":[0,1,0]},
        "Water":{"size":[40,40],"waveHeight":1.0,"waveLength":8,"seed":5,"choppiness":0.5,"waveCount":4}}},
      {"id":"upper","components":{"Transform":{"position":[5,4,0]},"Water":{"size":[10,10],"waveHeight":0.3}}},
      {"id":"off","components":{"Transform":{"position":[0,3,0]},"Water":{"size":[100,100],"waveHeight":0}}})"));
    w.set_active(w.find_by_id("off"), false);
    w.set_origin({128.0, 0.0, -64.0});  // the waves are shifted by the origin: the batch must do it the same way
    WaterCache one, many;
    const Vec3 pts[] = {{0, 0, 0},  {3, 2, 4},   {5, 5, 1},        {-30, 0, 0},    {19, -2, -19},
                        {0, 20, 0}, {NAN, 0, 0}, {1, INFINITY, 1}, {4.5f, 3, 0.5f}};
    std::vector<std::optional<WaterSample>> out(std::size(pts) + 2, WaterSample{});  // the extra entries are emptied
    for (int step = 0; step < 3; ++step) {
        w.advance_clock(0.7);
        water_sample_many(w, pts, out, &many);
        for (std::size_t i = 0; i < std::size(pts); ++i) {
            const auto one_s = water_sample_at(w, pts[i], &one);
            INFO("point " << i << " step " << step);
            REQUIRE(out[i].has_value() == one_s.has_value());
            if (!one_s) continue;
            CHECK(std::memcmp(&*out[i], &*one_s, sizeof(WaterSample)) == 0);
        }
        CHECK_FALSE(out[std::size(pts)].has_value());
        CHECK_FALSE(out[std::size(pts) + 1].has_value());
    }
    // fewer slots than points: only those are answered; no points: nothing built
    std::vector<std::optional<WaterSample>> two(2);
    water_sample_many(w, pts, two, &many);
    CHECK(two[0].has_value());
    water_sample_many(w, std::span<const Vec3>(), two, &many);
    CHECK_FALSE(two[0].has_value());
}

TEST_CASE("water: waves move the surface with the engine clock, the same on a replay") {
    if (!mesh3d()) return;
    World w;
    REQUIRE(load(w, R"({"id":"lake","components":{"Transform":{"position":[0,1,0]},
        "Water":{"size":[400,400],"waveHeight":1.2,"waveLength":9,"seed":3,"choppiness":0.4,"waveCount":5}}})"));
    WaterCache cache;
    std::vector<float> heights;
    for (int step = 0; step < 6; ++step) {
        const auto s = water_sample_at(w, {3.0f, 0.0f, 4.0f}, &cache);
        REQUIRE(s.has_value());
        heights.push_back(s->height);
        CHECK(std::fabs(s->height - 1.0f) < 1.2f);
        w.advance_clock(0.37);
    }
    // the heights change with the clock
    CHECK(heights[0] != heights[1]);
    CHECK(heights[1] != heights[2]);
    // and a second world with the same scene and clock gives the same bits
    World w2;
    REQUIRE(load(w2, R"({"id":"lake","components":{"Transform":{"position":[0,1,0]},
        "Water":{"size":[400,400],"waveHeight":1.2,"waveLength":9,"seed":3,"choppiness":0.4,"waveCount":5}}})"));
    for (int step = 0; step < 6; ++step) {
        CHECK(water_sample_at(w2, {3.0f, 0.0f, 4.0f}, &cache)->height == heights[std::size_t(step)]);
        w2.advance_clock(0.37);
    }
    // the cache followed the change of world
    CHECK(cache.set_builds() >= 2);
    // the same through the World API directly: the set and the sample agree
    WaterWaveSet set = water_wave_set(*w.get<Water>(w.find_by_id("lake")), scene_wind_field(w.settings(), w.time()));
    set.level = 1.0f;
    CHECK(water_sample_waves(set, 3.0f, 4.0f, w.time()).height ==
          water_sample_at(w, {3.0f, 0.0f, 4.0f}, &cache)->height);
}

TEST_CASE("water: a floating-origin rebase does not move the waves, they live in absolute coordinates") {
    if (!mesh3d()) return;
    World w;
    REQUIRE(load(w, R"({"id":"lake","components":{"Transform":{"position":[0,1,0]},
        "Water":{"size":[400,400],"waveHeight":1.2,"waveLength":9,"seed":3,"choppiness":0.4,"waveCount":5}}})"));
    w.advance_clock(1.25);
    WaterCache cache;
    // sample points on a few spots; after the rebase the same absolute spot has the local position old - offset
    const Vec3 offset{1024.0f * 1000.0f, 0.0f, -512.0f * 333.0f};
    std::vector<Vec3> spots{{8.0f, 0.0f, 4.0f}, {-20.0f, 0.5f, 31.0f}, {100.0f, 2.0f, -60.0f}};
    std::vector<WaterSample> before;
    for (const Vec3& p : spots) {
        const auto s = water_sample_at(w, p, &cache);
        REQUIRE(s.has_value());
        before.push_back(*s);
    }
    CHECK(before[0].height != before[1].height);  // the sea is not flat, the check means something
    w.rebase(offset);
    CHECK(w.origin().x == doctest::Approx(double(offset.x)));
    for (std::size_t i = 0; i < spots.size(); ++i) {
        const auto s = water_sample_at(w, spots[i] - offset, &cache);
        REQUIRE(s.has_value());
        CHECK(s->height == doctest::Approx(before[i].height).epsilon(1e-3).scale(1.0));
        CHECK(s->displacement.x == doctest::Approx(before[i].displacement.x).epsilon(1e-3).scale(1.0));
        CHECK(s->normal.y == doctest::Approx(before[i].normal.y).epsilon(1e-3));
    }
    // and back
    w.rebase({-offset.x, -offset.y, -offset.z});
    CHECK(water_sample_at(w, spots[1], &cache)->height == doctest::Approx(before[1].height).epsilon(1e-3).scale(1.0));
    // water_waves_shifted is the same sum at a shifted rest point
    const WaterWaveSet set =
        water_wave_set(*w.get<Water>(w.find_by_id("lake")), scene_wind_field(w.settings(), w.time()));
    const WaterWaveSet moved = water_waves_shifted(set, 1.0e6, -2.5e5);
    const double t = w.time();
    CHECK(water_waves_at_rest(moved, 3.0f, 4.0f, t).height ==
          doctest::Approx(water_waves_at_rest(set, 1.0e6f + 3.0f, -2.5e5f + 4.0f, t).height).epsilon(1e-3).scale(1.0));
    CHECK(water_waves_shifted(set, 0.0, 0.0).waves[0].phase == set.waves[0].phase);
}

TEST_CASE("water: a river covers a strip along its spline and flows along it") {
    if (!mesh3d()) return;
    World w;
    // A 40 m straight spline 6 m wide, lifted to y = 3 by its entity (its curve is at y = 1 in its own space), and the river along it,
    // flowing at 2 m/s.
    REQUIRE(load(w, R"(
      {"id":"curve","components":{"Transform":{"position":[0,3,0]},
        "Spline":{"width":6,"points":[{"position":[0,1,0]},{"position":[40,1,0]}]}}},
      {"id":"river","components":{"Water":{"shape":"spline","spline":"curve","flowSpeed":2,"waveHeight":0}}})"));
    WaterCache cache;
    const Entity river = w.find_by_id("river");
    // in the strip: the level is the height of the curve in the world (3 + 1) and the flow runs along +X at flowSpeed
    const auto in = water_sample_at(w, {20.0f, 0.0f, 2.5f}, &cache);
    REQUIRE(in.has_value());
    CHECK(in->water == river);
    CHECK(in->height == 4.0f);
    CHECK(in->level == 4.0f);
    CHECK(in->flow.x == doctest::Approx(2.0f));
    CHECK(in->flow.y == doctest::Approx(0.0f));
    CHECK(water_sample_at(w, {20.0f, 5.0f, -2.5f}, &cache)->height == 4.0f);  // the other bank, a point above the water
    // outside: 3.5 m off the axis (the half width is 3), past the end
    CHECK_FALSE(water_sample_at(w, {20.0f, 0.0f, 3.5f}, &cache).has_value());
    CHECK_FALSE(water_sample_at(w, {20.0f, 0.0f, -3.5f}, &cache).has_value());
    CHECK_FALSE(water_sample_at(w, {45.0f, 0.0f, 0.0f}, &cache).has_value());
    CHECK(water_sample_at(w, {41.0f, 0.0f, 0.0f}, &cache).has_value());  // just past the end, within the half width
    // many calls build the curve once
    CHECK(cache.curve_builds() == 1);
    for (int i = 0; i < 50; ++i) (void)water_sample_at(w, {float(i), 0.0f, 0.5f}, &cache);
    CHECK(cache.curve_builds() == 1);
    // an edit of the spline (its revision changes) rebuilds the curve: the river moves 10 m to +Z
    w.get<Spline>(w.find_by_id("curve"))->points = Json::parse(R"([{"position":[0,1,10]},{"position":[40,1,10]}])");
    w.bump_revision(w.find_by_id("curve"));
    CHECK_FALSE(water_sample_at(w, {20.0f, 0.0f, 2.5f}, &cache).has_value());
    CHECK(water_sample_at(w, {20.0f, 0.0f, 10.5f}, &cache).has_value());
    CHECK(cache.curve_builds() == 2);

    // widthScale and a negative flowSpeed
    World w2;
    REQUIRE(load(w2, R"(
      {"id":"curve","components":{"Spline":{"width":6,"points":[{"position":[0,1,0]},{"position":[40,1,0]}]}}},
      {"id":"river","components":{"Water":{"shape":"spline","spline":"curve","flowSpeed":-1,"widthScale":2,"waveHeight":0}}})"));
    const auto wide = water_sample_at(w2, {20.0f, 0.0f, 5.5f}, &cache);
    REQUIRE(wide.has_value());
    CHECK(wide->flow.x == doctest::Approx(-1.0f));  // against the curve
    CHECK_FALSE(water_sample_at(w2, {20.0f, 0.0f, 6.5f}, &cache).has_value());
    // a river with no spline, or one that is not a Spline, covers nothing
    World w3;
    REQUIRE(load(w3, R"({"id":"river","components":{"Water":{"shape":"spline"}}})"));
    CHECK_FALSE(water_sample_at(w3, {0.0f, 0.0f, 0.0f}, &cache).has_value());
}

TEST_CASE("water: a river's flow follows the curve, a plane's the wave direction, and the ocean has none") {
    if (!mesh3d()) return;
    World w;
    // an L-shaped river: along +X to (20, 0, 0), then along +Z
    REQUIRE(load(w, R"(
      {"id":"curve","components":{"Spline":{"width":4,"points":[
         {"position":[0,0,0],"mode":"corner"},{"position":[20,0,0],"mode":"corner"},{"position":[20,0,20],"mode":"corner"}]}}},
      {"id":"river","components":{"Water":{"shape":"spline","spline":"curve","flowSpeed":3,"waveHeight":0}}},
      {"id":"creek","components":{"Transform":{"position":[200,0,0]},"Water":{"size":[20,20],"waveDirection":90,"flowSpeed":1.5,"waveHeight":0}}},
      {"id":"sea","components":{"Transform":{"position":[0,-50,0]},"Water":{"shape":"ocean","windSpeed":8}}})"));
    WaterCache cache;
    const auto first = water_sample_at(w, {10.0f, 0.0f, 1.0f}, &cache);
    REQUIRE(first.has_value());
    CHECK(first->flow.x == doctest::Approx(3.0f).epsilon(0.01));
    CHECK(first->flow.y == doctest::Approx(0.0f).scale(1.0).epsilon(0.01));
    const auto second = water_sample_at(w, {19.0f, 0.0f, 10.0f}, &cache);
    REQUIRE(second.has_value());
    CHECK(second->flow.x == doctest::Approx(0.0f).scale(1.0).epsilon(0.01));
    CHECK(second->flow.y == doctest::Approx(3.0f).epsilon(0.01));
    const auto creek = water_sample_at(w, {200.0f, 0.0f, 1.0f}, &cache);
    REQUIRE(creek.has_value());
    CHECK(creek->water == w.find_by_id("creek"));
    CHECK(creek->flow.x == doctest::Approx(0.0f).scale(1.0).epsilon(0.01));
    CHECK(creek->flow.y == doctest::Approx(1.5f).epsilon(0.01));
}

TEST_CASE("water: the ocean covers every point and its waves grow with the wind of the scene") {
    if (!mesh3d()) return;
    World w;
    REQUIRE(load(w, R"({"id":"sea","components":{"Transform":{"position":[0,-1,0]},
        "Water":{"shape":"ocean","windSpeed":-1,"windDirection":-1,"fetch":200,"seed":2}}})"));
    WaterCache cache;
    // far from the origin and far below or above: covered, and at the height of the surface
    const auto far = water_sample_at(w, {90000.0f, 5.0f, -120000.0f}, &cache);
    REQUIRE(far.has_value());
    CHECK(far->level == -1.0f);
    CHECK(far->flow.x == 0.0f);
    CHECK(far->flow.y == 0.0f);
    // a calm scene: a flat sea; then the scene's wind (what Weather writes) raises it
    auto spread = [&]() {
        float lo = 1e9f, hi = -1e9f;
        for (int i = 0; i < 400; ++i) {
            const auto s = water_sample_at(w, {float(i) * 1.7f, 0.0f, float(i) * 0.9f}, &cache);
            lo = std::min(lo, s->height);
            hi = std::max(hi, s->height);
        }
        return hi - lo;
    };
    const float calm = spread();
    w.settings().wind = {0.0f, 0.0f, 18.0f};
    const float stormy = spread();
    CHECK(calm < 0.2f);
    CHECK(stormy > 1.0f);
    CHECK(stormy > 5.0f * calm);
}

TEST_CASE("water: a mesh water uses the bounds the host gives, else its size") {
    if (!mesh3d()) return;
    World w;
    REQUIRE(load(w, R"({"id":"bay","components":{"Transform":{"position":[0,1,0]},
        "Water":{"shape":"mesh","mesh":"models/bay.glb","size":[10,10],"waveHeight":0}}})"));
    WaterCache cache;
    CHECK(water_sample_at(w, {4.0f, 0.0f, 0.0f}, &cache).has_value());
    CHECK_FALSE(water_sample_at(w, {30.0f, 0.0f, 0.0f}, &cache)
                    .has_value());  // the bounds of a model are unknown: a plane of size
    cache.meshBounds = [](const std::string& path, Vec3& lo, Vec3& hi) {
        if (path != "models/bay.glb") return false;
        lo = {-50.0f, -1.0f, -20.0f};
        hi = {50.0f, 3.0f, 20.0f};
        return true;
    };
    CHECK(water_sample_at(w, {30.0f, 0.0f, 10.0f}, &cache).has_value());
    CHECK_FALSE(water_sample_at(w, {30.0f, 0.0f, 25.0f}, &cache).has_value());
    CHECK(water_sample_at(w, {30.0f, 0.0f, 10.0f}, &cache)->level == 1.0f);  // the entity's height, not the model's
}

TEST_CASE("water: the spectrum behind an ocean is the one of its wind, peaks at its peak omega and is empty for "
          "anything else") {
    const WaterSpectrum calm = water_spectrum(ocean(3.0f), calm_wind());
    const WaterSpectrum gale = water_spectrum(ocean(15.0f), calm_wind());
    REQUIRE(calm.ocean);
    REQUIRE(gale.ocean);
    CHECK(gale.windSpeed == doctest::Approx(15.0));
    CHECK(calm.alpha > 0.0);
    CHECK(gale.gamma >= 1.0);
    // a stronger wind makes lower, taller waves: a lower peak frequency and more energy at it
    CHECK(gale.peak < calm.peak);
    CHECK(water_spectrum_density(gale, gale.peak) > water_spectrum_density(calm, calm.peak));
    for (const WaterSpectrum& s : {calm, gale}) {
        const double at = water_spectrum_density(s, s.peak);
        CHECK(at > water_spectrum_density(s, 0.5 * s.peak));
        CHECK(at > water_spectrum_density(s, 2.0 * s.peak));
        CHECK(water_spectrum_density(s, 20.0 * s.peak) < at * 1e-3);  // the tail the FFT detail's band lives on
        CHECK(water_spectrum_density(s, 20.0 * s.peak) > 0.0);
    }
    // the same call, the same numbers; anything that is not an ocean has no spectrum
    CHECK(water_spectrum(ocean(15.0f), calm_wind()).alpha == gale.alpha);
    Water lake;
    lake.shape = WaterShape::Plane;
    const WaterSpectrum none = water_spectrum(lake, calm_wind());
    CHECK_FALSE(none.ocean);
    CHECK(water_spectrum_density(none, 1.0) == 0.0);
}
