// M129.5a: a height picture made into geometry: no cracks at seams, hard edges, part borders or between levels, the
// same bytes every time, and a surface near the picture.

#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <limits>
#include <map>
#include <string>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/jobs.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::displacement;

namespace {

struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_displacement_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

// Blocks and ramps without trigonometry: detail everywhere, not the same on opposite borders.
GrayImage16 rough(int size) {
    GrayImage16 g;
    g.width = g.height = size;
    g.sixteenBit = true;
    g.samples.resize(std::size_t(size) * std::size_t(size));
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const int blocks = ((x / 9) * 37 + (y / 7) * 91) % 64;
            g.samples[std::size_t(y) * std::size_t(size) + std::size_t(x)] =
                std::uint16_t(blocks * 700 + (x * 20000) / size);
        }
    return g;
}

GrayImage16 flat(int size, std::uint16_t value) {
    GrayImage16 g;
    g.width = g.height = size;
    g.samples.assign(std::size_t(size) * std::size_t(size), value);
    return g;
}

// One smooth hill in the middle: 0 at the border, 1 at the centre.
GrayImage16 hill(int size) {
    GrayImage16 g;
    g.width = g.height = size;
    g.sixteenBit = true;
    g.samples.resize(std::size_t(size) * std::size_t(size));
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const float u = (float(x) + 0.5f) / float(size), v = (float(y) + 0.5f) / float(size);
            const float h = 16.0f * u * (1.0f - u) * v * (1.0f - v);
            g.samples[std::size_t(y) * std::size_t(size) + std::size_t(x)] = std::uint16_t(h * 65535.0f + 0.5f);
        }
    return g;
}

Settings settings(const std::string& mesh, float scale) {
    Settings s;
    s.mesh = mesh;
    s.map = "assets/height.png";
    s.scale = scale;
    return s;
}

// Edges of the triangles, by the bits of the positions, that no other triangle walks the other way.
std::size_t open_edges(const clusters::Source& s) {
    using P = std::array<std::uint32_t, 3>;
    std::map<std::pair<P, P>, int> edges;
    auto at = [&](std::uint32_t i) {
        P p;
        std::memcpy(p.data(), &s.positions[i], sizeof p);
        return p;
    };
    for (std::size_t i = 0; i + 2 < s.indices.size(); i += 3)
        for (std::size_t k = 0; k < 3; ++k) {
            const P a = at(s.indices[i + k]), b = at(s.indices[i + (k + 1) % 3]);
            if (a == b) continue;
            if (a < b)
                ++edges[{a, b}];
            else
                --edges[{b, a}];
        }
    std::size_t open = 0;
    for (const auto& [edge, count] : edges) open += count != 0;
    return open;
}

clusters::Source primitive(const std::string& name) {
    auto source = read_source(name, ImportLimits{});
    REQUIRE(source.ok());
    return std::move(*source);
}

clusters::Source moved(const clusters::Source& source, const GrayImage16& height, const Settings& s,
                       std::uint64_t maxTriangles = kDefaultTriangles, Stats* stats = nullptr) {
    auto out = displace(source, height, s, maxTriangles, stats);
    if (!out.ok()) FAIL(out.error().message);
    return std::move(*out);
}

void write_height(const std::string& path, const GrayImage16& image) {
    const auto png = encode_png_gray16(image);
    REQUIRE(fs::write_bytes(path, png.data(), png.size()).ok());
}

}  // namespace

TEST_CASE("displacement: a cube, a sphere with a seam and two parts that touch stay watertight") {
    const GrayImage16 height = rough(128);
    for (const char* name : {"cube", "sphere", "capsule", "cylinder", "cone"}) {
        CAPTURE(name);
        const clusters::Source base = primitive(name);
        Stats stats;
        const clusters::Source out = moved(base, height, settings(name, 0.1f), 200'000, &stats);
        CHECK(stats.triangles > stats.sourceTriangles * 4);
        CHECK(open_edges(out) == 0);
    }
    // The cube as two materials of three faces each, with their own stretch of the picture: they meet along edges.
    clusters::Source two = primitive("cube");
    two.parts = {{"a", 0, false, false, 0, 18}, {"b", 1, false, false, 18, 18}};
    for (std::size_t i = 12; i < two.uv0.size(); ++i) two.uv0[i] = {two.uv0[i].x * 0.5f, two.uv0[i].y * 0.25f};
    const clusters::Source out = moved(two, height, settings("cube", 0.1f), 100'000);
    CHECK(open_edges(out) == 0);
    REQUIRE(out.parts.size() == 2);
    CHECK(out.parts[0].indexCount > 18);
    CHECK(out.parts[1].indexCount > 18);
    CHECK(out.parts[0].material == 0);
    CHECK(out.parts[1].material == 1);
}

TEST_CASE("displacement: every level of the cluster file is closed") {
    const Settings s = settings("sphere", 0.08f);
    const clusters::Source out = moved(primitive("sphere"), rough(256), s, 120'000);
    REQUIRE(out.indices.size() / 3 > 20'000);
    auto built = clusters::build(out);
    REQUIRE(built.ok());
    auto written = clusters::write_cluster_file(*built, clusters::Key{});
    REQUIRE(written.ok());
    const clusters::Reader read = ktx2_memory_reader(written->data(), written->size());
    const auto info = clusters::read_cluster_info(read, written->size(), "test");
    REQUIRE(info.ok());
    std::size_t finest = 0;
    for (const float error : {0.0f, 0.002f, 0.008f, 0.03f, 10.0f}) {
        CAPTURE(error);
        const auto cut = decode_cut(read, *info, error, "test");
        REQUIRE(cut.ok());
        CHECK(open_edges(*cut) == 0);
        if (error == 0.0f) finest = cut->indices.size();
        CHECK(cut->indices.size() <= finest);
    }
    // The cut for a budget is within it.
    const auto small = decode_cut(read, *info, error_for_budget(*info, 8000), "test");
    REQUIRE(small.ok());
    CHECK(small->indices.size() / 3 <= 8000);
    CHECK(small->indices.size() / 3 > 2000);
}

TEST_CASE("displacement: the surface follows the picture within the error, and the limit of triangles holds") {
    const GrayImage16 height = hill(256);
    Settings s = settings("quad", 0.2f);  // a 1 x 1 m quad facing +Z
    s.middle = 0.0f;
    s.error = 0.001f;
    Stats stats;
    const clusters::Source out = moved(primitive("quad"), height, s, kDefaultTriangles, &stats);
    CHECK_FALSE(stats.limited);
    CHECK(stats.reached <= 0.0011f);
    auto expected = [](float u, float v) { return 0.2f * 16.0f * u * (1.0f - u) * v * (1.0f - v); };
    float worst = 0.0f;
    for (std::size_t i = 0; i + 2 < out.indices.size(); i += 3) {
        const std::uint32_t a = out.indices[i], b = out.indices[i + 1], c = out.indices[i + 2];
        const Vec3 p = (out.positions[a] + out.positions[b] + out.positions[c]) / 3.0f;
        const Vec2 uv{(out.uv0[a].x + out.uv0[b].x + out.uv0[c].x) / 3.0f,
                      (out.uv0[a].y + out.uv0[b].y + out.uv0[c].y) / 3.0f};
        if (uv.x < 0.02f || uv.x > 0.98f || uv.y < 0.02f || uv.y > 0.98f) continue;  // the wrap at the border
        worst = std::max(worst, std::fabs(p.z - expected(uv.x, uv.y)));
    }
    CHECK(worst < 0.0025f);
    for (const Vec3& n : out.normals) CHECK(n.z > 0.5f);

    Stats capped;
    const clusters::Source few = moved(primitive("quad"), height, s, 500, &capped);
    CHECK(capped.limited);
    CHECK(few.indices.size() / 3 <= 500);
    CHECK(few.indices.size() / 3 > 250);

    // A flat picture moves the surface and subdivides nothing.
    Stats even;
    const clusters::Source plain = moved(primitive("cube"), flat(64, 65535), settings("cube", 0.1f), 1000, &even);
    CHECK(even.triangles == 12);
    CHECK(open_edges(plain) == 0);
    for (const Vec3& p : plain.positions) CHECK(std::fabs(std::fabs(p.x) - 0.55f) < 1e-4f);
}

TEST_CASE("displacement: a cached file that an older cluster builder made is baked again") {
    TempProject project;
    write_height("assets/height.png", hill(96));
    const Settings s = settings("plane", 0.1f);
    Options options;
    options.maxTriangles = 20'000;
    const auto now = content_key(s, options), old = content_key(s, options, clusters::kBuilderVersion - 1);
    REQUIRE(now.ok());
    REQUIRE(old.ok());
    CHECK(*now != *old);

    // The file the older builder left under the pair's name.
    const auto source = read_source("plane", options.limits);
    REQUIRE(source.ok());
    const auto built = clusters::build(*source, clusters::BuildOptions{});
    REQUIRE(built.ok());
    const auto stale = clusters::write_cluster_file(*built, *old);
    REQUIRE(stale.ok());
    REQUIRE(fs::write_bytes(cache_path(name_of(s)), stale->data(), stale->size()).ok());

    const auto made = bake_to_cache(s, options);
    REQUIRE(made.ok());
    CHECK(made->built);
    CHECK_FALSE(bake_to_cache(s, options)->built);
}

// The bytes are part of the engine's determinism: the same on every platform and with any number of job threads. A change
// of the builder or of the displacement changes the recorded hash, and its version number with it.
TEST_CASE("displacement: a small file is the same bytes with 1 and 4 job threads") {
    TempProject project;
    write_height("assets/height.png", hill(64));
    const Settings s = settings("cube", 0.1f);
    Options options;
    options.maxTriangles = 6'000;
    std::vector<std::uint8_t> files[2];
    for (int k = 0; k < 2; ++k) {
        REQUIRE(jobs::start(jobs::Settings::threads(k == 0 ? 1 : 4)).ok());
        const auto baked = bake(s, options);
        jobs::stop();
        REQUIRE(baked.ok());
        files[k] = baked->bytes;
    }
    CHECK(files[0] == files[1]);
    CHECK(sha256_hex(files[0].data(), files[0].size()) ==
          "5e6f05eaa5eb7aa77a7f48d1fb3a73f4339a1192d4aa3ffdbe8b5c3441c0d293");
}

TEST_CASE("displacement: a file baked twice is the same, and is made again when its picture changes") {
    TempProject project;
    write_height("assets/height.png", rough(96));
    const Settings s = settings("plane", 0.1f);
    Options options;
    options.maxTriangles = 50'000;
    const auto first = bake(s, options), second = bake(s, options);
    REQUIRE(first.ok());
    REQUIRE(second.ok());
    CHECK(first->bytes == second->bytes);

    const auto made = bake_to_cache(s, options);
    REQUIRE(made.ok());
    CHECK(made->built);
    CHECK(made->file == cache_path(name_of(s)));
    const auto again = bake_to_cache(s, options);
    REQUIRE(again.ok());
    CHECK_FALSE(again->built);
    CHECK(again->triangles == made->triangles);

    write_height("assets/height.png", hill(96));
    const auto changed = bake_to_cache(s, options);
    REQUIRE(changed.ok());
    CHECK(changed->built);
    const auto key = content_key(s, options);
    REQUIRE(key.ok());
    CHECK(*key != first->key);

    Options fewer = options;
    fewer.maxTriangles = 1000;
    CHECK(*content_key(s, fewer) != *key);
}

TEST_CASE("displacement: the collision geometry is within 2 cm and the meshError of the drawn surface") {
    TempProject project;
    write_height("assets/height.png", flat(32, 65535));  // the sphere of radius 0.5 grows to 0.55
    const Settings s = settings("sphere", 0.1f);
    const float meshError = 0.01f;
    const auto geometry = displacement::geometry(s, meshError, Options{}, false);
    REQUIRE(geometry.ok());
    float nearest = 10.0f, farthest = 0.0f;
    for (const Vec3& p : (*geometry)->positions) {
        nearest = std::min(nearest, length(p));
        farthest = std::max(farthest, length(p));
    }
    CHECK(nearest > 0.55f - 0.02f - meshError);
    CHECK(farthest < 0.55f + 0.001f);
    // An exported game reads the packed file and makes nothing.
    const auto missing = displacement::geometry(s, meshError, Options{}, true);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find(packed_path(name_of(s))) != std::string::npos);
}

TEST_CASE("displacement: a collider with meshError 0 takes an error from the scale") {
    CHECK(collision_error(settings("sphere", 0.1f)) == doctest::Approx(0.025f));
    CHECK(collision_error(settings("sphere", -1.0f)) == doctest::Approx(0.05f));
    CHECK(collision_error(settings("sphere", 0.001f)) == doctest::Approx(0.005f));

    TempProject project;
    write_height("assets/height.png", flat(32, 65535));
    const Settings s = settings("sphere", 0.1f);
    const auto coarse = displacement::geometry(s, 0.0f, Options{}, false);
    const auto fine = displacement::geometry(s, 0.001f, Options{}, false);
    REQUIRE(coarse.ok());
    REQUIRE(fine.ok());
    CHECK((*coarse)->indices.size() / 3 <= kCollisionTriangles);
    CHECK((*coarse)->indices.size() <= (*fine)->indices.size());
    float farthest = 0.0f;
    for (const Vec3& p : (*coarse)->positions) farthest = std::max(farthest, length(p));
    CHECK(farthest < 0.55f + 0.001f);
    CHECK(farthest > 0.55f - 0.05f);
}

TEST_CASE("displacement: the settings a scene document writes out") {
    const Json doc = Json::parse(R"({"entities": [
        {"id": "a", "components": {"MeshRenderer": {"mesh": "sphere", "displacementMap": "m.png"}}},
        {"id": "b", "components": {"MeshRenderer": {"displacementMap": "m.png", "displacementScale": 0.2},
                                   "Collider3D": {"shape": "mesh", "displaced": true}}},
        {"id": "c", "components": {"MeshRenderer": {"mesh": "sphere"}, "Collider3D": {"displaced": true}}}]})");
    CHECK(settings_in(doc, false).size() == 2);
    const std::vector<Settings> colliding = settings_in(doc, true);
    REQUIRE(colliding.size() == 1);
    CHECK(colliding[0].mesh == "cube");
    CHECK(colliding[0].scale == doctest::Approx(0.2f));
}

TEST_CASE("displacement: what a component displaces, and what a mesh or a picture cannot give") {
    TempProject project;
    MeshRenderer r;
    CHECK_FALSE(settings_of(r).has_value());
    r.displacementMap = "assets/height.png";
    const auto s = settings_of(r);
    REQUIRE(s.has_value());
    CHECK(s->mesh == "cube");
    CHECK(is_name(name_of(*s)));
    CHECK(name_of(*s) == name_of(*settings_of(r)));
    r.uvScale = {2, 1};
    CHECK(name_of(*settings_of(r)) != name_of(*s));
    r.displacementScale = 0.0f;
    CHECK_FALSE(settings_of(r).has_value());
    r.displacementScale = 0.1f;
    r.mesh = "voxel:rock";
    CHECK_FALSE(settings_of(r).has_value());

    const auto missing = bake(*s, Options{});
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("assets/height.png") != std::string::npos);
    CHECK_FALSE(missing.error().hint.empty());

    clusters::Source bare = primitive("cube");
    bare.uv0.clear();
    const auto none = displace(bare, rough(8), *s, 100);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("texture coordinates") != std::string::npos);
    // A picture of one pixel moves everything by one amount.
    const clusters::Source one = moved(primitive("cube"), flat(1, 0), settings("cube", 0.1f), 1000);
    CHECK(one.indices.size() == 36);

    REQUIRE(fs::write_text("shaders/wave.glsl", "void surface() {}\nvoid  vertex\n(inout VertexData v) {}\n").ok());
    REQUIRE(fs::write_text("shaders/still.glsl", "// void vertex(x)\n/* void vertex() */\nvoid surface() {}\n").ok());
    REQUIRE(fs::write_text("m/wave.material.json", R"({"shader": "shaders/wave.glsl"})").ok());
    REQUIRE(fs::write_text("m/still.material.json", R"({"shader": "shaders/still.glsl"})").ok());
    CHECK(material_moves_vertices("m/wave.material.json"));
    CHECK_FALSE(material_moves_vertices("m/still.material.json"));
    CHECK_FALSE(material_moves_vertices(""));
}

// Clusters take a skinned model; a relief does not, whatever the cluster builder accepts.
TEST_CASE("displacement: a skinned model and one with morph targets are refused") {
    TempProject project;
    const Json still = Json::parse(R"({"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0}, {"name": "joint"}], "meshes": [{"primitives": [{"attributes": {"POSITION": 0}}]}],
        "accessors": [{"bufferView": 0, "componentType": 5126, "type": "VEC3", "count": 3, "min": [0, 0, 0],
                       "max": [1, 1, 0]}],
        "bufferViews": [{"buffer": 0, "byteLength": 36}], "buffers": [{"byteLength": 36, "uri": "m.bin"}]})");
    auto refused = [&](const char* file, const Json& doc, std::string_view why) {
        REQUIRE(fs::write_text(file, doc.dump()).ok());
        const auto fit = can_displace(file, ImportLimits{});
        REQUIRE_FALSE(fit.ok());
        CHECK(fit.error().message.find(why) != std::string::npos);
        CHECK_FALSE(fit.error().hint.empty());
        const auto read = read_source(file, ImportLimits{});
        REQUIRE_FALSE(read.ok());
        CHECK(read.error().message.find(why) != std::string::npos);
    };
    Json skinned = still;
    skinned["nodes"][0]["skin"] = 0;
    skinned["skins"] = Json::array({Json{{"joints", Json::array({1})}}});
    refused("assets/skinned.gltf", skinned, "it is skinned");
    Json morph = still;
    morph["meshes"][0]["primitives"][0]["targets"] = Json::array({Json{{"POSITION", 0}}});
    refused("assets/morph.gltf", morph, "it has morph targets");
}

// Picking, the probe bake and the like work on the surface that is drawn, not on the flat mesh.
// The cube of the next two cases, beside a realtime volume.
MeshRenderer& walled(World& world) {
    const Entity volume = world.create("probes");
    auto& v = world.add<ProbeVolumeComponent>(volume);
    v.mode = ProbeVolumeMode::Realtime;
    v.fitScene = false;
    v.size = {4, 3, 4};
    v.minSpacing = v.maxSpacing = 1.0f;
    return world.add<MeshRenderer>(world.create("wall"));
}

std::uint64_t volume_hash(World& world, Wait wait = Wait::Block) {
    const auto specs = collect_probe_volumes(world, wait);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 1);
    return specs.value()[0].hash;
}

std::size_t receiver_corners(World& world, const std::vector<ProbeVolumeSpec>& specs) {
    BakeScene scene;
    std::vector<std::vector<Vec3>> triangles;
    gather_probe_geometry(world, specs, scene, triangles, Wait::Later);
    REQUIRE(triangles.size() == 1);
    return triangles[0].size();
}

TEST_CASE("displacement: a probe bake is the same with a cache file, without one and where none can be written") {
    TempProject project;
    write_height("assets/height.png", hill(64));
    World world;
    MeshRenderer& m = walled(world);
    // A volume with no displaced mesh keeps the hash it had before displacement maps.
    CHECK(volume_hash(world) == 4420384077907791186ull);
    CHECK(reliefs_missed(world) == 0);
    m.displacementMap = "assets/height.png";
    m.displacementScale = 0.21f;
    m.displacementMiddle = 0.0f;

    struct Seen {
        std::uint64_t hash = 0;
        std::vector<Vec3> positions;
        std::vector<std::uint32_t> indices;
    };
    const auto seen = [&] {
        // What is kept under another triangle limit is dropped: the relief is made again.
        const std::uint64_t limit = world.displacement_triangles();
        world.set_displacement_triangles(limit / 2);
        CHECK(relief_key(world, m, Wait::Block));
        world.set_displacement_triangles(limit);
        Seen out;
        out.hash = volume_hash(world);
        const auto geometry = relief_geometry(world, m, Wait::Block);
        REQUIRE(geometry);
        out.positions = geometry->positions;
        out.indices = geometry->indices;
        return out;
    };
    const auto same = [](const Seen& a, const Seen& b) {
        return a.hash == b.hash && a.indices == b.indices && a.positions.size() == b.positions.size() &&
               std::memcmp(a.positions.data(), b.positions.data(), a.positions.size() * sizeof(Vec3)) == 0;
    };
    const Settings s = *settings_of(m);
    Options options;
    options.limits = world.import_limits();
    options.maxTriangles = world.displacement_triangles();
    const std::string file = cache_path(name_of(s));

    const Seen none = seen();
    CHECK_FALSE(fs::exists(file));
    CHECK(none.indices.size() > 36);

    const auto made = bake_to_cache(s, options);
    REQUIRE(made.ok());
    CHECK(made->unwritten.empty());
    CHECK(fs::exists(file));
    CHECK(same(seen(), none));

    // A file where the cache folder belongs.
    std::filesystem::remove_all(project.dir / ".factoria/cache/displacement");
    REQUIRE(fs::write_text(".factoria/cache/displacement", "in the way").ok());
    CHECK(same(seen(), none));
    const auto unwritten = bake_to_cache(s, options);
    REQUIRE(unwritten.ok());
    CHECK_FALSE(unwritten->unwritten.empty());
    REQUIRE(unwritten->bytes);
    CHECK(unwritten->bytes->size() == unwritten->fileBytes);
    CHECK_FALSE(fs::exists(file));
    const auto collides = geometry(s, 0.0f, options, false);
    REQUIRE(collides.ok());
    CHECK((*collides)->bmax.z > 0.6f);  // the relief, not the flat cube
}

// With no job pool a job runs inside submit, so what arrives when is fixed; the pool is tried at the end.
TEST_CASE("displacement: with Wait::Later the flat mesh stands in until a job has made the relief") {
    TempProject project;
    write_height("assets/height.png", hill(64));
    World world;
    MeshRenderer& m = walled(world);
    m.displacementMap = "assets/height.png";
    m.displacementScale = 0.22f;
    m.displacementMiddle = 0.0f;
    CHECK_FALSE(reliefs_pending(world));

    CHECK_FALSE(relief_surface(world, m, Wait::Later));
    CHECK(reliefs_missed(world) == 1);
    CHECK_FALSE(reliefs_pending(world));  // taken
    CHECK(relief_surface(world, m, Wait::Later));
    CHECK(reliefs_missed(world) == 1);
    CHECK_FALSE(fs::exists(cache_path(name_of(*settings_of(m)))));

    // Cancelled before it is taken: dropped, and asked for again.
    m.displacementScale = 0.23f;
    CHECK_FALSE(relief_surface(world, m, Wait::Later));
    cancel_reliefs(world);
    CHECK_FALSE(reliefs_pending(world));
    CHECK_FALSE(relief_surface(world, m, Wait::Later));
    CHECK(reliefs_missed(world) == 3);

    // A volume placed meanwhile reads the flat mesh, and the relief once it is there.
    m.displacementScale = 0.24f;
    const std::uint64_t flatHash = volume_hash(world, Wait::Later);  // asks, and the answer is taken by the next ask
    const std::uint64_t reliefHash = volume_hash(world, Wait::Later);
    CHECK(reliefHash != flatHash);
    CHECK(volume_hash(world) == reliefHash);
    // And so does the geometry gathered for it.
    const auto specs = collect_probe_volumes(world, Wait::Block);
    REQUIRE(specs);
    m.displacementScale = 0.245f;
    CHECK(receiver_corners(world, specs.value()) == 36);
    CHECK(receiver_corners(world, specs.value()) > 36);

    // Made for somebody who needed only the source: its triangles are copied by a job, and the source stays the same one.
    m.displacementScale = 0.246f;
    const auto source = relief_source(world, m, Wait::Block);
    REQUIRE(source);
    CHECK_FALSE(relief_surface(world, m, Wait::Later));
    CHECK(relief_source(world, m, Wait::Later) == source);
    const auto copied = relief_surface(world, m, Wait::Later);
    REQUIRE(copied);
    CHECK(copied->indices.size() == source->indices.size());
    CHECK(relief_source(world, m, Wait::Later) == source);

    // On the pool the same answers arrive, only later.
    REQUIRE(jobs::start(jobs::Settings::threads(4)).ok());
    m.displacementScale = 0.25f;
    CHECK_FALSE(relief_surface(world, m, Wait::Later));
    for (int i = 0; i < 6000 && reliefs_pending(world); ++i) std::this_thread::sleep_for(std::chrono::milliseconds(10));
    CHECK(relief_surface(world, m, Wait::Later));
    jobs::stop();
}

TEST_CASE("displacement: the CPU surface of a displaced component is the relief") {
    TempProject project;
    Image white;
    white.width = white.height = 4;
    white.rgba.assign(64, 255);
    REQUIRE(save_png(white, "height.png").ok());
    World world;
    const Entity e = world.create("box");
    auto& m = world.add<MeshRenderer>(e);
    CHECK_FALSE(relief_surface(world, m, Wait::Block));
    m.displacementMap = "height.png";
    m.displacementScale = 0.4f;
    m.displacementMiddle = 0.0f;
    m.displacementError = 0.01f;

    const auto surface = relief_surface(world, m, Wait::Block);
    REQUIRE(surface);
    CHECK(surface->bmax.z == doctest::Approx(0.9f).epsilon(0.02));
    CHECK(surface->uvs.size() == surface->positions.size());
    const auto hit = raycast_surface(*surface, Mat4::identity(), {0, 0, 5}, {0, 0, -1});
    REQUIRE(hit);
    CHECK(hit->distance == doctest::Approx(4.1f).epsilon(0.02));
    CHECK(relief_surface(world, m, Wait::Block) == surface);  // kept
    const auto geometry = relief_geometry(world, m, Wait::Block);
    REQUIRE(geometry);
    CHECK(geometry->indices.size() == surface->indices.size());

    // The map changes on disk: the surface follows.
    Image black = white;
    for (std::size_t i = 0; i < black.rgba.size(); i += 4) black.rgba[i] = 0;
    black.width = 2;
    black.height = 2;
    black.rgba.resize(16);
    REQUIRE(save_png(black, "height.png").ok());
    const auto after = relief_surface(world, m, Wait::Block);
    REQUIRE(after);
    CHECK(after->bmax.z == doctest::Approx(0.5f).epsilon(0.02));

    REQUIRE(fs::write_text("wave.glsl", "void vertex(inout VertexData v) {}\n").ok());
    REQUIRE(fs::write_text("wave.material.json", R"({"shader": "wave.glsl"})").ok());
    m.material = "wave.material.json";
    CHECK_FALSE(relief_surface(world, m, Wait::Block));
    m.material.clear();
    m.displacementMap = "nothing.png";
    CHECK_FALSE(relief_surface(world, m, Wait::Block));  // drawn flat, with a warning
}

TEST_CASE("displacement: what is in use together is kept together, over the budget too") {
    TempProject project;
    Image white;
    white.width = white.height = 4;
    white.rgba.assign(64, 255);
    REQUIRE(save_png(white, "height.png").ok());
    struct Budget {
        std::uint64_t before = set_relief_budget(1);  // one triangle: every relief is over it
        ~Budget() { set_relief_budget(before); }
    } const budget;
    World world;
    std::vector<MeshRenderer> screens(3);
    for (std::size_t i = 0; i < screens.size(); ++i) {
        screens[i].displacementMap = "height.png";
        screens[i].displacementScale = 0.1f * float(i + 1);
        screens[i].displacementError = 0.05f;
    }
    const auto ask_all = [&](Wait wait) {
        std::vector<std::shared_ptr<const MeshSurface>> out;
        for (const MeshRenderer& s : screens) out.push_back(relief_surface(world, s, wait));
        return out;
    };
    next_relief_frame();
    const auto first = ask_all(Wait::Block);
    for (const auto& s : first) REQUIRE(s);
    // A pointer that moves over the three every frame, or only now and then: nothing is made again (`first` keeps the
    // old ones alive, so a new one could not have their address).
    for (const int gap : {1, 1, 10, 10}) {
        for (int i = 0; i < gap; ++i) next_relief_frame();
        CHECK(ask_all(Wait::Later) == first);
    }
    CHECK_FALSE(reliefs_pending(world));

    // Only the first stays in use and a new one arrives: the two nobody asks for go.
    for (int i = 0; i < 3; ++i) next_relief_frame();
    CHECK(relief_surface(world, screens[0], Wait::Block) == first[0]);
    MeshRenderer other = screens[0];
    other.displacementScale = 0.7f;
    REQUIRE(relief_surface(world, other, Wait::Block));
    CHECK(relief_surface(world, screens[0], Wait::Block) == first[0]);
    CHECK(relief_surface(world, screens[1], Wait::Block) != first[1]);
    CHECK(relief_surface(world, screens[2], Wait::Block) != first[2]);
}

TEST_CASE("displacement: a ray over the runs of a surface hits what testing every triangle hits") {
    TempProject project;
    write_height("rock.png", rough(64));
    World world;
    auto& m = world.add<MeshRenderer>(world.create("box"));
    m.displacementMap = "rock.png";
    m.displacementScale = 0.3f;
    m.displacementError = 0.002f;
    const auto surface = relief_surface(world, m, Wait::Block);
    REQUIRE(surface);
    REQUIRE(surface->runs.size() > 4);
    MeshSurface every = *surface;
    every.runs.clear();
    const Mat4 model = Mat4::trs({1, -2, 3}, {10, 35, -5}, {2, 1, 0.5f});
    int hits = 0;
    for (int i = -12; i <= 12; ++i)
        for (int j = -12; j <= 12; ++j) {
            const Vec3 from = model.transform_point({0.3f, -0.2f, 3.0f});
            const Vec3 to = model.transform_point({float(i) * 0.07f, float(j) * 0.07f, 0.0f});
            const auto fast = raycast_surface(*surface, model, from, to - from);
            const auto slow = raycast_surface(every, model, from, to - from);
            REQUIRE(fast.has_value() == slow.has_value());
            if (!fast) continue;
            ++hits;
            CHECK(fast->triangle == slow->triangle);
            CHECK(fast->distance == slow->distance);
        }
    CHECK(hits > 100);
    CHECK(hits < 625);
    // Along the faces of the boxes, where a run is as thin as its face.
    for (const Vec3 dir : {Vec3{1, 0, 0}, Vec3{0, 1, 0}, Vec3{0, 0, 1}})
        for (int k = -5; k <= 5; ++k) {
            const Vec3 from = Vec3{float(k) * 0.09f, float(k) * 0.07f, float(k) * 0.05f} - dir * 3.0f;
            const auto fast = raycast_surface(*surface, Mat4::identity(), from, dir);
            const auto slow = raycast_surface(every, Mat4::identity(), from, dir);
            REQUIRE(fast.has_value() == slow.has_value());
            if (fast) CHECK(fast->triangle == slow->triangle);
        }
}

// Where a texture is mirrored, the two sides of the seam share position, normal and UV but not the tangent.
TEST_CASE("displacement: a cut keeps the two tangents of a mirrored UV seam") {
    TempProject project;
    write_height("assets/height.png", flat(32, 65535));
    std::vector<float> floats;
    const float xs[8] = {-1, 0, 0, -1, 0, 1, 1, 0}, ys[8] = {0, 0, 1, 1, 0, 0, 1, 1};
    for (int i = 0; i < 8; ++i) floats.insert(floats.end(), {xs[i], ys[i], 0.0f});
    for (int i = 0; i < 8; ++i) floats.insert(floats.end(), {0.0f, 0.0f, 1.0f});
    for (int i = 0; i < 8; ++i) floats.insert(floats.end(), {i < 4 ? xs[i] + 1.0f : 1.0f - xs[i], 1.0f - ys[i]});
    const std::uint16_t indices[12] = {0, 1, 2, 0, 2, 3, 4, 5, 6, 4, 6, 7};
    std::vector<std::uint8_t> bytes(floats.size() * sizeof(float) + sizeof indices);
    std::memcpy(bytes.data(), floats.data(), floats.size() * sizeof(float));
    std::memcpy(bytes.data() + floats.size() * sizeof(float), indices, sizeof indices);
    REQUIRE(fs::write_bytes("assets/strip.bin", bytes.data(), bytes.size()).ok());
    REQUIRE(fs::write_text("assets/strip.gltf", R"({"asset": {"version": "2.0"}, "scene": 0,
        "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0}],
        "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3}]}],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "type": "VEC3", "count": 8, "min": [-1, 0, 0], "max": [1, 1, 0]},
            {"bufferView": 1, "componentType": 5126, "type": "VEC3", "count": 8},
            {"bufferView": 2, "componentType": 5126, "type": "VEC2", "count": 8},
            {"bufferView": 3, "componentType": 5123, "type": "SCALAR", "count": 12}],
        "bufferViews": [{"buffer": 0, "byteLength": 96}, {"buffer": 0, "byteOffset": 96, "byteLength": 96},
            {"buffer": 0, "byteOffset": 192, "byteLength": 64}, {"buffer": 0, "byteOffset": 256, "byteLength": 24}],
        "buffers": [{"byteLength": 280, "uri": "strip.bin"}]})")
                .ok());
    const auto made = bake_to_cache(settings("assets/strip.gltf", 0.1f), Options{});
    REQUIRE(made.ok());
    const auto cut = decode_cut_file(made->file, 0.0f);
    REQUIRE(cut.ok());
    REQUIRE(cut->tangents.size() == cut->positions.size());
    std::size_t wrong = 0;
    for (std::size_t i = 0; i + 2 < cut->indices.size(); i += 3) {
        const std::uint32_t a = cut->indices[i], b = cut->indices[i + 1], c = cut->indices[i + 2];
        const Vec3 e1 = cut->positions[b] - cut->positions[a], e2 = cut->positions[c] - cut->positions[a];
        const Vec2 d1{cut->uv0[b].x - cut->uv0[a].x, cut->uv0[b].y - cut->uv0[a].y};
        const Vec2 d2{cut->uv0[c].x - cut->uv0[a].x, cut->uv0[c].y - cut->uv0[a].y};
        const float det = d1.x * d2.y - d2.x * d1.y;
        REQUIRE(det != 0.0f);
        const Vec3 dpdu = (e1 * d2.y - e2 * d1.y) * (1.0f / det);
        for (const std::uint32_t v : {a, b, c}) {
            const Vec4& t = cut->tangents[v];
            wrong += dot(Vec3{t.x, t.y, t.z}, dpdu) <= 0.0f;
        }
    }
    CHECK(wrong == 0);
}

TEST_CASE("displacement: a value that is not finite displaces nothing") {
    MeshRenderer r;
    r.displacementMap = "assets/height.png";
    REQUIRE(settings_of(r).has_value());
    for (float MeshRenderer::* field :
         {&MeshRenderer::displacementScale, &MeshRenderer::displacementMiddle, &MeshRenderer::displacementError})
        for (const float bad : {std::numeric_limits<float>::quiet_NaN(), std::numeric_limits<float>::infinity()}) {
            MeshRenderer broken = r;
            broken.*field = bad;
            CHECK_FALSE(finite_fields(broken));
            CHECK_FALSE(settings_of(broken).has_value());
        }
    r.uvScale.y = -std::numeric_limits<float>::infinity();
    CHECK_FALSE(settings_of(r).has_value());
}

TEST_CASE("displacement: the cache folder has a limit, the least recently used files go first") {
    TempProject project;
    const std::filesystem::path folder = project.dir / ".factoria" / "cache" / "displacement";
    std::filesystem::create_directories(folder);
    const auto put = [&](char c, int hoursAgo) {
        const std::string name = "displaced:" + std::string(32, c);
        const std::vector<std::uint8_t> bytes(1000, 0);
        REQUIRE(fs::write_bytes(cache_path(name), bytes.data(), bytes.size()).ok());
        std::filesystem::last_write_time(project.dir / cache_path(name),
                                         std::filesystem::file_time_type::clock::now() - std::chrono::hours(hoursAgo));
        return name;
    };
    const std::string a = put('a', 30), b = put('b', 20), c = put('c', 10), d = put('d', 5);
    CHECK(prune_cache(4000, {}) == 0);
    CHECK(prune_cache(3000, {a}) == 1);  // the oldest is in use: the next one goes
    CHECK(fs::exists(cache_path(a)));
    CHECK_FALSE(fs::exists(cache_path(b)));
    touch_cache_file(cache_path(a));  // used again: now c is the oldest
    CHECK(prune_cache(2000, {}) == 1);
    CHECK(fs::exists(cache_path(a)));
    CHECK_FALSE(fs::exists(cache_path(c)));
    CHECK(fs::exists(cache_path(d)));

    // A bake over the limit keeps its own file and those of the pairs a scene names, and drops the others.
    write_height("assets/height.png", flat(16, 65535));
    MeshRenderer named;
    named.mesh = "sphere";
    named.displacementMap = "assets/height.png";
    named.displacementScale = 0.2f;
    const std::string inScene = name_of(*settings_of(named));
    const std::vector<std::uint8_t> old(1000, 0);
    REQUIRE(fs::write_bytes(cache_path(inScene), old.data(), old.size()).ok());
    REQUIRE(
        fs::write_text("scenes/other.scene.json",
                       R"({"entities": [{"id": "ball", "components": {"MeshRenderer": )"
                       R"({"mesh": "sphere", "displacementMap": "assets/height.png", "displacementScale": 0.2}}}]})")
            .ok());
    Options options;
    options.cacheBytes = 1;
    const auto made = bake_to_cache(settings("cube", 0.1f), options);
    REQUIRE(made.ok());
    CHECK(fs::exists(made->file));
    CHECK(fs::exists(cache_path(inScene)));
    CHECK_FALSE(fs::exists(cache_path(a)));
    CHECK_FALSE(fs::exists(cache_path(d)));
}
