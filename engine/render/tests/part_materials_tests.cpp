// MeshRenderer.materials: the parts of a glTF model drawn with a material each. The model is two one-metre quads facing
// the camera, "Left" and "Right", drawn black so that only the emission a material adds shows.
#include <doctest.h>

#include <cstring>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kModel = "assets/two_parts.gltf";

// `left` and `right` are the names as the JSON text spells them.
void write_two_parts(const std::string& left = "Left", const std::string& right = "Right") {
    const float pos[24] = {-1.2f, -0.5f, 0, -0.2f, -0.5f, 0, -0.2f, 0.5f, 0, -1.2f, 0.5f, 0,
                           0.2f,  -0.5f, 0, 1.2f,  -0.5f, 0, 1.2f,  0.5f, 0, 0.2f,  0.5f, 0};
    const std::uint16_t ix[6] = {0, 1, 2, 0, 2, 3};
    std::vector<std::uint8_t> bytes(sizeof(pos) + sizeof(ix));
    std::memcpy(bytes.data(), pos, sizeof(pos));
    std::memcpy(bytes.data() + sizeof(pos), ix, sizeof(ix));
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "materials":[{"name":")" +
        left + R"("},{"name":")" + right + R"("}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":2,"material":0},
                                 {"attributes":{"POSITION":1},"indices":2,"material":1}]}],
        "buffers":[{"byteLength":108,"uri":"data:application/octet-stream;base64,)" +
        base64_encode(bytes.data(), bytes.size()) + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":48},
                       {"buffer":0,"byteOffset":96,"byteLength":12}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-1.2,-0.5,0],"max":[-0.2,0.5,0]},
                     {"bufferView":1,"componentType":5126,"count":4,"type":"VEC3","min":[0.2,-0.5,0],"max":[1.2,0.5,0]},
                     {"bufferView":2,"componentType":5123,"count":6,"type":"SCALAR"}]})";
    REQUIRE(fs::write_text(kModel, gltf).ok());
}

struct Parts {
    World w;
    Entity e{};
    Parts() {
        write_two_parts();
        Entity cam = make(w, "cam", {0, 0, 3});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        e = make(w, "model");
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = kModel;
        m.color = Color{0, 0, 0, 1};
    }
    MeshRenderer& mr() { return *w.get<MeshRenderer>(e); }
};

Color left_quad(const Image& img) { return img.pixel(img.width / 2 - 36, img.height / 2); }
Color right_quad(const Image& img) { return img.pixel(img.width / 2 + 36, img.height / 2); }
bool is_orange(const Color& c) { return c.r > 0.85f && c.g > 0.2f && c.g < 0.6f && c.b < 0.15f; }
bool is_green(const Color& c) { return c.g > 0.85f && c.r < 0.15f && c.b < 0.15f; }
bool is_dark(const Color& c) { return c.r < 0.35f && c.g < 0.35f && c.b < 0.35f; }

}  // namespace

TEST_CASE("MeshRenderer.materials: the parts of a named material take their own file, the others `material`") {
    REQUIRE(gfx().ok);
    MaterialScope scope;
    Parts p;
    const Image plain = gfx().render(p.w);
    const int plainDraws = gfx().renderer.stats().drawCalls;
    CHECK(is_dark(left_quad(plain)));
    CHECK(is_dark(right_quad(plain)));

    p.mr().materials = Json{{"Right", "materials/glow.material.json"}};
    const Image one = gfx().render(p.w);
    CHECK(is_dark(left_quad(one)));
    CHECK(is_orange(right_quad(one)));
    CHECK(gfx().renderer.stats().materialFallbacks.empty());
    CHECK(gfx().renderer.stats().drawCalls == plainDraws);  // one draw per part, as before

    // materialParams reaches every material; a part without an entry takes `material`.
    p.mr().material = "materials/glow.material.json";
    p.mr().materials = Json{{"Right", "materials/empty.material.json"}};
    p.mr().materialParams = Json{{"glow", Json::array({0, 1, 0, 1})}};
    const Image two = gfx().render(p.w);
    CHECK(is_green(left_quad(two)));
    CHECK(is_dark(right_quad(two)));

    // Freed with its model: the next frame makes the parts again.
    gfx().renderer.clear_asset_cache();
    install_materials();
    const Image again = gfx().render(p.w);
    CHECK(is_green(left_quad(again)));
    CHECK(is_dark(right_quad(again)));
}

TEST_CASE("MeshRenderer.materials: an entry that cannot draw a part falls back to the engine's shader") {
    MaterialScope scope;
    Parts p;
    p.mr().materials = Json{{"Left", 3}, {"Right", "materials/sprite_tint.material.json"}, {"Nobody", "x"}};
    const Image img = gfx().render(p.w);
    CHECK(is_dark(left_quad(img)));
    CHECK(is_dark(right_quad(img)));

    p.mr().materials = Json{{"Left", "materials/glow.material.json"}, {"Right", "materials/glow.material.json"}};
    const Image same = gfx().render(p.w);
    CHECK(is_orange(left_quad(same)));
    CHECK(is_orange(right_quad(same)));
}

TEST_CASE("MeshRenderer.materials: a name the model's JSON writes with escapes is matched by what it means") {
    MaterialScope scope;
    Parts p;
    write_two_parts(R"(a\/b)", R"(\u9854)");
    gfx().renderer.clear_asset_cache();
    install_materials();
    p.mr().materials = Json{{"\xE9\xA1\x94", "materials/glow.material.json"}};  // U+9854
    const Image right = gfx().render(p.w);
    CHECK(is_dark(left_quad(right)));
    CHECK(is_orange(right_quad(right)));
    p.mr().materials = Json{{"a/b", "materials/glow.material.json"}};
    const Image left = gfx().render(p.w);
    CHECK(is_orange(left_quad(left)));
    CHECK(is_dark(right_quad(left)));
}

TEST_CASE("MeshRenderer.materials: the material cost report counts the files the parts take") {
    MaterialScope scope;
    Parts p;
    gfx().render(p.w);
    const auto multi_pass = [&] {
        const Json report = gfx().renderer.material_cost(p.mr());
        for (const Json& f : report.at("features"))
            if (f.at("name") == "multiPass") return f.at("extraPasses").get<int>();
        return -1;
    };
    CHECK(multi_pass() == 0);
    p.mr().material = "materials/empty.material.json";
    p.mr().materials = Json{{"Right", "materials/full_xray.material.json"}};  // two passes
    CHECK(multi_pass() == 1);
}

TEST_CASE("MeshRenderer.materials: a part that reads baked probes takes their light, whatever `material` reads") {
    MaterialScope scope;
    Parts p;
    p.w.settings().ambientLight = Color{0, 0, 0, 1};
    p.mr().color = Color::white();
    p.mr().material = "materials/full_flat.material.json";  // a full shader: it reads no probe
    p.mr().materials = Json{{"Right", "materials/empty.material.json"}};
    CHECK(is_dark(right_quad(gfx().render(p.w))));

    ProbeSet set;
    LightProbeGroup group;
    group.size = {6, 4, 6};
    group.spacing = 2.0f;
    REQUIRE(add_probe_group(set, "group", group, {0, 0, 0}).ok());
    ShL2 gray;
    for (Vec3& c : gray.c) c = {0, 0, 0};
    gray.c[0] = {3.0f, 3.0f, 3.0f};
    set.sh.assign(set.size(), gray);
    set.valid.assign(set.size(), 1);
    std::filesystem::create_directories(gfx().projectDir / "scenes");
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes("scenes/parts.lightmap.probes", bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = "scenes/parts.lightmap.probes";
    m.probes.count = int(set.size());
    REQUIRE(fs::write_text("scenes/parts.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    p.w.settings().lightmaps = "scenes/parts.lightmap.json";
    const Image lit = gfx().render(p.w);
    CHECK(right_quad(lit).r > 0.4f);
    CHECK_FALSE(is_dark(right_quad(lit)));
}
