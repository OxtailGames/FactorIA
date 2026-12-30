// material.presets and material.check: the table passes its own check, and each warning comes from a value no surface has.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <set>

#include "fa/core/fs.h"
#include "fa/scene/world.h"
#include "fa/tooling/material_presets.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    testing::TempDir tmp;
    stdfs::path dir = tmp.path;
    CommandRegistry registry;
    Json entity = Json::object();  // the components the stand-in scene.get_entity answers with
    Project() {
        register_tooling_commands(registry, dir.string());
        CommandInfo info;
        info.name = "scene.get_entity";
        info.category = "scene";
        info.summary = "stand-in";
        info.description = "stand-in";
        info.readOnly = true;
        info.inputSchema = Json::parse(R"({"type":"object","properties":{"id":{"type":"string"}}})");
        registry.add(info, [this](const Json&) { return Json::object({{"components", entity}}); });
    }
    void write(const std::string& rel, const std::string& text) {
        const stdfs::path file = dir / fs::path_from_utf8(rel);
        stdfs::create_directories(file.parent_path());
        std::ofstream(file, std::ios::binary) << text;
    }
    Json call(const std::string& args, const char* command = "material.check") {
        CommandResult r = registry.call(command, Json::parse(args));
        INFO(r.error.dump());
        REQUIRE(r.ok);
        return r.result;
    }
};

std::multiset<std::string> codes(const Json& result) {
    std::multiset<std::string> out;
    for (const Json& w : result["warnings"]) out.insert(w["code"].get<std::string>());
    return out;
}

std::string mesh_entity(const std::string& id, const std::string& fields) {
    return R"({"id":")" + id + R"(","components":{"MeshRenderer":{"mesh":"cube",)" + fields + "}}}";
}

}  // namespace

TEST_CASE("material presets: at least 40 surfaces, each passing its own check, and lights from a temperature") {
    CHECK(material_presets().size() >= 40);
    std::set<std::string> names;
    Project p;
    for (const MaterialPreset& m : material_presets()) {
        CAPTURE(m.name);
        CHECK(names.insert(m.name).second);
        CHECK(m.baseColorMin.x <= m.baseColorMax.x);
        CHECK(m.baseColorMin.y <= m.baseColorMax.y);
        CHECK(m.baseColorMin.z <= m.baseColorMax.z);
        CHECK(m.roughnessMin <= m.roughnessMax);
        CHECK(m.ior.has_value() == (m.metallic == 0.0f));
        for (const Vec3 c : {m.baseColorMin, preset_base_color(m), m.baseColorMax}) {
            p.entity = Json::object({{"MeshRenderer", Json::object({{"mesh", "cube"},
                                                                    {"color", Json::array({c.x, c.y, c.z, 1})},
                                                                    {"metallic", m.metallic},
                                                                    {"roughness", preset_roughness(m)},
                                                                    {"ior", m.ior.value_or(1.5f)},
                                                                    {"transmission", m.transmission}})}});
            CHECK(p.call(R"({"entity":"a"})")["count"] == 0);
        }
    }
    CHECK(find_material_preset("gold").ok());
    auto unknown = find_material_preset("golt");
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().hint.find("gold") != std::string::npos);
    // The black body: warm is red, daylight nearly white, a clear sky blue.
    const Vec3 candle = temperature_color(1850), day = temperature_color(6500), sky = temperature_color(12000);
    CHECK(candle.x == doctest::Approx(1.0f));
    CHECK(candle.z < 0.3f);
    CHECK(day.x > 0.95f);
    CHECK(day.y > 0.95f);
    CHECK(day.z > 0.95f);
    CHECK(sky.z == doctest::Approx(1.0f));
    CHECK(sky.x < 0.85f);
    // Out of the locus' range is clamped, not extrapolated.
    CHECK(temperature_color(100).z == temperature_color(1667).z);
    CHECK(preset_linear_to_srgb(preset_srgb_to_linear(0.5f)) == doctest::Approx(0.5f));
}

TEST_CASE("material.presets: by kind and by words, an unknown kind says what there is") {
    Project p;
    const Json metals = p.call(R"({"kind":"metal"})", "material.presets");
    CHECK(metals["materials"].size() >= 12);
    CHECK(metals["lights"].empty());
    for (const Json& m : metals["materials"]) CHECK_FALSE(m.contains("ior"));
    const Json lights = p.call(R"({"kind":"light"})", "material.presets");
    CHECK(lights["materials"].empty());
    CHECK(lights["lights"].size() == light_presets().size());
    const Json found = p.call(R"({"query":"clean WATER"})", "material.presets");
    REQUIRE(found["materials"].size() == 1);
    CHECK(found["materials"][0]["name"] == "water");
    CommandResult bad = p.registry.call("material.presets", Json::parse(R"({"kind":"metl"})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("metal") != std::string::npos);
}

TEST_CASE("material.check: an entity's values, one warning per implausible one, and `ignore`") {
    Project p;
    p.entity = Json::parse(
        R"({"MeshRenderer":{"mesh":"cube","color":[0.02,0.02,0.02,1],"metallic":0.5,"roughness":0.5,"ior":3.0,)"
        R"("specularColor":[1,1,1,1]}})");
    Json r = p.call(R"({"entity":"a"})");
    // Half a metal is judged neither as a metal nor as a non-metal for its colour.
    CHECK(codes(r) == std::multiset<std::string>{"partial_metalness", "ior_out_of_range"});
    CHECK(r["note"].get<std::string>().find("ignore") != std::string::npos);
    for (const Json& w : r["warnings"]) {
        CHECK(w["entity"] == "a");
        CHECK(w.contains("value"));
        CHECK(w.contains("range"));
        CHECK_FALSE(w["why"].get<std::string>().empty());
        CHECK(find_material_preset(w["preset"].get<std::string>()).ok());
    }
    r = p.call(R"({"entity":"a","ignore":["partial_metalness"]})");
    CHECK(codes(r) == std::multiset<std::string>{"ior_out_of_range"});
    CHECK(r["ignored"] == 1);

    auto of = [&](const std::string& fields) {
        p.entity = Json::parse(R"({"MeshRenderer":{"mesh":"cube",)" + fields + "}}");
        return codes(p.call(R"({"entity":"a"})"));
    };
    CHECK(of(R"("color":[0.02,0.02,0.02,1])") == std::multiset<std::string>{"too_dark"});
    CHECK(of(R"("color":[0.99,0.99,0.99,1])") == std::multiset<std::string>{"too_bright"});
    CHECK(of(R"("color":[1,1,1,1])").empty());  // the untouched default
    CHECK(of(R"("color":[0.02,0.02,0.02,1],"texture":"textures/a.png")").empty());
    CHECK(of(R"("color":[0.02,0.02,0.02,1],"emissive":[1,0,0,1])").empty());
    CHECK(of(R"("color":[0.02,0.02,0.02,1],"unlit":true)").empty());
    CHECK(of(R"("color":[0.2,0.2,0.2,1],"metallic":1)") == std::multiset<std::string>{"metal_too_dark"});
    CHECK(of(R"("color":[0.5,0.5,0.5,1],"specularColor":[1,0.2,0.2,1])") ==
          std::multiset<std::string>{"coloured_reflectance"});
    CHECK(of(R"("color":[0.9,0.9,0.9,1],"metallic":1,"ior":2.0)") == std::multiset<std::string>{"ior_on_metal"});

    p.entity = Json::parse(R"({"Light":{"intensity":1}})");
    r = p.call(R"({"entity":"a"})");
    CHECK(r["count"] == 0);
    CHECK(r["skipped"].size() == 1);
}

TEST_CASE("material.check: a custom material's params, a model document, a glTF file") {
    Project p;
    p.write("shaders/a.surface.glsl", "void surface(inout Surface s) {}\n");
    p.write("materials/a.material.json",
            R"({"format":"factoria.material/1","shader":"shaders/a.surface.glsl","params":{)"
            R"("color":{"type":"color","default":[0.02,0.02,0.02,1],"doc":"c"},)"
            R"("metallic":{"type":"float","default":0.4,"doc":"m"},)"
            R"("roughness":{"type":"float","default":1.5,"doc":"r"}}})");
    Json r = p.call(R"({"material":"materials/a.material.json"})");
    CHECK(codes(r) == std::multiset<std::string>{"partial_metalness", "value_out_of_range"});
    CHECK(r["warnings"][0]["field"].get<std::string>().starts_with("/params/"));
    // An entity's overrides are what is checked there.
    p.entity = Json::parse(
        R"({"MeshRenderer":{"material":"materials/a.material.json","materialParams":{"metallic":0,"roughness":0.5}}})");
    r = p.call(R"({"entity":"a"})");
    CHECK(codes(r) == std::multiset<std::string>{"too_dark"});
    CHECK(r["warnings"][0]["field"] == "MeshRenderer.materialParams.color");

    p.write("assets/a.model.json",
            R"({"format":"factoria.model/1","materials":{"tar":{"color":[0.005,0.005,0.005,1]},)"
            R"("half":{"color":[0.3,0.3,0.3,1],"metallic":0.5}},"nodes":[{"op":"box","material":"tar"}]})");
    r = p.call(R"({"material":"assets/a.model.json"})");
    CHECK(codes(r) == std::multiset<std::string>{"partial_metalness", "too_dark"});
    CHECK(r["warnings"][0].contains("name"));

    const std::string gltf =
        R"({"asset":{"version":"2.0"},"materials":[)"
        R"({"name":"snowier","pbrMetallicRoughness":{"baseColorFactor":[0.97,0.97,0.97,1],"metallicFactor":0}},)"
        R"({"name":"mapped","pbrMetallicRoughness":{"metallicFactor":0.5,"metallicRoughnessTexture":{"index":0}}},)"
        R"({"name":"plain"}]})";
    p.write("assets/a.gltf", gltf);
    r = p.call(R"({"material":"assets/a.gltf"})");
    CHECK(codes(r) == std::multiset<std::string>{"too_bright"});
    // The same as a .glb: only the JSON chunk is read.
    std::string json = gltf;
    while (json.size() % 4) json += ' ';
    auto u32 = [](std::size_t v) {
        std::string s;
        for (int i = 0; i < 4; ++i) s += char((v >> (8 * i)) & 0xff);
        return s;
    };
    p.write("assets/a.glb", "glTF" + u32(2) + u32(20 + json.size()) + u32(json.size()) + "JSON" + json);
    CHECK(codes(p.call(R"({"material":"assets/a.glb"})")) == std::multiset<std::string>{"too_bright"});
    // A damaged file is reported as skipped, not read past its end.
    p.write("assets/cut.glb", "glTF" + u32(2) + u32(4000) + u32(3000) + "JSON{");
    r = p.call(R"({"material":"assets/cut.glb"})");
    CHECK(r["count"] == 0);
    CHECK(r["skipped"].size() == 1);
}

TEST_CASE("material.check: a whole scene, each model file once") {
    Project p;
    p.write("assets/a.gltf",
            R"({"asset":{"version":"2.0"},"materials":[{"pbrMetallicRoughness":{"metallicFactor":0.5}}]})");
    p.write("scenes/main.scene.json", R"({"format":"factoria.scene/1","name":"main","entities":[)" +
                                          mesh_entity("dark", R"("color":[0,0,0,1])") + "," +
                                          mesh_entity("fine", R"("color":[0.5,0.5,0.5,1])") +
                                          R"(,{"id":"m1","components":{"MeshRenderer":{"mesh":"assets/a.gltf"}}})"
                                          R"(,{"id":"m2","components":{"MeshRenderer":{"mesh":"assets/a.gltf"}}}]})");
    const Json r = p.call(R"({"scene":"scenes/main.scene.json"})");
    CHECK(r["meshRenderers"] == 4);
    CHECK(codes(r) == std::multiset<std::string>{"partial_metalness", "too_dark"});
    CHECK(r["count"] == 2);
}

TEST_CASE("material.check: see-through and emissive surfaces are not judged as their opaque selves") {
    Project p;
    p.write("shaders/a.surface.glsl", "void surface(inout Surface s) {}\n");
    const std::string params = R"("params":{"color":{"type":"color","default":[0.02,0.02,0.02,1],"doc":"c"}}})";
    p.write("materials/solid.material.json",
            R"({"format":"factoria.material/1","shader":"shaders/a.surface.glsl",)" + params);
    p.write("materials/blend.material.json",
            R"({"format":"factoria.material/1","shader":"shaders/a.surface.glsl","alphaMode":"blend",)" + params);
    auto of = [&](const std::string& fields) {
        p.entity = Json::parse(R"({"MeshRenderer":{"mesh":"cube",)" + fields + "}}");
        return codes(p.call(R"({"entity":"a"})"));
    };
    const std::multiset<std::string> dark = {"too_dark"};
    CHECK(of(R"("color":[0.02,0.02,0.02,1])") == dark);
    CHECK(of(R"("color":[0.02,0.02,0.02,0.5])").empty());
    CHECK(of(R"("material":"materials/solid.material.json")") == dark);
    CHECK(of(R"("material":"materials/solid.material.json","color":[1,1,1,0.5])") == dark);  // the material decides
    CHECK(of(R"("material":"materials/blend.material.json")").empty());
    CHECK(of(R"("material":"materials/solid.material.json","emissive":[1,0,0,1])").empty());
    CHECK(of(R"("material":"materials/solid.material.json","transmission":1)").empty());
    CHECK(codes(p.call(R"({"material":"materials/solid.material.json"})")) == dark);
    CHECK(p.call(R"({"material":"materials/blend.material.json"})")["count"] == 0);

    const auto model = [](const std::string& extra) {
        return R"({"format":"factoria.model/1","materials":{"tar":{"color":[0.005,0.005,0.005,1])" + extra +
               R"(}},"nodes":[{"op":"box","material":"tar"}]})";
    };
    p.write("assets/solid.model.json", model(""));
    p.write("assets/blend.model.json", model(R"(,"blend":true)"));
    CHECK(codes(p.call(R"({"material":"assets/solid.model.json"})")) == dark);
    CHECK(p.call(R"({"material":"assets/blend.model.json"})")["count"] == 0);

    const auto gltf = [](const std::string& extra) {
        return R"({"materials":[{"name":"tar","pbrMetallicRoughness":{"baseColorFactor":[0.005,0.005,0.005,1],)"
               R"("metallicFactor":0})" +
               extra + "}]}";
    };
    p.write("assets/solid.gltf", gltf(""));
    p.write("assets/blend.gltf", gltf(R"(,"alphaMode":"BLEND")"));
    CHECK(codes(p.call(R"({"material":"assets/solid.gltf"})")) == dark);
    CHECK(p.call(R"({"material":"assets/blend.gltf"})")["count"] == 0);
}

TEST_CASE("material.check: what an entity's material has no param for is checked on the MeshRenderer") {
    Project p;
    p.write("shaders/a.surface.glsl", "void surface(inout Surface s) {}\n");
    p.write("materials/m\u00e1rmol.material.json",
            R"({"format":"factoria.material/1","shader":"shaders/a.surface.glsl",)"
            R"("params":{"glow":{"type":"float","default":0,"doc":"g"}}})");
    p.entity = Json::parse(R"({"MeshRenderer":{"mesh":"cube","material":"materials/m\u00e1rmol.material.json",)"
                           R"("color":[0.02,0.02,0.02,1],"metallic":0.5,"ior":3}})");
    const Json r = p.call(R"({"entity":"a"})");
    CHECK(codes(r) == std::multiset<std::string>{"ior_out_of_range", "partial_metalness"});
    for (const Json& w : r["warnings"]) {
        CHECK(w["field"].get<std::string>().starts_with("MeshRenderer."));
        CHECK(w["why"].get<std::string>().find("surface()") != std::string::npos);
    }
}

TEST_CASE("material.check: a replaced materialColors entry is judged instead of the file's color") {
    Project p;
    p.write("assets/a.gltf",
            R"({"materials":[{"name":"tar","pbrMetallicRoughness":{"baseColorFactor":[0.005,0.005,0.005,1],)"
            R"("metallicFactor":0}},{"name":"chalk","pbrMetallicRoughness":{"metallicFactor":0}}]})");
    p.entity = Json::parse(
        R"({"MeshRenderer":{"mesh":"assets/a.gltf","materialColors":{"tar":[0.5,0.5,0.5],"chalk":[0.99,0.99,0.99,1]}}})");
    Json r = p.call(R"({"entity":"a"})");
    REQUIRE(codes(r) == std::multiset<std::string>{"too_bright"});
    const Json& w = r["warnings"][0];
    CHECK(w["field"] == "MeshRenderer.materialColors.chalk");
    CHECK(w["luminanceLinear"].get<double>() > 0.92);
    CHECK(w["range"]["minLuminanceLinear"] == 0.015);
    CHECK(w["range"]["maxLuminanceLinear"] == 0.92);
    // One user that keeps the file's color is enough for the file to be judged.
    p.write(
        "scenes/main.scene.json",
        R"({"format":"factoria.scene/1","name":"main","entities":[)"
        R"({"id":"a","components":{"MeshRenderer":{"mesh":"assets/a.gltf","materialColors":{"tar":[0.5,0.5,0.5,1]}}}},)"
        R"({"id":"b","components":{"MeshRenderer":{"mesh":"assets/a.gltf"}}}]})");
    r = p.call(R"({"scene":"scenes/main.scene.json"})");
    CHECK(codes(r) == std::multiset<std::string>{"too_dark"});
}

TEST_CASE("material.check: what the users of a model file add over it: an emissive, a custom material") {
    Project p;
    p.write("assets/a.gltf",
            R"({"materials":[{"name":"tar","pbrMetallicRoughness":{"baseColorFactor":[0.005,0.005,0.005,1],)"
            R"("metallicFactor":0}}]})");
    const std::string head = R"({"format":"factoria.scene/1","name":"main","entities":[)";
    const std::string glows =
        R"({"id":"a","components":{"MeshRenderer":{"mesh":"assets/a.gltf","emissive":[1,0.5,0]}}})";
    p.write("scenes/main.scene.json", head + glows + "]}");
    CHECK(codes(p.call(R"({"scene":"scenes/main.scene.json"})")).empty());
    // One user that does not glow is enough for the file's color to be judged.
    p.write("scenes/main.scene.json",
            head + glows + R"(,{"id":"b","components":{"MeshRenderer":{"mesh":"assets/a.gltf"}}}]})");
    CHECK(codes(p.call(R"({"scene":"scenes/main.scene.json"})")) == std::multiset<std::string>{"too_dark"});

    // A custom material's surface() may override what the file or materialColors says, and the warning tells it.
    p.write("shaders/m\u00e1rmol.surface.glsl", "void surface(inout Surface s) {}\n");
    p.write("materials/m.material.json",
            R"({"format":"factoria.material/1","shader":"shaders/m\u00e1rmol.surface.glsl",)"
            R"("params":{"glow":{"type":"float","default":0,"doc":"g"}}})");
    for (const char* colors : {"", R"(,"materialColors":{"tar":[0.01,0.01,0.01]})"}) {
        CAPTURE(colors);
        p.entity = Json::parse(
            std::string(R"({"MeshRenderer":{"mesh":"assets/a.gltf","material":"materials/m.material.json")") + colors +
            "}}");
        const Json r = p.call(R"({"entity":"a"})");
        REQUIRE(codes(r) == std::multiset<std::string>{"too_dark"});
        CHECK(r["warnings"][0]["why"].get<std::string>().find("surface()") != std::string::npos);
    }
}

TEST_CASE("material.check: a scene gives one warning per finding, however many entities share it") {
    Project p;
    std::string entities;
    for (int i = 0; i < 250; ++i)
        entities += (i ? "," : "") + mesh_entity("e" + std::to_string(i), R"("color":[0.01,0.01,0.01,1])");
    p.write("scenes/main.scene.json", R"({"format":"factoria.scene/1","name":"main","entities":[)" + entities + "]}");
    const Json r = p.call(R"({"scene":"scenes/main.scene.json"})");
    CHECK(r["count"] == 1);
    CHECK_FALSE(r.contains("notListed"));
    CHECK(r["warnings"][0]["entities"] == 250);
    CHECK(r["warnings"][0]["entityIds"].size() == 5);
    CHECK_FALSE(r["warnings"][0].contains("entity"));
}

TEST_CASE("material.check: arguments that cannot be meant") {
    Project p;
    for (const char* args :
         {"{}", R"({"entity":"a","scene":"scenes/x.scene.json"})", R"({"scene":"scenes/none.scene.json"})",
          R"({"material":"materials/none.material.json"})", R"({"entity":"a","ignore":["too_brigt"]})",
          R"({"material":"../outside.material.json"})"}) {
        CAPTURE(args);
        CHECK_FALSE(p.registry.call("material.check", Json::parse(args)).ok);
    }
    CommandResult r = p.registry.call("material.check", Json::parse(R"({"entity":"a","ignore":["too_brigt"]})"));
    CHECK(r.error.dump().find("too_bright") != std::string::npos);
}

TEST_CASE("material.check: a displacement map that is not applied says why") {
    Project p;
    p.write("assets/wave.material.json", R"({"mode": "full"})");
    p.entity = Json::parse(R"({"MeshRenderer":{"mesh":"cube","displacementMap":"assets/rock.png",)"
                           R"("displacementScale":0.2,"material":"assets/wave.material.json"}})");
    Json r = p.call(R"({"entity":"a"})");
    REQUIRE(codes(r).count("displacement_ignored") == 1);
    for (const Json& w : r["warnings"])
        if (w["code"] == "displacement_ignored") {
            CHECK(w["field"] == "MeshRenderer.displacementMap");
            CHECK(w.dump().find("vertex()") != std::string::npos);
        }
    p.entity["MeshRenderer"].erase("material");
    CHECK(codes(p.call(R"({"entity":"a"})")).count("displacement_ignored") == 0);

    // A card with both its faces on the same points, and a triangle with no UVs.
    p.write("assets/card.gltf",
            R"({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0}], "meshes": [{"primitives": [
          {"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 3}, "indices": 4},
          {"attributes": {"POSITION": 0, "NORMAL": 2, "TEXCOORD_0": 3}, "indices": 5}]}],
        "accessors": [
          {"bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [0, 0, 0], "max": [1, 1, 0]},
          {"bufferView": 1, "componentType": 5126, "count": 3, "type": "VEC3"},
          {"bufferView": 2, "componentType": 5126, "count": 3, "type": "VEC3"},
          {"bufferView": 3, "componentType": 5126, "count": 3, "type": "VEC2"},
          {"bufferView": 4, "componentType": 5123, "count": 3, "type": "SCALAR"},
          {"bufferView": 5, "componentType": 5123, "count": 3, "type": "SCALAR"}],
        "bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": 36}, {"buffer": 0, "byteOffset": 36, "byteLength": 36},
          {"buffer": 0, "byteOffset": 72, "byteLength": 36}, {"buffer": 0, "byteOffset": 108, "byteLength": 24},
          {"buffer": 0, "byteOffset": 132, "byteLength": 6}, {"buffer": 0, "byteOffset": 140, "byteLength": 6}],
        "buffers": [{"byteLength": 148, "uri": "data:application/octet-stream;base64,)"
            "AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/"
            "AAAAAAAAAAAAAIC/AAAAAAAAAAAAAIC/AAAAAAAAAAAAAIC/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAABAAIAAAAAAAIA"
            "AQAAAA=="
            R"("}]})");
    p.entity["MeshRenderer"]["mesh"] = "assets/card.gltf";
    const Json card = p.call(R"({"entity":"a"})");
    REQUIRE(codes(card).count("displacement_ignored") == 1);
    CHECK(card.dump().find("opposite normals") != std::string::npos);
}
