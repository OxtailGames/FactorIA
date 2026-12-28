// Mesh clusters and a capture: a picture asked for right after a load is the one of many frames later
// (docs/assets/ASSETS_MESH_CLUSTERS.md).
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <numbers>
#include <string>
#include <system_error>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/mesh_cluster_model.h"
#include "script_arena_env.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A bumpy grid of `side` x `side` quads facing the camera, as assets/grid.gltf.
void write_grid(const stdfs::path& dir, int side) {
    std::vector<float> pos, nrm;
    std::vector<std::uint32_t> indices;
    for (int y = 0; y <= side; ++y)
        for (int x = 0; x <= side; ++x) {
            const float u = float(x) / float(side), v = float(y) / float(side);
            const float z = 0.1f * std::sin(u * 6.0f * std::numbers::pi_v<float>) * std::sin(v * 4.0f);
            pos.insert(pos.end(), {u * 2.0f - 1.0f, v * 2.0f - 1.0f, z});
            nrm.insert(nrm.end(), {0.0f, 0.0f, 1.0f});
        }
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            const std::uint32_t a = std::uint32_t(y * (side + 1) + x), b = a + std::uint32_t(side) + 1;
            indices.insert(indices.end(), {a, a + 1, b, a + 1, b + 1, b});
        }
    const std::size_t positions = pos.size() * 4, normals = nrm.size() * 4, triangles = indices.size() * 4;
    stdfs::create_directories(dir / "assets");
    std::ofstream bin(dir / "assets" / "grid.bin", std::ios::binary);
    bin.write(reinterpret_cast<const char*>(pos.data()), std::streamsize(positions));
    bin.write(reinterpret_cast<const char*>(nrm.data()), std::streamsize(normals));
    bin.write(reinterpret_cast<const char*>(indices.data()), std::streamsize(triangles));
    const Json view = Json::object({{"buffer", 0}, {"byteOffset", 0}, {"byteLength", positions}});
    Json views = Json::array({view, view, view});
    views[1]["byteOffset"] = positions;
    views[1]["byteLength"] = normals;
    views[2]["byteOffset"] = positions + normals;
    views[2]["byteLength"] = triangles;
    const std::size_t vertices = pos.size() / 3;
    const Json gltf{
        {"asset", {{"version", "2.0"}}},
        {"scene", 0},
        {"scenes", Json::array({{{"nodes", {0}}}})},
        {"nodes", Json::array({{{"mesh", 0}}})},
        {"meshes",
         Json::array({{{"primitives",
                        Json::array({{{"attributes", {{"POSITION", 0}, {"NORMAL", 1}}}, {"indices", 2}}})}}})},
        {"buffers", Json::array({{{"uri", "grid.bin"}, {"byteLength", positions + normals + triangles}}})},
        {"bufferViews", views},
        {"accessors",
         Json::array({{{"bufferView", 0},
                       {"componentType", 5126},
                       {"count", vertices},
                       {"type", "VEC3"},
                       {"min", {-1.0, -1.0, -0.1}},
                       {"max", {1.0, 1.0, 0.1}}},
                      {{"bufferView", 1}, {"componentType", 5126}, {"count", vertices}, {"type", "VEC3"}},
                      {{"bufferView", 2}, {"componentType", 5125}, {"count", indices.size()}, {"type", "SCALAR"}}})}};
    std::ofstream(dir / "assets" / "grid.gltf", std::ios::binary) << gltf.dump();
}

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_cluster_capture_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({ "format": "factoria.project/1", "name": "Clusters", "id": "com.example.clusters",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 },
  "render": { "gpuDriven": true, "meshClusters": true } })";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": { "projection": "perspective" }, "Transform": { "position": [0, 0, 3] } } },
  { "id": "sun", "components": { "Light": { "type": "Directional" } } },
  { "id": "grid", "components": { "Transform": {}, "MeshRenderer": { "mesh": "assets/grid.gltf" } } } ] })";
        write_grid(dir, 96);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("mesh clusters: a capture right after the load is the picture of a hundred frames later") {
    ScriptArenaOn arena;
    TempProject project;
    Engine e;
    EngineConfig c;
    c.projectDir = project.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.audioDevice = false;
    std::string error;
    REQUIRE_MESSAGE(e.init(c, nullptr, &error), error);
    if (!e.renderer() || !e.renderer()->supports("meshClusters")) {
        MESSAGE("no mesh clusters here: meshes are drawn whole");
        return;
    }
    const auto made = clusters::cluster_model("assets/grid.gltf", clusters::Mode::On, ImportLimits{});
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
    REQUIRE_MESSAGE(!made->file.empty(), made->why);

    Image first, later;
    REQUIRE_MESSAGE(e.capture_frame(first, &error), error);
    CHECK(e.renderer()->stats().clusterInstances == 1);
    e.step(100);
    REQUIRE_MESSAGE(e.capture_frame(later, &error), error);
    CHECK(e.renderer()->stats().clusterInstances == 1);
    CHECK(diff_images(later, first, 0.0f).maxError == 0.0);
}
