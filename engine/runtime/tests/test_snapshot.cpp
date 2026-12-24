// Engine::capture / Engine::restore (fa/runtime/snapshot.h): a restored game goes on exactly as it did the first time.
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/physics/snapshot.h"
#include "fa_test_paths.h"
#include "fa/runtime/engine.h"
#include "fa/scene/world_snapshot.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kFixedDt = 1.0 / 60.0;

const char* kProject = R"({"format":"factoria.project/1","name":"Rewind","id":"com.example.rewind",
    "mainScene":"main.scene.json","display":{"width":320,"height":180},"physics":{"fixedHz":60},
    "input":{"actions":{"jump":["Space"]}}})";

// Contacts, joints (3D and 2D), a ragdoll, a vehicle, particles, a crowd that navigates, a spline follower.
const char* kScene = R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,-9.81,0]},"entities":[
  {"id":"cam","components":{"Transform":{"position":[0,5,20]},"Camera":{}}},
  {"id":"sun","components":{"Transform":{"rotation":[-50,30,0]},"Light":{}}},
  {"id":"game","components":{"Transform":{},"Script":{"path":"game.js"}}},
  {"id":"ground","components":{"Transform":{"position":[0,-0.5,0]},"Collider3D":{"shape":"box","size":[60,1,60]}}},
  {"id":"b0","components":{"Transform":{"position":[-6,0.5,0]},"RigidBody3D":{},"Collider3D":{"size":[1,1,1]}}},
  {"id":"b1","components":{"Transform":{"position":[-5.8,1.6,0.1]},"RigidBody3D":{},"Collider3D":{"size":[1,1,1]}}},
  {"id":"b2","components":{"Transform":{"position":[-6.1,2.7,-0.2]},"RigidBody3D":{},"Collider3D":{"size":[1,1,1]}}},
  {"id":"bob","components":{"Transform":{"position":[-2,4,0]},"RigidBody3D":{},"Collider3D":{"size":[0.5,0.5,0.5]},
      "Joint3D":{"type":"hinge","anchor":[3,0,0],"axis":[0,0,1]}}},
  {"id":"floor2d","components":{"Transform":{"position":[0,-200,0]},"Collider2D":{"shape":"box","size":[2000,20]}}},
  {"id":"crate2d","components":{"Transform":{"position":[0,0,0],"rotation":[0,0,30]},"RigidBody2D":{},
      "Collider2D":{"shape":"box","size":[20,20]}}},
  {"id":"swing2d","components":{"Transform":{"position":[120,0,0]},"RigidBody2D":{},
      "Collider2D":{"shape":"box","size":[20,20]},"Joint2D":{"type":"revolute","anchor":[60,0]}}},
  {"id":"hero","components":{"Transform":{"position":[3,1,0]},"MeshRenderer":{"mesh":"models/hero.gltf"},
      "Animator":{},"Ragdoll":{"state":"ragdoll"}},"children":[
    {"id":"hips","components":{"Transform":{},"BoneAttachment":{"bone":"Root","offset":[0,0.5,0]},
        "RigidBody3D":{"type":"kinematic"},"Collider3D":{"shape":"sphere","radius":0.3,"noCollideGroup":"ragdoll:hero"}}},
    {"id":"chest","components":{"Transform":{},"BoneAttachment":{"bone":"Tip","offset":[0,0.5,0]},
        "RigidBody3D":{"type":"kinematic"},"Collider3D":{"shape":"sphere","radius":0.3,"noCollideGroup":"ragdoll:hero"}}}]},
  {"id":"car","components":{"Transform":{"position":[8,0,8]},"RigidBody3D":{"mass":900},
      "Collider3D":{"size":[1.8,0.8,4],"offset":[0,0.8,0]},"Vehicle":{"throttle":0.6,"steer":0.2}},"children":[
    {"id":"w0","components":{"Transform":{"position":[-0.9,0.35,-1.4]},"Wheel":{}}},
    {"id":"w1","components":{"Transform":{"position":[0.9,0.35,-1.4]},"Wheel":{}}},
    {"id":"w2","components":{"Transform":{"position":[-0.9,0.35,1.4]},"Wheel":{}}},
    {"id":"w3","components":{"Transform":{"position":[0.9,0.35,1.4]},"Wheel":{}}}]},
  {"id":"sparks","components":{"Transform":{"position":[0,3,0]},"ParticleEmitter":{"rate":30}}},
  {"id":"crowd","components":{"Transform":{},"MeshRenderer":{"mesh":"models/hero.gltf"},"Crowd":{"model":"models/hero.gltf","count":8,"goal":[10,0,-10],"clips":{"idle":"Bend","walk":"Slide"},
      "spawnArea":{"min":[-10,0,-10],"max":[-7,0,-7]},"bounds":{"min":[-15,0,-15],"max":[15,2,15]}}}},
  {"id":"path","components":{"Transform":{},"Spline":{"points":[{"position":[0,1,-5]},{"position":[5,1,-8]},{"position":[10,1,-5]},{"position":[15,1,-8]}]}}},
  {"id":"rider","components":{"Transform":{},"SplineFollower":{"spline":"path","speed":3}}}
]})";

const char* kScript = R"JS(
import { Behaviour, world, rng, input } from "factoria";
export default class Game extends Behaviour {
    onStart() {
        this.fired = 0; this.waited = 0; this.spawned = []; this.pos = { x: 0 }; this.jumps = 0; this.sum = 0;
        this.tween(this.pos, { x: 100 }, { duration: 1.3, ease: "quadInOut", repeat: Infinity, yoyo: true });
        this.every(0.23, () => this.fired++);
        this.chain();
    }
    async chain() {
        for (;;) {
            await this.wait(0.17);
            this.waited++;
            const e = world.spawn({ name: "drop" + this.waited, components: {
                Transform: { position: [rng.range(-4, 4), 6, rng.range(-4, 4)] },
                RigidBody3D: {}, Collider3D: { shape: "sphere", radius: 0.3 } } });
            this.spawned.push(e);
            if (this.spawned.length > 6) this.spawned.shift().destroy();
        }
    }
    onFixedUpdate(dt) {
        if (input.pressed("jump")) {
            this.jumps++;
            world.find("b0").get("RigidBody3D").velocity = [rng.range(-1, 1), 5, 0];
        }
        this.sum += dt * this.pos.x;
    }
    onUpdate() {
        this.entity.position = { x: this.fired + 0.01 * this.waited, y: this.pos.x, z: this.sum + this.jumps };
    }
}
)JS";

struct RewindProject {
    stdfs::path dir = fs::make_temp_dir("fa_rewind").value();
    RewindProject() {
        write("factoria.json", kProject);
        write("main.scene.json", kScene);
        write("game.js", kScript);
        const auto model = fs::read_text(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf");
        REQUIRE(model.ok());
        write("models/hero.gltf", model.value());
    }
    ~RewindProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const char* rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        REQUIRE(fs::write_text((dir / rel).generic_string(), text).ok());
    }
    EngineConfig config(const std::string& jobThreads) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        c.jobThreads = jobThreads;
        return c;
    }
};

struct Game {
    RewindProject project;
    Engine e;
    explicit Game(const std::string& jobThreads = "") {
        std::string err;
        REQUIRE_MESSAGE(e.init(project.config(jobThreads), nullptr, &err), err);
    }
    ~Game() { e.shutdown(); }
};

struct State {
    std::uint64_t world = 0, physics = 0;
    std::string crowd;  // what crowd.info says ("" without a Crowd)
};

State state_of(Engine& e) {
    std::string crowd;
    if (const auto r = e.commands().call("crowd.info", Json::object({{"entity", "crowd"}})); r.ok)
        crowd = r.result.dump();
    return {world_full_hash(e.world()), PhysicsSnapshotAccess::hash(e.physics()).total, crowd};
}

void capture_ok(Engine& e, EngineSnapshot& into) {
    const auto r = e.capture(into);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
}
void restore_ok(Engine& e, const EngineSnapshot& from) {
    const auto r = e.restore(from);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
}

// The input of frame `i`: the jump action goes down every 40 frames.
void feed(Engine& e, int i) {
    if (i % 40 == 7) e.input().on_key(Key::Space, true);
    if (i % 40 == 12) e.input().on_key(Key::Space, false);
}

// The fixed steps frame `i` runs: 1, or 0 to 3 for an uneven game.
int steps_of(int i, bool uneven) { return uneven ? (i * 7 + 3) % 4 : 1; }

void run_frame(Engine& e, int i, bool uneven) {
    feed(e, i);
    if (uneven)
        e.frame(steps_of(i, true) * kFixedDt + kFixedDt * 1e-3);
    else
        e.step(1);
}

struct Trace {
    std::vector<State> states;
    std::vector<WorldSnapshot> worlds;
    std::vector<PhysicsStateHash> physics;
};

Trace record(Engine& e, int from, int frames, bool uneven) {
    Trace t;
    for (int i = from; i < from + frames; ++i) {
        run_frame(e, i, uneven);
        t.states.push_back(state_of(e));
        t.worlds.emplace_back();
        capture(e.world(), t.worlds.back());
        t.physics.push_back(PhysicsSnapshotAccess::hash(e.physics()));
    }
    return t;
}

void check_same(Engine& e, const Trace& t, int from, bool uneven) {
    for (std::size_t n = 0; n < t.states.size(); ++n) {
        run_frame(e, from + static_cast<int>(n), uneven);
        const State now = state_of(e);
        CHECK(now.crowd == t.states[n].crowd);
        if (now.world == t.states[n].world && now.physics == t.states[n].physics) continue;
        WorldSnapshot world;
        capture(e.world(), world);
        FAIL("frame " << n << " after the restore differs: world '" << first_difference(t.worlds[n], world)
                      << "', physics '"
                      << PhysicsSnapshotAccess::first_difference(t.physics[n], PhysicsSnapshotAccess::hash(e.physics()))
                      << "'");
    }
}

void same_after_restore(Engine& e, bool uneven) {
    for (int i = 0; i < 90; ++i) run_frame(e, i, uneven);  // things in flight: contacts, timers, a wait()
    EngineSnapshot snap;
    capture_ok(e, snap);
    CHECK(snap.step() == e.fixed_step_index());
    CHECK(snap.bytes() > 0);
    const Trace first = record(e, 90, 300, uneven);
    CHECK(first.states.front().world != first.states.back().world);
    restore_ok(e, snap);
    CHECK(e.fixed_step_index() == snap.step());
    check_same(e, first, 90, uneven);
    // Once more: an image can be restored again.
    restore_ok(e, snap);
    check_same(e, first, 90, uneven);
}

}  // namespace

TEST_CASE("engine snapshot: 300 steps after a restore equal the 300 of the first time") {
    for (const char* threads : {"inline", "4"}) {
        CAPTURE(threads);
        Game g(threads);
        same_after_restore(g.e, false);
    }
}

TEST_CASE("engine snapshot: with frames of 0 to 3 steps") {
    Game g;
    same_after_restore(g.e, true);
}

TEST_CASE("engine snapshot: a hundred restores keep the memory flat, and what it refuses") {
    Game g;
    Engine& e = g.e;
    EngineSnapshot empty;
    CHECK(!e.restore(empty).ok());
    e.step(60);
    EngineSnapshot snap, again;
    capture_ok(e, snap);
    std::size_t size = 0;
    for (int i = 0; i < 100; ++i) {
        e.step(3);
        restore_ok(e, snap);
        capture_ok(e, again);
        if (i == 9) size = again.bytes();
    }
    CHECK(size > 0);
    CHECK(again.bytes() == size);

    // The image of a scene that is gone, and of another engine (last: a second engine takes over the project root).
    std::string err;
    REQUIRE_MESSAGE(e.load_scene("main.scene.json", &err), err);
    const auto r = e.restore(snap);
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("scene changed") != std::string::npos);
    Game other;
    CHECK(!other.e.restore(snap).ok());
}

TEST_CASE("engine snapshot: what the proof scene does is under way") {
    Game g;
    Engine& e = g.e;
    for (int i = 0; i < 200; ++i) run_frame(e, i, false);
    const auto read = [&](const char* expr) {
        const auto r = e.scripts().eval(expr);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        return r.value().dump();
    };
    INFO(read("const g = world.find('game'); "
              "JSON.stringify([g.position, world.find('car').position, world.find('rider').position, "
              "world.find('chest').position])"));
    CHECK(read("world.find('game').position.x > 10") == "true");  // timers fired and waits ended
    CHECK(read("world.find('game').position.z > 1") == "true");   // fixed steps and a jump
    CHECK(read("world.find('car').position.z !== 8") == "true");
    CHECK(read("world.find('rider').position.x !== 0") == "true");
    CHECK(read("world.find('chest').position.y < 1.4") == "true");  // the ragdoll fell
    CHECK(read("world.find('crate2d').position.y < -50") == "true");
    CHECK(state_of(e).crowd.find("\"agents\":8") != std::string::npos);
}
