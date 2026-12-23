// scene.export_usd (usd_export*.cpp). The scenes and models here are made by the test, and what is written is read back
// with the engine's own USD reader: no other program reads these files as part of the tests.
#include <doctest.h>

#include <algorithm>
#include <functional>
#include <cmath>
#include <cstring>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/gltf_scene.h"
#include "fa/tooling/tooling.h"
#include "usd_export.h"
#include "usd_import.h"

using namespace fa;
using namespace fa::testing;

namespace {

namespace stdfs = std::filesystem;

// A two-joint triangle that bends a quarter turn and grows a blend shape in one second.
std::string arm_glb(float end = 1, bool cubic = false) {
    GltfScene s;
    s.nodes.resize(4);
    s.nodes[0].name = "rig";
    s.nodes[1].name = "hip";
    s.nodes[1].parent = 0;
    s.nodes[2].name = "knee";
    s.nodes[2].parent = 1;
    s.nodes[2].translation = {0, 1, 0};
    s.nodes[3].name = "body";
    s.nodes[3].mesh = 0;
    s.nodes[3].skin = 0;
    GltfSceneMesh mesh;
    mesh.name = "body";
    mesh.data.positions = {0, 0, 0, 1, 0, 0, 0, 2, 0};
    mesh.data.normals = {0, 0, 1, 0, 0, 1, 0, 0, 1};
    mesh.data.indices = {0, 1, 2};
    mesh.joints = {0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0};
    mesh.weights = {1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0};
    MeshMorphTarget bulge;
    bulge.name = "bulge";
    bulge.positions = {0, 0, 0, 0.5f, 0, 0, 0, 0, 0};
    mesh.morphs.targets.push_back(bulge);
    GltfSceneMaterial skinMaterial;
    skinMaterial.name = "hide";
    skinMaterial.baseColor = {0.5f, 0.25f, 0.125f, 1};
    skinMaterial.metallic = 0.5f;
    skinMaterial.roughness = 0.5f;
    skinMaterial.emissive = {0.25f, 0.5f, 1, 1};
    skinMaterial.alphaMode = GltfAlphaMode::Mask;
    skinMaterial.alphaCutoff = 0.25f;
    skinMaterial.doubleSided = true;
    skinMaterial.normalScale = 0.5f;
    for (std::uint8_t i = 0; i < 3; ++i) {
        const std::string png = png_string(make_image(2, 2, {std::uint8_t(40 + 60 * i), 128, 255, 255}));
        GltfSceneImage image;
        image.name = std::string("map") + char('a' + i);
        image.bytes.assign(png.begin(), png.end());
        s.images.push_back(image);
    }
    skinMaterial.normalTexture = {0, 0};
    skinMaterial.metallicRoughnessTexture = {1, 0};
    skinMaterial.emissiveTexture = {2, 0};
    s.materials.push_back(skinMaterial);
    mesh.materials = {0};
    s.meshes.push_back(mesh);
    GltfSceneSkin skin;
    skin.name = "legs";
    skin.joints = {1, 2};
    Mat4 knee;
    knee.m[13] = -1;
    skin.inverseBind = {Mat4{}, knee};
    s.skins.push_back(skin);
    AnimClip clip;
    clip.name = "wave";
    clip.duration = 1;
    AnimChannel turn;
    turn.node = 2;
    turn.path = AnimPath::Rotation;
    turn.times = {0, 1};
    turn.values = {0, 0, 0, 1, 0, 0, 0.70710678f, 0.70710678f};
    AnimChannel grow;
    grow.node = 3;
    grow.path = AnimPath::Weights;
    grow.times = {0, 1};
    grow.values = {0, 1};
    grow.targetNames = {"bulge"};
    clip.duration = end;
    turn.times = grow.times = {0, end};
    if (cubic) {  // in-tangent, value, out-tangent per key
        turn.interp = grow.interp = AnimInterp::CubicSpline;
        turn.values = {0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.70710678f, 0.70710678f, 0, 0, 0, 0};
        grow.values = {0, 0, 0, 0, 1, 0};
    }
    clip.channels = {turn, grow};
    s.clips.push_back(clip);
    auto file = write_gltf_scene(s);
    REQUIRE_MESSAGE(file.ok(), (file.ok() ? std::string() : file.error().message));
    return std::string(file->bytes.begin(), file->bytes.end());
}

const char* kScene = R"({"format":"factoria.scene/1","entities":[
  {"id":"stage","name":"Stage","components":{"Transform":{"position":[1,2,3],"rotation":[0,90,0],"scale":[2,2,2]}},
   "children":[
    {"id":"crate","name":"Crate","components":{"MeshRenderer":{"mesh":"cube","color":[1,0.5,0,1],
      "texture":"assets/tex/two.png","metallic":0.25,"roughness":0.75,"uvScale":[2,3]}}}]},
  {"id":"arm","name":"Arm","components":{"MeshRenderer":{"mesh":"assets/models/arm.glb"},"Animator":{"clip":"wave"}}},
  {"id":"eye","name":"Main Eye","components":{"Transform":{"position":[0,1,5]},
    "Camera":{"projection":"perspective","fov":40,"nearPlane":0.5,"farPlane":50}}},
  {"id":"lamp","name":"Lamp","components":{"Light":{"type":"spot","color":[1,0.5,0],"intensity":3,
    "spotAngle":40,"innerAngle":20}}},
  {"id":"note","name":"Note","components":{"Text":{"text":"hi"}}}
]})";

// A project with that scene, with every command of the engine and the tools.
struct ExportProject {
    ScratchShareHome home;
    TempDir tmp;
    std::unique_ptr<Engine> engine;
    stdfs::path savedRoot = fs::project_root();

    ExportProject() {
        REQUIRE(create_project(tmp.str(), "3d-empty").ok());
        write_png(file("assets/tex/two.png"), make_image(2, 2, {255, 0, 0, 255}));
        write_all(file("assets/models/arm.glb"), arm_glb());
        write_all(file("scenes/show.scene.json"), kScene);
        authoring::install();
        engine = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = tmp.str();
        c.headless = true;
        c.graphics = false;
        c.audioDevice = false;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(engine->init(c, nullptr, &err), err);
        register_tooling_commands(engine->commands(), tmp.str());
    }
    ~ExportProject() {
        engine->shutdown();
        fs::set_project_root(savedRoot);
    }

    stdfs::path file(const std::string& rel) const { return stdfs::path(tmp.str()) / rel; }
    bool exists(const std::string& rel) const { return stdfs::exists(file(rel)); }
    CommandResult call(const Json& args) const { return engine->commands().call("scene.export_usd", args); }
    Json ok(const Json& args) const {
        CommandResult r = call(args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }

    // What the engine's USD reader makes of a written file.
    usd::Built read(const std::string& rel) const {
        const std::string bytes = read_all(file(rel));
        usd::Budget budget{ImportLimits{}};
        usd::Files files(file(rel).parent_path(), budget);
        const std::string name = file(rel).filename().string();
        auto opened = files.open(std::make_shared<const std::vector<std::uint8_t>>(bytes.begin(), bytes.end()),
                                 usd::Anchor{nullptr, ""}, name, "file:" + name);
        REQUIRE_MESSAGE(opened.ok(), (opened.ok() ? std::string() : opened.error().message));
        auto built = usd::build_scene(files, budget, *opened, usd::Options{}, name);
        REQUIRE_MESSAGE(built.ok(), (built.ok() ? std::string() : built.error().message + " " + built.error().hint));
        return std::move(*built);
    }
};

const GltfSceneNode& node(const usd::Built& b, std::string_view name) {  // by value: GCC 13 -Wdangling-reference
    for (const GltfSceneNode& n : b.scene.nodes)
        if (n.name == name) return n;
    FAIL("no node " << name);
    return b.scene.nodes.front();
}

void near3(const Vec3& v, float x, float y, float z) {
    CHECK(v.x == doctest::Approx(x).epsilon(1e-4));
    CHECK(v.y == doctest::Approx(y).epsilon(1e-4));
    CHECK(v.z == doctest::Approx(z).epsilon(1e-4));
}

// q and -q turn the same way.
void same_turn(const Quat& a, const Quat& b) { CHECK(std::fabs(dot(a, b)) == doctest::Approx(1.0f).epsilon(1e-4)); }

bool mentions(const Json& list, const std::string& needle) {
    return std::any_of(list.begin(), list.end(),
                       [&](const Json& s) { return s.get<std::string>().find(needle) != std::string::npos; });
}

}  // namespace

TEST_CASE("scene.export_usd: what it writes reads back with its hierarchy, mesh, material, camera and light") {
    ExportProject p;
    const Json r = p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    CHECK(r["format"] == "usda");
    CHECK(r["entities"] == 6);
    CHECK(r["skeletons"] == 1);
    CHECK(r["cameras"] == 1);
    CHECK(r["lights"] == 1);
    CHECK(r["textures"] == 4);
    CHECK(r["seconds"] == doctest::Approx(1.0));
    CHECK(mentions(r["notExpressed"], "Text"));
    CHECK(p.exists("exports/show_textures"));
    for (const Json& written : r["written"]) CHECK(p.exists(written.get<std::string>()));

    const usd::Built b = p.read("exports/show.usda");
    const GltfSceneNode& stage = node(b, "Stage");
    near3(stage.translation, 1, 2, 3);
    near3(stage.scale, 2, 2, 2);
    same_turn(stage.rotation, Quat::from_euler_deg({0, 90, 0}));

    const GltfSceneNode& crate = node(b, "Crate");
    REQUIRE(crate.mesh >= 0);
    const GltfSceneMesh& cube = b.scene.meshes[std::size_t(crate.mesh)];
    CHECK(cube.data.indices.size() == 36);
    float low = 0, high = 0, u = 0, v = 0;
    for (const float x : cube.data.positions) {
        low = std::min(low, x);
        high = std::max(high, x);
    }
    CHECK(low == doctest::Approx(-0.5f));
    CHECK(high == doctest::Approx(0.5f));
    REQUIRE(cube.data.uvs.size() == cube.data.positions.size() / 3 * 2);
    for (std::size_t i = 0; i < cube.data.uvs.size(); i += 2) {
        u = std::max(u, cube.data.uvs[i]);
        v = std::max(v, cube.data.uvs[i + 1]);
    }
    CHECK(u == doctest::Approx(2.0f));  // uvScale [2, 3]
    CHECK(v == doctest::Approx(3.0f));
    REQUIRE_FALSE(cube.materials.empty());
    REQUIRE(cube.materials[0] >= 0);
    const GltfSceneMaterial& m = b.scene.materials[std::size_t(cube.materials[0])];
    CHECK(m.metallic == doctest::Approx(0.25f));
    CHECK(m.roughness == doctest::Approx(0.75f));
    CHECK(m.baseColor.r == doctest::Approx(1.0f));
    CHECK(m.baseColor.g == doctest::Approx(0.21404f).epsilon(1e-3));  // sRGB 0.5, linear
    CHECK(m.baseColor.b == doctest::Approx(0.0f));
    CHECK(m.baseColorTexture.image >= 0);
    const std::string two = read_all(p.file("assets/tex/two.png"));
    CHECK(std::any_of(b.textures.begin(), b.textures.end(),
                      [&](const usd::Built::File& f) { return std::string(f.bytes.begin(), f.bytes.end()) == two; }));

    const GltfSceneNode& eye = node(b, "Main Eye");
    near3(eye.translation, 0, 1, 5);
    REQUIRE(b.scene.cameras.size() == 1);
    CHECK_FALSE(b.scene.cameras[0].orthographic);
    CHECK(b.scene.cameras[0].yfov == doctest::Approx(40.0f * 3.14159265f / 180.0f).epsilon(1e-4));
    CHECK(b.scene.cameras[0].znear == doctest::Approx(0.5f));
    CHECK(b.scene.cameras[0].zfar == doctest::Approx(50.0f));

    REQUIRE(b.scene.lights.size() == 1);
    const GltfSceneLight& lamp = b.scene.lights[0];
    CHECK(lamp.type == GltfLightType::Spot);
    CHECK(lamp.intensity == doctest::Approx(3.0f));
    CHECK(lamp.color.g == doctest::Approx(0.21404f).epsilon(1e-3));
    CHECK(lamp.outerCone == doctest::Approx(40.0f * 3.14159265f / 180.0f).epsilon(1e-4));
    CHECK(lamp.innerCone == doctest::Approx(20.0f * 3.14159265f / 180.0f).epsilon(1e-4));
}

TEST_CASE("scene.export_usd: a skeleton, its clip and its blend shape come back") {
    ExportProject p;
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    const usd::Built b = p.read("exports/show.usda");
    REQUIRE(b.scene.skins.size() == 1);
    const GltfSceneSkin& skin = b.scene.skins[0];
    REQUIRE(skin.joints.size() == 2);
    CHECK(b.scene.nodes[std::size_t(skin.joints[0])].name == "hip");
    CHECK(b.scene.nodes[std::size_t(skin.joints[1])].name == "knee");
    near3(b.scene.nodes[std::size_t(skin.joints[1])].translation, 0, 1, 0);
    REQUIRE(skin.inverseBind.size() == 2);
    CHECK(skin.inverseBind[1].m[13] == doctest::Approx(-1.0f));

    const GltfSceneMesh* body = nullptr;
    for (const GltfSceneNode& n : b.scene.nodes)
        if (n.skin >= 0) body = &b.scene.meshes[std::size_t(n.mesh)];
    REQUIRE(body);
    REQUIRE(body->data.positions.size() == 9);
    REQUIRE(body->morphs.targets.size() == 1);
    CHECK(body->morphs.targets[0].name == "bulge");
    CHECK(body->morphs.targets[0].positions[3] == doctest::Approx(0.5f));
    // The third vertex (0, 2, 0) follows the knee.
    const std::size_t per = std::size_t(body->influences);
    REQUIRE(body->joints.size() == 3 * per);
    for (std::size_t i = 0; i < per; ++i)
        if (body->weights[2 * per + i] > 0) CHECK(body->joints[2 * per + i] == 1);

    REQUIRE(b.scene.clips.size() == 1);
    bool turned = false, grown = false;
    for (const AnimChannel& c : b.scene.clips[0].channels) {
        REQUIRE_FALSE(c.times.empty());
        if (c.path == AnimPath::Rotation && b.scene.nodes[std::size_t(c.node)].name == "knee") {
            CHECK(c.times.front() == doctest::Approx(0.0f));
            CHECK(c.times.back() == doctest::Approx(1.0f));
            const std::size_t at = c.values.size() - 4;
            same_turn(Quat{c.values[at], c.values[at + 1], c.values[at + 2], c.values[at + 3]},
                      Quat{0, 0, 0.70710678f, 0.70710678f});
            turned = true;
        }
        if (c.path == AnimPath::Weights) {
            CHECK(c.values.back() == doctest::Approx(1.0f));
            grown = true;
        }
    }
    CHECK(turned);
    CHECK(grown);
}

TEST_CASE("scene.export_usd: six joints a vertex are written and read back, not cut to four") {
    ExportProject p;
    GltfScene s;
    s.nodes.resize(8);
    s.nodes[0].name = "rig";
    GltfSceneSkin skin;
    skin.name = "fan";
    for (int j = 1; j <= 6; ++j) {
        s.nodes[std::size_t(j)].name = "bone" + std::to_string(j);
        s.nodes[std::size_t(j)].parent = 0;
        skin.joints.push_back(j);
    }
    skin.inverseBind.assign(6, Mat4{});
    s.skins.push_back(skin);
    s.nodes[7].name = "body";
    s.nodes[7].mesh = 0;
    s.nodes[7].skin = 0;
    GltfSceneMesh mesh;
    mesh.name = "body";
    mesh.data.positions = {0, 0, 0, 1, 0, 0, 0, 2, 0};
    mesh.data.normals = {0, 0, 1, 0, 0, 1, 0, 0, 1};
    mesh.data.indices = {0, 1, 2};
    mesh.influences = 6;
    for (int v = 0; v < 3; ++v)
        for (int k = 0; k < 6; ++k) {
            mesh.joints.push_back(std::uint32_t(k));
            mesh.weights.push_back(float(6 - k) / 21.0f);
        }
    s.meshes.push_back(mesh);
    AnimClip clip;
    clip.name = "wave";
    clip.duration = 1;
    AnimChannel slide;
    slide.node = 6;
    slide.path = AnimPath::Translation;
    slide.times = {0, 1};
    slide.values = {0, 0, 0, 1, 0, 0};
    clip.channels = {slide};
    s.clips.push_back(clip);
    auto file = write_gltf_scene(s);
    REQUIRE(file.ok());
    write_all(p.file("assets/models/arm.glb"), std::string(file->bytes.begin(), file->bytes.end()));

    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/fan.usda"}});
    const usd::Built b = p.read("exports/fan.usda");
    const GltfSceneMesh* body = nullptr;
    for (const GltfSceneNode& n : b.scene.nodes)
        if (n.skin >= 0) body = &b.scene.meshes[std::size_t(n.mesh)];
    REQUIRE(body);
    const std::size_t per = std::size_t(body->influences);
    REQUIRE(per >= 6);
    REQUIRE(body->weights.size() == 3 * per);
    for (std::size_t v = 0; v < 3; ++v) {
        float sum = 0;
        int used = 0;
        for (std::size_t k = 0; k < per; ++k) {
            const float w = body->weights[v * per + k];
            sum += w;
            used += w > 0 ? 1 : 0;
            if (w > 0) CHECK(w == doctest::Approx(float(6 - body->joints[v * per + k]) / 21.0f).epsilon(1e-3));
        }
        CHECK(used == 6);
        CHECK(sum == doctest::Approx(1.0f));
    }
}

TEST_CASE("scene.export_usd: a model's material comes back with its maps") {
    ExportProject p;
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    const usd::Built b = p.read("exports/show.usda");
    const GltfSceneMaterial* m = nullptr;
    for (const GltfSceneMaterial& candidate : b.scene.materials)
        if (candidate.normalTexture.image >= 0) m = &candidate;
    REQUIRE(m);
    CHECK(m->baseColor.r == doctest::Approx(0.5f).epsilon(1e-3));
    CHECK(m->baseColor.g == doctest::Approx(0.25f).epsilon(1e-3));
    CHECK(m->baseColor.b == doctest::Approx(0.125f).epsilon(1e-3));
    CHECK(m->metallic == doctest::Approx(0.5f));
    CHECK(m->roughness == doctest::Approx(0.5f));
    CHECK(m->emissive.r == doctest::Approx(0.25f).epsilon(1e-3));
    CHECK(m->emissive.g == doctest::Approx(0.5f).epsilon(1e-3));
    CHECK(m->emissive.b == doctest::Approx(1.0f).epsilon(1e-3));
    CHECK(m->alphaMode == GltfAlphaMode::Mask);
    CHECK(m->alphaCutoff == doctest::Approx(0.25f));
    CHECK(m->doubleSided);
    CHECK(m->normalScale == doctest::Approx(0.5f));
    CHECK(m->metallicRoughnessTexture.image >= 0);
    CHECK(m->emissiveTexture.image >= 0);
    CHECK(b.textures.size() == 4);  // the model's three and the crate's
}

TEST_CASE("scene.export_usd: the same input gives the same bytes, and a .usdz is aligned and complete") {
    ExportProject p;
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    const std::string text = read_all(p.file("exports/show.usda"));
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}, {"overwrite", true}});
    CHECK(read_all(p.file("exports/show.usda")) == text);

    const Json r = p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/one.usdz"}});
    CHECK(r["format"] == "usdz");
    CHECK(r["written"] == Json::array({"exports/one.usdz"}));
    CHECK_FALSE(p.exists("exports/one.usdz.partial"));
    const std::string zip = read_all(p.file("exports/one.usdz"));
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/one.usdz"}, {"overwrite", true}});
    CHECK(read_all(p.file("exports/one.usdz")) == zip);

    // The local headers in order: stored entries whose bytes start at multiples of 64, the scene first.
    auto u16 = [&](std::size_t at) {
        return std::size_t(std::uint8_t(zip[at])) | std::size_t(std::uint8_t(zip[at + 1])) << 8;
    };
    auto u32 = [&](std::size_t at) { return u16(at) | u16(at + 2) << 16; };
    std::size_t at = 0;
    std::vector<std::string> names;
    while (at + 30 <= zip.size() && u32(at) == 0x04034b50) {
        CHECK(u16(at + 8) == 0);  // stored
        const std::size_t data = at + 30 + u16(at + 26) + u16(at + 28);
        CHECK(data % 64 == 0);
        names.push_back(zip.substr(at + 30, u16(at + 26)));
        at = data + u32(at + 18);
    }
    REQUIRE(names.size() == 5);
    CHECK(names[0] == "one.usda");
    for (std::size_t i = 1; i < names.size(); ++i) CHECK(names[i].rfind("textures/", 0) == 0);

    const usd::Built b = p.read("exports/one.usdz");
    CHECK(b.textures.size() == 4);
    CHECK(b.scene.skins.size() == 1);
}

TEST_CASE("scene.export_usd: a prefab, and the open scene") {
    ExportProject p;
    write_all(
        p.file("prefabs/ball.prefab.json"),
        R"({"format":"factoria.prefab/1","entity":{"name":"Ball","components":{"MeshRenderer":{"mesh":"sphere"}}}})");
    Json r = p.ok({{"path", "prefabs/ball.prefab.json"}, {"out", "exports/ball.usda"}});
    CHECK(r["entities"] == 1);
    CHECK(r["meshes"] == 1);
    CHECK(node(p.read("exports/ball.usda"), "Ball").mesh >= 0);

    CommandResult spawned = p.engine->commands().call(
        "scene.spawn",
        Json::parse(R"({"id":"made","name":"Made here","components":{"MeshRenderer":{"mesh":"cube"}}})"));
    REQUIRE_MESSAGE(spawned.ok, spawned.error.dump());
    r = p.ok({{"out", "exports/open.usda"}});
    CHECK(r["entities"] >= 1);
    CHECK(node(p.read("exports/open.usda"), "Made here").mesh >= 0);
}

TEST_CASE("scene.export_usd: it replaces nothing without overwrite, never a file it reads, and says what is wrong") {
    ExportProject p;
    write_all(p.file("exports/show.usda"), "mine");
    CommandResult r = p.call({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "already_exists");
    CHECK(read_all(p.file("exports/show.usda")) == "mine");
    CHECK_FALSE(p.exists("exports/show_textures"));

    // A texture the export reads sits where the export would write it.
    write_png(p.file("exports/own_textures/two.png"), make_image(2, 2, {0, 255, 0, 255}));
    write_all(p.file("scenes/own.scene.json"),
              R"({"format":"factoria.scene/1","entities":[{"id":"q","components":{"MeshRenderer":
                 {"mesh":"quad","texture":"exports/own_textures/two.png"}}}]})");
    const std::string mine = read_all(p.file("exports/own_textures/two.png"));
    r = p.call({{"path", "scenes/own.scene.json"}, {"out", "exports/own.usda"}, {"overwrite", true}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("which the export reads") != std::string::npos);
    CHECK(read_all(p.file("exports/own_textures/two.png")) == mine);
    CHECK_FALSE(p.exists("exports/own.usda"));

    r = p.call({{"out", "exports/show.obj"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find(".usda or .usdz") != std::string::npos);
    r = p.call({{"path", "scenes/none.scene.json"}, {"out", "exports/a.usda"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "not_found");
    r = p.call({{"path", "scenes/show.scene.json"}, {"out", "../outside.usda"}});
    CHECK(r.ok == false);
    write_all(p.file("scenes/bad.scene.json"), "{\"format\":\"factoria.scene/1\",\"entities\":3}");
    r = p.call({{"path", "scenes/bad.scene.json"}, {"out", "exports/a.usda"}});
    REQUIRE_FALSE(r.ok);
    CHECK_FALSE(p.exists("exports/a.usda"));
}

TEST_CASE("scene.export_usd: a light's colour comes back to the colour the scene had") {
    ExportProject p;
    p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/show.usda"}});
    CommandResult r = p.engine->commands().call("assets.import",
                                                {{"source", p.file("exports/show.usda").string()}, {"license", "CC0"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json prefab = Json::parse(read_all(p.file("assets/models/show.prefab.json")));
    Json color;
    std::function<void(const Json&)> find = [&](const Json& entity) {
        if (entity.contains("components") && entity["components"].contains("Light"))
            color = entity["components"]["Light"]["color"];
        if (entity.contains("children"))
            for (const Json& child : entity["children"]) find(child);
    };
    find(prefab.at("entity"));
    REQUIRE(color.is_array());
    CHECK(color[0].get<float>() == doctest::Approx(1.0f));
    CHECK(color[1].get<float>() == doctest::Approx(0.5f).epsilon(1e-3));
    CHECK(color[2].get<float>() == doctest::Approx(0.0f));
}

TEST_CASE("scene.export_usd: a clip whose times are too large to sample one by one still ends") {
    ExportProject p;
    write_all(p.file("assets/models/arm.glb"), arm_glb(1e20f, true));
    const Json r = p.ok({{"path", "scenes/show.scene.json"}, {"out", "exports/far.usda"}});
    CHECK(r["skeletons"] == 1);
}

TEST_CASE("scene.export_usd: light settings that USD does not hold are named") {
    ExportProject p;
    write_all(p.file("scenes/lit.scene.json"), R"({"format":"factoria.scene/1","entities":[
        {"id":"l","components":{"Light":{"type":"point","range":25,"castShadows":true,"volumetric":1}}},
        {"id":"d","components":{"Light":{"type":"directional"}}}]})");
    const Json r = p.ok({{"path", "scenes/lit.scene.json"}, {"out", "exports/lit.usda"}});
    for (const char* field : {"Light.range", "Light.castShadows", "Light.volumetric"}) {
        CAPTURE(field);
        CHECK(mentions(r["notExpressed"], field));
    }
    CHECK_FALSE(mentions(r["notExpressed"], "Light.shadowBias"));
}

TEST_CASE("scene.export_usd: a face set never takes the name of a blend shape") {
    usdx::Document doc;
    doc.root = "Scene";
    usdx::Mesh mesh;
    mesh.geometry.positions = {0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0};
    mesh.geometry.indices = {0, 1, 2, 2, 1, 3};
    mesh.subsets = {{0, 1, -1}, {1, 1, -1}};
    usdx::BlendShape shape;
    shape.name = "part0";
    shape.positions.assign(12, 0.0f);
    mesh.shapes = {shape};
    doc.meshes.push_back(mesh);
    usdx::Prim prim;
    prim.kind = usdx::PrimKind::Mesh;
    prim.name = "Body";
    prim.index = 0;
    doc.prims.push_back(prim);
    const std::string text = usdx::write_usda(doc, "textures");
    CHECK(text.find("def GeomSubset \"part0_\"") != std::string::npos);
    CHECK(text.find("def GeomSubset \"part1\"") != std::string::npos);
    CHECK(text.find("def BlendShape \"part0\"") != std::string::npos);
}

TEST_CASE("scene.export_usd: names that USD cannot say are made valid and unique") {
    CHECK(usdx::identifier("Main Eye", "x") == "Main_Eye");
    CHECK(usdx::identifier("2nd", "x") == "_2nd");
    CHECK(usdx::identifier("", "thing") == "thing");

    ExportProject p;
    write_all(p.file("scenes/twins.scene.json"), R"({"format":"factoria.scene/1","entities":[
        {"id":"a","name":"Box A","components":{"MeshRenderer":{"mesh":"cube"}}},
        {"id":"b","name":"Box A","components":{"MeshRenderer":{"mesh":"cube"}}},
        {"id":"c","name":"Box_A","components":{"MeshRenderer":{"mesh":"cube"}}}]})");
    p.ok({{"path", "scenes/twins.scene.json"}, {"out", "exports/twins.usda"}});
    const usd::Built b = p.read("exports/twins.usda");
    CHECK(std::count_if(b.scene.nodes.begin(), b.scene.nodes.end(),
                        [](const GltfSceneNode& n) { return n.mesh >= 0; }) == 3);
}
