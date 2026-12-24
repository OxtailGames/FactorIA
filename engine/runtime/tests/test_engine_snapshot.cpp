// Engine::capture / Engine::restore (fa/runtime/snapshot.h): a restored game goes on exactly as it did the first time.
#include <cstdint>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <random>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/audio/audio.h"
#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/physics/snapshot.h"
#include "fa/platform/speech.h"
#include "fa/render/renderer.h"
#include "fa_test_paths.h"
#include "script_arena_env.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components_world.h"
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
        "RigidBody3D":{},"Collider3D":{"shape":"sphere","radius":0.3,"noCollideGroup":"ragdoll:hero"}}},
    {"id":"chest","components":{"Transform":{},"BoneAttachment":{"bone":"Tip","offset":[0,0.5,0]},
        "RigidBody3D":{},"Collider3D":{"shape":"sphere","radius":0.3,"noCollideGroup":"ragdoll:hero"}}}]},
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
    ScriptArenaOn arena;
    RewindProject project;
    Engine e;
    explicit Game(const std::string& jobThreads = "", const std::function<void(const RewindProject&)>& edit = {}) {
        if (edit) edit(project);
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

// ---- the ring and the commands (play.*, game.snapshot / restore / rewind) ----------------------------------------------

namespace {

std::function<void(const RewindProject&)> with_runtime(const char* runtime, const char* script = kScript) {
    return [runtime, script](const RewindProject& p) {
        Json j = Json::parse(kProject);
        j["runtime"] = Json::parse(runtime);
        p.write("factoria.json", j.dump());
        p.write("game.js", script);
    };
}

Json call_ok(Engine& e, const char* command, const Json& args = Json::object()) {
    const CommandResult r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, command << " " << args.dump() << ": " << r.error.dump());
    return r.result;
}

std::string refused(Engine& e, const char* command, const Json& args) {
    const CommandResult r = e.commands().call(command, args);
    REQUIRE_MESSAGE(!r.ok, command << " " << args.dump() << " was not refused: " << r.result.dump());
    return r.error.dump();
}

std::string evaluated(Engine& e, const char* expr) {
    const auto r = e.scripts().eval(expr);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value().dump();
}

// Plays `frames` frames, then goes back to random steps (a fixed seed), each earlier than the one before, and after each
// plays the same frames again.
void rewind_at_random(bool uneven) {
    Game g("", with_runtime(R"({"rewind": {"seconds": 30, "every": 30}})"));
    Engine& e = g.e;
    constexpr int kFrames = 400;
    std::map<std::uint64_t, std::pair<int, State>> after;  // step -> the first frame that ended there
    for (int i = 0; i < kFrames; ++i) {
        run_frame(e, i, uneven);
        after.try_emplace(e.fixed_step_index(), i, state_of(e));
    }
    std::mt19937 random(12345);
    std::uint64_t newest = e.fixed_step_index();
    for (int n = 0; n < 6; ++n) {
        std::uint64_t target = newest > 40 ? newest - 1 - random() % 40 : 1;
        while (!after.count(target) || (after[target].first + 1) % 40 == 7 ||
               ((after[target].first + 1) % 40 > 7 && (after[target].first + 1) % 40 <= 12))
            --target;  // (not where the jump key is held: the devices stay as they are now)
        const auto& [frame, state] = after[target];
        CAPTURE(n);
        CAPTURE(target);
        const Json back = call_ok(e, "play.restore", Json::object({{"step", target}}));
        CHECK(back["step"] == target);
        REQUIRE(e.fixed_step_index() == target);
        // The one thing a rewind adds to the game: the "restored" event, until the next frame hands it to the scripts.
        CHECK(std::erase_if(e.world().events().game, [](const GameEvent& ev) { return ev.name == "app.restored"; }) ==
              1);
        CHECK(state_of(e).world == state.world);
        CHECK(state_of(e).physics == state.physics);
        CHECK(state_of(e).crowd == state.crowd);
        // The game goes on from there as it did.
        for (int i = frame + 1; i < frame + 25; ++i) {
            run_frame(e, i, uneven);
            const auto at = after.find(e.fixed_step_index());
            if (at == after.end() || at->second.first != i) continue;
            REQUIRE(state_of(e).world == at->second.second.world);
            REQUIRE(state_of(e).physics == at->second.second.physics);
        }
        newest = target;
    }
}

const char* kMarkScript = R"JS(
import { Behaviour, game } from "factoria";
export default class Game extends Behaviour {
    static keepOnRestore = ["rewindsLeft"];
    onStart() {
        this.rewindsLeft = 3; this.count = 0; this.events = 0;
        game.on("restored", () => this.events++);
    }
    onFixedUpdate() {
        this.count++;
        if (this.count === 20) game.snapshot("mark");
        if (this.count === 40 && this.rewindsLeft > 0) { this.rewindsLeft--; game.restore("mark"); }
        this.entity.position = { x: this.count, y: this.rewindsLeft, z: this.events };
    }
}
)JS";

const char* kRewindScript = R"JS(
import { Behaviour, game } from "factoria";
export default class Game extends Behaviour {
    static keepOnRestore = ["rewindsLeft"];
    onStart() { this.rewindsLeft = 1; this.count = 0; }
    onFixedUpdate() {
        this.count++;
        if (this.count === 100 && this.rewindsLeft > 0) { this.rewindsLeft--; game.rewind(1); }
        this.entity.position = { x: this.count, y: this.rewindsLeft };
    }
}
)JS";

const char* kClockScript = R"JS(
import { Behaviour } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.steps = 0; this.log = []; this.every(0.11, () => this.log.push(this.steps)); }
    onFixedUpdate() { this.steps++; this.entity.position = { x: this.log.reduce((a, b) => a + b, 0), y: this.log.length }; }
}
)JS";

}  // namespace

TEST_CASE("rewind ring: any step it reaches is the game of that step") { rewind_at_random(false); }

TEST_CASE("rewind ring: with frames of 0 to 3 steps") { rewind_at_random(true); }

TEST_CASE("play.snapshot and play.restore by name, and what they refuse") {
    Game g;
    Engine& e = g.e;
    for (int i = 0; i < 90; ++i) run_frame(e, i, false);
    const Json shot = call_ok(e, "play.snapshot", {{"name", "before"}});
    CHECK(shot["step"] == 90);
    CHECK(shot["bytes"].get<std::size_t>() > 0);
    CHECK(shot["issues"].is_array());
    const Trace first = record(e, 90, 100, false);
    CHECK(call_ok(e, "play.restore", {{"name", "before"}})["step"] == 90);
    check_same(e, first, 90, false);

    CHECK(refused(e, "play.restore", {{"name", "befor"}}).find("before") != std::string::npos);
    CHECK(refused(e, "play.restore", Json::object()).find("exactly one") != std::string::npos);
    CHECK(refused(e, "play.restore", {{"name", "before"}, {"step", 3}}).find("exactly one") != std::string::npos);
    // No runtime.rewind: nothing is kept to go back to by time.
    CHECK(refused(e, "play.restore", {{"secondsAgo", 1}}).find("runtime") != std::string::npos);
    const Json list = call_ok(e, "play.snapshots");
    CHECK(list["snapshots"].size() == 1);
    CHECK(list["rewind"]["enabled"] == false);

    call_ok(e, "play.snapshot", {{"name", "other"}});
    CHECK(call_ok(e, "play.forget", {{"name", "other"}})["forgot"] == 1);
    CHECK(refused(e, "play.forget", Json::object()).find("/name") != std::string::npos);
    std::string err;
    REQUIRE_MESSAGE(e.load_scene("main.scene.json", &err), err);
    CHECK(refused(e, "play.restore", {{"name", "before"}}).find("scene change") != std::string::npos);
    CHECK(call_ok(e, "play.snapshots")["snapshots"].empty());
}

TEST_CASE("rewind ring: bounded by seconds and by memory") {
    {
        Game g("", with_runtime(R"({"rewind": {"seconds": 1, "every": 10}})"));
        Engine& e = g.e;
        for (int i = 0; i < 300; ++i) run_frame(e, i, false);
        const Json ring = call_ok(e, "play.snapshots")["rewind"];
        CHECK(ring["enabled"] == true);
        CHECK(ring["reachSeconds"].get<double>() >= 1.0);
        CHECK(ring["reachSeconds"].get<double>() <= 1.0 + 10.0 / 60.0 + 1e-3);
        CHECK(refused(e, "play.restore", {{"step", 100}}).find("oldest") != std::string::npos);
        CHECK(refused(e, "play.restore", {{"step", 301}}).find("not happened") != std::string::npos);
        const Json back = call_ok(e, "play.restore", {{"secondsAgo", 30}});
        CHECK(back["clamped"] == true);
        CHECK(back["step"].get<std::uint64_t>() == ring["oldestStep"].get<std::uint64_t>());
    }
    Game g("", with_runtime(R"({"rewind": {"seconds": 600, "every": 1, "memoryMB": 24}})"));
    Engine& e = g.e;
    for (int i = 0; i < 300; ++i) run_frame(e, i, false);
    const Json ring = call_ok(e, "play.snapshots")["rewind"];
    INFO(ring.dump());
    CHECK(ring["captures"].get<int>() >= 1);
    CHECK(ring["captures"].get<int>() < 300);
    if (ring["captures"].get<int>() > 1) CHECK(ring["bytes"].get<std::size_t>() <= 24u * 1024u * 1024u);
    std::string err;
    REQUIRE_MESSAGE(e.load_scene("main.scene.json", &err), err);
    CHECK(call_ok(e, "play.snapshots")["rewind"]["captures"] == 0);
}

TEST_CASE("rewind: game.snapshot, game.restore and keepOnRestore from a script") {
    Game g("", with_runtime("{}", kMarkScript));
    Engine& e = g.e;
    e.step(200);
    // Three times back from 40 to 20: the count lost 60, the number of rewinds left did not come back.
    CHECK(evaluated(e, "world.find('game').position.x") == "140");
    CHECK(evaluated(e, "world.find('game').position.y") == "0");
    CHECK(evaluated(e, "world.find('game').position.z") == "1");  // the last restore reached game.on("restored")
}

TEST_CASE("rewind: game.rewind from a script") {
    Game g("", with_runtime(R"({"rewind": {"seconds": 5}})", kRewindScript));
    Engine& e = g.e;
    e.step(200);
    CHECK(evaluated(e, "world.find('game').position.x") == "140");  // one second back, once
    CHECK(evaluated(e, "world.find('game').position.y") == "0");
}

TEST_CASE("runtime.scriptClock fixed: a timer fires at the same step whatever the frame rate") {
    std::vector<std::uint64_t> seen;
    for (const int stepsPerFrame : {1, 3}) {
        Game g("", with_runtime(R"({"scriptClock": "fixed"})", kClockScript));
        for (int i = 0; i < 120 / stepsPerFrame; ++i) g.e.frame(stepsPerFrame * kFixedDt + kFixedDt * 1e-3);
        REQUIRE(g.e.fixed_step_index() == 120);
        seen.push_back(world_full_hash(g.e.world()));
        CHECK(evaluated(g.e, "world.find('game').position.y > 10") == "true");
    }
    CHECK(seen[0] == seen[1]);
}

// ---- sounds, speech, commands, cameras and part of a frame ------------------------------------------------------------

namespace {

// A silent mono wave of one second.
std::string one_second_wave() {
    constexpr std::uint32_t kSamples = 44100;
    std::string b;
    const auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(static_cast<char>((v >> (8 * i)) & 0xff));
    };
    const auto u16 = [&](std::uint16_t v) {
        b.push_back(static_cast<char>(v & 0xff));
        b.push_back(static_cast<char>(v >> 8));
    };
    b += "RIFF";
    u32(36 + kSamples * 2);
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(44100);
    u32(88200);
    u16(2);
    u16(16);
    b += "data";
    u32(kSamples * 2);
    b.append(std::size_t(kSamples) * 2, '\0');
    return b;
}

std::function<void(const RewindProject&)> with_sound(const char* runtime, const char* script) {
    return [runtime, script](const RewindProject& p) {
        with_runtime(runtime, script)(p);
        p.write("tone.wav", one_second_wave());
    };
}

const char* kEndedScript = R"JS(
import { Behaviour, audio } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.count = 0; this.ended = 0; }
    onFixedUpdate() {
        if (++this.count === 5) audio.play("tone.wav", { onEnded: () => this.ended++ });
        this.entity.position = { x: this.ended, y: 0 };
    }
}
)JS";

const char* kAnswersScript = R"JS(
import { Behaviour, audio } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.count = 0; this.alive = 0; this.first = 0; this.second = 0; }
    onFixedUpdate() {
        if (++this.count === 5) this.first = audio.play("tone.wav");
        if (this.count === 33) this.second = audio.play("tone.wav");
        if (this.count > 5 && audio.setVoiceVolume(this.first, 1)) this.alive++;
        this.entity.position = { x: this.alive, y: this.second, z: audio.activeVoices().length };
    }
}
)JS";

const char* kLoopScript = R"JS(
import { Behaviour, audio } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.count = 0; }
    onFixedUpdate() { if (++this.count === 50) audio.play("tone.wav", { loop: true }); }
}
)JS";

// One loop gives way to another of the same clip; the second is stopped later, by its id.
const char* kCrossfadeScript = R"JS(
import { Behaviour, audio } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.count = 0; }
    onFixedUpdate() {
        ++this.count;
        if (this.count === 5) this.a = audio.play("tone.wav", { loop: true });
        if (this.count === 40) this.b = audio.play("tone.wav", { loop: true });
        if (this.count === 45) audio.stop(this.a);
        if (this.count === 70) audio.stop(this.b);
    }
}
)JS";

const char* kOutsideScript = R"JS(
import { Behaviour, fa, ui } from "factoria";
export default class Game extends Behaviour {
    onStart() { this.count = 0; }
    onFixedUpdate() {
        if (++this.count === 40) { ui.speak("hello"); fa.call("platform.state"); }
    }
}
)JS";

std::string position_of_game(Engine& e) {
    return evaluated(e, "const p = world.find('game').position; p.x + '/' + p.y + '/' + p.z");
}

}  // namespace

TEST_CASE("rewind: a sound that ends after the capture tells onEnded again, once") {
    {
        Game g("", with_sound("{}", kEndedScript));
        Engine& e = g.e;
        e.step(10);
        EngineSnapshot snap;
        capture_ok(e, snap);
        e.audio().advance_null_device(2.0);
        e.step(3);
        CHECK(evaluated(e, "world.find('game').position.x") == "1");
        restore_ok(e, snap);
        e.step(3);
        CHECK(evaluated(e, "world.find('game').position.x") == "1");
        e.step(60);
        CHECK(evaluated(e, "world.find('game').position.x") == "1");
    }
    // Through the ring: the replayed steps hear the end where it was heard, and nothing tells it a second time.
    Game g("", with_sound(R"({"rewind": {"seconds": 30, "every": 30}})", kEndedScript));
    Engine& e = g.e;
    e.step(10);
    e.audio().advance_null_device(2.0);
    e.step(30);
    CHECK(evaluated(e, "world.find('game').position.x") == "1");
    call_ok(e, "play.restore", {{"step", 20}});
    CHECK(evaluated(e, "world.find('game').position.x") == "1");
    e.audio().advance_null_device(2.0);
    e.step(10);
    CHECK(evaluated(e, "world.find('game').position.x") == "1");
}

TEST_CASE("rewind: replayed steps read the sound answers the first run read") {
    Game g("", with_sound(R"({"rewind": {"seconds": 30, "every": 30}})", kAnswersScript));
    Engine& e = g.e;
    e.step(35);
    const std::string first = position_of_game(e);
    e.step(5);
    e.audio().advance_null_device(2.0);  // both sounds end
    e.step(20);
    call_ok(e, "play.restore", {{"step", 35}});
    CHECK(position_of_game(e) == first);
}

TEST_CASE("rewind: a loop started after the key plays on without a cut") {
    Game g("", with_sound(R"({"rewind": {"seconds": 30, "every": 30}})", kLoopScript));
    Engine& e = g.e;
    e.step(80);
    const Json before = e.audio().active_voices();
    REQUIRE(before.size() == 1);
    call_ok(e, "play.restore", {{"step", 55}});
    const Json after = e.audio().active_voices();
    REQUIRE(after.size() == 1);
    CHECK(after[0]["id"] == before[0]["id"]);
}

TEST_CASE("rewind: refused while a network session runs, and nothing from before it is kept") {
    Game g("", with_runtime(R"({"rewind": {"seconds": 30, "every": 10}})"));
    Engine& e = g.e;
    e.step(30);
    call_ok(e, "play.snapshot", {{"name", "before"}});
    call_ok(e, "net.host", Json::object({{"port", 0}}));
    e.step(5);
    CHECK(refused(e, "play.snapshot", Json::object({{"name", "during"}})).find("net.leave") != std::string::npos);
    CHECK(refused(e, "play.restore", Json::object({{"name", "before"}})).find("net.leave") != std::string::npos);
    CHECK(refused(e, "play.restore", Json::object({{"step", 20}})).find("net.leave") != std::string::npos);
    CHECK(call_ok(e, "play.snapshots", Json::object())["rewind"]["captures"] == 0);
    call_ok(e, "net.leave", Json::object());
    e.step(5);
    refused(e, "play.restore", Json::object({{"step", 20}}));  // the ring began again after the session
    CHECK(call_ok(e, "play.restore", Json::object({{"name", "before"}}))["step"] == 30);
}

TEST_CASE("rewind: a loop of the capture does not take the voice of the one that replaced it") {
    Game g("", with_sound(R"({"rewind": {"seconds": 30, "every": 30}})", kCrossfadeScript));
    Engine& e = g.e;
    e.step(60);
    REQUIRE(e.audio().active_voices().size() == 1);
    call_ok(e, "play.restore", {{"step", 50}});
    CHECK(e.audio().active_voices().size() == 1);
    e.step(30);  // the script still holds the voice that plays
    CHECK(e.audio().active_voices().size() == 0);
}

TEST_CASE("engine snapshot: a loop started again keeps its place in space") {
    Game g("", with_sound("{}", kLoopScript));
    Engine& e = g.e;
    e.step(5);
    PlayParams params;
    params.loop = true;
    SpatialSound sound;
    sound.dopplerLevel = 1.0f;  // (a sound something follows: the others keep their volume and pan)
    const VoiceId voice = e.audio().play_at(e.world(), "tone.wav", params, {3, 1, 0}, sound);
    REQUIRE(voice != 0);
    EngineSnapshot snap;
    capture_ok(e, snap);
    e.audio().stop(voice);
    e.step(1);
    restore_ok(e, snap);
    AudioImage image;
    e.audio().capture(image);
    REQUIRE(image.loops.size() == 1);
    CHECK(image.loops[0].placed);
    CHECK(image.loops[0].position.x == 3.0f);
}

TEST_CASE("rewind: replayed steps say nothing and leave the game at nothing") {
    Game g("", with_sound(R"({"rewind": {"seconds": 30, "every": 30}})", kOutsideScript));
    Engine& e = g.e;
    int calls = 0;
    auto counter = std::make_shared<CommandInterceptor>();
    counter->wants = [&calls](std::string_view name) {
        if (name == "platform.state") ++calls;
        return false;
    };
    e.commands().set_interceptor(counter);
    e.step(50);
    CHECK(e.speech().spoken().size() == 1);
    CHECK(calls == 1);
    call_ok(e, "play.restore", {{"step", 45}});  // replays steps 31 to 45
    CHECK(e.speech().spoken().size() == 1);
    CHECK(calls == 1);
    e.commands().set_interceptor(nullptr);
}

TEST_CASE("engine snapshot: queries see the cameras of the restored world before anything is drawn") {
    Game g;
    Engine& e = g.e;
    e.step(10);
    REQUIRE(e.renderer() != nullptr);
    const Vec3 before = e.renderer()->screen_to_world({40, 30}, 10.0f);
    EngineSnapshot snap;
    capture_ok(e, snap);
    CHECK(evaluated(e, "world.find('cam').position = [7, 5, 20]; true") == "true");
    e.step(2);
    CHECK(e.renderer()->screen_to_world({40, 30}, 10.0f).x != doctest::Approx(before.x));
    restore_ok(e, snap);
    const Vec3 after = e.renderer()->screen_to_world({40, 30}, 10.0f);
    CHECK(after.x == doctest::Approx(before.x));
    CHECK(after.y == doctest::Approx(before.y));
    CHECK(after.z == doctest::Approx(before.z));
}

TEST_CASE("play.snapshot: a refused capture keeps the snapshot that had the name") {
    Game g;
    Engine& e = g.e;
    e.step(30);
    call_ok(e, "play.snapshot", {{"name", "before"}});
    const Entity streamed = e.world().create("streamed");
    e.world().add<StreamedWorld>(streamed);
    CHECK(refused(e, "play.snapshot", {{"name", "before"}}).find("StreamedWorld") != std::string::npos);
    e.world().get<StreamedWorld>(streamed)->enabled = false;
    CHECK(call_ok(e, "play.restore", {{"name", "before"}})["step"] == 30);
}

TEST_CASE("rewind ring: part of a frame that a rewind stopped in is replayed by the next one") {
    Game g("", with_runtime(R"({"rewind": {"seconds": 30, "every": 30}})"));
    Engine& e = g.e;
    const auto frame = [&e] { e.frame(3 * kFixedDt + kFixedDt * 1e-3); };
    const auto rewind = [&e](std::uint64_t step) {
        call_ok(e, "play.restore", Json::object({{"step", step}}));
        std::erase_if(e.world().events().game, [](const GameEvent& ev) { return ev.name == "app.restored"; });
        REQUIRE(e.fixed_step_index() == step);
    };
    std::map<std::uint64_t, State> seen;
    for (int i = 0; i < 60; ++i) {
        frame();
        seen[e.fixed_step_index()] = state_of(e);
    }
    REQUIRE(seen.count(96) == 1);
    rewind(100);  // one step into the frame that ran steps 100 to 102
    const State middle = state_of(e);
    for (int i = 0; i < 4; ++i) {
        frame();
        seen[e.fixed_step_index()] = state_of(e);
    }
    REQUIRE(e.fixed_step_index() == 112);
    rewind(106);
    CHECK(state_of(e).world == seen[106].world);
    CHECK(state_of(e).physics == seen[106].physics);
    rewind(100);
    CHECK(state_of(e).world == middle.world);
    CHECK(state_of(e).physics == middle.physics);
    rewind(96);
    CHECK(state_of(e).world == seen[96].world);
    CHECK(state_of(e).physics == seen[96].physics);

    // With no new capture after the rewind (a StreamedWorld refuses it), the next one replays that part of a frame.
    rewind(95);
    rewind(92);
    for (int i = 0; i < 10; ++i) frame();  // 122
    rewind(100);
    const Entity cam = e.world().find("cam");
    e.world().add<StreamedWorld>(cam);
    frame();  // 103
    const std::uint64_t physics = state_of(e).physics;
    const std::string position = position_of_game(e);
    frame();  // 106
    e.world().remove<StreamedWorld>(cam);
    rewind(103);
    CHECK(state_of(e).physics == physics);
    CHECK(position_of_game(e) == position);
}

// ---- What a host (the editor's time bar) does ------------------------------------------------------------------------

namespace {

// Asks the game's own questions about the past in the middle of a step: what it is told must be what an exported game is.
const char* kAsking = R"JS(
import { Behaviour, fa, game, rng } from "factoria";
export default class Asking extends Behaviour {
    onStart() { this.steps = 0; this.answer = 0; }
    onFixedUpdate() {
        this.steps++;
        if (this.steps === 70) {
            try { game.rewind(0.5); this.answer = 1; } catch (e) { this.answer = 2; }
            if (fa.call("play.snapshots", {}).rewind.enabled) this.answer += 10;
        }
        this.entity.position = { x: this.steps * 0.01, y: rng.range(0, 1), z: this.answer };
    }
}
)JS";

ProjectSettings::RewindSettings host_ring(double seconds = 30.0) {
    ProjectSettings::RewindSettings s;
    s.present = true;
    s.seconds = seconds;
    return s;
}

// The restored event a scrub leaves for the next frame is not part of what the steps made.
void drop_restored_events(Engine& e) {
    std::erase_if(e.world().events().game, [](const GameEvent& ev) { return ev.name == "app.restored"; });
}

}  // namespace

TEST_CASE("rewind: a host's ring changes nothing of the game, and the game does not see it") {
    const auto edit = [](const RewindProject& p) { p.write("game.js", kAsking); };
    Game plain("", edit);
    Game hosted("", edit);
    hosted.e.set_host_rewind(host_ring());
    for (int i = 0; i < 200; ++i) {
        run_frame(plain.e, i, true);
        run_frame(hosted.e, i, true);
        // World and crowd: two engines of one process give their physics bodies different handles, which its hash holds.
        const State a = state_of(plain.e), b = state_of(hosted.e);
        WorldSnapshot wa, wb;
        capture(plain.e.world(), wa);
        capture(hosted.e.world(), wb);
        REQUIRE_MESSAGE((a.world == b.world && a.crowd == b.crowd), "frame " << i << ": world '"
                                                                             << first_difference(wa, wb) << "', crowd "
                                                                             << a.crowd << " / " << b.crowd);
    }
    CHECK(position_of_game(hosted.e) == position_of_game(plain.e));
    CHECK(plain.e.rewind_status()["rewind"]["enabled"] == false);
    const Json ring = hosted.e.rewind_status()["rewind"];
    CHECK(ring["enabled"] == true);
    CHECK(ring["captures"].get<int>() > 5);
    CHECK(ring["bytes"].get<std::uint64_t>() > 0);
    // Turned off: what it held goes with it.
    hosted.e.set_host_rewind(std::nullopt);
    CHECK(hosted.e.rewind_status()["rewind"]["enabled"] == false);
    CHECK(refused(hosted.e, "play.restore", Json::object({{"secondsAgo", 1}})).find("rewind is off") !=
          std::string::npos);
    hosted.e.set_host_rewind(host_ring());
    CHECK_FALSE(hosted.e.rewind_status()["rewind"].contains("oldestStep"));
}

TEST_CASE("rewind: a host that sets its ring every frame is told once that the ring is full") {
    const auto edit = [](const RewindProject& p) { p.write("game.js", kAsking); };
    Game g("", edit);
    ProjectSettings::RewindSettings small = host_ring();
    small.memoryMB = 8;
    const std::uint64_t from = log_last_seq();
    for (int i = 0; i < 400; ++i) {
        g.e.set_host_rewind(small);
        run_frame(g.e, i, true);
    }
    int told = 0;
    for (const LogEntry& entry : recent_logs(2000))
        if (entry.seq > from && entry.message.find("the kept past is full") != std::string::npos) ++told;
    CHECK(told == 1);
}

TEST_CASE("rewind: keepLater goes back and forth, and the game goes on from the step looked at") {
    Game g;
    Engine& e = g.e;
    e.set_host_rewind(host_ring());
    // The state right after the frame that reached each step: where a restore to that step stops (a later frame with no
    // step still moves timers on).
    std::map<std::uint64_t, State> seen;
    State mark;
    std::uint64_t markStep = 0;
    for (int i = 0; i < 100; ++i) {
        run_frame(e, i, true);
        seen.emplace(e.fixed_step_index(), state_of(e));
        if (i == 70) {
            call_ok(e, "play.snapshot", Json::object({{"name", "spot"}}));
            mark = state_of(e);
            markStep = e.fixed_step_index();
        }
    }
    const std::uint64_t end = e.fixed_step_index();
    // An edit made while the game stands still is part of where it was.
    e.set_paused(true);
    call_ok(e, "scene.set_component",
            Json::object({{"id", "b0"}, {"component", "Transform"}, {"fields", {{"position", {1, 9, 1}}}}}));
    const State edited = state_of(e);
    CHECK(edited.world != seen[end].world);

    const auto look = [&e](std::uint64_t step) {
        const Json r = call_ok(e, "play.restore", Json::object({{"step", step}, {"keepLater", true}}));
        CHECK(r["step"] == step);
        drop_restored_events(e);
        REQUIRE(e.fixed_step_index() == step);
    };
    // Steps the uneven frames ended on: the recorded states.
    const std::uint64_t early = std::next(seen.begin(), 20)->first, mid = std::next(seen.begin(), 45)->first;
    look(mid);
    CHECK(state_of(e).world == seen[mid].world);
    CHECK(e.rewind_status()["rewind"]["latestStep"] == end);
    look(early);
    CHECK(state_of(e).world == seen[early].world);
    CHECK(state_of(e).physics == seen[early].physics);
    look(mid);  // forward again
    CHECK(state_of(e).world == seen[mid].world);
    CHECK(state_of(e).physics == seen[mid].physics);
    look(end);
    CHECK(state_of(e).world == edited.world);
    CHECK_FALSE(e.rewind_status()["rewind"].contains("latestStep"));
    CHECK(refused(e, "play.restore", Json::object({{"step", end + 1}, {"keepLater", true}})).find("not happened") !=
          std::string::npos);

    // A snapshot by name, looked at: what came after stays, as after a step.
    const auto look_at_spot = [&e] {
        call_ok(e, "play.restore", Json::object({{"name", "spot"}, {"keepLater", true}}));
        drop_restored_events(e);
    };
    look_at_spot();
    CHECK(state_of(e).world == mark.world);
    CHECK(e.fixed_step_index() == markStep);
    CHECK(e.rewind_status()["rewind"]["latestStep"] == end);
    look(early);
    CHECK(state_of(e).world == seen[early].world);
    look_at_spot();
    look(end);
    CHECK(state_of(e).world == edited.world);

    // The game runs again from the step looked at: what came after it is gone.
    look(mid);
    e.set_paused(false);
    e.step(1);
    CHECK(e.fixed_step_index() == mid + 1);
    CHECK_FALSE(e.rewind_status()["rewind"].contains("latestStep"));
    CHECK(refused(e, "play.restore", Json::object({{"step", end}})).find("not happened") != std::string::npos);
    call_ok(e, "play.restore", Json::object({{"step", early}}));
    drop_restored_events(e);
    CHECK(state_of(e).world == seen[early].world);

    // Going on from a snapshot looked at keeps none of the ring: it did not lead there.
    look_at_spot();
    e.step(1);
    CHECK(e.fixed_step_index() == markStep + 1);
    CHECK_FALSE(e.rewind_status()["rewind"].contains("latestStep"));
    CHECK(refused(e, "play.restore", Json::object({{"step", early}})).find("does not reach") != std::string::npos);
}

TEST_CASE("play.rename: another name for a snapshot, and what it refuses") {
    Game g;
    Engine& e = g.e;
    e.step(10);
    call_ok(e, "play.snapshot", Json::object({{"name", "one"}}));
    e.step(10);
    call_ok(e, "play.snapshot", Json::object({{"name", "two"}}));
    call_ok(e, "play.rename", Json::object({{"name", "one"}, {"to", "start"}}));
    CHECK(call_ok(e, "play.restore", Json::object({{"name", "start"}}))["step"] == 10);
    CHECK(refused(e, "play.rename", Json::object({{"name", "tow"}, {"to", "x"}})).find("two") != std::string::npos);
    CHECK(refused(e, "play.rename", Json::object({{"name", "two"}, {"to", "start"}})).find("already") !=
          std::string::npos);
    CHECK(refused(e, "play.restore", Json::object({{"name", "one"}})).find("no snapshot") != std::string::npos);
}

TEST_CASE("rewind: a hot reload drops what was kept of the old code, and says so") {
    Game g;
    Engine& e = g.e;
    e.set_host_rewind(host_ring());
    for (int i = 0; i < 40; ++i) run_frame(e, i, false);
    call_ok(e, "play.snapshot", Json::object({{"name", "spot"}}));
    for (int i = 40; i < 80; ++i) run_frame(e, i, false);
    const std::uint64_t end = e.fixed_step_index();
    CHECK_FALSE(e.rewind_status()["rewind"].contains("reloads"));

    // While the game is looked at in its past: the newest moment is of the old code too, so it goes on from what is shown.
    e.set_paused(true);
    call_ok(e, "play.restore", Json::object({{"step", end - 20}, {"keepLater", true}}));
    drop_restored_events(e);
    REQUIRE(e.rewind_status()["rewind"]["latestStep"] == end);
    const std::uint64_t from = log_last_seq();
    call_ok(e, "script.reload", Json::object({{"force", true}}));
    e.set_host_rewind(host_ring());  // as a host does between frames, paused or not
    int told = 0;
    for (const LogEntry& entry : recent_logs(2000))
        if (entry.seq > from && entry.message.find("goes on from the moment shown") != std::string::npos) ++told;
    CHECK(told == 1);
    const Json after = e.rewind_status();
    CHECK(after["rewind"]["reloads"] == 1);
    CHECK_FALSE(after["rewind"].contains("latestStep"));
    CHECK_FALSE(after["rewind"].contains("oldestStep"));
    CHECK(after["snapshots"].empty());
    CHECK(e.fixed_step_index() == end - 20);
    CHECK(refused(e, "play.restore", Json::object({{"name", "spot"}})).find("no snapshot") != std::string::npos);
    CHECK(refused(e, "play.restore", Json::object({{"step", end - 30}, {"keepLater", true}})).find("does not reach") !=
          std::string::npos);

    // The ring starts again with the new code.
    e.set_paused(false);
    for (int i = 0; i < 20; ++i) run_frame(e, i, false);
    call_ok(e, "play.restore", Json::object({{"step", end - 10}}));
    drop_restored_events(e);
    CHECK(e.fixed_step_index() == end - 10);

    // A reload found by the frame that follows it, with nothing looked at.
    call_ok(e, "script.reload", Json::object({{"force", true}}));
    run_frame(e, 0, false);
    CHECK(e.rewind_status()["rewind"]["reloads"] == 2);
}

TEST_CASE("rewind: a host that turns its ring off while looking back gets the newest moment back first") {
    Game g;
    Engine& e = g.e;
    e.set_host_rewind(host_ring());
    for (int i = 0; i < 60; ++i) run_frame(e, i, false);
    const std::uint64_t end = e.fixed_step_index();
    e.set_paused(true);
    call_ok(e, "scene.set_component",
            Json::object({{"id", "b0"}, {"component", "Transform"}, {"fields", {{"position", {1, 9, 1}}}}}));
    const State edited = state_of(e);
    const std::uint64_t ringBytes = e.rewind_status()["rewind"]["bytes"].get<std::uint64_t>();
    call_ok(e, "play.restore", Json::object({{"step", end - 30}, {"keepLater", true}}));
    drop_restored_events(e);
    // The game kept while looking back is not held against the ring's limit.
    CHECK(e.rewind_status()["rewind"]["bytes"].get<std::uint64_t>() == ringBytes);
    e.set_host_rewind(std::nullopt);
    drop_restored_events(e);
    CHECK(e.fixed_step_index() == end);
    CHECK(state_of(e).world == edited.world);
    CHECK_FALSE(e.rewind_status()["rewind"].contains("latestStep"));
}

TEST_CASE("rewind: a moment kept on a run of events the game left is told apart, and stays usable") {
    Game g;
    Engine& e = g.e;
    e.set_host_rewind(host_ring());
    const auto run = [&e](int frames) {
        for (int i = 0; i < frames; ++i) run_frame(e, i, false);
    };
    const auto other_runs = [&e] {
        std::vector<std::string> out;
        const Json status = e.rewind_status();
        for (const Json& s : status["snapshots"])
            if (s.value("otherRun", false)) out.push_back(s["name"]);
        return out;
    };
    const auto set_b0 = [&e](int y) {
        call_ok(e, "scene.set_component",
                Json::object({{"id", "b0"}, {"component", "Transform"}, {"fields", {{"position", {1, y, 1}}}}}));
    };
    run(20);
    call_ok(e, "play.snapshot", Json::object({{"name", "early"}}));
    run(30);
    call_ok(e, "play.snapshot", Json::object({{"name", "late"}}));
    const State late = state_of(e);
    const std::uint64_t lateStep = e.fixed_step_index();
    run(10);
    CHECK(other_runs().empty());

    // Back to before "late", changed, and on again: "late" never happened in this run.
    call_ok(e, "play.restore", Json::object({{"step", lateStep - 10}, {"keepLater", true}}));
    drop_restored_events(e);
    CHECK(other_runs().empty());  // only looked at so far
    set_b0(20);
    run(30);
    CHECK(other_runs() == std::vector<std::string>{"late"});
    const std::uint64_t end = e.fixed_step_index();
    REQUIRE(end > lateStep);
    call_ok(e, "play.restore", Json::object({{"step", lateStep}, {"keepLater", true}}));
    drop_restored_events(e);
    const State here = state_of(e);  // this run at the step "late" was kept on
    CHECK(here.world != late.world);

    // Looked at, then the bar dragged to its very step: this run's world comes back, not the one on screen.
    e.set_paused(true);
    call_ok(e, "play.restore", Json::object({{"name", "late"}, {"keepLater", true}}));
    drop_restored_events(e);
    CHECK(state_of(e).world == late.world);
    CHECK(e.rewind_status()["rewind"]["otherRun"] == true);
    call_ok(e, "play.restore", Json::object({{"step", lateStep}, {"keepLater", true}}));
    drop_restored_events(e);
    CHECK(state_of(e).world == here.world);
    CHECK_FALSE(e.rewind_status()["rewind"].contains("otherRun"));

    // Going on from "late": its run is the game's again, and what was kept after leaving it is of another.
    call_ok(e, "play.restore", Json::object({{"step", end}, {"keepLater", true}}));
    drop_restored_events(e);
    call_ok(e, "play.snapshot", Json::object({{"name", "newest"}}));
    call_ok(e, "play.restore", Json::object({{"name", "late"}, {"keepLater", true}}));
    drop_restored_events(e);
    e.set_paused(false);
    run(1);
    CHECK(other_runs() == std::vector<std::string>{"newest"});
}
