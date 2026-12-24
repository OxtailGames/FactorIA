// Vehicle benchmarks: one second (60 fixed steps) of 1, 20 and 100 city cars made by vehicle.create, driving abreast over a
// flat floor, and of 100 parked ones that have gone to sleep. The whole engine steps, without graphics: the drivetrain,
// the wheel casts, the 3D solver, the visual wheels and the events.
#include <cstdint>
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
#include "fa/scene/vehicle.h"
#include "fa/scene/world.h"

namespace fa::bench {

namespace {

constexpr int kVehicleSteps = 60;
constexpr int kSettleSteps = 60;  // a second of driving (or of standing, until they sleep) before the clock starts

struct VehicleHost {
    std::filesystem::path root;
    Engine engine;
    std::vector<std::string> names;
    std::string error;

    ~VehicleHost() {
        engine.shutdown();
        std::error_code ec;
        if (!root.empty()) std::filesystem::remove_all(root, ec);
    }

    bool run(const char* command, const Json& args, Json* result = nullptr) {
        if (!error.empty()) return false;
        const CommandResult r = engine.commands().call(command, args);
        if (!r.ok) error = std::string(command) + ": " + r.error.dump();
        if (r.ok && result) *result = r.result;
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

    // A project with a scene of `count` cars in rows of ten on a wide floor, saved as scenes/cars.scene.json.
    bool build(int count) {
        auto made = fs::make_temp_dir("fa_bench_vehicle");
        if (!made.ok()) {
            error = made.error().message;
            return false;
        }
        root = made.value();
        if (!write("factoria.json", R"({"format":"factoria.project/1","name":"Bench","id":"com.example.bench",)"
                                    R"("mainScene":"scenes/main.scene.json"})") ||
            !write("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})"))
            return false;
        authoring::install();
        EngineConfig cfg;
        cfg.projectDir = fs::path_to_utf8(root);
        cfg.headless = true;
        cfg.graphics = false;
        cfg.hotReload = false;
        if (!engine.init(cfg, nullptr, &error)) return false;
        run("scene.spawn",
            {{"name", "floor"},
             {"components", {{"Transform", {{"position", {0, -5, 0}}}}, {"Collider3D", {{"size", {600, 10, 600}}}}}}});
        for (int i = 0; i < count && error.empty(); ++i) {
            const float x = 6.0f * float(i % 10) - 27.0f, z = 10.0f * float(i / 10) - 45.0f;
            Json car;
            if (run("vehicle.create", {{"preset", "cityCar"}, {"position", {x, 0.0f, z}}, {"sounds", false}}, &car))
                names.push_back(car["entity"].get<std::string>());
        }
        run("scene.save", {{"path", "scenes/cars.scene.json"}});
        return error.empty();
    }

    // The saved cars again, pressing the throttle or left alone.
    void restart(bool parked) {
        fs::set_project_root(root);
        if (!engine.load_scene("scenes/cars.scene.json", &error)) return;
        World& w = engine.world();
        for (const std::string& name : names) {
            const Entity e = w.find_by_id(name);
            if (e.is_null() || parked) continue;
            if (Vehicle* v = w.get<Vehicle>(e)) v->throttle = 0.4f;
        }
        // A parked car needs a few seconds to settle on its springs and fall asleep.
        engine.step(parked ? 5 * kSettleSteps : kSettleSteps);
    }

    double steps() {
        engine.step(kVehicleSteps);
        double sum = 0.0;
        World& w = engine.world();
        w.each<Transform, Vehicle>(
            [&](Entity, Transform& t, Vehicle& v) { sum += t.position.x + 2.0 * t.position.z + 3.0 * v.speed; });
        return sum;
    }
};

Bench vehicles(int count, bool parked) {
    Bench b;
    b.name = std::format("vehicle.{}_{}", parked ? "parked" : "driving", count);
    b.summary = parked ? std::format("Engine::step x60: {} parked car(s) asleep on a floor", count)
                       : std::format("Engine::step x60: {} car(s) driving on a floor", count);
    b.make = [count, parked] {
        auto host = std::make_shared<VehicleHost>();
        Prepared p;
        if (host->build(count)) host->restart(parked);
        if (!host->error.empty()) {
            p.skip = "the vehicle scene could not be made: " + host->error;
            return p;
        }
        p.items = std::int64_t(count) * kVehicleSteps;
        p.unit = "car steps";
        p.prepare = [host, parked] { host->restart(parked); };
        p.run = [host] { return host->steps(); };
        return p;
    };
    return b;
}

}  // namespace

void add_vehicle_benches(std::vector<Bench>& out) {
    for (const int count : {1, 20, 100}) out.push_back(vehicles(count, false));
    out.push_back(vehicles(100, true));
}

}  // namespace fa::bench
