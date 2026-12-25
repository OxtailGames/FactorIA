// The player's room in a game (M124, docs/XR_MIXED_REALITY.md, "The room"), with the simulated headset: entities under
// the origin, the events of scripts, physics and navigation on them, recordings and rewind, and what is seen.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <utility>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/platform/input.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/real_world.h"
#include "fa/scene/world.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;

// Keeps what the game heard of the room.
const char* kListener = R"JS(
import { Behaviour, game } from "factoria";
export default class Listener extends Behaviour {
    onStart() {
        globalThis.heard = [];
        const note = (what) => (p) =>
            globalThis.heard.push(what + " " + p.id + " " + p.label + (p.entity ? "" : " (no entity)"));
        game.on("roomAdded", note("added"));
        game.on("roomChanged", note("changed"));
        game.on("roomRemoved", note("removed"));
    }
}
)JS";

struct RoomGame {
    stdfs::path dir = fs::make_temp_dir("fa_xr_room_test").value();

    explicit RoomGame(const std::string& realRoom = "{}", const std::string& more = "",
                      const std::string& background = "scene", const std::string& project = "") {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Room","id":"com.example.room",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"physics":{"fixedHz":60},
              "xr":{"stereo":"auto","room":true})" +
                                 (project.empty() ? std::string() : "," + project) + "}");
        std::string scene = R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{"Transform":{},"XROrigin":{"background":")" +
                            background + R"("},"RealRoom":)" + realRoom + R"(},"children":[
              {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
            {"id":"listener","components":{"Transform":{},"Script":{"path":"listener.js"}}})";
        if (!more.empty()) scene += "," + more;
        put("main.scene.json", scene + "]}");
        put("listener.js", kListener);
    }
    ~RoomGame() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    RoomGame(const RoomGame&) = delete;
    RoomGame& operator=(const RoomGame&) = delete;
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(bool graphics = false) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = graphics;
        c.hotReload = false;
        c.memoryStorage = true;
        return c;
    }
};

#define ROOM_INIT(engine, game)                                                                                        \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(game.config(), nullptr, &err), err);                                               \
    } while (false)

Json call(Engine& e, const char* command, const Json& args = Json::object()) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

void frames(Engine& e, int count) {
    for (int i = 0; i < count; ++i) e.frame(kDt);
}

// The room, as `xr.simulate {room}` takes it, and two frames for the game to hear of it.
void report(Engine& e, const Json& value) {
    call(e, "xr.simulate", {{"position", {0, 1.6, 0}}, {"room", value}});
    frames(e, 2);
}

std::string heard(Engine& e) {
    const auto r = e.scripts().eval("globalThis.heard.splice(0).sort().join(', ')");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value().get<std::string>();
}

Entity piece(Engine& e, const char* id) {
    const World& world = e.world();
    for (Entity entity : world.entities_with<RealPiece>())
        if (!world.pending_destroy(entity) && world.get<RealPiece>(entity)->piece == id) return entity;
    return kNullEntity;
}

int pieces(Engine& e) {
    const World& world = e.world();
    int count = 0;
    for (Entity entity : world.entities_with<RealPiece>()) count += world.pending_destroy(entity) ? 0 : 1;
    return count;
}

template <class T>
T of(Engine& e, Entity entity) {
    const T* found = std::as_const(e.world()).get<T>(entity);
    REQUIRE(found);
    return *found;
}

Json table_at(float width, float z = -1.2f) {
    return Json{{"id", "table"}, {"label", "table"}, {"position", {0, 0.45, z}}, {"size", {width, 0.45, 0.6}}};
}

const char* kBall = R"({"id":"ball","components":{"Transform":{"position":[0,1.4,-1.2],"scale":[0.2,0.2,0.2]},
    "Collider3D":{"shape":"sphere","radius":0.5,"restitution":0.8},"RigidBody3D":{}}})";

}  // namespace

TEST_CASE("xr room: every piece is an entity under the origin, which no save holds") {
    RoomGame game;
    ROOM_INIT(e, game);
    frames(e, 2);
    CHECK(pieces(e) == 0);
    report(e, "livingRoom");
    CHECK(pieces(e) == 11);
    CHECK(heard(e).find("added table table,") != std::string::npos);

    const Entity table = piece(e, "table");
    REQUIRE(table != kNullEntity);
    CHECK(e.world().parent(table) == e.world().find("player"));
    CHECK(e.world().id_of(table) == "room-table");
    CHECK(std::as_const(e.world()).info(table).streamedProxy);
    const Vec3 at = e.world().world_position(table);
    CHECK(at.y == doctest::Approx(0.45));
    CHECK(at.z == doctest::Approx(-1.2));
    const Collider3D top = of<Collider3D>(e, table);
    CHECK(top.shape == ColliderShape3D::Box);
    CHECK(top.size.x == doctest::Approx(1.0));
    CHECK(top.size.y == doctest::Approx(0.05));  // a table is a thin top
    const RealSurface surface = of<RealSurface>(e, table);
    CHECK(surface.onlyInPassthrough);
    CHECK(surface.show == RealSurfaceShow::Shadows);
    CHECK(of<RealSurface>(e, piece(e, "wall-north")).show == RealSurfaceShow::Hole);
    CHECK(of<Collider3D>(e, piece(e, "sofa")).size.y == doctest::Approx(0.45));  // a seat fills what is below it
    CHECK(of<RealPiece>(e, table).label == "table");
    CHECK(of<RealPiece>(e, table).polygon.size() == 4);

    // A wall's collider is behind its face, which looks into the room.
    const Entity wall = piece(e, "wall-north");
    const Vec3 middle = e.world().world_matrix(wall).transform_point(of<Collider3D>(e, wall).offset);
    CHECK(middle.z < -2.5f);

    const Json info = call(e, "scene.save", {{"path", "saved.scene.json"}});
    const Result<std::string> saved = fs::read_text((game.dir / "saved.scene.json").generic_string());
    REQUIRE(saved.ok());
    CHECK(saved.value().find("RealPiece") == std::string::npos);
    CHECK(saved.value().find("room-table") == std::string::npos);
    CHECK(saved.value().find("RealRoom") != std::string::npos);

    const auto seen = e.scripts().eval(R"(import("factoria").then(({ game }) => { globalThis.game = game; }))");
    REQUIRE(seen.ok());
    const auto listed = e.scripts().eval(
        "game.xr.room().filter((p) => p.label === 'table').map((p) => p.id + ' ' + p.position.y.toFixed(2) + ' ' + "
        "p.entity.name)[0]");
    REQUIRE_MESSAGE(listed.ok(), (listed.ok() ? std::string() : listed.error().to_string()));
    CHECK(listed.value().get<std::string>() == "table 0.45 table");

    report(e, "none");
    CHECK(pieces(e) == 0);
    CHECK(heard(e).find("removed table table (no entity)") != std::string::npos);
}

TEST_CASE("xr room: a ball bounces on the simulated table") {
    RoomGame game("{}", kBall);
    ROOM_INIT(e, game);
    report(e, Json{{"pieces", Json::array({table_at(1.0f)})}});
    const Entity ball = e.world().find("ball");
    float lowest = 10, after = 0;
    for (int i = 0; i < 90; ++i) {
        e.step(1);
        const float y = e.world().world_position(ball).y;
        if (y < lowest) lowest = y, after = y;
        after = std::max(after, y);
    }
    CHECK(lowest == doctest::Approx(0.55).epsilon(0.1));  // the table's top and the ball's radius
    CHECK(after > lowest + 0.2f);                         // it came back up
}

TEST_CASE("xr room: a piece that changes keeps its entity, and one that goes takes it") {
    RoomGame game;
    ROOM_INIT(e, game);
    report(e, Json{{"pieces", Json::array({table_at(1.0f)})}});
    CHECK(heard(e) == "added table table");
    const Entity table = piece(e, "table");

    report(e, Json{{"set", Json::array({table_at(1.005f)})}});  // noise of tracking
    CHECK(heard(e) == "");
    CHECK(of<RealPiece>(e, table).version == 1);

    report(e, Json{{"set", Json::array({table_at(1.6f, -1.0f)})}});
    CHECK(heard(e) == "changed table table");
    CHECK(piece(e, "table") == table);
    CHECK(of<RealPiece>(e, table).version == 2);
    CHECK(of<Collider3D>(e, table).size.x == doctest::Approx(1.6));
    CHECK(e.world().world_position(table).z == doctest::Approx(-1.0));

    // The session is lost with the room loaded: it goes, and comes back with the headset.
    call(e, "xr.simulate", {{"state", "lost"}});
    frames(e, 2);
    CHECK(pieces(e) == 0);
    CHECK(heard(e) == "removed table table (no entity)");
    report(e, Json{{"pieces", Json::array({table_at(1.6f, -1.0f)})}});  // a new session: the headset says it again
    CHECK(pieces(e) == 1);
    CHECK(heard(e) == "added table table");

    report(e, Json{{"remove", Json::array({"table"})}});
    CHECK(pieces(e) == 0);
    const auto refused = e.commands().call("xr.simulate", {{"room", {{"remove", {"tabel"}}}}});
    CHECK_FALSE(refused.ok);
}

TEST_CASE("xr room: a label can have a prefab, and RealRoom says what the others get") {
    RoomGame game(R"({"prefabs":{"table":"table.prefab.json"},"colliders":false})");
    game.put("table.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"top","name":"MyTable",
        "components":{"Transform":{},"Tags":{"tags":["furniture"]}}}})");
    ROOM_INIT(e, game);
    report(e, "livingRoom");
    const Entity table = piece(e, "table");
    REQUIRE(table != kNullEntity);
    CHECK(e.world().info(table).name == "MyTable");
    CHECK(of<RealPiece>(e, table).made == "table.prefab.json");
    CHECK(e.world().world_position(table).y == doctest::Approx(0.45));
    CHECK_FALSE(std::as_const(e.world()).get<RealSurface>(table));
    const Entity floor = piece(e, "floor");
    CHECK_FALSE(std::as_const(e.world()).get<Collider3D>(floor));
    CHECK(of<RealPiece>(e, floor).made == "default+occluders");

    // RealRoom changed while the game runs: the entities are made again.
    call(e, "scene.set_component",
         {{"id", "player"}, {"component", "RealRoom"}, {"fields", {{"occluders", false}, {"colliders", true}}}});
    frames(e, 2);
    CHECK_FALSE(std::as_const(e.world()).get<RealSurface>(piece(e, "floor")));
    CHECK(std::as_const(e.world()).get<Collider3D>(piece(e, "floor")));
    call(e, "scene.set_component", {{"id", "player"}, {"component", "RealRoom"}, {"fields", {{"enabled", false}}}});
    frames(e, 2);
    CHECK(pieces(e) == 0);
}

TEST_CASE("xr room: a scanned mesh and an outline that is not a rectangle collide as they are") {
    RoomGame game("{}", kBall);
    ROOM_INIT(e, game);
    // A triangle of table top under the ball, and a sloped patch of scan.
    report(e,
           Json{{"pieces",
                 Json::array({{{"id", "corner"},
                               {"label", "table"},
                               {"position", {0, 0.45, -1.2}},
                               {"polygon", {{-0.6, -0.6}, {0.9, 0.0}, {-0.6, 0.6}}}},
                              {{"id", "scan"},
                               {"label", "mesh"},
                               {"position", {3, 0, 0}},
                               {"mesh", {{"vertices", {-1, 0, -1, -1, 0, 1, 1, 0.5, 0}}, {"indices", {0, 1, 2}}}}}})}});
    const Entity corner = piece(e, "corner"), scan = piece(e, "scan");
    CHECK(of<Collider3D>(e, corner).shape == ColliderShape3D::Mesh);
    CHECK(of<Collider3D>(e, scan).shape == ColliderShape3D::Mesh);
    CHECK(of<RealPiece>(e, scan).size.x == doctest::Approx(2.0));
    CHECK(of<RealPiece>(e, scan).polygon.empty());
    for (int i = 0; i < 120; ++i) e.step(1);
    CHECK(e.world().world_position(e.world().find("ball")).y > 0.5f);
}

TEST_CASE("xr room: navigation walks on the real floor") {
    RoomGame game(R"({"navigation":true})");
    ROOM_INIT(e, game);
    report(e, "hall");
    frames(e, 5);
    const Json path = call(e, "nav.find_path", {{"from", {-2, 0, 3}}, {"to", {2, 0, -3}}});
    CHECK(path.value("found", false));
    // The pieces hang from the XROrigin, and the NavMesh goes where they go.
    const float before = e.world().world_position(e.world().find("room-nav")).x;
    call(e, "scene.set_component",
         {{"id", "player"}, {"component", "Transform"}, {"fields", {{"position", {10, 0, 0}}}}});
    frames(e, 2);
    const float moved = e.world().world_position(e.world().find("room-nav")).x - before;
    CHECK(moved > 9.0f);
    CHECK(moved < 11.0f);
    report(e, "none");
    frames(e, 2);
    CHECK(e.world().find("room-nav") == kNullEntity);
}

TEST_CASE("xr room: a recording plays the room again with no headset, and a rewind puts that moment's back") {
    RoomGame game("{}", kBall, "scene", R"("runtime":{"rewind":{"seconds":30,"every":20}})");
    Json played;
    int count = 0;
    {
        ROOM_INIT(e, game);
        const std::uint64_t first = e.frame_index();
        e.start_input_recording();
        std::string at50;
        for (int i = 0; i < 120; ++i) {
            if (i == 10) call(e, "xr.simulate", {{"position", {0, 1.6, 0}}, {"room", "livingRoom"}});
            if (i == 60) call(e, "xr.simulate", {{"room", {{"set", Json::array({table_at(1.6f, -0.9f)})}}}});
            if (i == 80) call(e, "xr.simulate", {{"room", {{"remove", {"sofa"}}}}});
            e.frame(kDt);
        }
        count = static_cast<int>(e.frame_index() - first);
        played = call(e, "game.state_hash", {{"perEntity", true}});
        const Json recorded = e.stop_input_recording();
        game.put("input.json", recorded.dump());
        CHECK(pieces(e) == 10);
    }
    {
        ROOM_INIT(e, game);
        auto recorded = load_json_file((game.dir / "input.json").generic_string());
        REQUIRE(recorded.ok());
        const Json& entries = recorded.value().at("frames");
        const Json& timing = recorded.value().at("timing");
        std::vector<std::string> problems;
        for (int i = 0; i < count; ++i) {
            const std::string key = std::to_string(i);
            if (entries.contains(key)) e.apply_input_entry(entries.at(key), problems, i);
            e.frame(timing.at(static_cast<std::size_t>(i)).at(0).get<double>());
        }
        CHECK(problems.empty());
        CHECK(pieces(e) == 10);
        const Json replayed = call(e, "game.state_hash", {{"perEntity", true}});
        CHECK(replayed.dump() == played.dump());
    }
    {
        ROOM_INIT(e, game);
        report(e, "livingRoom");
        for (int i = 0; i < 50; ++i) e.step(1);
        const std::uint64_t step = e.fixed_step_index();
        const std::string before = call(e, "game.state_hash").at("hash").get<std::string>();
        report(e, Json{{"set", Json::array({table_at(1.6f, -0.9f)})}, {"remove", {"sofa"}}});
        for (int i = 0; i < 30; ++i) e.step(1);
        CHECK(pieces(e) == 10);
        CHECK(step % 20 != 0);  // not a kept picture: the steps up to it are played again
        call(e, "play.restore", {{"step", step}});
        CHECK(call(e, "game.state_hash").at("hash").get<std::string>() == before);
        CHECK(pieces(e) == 11);
        CHECK(of<Collider3D>(e, piece(e, "table")).size.x == doctest::Approx(1.0));
        // The mesh is the engine's own and no snapshot holds it: the steps played again made that moment's.
        const auto widest = [&e] {
            const auto* mesh = e.world().meshes().find(of<MeshRenderer>(e, piece(e, "table")).mesh);
            REQUIRE(mesh);
            float most = 0;
            for (std::size_t i = 0; i < mesh->data.positions.size(); i += 3)
                most = std::max(most, std::abs(mesh->data.positions[i]));
            return most;
        };
        CHECK(widest() == doctest::Approx(0.5));
        // The next step is live again: the headset's room of now.
        e.step(1);
        CHECK(pieces(e) == 10);
        CHECK(widest() == doctest::Approx(0.8));
    }
}

TEST_CASE("xr room: the table hides what is under it over the real world, and nothing of it shows in VR") {
    const std::string under =
        R"({"id":"under","components":{"Transform":{"position":[0,0.2,-1.2],"scale":[0.2,0.2,0.2]},
            "MeshRenderer":{"mesh":"cube","color":"#ff0000","unlit":true}}})";
    const auto shoot = [&](const std::string& background, bool withTable, Image& out) {
        RoomGame game("{}", under, background);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(game.config(true), nullptr, &err), err);
        if (!e.renderer()) {
            MESSAGE("no graphics on this machine: skipped");
            return false;
        }
        // Looking down at the table from above.
        call(e, "xr.simulate", {{"position", {0, 1.6, -0.4}}, {"rotation", {-55, 0, 0}}, {"size", {200, 200}}});
        if (withTable) call(e, "xr.simulate", {{"room", {{"pieces", Json::array({table_at(1.4f)})}}}});
        frames(e, 4);
        REQUIRE_MESSAGE(e.renderer()->capture_eye(0, out, &err), err);
        return true;
    };
    const auto red = [](const Image& image) {
        int count = 0;
        for (std::size_t i = 0; i + 3 < image.rgba.size(); i += 4)
            count += image.rgba[i] > 200 && image.rgba[i + 1] < 40 && image.rgba[i + 2] < 40 && image.rgba[i + 3] > 200;
        return count;
    };
    Image bare, over, vr, vrBare;
    if (!shoot("passthrough", false, bare)) return;
    REQUIRE(shoot("passthrough", true, over));
    CHECK(red(bare) > 100);
    CHECK(red(over) == 0);
    REQUIRE(shoot("scene", false, vrBare));
    REQUIRE(shoot("scene", true, vr));
    CHECK(red(vr) > 100);
    CHECK(vr.rgba == vrBare.rgba);
}
