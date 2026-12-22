// Engine::reload_assets: a file a tool has just written is read again at once, also when the file system's clock gave the
// second write the time of the first (the editor painting on a model, docs/editor/EDITOR_MODELING.md).
#include <doctest.h>

#include <filesystem>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/mesh_surface.h"

using namespace fa;

namespace {

// one triangle: (0,0,0) (size,0,0) (0,size,0), the two files of the same length
std::string triangle_gltf(const char* base64) {
    return std::string(R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],)"
                       R"("meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],)"
                       R"("buffers":[{"byteLength":36,"uri":"data:application/octet-stream;base64,)") +
           base64 +
           R"("}],"bufferViews":[{"buffer":0,"byteLength":36}],)"
           R"("accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[2,2,0]}]})";
}

float width_of(const std::string& mesh) {
    const auto surface = load_mesh_surface(mesh);
    REQUIRE(surface.ok());
    float width = 0;
    for (const Vec3& p : (*surface)->positions) width = std::max(width, p.x);
    return width;
}

}  // namespace

TEST_CASE("engine: reload_assets reads a model again that was written twice with one modification time") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fs::make_temp_dir("fa_reload_assets").value();
    const std::string one = triangle_gltf("AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA");
    const std::string two = triangle_gltf("AAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAEAAAAAA");
    REQUIRE(one.size() == two.size());
    REQUIRE(fs::write_text((dir / "factoria.json").generic_string(),
                           R"({"format":"factoria.project/1","name":"Reload","id":"com.example.reload",)"
                           R"("mainScene":"scenes/main.scene.json"})")
                .ok());
    REQUIRE(fs::write_text((dir / "scenes/main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[]})")
                .ok());
    REQUIRE(fs::write_text((dir / "assets/reload_tri.gltf").generic_string(), one).ok());
    {
        Engine engine;
        EngineConfig cfg;
        cfg.projectDir = dir.generic_string();
        cfg.headless = true;
        cfg.hotReload = false;
        cfg.hotReloadAssets = true;  // as the editor
        std::string error;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &error), error);
        engine.step(30);  // the watcher has seen the file
        CHECK(width_of("assets/reload_tri.gltf") == doctest::Approx(1.0f));

        const auto written = stdfs::last_write_time(dir / "assets/reload_tri.gltf");
        REQUIRE(fs::write_text((dir / "assets/reload_tri.gltf").generic_string(), two).ok());
        stdfs::last_write_time(dir / "assets/reload_tri.gltf", written);
        engine.step(30);
        CHECK(width_of("assets/reload_tri.gltf") == doctest::Approx(1.0f));  // the poll cannot see it

        engine.reload_assets({"assets/reload_tri.gltf"});
        CHECK(width_of("assets/reload_tri.gltf") == doctest::Approx(2.0f));
        engine.shutdown();
    }
    forget_mesh_surface("assets/reload_tri.gltf");
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
