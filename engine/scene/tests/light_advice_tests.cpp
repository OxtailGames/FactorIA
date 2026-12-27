// light_advice: one item for each thing the indirect light of a scene cannot do, and none for a right scene.
#include <chrono>
#include <filesystem>
#include <string>
#include <vector>

#include <doctest.h>

#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "fa/scene/light_advice.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/probe_volume.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/time_of_day.h"

using namespace fa;

namespace {

struct AdviceProject {
    std::filesystem::path dir, oldRoot;
    AdviceProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_advice_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir / "scenes");
        fs::set_project_root(dir);
    }
    ~AdviceProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

Entity volume(World& w) {
    const Entity e = w.create("probes");
    auto& v = w.add<ProbeVolumeComponent>(e);
    v.fitScene = false;
    v.size = {4, 3, 4};
    v.minSpacing = v.maxSpacing = 1.0f;
    return e;
}

// Bakes the world's one volume with no geometry, writes it as scenes/a.lightmap and points the scene at it.
void bake(World& w) {
    const auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 1);
    const ProbeVolumeSpec& spec = specs.value()[0];
    BakeScene scene;
    ProbePlacement placement = spec.placement;
    const Vec3 a = placement.boxMin, b = placement.boxMax;
    const float y = (a.y + b.y) * 0.5f;  // a floor through the box: bricks are placed by what there is to light
    placement.triangles = {{a.x, y, a.z}, {a.x, y, b.z}, {b.x, y, b.z}, {a.x, y, a.z}, {b.x, y, b.z}, {b.x, y, a.z}};
    const auto layout = place_probe_bricks(placement);
    REQUIRE(layout);
    BakeSettings st;
    st.samples = 8;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, {}, layout.value(), st, spec.bake, {}, set.volumes[0]));
    set.volumes[0].id = spec.id;
    set.volumes[0].hash = spec.hash;
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes("scenes/a.lightmap.probes", bytes.data(), bytes.size()));
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = "scenes/a.lightmap.probes";
    REQUIRE(fs::write_text("scenes/a.lightmap.json", lightmap_manifest_to_json(m).dump(2)));
    w.settings().lightmaps = "scenes/a.lightmap.json";
}

// The items whose message holds `what`.
int about(const std::vector<LightAdvice>& list, const char* what) {
    int n = 0;
    for (const LightAdvice& a : list) n += a.message.find(what) != std::string::npos ? 1 : 0;
    return n;
}

}  // namespace

TEST_CASE("light advice: nothing about a right scene, never baked and older than the scene") {
    AdviceProject project;
    World w;
    const Entity e = volume(w);
    w.add<Light>(w.create("sun")).mode = LightMode::Realtime;

    auto list = light_advice(w);
    REQUIRE(list.size() == 1);
    CHECK(list[0].entity == w.id_of(e));
    CHECK(about(list, "never baked") == 1);
    CHECK(list[0].hint.find("lightmap.bake") != std::string::npos);

    bake(w);
    CHECK(light_advice(w).empty());
    CHECK(baked_probe_blocks(w) > 1);

    // A pool that holds one probe: the advice says how many blocks are wanted.
    list = light_advice(w, 1);
    REQUIRE(list.size() == 1);
    CHECK(about(list, std::to_string(baked_probe_blocks(w)).c_str()) == 1);

    w.get<ProbeVolumeComponent>(e)->density = 2.0f;
    list = light_advice(w);
    REQUIRE(list.size() == 1);
    CHECK(about(list, "older than the scene") == 1);

    w.get<ProbeVolumeComponent>(e)->mode =
        ProbeVolumeMode::Realtime;  // captured while the game runs: no bake to be old
    CHECK(light_advice(w).empty());
}

TEST_CASE("light advice: the small pool advice counts the volumes captured while the game runs") {
    AdviceProject project;
    World w;
    const Entity e = volume(w);
    w.get<ProbeVolumeComponent>(e)->mode = ProbeVolumeMode::Realtime;  // no .probes file: placed when the game runs
    w.add<MeshRenderer>(w.create("floor")).mesh = "cube";
    CHECK(light_advice(w).empty());
    const auto list = light_advice(w, 1);
    REQUIRE(list.size() == 1);
    CHECK(list[0].entity == w.id_of(e));
    CHECK(about(list, "the GPU holds at most 1 at once") == 1);
    // The renderer tells how many it placed: that count is the one that is measured.
    CHECK(light_advice(w, 1, 1).empty());
    CHECK(about(light_advice(w, 100, 4321), "hold 4321 probes and the GPU holds at most 100 at once") == 1);
}

TEST_CASE("light advice: a baked light with nothing to hold it, and two kinds of probes over one box") {
    AdviceProject project;
    World w;
    const Entity lamp = w.create("lamp");
    auto& l = w.add<Light>(lamp);
    l.mode = LightMode::Baked;
    l.type = LightType::Point;
    l.range = 5;
    w.get<Transform>(lamp)->position = {20, 0, 0};
    auto list = light_advice(w);
    REQUIRE(list.size() == 1);
    CHECK(list[0].entity == w.id_of(lamp));
    CHECK(about(list, "lights nothing") == 1);

    // A volume out of its reach changes nothing; one in reach takes it (and asks to be baked).
    const Entity e = volume(w);
    CHECK(about(light_advice(w), "Light '") == 1);
    w.get<Transform>(e)->position = {18, 0, 0};
    list = light_advice(w);
    CHECK(about(list, "Light '") == 0);
    CHECK(about(list, "never baked") == 1);

    w.get<Light>(lamp)->mode = LightMode::Mixed;
    bake(w);
    CHECK(light_advice(w).empty());
    const Entity gi = w.create("grid");
    w.get<Transform>(gi)->position = {18, 0, 0};
    w.add<RealtimeGI>(gi).size = {2, 2, 2};
    list = light_advice(w);
    REQUIRE(list.size() == 1);
    CHECK(list[0].entity == w.id_of(gi));
    CHECK(about(list, "cover the same space") == 1);
    w.get<Transform>(gi)->position = {40, 0, 0};
    CHECK(light_advice(w).empty());
}

TEST_CASE("light advice: hours without a TimeOfDay, and a TimeOfDay the volume cannot follow") {
    AdviceProject project;
    World w;
    const Entity e = volume(w);
    w.get<ProbeVolumeComponent>(e)->hours = Json::array({6, 18});
    auto list = light_advice(w);
    CHECK(about(list, "has hours and the scene has no active TimeOfDay") == 1);

    w.add<TimeOfDay>(w.create("day"));
    CHECK(about(light_advice(w), "has hours") == 0);
    w.get<ProbeVolumeComponent>(e)->hours = Json::array();
    w.get<ProbeVolumeComponent>(e)->skyOcclusion = false;
    bake(w);
    list = light_advice(w);
    REQUIRE(list.size() == 1);
    CHECK(about(list, "neither hours nor sky occlusion") == 1);
    w.get<ProbeVolumeComponent>(e)->skyOcclusion = true;
    bake(w);
    CHECK(light_advice(w).empty());
}
