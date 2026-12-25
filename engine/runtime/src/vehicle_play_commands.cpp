// vehicle.info, set, hitch and unhitch: what a game, a tool or an AI asks of a vehicle in the scene (docs/VEHICLES.md). The
// commands that make and retune vehicles write project content and live in tools/authoring.
#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "vehicle_command_helpers.h"
#include "fa/scene/aircraft.h"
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
         "there, still. `wheel` with `enabled` takes a wheel off or puts it back. `pitch`, `roll`, `flaps`, `climb`, "
         "`engine`, `arcade`, `aimYaw` and `aimPitch` write the Aircraft component of an aircraft. Example: "
         "vehicle.set "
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
               "pitch":{"type":"number","description":"Aircraft: -1 nose down .. 1 nose up."},
               "roll":{"type":"number","description":"Aircraft: -1 left .. 1 right."},
               "flaps":{"type":"number","description":"Aircraft: flaps 0..1."},
               "climb":{"type":"number","description":"Rotorcraft: -1 go down .. 1 go up."},
               "engine":{"type":"boolean","description":"Aircraft: false stops the rotors (they autorotate)."},
               "arcade":{"type":"boolean","description":"Aircraft: the nose goes to aimYaw and aimPitch."},
               "aimYaw":{"type":"number","description":"Arcade heading in degrees."},
               "aimPitch":{"type":"number","description":"Arcade climb angle in degrees, -90..90."},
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
            struct Stick {
                const char* key;
                double lo, hi;
                float Aircraft::* field;
                float value;
            };
            Stick sticks[6] = {{"pitch", -1, 1, &Aircraft::pitch, 0},
                               {"roll", -1, 1, &Aircraft::roll, 0},
                               {"flaps", 0, 1, &Aircraft::flaps, 0},
                               {"climb", -1, 1, &Aircraft::climb, 0},
                               {"aimYaw", -36000, 36000, &Aircraft::aimYaw, 0},
                               {"aimPitch", -90, 90, &Aircraft::aimPitch, 0}};
            const char* flown = nullptr;  // the first key given that only an aircraft has
            for (Stick& s : sticks) {
                if (!has(s.key)) continue;
                s.value = static_cast<float>(read_number(a, s.key, s.lo, s.hi));
                if (!flown) flown = s.key;
            }
            for (const char* key : {"engine", "arcade"}) {
                if (!has(key)) continue;
                if (!a[key].is_boolean())
                    throw CommandError("invalid_argument", std::string("/") + key + ": expected true or false", "");
                if (!flown) flown = key;
            }
            if (flown && !I.world.get<Aircraft>(e))
                throw CommandError("invalid_argument",
                                   std::string("/") + flown + ": the vehicle has no Aircraft component to write to",
                                   "Add one with scene.set_component, or leave the key out.");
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
                I.vehicles.telemetry().note_reset(e);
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
            if (flown) {
                Aircraft& air = *I.world.get<Aircraft>(e);
                const auto mapped = [&](const char* action) {
                    return air.inputActions.is_object() && air.inputActions.contains(action);
                };
                for (const Stick& s : sticks) {
                    if (!has(s.key)) continue;
                    air.*s.field = s.value;
                    const std::string key = s.key;
                    if ((key == "pitch" && (mapped("pitchUp") || mapped("pitchDown"))) ||
                        (key == "roll" && (mapped("rollLeft") || mapped("rollRight"))) ||
                        (key == "climb" && (mapped("climbUp") || mapped("climbDown"))))
                        overridden.push_back(s.key);
                }
                if (has("engine")) air.engine = a["engine"].get<bool>();
                if (has("arcade")) air.arcade = a["arcade"].get<bool>();
            }
            Json out = Json{{"entity", I.world.id_of(e)}};
            if (!overridden.empty()) out["overridden"] = std::move(overridden);
            return out;
        });
    I.commands.add(
        {"vehicle.hitch", "Couple a trailer to a tractor that stands at it.",
         "Joins `entity` (a trailer or a tractor) with the nearest free hitch within `range` metres, or with `other`. "
         "A "
         "tractor's hitch is a child entity named 'hitch'; a trailer's coupling is the anchor of its Joint3D (ball or "
         "sixDof, broken or connected to nothing) or a child named 'coupling', which gets a ball joint. Nothing jumps: "
         "the hitch point slides the two together. A trailer with no engine then takes the brakes of the tractor. "
         "Fails, changing nothing, when nothing is in range or the trailer is turned past its joint's limits. Example: "
         "vehicle.hitch {\"entity\": \"truck\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle: the trailer or the tractor."},
               "other":{"type":"string","description":"The vehicle to couple it with. Default: the nearest one."},
               "range":{"type":"number","description":"Metres between hitch and coupling that still couple: 0..5, default 1."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            const Entity e = need_vehicle(I.world, a);
            const Entity other =
                a.contains("other") && !a["other"].is_null() ? need_entity(I.world, a, "other") : kNullEntity;
            float range = 1.0f;
            if (a.contains("range") && !a["range"].is_null())
                range = static_cast<float>(read_number(a, "range", 0.0, 5.0));
            const Result<VehicleCoupling> r = vehicle_hitch(I.world, e, other, range);
            if (!r.ok()) throw CommandError("invalid_argument", "vehicle.hitch: " + r.error().message, r.error().hint);
            const VehicleCoupling& c = r.value();
            return Json{{"trailer", I.world.id_of(c.trailer)},
                        {"tractor", I.world.id_of(c.tractor)},
                        {"hitch", I.world.id_of(c.hitch)},
                        {"distance", std::round(static_cast<double>(c.distance) * 1000.0) / 1000.0}};
        });

    I.commands.add(
        {"vehicle.unhitch", "Uncouple a trailer.",
         "Uncouples `entity` from the vehicle that pulls it; when nothing pulls it, every trailer coupled to it. The "
         "joint stays on the trailer, broken, and vehicle.hitch couples it again. A trailer left with no engine holds "
         "its handbrake. Example: vehicle.unhitch {\"entity\": \"truck\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle: the trailer or the tractor."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            const Result<std::vector<Entity>> r = vehicle_unhitch(I.world, need_vehicle(I.world, a));
            if (!r.ok())
                throw CommandError("invalid_argument", "vehicle.unhitch: " + r.error().message, r.error().hint);
            Json trailers = Json::array();
            for (const Entity trailer : r.value()) trailers.push_back(I.world.id_of(trailer));
            return Json{{"trailers", std::move(trailers)}};
        });

    declare_command_capabilities(I.commands, {{"vehicle.info", capability_sets::reads()},
                                              {"vehicle.set", capability_sets::changes_state()},
                                              {"vehicle.hitch", capability_sets::changes_state()},
                                              {"vehicle.unhitch", capability_sets::changes_state()}});
}

}  // namespace fa
