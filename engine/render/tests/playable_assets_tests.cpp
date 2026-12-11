// The slim "playable" player (M89): what the asset side of the renderer leaves out when the profile has no KTX2, no Mesh3D and no
// Lighting3D (KTX2 textures, glTF models, the LTC tables of the light atlas, the 3D scene gather, the rows of the feature report).
// The renderer library is built without FA_FEATURES_FIXED, so these tests run the run-time guards (`feature_on(player_features(),
// Feature::X) && ...`); that the same guards fold in a fixed build is the web-playable link (docs/exporting/EXPORTING_PLAYABLE.md).
#include "test_util.h"

#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/core/features.h"
#include "fa/core/import_limits.h"
#include "decal_atlas.h"
#include "light_atlas.h"
#include "render_features.h"

using namespace fa;
using namespace fa::test;
namespace stdfs = std::filesystem;

namespace {

// Sets the run-time profile for one test and puts the full one back, whatever the test does (the Gfx of the process is shared).
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) {
        ensure_builtin_components();  // the components register once, for the profile in force: the full one
        REQUIRE(set_player_features(fs));
    }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
};

void put_bytes(const std::string& projectPath, const std::string& bytes) {
    const stdfs::path file = fs::project_root() / projectPath;
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary).write(bytes.data(), std::streamsize(bytes.size()));
}

void install_ktx2(const char* fixture, const std::string& projectPath) {
    std::ifstream in(stdfs::path(FA_RENDER_DATA_DIR) / fixture, std::ios::binary);
    REQUIRE_MESSAGE(in.good(), "missing fixture " << fixture);
    put_bytes(projectPath, std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
}

Image grid(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 200);
    return img;
}

void one_sprite(World& w, const std::string& texture) {
    Entity cam = make(w, "cam");
    w.add<Camera>(cam).clearColor = Color::hex(0x202830);
    Entity e = make(w, "s", {0, 0, 0});
    auto& s = w.add<Sprite>(e);
    s.texture = texture;
    s.size = {100, 60};
}

Json failure_of(Gfx& g, const std::string& kind, const std::string& path) {
    const Json report = g.renderer.asset_report();
    for (const Json& f : report["failures"])
        if (f["kind"] == kind && f["path"] == path) return f;
    return Json();
}

Json texture_of(Gfx& g, const std::string& path) {
    const Json report = g.renderer.asset_report();
    for (const Json& t : report["textures"])
        if (t["path"] == path) return t;
    return Json();
}

const char* kTriangle = R"({
  "asset":{"version":"2.0"},
  "scene":0,"scenes":[{"nodes":[0]}],
  "nodes":[{"mesh":0}],
  "meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],
  "buffers":[{"byteLength":36,"uri":"data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA"}],
  "bufferViews":[{"buffer":0,"byteLength":36}],
  "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]}]
})";

}  // namespace

TEST_CASE("playable assets: a .ktx2 texture is refused with the way out, and the twin of a PNG is ignored") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_ktx2("uastc_12x8.ktx2", "assets/pa_direct.ktx2");
    install_ktx2("uastc_12x8.ktx2", "assets/pa_both.png.ktx2");  // a twin whose PNG exists: the PNG is read
    REQUIRE(save_png(grid(20, 10), "assets/pa_both.png").ok());
    install_ktx2("uastc_12x8.ktx2",
                 "assets/pa_full.png.ktx2");  // the full profile reads the twin in place of the missing PNG
    {
        ProfileScope scope(FeatureSet::playable());
        World w;
        one_sprite(w, "assets/pa_direct.ktx2");
        g.render(w);
        const Json f = failure_of(g, "texture", "assets/pa_direct.ktx2");
        REQUIRE(f.is_object());
        const std::string message = f["message"], hint = f["hint"];
        CHECK(message.find("not in this player") != std::string::npos);
        CHECK(message.find("KTX2") != std::string::npos);
        CHECK(hint.find("PNG or WebP") != std::string::npos);

        World both;
        one_sprite(both, "assets/pa_both.png");
        g.render(both);
        const Json t = texture_of(g, "assets/pa_both.png");
        REQUIRE(t.is_object());
        CHECK(t["width"] == 20);  // the PNG, not the 12 x 8 twin
        CHECK(t["format"] == "RGBA8");
    }
    World full;
    one_sprite(full, "assets/pa_full.png");
    g.render(full);
    const Json t = texture_of(g, "assets/pa_full.png");
    REQUIRE(t.is_object());
    CHECK(t["width"] == 12);  // the full profile loads the twin as before
}

TEST_CASE("playable assets: the decal and layer sources read no KTX2 file in a player without KTX2") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_ktx2("uastc_12x8.ktx2", "assets/pd_one.ktx2");
    const ImportLimits limits;
    {
        ProfileScope scope(FeatureSet::playable());
        const auto img = render::project_decal_source(limits).load("assets/pd_one.ktx2");
        REQUIRE_FALSE(img.ok());
        CHECK(img.error().message.find("not in this player") != std::string::npos);
        CHECK(img.error().hint.find("PNG or WebP") != std::string::npos);
    }
    const auto full = render::project_decal_source(limits).load("assets/pd_one.ktx2");
    REQUIRE(full.ok());
    CHECK(full->width == 12);
}

TEST_CASE("playable assets: a glTF model is one reported failure and a placeholder, never a crash") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(fs::write_text("assets/pa_tri.gltf", kTriangle).ok());
    REQUIRE(fs::write_text("assets/pa_tri_full.gltf", kTriangle).ok());
    MeshRenderer mr;
    mr.mesh = "assets/pa_tri.gltf";
    {
        ProfileScope scope(FeatureSet::playable());
        g.renderer.material_cost(mr);  // looks the model up through Assets::mesh
        g.renderer.material_cost(mr);  // asked twice: one failure, no second error
        const Json f = failure_of(g, "mesh", "assets/pa_tri.gltf");
        REQUIRE(f.is_object());
        const std::string message = f["message"];
        CHECK(message.find("not in this player") != std::string::npos);
        // A primitive is not a glTF: it still loads (the 2D quad pipeline's own meshes).
        mr.mesh = "cube";
        g.renderer.material_cost(mr);
        CHECK_FALSE(failure_of(g, "mesh", "cube").is_object());
    }
    mr.mesh = "assets/pa_tri_full.gltf";
    g.renderer.material_cost(mr);
    CHECK_FALSE(failure_of(g, "mesh", "assets/pa_tri_full.gltf").is_object());
    const Json report = g.renderer.asset_report();
    bool loaded = false;
    for (const Json& m : report["meshes"])
        if (m["mesh"] == "assets/pa_tri_full.gltf") loaded = m["triangles"] == 1;
    CHECK(loaded);
}

TEST_CASE("playable assets: the 3D scene gathers no mesh in a player without Mesh3D, and the 2D part still draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto make_world = [](World& w) {
        Entity cam = make(w, "cam", {0, 0, 6});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 50;
        c.clearColor = Color::hex(0x202830);
        Entity cube = make(w, "cube", {0, 0, 0});
        w.add<MeshRenderer>(cube).mesh = "cube";
        Entity lod = make(w, "lod", {2, 0, 0});
        w.add<LodGroup>(lod).hlodProxy = "assets/pa_missing_proxy.glb";
        Entity sun = make(w, "sun");
        w.add<Light>(sun).type = LightType::Directional;
    };
    World slim;
    make_world(slim);
    clear_recent_logs();
    {
        ProfileScope scope(FeatureSet::playable());
        g.render(slim);
        CHECK(g.renderer.stats().triangles == 0);
        // The proxy of the LodGroup was not looked for: nothing was reported about it.
        CHECK_FALSE(failure_of(g, "mesh", "assets/pa_missing_proxy.glb").is_object());
    }
    World full;
    make_world(full);
    g.render(full);
    CHECK(g.renderer.stats().triangles > 0);
}

TEST_CASE("playable assets: the light atlas of a player without Lighting3D keeps no LTC tables") {
    const render::LightAtlasLayout layout = render::layout_light_atlas({});
    auto has_ltc = [&](const std::vector<std::uint16_t>& atlas) {
        for (std::size_t i = 0; i < std::size_t(render::kLtcTile) * 4; ++i)
            if (atlas[i] != 0) return true;
        return false;
    };
    const auto full = render::assemble_light_atlas(layout, {});
    CHECK(has_ltc(full));
    ProfileScope scope(FeatureSet::playable());
    const auto slim = render::assemble_light_atlas(layout, {});
    CHECK(slim.size() == full.size());
    CHECK_FALSE(has_ltc(slim));
}

TEST_CASE("playable assets: the feature report says 'not in this player' for the rows of a cut feature") {
    render::FeatureEnv env;
    env.backend = render::FeatureBackend::Gl;
    env.halfTargets = env.sampledDepth = env.r11g11b10 = env.compute = env.float32 = true;
    const int ssao = render::find_feature("ssao"), bloom = render::find_feature("bloom"),
              compute = render::find_feature("computeShaders"), shadows = render::find_feature("cascadedShadows");
    REQUIRE(ssao >= 0);
    REQUIRE(bloom >= 0);
    REQUIRE(compute >= 0);
    REQUIRE(shadows >= 0);
    CHECK(render::feature_supported(env, ssao));
    CHECK(render::feature_supported(env, compute));
    {
        ProfileScope scope(FeatureSet::playable());
        std::string why;
        CHECK_FALSE(render::feature_supported(env, ssao, &why));
        CHECK(why.find("not in this player") != std::string::npos);
        CHECK_FALSE(render::feature_supported(env, compute, &why));
        CHECK(why.find("not in this player") != std::string::npos);
        CHECK_FALSE(render::feature_supported(env, shadows, &why));
        CHECK(why.find("not in this player") != std::string::npos);
        CHECK(render::feature_supported(env, bloom));  // a 2D-compatible effect stays
        // The report itself names the cut rows and keeps the others, and asks no vendor provider.
        const Json report = render::feature_report(env, "gl");
        bool sawSsao = false, sawBloom = false;
        for (const Json& row : report["features"]) {
            if (row["name"] == "ssao") {
                sawSsao = true;
                CHECK(row["supported"] == false);
                CHECK(std::string(row["status"]).find("not in this player") != std::string::npos);
            }
            if (row["name"] == "bloom") {
                sawBloom = true;
                CHECK(row["supported"] == true);
            }
        }
        CHECK(sawSsao);
        CHECK(sawBloom);
    }
    CHECK(render::feature_supported(env, ssao));
}
