// The PMX and PMD importers (assets_mmd.cpp, mmd_*.cpp). Every file here is built by the writers of mmd_writers.h: no
// file made by a real program is part of these tests.
#include <cgltf.h>
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <memory>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"
#include "mmd_model.h"
#include "mmd_writers.h"

using namespace fa;
using namespace fa::testing;

namespace {

struct Glb {
    std::string bytes;
    std::shared_ptr<cgltf_data> data;

    const cgltf_node& node(const std::string& name) const {
        for (std::size_t i = 0; i < data->nodes_count; ++i)
            if (data->nodes[i].name && name == data->nodes[i].name) return data->nodes[i];
        FAIL("no node " << name);
        return data->nodes[0];
    }
    Vec3 world(const std::string& name) const {
        const cgltf_node* n = &node(name);
        float m[16];
        cgltf_node_transform_world(n, m);
        return {m[12], m[13], m[14]};
    }
    std::vector<float> values(const cgltf_accessor* a) const {
        std::vector<float> out(a->count * cgltf_num_components(a->type));
        cgltf_accessor_unpack_floats(a, out.data(), out.size());
        return out;
    }
    const cgltf_primitive& primitive(std::size_t i) const {
        const cgltf_mesh* mesh = node("Mesh").mesh;
        REQUIRE(mesh);
        REQUIRE(i < mesh->primitives_count);
        return mesh->primitives[i];
    }
    std::vector<float> attribute(cgltf_attribute_type type, std::size_t primitiveIndex = 0) const {
        const cgltf_primitive& p = primitive(primitiveIndex);
        for (std::size_t i = 0; i < p.attributes_count; ++i)
            if (p.attributes[i].type == type) return values(p.attributes[i].data);
        return {};
    }
};

Glb read_glb(const std::string& bytes) {
    Glb g;
    g.bytes = bytes;
    cgltf_options options{};
    cgltf_data* data = nullptr;
    REQUIRE(cgltf_parse(&options, g.bytes.data(), g.bytes.size(), &data) == cgltf_result_success);
    g.data = std::shared_ptr<cgltf_data>(data, cgltf_free);
    REQUIRE(cgltf_load_buffers(&options, data, nullptr) == cgltf_result_success);
    REQUIRE(cgltf_validate(data) == cgltf_result_success);
    return g;
}

void near3(Vec3 v, Vec3 want) {
    CHECK(v.x == doctest::Approx(want.x).epsilon(1e-4).scale(1.0));
    CHECK(v.y == doctest::Approx(want.y).epsilon(1e-4).scale(1.0));
    CHECK(v.z == doctest::Approx(want.z).epsilon(1e-4).scale(1.0));
}

Vec3 at(const std::vector<float>& v, std::size_t i) {
    REQUIRE(v.size() >= (i + 1) * 3);
    return {v[i * 3], v[i * 3 + 1], v[i * 3 + 2]};
}

bool said(const Json& warnings, const std::string& part) {
    return std::any_of(warnings.begin(), warnings.end(),
                       [&](const Json& w) { return w.get<std::string>().find(part) != std::string::npos; });
}

// A 24-bit BMP of one pixel.
std::string tiny_bmp(int r, int g, int b) {
    MmdBytes out;
    out.out = "BM";
    out.u32(58);
    out.u32(0);
    out.u32(54);
    out.u32(40);
    out.i32(1);
    out.i32(1);
    out.u16(1);
    out.u16(24);
    for (int k = 0; k < 6; ++k) out.u32(0);
    out.u8(std::uint32_t(b));
    out.u8(std::uint32_t(g));
    out.u8(std::uint32_t(r));
    out.u8(0);
    return out.out;
}

// The model's folder: the file, its pictures (the face's by another case) and a read-me.
std::filesystem::path model_folder(AssetsProject& p, const std::string& file, const std::string& bytes) {
    const std::filesystem::path folder = std::filesystem::path(p.tmp.path) / "model";
    std::filesystem::create_directories(folder / "tex");
    write_all(folder / file, bytes);
    write_png(folder / "tex" / "face.png", make_image(4, 4, {200, 150, 120, 255}));
    write_png(folder / "s.spa", make_image(2, 2, {40, 40, 40, 255}));
    Image ramp = make_image(4, 4, {255, 255, 255, 255});
    fill_rect(ramp, 0, 3, 4, 1, {200, 100, 50, 255});
    write_png(folder / "ramp.png", ramp);
    write_all(folder / "readme.txt", "do not redistribute");
    return folder / file;
}

Json import_file(AssetsProject& p, const std::filesystem::path& source, const Json& more = Json::object()) {
    Json args = more;
    args["source"] = fs::path_to_utf8(source);
    args["path"] = "assets/models/hero.glb";
    return p.ok("assets.import", args);
}

}  // namespace

TEST_CASE("mmd pmx: a model becomes a glb facing +Z, its joints, humanoid roles and morph targets") {
    AssetsProject p;
    PmxOptions options;
    options.sdef = {2};
    const Json r = import_file(p, model_folder(p, "hero.pmx", write_pmx(mmd_character(), options)));
    CHECK(r["details"]["format"] == "pmx 2.0");
    CHECK(r["details"]["name"] == "テスト");
    CHECK(r["details"]["sdefVertices"] == 1);
    CHECK(r["details"]["vertices"] == 4);
    CHECK(r["details"]["triangles"] == 2);
    CHECK(r["details"]["ikChains"] == 1);
    CHECK(r["details"]["humanoidBones"]["head"] == "head");
    CHECK(r["details"]["humanoidBones"]["leftUpperLeg"] == "leg_l");
    CHECK(r["details"]["humanoidBones"]["leftLowerLeg"] == "knee_l");
    CHECK(r["details"]["originalNames"]["head"] == "頭");
    CHECK(said(r["warnings"], "SDEF"));
    CHECK(said(r["warnings"], "licence"));
    CHECK(said(r["warnings"], "missing.png"));
    CHECK(r["details"]["readmeFiles"] == Json::array({"readme.txt"}));

    const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
    near3(g.world("head"), {0.0f, 1.28f, 0.0f});
    // Left is +X, and what was in front (-Z in the file) is +Z.
    near3(g.world("leg_l"), {0.08f, 0.8f, 0.0f});
    near3(g.world("knee_l"), {0.08f, 0.44f, 0.008f});
    near3(g.world("eye_l"), {0.04f, 1.32f, 0.064f});

    const std::vector<float> positions = g.attribute(cgltf_attribute_type_position);
    near3(at(positions, 0), {0.0f, 1.28f, 0.08f});
    near3(at(g.attribute(cgltf_attribute_type_normal), 0), {0.0f, 0.0f, 1.0f});
    // Each triangle is turned over: (0, 1, 2) of the file is (0, 2, 1).
    const std::vector<float> indices = g.values(g.primitive(0).indices);
    REQUIRE(indices.size() == 3);
    CHECK(indices[1] == 2.0f);
    CHECK(indices[2] == 1.0f);

    const cgltf_primitive& prim = g.primitive(0);
    const cgltf_mesh* mesh = g.node("Mesh").mesh;
    REQUIRE(mesh->target_names_count == 3);
    std::vector<std::string> names;
    for (std::size_t i = 0; i < mesh->target_names_count; ++i) names.push_back(mesh->target_names[i]);
    CHECK(names == std::vector<std::string>{"blink", "aa", "eyes_smile"});
    auto delta = [&](std::size_t target) {
        REQUIRE(target < prim.targets_count);
        for (std::size_t i = 0; i < prim.targets[target].attributes_count; ++i)
            if (prim.targets[target].attributes[i].type == cgltf_attribute_type_position)
                return g.values(prim.targets[target].attributes[i].data);
        return std::vector<float>{};
    };
    near3(at(delta(0), 2), {0.0f, -0.04f, 0.0f});
    near3(at(delta(1), 1), {0.008f, 0.0f, 0.016f});
    // The group: half a blink and a whole "aa".
    near3(at(delta(2), 2), {0.0f, -0.02f, 0.0f});
    near3(at(delta(2), 1), {0.008f, 0.0f, 0.016f});
    CHECK(said(r["warnings"], "1 of materials"));
    CHECK(r["details"]["boneMorphs"] == 1);

    REQUIRE(g.data->skins_count == 1);
    const std::vector<float> weights = g.attribute(cgltf_attribute_type_weights);
    REQUIRE(weights.size() >= 8);
    CHECK(weights[0] == doctest::Approx(1.0f));
    CHECK(weights[4] == doctest::Approx(0.75f));
}

TEST_CASE("mmd pmx: toon materials, pictures found without case, provenance and a prefab that loads") {
    AssetsProject p;
    const Json r = import_file(p, model_folder(p, "hero.pmx", write_pmx(mmd_character())));
    CHECK(r["details"]["toonMaterials"] == 2);
    // The picture is face.png on the disk: its name is the model's spelling, the same on every system.
    const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
    REQUIRE(g.data->images_count > 0);
    REQUIRE(g.data->images[0].name);
    CHECK(std::string(g.data->images[0].name) == "Face");

    const Json face = parse_json(read_all(p.file("assets/models/hero.material0.material.json")), "face").value();
    const Json body = parse_json(read_all(p.file("assets/models/hero.material1.material.json")), "body").value();
    CAPTURE(face.dump());
    CAPTURE(body.dump());
    CHECK(face["shader"] == "shaders/stock_toon.surface.glsl");
    CHECK(face.dump().find("assets/models/hero_") != std::string::npos);  // the sphere map is its matcap
    CHECK(p.exists("shaders/stock_toon.surface.glsl"));
    CHECK(p.exists("assets/models/hero_0.png"));

    const Json manifest = p.manifest();
    CHECK(manifest.dump().find("undetermined") != std::string::npos);

    const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "prefab").value();
    const Json& components = prefab.at("entity").at("components");
    CHECK(components.at("MeshRenderer").at("mesh") == "assets/models/hero.glb");
    CHECK(components.at("MeshRenderer").at("materials").size() == 2);
    CHECK(components.at("MorphWeights").at("names") == Json::array({"blink", "aa", "eyes_smile"}));
    CHECK(components.contains("Face"));
    CHECK(components.contains("Animator"));
    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(p.tmp.path / "game");
    World world;
    LoadReport report;
    const Entity root = instantiate_prefab(world, "assets/models/hero.prefab.json", kNullEntity, report);
    fs::set_project_root(before);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    REQUIRE(!root.is_null());
    CHECK(world.get<MorphWeights>(root) != nullptr);
}

TEST_CASE("mmd pmx: wide indices, UTF-8 text, extra uvs, dual quaternions and version 2.1 read alike") {
    mmd::Model model = mmd_character();
    for (const int size : {1, 2, 4}) {
        CAPTURE(size);
        PmxOptions o;
        o.indexSize = size;
        o.utf8 = size == 2;
        o.extraUvs = size == 4 ? 2 : 0;
        o.version = size == 4 ? 2.1f : 2.0f;
        o.qdef = {3};
        const std::string bytes = write_pmx(model, o);
        auto read = mmd::read_pmx({reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()}, "a.pmx", {});
        REQUIRE_MESSAGE(read.ok(), (read.ok() ? std::string() : read.error().message));
        CHECK(read->vertices.size() == 4);
        CHECK(read->qdef == 1);
        CHECK(read->bones.size() == model.bones.size());
        CHECK(read->bones[11].name == "左足ＩＫ");
        CHECK(read->bones[11].links.size() == 2);
        CHECK(read->bones[11].links[0].limited);
        CHECK(read->morphs.size() == 5);
        CHECK(read->materials[0].texture == "tex\\Face.PNG");
        CHECK(read->comment == "Line one\nLine two");
    }
}

TEST_CASE("mmd pmd: the same character, its names in code page 932, a knee that bends one way") {
    AssetsProject p;
    const mmd::Model model = mmd_character();
    const std::string bytes = write_pmd(model);
    auto read = mmd::read_pmd({reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()}, "a.pmd", {});
    REQUIRE_MESSAGE(read.ok(), (read.ok() ? std::string() : read.error().message));
    CHECK(read->bones[4].name == "頭");
    CHECK(read->bones[11].name == "左足ＩＫ");
    REQUIRE(read->bones[11].links.size() == 2);
    CHECK(read->bones[11].links[0].limited);  // ひざ
    CHECK_FALSE(read->bones[11].links[1].limited);
    CHECK(read->bones[11].ikLimit == doctest::Approx(2.0f));
    CHECK(read->materials[0].sphere == "s.spa");
    CHECK(read->materials[0].texture == "tex\\Face.PNG");
    REQUIRE(read->morphs.size() == 2);  // the base morph is gone
    CHECK(read->morphs[0].name == "まばたき");
    REQUIRE(read->morphs[0].vertices.size() == 1);
    CHECK(read->morphs[0].vertices[0].vertex == 2);

    const Json r = import_file(p, model_folder(p, "hero.pmd", bytes), Json::object({{"scale", 0.1}}));
    CHECK(r["details"]["format"] == "pmd 1.0");
    CHECK(r["details"]["humanoidBones"]["rightFoot"] == "ankle_r");
    CHECK(r["details"]["morphTargets"] == Json::array({"blink", "aa"}));
    const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
    near3(g.world("head"), {0.0f, 1.6f, 0.0f});
}

TEST_CASE("mmd: the same file gives the same bytes twice") {
    AssetsProject a, b;
    const std::string bytes = write_pmx(mmd_character());
    const Json r = import_file(a, model_folder(a, "hero.pmx", bytes));
    import_file(b, model_folder(b, "hero.pmx", bytes));
    for (const Json& f : r.at("written")) {
        const std::string path = f.at("path").get<std::string>();
        CAPTURE(path);
        CHECK(without_source(read_all(a.file(path)), path) == without_source(read_all(b.file(path)), path));
    }
}

TEST_CASE("mmd: a picture outside the model's folder is never read") {
    AssetsProject p;
    mmd::Model model = mmd_character();
    model.materials[0].texture = "..\\secret.png";
    model.materials[0].sphere.clear();
    model.materials[1].texture = fs::path_to_utf8(std::filesystem::path(p.tmp.path) / "secret.png");
    model.materials[1].toon.clear();
    write_png(std::filesystem::path(p.tmp.path) / "secret.png", make_image(2, 2, {1, 2, 3, 255}));
    const Json r = import_file(p, model_folder(p, "hero.pmx", write_pmx(model)));
    CHECK(r["details"]["missingTextures"].size() == 2);
    CHECK_FALSE(p.exists("assets/models/hero_0.png"));
}

TEST_CASE("mmd: a BMP picture becomes a PNG") {
    AssetsProject p;
    mmd::Model model = mmd_character();
    model.materials[1].texture = "skin.bmp";
    const std::filesystem::path source = model_folder(p, "hero.pmx", write_pmx(model));
    write_all(source.parent_path() / "skin.bmp", tiny_bmp(10, 20, 30));
    const Json r = import_file(p, source);
    CHECK_FALSE(r["details"].contains("missingTextures"));
    bool found = false;
    for (const Json& f : r.at("written")) {
        const std::string path = f.at("path").get<std::string>();
        if (!ends_with(path, ".png")) continue;
        const Image image = read_png(p.file(path));
        if (image.width == 1) found = get(image, 0, 0) == Rgba{10, 20, 30, 255};
    }
    CHECK(found);
}

// ---- hostile files ------------------------------------------------------------------------------------------------

TEST_CASE("mmd: a file cut at any length is an error or a whole model, never a crash") {
    const mmd::Model model = mmd_character();
    const std::string pmx = write_pmx(model);
    for (std::size_t n = 0; n < pmx.size(); ++n) {
        const std::vector<std::uint8_t> cut(pmx.begin(), pmx.begin() + std::ptrdiff_t(n));
        const auto read = mmd::read_pmx(cut, "a.pmx", {});
        CAPTURE(n);
        CHECK_FALSE(read.ok());
    }
    // A .pmd may end after its display lists, its English names or its toon names.
    const std::string pmd = write_pmd(model);
    std::size_t whole = 0;
    for (std::size_t n = 0; n < pmd.size(); ++n) {
        const std::vector<std::uint8_t> cut(pmd.begin(), pmd.begin() + std::ptrdiff_t(n));
        const auto read = mmd::read_pmd(cut, "a.pmd", {});
        if (read.ok()) ++whole;
    }
    CHECK(whole == 3);
}

TEST_CASE("mmd: counts that the file cannot hold, limits, cycles and references out of range") {
    const mmd::Model model = mmd_character();
    auto read = [](const std::string& bytes, const ImportLimits& limits = {}) {
        return mmd::read_pmx({reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()}, "a.pmx", limits);
    };
    // The vertex count is the first number after the four texts.
    PmxOptions o;
    o.utf8 = true;
    std::string bytes = write_pmx(model, o);
    const std::size_t countAt = 4 + 4 + 1 + 8 + 4 * 4 + model.name.size() + model.nameEnglish.size() +
                                model.comment.size() + model.commentEnglish.size();
    for (const std::uint32_t bad : {0x7FFFFFFFu, 0xFFFFFFFFu, 1000000u}) {
        CAPTURE(bad);
        std::string huge = bytes;
        for (std::size_t k = 0; k < 4; ++k) huge[countAt + k] = char((bad >> (8 * k)) & 0xFFu);
        CHECK_FALSE(read(huge).ok());
    }
    ImportLimits few;
    few.maxVertices = 3;
    const auto limited = read(bytes, few);
    REQUIRE_FALSE(limited.ok());
    CHECK(limited.error().message.find("vertices") != std::string::npos);

    mmd::Model broken = model;
    broken.bones[0].parent = 4;  // centre -> head -> neck -> upper body -> centre
    broken.bones[5].parent = 99;
    broken.morphs[2].group = {{2, 1.0f}, {77, 1.0f}};  // itself, and one that is not there
    broken.morphs[0].vertices.push_back({1000, {1, 1, 1}});
    PmxOptions wide;
    wide.indexSize = 4;
    const auto cut = read(write_pmx(broken, wide));
    REQUIRE_MESSAGE(cut.ok(), (cut.ok() ? std::string() : cut.error().message));
    std::string warnings;
    for (const std::string& w : cut->warnings) warnings += w + "\n";
    CHECK(warnings.find("cycles") != std::string::npos);
    CHECK(warnings.find("were dropped") != std::string::npos);

    broken = model;
    broken.indices[0] = 200;
    CHECK_FALSE(read(write_pmx(broken)).ok());
}

TEST_CASE("mmd: what hangs by rigid bodies becomes SpringBones, the raw values kept") {
    mmd::Model model = mmd_character();
    auto bone = [&](const char* name, int parent, Vec3 at) {
        mmd::Bone b;
        b.name = name;
        b.parent = parent;
        b.position = at;
        model.bones.push_back(b);
    };
    bone("hair1", 4, {0, 17, 1});      // 14
    bone("hair2", 14, {0, 15, 2});     // 15
    bone("hair_tip", 15, {0, 13, 2});  // 16
    auto body = [&](int on, int mode, int shape, Vec3 size, Vec3 at) {
        mmd::RigidBody b;
        b.name = "body";
        b.bone = on;
        b.mode = mode;
        b.shape = shape;
        b.size = size;
        b.position = at;
        b.moveDamping = 0.5f;
        model.bodies.push_back(b);
    };
    body(4, 0, 0, {1.5f, 0, 0}, {0, 17, 0});       // the head: a sphere
    body(14, 1, 2, {0.25f, 2, 0}, {0, 16, 1.5f});  // the hair
    body(15, 1, 0, {0.25f, 0, 0}, {0, 14, 2});
    body(1, 0, 2, {0.5f, 2, 0}, {0, 10, 0});  // the hips: a capsule
    mmd::Joint joint;
    joint.a = 0;
    joint.b = 1;
    joint.rotationMin = {-0.5f, 0, 0};
    joint.rotationMax = {0.5f, 0, 0};
    model.joints.push_back(joint);

    for (const bool pmd : {false, true}) {
        CAPTURE(pmd);
        AssetsProject p;
        const Json r =
            import_file(p, model_folder(p, pmd ? "hero.pmd" : "hero.pmx", pmd ? write_pmd(model) : write_pmx(model)));
        CHECK(r["details"]["springChains"] == 1);
        CHECK(r["details"]["colliders"] == 2);
        CHECK(said(r["warnings"], "approximation"));
        const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "prefab").value();
        const Json& springs = prefab.at("entity").at("components").at("SpringBones");
        CAPTURE(springs.dump());
        CHECK(springs.at("chains").at(0).at("root") == "hair1");
        CHECK(springs.at("chains").at(0).at("radius").get<double>() == doctest::Approx(0.02));
        const Json& head = springs.at("colliders").at(0);
        CHECK(head.at("bone") == "head");
        CHECK(head.at("radius").get<double>() == doctest::Approx(0.12));
        CHECK(head.at("offset").at(1).get<double>() == doctest::Approx(0.08));
        // The capsule lies along the body's own Y.
        const Json& hips = springs.at("colliders").at(1);
        CHECK(hips.at("offset").at(1).get<double>() == doctest::Approx(-0.16));
        CHECK(hips.at("tail").at(1).get<double>() == doctest::Approx(0.0));

        const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
        const std::string glb = read_all(p.file("assets/models/hero.glb"));
        CHECK(glb.find("factoriaMmdPhysics") != std::string::npos);
        CHECK(g.node("hair2").extras.data != nullptr);
        CHECK(std::string(g.node("hair2").extras.data).find("\"chain\":\"hair1\"") != std::string::npos);
    }
}

TEST_CASE("mmd pmd: a bone of type 9 takes the share in its IK parent field from the bone in its tail field") {
    mmd::Model model = mmd_character();
    for (const float ratio : {0.5f, -0.5f}) {
        CAPTURE(ratio);
        model.bones[13].appendSource = 12;
        model.bones[13].appendRotate = true;
        model.bones[13].appendRatio = ratio;
        const std::string bytes = write_pmd(model);
        const auto read =
            mmd::read_pmd({reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()}, "a.pmd", {});
        REQUIRE(read.ok());
        CHECK(read->bones[13].appendSource == 12);
        CHECK(read->bones[13].appendRotate);
        CHECK(read->bones[13].appendRatio == doctest::Approx(ratio));
    }
}

namespace {

// A dynamic body of a sphere on `bone`.
void hang(mmd::Model& model, int bone) {
    mmd::RigidBody b;
    b.name = "body";
    b.bone = bone;
    b.mode = 1;
    b.size = {0.25f, 0, 0};
    b.position = model.bones[std::size_t(bone)].position;
    model.bodies.push_back(b);
}

int add_bone(mmd::Model& model, const std::string& name, int parent, Vec3 at) {
    mmd::Bone b;
    b.name = name;
    b.parent = parent;
    b.position = at;
    model.bones.push_back(b);
    return int(model.bones.size()) - 1;
}

}  // namespace

TEST_CASE("mmd: two bones at one place cut the chain, and every chain counted can spring") {
    mmd::Model model = mmd_character();
    const int one = add_bone(model, "hair1", 4, {0, 17, 1});
    const int two = add_bone(model, "hair2", one, {0, 17, 1});
    const int three = add_bone(model, "hair3", two, {0, 15, 2});
    add_bone(model, "hair_tip", three, {0, 13, 2});
    for (const int bone : {one, two, three}) hang(model, bone);

    AssetsProject p;
    const std::filesystem::path source = model_folder(p, "hero.pmx", write_pmx(model));
    const Json r =
        p.ok("assets.import", Json::object({{"source", fs::path_to_utf8(source)}, {"path", "assets/models/twin.glb"}}));
    CHECK(r["details"]["springChains"] == 2);
    const Json prefab = parse_json(read_all(p.file("assets/models/twin.prefab.json")), "prefab").value();
    const Json& springs = prefab.at("entity").at("components").at("SpringBones");
    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(p.tmp.path / "game");
    const auto skeleton = load_skeleton("assets/models/twin.glb");
    fs::set_project_root(before);
    REQUIRE(skeleton.ok());
    const auto issues = spring_bones_check(springs.at("chains"), springs.value("colliders", Json()), skeleton->get());
    CHECK_MESSAGE(issues.empty(), (issues.empty() ? std::string() : issues.front().message));
}

TEST_CASE("mmd: chains that do not fit in a skin's joints are left still, those with the least weight first") {
    mmd::Model model = mmd_character();
    std::vector<int> roots;
    for (int chain = 0; chain < 7; ++chain) {
        int parent = 4;
        for (int k = 0; k < 90; ++k) {
            parent = add_bone(model, "c" + std::to_string(chain) + "_" + std::to_string(k), parent,
                              {float(chain) + 1.0f, 17.0f - 0.1f * float(k), 1.0f});
            hang(model, parent);
            if (k == 0) roots.push_back(parent);
        }
    }
    // Chains 0 and 3 skin nothing.
    for (const int chain : {1, 2, 4, 5, 6}) {
        mmd::Vertex v = model.vertices[0];
        v.bones = {roots[std::size_t(chain)], -1, -1, -1};
        model.vertices.push_back(v);
    }
    PmxOptions wide;
    wide.indexSize = 2;

    AssetsProject p;
    const Json r = import_file(p, model_folder(p, "hero.pmx", write_pmx(model, wide)));
    CHECK(r["details"]["springChains"] == 5);
    CHECK(r["details"]["joints"].get<int>() <= kSkinMaxJoints);
    CHECK(said(r["warnings"], "2 chains with the least weight were left still"));
    const Json prefab = parse_json(read_all(p.file("assets/models/hero.prefab.json")), "prefab").value();
    std::vector<std::string> sprung;
    for (const Json& c : prefab.at("entity").at("components").at("SpringBones").at("chains"))
        sprung.push_back(c.at("root").get<std::string>());
    CHECK(sprung == std::vector<std::string>{"c1_0", "c2_0", "c4_0", "c5_0", "c6_0"});
}

TEST_CASE("mmd: over a skin's joints, no weight is lost where every bone above is without weights") {
    mmd::Model model = mmd_character();
    const int holder = add_bone(model, "holder", -1, {0, 0, 0});
    for (int k = 0; k < 600; ++k) {
        const int bone = add_bone(model, "gem" + std::to_string(k), holder, {0.01f * float(k), 1, 0});
        mmd::Vertex v = model.vertices[0];
        v.bones = {bone, -1, -1, -1};
        v.weights = {1, 0, 0, 0};
        model.vertices.push_back(v);
        const std::uint32_t at = std::uint32_t(model.vertices.size()) - 1;
        model.indices.insert(model.indices.end(), {at, 1, 2});
        model.materials.back().indexCount += 3;
    }
    PmxOptions wide;
    wide.indexSize = 2;

    AssetsProject p;
    const Json r = import_file(p, model_folder(p, "hero.pmx", write_pmx(model, wide)));
    CHECK(r["details"]["joints"].get<int>() <= kSkinMaxJoints);
    CHECK(said(r["warnings"], "handed it to their parents"));
    const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
    const std::vector<float> weights = g.attribute(cgltf_attribute_type_weights, 1);
    REQUIRE(weights.size() >= 600 * 4);
    std::size_t lost = 0;
    for (std::size_t i = 0; i + 3 < weights.size(); i += 4)
        lost += std::abs(weights[i] + weights[i + 1] + weights[i + 2] + weights[i + 3] - 1.0f) > 0.01f ? 1u : 0u;
    CHECK(lost == 0);
}

TEST_CASE("mmd: a model with weights in several trees of bones has them under one node, each where it was") {
    mmd::Model model = mmd_character();
    const int prop = add_bone(model, "prop", -1, {3, 2, 0});
    mmd::Vertex v = model.vertices[0];
    v.bones = {prop, -1, -1, -1};
    v.weights = {1, 0, 0, 0};
    model.vertices.push_back(v);
    model.indices.insert(model.indices.end(), {4, 1, 2});
    model.materials.back().indexCount += 3;

    AssetsProject p;
    import_file(p, model_folder(p, "hero.pmx", write_pmx(model)));
    const Glb g = read_glb(read_all(p.file("assets/models/hero.glb")));
    REQUIRE(g.node("prop").parent != nullptr);
    CHECK(std::string(g.node("prop").parent->name) == "Armature");
    CHECK(g.node("leg_ik_l").parent == g.node("prop").parent);
    near3(g.world("prop"), {0.24f, 0.16f, 0.0f});
    near3(g.world("head"), {0.0f, 1.28f, 0.0f});
}

#ifdef __APPLE__
TEST_CASE("mmd: a picture whose accents are composed another way on disk is found") {
    AssetsProject p;
    mmd::Model model = mmd_character();
    model.materials[1].texture = "\u304C.png";  // one character
    const std::filesystem::path source = model_folder(p, "hero.pmx", write_pmx(model));
    // The same name as a letter and its mark, as a copy from an archive may leave it.
    write_png(source.parent_path() / std::filesystem::path(u8"\u304B\u3099.png"), make_image(2, 2, {9, 9, 9, 255}));
    const Json r = import_file(p, source);
    CHECK_FALSE(r["details"].contains("missingTextures"));
}
#endif
