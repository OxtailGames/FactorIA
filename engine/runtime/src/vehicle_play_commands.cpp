// vehicle.info and vehicle.set: what a game, a tool or an AI asks of a vehicle that is in the scene (docs/VEHICLES.md). The
// commands that make and retune vehicles write project content and live in tools/authoring.
#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/scene/vehicle.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double read_number(const Json& a, const char* key, double lo, double hi) {
    const Json& n = a.at(key);
    if (!n.is_number() || !std::isfinite(n.get<double>()))
        throw CommandError("invalid_argument", std::format("/{}: expected a number", key),
                           std::format("A number from {} to {}.", lo, hi));
    return std::clamp(n.get<double>(), lo, hi);
}

Entity need_vehicle(World& world, const Json& a) {
    const Entity e = need_entity(world, a, "entity");
    if (std::as_const(world).get<Vehicle>(e)) return e;
    std::vector<std::string> ids;
    world.each<Vehicle>([&](Entity v, Vehicle&) { ids.push_back(world.id_of(v)); });
    std::sort(ids.begin(), ids.end());
    std::string list;
    for (std::size_t i = 0; i < ids.size() && i < 8; ++i) list += (i ? ", " : "") + ids[i];
    throw CommandError("invalid_argument", std::format("/entity: '{}' has no Vehicle component", world.id_of(e)),
                       ids.empty() ? "The scene has no vehicle: vehicle.create makes one."
                                   : "The vehicles of the scene: " + list + ".");
}

// The wheel `key` names among those of the vehicle: two cars of one prefab have wheels of the same name.
Entity need_wheel(World& world, const Json& a, const char* key, Entity vehicle) {
    const World& read = world;
    if (a[key].is_string()) {
        const std::string wanted = a[key].get<std::string>();
        Entity named = kNullEntity;
        std::vector<Entity> open{vehicle};
        for (std::size_t i = 0; i < open.size(); ++i) {
            const Entity cur = open[i];
            if (read.get<Wheel>(cur)) {
                if (read.id_of(cur) == wanted) return cur;
                if (named.is_null() && read.info(cur).name == wanted) named = cur;
            }
            for (const Entity child : read.children(cur))
                if (!read.get<Vehicle>(child)) open.push_back(child);
        }
        if (!named.is_null()) return named;
    }
    const Entity other = need_entity(world, a, key);  // says so when there is no such entity at all
    throw CommandError("invalid_argument",
                       std::format("/{}: '{}' is not a wheel of '{}'", key, read.id_of(other), read.id_of(vehicle)),
                       "vehicle.info lists the wheels of a vehicle.");
}

}  // namespace

void register_vehicle_play_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"vehicle.info", "What a vehicle is doing and, when it does not move, why.",
         "For the vehicle on `entity`, or every vehicle of the scene without it: speed (m/s and km/h, negative "
         "backwards), "
         "rpm, gear, the inputs, whether it sleeps and each wheel (axle, whether it steers, drives and takes the "
         "handbrake, grounded, surface, load in N, slip); a boat has its propellers (power, thrust in N, immersion) "
         "and sails (boom angle, force) instead. `why` lists what keeps a still vehicle from moving (no "
         "throttle, "
         "neutral, handbrake, no driven wheel on the ground...). Ask it first when a vehicle does not move. Loads, "
         "compression and surfaces are those of the last fixed step. Example: vehicle.info {\"entity\": \"car\"}",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle. Default: every vehicle."}}})"),
         true, "physics"},
        [&I](const Json& a) {
            if (a.contains("entity") && !a["entity"].is_null())
                return I.vehicles.describe(I.world, I.physics, need_vehicle(I.world, a));
            std::vector<std::pair<std::string, Entity>> all;
            I.world.each<Vehicle>([&](Entity e, Vehicle&) { all.emplace_back(I.world.id_of(e), e); });
            std::sort(all.begin(), all.end(), [](const auto& l, const auto& r) { return l.first < r.first; });
            Json list = Json::array();
            for (const auto& [id, e] : all) list.push_back(I.vehicles.describe(I.world, I.physics, e));
            return Json{{"vehicles", std::move(list)}};
        });

    I.commands.add(
        {"vehicle.set", "Drive a vehicle from a tool or a script, or put it back on its wheels.",
         "Writes what the driver asks: throttle, brake, handbrake and clutch (0..1), steer (-1 left..1 right) and gear "
         "(an "
         "automatic: -1 reverse, 0 neutral, 1 drive; a manual: the gear). They stay until written again; an input that "
         "Vehicle.inputActions names is overwritten by the player's device every step (the reply lists those in "
         "`overridden`). `upright` puts it on its wheels, still, keeping its heading; `position` and `yaw` teleport it "
         "there, still. `wheel` with `enabled` takes a wheel off or puts it back. Example: vehicle.set "
         "{\"entity\": \"car\", \"throttle\": 1, \"steer\": -0.3}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle."},
               "throttle":{"type":"number","description":"0..1."},
               "brake":{"type":"number","description":"0..1."},
               "steer":{"type":"number","description":"-1 full left .. 1 full right."},
               "handbrake":{"type":"number","description":"0..1."},
               "clutch":{"type":"number","description":"Clutch pedal 0..1 (1 = pressed)."},
               "gear":{"type":"integer","description":"-1 reverse, 0 neutral, 1.. a gear (automatic: 1 = drive)."},
               "upright":{"type":"boolean","description":"Put it back on its wheels, still, where it is."},
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"Teleport here [x, y, z] (world), upright and still."},
               "yaw":{"type":"number","description":"Heading in degrees for upright or position."},
               "wheel":{"type":"string","description":"A wheel of the vehicle (id or name), with `enabled`."},
               "enabled":{"type":"boolean","description":"With `wheel`: false takes the wheel off."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            const Entity e = need_vehicle(I.world, a);
            const auto has = [&](const char* key) { return a.contains(key) && !a[key].is_null(); };
            // Read and check everything before anything changes.
            float values[5] = {};
            const char* keys[5] = {"throttle", "brake", "steer", "handbrake", "clutch"};
            for (int i = 0; i < 5; ++i)
                if (has(keys[i])) values[i] = static_cast<float>(read_number(a, keys[i], i == 2 ? -1.0 : 0.0, 1.0));
            int gear = 0;
            if (has("gear")) gear = static_cast<int>(read_number(a, "gear", -1.0, kVehicleMaxGears));
            Vec3 position{};
            if (has("position")) {
                const Json& p = a["position"];
                bool good = p.is_array() && p.size() == 3;
                for (std::size_t i = 0; good && i < 3; ++i)
                    good = p[i].is_number() && std::fabs(p[i].get<double>()) <= 1e9;
                if (!good)
                    throw CommandError("invalid_argument", "/position: expected [x, y, z]",
                                       "World coordinates, metres.");
                position = {p[0].get<float>(), p[1].get<float>(), p[2].get<float>()};
            }
            float yaw = 0.0f;
            if (has("yaw")) yaw = static_cast<float>(read_number(a, "yaw", -36000.0, 36000.0));
            Entity wheel = kNullEntity;
            if (has("wheel") != has("enabled"))
                throw CommandError("invalid_argument", "/wheel: `wheel` and `enabled` go together",
                                   "For example {\"wheel\": \"wheel_fl\", \"enabled\": false}.");
            if (has("wheel")) {
                wheel = need_wheel(I.world, a, "wheel", e);
                if (!a["enabled"].is_boolean())
                    throw CommandError("invalid_argument", "/enabled: expected true or false", "");
            }

            if (has("upright") && !a["upright"].is_boolean())
                throw CommandError("invalid_argument", "/upright: expected true or false", "");
            const bool upright = has("upright") && a["upright"].get<bool>();
            if (has("yaw") && !has("position") && !upright)
                throw CommandError("invalid_argument", "/yaw: goes with `upright` or `position`",
                                   "Add \"upright\": true to turn the vehicle where it stands.");
            if (has("position") || upright) {
                const Result<void> r = vehicle_reset(I.world, I.physics, e, has("position") ? &position : nullptr,
                                                     has("yaw") ? &yaw : nullptr);
                if (!r.ok())
                    throw CommandError("invalid_argument", "vehicle.set: " + r.error().message, r.error().hint);
            }
            if (!wheel.is_null()) I.world.get<Wheel>(wheel)->enabled = a["enabled"].get<bool>();

            Vehicle& v = *I.world.get<Vehicle>(e);
            float* fields[5] = {&v.throttle, &v.brake, &v.steer, &v.handbrake, &v.clutch};
            Json overridden = Json::array();
            for (int i = 0; i < 5; ++i) {
                if (!has(keys[i])) continue;
                *fields[i] = values[i];
                const bool mapped = i == 2 ? v.inputActions.is_object() && (v.inputActions.contains("steerLeft") ||
                                                                            v.inputActions.contains("steerRight"))
                                           : v.inputActions.is_object() && v.inputActions.contains(keys[i]);
                if (mapped) overridden.push_back(keys[i]);
            }
            if (has("gear")) v.gear = gear;
            Json out = Json{{"entity", I.world.id_of(e)}};
            if (!overridden.empty()) out["overridden"] = std::move(overridden);
            return out;
        });
    declare_command_capabilities(
        I.commands, {{"vehicle.info", capability_sets::reads()}, {"vehicle.set", capability_sets::changes_state()}});
}

}  // namespace fa
