// M129.2: the clusters of a glTF model: which models can have them and why not, and the cache.

#include <doctest.h>

#include <chrono>
#include <cstring>
#include <filesystem>
#include <set>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_cluster_model.h"
#include "mesh_cluster_shapes.h"

using namespace fa;
using namespace fa::clusters;
using namespace fa::cluster_shapes;

namespace {

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_clusters_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

// Writes models/<name>.gltf and .bin: one node, one primitive per part of the source, each with its own material.
// `edit` changes the document before it is written.
std::string
write_model(const std::string& name, const Source& s, const std::function<void(Json&)>& edit = [](Json&) {}) {
    std::vector<std::uint8_t> bin;
    Json views = Json::array(), accessors = Json::array();
    auto add = [&](const void* data, std::size_t bytes, int componentType, const char* type, std::size_t count) {
        const std::size_t offset = bin.size();
        bin.resize(offset + bytes);
        std::memcpy(bin.data() + offset, data, bytes);
        views.push_back({{"buffer", 0}, {"byteOffset", offset}, {"byteLength", bytes}});
        accessors.push_back(
            {{"bufferView", views.size() - 1}, {"componentType", componentType}, {"type", type}, {"count", count}});
        return int(accessors.size()) - 1;
    };
    const std::size_t n = s.positions.size();
    const int position = add(s.positions.data(), n * 12, 5126, "VEC3", n);
    accessors[0]["min"] = {-1000, -1000, -1000};
    accessors[0]["max"] = {1000, 1000, 1000};
    Json attributes = {{"POSITION", position}};
    if (!s.normals.empty()) attributes["NORMAL"] = add(s.normals.data(), n * 12, 5126, "VEC3", n);
    if (!s.uv0.empty()) attributes["TEXCOORD_0"] = add(s.uv0.data(), n * 8, 5126, "VEC2", n);
    // A skinned source brings its attributes and, for a test that animates a node, the keys of a small translation.
    int times = -1, moves = -1;
    if (!s.joints.empty()) {
        attributes["JOINTS_0"] = add(s.joints.data(), n * 8, 5123, "VEC4", n);
        attributes["WEIGHTS_0"] = add(s.weights.data(), n * 8, 5123, "VEC4", n);
        accessors.back()["normalized"] = true;
        const float seconds[2] = {0.0f, 1.0f}, keys[6] = {0, 0, 0, 0, 1, 0};
        times = add(seconds, sizeof seconds, 5126, "SCALAR", 2);
        accessors.back()["min"] = {0.0f};
        accessors.back()["max"] = {1.0f};
        moves = add(keys, sizeof keys, 5126, "VEC3", 2);
    }
    Json primitives = Json::array(), materials = Json::array();
    std::vector<SourcePart> parts = s.parts;
    if (parts.empty()) {
        SourcePart all;
        all.indexCount = std::uint32_t(s.indices.size());
        parts.push_back(all);
    }
    for (const SourcePart& part : parts) {
        const int indices =
            add(s.indices.data() + part.firstIndex, std::size_t(part.indexCount) * 4, 5125, "SCALAR", part.indexCount);
        primitives.push_back({{"attributes", attributes}, {"indices", indices}, {"material", materials.size()}});
        materials.push_back({{"name", "mat" + std::to_string(materials.size())}});
    }
    Json doc = Json::object();
    doc["asset"]["version"] = "2.0";
    if (times >= 0) doc["extras"] = {{"times", times}, {"moves", moves}};
    doc["scene"] = 0;
    doc["scenes"] = Json::array({Json{{"nodes", Json::array({0})}}});
    doc["nodes"] = Json::array({Json{{"mesh", 0}}});
    doc["meshes"] = Json::array({Json{{"name", name}, {"primitives", primitives}}});
    doc["materials"] = materials;
    doc["accessors"] = accessors;
    doc["bufferViews"] = views;
    doc["buffers"] = Json::array({Json{{"byteLength", bin.size()}, {"uri", name + ".bin"}}});
    edit(doc);
    const std::string path = "models/" + name + ".gltf";
    REQUIRE(fs::write_bytes("models/" + name + ".bin", bin.data(), bin.size()).ok());
    REQUIRE(fs::write_text(path, doc.dump()).ok());
    return path;
}

ModelClusters clusters_of(const std::string& path, Mode mode, Make make = Make::File) {
    auto r = cluster_model(path, mode, ImportLimits{}, {}, make);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

}  // namespace

TEST_CASE("mesh cluster model: a dense model gets a file, and the cache hit does no work") {
    TempProject project;
    const std::string path = write_model("torus", torus(160, 40));
    const ModelClusters first = clusters_of(path, Mode::On);
    CHECK(first.why.empty());
    CHECK(first.built);
    CHECK(first.file == cache_path(path));
    CHECK(first.triangles == 160u * 40u * 2u);
    CHECK(first.clusters > 100);
    CHECK(first.levels > 4);
    CHECK(first.coarsestTriangles < first.triangles / 20);
    CHECK(first.fileBytes == fs::file_size(first.file));
    CHECK(first.pages >= 1);
    CHECK(first.rootClusters >= 3);  // one material each at the least

    // Three materials, three parts, with their names.
    const std::uint64_t size = fs::file_size(first.file);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(first.file, offset, n); };
    auto info = read_cluster_info(read, size, first.file);
    REQUIRE(info.ok());
    REQUIRE(info->parts.size() == 3);
    CHECK(info->parts[2].name == "mat2");
    CHECK(info->parts[2].material == 2);
    CHECK((info->attributes & (kHasUv0 | kHasTangents)) == (kHasUv0 | kHasTangents));
    CHECK((info->attributes & (kHasUv1 | kHasColors)) == 0);

    const auto stamp = fs::modified_time(first.file);
    const ModelClusters again = clusters_of(path, Mode::On);
    CHECK_FALSE(again.built);
    CHECK(again.clusters == first.clusters);
    CHECK(again.coarsestTriangles == first.coarsestTriangles);
    CHECK(again.fileBytes == first.fileBytes);
    CHECK(fs::modified_time(first.file) == stamp);

    // Another content of the external buffer is another file.
    Source moved = torus(160, 40);
    for (Vec3& p : moved.positions) p.y += 1.0f;
    write_model("torus", moved);
    CHECK(clusters_of(path, Mode::On).built);
    CHECK_FALSE(clusters_of(path, Mode::On).built);

    // A damaged file in the cache is made again.
    auto bytes = fs::read_bytes(first.file);
    REQUIRE(bytes.ok());
    (*bytes)[bytes->size() - 3] ^= 0x10;
    REQUIRE(fs::write_bytes(first.file, bytes->data(), bytes->size()).ok());
    CHECK(clusters_of(path, Mode::On).built);
}

TEST_CASE("mesh cluster model: auto starts at its triangle count, and on takes anything over one cluster") {
    TempProject project;
    const std::string small = write_model("small", torus(40, 20));
    const ModelClusters automatic = clusters_of(small, Mode::Auto);
    CHECK(automatic.why.find("too few triangles (1600)") != std::string::npos);
    CHECK(automatic.fix.find("\"on\"") != std::string::npos);
    CHECK_FALSE(fs::exists(cache_path(small)));
    CHECK(clusters_of(small, Mode::On, Make::Reasons).why.empty());
    CHECK_FALSE(fs::exists(cache_path(small)));  // asked only for reasons
    const ModelClusters numbers = clusters_of(small, Mode::On, Make::Numbers);
    CHECK(numbers.clusters > 0);
    CHECK(numbers.fileBytes > 0);
    CHECK(numbers.file.empty());
    CHECK_FALSE(fs::exists(cache_path(small)));
    CHECK(clusters_of(small, Mode::On).built);

    const std::string tiny = write_model("tiny", torus(8, 4));
    CHECK(clusters_of(tiny, Mode::On).why.find("too few triangles (64)") != std::string::npos);
    CHECK(clusters_of(tiny, Mode::Off).why.find("\"off\"") != std::string::npos);
    CHECK(clusters_of("models/box.obj", Mode::On).why.find("not a glTF") != std::string::npos);

    const std::string dense = write_model("dense", torus(280, 180));  // 100'800 triangles
    CHECK(clusters_of(dense, Mode::Auto, Make::Reasons).why.empty());
}

TEST_CASE("mesh cluster model: a model with wind weights gets clusters that keep them") {
    TempProject project;
    // The second primitive alone has COLOR_1 (its positions, as three floats): the others stand still.
    const std::string path = write_model("windy", torus(160, 40),
                                         [](Json& d) { d["meshes"][0]["primitives"][1]["attributes"]["COLOR_1"] = 0; });
    const ModelClusters made = clusters_of(path, Mode::On);
    CHECK_MESSAGE(made.built, made.why);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(made.file, offset, n); };
    auto info = read_cluster_info(read, fs::file_size(made.file), made.file);
    REQUIRE_MESSAGE(info.ok(), (info.ok() ? std::string() : info.error().message));
    CHECK((info->attributes & kHasColors1) != 0);
    int moved = 0, still = 0;
    for (const Cluster& c : info->clusters) ++(c.wind > 0 ? moved : still);
    CHECK(moved > 0);
    CHECK(still > 0);
}

TEST_CASE("mesh cluster model: what moves or shows what is behind it gets no clusters, and says why") {
    TempProject project;
    const Source shape = torus(40, 20);
    auto why = [&](const std::function<void(Json&)>& edit) {
        const ModelClusters r = clusters_of(write_model("m", shape, edit), Mode::On);
        CHECK_FALSE(r.built);
        CHECK(r.file.empty());
        CHECK_FALSE(r.fix.empty());
        return r.why;
    };
    // A skin is no reason by itself (skinned models have clusters); more than four joints per vertex is.
    CHECK(why([](Json& d) {
              d["nodes"][0]["skin"] = 0;
              d["skins"] = Json::array({Json{{"joints", Json::array({0})}}});
              d["meshes"][0]["primitives"][0]["attributes"]["JOINTS_1"] = 0;
          }).find("skinned with more than four joints") != std::string::npos);
    CHECK(why([](Json& d) {
              d["meshes"][0]["primitives"][0]["targets"] = Json::array({Json{{"POSITION", 0}}});
          }).find("morph") != std::string::npos);
    CHECK(why([](Json& d) { d["materials"][2]["alphaMode"] = "BLEND"; }).find("blended material ('mat2')") !=
          std::string::npos);
    CHECK(why([](Json& d) {
              Json channel = {{"sampler", 0}, {"target", {{"node", 0}, {"path", "translation"}}}};
              Json sampler = {{"input", 0}, {"output", 0}};
              d["animations"] =
                  Json::array({Json{{"channels", Json::array({channel})}, {"samplers", Json::array({sampler})}}});
          }).find("animation") != std::string::npos);
    CHECK_FALSE(fs::exists(cache_path("models/m.gltf")));
    // Cut-out materials stay: they are kept as such for whoever draws them.
    const ModelClusters masked =
        clusters_of(write_model("m", shape, [](Json& d) { d["materials"][0]["alphaMode"] = "MASK"; }), Mode::On);
    CHECK(masked.built);
}

// M129.4c2: a skinned model's clusters are its bind pose, with the joints of all its skins numbered together; a mesh an
// animated node carries follows one of its own.
TEST_CASE("mesh cluster model: a skinned model gets clusters of its bind pose") {
    TempProject project;
    const Source shape = arm(80, 32);
    const std::string path = write_model("arm", shape, [](Json& d) {
        // Node 0 is the skinned mesh (its own transform is ignored), 1 and 2 the joints, 3 a mesh an animation carries.
        d["nodes"] = Json::array({Json{{"mesh", 0}, {"skin", 0}, {"translation", {100, 0, 0}}}, Json{{"name", "low"}},
                                  Json{{"name", "high"}, {"translation", {0, 2, 0}}},
                                  Json{{"mesh", 0}, {"translation", {10, 0, 0}}}});
        d["scenes"] = Json::array({Json{{"nodes", Json::array({0, 1, 2, 3})}}});
        d["skins"] = Json::array({Json{{"joints", Json::array({1, 2})}}});
        Json channel = {{"sampler", 0}, {"target", {{"node", 3}, {"path", "translation"}}}};
        Json sampler = {{"input", d["extras"]["times"]}, {"output", d["extras"]["moves"]}};
        d["animations"] =
            Json::array({Json{{"channels", Json::array({channel})}, {"samplers", Json::array({sampler})}}});
    });
    const ModelClusters made = clusters_of(path, Mode::On);
    REQUIRE_MESSAGE(made.built, made.why);
    const std::uint64_t size = fs::file_size(made.file);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(made.file, offset, n); };
    auto info = read_cluster_info(read, size, made.file);
    REQUIRE_MESSAGE(info.ok(), (info.ok() ? std::string() : info.error().message));
    CHECK((info->attributes & kHasSkin) != 0);
    CHECK(info->joints == 3);  // the skin's two and the carried mesh's one
    CHECK(info->boundsMin.x == doctest::Approx(-0.3f).epsilon(0.01));
    CHECK(info->boundsMax.x == doctest::Approx(10.3f).epsilon(0.01));
    std::set<std::uint16_t> joints;
    for (std::uint32_t c = 0; c < info->clusters.size(); ++c) {
        auto page = read_cluster_page(read, *info, info->slots[c].page, made.file);
        REQUIRE(page.ok());
        auto decoded = decode_cluster(*info, *page, c);
        REQUIRE(decoded.ok());
        REQUIRE(decoded->joints.size() == decoded->positions.size());
        for (std::size_t v = 0; v < decoded->positions.size(); ++v) {
            std::uint32_t sum = 0;
            for (std::size_t k = 0; k < 4; ++k) {
                sum += decoded->weights[v][k];
                if (decoded->weights[v][k] != 0) joints.insert(decoded->joints[v][k]);
            }
            REQUIRE(sum == 65535u);
            // The carried copy is on its own joint, where its node puts it.
            REQUIRE((decoded->positions[v].x > 5.0f) ==
                    (decoded->joints[v][0] == 2 && decoded->weights[v][0] == 65535));
        }
    }
    CHECK(joints == std::set<std::uint16_t>{0, 1, 2});
    // Collision reads a mesh where it stands, and a skinned one stands where its pose puts it.
    const auto collision = cluster_geometry(path, 0.01f, ImportLimits{}, false);
    REQUIRE_FALSE(collision.ok());
    CHECK(collision.error().message == "it is skinned");
}

TEST_CASE("mesh cluster model: a mirrored node keeps its faces outward, and a broken file is an error") {
    TempProject project;
    const std::string path = write_model("mirror", torus(64, 32), [](Json& d) { d["nodes"][0]["scale"] = {-1, 1, 1}; });
    const ModelClusters made = clusters_of(path, Mode::On);
    REQUIRE(made.built);
    const std::uint64_t size = fs::file_size(made.file);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(made.file, offset, n); };
    auto info = read_cluster_info(read, size, made.file);
    REQUIRE(info.ok());
    auto page = read_cluster_page(read, *info, info->slots[0].page, made.file);
    REQUIRE(page.ok());
    auto c = decode_cluster(*info, *page, 0);
    REQUIRE(c.ok());
    std::size_t outward = 0;
    for (std::size_t t = 0; t < c->triangles.size(); t += 3) {
        const Vec3 a = c->positions[c->triangles[t]], b = c->positions[c->triangles[t + 1]],
                   d = c->positions[c->triangles[t + 2]];
        if (dot(cross(b - a, d - a), c->normals[c->triangles[t]]) > 0) ++outward;
    }
    CHECK(outward == c->triangles.size() / 3);

    REQUIRE(fs::write_text("models/broken.glb", "not a model").ok());
    const auto broken = cluster_model("models/broken.glb", Mode::On, ImportLimits{});
    REQUIRE_FALSE(broken.ok());
    CHECK(broken.error().message.find("models/broken.glb") != std::string::npos);
    CHECK_FALSE(cluster_model("models/absent.glb", Mode::On, ImportLimits{}).ok());
}

TEST_CASE("mesh cluster model: primitives that share a vertex buffer take only the vertices they use") {
    TempProject project;
    // 130 primitives over one buffer of 200,000 vertices: a copy of it in each would be 26 million, over the limit.
    Source s = torus(130, 32);
    s.parts.clear();
    const ModelClusters whole = clusters_of(write_model("whole", s), Mode::On);
    s.positions.resize(200'000);
    if (!s.normals.empty()) s.normals.resize(200'000, Vec3{0, 1, 0});
    if (!s.uv0.empty()) s.uv0.resize(200'000);
    const std::uint32_t slice = std::uint32_t(s.indices.size()) / 130;
    REQUIRE(slice % 3 == 0);
    for (std::uint32_t p = 0; p < 130; ++p) {
        SourcePart part;
        part.firstIndex = p * slice;
        part.indexCount = slice;
        s.parts.push_back(part);
    }
    // One material, as a scan cut into pieces has.
    const std::string path = write_model("shared", s, [](Json& d) {
        for (Json& p : d["meshes"][0]["primitives"]) p["material"] = 0;
    });
    const ModelClusters shared = clusters_of(path, Mode::On);
    CHECK(shared.triangles == whole.triangles);
    CHECK(shared.clusters > 0);
}

TEST_CASE("mesh cluster model: the import setting and its mistakes") {
    std::string warning;
    CHECK(mode_of(Json::object(), &warning) == Mode::Auto);
    CHECK(mode_of(Json{{"clusters", "on"}}, &warning) == Mode::On);
    CHECK(mode_of(Json{{"clusters", "off"}}, &warning) == Mode::Off);
    CHECK(warning.empty());
    CHECK(mode_of(Json{{"clusters", "offf"}}, &warning) == Mode::Auto);
    CHECK(warning.find("\"offf\"") != std::string::npos);
    CHECK(to_lower(warning).find("did you mean 'off'") != std::string::npos);
}
