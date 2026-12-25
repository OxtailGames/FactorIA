// model.bake_cache (docs/assets/ASSETS_GEOMETRY_CACHE.md, "Recording a cache"): what it writes for a moving and a skinned
// entity, the same bytes twice, a cancelled recording, and the entity it can put in the recorded one's place.
#include <doctest.h>

#include <atomic>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/geo_cache.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"
#include "vehicle_test_model.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Bake Cache Test",
  "id": "com.example.bakecache",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": {} } },
    { "id": "spinner", "name": "Spinner", "components": {
        "Transform": { "position": [1, 2, 3] },
        "MeshRenderer": { "mesh": "cube", "color": "#804020", "metallic": 0.25 },
        "Script": { "path": "scripts/spin.js" } } },
    { "id": "column", "name": "Column", "components": {
        "Transform": { "position": [4, 0, 0] },
        "MeshRenderer": { "mesh": "assets/rig.gltf" },
        "Animator": { "clip": "Bend" } } },
    { "id": "empty", "name": "Empty", "components": { "Transform": {} } }
  ]
})";

const char* kSpin = R"JS(
import { Behaviour } from "factoria";
export default class Spin extends Behaviour {
  onUpdate(dt) { this.entity.get("Transform").rotation.z += 90 * dt; }
}
)JS";

struct Rig {
    stdfs::path dir;
    Engine e;
    explicit Rig(const std::string& name, int fixedHz = 60) {
        authoring::install();
        dir = fs::make_temp_dir("fa_bake_cache_" + name).value();
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "scripts");
        stdfs::create_directories(dir / "assets");
        std::string project = kProject;
        project.replace(project.find("\"fixedHz\": 60"), 13, "\"fixedHz\": " + std::to_string(fixedHz));
        std::ofstream(dir / "factoria.json", std::ios::binary) << project;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
        std::ofstream(dir / "scripts/spin.js", std::ios::binary) << kSpin;
        stdfs::copy_file(fs::path_from_utf8(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone_uv.gltf",
                         dir / "assets/rig.gltf");
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Rig() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    Json bake(const Json& args) {
        auto r = e.commands().call("model.bake_cache", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string bytes(const char* path) const {
        std::ifstream in(dir / path, std::ios::binary);
        return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    }
};

// Where vertex `v` of the only track is in frame `f`, in the space of the recorded entity's first frame.
struct Cache {
    std::shared_ptr<const GeoCache> cache;
    GeoCacheFrame frame;
    explicit Cache(const std::string& path) {
        auto opened = GeoCache::open(path);
        REQUIRE_MESSAGE(opened.ok(), opened.error().message);
        cache = *opened;
        REQUIRE(cache->info().tracks.size() == 1);
    }
    std::vector<Vec3> at(std::size_t f) {
        const auto read = cache->read_frame(0, f, frame);
        REQUIRE_MESSAGE(read.ok(), read.error().message);
        std::vector<Vec3> out;
        for (const Vec3& p : frame.positions) out.push_back(frame.ref.transform.transform_point(p));
        return out;
    }
};

void check_near(const Vec3& a, const Vec3& b, float tolerance) {
    CHECK(std::fabs(a.x - b.x) <= tolerance);
    CHECK(std::fabs(a.y - b.y) <= tolerance);
    CHECK(std::fabs(a.z - b.z) <= tolerance);
}

}  // namespace

TEST_CASE("bake_cache: a turning cube is where hand-computed rotations put it, and the open scene is not touched") {
    Rig r("cube");
    World& w = r.e.world();
    const Json made = r.bake({{"entity", "Spinner"}, {"duration", 1}, {"fps", 10}});
    CHECK(made["path"] == "assets/spinner.fageo");
    CHECK(made["frames"] == 11);
    REQUIRE(made["tracks"].size() == 1);
    CHECK(made["tracks"][0]["name"] == "Spinner");
    CHECK(made["tracks"][0]["vertices"] == 24);
    CHECK(made["component"]["metallic"].get<double>() == doctest::Approx(0.25));
    CHECK(made["warnings"].size() == 0);
    // The open world did not run.
    CHECK(w.get<Transform>(w.find("spinner"))->rotation.z == 0.0f);

    Cache c("assets/spinner.fageo");
    CHECK(c.cache->info().tracks[0].constantTopology);
    CHECK(c.cache->info().frame_count() == 11);
    CHECK(c.cache->info().duration() == doctest::Approx(1.0));
    const std::vector<Vec3> start = c.at(0);
    REQUIRE(start.size() == 24);
    for (const Vec3& p : start) check_near({std::fabs(p.x), std::fabs(p.y), std::fabs(p.z)}, {0.5f, 0.5f, 0.5f}, 1e-3f);
    // 90 degrees a second about Z, a frame every tenth of a second: 9 degrees a frame.
    for (std::size_t f : {1u, 5u, 10u}) {
        const float a = 9.0f * float(f) * 3.14159265f / 180.0f;
        const std::vector<Vec3> now = c.at(f);
        REQUIRE(now.size() == start.size());
        for (std::size_t v = 0; v < now.size(); ++v) {
            const Vec3 p = start[v];
            check_near(now[v], {p.x * std::cos(a) - p.y * std::sin(a), p.x * std::sin(a) + p.y * std::cos(a), p.z},
                       2e-3f);
        }
    }
    CHECK(made["maxError"].get<double>() <= 0.0002);
    CHECK(r.bytes("assets.json").find("model.bake_cache") != std::string::npos);
}

TEST_CASE("bake_cache: a skinned walk holds what the CPU skinning of the animator's palette gives") {
    Rig r("skin");
    const Json made = r.bake({{"entity", "column"}, {"duration", 1}, {"fps", 10}});
    CHECK(made["tracks"][0]["vertices"] == 12);
    Cache c("assets/column.fageo");
    // The clip lasts one second and loops: the last frame is the first pose again, the one before is bent.
    const std::vector<Vec3> bent = c.at(9);
    const std::vector<Vec3> start = c.at(0);
    REQUIRE(start.size() == 12);
    REQUIRE(bent.size() == 12);

    // The open engine steps as the copy did (frame f is step 1 + 6f) and skins the same column by hand.
    World& w = r.e.world();
    int done = 0;
    for (int f : {0, 4, 10}) {
        const int step = 1 + 6 * f;
        r.e.step(step - done);
        done = step;
        const Animator* a = w.get<Animator>(w.find("column"));
        REQUIRE(a);
        REQUIRE(a->palette.size() == 2);
        const std::vector<Vec3> now = c.at(std::size_t(f));
        for (std::size_t v = 0; v < 12; ++v) {
            const int ring = int(v / 4);
            const float x = (v % 4 == 0 || v % 4 == 3) ? -0.25f : 0.25f, z = v % 4 < 2 ? -0.25f : 0.25f;
            const Vec3 bind{x, float(ring), z};
            const Vec3 root = a->palette[0].transform_point(bind), tip = a->palette[1].transform_point(bind);
            const Vec3 want = ring == 0 ? root : ring == 2 ? tip : (root + tip) * 0.5f;
            check_near(now[v], want, 1e-3f);
        }
    }
    // And the clip did bend it: by frame 9 the top ring has turned about (0, 1, 0) by about 80 degrees.
    for (std::size_t v = 8; v < 12; ++v) CHECK(std::fabs(bent[v].y - start[v].y) > 0.5f);
}

TEST_CASE("bake_cache: the same scene gives the same bytes") {
    Rig r("twice");
    r.bake({{"entity", "column"}, {"duration", 0.5}, {"path", "assets/a.fageo"}});
    r.e.step(7);  // recording a scene file does not depend on where the open world is
    r.bake({{"entity", "column"}, {"duration", 0.5}, {"path", "assets/b.fageo"}, {"scene", "scenes/main.scene.json"}});
    const std::string a = r.bytes("assets/a.fageo"), b = r.bytes("assets/b.fageo");
    REQUIRE(!a.empty());
    CHECK(a == b);
}

TEST_CASE("bake_cache: cancelling leaves nothing behind, and an existing cache as it was") {
    Rig r("cancel");
    r.bake({{"entity", "spinner"}, {"duration", 0.2}, {"path", "assets/c.fageo"}});
    const std::string before = r.bytes("assets/c.fageo");
    for (const char* path : {"assets/c.fageo", "assets/d.fageo"}) {
        std::atomic<bool> cancel{false};
        CommandCancelScope scope(&cancel);
        CommandProgressScope progress([&](std::string_view message) {
            if (message.find("writing frame 3 ") != std::string_view::npos) cancel = true;
            return true;
        });
        auto res = r.e.commands().call("model.bake_cache",
                                       {{"entity", "spinner"}, {"duration", 1}, {"path", path}, {"overwrite", true}});
        CHECK_FALSE(res.ok);
        CHECK(res.error["code"] == "cancelled");
    }
    CHECK(r.bytes("assets/c.fageo") == before);
    CHECK_FALSE(stdfs::exists(r.dir / "assets/d.fageo"));
    int files = 0;
    for (const auto& entry : stdfs::directory_iterator(r.dir / "assets"))
        files += entry.path().filename().string().find(".fa-tmp") != std::string::npos;
    CHECK(files == 0);
}

TEST_CASE("bake_cache: replace puts a GeometryCache entity where the recorded one is and keeps the original") {
    Rig r("replace");
    World& w = r.e.world();
    const Json made = r.bake({{"entity", "Spinner"}, {"duration", 0.5}, {"replace", true}});
    REQUIRE(made.contains("replaced"));
    const Entity original = w.find("spinner");
    REQUIRE(w.alive(original));
    CHECK_FALSE(w.active_in_hierarchy(original));
    const Entity cache = w.find(made["replaced"]["entity"].get<std::string>());
    REQUIRE(w.alive(cache));
    REQUIRE(w.get<GeometryCache>(cache));
    CHECK(w.get<GeometryCache>(cache)->cache == "assets/spinner.fageo");
    CHECK(w.get<Transform>(cache)->position.x == 1.0f);
    CHECK(w.get<Transform>(cache)->position.z == 3.0f);
}

TEST_CASE("bake_cache: what cannot be recorded says why") {
    Rig r("errors");
    const auto fail = [&](const Json& args) {
        auto res = r.e.commands().call("model.bake_cache", args);
        CHECK_FALSE(res.ok);
        return res.ok ? std::string() : res.error.dump();
    };
    CHECK(fail({{"entity", "Empty"}, {"duration", 1}}).find("nothing_to_record") != std::string::npos);
    CHECK(fail({{"entity", "Spiner"}, {"duration", 1}}).find("Spinner") != std::string::npos);
    CHECK(fail({{"entity", "Spinner"}, {"duration", 1}, {"path", "assets/x.glb"}}).find("/path") != std::string::npos);
    CHECK(fail({{"entity", "Spinner"}, {"duration", 1}, {"replace", true}, {"scene", "scenes/main.scene.json"}})
              .find("/replace") != std::string::npos);
    World& w = r.e.world();
    w.get<MeshRenderer>(w.find("spinner"))->instances = 4;
    CHECK(fail({{"entity", "Spinner"}, {"duration", 1}}).find("instances") != std::string::npos);
    CHECK_FALSE(stdfs::exists(r.dir / "assets/spinner.fageo"));
}

namespace {

// Writes a scene of one camera and `entity`, for `model.bake_cache` to record with `scene`.
void write_scene(const Rig& r, const char* entity) {
    std::ofstream(r.dir / "scenes/other.scene.json", std::ios::binary)
        << R"({"format":"factoria.scene/1","entities":[{"id":"cam","name":"Camera","components":{"Camera":{}}},)"
        << entity << "]}";
}

// A quad of side 1 in XY whose target "up" moves its two top corners up by 1.
const char* kMorphQuad = R"({
  "asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0}],
  "meshes": [{"extras": {"targetNames": ["up"]},
              "primitives": [{"attributes": {"POSITION": 0}, "indices": 2, "targets": [{"POSITION": 1}]}]}],
  "buffers": [{"byteLength": 108, "uri": "data:application/octet-stream;base64,AAAAvwAAAL8AAAAAAAAAPwAAAL8AAAAAAAAAPwAAAD8AAAAAAAAAvwAAAD8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAABAAIAAAACAAMA"}],
  "bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": 48}, {"buffer": 0, "byteOffset": 48, "byteLength": 48},
                  {"buffer": 0, "byteOffset": 96, "byteLength": 12}],
  "accessors": [
    {"bufferView": 0, "componentType": 5126, "count": 4, "type": "VEC3", "min": [-0.5, -0.5, 0], "max": [0.5, 0.5, 0]},
    {"bufferView": 1, "componentType": 5126, "count": 4, "type": "VEC3", "min": [0, 0, 0], "max": [0, 1, 0]},
    {"bufferView": 2, "componentType": 5123, "count": 6, "type": "SCALAR"}]
})";

}  // namespace

TEST_CASE("bake_cache: a morph target whose weight grows moves the corners it names by that weight") {
    Rig r("morph");
    std::ofstream(r.dir / "assets/morph.gltf", std::ios::binary) << kMorphQuad;
    std::ofstream(r.dir / "scripts/open.js", std::ios::binary) << R"JS(
import { Behaviour } from "factoria";
export default class Open extends Behaviour {
  onUpdate(dt) { this.t = (this.t || 0) + dt; this.entity.get("MorphWeights").weights = [this.t]; }
}
)JS";
    write_scene(r, R"({"id":"face","name":"Face","components":{"MeshRenderer":{"mesh":"assets/morph.gltf"},
        "MorphWeights":{"names":["up"],"weights":[0]},"Script":{"path":"scripts/open.js"}}})");
    r.bake({{"entity", "Face"}, {"scene", "scenes/other.scene.json"}, {"duration", 1}, {"fps", 10}});
    Cache c("assets/face.fageo");
    const std::vector<Vec3> start = c.at(0);
    REQUIRE(start.size() == 4);
    // A tenth of a second a frame: the weight grows by 0.1, and the two top corners by as much.
    for (std::size_t f : {3u, 10u}) {
        const std::vector<Vec3> now = c.at(f);
        REQUIRE(now.size() == 4);
        for (std::size_t v = 0; v < 4; ++v)
            check_near(now[v], {start[v].x, start[v].y + (v >= 2 ? 0.1f * float(f) : 0.0f), 0.0f}, 1e-3f);
    }
}

TEST_CASE("bake_cache: a model of more parts than materials gives one submesh per material, in the order they appear") {
    Rig r("parts");
    // A body and, after two wheels, a second painted box: paint, rubber, rubber, paint.
    const std::vector<vehicle_test::Node> nodes = {{"body", false, {0, 1, 0}, {1, 1, 3}},
                                                   {"left", true, {1, 0, 0}, {0.2f, 1, 1}},
                                                   {"right", true, {-1, 0, 0}, {0.2f, 1, 1}},
                                                   {"roof", false, {0, 2, 0}, {1, 1, 1}}};
    std::ofstream(r.dir / "assets/parts.gltf", std::ios::binary) << vehicle_test::gltf(nodes);
    write_scene(r, R"({"id":"toy","name":"Toy","components":{"MeshRenderer":{"mesh":"assets/parts.gltf"}}})");
    r.bake({{"entity", "Toy"}, {"scene", "scenes/other.scene.json"}, {"duration", 0.1}, {"fps", 10}});
    Cache c("assets/toy.fageo");
    const GeoCacheTrackInfo& track = c.cache->info().tracks[0];
    REQUIRE(track.materials.size() == 2);
    CHECK(track.constantTopology);
    const std::vector<Vec3> at = c.at(0);
    REQUIRE(c.frame.submeshes.size() == 2);
    // 12 triangles a box, 32 + 28 a wheel.
    CHECK(c.frame.submeshes[0] == GeoCacheSubmesh{0, 0, 2 * 36});
    CHECK(c.frame.submeshes[1].material == 1);
    CHECK(c.frame.submeshes[1].start == 72);
    CHECK(std::size_t(c.frame.submeshes[1].start + c.frame.submeshes[1].count) == c.frame.indices.size());
    // The painted run has the body's and the roof's triangles and the other one only the wheels'.
    for (std::size_t i = 0; i < c.frame.indices.size(); ++i)
        CHECK((std::fabs(at[c.frame.indices[i]].x) > 0.6f) == (i >= 72));
}

TEST_CASE("bake_cache: a spring bone pulled sideways is recorded where the chain comes to rest") {
    Rig r("spring");
    write_scene(r, R"({"id":"tail","name":"Tail","components":{"MeshRenderer":{"mesh":"assets/rig.gltf"},
        "Animator":{},"SpringBones":{"chains":[{"root":"Root"}],"stiffness":0,"damping":0.2,"gravity":[400,0,0]}}})");
    r.bake({{"entity", "Tail"}, {"scene", "scenes/other.scene.json"}, {"start", 3}, {"duration", 0.2}, {"fps", 10}});
    Cache c("assets/tail.fageo");
    const std::vector<Vec3> now = c.at(2);
    REQUIRE(now.size() == 12);
    // The chain points up at rest and is pulled to +X: a quarter turn about Z at the root, so (x, y) goes to (y, -x).
    for (std::size_t v = 0; v < 12; ++v) {
        const float ring = float(v / 4), x = (v % 4 == 0 || v % 4 == 3) ? -0.25f : 0.25f,
                    z = v % 4 < 2 ? -0.25f : 0.25f;
        check_near(now[v], {ring, -x, z}, 0.02f);
    }
}

TEST_CASE("bake_cache: a procedural mesh a script changes is recorded frame by frame") {
    Rig r("procedural");
    std::ofstream(r.dir / "scripts/grow.js", std::ios::binary) << R"JS(
import { Behaviour, mesh } from "factoria";
const quad = (w) => [0,0,0, w,0,0, w,1,0, 0,1,0];
export default class Grow extends Behaviour {
  onStart() {
    this.t = 0;
    this.quad = mesh.create({ positions: quad(1), indices: [0,1,2, 0,2,3] });
    this.entity.get("MeshRenderer").mesh = this.quad.id;
  }
  onUpdate(dt) { this.t += dt; this.quad.update({ positions: quad(1 + this.t) }); }
}
)JS";
    write_scene(r, R"({"id":"bar","name":"Bar","components":{"MeshRenderer":{},"Script":{"path":"scripts/grow.js"}}})");
    r.bake({{"entity", "Bar"}, {"scene", "scenes/other.scene.json"}, {"duration", 1}, {"fps", 10}});
    Cache c("assets/bar.fageo");
    const std::vector<Vec3> start = c.at(0);
    REQUIRE(start.size() == 4);
    for (std::size_t f : {3u, 10u}) {
        const std::vector<Vec3> now = c.at(f);
        REQUIRE(now.size() == 4);
        for (std::size_t v = 0; v < 4; ++v) {
            const float grown = (v == 1 || v == 2) ? 0.1f * float(f) : 0.0f;
            check_near(now[v], {start[v].x + grown, start[v].y, 0.0f}, 1e-3f);
        }
    }
}

TEST_CASE("bake_cache: replace with children false refuses to take what it did not record with the entity") {
    Rig r("lost");
    write_scene(r, R"({"id":"a","name":"Body","components":{"MeshRenderer":{}},"children":[
        {"id":"b","name":"Lamp","components":{"Light":{}},"children":[
        {"id":"c","name":"Hat","components":{"MeshRenderer":{},"Collider3D":{}}},
        {"id":"d","name":"Dust","components":{"ParticleEmitter":{}}}]}]})");
    REQUIRE(r.e.commands().call("scene.load", {{"path", "scenes/other.scene.json"}}).ok);
    r.e.step(1);
    World& w = r.e.world();
    auto res = r.e.commands().call("model.bake_cache",
                                   {{"entity", "Body"}, {"duration", 0.1}, {"children", false}, {"replace", true}});
    CHECK_FALSE(res.ok);
    const std::string said = res.error.dump();
    CHECK(said.find("/replace") != std::string::npos);
    CHECK(said.find("'Lamp' (Light)") != std::string::npos);
    CHECK(said.find("'Hat' (MeshRenderer, Collider3D)") != std::string::npos);
    CHECK(said.find("'Dust' (ParticleEmitter)") != std::string::npos);
    CHECK(said.find("scene.set_parent") != std::string::npos);
    CHECK(w.active_in_hierarchy(w.find("a")));
    CHECK_FALSE(stdfs::exists(r.dir / "assets/body.fageo"));
}

TEST_CASE("bake_cache: more frames than a file holds is said before anything runs") {
    Rig r("long", 1000);
    auto res = r.e.commands().call(
        "model.bake_cache", {{"entity", "spinner"}, {"duration", 600}, {"fps", 1000}, {"path", "assets/l.fageo"}});
    CHECK_FALSE(res.ok);
    CHECK(res.error.dump().find("/duration") != std::string::npos);
}
