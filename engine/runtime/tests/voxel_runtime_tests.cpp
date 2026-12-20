// voxel.get_at, voxel.set_at, voxel.dig, voxel.fill_sphere and voxel.raycast, the `voxel` API of scripts, and the per-frame meshing
// of VoxelVolume (M107.3d2). The volume is made in C++ (70 x 40 x 36 cells of 0.1 m at the origin: 3 x 2 x 2 chunks, spanning
// 0..7 x 0..4 x 0..3.6 m), because an Engine without a render backend has no use for a document file.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <set>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/voxel_volume.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Voxel Test", "id": "com.example.voxeltest",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [ { "id": "cam", "components": { "Camera": {} } } ]
})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_voxel_runtime_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary) << kScene;
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

EngineConfig cfg(const TempProject& p, const std::string& jobThreads = {}) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.graphics = false;
    c.hotReload = false;
    c.jobThreads = jobThreads;
    return c;
}

// An entity "wall" with a solid VoxelVolume of palette index 3 (the cells of a box 70 x 40 x 36), at the origin.
Entity make_wall(Engine& e) {
    World& w = e.world();
    Entity wall = w.create("wall", "wall");
    w.add<Transform>(wall);
    VoxelVolume& v = w.add<VoxelVolume>(wall);
    REQUIRE(voxel_volume_create(v, {70, 40, 36}).ok());
    REQUIRE(voxel_volume_box(v, {0, 0, 0}, {69, 39, 35}, 3).ok());
    return wall;
}

Json call_ok(Engine& e, const char* name, const Json& args) {
    auto r = e.commands().call(name, args);
    REQUIRE_MESSAGE(r.ok, name << " " << args.dump() << ": " << r.error.dump());
    return r.result;
}

std::string error_of(Engine& e, const char* name, const Json& args) {
    auto r = e.commands().call(name, args);
    REQUIRE_MESSAGE(!r.ok, name << " " << args.dump() << " should fail");
    return r.error.dump();
}

Json eval_js(Engine& e, const std::string& code) {
    auto r = e.commands().call("script.eval", Json::object({{"code", code}}));
    REQUIRE_MESSAGE(r.ok, code << ": " << r.error.dump());
    return r.result["value"];
}

std::string state_hash(Engine& e) {
    auto r = e.commands().call("game.state_hash", Json::object());
    REQUIRE(r.ok);
    return r.result["hash"].get<std::string>();
}

std::vector<std::uint32_t> versions(Engine& e, Entity wall) {
    std::vector<std::uint32_t> out;
    for (const VoxelChunkMesh& c : voxel_volume_chunks(*e.world().get<VoxelVolume>(wall))) out.push_back(c.version);
    return out;
}

// FNV-1a over the bits of every chunk's mesh: what the renderer would draw, which the state hash does not see.
std::uint64_t mesh_hash(Engine& e, Entity wall) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](const void* data, std::size_t n) {
        const auto* b = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    };
    for (const VoxelChunkMesh& c : voxel_volume_chunks(*e.world().get<VoxelVolume>(wall))) {
        mix(&c.version, sizeof(c.version));
        if (!c.mesh) continue;
        mix(c.mesh->positions.data(), c.mesh->positions.size() * sizeof(c.mesh->positions[0]));
        mix(c.mesh->indices.data(), c.mesh->indices.size() * sizeof(c.mesh->indices[0]));
    }
    return h;
}

}  // namespace

TEST_CASE("voxel commands: get_at, set_at, dig and fill_sphere by world point and by cell") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    make_wall(e);

    for (const char* name : {"voxel.get_at", "voxel.set_at", "voxel.dig", "voxel.fill_sphere", "voxel.raycast"}) {
        const CommandInfo* info = e.commands().info(name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK(info->description.find("Example") != std::string::npos);
        CHECK(info->capabilitiesDeclared);
    }
    // The commands of the document editor (tools/authoring) are other names: this registry has none of them.
    CHECK_FALSE(e.commands().has("voxel.sphere"));

    // The cell (5, 5, 5) is the point (0.55, 0.55, 0.55).
    Json r = call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","position":[0.55,0.55,0.55]})"));
    CHECK(r["value"] == 3);
    CHECK(r["cell"] == Json::parse("[5,5,5]"));
    CHECK(r["inside"] == true);
    r = call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[69,39,35]})"));
    CHECK(r["value"] == 3);
    r = call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[70,0,0]})"));
    CHECK(r["value"] == 0);
    CHECK(r["inside"] == false);

    r = call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[1,1,1],"value":9})"));
    CHECK(r["changed"] == 1);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[1,1,1]})"))["value"] == 9);
    CHECK(call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[1,1,1],"value":9})"))["changed"] == 0);
    CHECK(call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[900,1,1],"value":9})"))["changed"] == 0);
    CHECK(call_ok(e, "voxel.set_at",
                  Json::parse(R"({"entity":"wall","position":[0.15,0.15,0.15],"value":0})"))["changed"] == 1);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[1,1,1]})"))["value"] == 0);

    // A sphere of 0.1 m is one cell of radius: the centre and its six neighbours (dx^2 + dy^2 + dz^2 <= 1).
    r = call_ok(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[2.05,2.05,2.05],"radius":0.1})"));
    CHECK(r["changed"] == 7);
    CHECK(r["cell"] == Json::parse("[20,20,20]"));
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[20,20,20]})"))["value"] == 0);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[21,20,20]})"))["value"] == 0);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[21,21,20]})"))["value"] == 3);
    r = call_ok(e, "voxel.fill_sphere",
                Json::parse(R"({"entity":"wall","position":[2.05,2.05,2.05],"radius":0.1,"value":8})"));
    CHECK(r["changed"] == 7);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[20,20,20]})"))["value"] == 8);

    // The entity's transform counts: moved by 10 m in x and scaled by 2, cell (5, 5, 5) is the point (10 + 2 * 0.55, 1.1, 1.1).
    Entity wall = e.world().find("wall");
    e.world().get<Transform>(wall)->position = {10, 0, 0};
    e.world().get<Transform>(wall)->scale = {2, 2, 2};
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","position":[11.1,1.1,1.1]})"))["cell"] ==
          Json::parse("[5,5,5]"));
}

TEST_CASE("voxel commands: arguments that are wrong say what to pass") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    make_wall(e);
    Entity plain = e.world().create("plain", "plain");
    (void)plain;

    auto has = [](const std::string& text, const char* what) { return text.find(what) != std::string::npos; };
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"plain","cell":[0,0,0]})")), "no VoxelVolume"));
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wal","cell":[0,0,0]})")), "wall"));  // did you mean
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wall"})")), "exactly one of"));
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[0,0,0],"position":[0,0,0]})")),
              "exactly one of"));
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[0.5,0,0]})")), "/cell/0"));
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[2000000000,0,0]})")), "/cell/0"));
    CHECK(has(error_of(e, "voxel.get_at", Json::parse(R"({"entity":"wall","position":[1,2]})")),
              "position"));  // the schema names it
    CHECK(has(error_of(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[0,0,0]})")), "value"));
    CHECK(has(error_of(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[0,0,0],"value":256})")), "/value"));
    CHECK(has(
        error_of(e, "voxel.fill_sphere", Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":1,"value":0})")),
        "value"));
    CHECK(has(error_of(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":-1})")), "/radius"));
    CHECK(has(error_of(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":100})")), "127"));
    CHECK(has(error_of(e, "voxel.raycast", Json::parse(R"({"entity":"wall","origin":[0,0,0],"direction":[0,0,0]})")),
              "/direction"));
    CHECK(has(error_of(e, "voxel.raycast",
                       Json::parse(R"({"entity":"wall","origin":[0,0,0],"direction":[0,1,0],"maxDistance":0})")),
              "/maxDistance"));
    // The range is checked on the radius as given: 127.3 cells (12.73 m of 0.1) is refused though it rounds to 127.
    CHECK(has(error_of(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":12.73})")), "127"));
    CHECK(has(error_of(e, "voxel.fill_sphere",
                       Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":12.73,"value":2})")),
              "127"));
    // The exact cap of voxel_volume_sphere_world: 127.5 cells is refused by the check that names the range, not by "128 cells".
    CHECK(has(error_of(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[1,1,1],"radius":12.75})")), "127"));
}

TEST_CASE("voxel commands: a volume with no cells is an error for get_at and raycast, as for set_at") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    Entity none = e.world().create("none", "none");
    e.world().add<Transform>(none);
    e.world().add<VoxelVolume>(none);
    Entity broken = e.world().create("broken", "broken");
    e.world().add<Transform>(broken);
    e.world().add<VoxelVolume>(broken).document = "assets/models/missing.voxel.json";
    for (const char* id : {"none", "broken"}) {
        const Json who = Json::object({{"entity", id}});
        Json get = who, ray = who, set = who;
        get["cell"] = Json::parse("[0,0,0]");
        set["cell"] = Json::parse("[0,0,0]");
        set["value"] = 1;
        ray["origin"] = Json::parse("[0,2,0]");
        ray["direction"] = Json::parse("[0,-1,0]");
        const std::string setErr = error_of(e, "voxel.set_at", set);
        CHECK_FALSE(setErr.empty());
        const std::string getErr = error_of(e, "voxel.get_at", get);
        CHECK(getErr.find(id) != std::string::npos);
        CHECK((getErr.find("no cells to read") != std::string::npos ||
               getErr.find("missing.voxel.json") != std::string::npos));
        const std::string rayErr = error_of(e, "voxel.raycast", ray);
        CHECK(rayErr.find("voxel.raycast") != std::string::npos);
        CHECK(rayErr.find("hint") != std::string::npos);
    }
    for (const char* name : {"voxel.get_at", "voxel.set_at", "voxel.dig", "voxel.fill_sphere", "voxel.raycast"}) {
        const std::string d = e.commands().info(name)->description;
        CHECK(d.find("*.voxel.json") != std::string::npos);
        CHECK(d.find("voxel.") != std::string::npos);
    }
}

TEST_CASE("voxel.raycast: hits the first filled cell with its face, the cell before it and the world point") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    make_wall(e);

    // Straight down on the top face (y = 4.0 m) of the cell column x 0.55, z 0.55.
    Json r = call_ok(e, "voxel.raycast",
                     Json::parse(R"({"entity":"wall","origin":[0.55,6,0.55],"direction":[0,-2,0],"maxDistance":10})"));
    REQUIRE(r["hit"] == true);
    CHECK(r["cell"] == Json::parse("[5,39,5]"));
    CHECK(r["before"] == Json::parse("[5,40,5]"));
    CHECK(r["value"] == 3);
    CHECK(r["distance"].get<double>() == doctest::Approx(2.0).epsilon(0.001));
    CHECK(r["point"][1].get<double>() == doctest::Approx(4.0).epsilon(0.001));
    CHECK(r["normal"][1].get<double>() == doctest::Approx(1.0).epsilon(0.001));

    CHECK(call_ok(
              e, "voxel.raycast",
              Json::parse(R"({"entity":"wall","origin":[0.55,6,0.55],"direction":[0,-1,0],"maxDistance":1})"))["hit"] ==
          false);
    CHECK(call_ok(e, "voxel.raycast",
                  Json::parse(R"({"entity":"wall","origin":[0.55,6,0.55],"direction":[0,1,0]})"))["hit"] == false);

    // A hole is seen through: the ray goes down the dug column to the floor of the hole.
    call_ok(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[0.55,3.95,0.55],"radius":0.1})"));
    r = call_ok(e, "voxel.raycast", Json::parse(R"({"entity":"wall","origin":[0.55,6,0.55],"direction":[0,-1,0]})"));
    REQUIRE(r["hit"] == true);
    CHECK(r["cell"][1].get<int>() < 39);
}

TEST_CASE("voxel volume: the engine meshes a volume in the fixed step, and a dig marks only the chunks it touches") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    Entity wall = make_wall(e);

    for (const VoxelChunkMesh& c : voxel_volume_chunks(*e.world().get<VoxelVolume>(wall)))
        CHECK(c.version == 0);  // nothing meshes before a step
    e.step(3);                  // the first step starts the jobs, the next one adopts them
    std::vector<std::uint32_t> built = versions(e, wall);
    REQUIRE(built.size() == 12);
    for (std::uint32_t v : built) CHECK(v > 0);

    e.step(3);  // nothing changed: nothing meshes again
    CHECK(versions(e, wall) == built);

    // Cell (5, 5, 5) is deep inside chunk 0: only that chunk changes.
    call_ok(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[0.55,0.55,0.55],"radius":0.2})"));
    e.step(1);  // the first step after the edit starts the meshing, only the next one adopts it
    CHECK(versions(e, wall) == built);
    e.step(1);
    std::vector<std::uint32_t> after = versions(e, wall);
    std::set<int> bumped;
    for (std::size_t i = 0; i < after.size(); ++i)
        if (after[i] != built[i]) bumped.insert(int(i));
    CHECK(bumped == std::set<int>{0});

    // A cell on the border between chunk 0 and 1 (x = 31 | 32) also marks the neighbour that reads it.
    built = after;
    call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[31,5,5],"value":0})"));
    e.step(3);
    after = versions(e, wall);
    bumped.clear();
    for (std::size_t i = 0; i < after.size(); ++i)
        if (after[i] != built[i]) bumped.insert(int(i));
    CHECK(bumped == std::set<int>{0, 1});
}

TEST_CASE("voxel volume: the editor's edit mode meshes an edit made by a command, once per frame") {
    TempProject p;
    Engine e;
    std::string err;
    EngineConfig c = cfg(p);
    c.editorMode = true;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    Entity wall = make_wall(e);
    e.step(3);
    const std::vector<std::uint32_t> built = versions(e, wall);
    e.set_paused(true);
    call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[5,5,5],"value":0})"));
    for (int i = 0; i < 3; ++i) e.frame(1.0 / 60.0);  // no fixed step runs: the frame itself updates the volume
    const std::vector<std::uint32_t> after = versions(e, wall);
    std::set<int> bumped;
    for (std::size_t i = 0; i < after.size(); ++i)
        if (after[i] != built[i]) bumped.insert(int(i));
    CHECK(bumped == std::set<int>{0});
}

TEST_CASE(
    "voxel volume: a game paused with game.pause meshes an edit at the next step, however many frames are drawn") {
    // The chunk versions after the step that follows a dig made while paused: the same with no frame drawn and with ten.
    auto run = [](int frames) {
        TempProject p;
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        Entity wall = make_wall(e);
        e.step(3);
        const std::vector<std::uint32_t> built = versions(e, wall);
        call_ok(e, "game.pause", Json::object());
        call_ok(e, "voxel.set_at", Json::parse(R"({"entity":"wall","cell":[5,5,5],"value":0})"));
        for (int i = 0; i < frames; ++i) e.frame(1.0 / 60.0);
        CHECK(versions(e, wall) == built);  // the frames of a paused game mesh nothing
        e.step(1);
        return versions(e, wall);
    };
    CHECK(run(0) == run(10));
}

TEST_CASE("voxel volume: a scene saved after a dig and loaded again keeps the hole") {
    TempProject p;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        make_wall(e);
        call_ok(e, "voxel.dig", Json::parse(R"({"entity":"wall","position":[2.05,2.05,2.05],"radius":0.3})"));
        call_ok(e, "scene.save", Json::parse(R"({"path":"scenes/dug.scene.json"})"));
        e.shutdown();
    }
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    call_ok(e, "scene.load", Json::parse(R"({"path":"scenes/dug.scene.json"})"));
    e.step(1);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[20,20,20]})"))["value"] == 0);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[22,20,20]})"))["value"] == 0);
    CHECK(call_ok(e, "voxel.get_at", Json::parse(R"({"entity":"wall","cell":[30,20,20]})"))["value"] == 3);
    e.step(3);
    CHECK(voxel_volume_chunks(*e.world().get<VoxelVolume>(e.world().find("wall"))).size() == 12);
}

namespace {

// The same dig, fill and walk of a ray every step, with a number of job threads: the state hash and the meshes of every frame.
std::vector<std::string> run_voxel_game(const TempProject& p, const std::string& jobThreads) {
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p, jobThreads), nullptr, &err), err);
    Entity wall = make_wall(e);
    std::vector<std::string> out;
    for (int frame = 0; frame < 12; ++frame) {
        const double x = 0.5 + 0.5 * frame;
        call_ok(e, "voxel.dig",
                Json::object(
                    {{"entity", "wall"}, {"position", Json::array({x, 1.0 + 0.1 * frame, 1.0})}, {"radius", 0.4}}));
        if (frame % 3 == 0)
            call_ok(e, "voxel.fill_sphere",
                    Json::object(
                        {{"entity", "wall"}, {"position", Json::array({x, 1.0, 1.0})}, {"radius", 0.2}, {"value", 7}}));
        e.step(1);
        out.push_back(state_hash(e) + ":" + std::to_string(mesh_hash(e, wall)));
    }
    e.shutdown();
    return out;
}

}  // namespace

TEST_CASE("voxel volume: the same game gives the same state and the same meshes with 0, 1 and 8 job threads") {
    TempProject p;
    const std::vector<std::string> base = run_voxel_game(p, "0");
    REQUIRE(base.size() == 12);
    CHECK(base.front() != base.back());
    CHECK(run_voxel_game(p, "1") == base);
    CHECK(run_voxel_game(p, "8") == base);
    CHECK(run_voxel_game(p, "inline") == base);
}

TEST_CASE("voxel script API: dig a hole, raycast, and the state hash changes") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    make_wall(e);
    e.step(1);
    eval_js(e, "globalThis.wall = world.find('wall'); 0");

    const std::string before = state_hash(e);
    CHECK(eval_js(e, "voxel.getAt(wall, [0.55, 0.55, 0.55])").get<int>() == 3);
    CHECK(eval_js(e, "voxel.getAt(wall, { cell: [5, 5, 5] })").get<int>() == 3);
    CHECK(eval_js(e, "voxel.getAt('wall', vec3(0.55, 0.55, 0.55))").get<int>() == 3);

    const Json top = eval_js(e, "voxel.raycast(wall, [0.55, 6, 0.55], [0, -1, 0], 10)");
    REQUIRE(top.is_object());
    CHECK(top["cell"] == Json::parse("[5,39,5]"));
    CHECK(top["before"] == Json::parse("[5,40,5]"));
    CHECK(top["distance"].get<double>() == doctest::Approx(2.0).epsilon(0.001));
    CHECK(eval_js(e, "voxel.raycast(wall, [0.55, 6, 0.55], [0, 1, 0])").is_null());

    // Dig where the ray ended: a hole of 0.3 m radius.
    CHECK(eval_js(e, "voxel.dig(wall, [0.55, 3.95, 0.55], 0.3)").get<int>() > 20);
    CHECK(eval_js(e, "voxel.getAt(wall, [0.55, 3.95, 0.55])").get<int>() == 0);  // at once, before any step
    const Json deeper = eval_js(e, "voxel.raycast(wall, [0.55, 6, 0.55], [0, -1, 0], 10)");
    REQUIRE(deeper.is_object());
    CHECK(deeper["distance"].get<double>() > top["distance"].get<double>() + 0.2);
    CHECK(state_hash(e) != before);

    CHECK(eval_js(e, "voxel.setAt(wall, { cell: [0, 0, 0] }, 12)").get<int>() == 1);
    CHECK(eval_js(e, "voxel.getAt(wall, { cell: [0, 0, 0] })").get<int>() == 12);
    CHECK(eval_js(e, "voxel.fillSphere(wall, [0.55, 3.95, 0.55], 0.1, 5)").get<int>() ==
          6);  // the cell above is outside the volume

    // Mistakes throw with what to pass.
    auto thrown = [&](const std::string& code) {
        auto r = e.commands().call("script.eval", Json::object({{"code", code}}));
        REQUIRE_MESSAGE(!r.ok, code);
        return r.error.dump();
    };
    CHECK(thrown("voxel.dig(wall, [0, 0, 0], 'big')").find("radius") != std::string::npos);
    CHECK(thrown("voxel.setAt(wall, { cell: [0, 0, 0] }, 300)").find("0..255") != std::string::npos);
    CHECK(thrown("voxel.getAt(5, [0, 0, 0])").find("VoxelVolume") != std::string::npos);
    CHECK(thrown("voxel.getAt(wall, { cell: [0.5, 0, 0] })").find("whole numbers") != std::string::npos);
    CHECK(thrown("voxel.fillSphere(wall, [0, 0, 0], 1, 0)").find("1..255") != std::string::npos);

    // The meshes follow in the fixed step.
    e.step(3);
    CHECK(voxel_volume_chunks(*e.world().get<VoxelVolume>(e.world().find("wall"))).size() == 12);
}
