// The "clusters" report of assets.import and model.check (M129.2).
#include <doctest.h>

#include <cstring>
#include <format>

#include "asset_test_helpers.h"
#include "fa/core/command.h"

using namespace fa;
using namespace fa::testing;

namespace {

// A flat n x n grid of quads as a .gltf with its .bin, outside the project; the path of the .gltf.
std::string grid_source(const AssetsProject& p, int n) {
    std::vector<float> positions;
    std::vector<std::uint32_t> indices;
    for (int y = 0; y <= n; ++y)
        for (int x = 0; x <= n; ++x) positions.insert(positions.end(), {float(x), 0.0f, float(y)});
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const auto a = std::uint32_t(y * (n + 1) + x), b = a + 1, c = a + std::uint32_t(n + 1), d = c + 1;
            indices.insert(indices.end(), {a, c, b, b, c, d});
        }
    const std::size_t vertexBytes = positions.size() * 4, indexBytes = indices.size() * 4;
    std::string bin(vertexBytes + indexBytes, '\0');
    std::memcpy(bin.data(), positions.data(), vertexBytes);
    std::memcpy(bin.data() + vertexBytes, indices.data(), indexBytes);
    const std::string gltf = std::format(
        R"({{"asset":{{"version":"2.0"}},"scene":0,"scenes":[{{"nodes":[0]}}],"nodes":[{{"mesh":0}}],)"
        R"("meshes":[{{"primitives":[{{"attributes":{{"POSITION":0}},"indices":1}}]}}],)"
        R"("accessors":[{{"bufferView":0,"componentType":5126,"count":{},"type":"VEC3","min":[0,0,0],"max":[{},0,{}]}},)"
        R"({{"bufferView":1,"componentType":5125,"count":{},"type":"SCALAR"}}],)"
        R"("bufferViews":[{{"buffer":0,"byteOffset":0,"byteLength":{}}},{{"buffer":0,"byteOffset":{},"byteLength":{}}}],)"
        R"("buffers":[{{"uri":"grid.bin","byteLength":{}}}]}})",
        positions.size() / 3, n, n, indices.size(), vertexBytes, vertexBytes, indexBytes, bin.size());
    const auto folder = p.tmp.path / "source";
    std::filesystem::create_directories(folder);
    write_all(folder / "grid.bin", bin);
    write_all(folder / "grid.gltf", gltf);
    return (folder / "grid.gltf").string();
}

void write_project(const AssetsProject& p, const char* extra) {
    write_all(p.file("factoria.json"), std::format(R"({{"name":"clusters","id":"com.example.clusters"{}}})", extra));
}

}  // namespace

TEST_CASE("assets.import: the clusters of a model, or why it has none") {
    AssetsProject p;
    write_project(p, "");
    const Json plain = p.ok("assets.import", {{"source", grid_source(p, 20)}, {"path", "assets/plain/grid.gltf"}});
    const Json& why = plain["details"]["clusters"];
    CHECK(why["triangles"] == 800);
    CHECK(why["why"].get<std::string>().find("too few triangles (800) for \"auto\"") != std::string::npos);
    CHECK(why["fix"].get<std::string>().find("\"on\"") != std::string::npos);
    CHECK_FALSE(p.exists(".factoria/cache/clusters"));

    // "on" in the model's settings makes the file, whatever the project ships.
    write_all(p.file("assets.json"), R"({"assets":{"assets/on/grid.gltf":{"import":{"clusters":"on"}}}})");
    const Json forced = p.ok("assets.import", {{"source", grid_source(p, 20)}, {"path", "assets/on/grid.gltf"}});
    const Json& made = forced["details"]["clusters"];
    CHECK(made["triangles"] == 800);
    CHECK(made["clusters"].get<int>() > 1);
    CHECK(made["levels"].get<int>() > 1);
    CHECK(made["coarsestTriangles"].get<int>() <= 128);
    CHECK(made["bytes"].get<int>() > 0);
    CHECK(made["note"].get<std::string>().find("render.meshClusters") != std::string::npos);
    CHECK(p.exists(made["file"].get<std::string>()));

    // A setting that is none of the three is a warning that suggests one.
    write_all(p.file("assets.json"), R"({"assets":{"assets/typo/grid.gltf":{"import":{"clusters":"onn"}}}})");
    const Json typo = p.ok("assets.import", {{"source", grid_source(p, 20)}, {"path", "assets/typo/grid.gltf"}});
    CHECK(has_text(typo["warnings"], "Did you mean 'on'?"));
}

TEST_CASE("model.check: a glTF model answers with its clusters and writes nothing") {
    AssetsProject p;
    write_project(p, "");
    p.ok("assets.import", {{"source", grid_source(p, 20)}, {"path", "assets/grid.gltf"}});
    const Json small = p.ok("model.check", {{"path", "assets/grid.gltf"}});
    CHECK(small["clusters"]["why"].get<std::string>().find("too few triangles") != std::string::npos);
    CHECK(small["shipped"] == false);

    write_all(p.file("assets.json"), R"({"assets":{"assets/grid.gltf":{"import":{"clusters":"on"}}}})");
    const Json off = p.ok("model.check", {{"path", "assets/grid.gltf"}});
    CHECK(off["clusters"]["clusters"].get<int>() > 1);
    CHECK_FALSE(off["clusters"].contains("file"));
    CHECK_FALSE(p.exists(".factoria/cache/clusters"));
    CHECK(has_text(off["nextSteps"], "meshClusters"));

    write_project(p, R"(,"render":{"meshClusters":true})");
    CHECK(p.ok("model.check", {{"path", "assets/grid.gltf"}})["shipped"] == true);

    CommandResult extra = p.call("model.check", {{"path", "assets/grid.gltf"}, {"expectedHeight", 2}});
    REQUIRE_FALSE(extra.ok);
    CHECK(extra.error["message"].get<std::string>().find("expectedHeight") != std::string::npos);
    CommandResult absent = p.call("model.check", {{"path", "assets/none.glb"}});
    REQUIRE_FALSE(absent.ok);
    CHECK(absent.error["code"] == "not_found");
}

TEST_CASE("assets.import: what the message about a stale cluster file says to do rebuilds it") {
    AssetsProject p;
    write_project(p, R"(,"render":{"meshClusters":true})");
    write_all(p.file("assets.json"), R"({"assets":{"assets/grid.gltf":{"import":{"clusters":"on"}}}})");
    p.ok("assets.import", {{"source", grid_source(p, 20)}, {"path", "assets/grid.gltf"}});

    // The model edited where it is: what the cache holds is of the one before.
    grid_source(p, 24);
    std::filesystem::copy_file(p.tmp.path / "source" / "grid.gltf", p.file("assets/grid.gltf"),
                               std::filesystem::copy_options::overwrite_existing);
    std::filesystem::copy_file(p.tmp.path / "source" / "grid.bin", p.file("assets/grid.bin"),
                               std::filesystem::copy_options::overwrite_existing);

    const Json again = p.ok("assets.import", {{"source", "assets/grid.gltf"}, {"path", "assets/grid.gltf"},
                                              {"overwrite", true}});
    const Json& made = again["details"]["clusters"];
    CHECK(made["triangles"] == 1152);
    REQUIRE(made.contains("file"));
    CHECK(p.exists(made["file"].get<std::string>()));
}
