// crowd.budget (tools/authoring/src/crowd_budget_commands.cpp): what the crowds of a scene cost on each graphics preset.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/core/fs.h"
#include "fa/render/graphics_preset.h"
#include "fa/runtime/engine.h"
#include "fa/scene/anim_bake.h"
#include "fa/scene/skeleton.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Crowd Budget Test",
  "id": "com.example.crowdbudget",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A camera 30 m south of a 40 x 40 m field and one crowd of 2000 agents that play two clips of the rig. The crowd has no atlas.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 1.7, -30] }, "Camera": {} } },
    { "id": "square", "components": { "Crowd": { "model": "assets/rig.gltf", "clips": { "idle": "Bend", "walk": "Slide" },
        "count": 2000, "spawnArea": { "min": [-20, 0, -20], "max": [20, 0, 20] } } } }
  ]
})";

const char* kEmptyScene =
    R"({ "format": "factoria.scene/1", "entities": [ { "id": "cam", "components": { "Camera": {} } } ] })";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_crowdbudget_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", kEmptyScene);
        put("scenes/crowd.scene.json", kScene);
        std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf",
                         std::ios::binary);
        put("assets/rig.gltf", std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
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

const Json* preset_of(const Json& result, const char* name) {
    for (const Json& p : result["presets"])
        if (p["preset"] == name) return &p;
    return nullptr;
}

}  // namespace

TEST_CASE("crowd.budget: agents per tier, baked texels and the findings of each preset for a scene file") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("crowd.budget", Json::parse(R"({"scene":"scenes/crowd.scene.json"})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& out = r.result;
    CHECK(out["source"] == "scenes/crowd.scene.json");
    CHECK(out["viewer"]["source"] == "camera 'cam'");
    REQUIRE(out["crowds"].size() == 1);
    CHECK(out["crowds"][0]["count"] == 2000);
    CHECK(out["crowds"][0]["bones"] == 2);
    REQUIRE(out["presets"].size() == 4);

    // What the baker would hold: both clips, every frame of each, 3 texels per joint.
    auto sk = load_skeleton("assets/rig.gltf");
    REQUIRE(sk.ok());
    std::uint64_t bakedAll = 0;
    for (const char* clip : {"Bend", "Slide"})
        bakedAll += bake_texel_count(
            **sk, bake_frame_count((*sk)->clips[std::size_t((*sk)->find_clip(clip))].duration, kBakeDefaultFps, true));

    for (const Json& pr : out["presets"]) {
        CAPTURE(pr["preset"]);
        const Json& agents = pr["agents"];
        CHECK(agents["full"].get<std::int64_t>() + agents["baked"].get<std::int64_t>() +
                  agents["impostor"].get<std::int64_t>() ==
              agents["drawn"].get<std::int64_t>());
        CHECK(agents["requested"] == 2000);
        CHECK(agents["impostor"] == 0);  // the crowd has no atlas: its far agents stay baked
        CHECK(pr["paletteTexelsCap"] == 1048576);
    }
    // Low: 500 agents at most (the preset's cap), the nearest ones (the edge of the field is 10 m from the camera, the full-rate distance 12 m)
    // skinned by their own pose, the others baked; the agents past the cap are a finding.
    const Json* low = preset_of(out, "low");
    REQUIRE(low != nullptr);
    CHECK((*low)["agents"]["drawn"] == 500);
    CHECK((*low)["agents"]["full"].get<std::int64_t>() > 0);
    CHECK((*low)["agents"]["baked"].get<std::int64_t>() > (*low)["agents"]["full"].get<std::int64_t>());
    CHECK((*low)["bakedTexels"] == bakedAll);
    CHECK((*low)["drawCalls"]["baked"] == 2);  // one call for each clip
    REQUIRE((*low)["findings"].size() == 1);
    CHECK((*low)["findings"][0]["kind"] == "agents");
    CHECK((*low)["findings"][0]["fix"].is_null());  // a scene file: the fix would edit the open world
    CHECK(out["ok"] == false);
    // Ultra has no distance limits: every agent is skinned by its own pose and nothing is baked.
    const Json* ultra = preset_of(out, "ultra");
    REQUIRE(ultra != nullptr);
    CHECK((*ultra)["agents"]["full"] == 2000);
    CHECK((*ultra)["bakedTexels"] == 0);
    CHECK((*ultra)["paletteTexelsPerFrame"] == 2000 * 6);
    CHECK((*ultra)["findings"].empty());
    // Low and medium differ in what they draw near: the same scene, the same numbers every time.
    auto again = c.call("crowd.budget", Json::parse(R"({"scene":"scenes/crowd.scene.json"})"));
    CHECK(again.result == out);
    // One preset, and a viewer in the middle of the field: the near agents are skinned by their own pose (medium: 25 m).
    auto mid = c.call("crowd.budget",
                      Json::parse(R"({"scene":"scenes/crowd.scene.json","preset":"medium","viewer":[0,1.7,0]})"));
    REQUIRE_MESSAGE(mid.ok, mid.error.dump());
    REQUIRE(mid.result["presets"].size() == 1);
    CHECK(mid.result["viewer"]["source"] == "given");
    const Json& m = mid.result["presets"][0];
    CHECK(m["agents"]["full"].get<std::int64_t>() > 0);
    CHECK(m["agents"]["baked"].get<std::int64_t>() > 0);
    CHECK(m["agents"]["drawn"] == 2000);
    e.shutdown();
}

TEST_CASE("crowd.budget: the open world, no crowd, and errors that teach") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto none = c.call("crowd.budget", Json::object());
    REQUIRE_MESSAGE(none.ok, none.error.dump());
    CHECK(none.result["source"] == "open world");
    CHECK(none.result["crowds"].empty());
    CHECK(none.result["ok"] == true);
    CHECK(none.result["notes"].size() >= 1);

    auto badPreset = c.call("crowd.budget", Json::parse(R"({"preset":"console"})"));
    REQUIRE_FALSE(badPreset.ok);
    CHECK(badPreset.error.dump().find("low") != std::string::npos);
    CHECK_FALSE(c.call("crowd.budget", Json::parse(R"({"viewer":[0,0]})")).ok);
    CHECK_FALSE(c.call("crowd.budget", Json::parse(R"({"scene":"scenes/absent.scene.json"})")).ok);
    CHECK_FALSE(c.call("crowd.budget", Json::parse(R"({"scene":"../outside.scene.json"})")).ok);

    // A crowd whose model is missing and whose clip is misspelt: findings with the reason and a "did you mean".
    p.put("scenes/broken.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"a","components":{"Crowd":{"model":"assets/absent.gltf","count":10}}},
        {"id":"b","components":{"Crowd":{"model":"assets/rig.gltf","clips":{"walk":"Bnd"},"count":10}}}]})");
    auto broken = c.call("crowd.budget", Json::parse(R"({"scene":"scenes/broken.scene.json","preset":"high"})"));
    REQUIRE_MESSAGE(broken.ok, broken.error.dump());
    CHECK(broken.result["ok"] == false);
    REQUIRE(broken.result["findings"].size() == 2);
    CHECK(broken.result["findings"][0]["kind"] == "model");
    CHECK(broken.result["findings"][1]["kind"] == "clip");
    CHECK(broken.result["findings"][1]["hint"].get<std::string>().find("Bend") != std::string::npos);
    e.shutdown();
}
