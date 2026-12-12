// MorphWeights.names and drawing (M108.1): the engine never writes the names from the model it draws, so a script reads the same
// component with and without a renderer, and a scene saved after drawing keeps what it had. Empty names mean the model's own order
// (the renderer maps them while it draws: engine/render/tests/render3d_morph_tests.cpp).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Morph Names Test",
  "id": "com.example.morphnames",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 160, "height": 90 }
})";

// One triangle with one morph target ("lift": every vertex 1 up in z), the buffer inline.
const char* kModel =
    R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],)"
    R"("meshes":[{"primitives":[{"attributes":{"POSITION":0},"targets":[{"POSITION":1}]}],"weights":[0],)"
    R"("extras":{"targetNames":["lift"]}}],)"
    R"("buffers":[{"byteLength":72,"uri":"data:application/octet-stream;base64,)"
    R"(AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/"}],)"
    R"("bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":36}],)"
    R"("accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},)"
    R"({"bufferView":1,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,1],"max":[0,0,1]}]})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 0, 3] }, "Camera": { "projection": "perspective" } } },
    { "id": "face", "components": { "Transform": {}, "MeshRenderer": { "mesh": "assets/face.gltf" },
                                    "MorphWeights": { "weights": [0.5] } } }
  ]
})";

struct Rig {
    stdfs::path dir;
    Engine e;
    explicit Rig(bool graphics) {
        dir = fs::make_temp_dir("fa_morph_names").value();
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
        std::ofstream(dir / "assets/face.gltf", std::ios::binary) << kModel;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = graphics;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Rig() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    // What a script reads: the names of the face's MorphWeights, as JSON text.
    std::string script_names() {
        auto r = e.commands().call(
            "script.eval", Json::object({{"code", "JSON.stringify(world.find('face').get('MorphWeights').names)"}}));
        INFO(r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"].get<std::string>();
    }
    bool mesh_loaded() {
        if (!e.renderer()) return false;
        const Json report = e.renderer()->asset_report();
        if (!report.contains("meshes")) return false;
        for (const Json& m : report["meshes"])
            if (m.value("mesh", std::string()) == "assets/face.gltf") return true;
        return false;
    }
};

}  // namespace

TEST_CASE(
    "MorphWeights.names: drawing the model never writes them, so a script reads the same with and without a renderer") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no MorphWeights
    Rig logic(false);
    REQUIRE(logic.e.renderer() == nullptr);
    logic.e.step(10);
    const std::string headless = logic.script_names();
    CHECK(headless == "[]");

    Rig drawn(true);
    REQUIRE(drawn.e.renderer());
    // The model loads when it is first drawn (maybe on a worker): step until it is in, a safety net far above the few frames
    // it takes.
    int frames = 0;
    while (!drawn.mesh_loaded() && frames < 600) {
        drawn.e.step(1);
        ++frames;
    }
    REQUIRE_MESSAGE(drawn.mesh_loaded(), "the model never loaded: " << drawn.e.renderer()->asset_report().dump());
    drawn.e.step(5);  // a few frames drawn with the model loaded
    CHECK(drawn.script_names() == headless);
    const MorphWeights* m = drawn.e.world().get<MorphWeights>(drawn.e.world().find("face"));
    REQUIRE(m);
    CHECK((m->names.is_array() && m->names.empty()));
    REQUIRE(m->weights.size() == 1);
    CHECK(m->weights[0] == doctest::Approx(0.5f));
}
