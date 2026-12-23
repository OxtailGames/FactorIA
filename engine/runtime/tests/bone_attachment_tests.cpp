// BoneAttachment in the running engine: after the poses of the step (cross-fade, IK3D, root motion), against physics, with
// prefabs, a changed model file, job threads and rateByDistance (docs/animation/ANIMATION_3D_ATTACH.md).
#include <doctest.h>

#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/scene/animation.h"
#include "fa/scene/serialize.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// bones Root (node 1) and Tip (node 2, one unit up). Bend turns Tip 0 -> 90 degrees about Z, Slide moves the Root.
std::string two_bone_model() {
    std::ifstream f(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

struct Project {
    stdfs::path dir;
    explicit Project(const std::string& entities) {
        dir = fs::make_temp_dir("fa_bone_attachment").value();
        stdfs::create_directories(dir / "assets");
        write("factoria.json", R"({"format":"factoria.project/1","name":"G","id":"com.example.g",
            "mainScene":"main.scene.json","display":{"width":64,"height":64},"physics":{"fixedHz":60}})");
        write("main.scene.json", R"({"format":"factoria.scene/1","entities":[)" + entities + "]}");
        write("assets/rig.gltf", two_bone_model());
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const char* rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary | std::ios::trunc) << text;
    }
    void start(Engine& e) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.hotReloadAssets = true;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
};

const char* kCamera = R"({"id":"cam","components":{"Transform":{"position":[0,1,5]},"Camera":{}}})";

std::string hero(const std::string& animator, const std::string& children) {
    return R"({"id":"hero","components":{"Transform":{"position":[2,0,0],"rotation":[0,30,0]},
        "MeshRenderer":{"mesh":"assets/rig.gltf"},"Animator":{"model":"assets/rig.gltf",)" +
           animator + R"(}},"children":[)" + children + "]}";
}

std::string held(const std::string& id, const std::string& components = "") {
    return R"({"id":")" + id + R"(","components":{"Transform":{},
        "BoneAttachment":{"bone":"Tip","offset":[0,1,0]})" +
           components + "}}";
}

// Where the skin itself draws the point one unit above the Tip (mesh point (0, 2, 0), bound to joint 1).
Vec3 drawn_point(Engine& e, const char* id = "hero") {
    const Entity h = e.world().find(id);
    const Animator* an = e.world().get<Animator>(h);
    REQUIRE(an != nullptr);
    REQUIRE(an->skinPalettes.size() == 1);
    REQUIRE(an->skinPalettes[0].size() == 2);
    return e.world().world_matrix(h).transform_point(an->skinPalettes[0][1].transform_point({0, 2, 0}));
}

float off(Engine& e, const char* thing, const char* id = "hero") {
    const Entity s = e.world().find(thing);
    REQUIRE(!s.is_null());
    return length(e.world().world_position(s) - drawn_point(e, id));
}

bool no_mesh3d() { return !player_features().has(Feature::Mesh3D); }

}  // namespace

TEST_CASE("bone attachment engine: on the drawn hand with a cross-fade, root motion and IK3D") {
    if (no_mesh3d()) return;
    const Project p(std::string(kCamera) + "," + hero(R"("clip":"Bend","rootMotion":"planar")", held("sword")) +
                    R"(,{"id":"ball","components":{"Transform":{"position":[5,3,4]}}})");
    Engine e;
    p.start(e);
    e.step(1);
    CHECK(off(e, "sword") < 1e-4f);
    e.step(20);
    CHECK(off(e, "sword") < 1e-4f);

    REQUIRE(animator_play(e.world(), e.world().find("hero"), "Slide", 0.5f).ok());  // cross-fade into a root translation
    for (int i = 0; i < 6; ++i) {
        e.step(10);
        CHECK(off(e, "sword") < 1e-4f);
    }

    REQUIRE(animator_play(e.world(), e.world().find("hero"), "Bend", 0.0f).ok());
    const Entity h = e.world().find("hero");
    IK3D& ik = e.world().add<IK3D>(h);
    ik.solvers = Json::parse(R"([{"type":"lookAt","bone":"Tip","target":"ball"}])");
    const Vec3 before = e.world().world_position(e.world().find("sword"));
    e.step(30);
    CHECK(off(e, "sword") < 1e-4f);
    e.world().get<IK3D>(h)->enabled = false;
    const Vec3 solved = e.world().world_position(e.world().find("sword"));
    e.step(1);
    CHECK(length(solved - before) > 0.05f);  // the solver did move the hand
    CHECK(off(e, "sword") < 1e-4f);
    e.shutdown();
}

TEST_CASE("bone attachment engine: rays hit what is held, a held dynamic body is carried and falls when let go") {
    if (no_mesh3d() || !player_features().has(Feature::Physics3D)) return;
    const Project p(std::string(kCamera) + "," + hero(R"("clip":"Bend","loop":false)",
                                                        held("sword", R"(,"Collider3D":{"size":[0.2,0.2,0.2]},)"
                                                                      R"("RigidBody3D":{"type":"dynamic"})")));
    Engine e;
    p.start(e);
    e.step(90);  // Bend is over: the hand rests
    const Entity sword = e.world().find("sword");
    CHECK(off(e, "sword") < 1e-4f);  // gravity does not reach it
    const Vec3 at = e.world().world_position(sword);
    const auto hit = e.physics().raycast3d(e.world(), at + Vec3{0, 0, 3}, {0, 0, -1}, 10.0f);
    REQUIRE(hit.has_value());
    CHECK(hit->entity == sword);

    e.world().get<BoneAttachment>(sword)->enabled = false;
    e.world().set_parent(sword, kNullEntity, false);
    e.world().set_world_position(sword, at);
    e.step(30);
    CHECK(e.world().bone_frame(sword) == nullptr);
    CHECK(e.world().world_position(sword).y < at.y - 0.5f);
    e.shutdown();
}

TEST_CASE("bone attachment engine: each instance of a prefab holds its own with no `target`; an id is an id") {
    if (no_mesh3d()) return;
    const Project p{std::string(kCamera)};
    p.write("assets/armed.prefab.json", R"({"format":"factoria.prefab/1","entity":
      {"id":"hero","components":{"Transform":{},"MeshRenderer":{"mesh":"assets/rig.gltf"},
        "Animator":{"model":"assets/rig.gltf","clip":"Bend","loop":false}},"children":[
        {"id":"sword","components":{"Transform":{},"BoneAttachment":{"bone":"Tip","offset":[0,1,0]}}},
        {"id":"charm","components":{"Transform":{},"BoneAttachment":{"target":"hero","bone":"Tip","offset":[0,1,0]}}}]}})");
    Engine e;
    p.start(e);
    LoadReport report;
    const Entity a = instantiate_prefab(e.world(), "assets/armed.prefab.json", kNullEntity, report);
    const Entity b = instantiate_prefab(e.world(), "assets/armed.prefab.json", kNullEntity, report);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    e.world().set_world_position(b, {10, 0, 0});
    e.step(30);
    for (const Entity root : {a, b}) {
        const std::vector<Entity> kids = e.world().children(root);
        REQUIRE(kids.size() == 2);
        const Vec3 want = drawn_point(e, e.world().id_of(root).c_str());
        CHECK(length(e.world().world_position(kids[0]) - want) < 1e-4f);
    }
    // `target` is an entity id like any other: in the second copy it still names the first copy's hero.
    const Vec3 first = drawn_point(e, "hero");
    for (const Entity root : {a, b}) CHECK(length(e.world().world_position(e.world().children(root)[1]) - first) < 1e-4f);
    e.shutdown();
}

TEST_CASE("bone attachment engine: a model file written again while it runs, and what hangs stays on the drawn hand") {
    if (no_mesh3d()) return;
    const Project p(std::string(kCamera) + "," +
                    hero(R"("clip":"Bend","loop":false)",
                         held("sword") + R"(,{"id":"charm","components":{"Transform":{},"BoneAttachment":{"bone":"hilt"}}})"));
    Engine e;
    p.start(e);
    e.step(90);
    const Entity charm = e.world().find("charm");
    CHECK(e.world().bone_frame(charm) == nullptr);  // no such place yet

    // The file again: the Tip higher, and a socket node `hilt` one unit above it.
    std::string model = two_bone_model();
    const std::size_t tip = model.find("\"Tip\"");
    REQUIRE(tip != std::string::npos);
    const std::size_t one = model.find('1', model.find("\"translation\"", tip));
    REQUIRE(one != std::string::npos);
    model.replace(one, 1, "3");
    model.insert(tip + 5, R"(,"children":[3])");
    const std::size_t meshes = model.find("\"meshes\"");
    REQUIRE(meshes != std::string::npos);
    model.insert(model.rfind(']', meshes), R"(,{"name":"hilt","translation":[0,1,0],"extras":{"socket":true}})");
    p.write("assets/rig.gltf", model);
    std::error_code ec;
    stdfs::last_write_time(p.dir / "assets/rig.gltf", stdfs::file_time_type::clock::now() + std::chrono::seconds(30), ec);
    e.step(90);
    // The running Animator keeps the skeleton it loaded (the one it draws): the socket is new, its bone is the drawn one.
    CHECK(off(e, "sword") < 1e-4f);
    REQUIRE(e.world().bone_frame(charm) != nullptr);
    CHECK(off(e, "charm") < 1e-4f);
    e.shutdown();
}

namespace {

// The state hash and where the sword is, after 40 steps with the camera `camera` units away.
std::pair<std::string, Vec3> run(const char* threads, float camera) {
    const Project p(R"({"id":"cam","components":{"Transform":{"position":[0,1,5]},"Camera":{}}},)" +
                    hero(R"("clip":"Bend","rateByDistance":true)",
                         held("sword", R"(,"Collider3D":{"size":[0.3,0.3,0.3],"isTrigger":true})") + "," +
                             held("charm", R"(,"ParticleEmitter":{})")));
    const char* old = std::getenv("FA_JOB_THREADS");
    const std::string kept = old ? old : "";
#ifdef _WIN32
    _putenv_s("FA_JOB_THREADS", threads);
#else
    setenv("FA_JOB_THREADS", threads, 1);
#endif
    std::pair<std::string, Vec3> out;
    {
        Engine e;
        p.start(e);
        e.world().set_world_position(e.world().find("cam"), {0, 1, camera});
        for (int i = 0; i < 40; ++i) e.step(1);
        out.second = e.world().world_position(e.world().find("sword"));
        e.world().set_world_position(e.world().find("cam"), {0, 1, 5});  // the camera itself is state
        auto r = e.commands().call("game.state_hash", Json::object());
        REQUIRE(r.ok);
        out.first = r.result["hash"].get<std::string>();
        e.shutdown();
    }
#ifdef _WIN32
    _putenv_s("FA_JOB_THREADS", kept.c_str());
#else
    if (old)
        setenv("FA_JOB_THREADS", kept.c_str(), 1);
    else
        unsetenv("FA_JOB_THREADS");
#endif
    return out;
}

}  // namespace

TEST_CASE("bone attachment engine: the same state with 0, 1 and 3 job threads, near the camera and far from it") {
    if (no_mesh3d()) return;
    const auto base = run("0", 5.0f);
    for (const char* threads : {"1", "3"}) CHECK(run(threads, 5.0f).first == base.first);
    const auto far = run("0", 4000.0f);
    CHECK(length(far.second - base.second) < 1e-5f);
    CHECK(far.first == base.first);
}
