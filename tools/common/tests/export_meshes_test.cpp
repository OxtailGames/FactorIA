// Export: quantising and compressing the glTF models (tools/common/src/export_meshes.cpp, export.meshes of factoria.json, the
// import settings quantize and compress of assets.json).
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <cstring>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

void put32(std::string& out, std::uint32_t v) {
    for (int i = 0; i < 4; ++i) out.push_back(char(v >> (8 * i)));
}

template <class T>
void append(std::string& bin, const std::vector<T>& v) {
    bin.append(reinterpret_cast<const char*>(v.data()), v.size() * sizeof(T));
}

constexpr int kGrid = 40;

// A static 40 x 40 grid: positions, normals, UVs, uint16 indices, one node. `bin` is its buffer, `doc` its JSON.
void make_grid(Json& doc, std::string& bin, const char* uri = nullptr) {
    std::vector<float> pos, nrm, uv;
    for (int y = 0; y < kGrid; ++y)
        for (int x = 0; x < kGrid; ++x) {
            pos.insert(pos.end(), {float(x) * 0.1f, std::sin(float(x + y) * 0.3f) * 0.2f, float(y) * 0.1f});
            nrm.insert(nrm.end(), {0.0f, 1.0f, 0.0f});
            uv.insert(uv.end(), {float(x) / float(kGrid - 1), float(y) / float(kGrid - 1)});
        }
    std::vector<std::uint16_t> idx;
    for (int y = 0; y + 1 < kGrid; ++y)
        for (int x = 0; x + 1 < kGrid; ++x) {
            const int a = y * kGrid + x;
            for (int k : {a, a + kGrid, a + 1, a + 1, a + kGrid, a + kGrid + 1}) idx.push_back(std::uint16_t(k));
        }
    bin.clear();
    append(bin, pos);
    append(bin, nrm);
    append(bin, uv);
    append(bin, idx);
    while (bin.size() % 4) bin.push_back('\0');
    const std::size_t vb = std::size_t(kGrid) * kGrid;
    doc = Json::object();
    doc["asset"] = {{"version", "2.0"}};
    doc["buffers"] = Json::array({Json{{"byteLength", bin.size()}}});
    if (uri) doc["buffers"][0]["uri"] = uri;
    doc["bufferViews"] = Json::array({Json{{"buffer", 0}, {"byteOffset", 0}, {"byteLength", vb * 12}},
                                      Json{{"buffer", 0}, {"byteOffset", vb * 12}, {"byteLength", vb * 12}},
                                      Json{{"buffer", 0}, {"byteOffset", vb * 24}, {"byteLength", vb * 8}},
                                      Json{{"buffer", 0}, {"byteOffset", vb * 32}, {"byteLength", idx.size() * 2}}});
    doc["accessors"] =
        Json::array({Json{{"bufferView", 0}, {"componentType", 5126}, {"count", vb}, {"type", "VEC3"}},
                     Json{{"bufferView", 1}, {"componentType", 5126}, {"count", vb}, {"type", "VEC3"}},
                     Json{{"bufferView", 2}, {"componentType", 5126}, {"count", vb}, {"type", "VEC2"}},
                     Json{{"bufferView", 3}, {"componentType", 5123}, {"count", idx.size()}, {"type", "SCALAR"}}});
    doc["meshes"] = Json::array({Json{
        {"primitives",
         Json::array({Json{{"attributes", {{"POSITION", 0}, {"NORMAL", 1}, {"TEXCOORD_0", 2}}}, {"indices", 3}}})}}});
    doc["nodes"] = Json::array({Json{{"mesh", 0}}});
    doc["scenes"] = Json::array({Json{{"nodes", Json::array({0})}}});
}

std::string make_glb() {
    Json doc;
    std::string bin;
    make_grid(doc, bin);
    std::string json = doc.dump();
    while (json.size() % 4) json.push_back(' ');
    std::string out = "glTF";
    put32(out, 2);
    put32(out, std::uint32_t(12 + 8 + json.size() + 8 + bin.size()));
    put32(out, std::uint32_t(json.size()));
    put32(out, 0x4E4F534Au);
    out += json;
    put32(out, std::uint32_t(bin.size()));
    put32(out, 0x004E4942u);
    out += bin;
    return out;
}

Json glb_json(const std::string& glb) {
    std::uint32_t len = 0;
    std::memcpy(&len, glb.data() + 12, 4);
    return Json::parse(glb.substr(20, len));
}

bool lists(const Json& doc, const char* key, const char* name) {
    if (!doc.contains(key)) return false;
    for (const Json& e : doc[key])
        if (e == name) return true;
    return false;
}

struct MeshFixture {
    testing::TempDir tmp;
    std::string proj = tmp.sub("proj");
    std::string player = tmp.sub("fake_player/factoria_player");
    std::string mobile = tmp.sub("download/mobile");
    std::string source = make_glb();
    MeshFixture() {
        auto r = create_project(proj, "2d-platformer");
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        testing::write_all(player, testing::fake_player_script());
        for (const char* abi : {"arm64-v8a", "x86_64"})
            testing::write_all(stdfs::path(mobile) / "android" / "jniLibs" / abi / "libfactoria_player.so", abi);
        testing::write_all(stdfs::path(proj) / "assets/models/grid.glb", source);
    }
    void manifest(const std::string& json) { testing::write_all(stdfs::path(proj) / "assets.json", json); }
    Result<ExportReport> export_to(const std::string& platform) {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = platform;
        o.outDir = tmp.sub("out");
        o.playerBinary = player;
        o.mobileDir = mobile;
        o.format = "gradle";
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        return r;
    }
    stdfs::path game(const std::string& platform) const {
        return stdfs::path(tmp.sub("out")) / ("proj-" + platform) /
               (platform == "android" ? "app/src/main/assets" : "game");
    }
    std::vector<stdfs::path> cache_files(const std::string& platform, const std::string& prefix) const {
        std::vector<stdfs::path> out;
        std::error_code ec;
        for (const auto& e : stdfs::directory_iterator(stdfs::path(proj) / ".factoria" / "export-cache" / platform, ec))
            if (e.path().filename().string().rfind(prefix, 0) == 0) out.push_back(e.path());
        return out;
    }
};

}  // namespace

TEST_CASE("export meshes: a desktop export compresses a model and keeps its positions as floats") {
    MeshFixture f;
    auto r = f.export_to("linux");
    const std::string shipped = testing::read_all(f.game("linux") / "assets/models/grid.glb");
    CHECK(shipped.size() * 2 < f.source.size());
    const Json doc = glb_json(shipped);
    CHECK(lists(doc, "extensionsRequired", "EXT_meshopt_compression"));
    CHECK_FALSE(lists(doc, "extensionsUsed", "KHR_mesh_quantization"));
    CHECK(doc["accessors"][0]["componentType"] == 5126);  // auto on a desktop: lossless only

    // The report: the file, its two sizes, and the text says what auto did here.
    REQUIRE(r->geometry.size() == 1);
    const ExportGeometry& g = r->geometry[0];
    CHECK(g.file == "assets/models/grid.glb");
    CHECK(g.bytesBefore == f.source.size());
    CHECK(g.bytesAfter == shipped.size());
    CHECK(g.compressed);
    CHECK_FALSE(g.quantized);
    CHECK(r->meshSteps.find("compress") != std::string::npos);
    CHECK(r->meshSteps.find("quantize") == std::string::npos);
    const Json j = r->to_json();
    REQUIRE(j.contains("geometry"));
    CHECK(j["geometry"]["files"][0]["bytesAfter"] == shipped.size());
    bool line = false;
    for (const std::string& l : r->size_lines()) line = line || l.find("Models: 1 glTF file(s)") != std::string::npos;
    CHECK(line);

    // The engine reads the shipped file: same vertices, same triangles.
    auto mesh = read_gltf_mesh_bytes(std::vector<std::uint8_t>(shipped.begin(), shipped.end()), "grid.glb");
    REQUIRE(mesh.ok());
    CHECK(mesh->data.positions.size() == std::size_t(kGrid) * kGrid * 3);
    CHECK(mesh->data.indices.size() == std::size_t(kGrid - 1) * (kGrid - 1) * 6);
    // The project's own file is untouched.
    CHECK(testing::read_all(stdfs::path(f.proj) / "assets/models/grid.glb") == f.source);
}

TEST_CASE("export meshes: the report carries the load time of each model, measured here, never asserted exactly") {
    MeshFixture f;
    auto r = f.export_to("android");
    REQUIRE(r->geometry.size() == 1);
    const ExportGeometry& g = r->geometry[0];
    // CPU time on this machine: 0 is honest for a model that decodes faster than the clock's step, so only >= 0 is checked.
    CHECK(g.loadMsBefore >= 0);
    CHECK(g.loadMsAfter >= 0);
    CHECK(g.loadMsBefore < 60000);
    const Json j = r->to_json();
    const Json& row = j["geometry"]["files"][0];
    CHECK(row.contains("loadMsBefore"));
    CHECK(row.contains("loadMsAfter"));
    CHECK(row["loadMsBefore"].is_number());
    bool total = false, perFile = false;
    for (const std::string& l : r->size_lines()) {
        const auto has = [&l](const char* s) { return l.find(s) != std::string::npos; };
        if (has("load ") && has("Models: 1 glTF file(s)")) total = true;
        if (has("assets/models/grid.glb: ") && has(", load ") && has("on this machine")) perFile = true;
    }
    CHECK(total);
    CHECK(perFile);

    // A second export reads the cache entry: the measured numbers are the same and no probe is left behind.
    auto again = f.export_to("android");
    REQUIRE(again->geometry.size() == 1);
    CHECK(again->geometry[0].loadMsBefore == g.loadMsBefore);
    CHECK(again->geometry[0].loadMsAfter == g.loadMsAfter);
    for (const stdfs::path& p : f.cache_files("android", "probe-")) CHECK_MESSAGE(false, p.string());
}

TEST_CASE(
    "export meshes: a probe folder left by an export that died is pruned, a young one (a running export's) stays") {
    MeshFixture f;
    (void)f.export_to("linux");
    const stdfs::path cache = stdfs::path(f.proj) / ".factoria" / "export-cache" / "linux";
    testing::write_all(cache / "probe-0123-77-0" / "assets" / "models" / "grid.glb", "left over");
    testing::write_all(cache / "probe-4567-78-1" / "assets" / "models" / "grid.glb", "another export's, running");
    stdfs::last_write_time(cache / "probe-0123-77-0", stdfs::file_time_type::clock::now() - std::chrono::hours(5));
    (void)f.export_to("linux");
    CHECK_FALSE(stdfs::exists(cache / "probe-0123-77-0"));
    CHECK(stdfs::exists(cache / "probe-4567-78-1"));
    CHECK(f.cache_files("linux", "mesh-").size() == 2);  // the real entries are untouched
}

TEST_CASE("export meshes: a .gltf's shipped copy is measured too") {
    MeshFixture f;
    Json doc;
    std::string bin;
    make_grid(doc, bin, "grid.bin");
    testing::write_all(stdfs::path(f.proj) / "assets/models/grid.gltf", doc.dump());
    testing::write_all(stdfs::path(f.proj) / "assets/models/grid.bin", bin);
    auto r = f.export_to("android");
    bool seen = false;
    for (const ExportGeometry& g : r->geometry)
        if (g.file == "assets/models/grid.gltf") {
            seen = true;
            CHECK(g.loadMsBefore >= 0);
            CHECK(g.loadMsAfter >= 0);
            CHECK(g.notes.empty());  // no "load time not measured"
        }
    CHECK(seen);
    for (const stdfs::path& p : f.cache_files("android", "probe-")) CHECK_MESSAGE(false, p.string());
}

TEST_CASE("export meshes: a mobile export also quantises, each platform has its own cache") {
    MeshFixture f;
    auto r = f.export_to("android");
    const std::string shipped = testing::read_all(f.game("android") / "assets/models/grid.glb");
    const Json doc = glb_json(shipped);
    CHECK(lists(doc, "extensionsRequired", "KHR_mesh_quantization"));
    CHECK(lists(doc, "extensionsRequired", "EXT_meshopt_compression"));
    CHECK(doc["accessors"][0]["componentType"] == 5122);
    REQUIRE(r->geometry.size() == 1);
    CHECK(r->geometry[0].quantized);
    CHECK(r->meshSteps.find("quantize + compress") == 0);
    CHECK(f.cache_files("android", "mesh-").size() == 2);  // the meta file and the model
    CHECK(f.cache_files("linux", "mesh-").empty());

    // Positions are within the quantisation error: the grid is 3.9 units wide.
    auto mesh = read_gltf_mesh_bytes(std::vector<std::uint8_t>(shipped.begin(), shipped.end()), "grid.glb");
    REQUIRE(mesh.ok());
    for (int y = 0; y < kGrid; y += 7)
        for (int x = 0; x < kGrid; x += 5) {
            const std::size_t v = std::size_t(y * kGrid + x) * 3;
            CHECK(std::fabs(mesh->data.positions[v] - float(x) * 0.1f) < 1e-4f);
            CHECK(std::fabs(mesh->data.positions[v + 2] - float(y) * 0.1f) < 1e-4f);
        }
}

TEST_CASE("export meshes: the settings and the import settings of a model turn the steps on and off") {
    MeshFixture f;
    f.manifest(
        R"({"format": "factoria.assets/1", "assets": {"assets/models/grid.glb": {"import": {"compress": "off"}}}})");
    {
        // compress off on a desktop: nothing to do, the file ships as it is and has no row.
        auto r = f.export_to("linux");
        CHECK(testing::read_all(f.game("linux") / "assets/models/grid.glb") == f.source);
        CHECK(r->geometry.empty());
    }
    // The import setting beats the project's: quantize on, compress off.
    f.manifest(
        R"({"format": "factoria.assets/1", "assets": {"assets/models/grid.glb": {"import": {"quantize": "on", "compress": "off"}}}})");
    {
        auto r = f.export_to("linux");
        const std::string shipped = testing::read_all(f.game("linux") / "assets/models/grid.glb");
        const Json doc = glb_json(shipped);
        CHECK(lists(doc, "extensionsRequired", "KHR_mesh_quantization"));
        CHECK_FALSE(lists(doc, "extensionsUsed", "EXT_meshopt_compression"));
        REQUIRE(r->geometry.size() == 1);
        CHECK(r->geometry[0].quantized);
        CHECK_FALSE(r->geometry[0].compressed);
        CHECK(shipped.size() < f.source.size());
    }
    // defaults.model is the setting of every model that has none of its own.
    f.manifest(R"({"format": "factoria.assets/1", "defaults": {"model": {"compress": "off"}}})");
    {
        auto r = f.export_to("linux");
        CHECK(testing::read_all(f.game("linux") / "assets/models/grid.glb") == f.source);
        CHECK(r->geometry.empty());
    }
    // export.meshes of factoria.json: off for both, on a mobile export too.
    f.manifest("{\"format\": \"factoria.assets/1\"}");
    {
        auto text = testing::read_all(stdfs::path(f.proj) / "factoria.json");
        auto j = parse_json(text);
        REQUIRE(j.ok());
        (*j)["export"]["meshes"] = Json{{"quantize", "off"}, {"compress", "off"}};
        testing::write_all(stdfs::path(f.proj) / "factoria.json", j->dump(2));
        auto r = f.export_to("android");
        CHECK(testing::read_all(f.game("android") / "assets/models/grid.glb") == f.source);
        CHECK(r->geometry.empty());
    }
    // An unknown value in assets.json falls back to the project's setting with a warning.
    f.manifest(
        R"({"format": "factoria.assets/1", "assets": {"assets/models/grid.glb": {"import": {"quantize": "maybe"}}}})");
    {
        auto r = f.export_to("linux");
        bool warned = false;
        for (const std::string& w : r->warnings) warned = warned || w.find("\"maybe\"") != std::string::npos;
        CHECK(warned);
    }
}

TEST_CASE("export meshes: the rewritten model is cached by content and reused, stale entries are pruned") {
    MeshFixture f;
    (void)f.export_to("linux");
    const auto first = f.cache_files("linux", "mesh-");
    REQUIRE(first.size() == 2);
    const std::string shipped = testing::read_all(f.game("linux") / "assets/models/grid.glb");

    // Make the cached files look old: an export that encodes again would write them anew.
    const auto longAgo = stdfs::file_time_type::clock::now() - std::chrono::hours(5);
    for (const auto& p : first) stdfs::last_write_time(p, longAgo);
    auto r = f.export_to("linux");
    REQUIRE(f.cache_files("linux", "mesh-").size() == 2);
    for (const auto& p : first) CHECK(stdfs::last_write_time(p) < longAgo + std::chrono::hours(1));
    CHECK(testing::read_all(f.game("linux") / "assets/models/grid.glb") == shipped);
    REQUIRE(r->geometry.size() == 1);  // the report is the same on a hit
    CHECK(r->geometry[0].bytesAfter == shipped.size());

    // Another model under the same name is another entry, and the old one goes.
    Json doc;
    std::string bin;
    make_grid(doc, bin);
    doc["asset"]["generator"] = "a different file";
    std::string other = f.source;
    other[other.size() - 1] = char(other[other.size() - 1] ^ 1);  // one byte of the buffer
    testing::write_all(stdfs::path(f.proj) / "assets/models/grid.glb", other);
    (void)f.export_to("linux");
    const auto second = f.cache_files("linux", "mesh-");
    REQUIRE(second.size() == 2);
    for (const auto& a : second)
        for (const auto& b : first) CHECK(a != b);
}

TEST_CASE("export meshes: a .gltf and its .bin ship under the same names, a .bin shared by two files stays as it is") {
    MeshFixture f;
    Json doc;
    std::string bin;
    make_grid(doc, bin, "grid.bin");
    testing::write_all(stdfs::path(f.proj) / "assets/models/grid.gltf", doc.dump());
    testing::write_all(stdfs::path(f.proj) / "assets/models/grid.bin", bin);
    auto r = f.export_to("linux");
    const std::string json = testing::read_all(f.game("linux") / "assets/models/grid.gltf");
    const std::string newBin = testing::read_all(f.game("linux") / "assets/models/grid.bin");
    CHECK(newBin.size() < bin.size());
    auto shipped = parse_json(json);
    REQUIRE(shipped.ok());
    CHECK((*shipped)["buffers"][0]["uri"] == "grid.bin");
    CHECK(lists(*shipped, "extensionsRequired", "EXT_meshopt_compression"));
    // The pair is readable from a folder.
    const stdfs::path dir = stdfs::path(f.tmp.sub("check"));
    testing::write_all(dir / "grid.gltf", json);
    testing::write_all(dir / "grid.bin", newBin);
    auto mesh = read_gltf_mesh((dir / "grid.gltf").string());
    REQUIRE(mesh.ok());
    CHECK(mesh->data.positions.size() == std::size_t(kGrid) * kGrid * 3);

    // A second .gltf over the same .bin: neither is rewritten.
    testing::write_all(stdfs::path(f.proj) / "assets/models/twin.gltf", doc.dump());
    auto shared = f.export_to("linux");
    CHECK(testing::read_all(f.game("linux") / "assets/models/grid.bin") == bin);
    bool warned = false;
    for (const std::string& w : shared->warnings)
        warned = warned || w.find("also used by another .gltf") != std::string::npos;
    CHECK(warned);
}

TEST_CASE("export meshes: a damaged model ships as it is with a warning, a small one is left alone") {
    MeshFixture f;
    std::string damaged = f.source;
    damaged.resize(damaged.size() / 2);
    testing::write_all(stdfs::path(f.proj) / "assets/models/broken.glb", damaged);
    auto r = f.export_to("linux");
    CHECK(testing::read_all(f.game("linux") / "assets/models/broken.glb") == damaged);
    bool warned = false;
    for (const std::string& w : r->warnings)
        warned = warned || (w.find("assets/models/broken.glb") != std::string::npos &&
                            w.find("ships as it is") != std::string::npos);
    CHECK(warned);
    CHECK(r->geometry.size() == 1);  // the good one still shipped compressed
}

TEST_CASE("export clusters: render.meshClusters packs the .fclu of a model, on a desktop only") {
    MeshFixture f;
    f.manifest(
        R"({"format": "factoria.assets/1", "assets": {"assets/models/grid.glb": {"import": {"clusters": "on"}}}})");
    const auto off = f.export_to("linux");
    CHECK(off->meshClusters.empty());
    CHECK_FALSE(stdfs::exists(f.game("linux") / "assets/models/grid.glb.fclu"));
    CHECK_FALSE(off->to_json().contains("meshClusters"));
    CHECK_FALSE(stdfs::exists(stdfs::path(f.proj) / ".factoria/cache/clusters"));

    const stdfs::path settings = stdfs::path(f.proj) / "factoria.json";
    Json project = Json::parse(testing::read_all(settings));
    project["render"]["meshClusters"] = true;
    testing::write_all(settings, project.dump());

    const auto on = f.export_to("linux");
    REQUIRE(on->meshClusters.size() == 1);
    const ExportClusters& c = on->meshClusters[0];
    CHECK(c.file == "assets/models/grid.glb");
    CHECK(c.triangles == std::uint64_t(kGrid - 1) * (kGrid - 1) * 2);
    CHECK(c.clusters > 1);
    CHECK(c.coarsestTriangles <= 128);
    const stdfs::path packed = f.game("linux") / "assets/models/grid.glb.fclu";
    REQUIRE(stdfs::exists(packed));
    CHECK(stdfs::file_size(packed) == c.bytes);
    CHECK(testing::read_all(packed).substr(0, 4) == "FCLU");
    CHECK(on->to_json()["meshClusters"][0]["bytes"] == c.bytes);
    bool line = false;
    for (const std::string& l : on->size_lines())
        line = line || l.find("Mesh clusters: 1 model(s)") != std::string::npos;
    CHECK(line);

    const auto phone = f.export_to("android");
    CHECK(phone->meshClusters.empty());
    CHECK_FALSE(stdfs::exists(f.game("android") / "assets/models/grid.glb.fclu"));
}

TEST_CASE("export clusters: a collider's meshError packs the .fclu of its model on every platform") {
    MeshFixture f;
    f.manifest(
        R"({"format": "factoria.assets/1", "assets": {"assets/models/grid.glb": {"import": {"clusters": "off"}}}})");
    testing::write_all(stdfs::path(f.proj) / "assets/prefabs/rock.json",
                       R"({"components": {"Collider3D": {"mesh": "assets/models/grid.glb", "meshError": 0.05}}})");
    const auto cut = [](const stdfs::path& root, bool exportedGame) {
        const stdfs::path saved = fs::project_root();
        fs::set_project_root(root);
        auto r = clusters::cluster_geometry("assets/models/grid.glb", 0.05f, ImportLimits{}, exportedGame);
        fs::set_project_root(saved);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        return *r;
    };
    // The setting is "off" and nothing is in the cache: the project makes the file itself.
    CHECK_FALSE(stdfs::exists(stdfs::path(f.proj) / ".factoria/cache/clusters"));
    const auto own = cut(f.proj, false);
    CHECK(stdfs::exists(stdfs::path(f.proj) / ".factoria/cache/clusters"));
    CHECK(own->indices.size() / 3 < std::size_t(kGrid - 1) * (kGrid - 1) * 2);
    std::error_code ec;
    stdfs::remove_all(stdfs::path(f.proj) / ".factoria/cache", ec);  // the export makes its own, as on a fresh clone
    for (const char* platform : {"linux", "android"}) {
        CAPTURE(platform);
        const auto r = f.export_to(platform);
        REQUIRE(r->meshClusters.size() == 1);
        CHECK(r->meshClusters[0].file == "assets/models/grid.glb");
        CHECK(stdfs::exists(f.game(platform) / "assets/models/grid.glb.fclu"));
        const auto packed = cut(f.game(platform), true);
        CHECK(packed->indices == own->indices);
        REQUIRE(packed->positions.size() == own->positions.size());
        CHECK(std::memcmp(packed->positions.data(), own->positions.data(), own->positions.size() * sizeof(Vec3)) == 0);
    }
}

TEST_CASE("export clusters: a prefab override with meshError packs the model its collider ends up with, no other") {
    MeshFixture f;
    for (const char* name : {"named.glb", "other.glb"})
        testing::write_all(stdfs::path(f.proj) / "assets/models" / name, f.source);
    // One prefab names the model and its instance gives the error; the other way round for the second.
    testing::write_all(stdfs::path(f.proj) / "assets/prefabs/rock.json",
                       R"({"entity": {"components": {"Collider3D": {"mesh": "assets/models/grid.glb"}}}})");
    testing::write_all(stdfs::path(f.proj) / "assets/prefabs/coarse.json",
                       R"({"entity": {"components": {"Collider3D": {"meshError": 0.05}}}})");
    const stdfs::path scene = stdfs::path(f.proj) / "scenes/main.scene.json";
    Json doc = Json::parse(testing::read_all(scene));
    doc["entities"].push_back(Json::parse(
        R"({"id": "r1", "prefab": "assets/prefabs/rock.json", "components": {"Collider3D": {"meshError": 0.05}}})"));
    doc["entities"].push_back(Json::parse(R"({"id": "r2", "prefab": "assets/prefabs/coarse.json",
        "components": {"Collider3D": {"mesh": "assets/models/named.glb"}}})"));
    testing::write_all(scene, doc.dump());
    const auto r = f.export_to("android");
    std::vector<std::string> packed;
    for (const auto& m : r->meshClusters) packed.push_back(m.file);
    CHECK(packed == std::vector<std::string>{"assets/models/grid.glb", "assets/models/named.glb"});
}

TEST_CASE("export displacement: the files of the displaced meshes are packed, and a map only they read is left out") {
    MeshFixture f;
    const stdfs::path root = f.proj;
    Image height;
    height.width = height.height = 64;
    height.rgba.assign(64 * 64 * 4, 255);
    for (std::size_t i = 0; i < 64 * 64; ++i) height.rgba[i * 4] = std::uint8_t((i % 64) * 4);
    const stdfs::path saved = fs::project_root();
    fs::set_project_root(root);
    REQUIRE(save_png(height, "assets/rock_height.png").ok());
    REQUIRE(save_png(height, "assets/shared_height.png").ok());
    World w;
    const auto add = [&](const char* name, const char* map, bool collides) {
        const Entity e = w.create(name);
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.displacementMap = map;
        m.displacementScale = 0.1f;
        if (collides) {
            auto& col = w.add<Collider3D>(e);
            col.shape = ColliderShape3D::Mesh;
            col.displaced = true;
        }
        return *displacement::settings_of(m);
    };
    const std::string drawn =
        displacement::packed_path(displacement::name_of(add("rock", "assets/rock_height.png", false)));
    const std::string solid =
        displacement::packed_path(displacement::name_of(add("wall", "assets/shared_height.png", true)));
    const Entity poster = w.create("poster");
    w.add<Sprite>(poster).texture = "assets/shared_height.png";  // something else reads it
    REQUIRE(save_scene_file(w, "scenes/relief.scene.json").ok());
    fs::set_project_root(saved);

    // A build that draws no clusters carries the drawn surface cut to the fallback's budget, the colliding one whole.
    const auto phone = f.export_to("android");
    CHECK(stdfs::exists(f.game("android") / drawn));
    CHECK(stdfs::exists(f.game("android") / solid));
    CHECK_FALSE(stdfs::exists(f.game("android") / "assets/rock_height.png"));
    CHECK(phone->meshClusters.size() == 2);

    const auto desktop = f.export_to("linux");
    CHECK(stdfs::exists(f.game("linux") / drawn));
    CHECK(testing::read_all(f.game("linux") / solid) == testing::read_all(f.game("android") / solid));
    CHECK_FALSE(stdfs::exists(f.game("linux") / "assets/rock_height.png"));
    CHECK(stdfs::exists(f.game("linux") / "assets/shared_height.png"));
}
