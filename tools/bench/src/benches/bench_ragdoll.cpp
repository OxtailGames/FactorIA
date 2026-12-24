// Ragdoll benchmarks: one second (60 fixed steps) of 1, 20 and 50 ragdolls of a generated character, powered (every body
// physical, the joints' motors following an idle clip) and limp (falling onto the floor). The whole engine steps, without
// graphics: the animation, the muscles, the 3D solver and the pose the bodies give back to the skeleton.
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <string>
#include <system_error>
#include <vector>

#include "benches.h"
#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/math.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/tooling/asset_import.h"

namespace fa::bench {

namespace {

constexpr int kRagdollSteps = 60;

// Eight boxes in a T pose: rig.create makes the humanoid skeleton and skin, ragdoll.create the bodies and joints.
constexpr const char* kPersonModel = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";

struct RagdollHost {
    std::filesystem::path root;
    Engine engine;
    CommandRegistry assets;
    std::vector<std::string> names;  // the characters
    std::string error;

    ~RagdollHost() {
        engine.shutdown();
        std::error_code ec;
        if (!root.empty()) std::filesystem::remove_all(root, ec);
    }

    bool run(const char* command, const Json& args) {
        if (!error.empty()) return false;
        const CommandResult r = engine.commands().call(command, args);
        if (!r.ok) error = std::string(command) + ": " + r.error.dump();
        return r.ok;
    }

    // The asset commands (rig.create, anim3d.generate) are the command line's: a registry of their own.
    bool asset(const char* command, const Json& args) {
        if (!error.empty()) return false;
        const CommandResult r = assets.call(command, args);
        if (!r.ok) error = std::string(command) + ": " + r.error.dump();
        return r.ok;
    }

    bool write(const char* rel, const char* text) {
        const std::filesystem::path p = root / fs::path_from_utf8(rel);
        std::error_code ec;
        std::filesystem::create_directories(p.parent_path(), ec);
        std::ofstream file(p, std::ios::binary);
        file << text;
        file.close();
        if (!file) error = std::string("cannot write ") + rel;
        return error.empty();
    }

    // A project with one rig.create character, its idle clip, and a scene with a floor and `count` ragdolls of it in rows of
    // ten, two metres apart, saved as scenes/crowd.scene.json.
    bool build(int count) {
        auto made = fs::make_temp_dir("fa_bench_ragdoll");
        if (!made.ok()) {
            error = made.error().message;
            return false;
        }
        root = made.value();
        if (!write("factoria.json", R"({"format":"factoria.project/1","name":"Bench","id":"com.example.bench",)"
                                    R"("mainScene":"scenes/main.scene.json"})") ||
            !write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})") ||
            !write("assets/models/c.model.json", kPersonModel))
            return false;
        authoring::install();
        EngineConfig cfg;
        cfg.projectDir = fs::path_to_utf8(root);
        cfg.headless = true;
        cfg.graphics = false;
        cfg.hotReload = false;
        if (!engine.init(cfg, nullptr, &error)) return false;
        register_asset_commands(assets, cfg.projectDir);
        asset(
            "rig.create",
            {{"path", "assets/models/c.rig.json"}, {"model", "assets/models/c.model.json"}, {"template", "humanoid"}});
        asset("anim3d.generate",
              {{"rig", "assets/models/c.rig.json"}, {"kind", "idle"}, {"out", "assets/anim/idle.anim.json"}});
        run("scene.spawn",
            {{"name", "floor"},
             {"components", {{"Transform", {{"position", {0, -5, 0}}}}, {"Collider3D", {{"size", {60, 10, 60}}}}}}});
        for (int i = 0; i < count && error.empty(); ++i) {
            const std::string name = std::format("d{}", i);
            const float x = 2.0f * float(i % 10) - 9.0f, z = 2.0f * float(i / 10) - 4.0f;
            run("scene.spawn", {{"name", name},
                                {"components",
                                 {{"Transform", {{"position", {x, 0.0f, z}}}},
                                  {"Animator",
                                   {{"model", "assets/models/c.rig.glb"},
                                    {"clips", {{"idle", "assets/anim/idle.anim.json"}}},
                                    {"clip", "idle"}}}}}});
            run("ragdoll.create", {{"entity", name}});
            names.push_back(name);
        }
        run("scene.save", {{"path", "scenes/crowd.scene.json"}});
        return error.empty();
    }

    // The saved crowd again, powered or limp, with its bodies made.
    void restart(bool limp) {
        fs::set_project_root(root);
        if (!engine.load_scene("scenes/crowd.scene.json", &error)) return;
        World& w = engine.world();
        for (const std::string& name : names) {
            const Entity e = w.find(name);
            if (e.is_null()) continue;
            if (limp) continue;
            if (Ragdoll* r = w.get<Ragdoll>(e)) {
                r->physicalFrom = Json::array({"root"});
                r->power = 1.0f;
                r->balance = 1.0f;
            }
        }
        engine.step(2);
        if (limp)
            for (const std::string& name : names)
                run("ragdoll.activate", {{"entity", name}, {"impulse", {0, 0, -40}}, {"bone", "head"}});
    }

    double steps() {
        engine.step(kRagdollSteps);
        double sum = 0.0;
        World& w = engine.world();
        w.each<Transform, RigidBody3D>(
            [&](Entity, Transform& t, RigidBody3D&) { sum += t.position.x + 2.0 * t.position.y + 3.0 * t.position.z; });
        return sum;
    }

    std::int64_t bodies() {
        std::int64_t n = 0;
        engine.world().each<RigidBody3D>([&](Entity, RigidBody3D&) { ++n; });
        return n;
    }
};

Bench ragdolls(int count, bool limp) {
    Bench b;
    b.name = std::format("ragdoll.{}_{}", limp ? "limp" : "powered", count);
    b.summary =
        limp ? std::format("Engine::step x60: {} limp ragdoll(s) falling onto a floor", count)
             : std::format("Engine::step x60: {} powered ragdoll(s) holding an idle clip, every body physical", count);
    b.make = [count, limp] {
        auto host = std::make_shared<RagdollHost>();
        Prepared p;
        if (host->build(count)) host->restart(limp);
        if (!host->error.empty()) {
            p.skip = "the ragdoll scene could not be made: " + host->error;
            return p;
        }
        p.items = host->bodies() * kRagdollSteps;
        p.unit = "body steps";
        p.prepare = [host, limp] { host->restart(limp); };
        p.run = [host] { return host->steps(); };
        return p;
    };
    return b;
}

}  // namespace

void add_ragdoll_benches(std::vector<Bench>& out) {
    for (const int count : {1, 20, 50}) out.push_back(ragdolls(count, false));
    for (const int count : {1, 20, 50}) out.push_back(ragdolls(count, true));
}

}  // namespace fa::bench
