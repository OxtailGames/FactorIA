// crowd.spawn, crowd.clear, crowd.set_goal, crowd.info (docs/NAVIGATION.md, "Crowds"): add agents to a Crowd, remove them, send them
// somewhere else and ask what they are doing. The agents are runtime data of the Crowd component (CrowdRuntime), moved by CrowdSystem
// (fa/runtime/crowd.h); a script reaches the same commands with fa.call("crowd.spawn", {...}).
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// The Crowd entity named by `entity` (id or name). Errors name the Crowds there are.
Entity crowd_entity(Engine::Impl& I, const Json& a, const char* command) {
    const auto it = a.find("entity");
    const std::string example = std::format("Example: {} {{\"entity\": \"crowd\"}}.", command);
    if (it == a.end() || !it->is_string())
        throw CommandError(
            "invalid_argument",
            std::format("{}: `entity` must be the id or name of an entity with a Crowd component.", command), example);
    const std::string id = it->get<std::string>();
    const Entity e = I.world.find(id);
    if (e && I.world.get<Crowd>(e)) return e;
    std::vector<std::string> names;
    I.world.each<Crowd>([&](Entity c, Crowd&) {
        names.push_back(I.world.id_of(c));
        if (!I.world.info(c).name.empty()) names.push_back(I.world.info(c).name);
    });
    throw CommandError(
        "not_found",
        std::format("{}: `entity` '{}' is {}. {}", command, id,
                    e ? "an entity with no Crowd component" : "not an entity", did_you_mean(id, names)),
        "Pass the id or name of an entity that has a Crowd component (add one with scene.set_component).");
}

// A point [x, y, z] of a finite number each, at most 1e6 from the origin.
Vec3 read_vec3(const Json& j, const std::string& pointer, const char* command, const char* example) {
    if (!j.is_array() || j.size() != 3)
        throw CommandError("invalid_argument",
                           std::format("{}: {} must be [x, y, z], a point in metres.", command, pointer), example);
    float v[3];
    for (std::size_t i = 0; i < 3; ++i) {
        if (!j[i].is_number() || !std::isfinite(j[i].get<double>()) || std::fabs(j[i].get<double>()) > 1.0e6)
            throw CommandError("invalid_argument",
                               std::format("{}: {}/{} must be a finite number of at most 1000000, got {}.", command,
                                           pointer, i, j[i].dump()),
                               example);
        v[i] = float(j[i].get<double>());
    }
    return {v[0], v[1], v[2]};
}

CrowdLimits limits_of(Engine::Impl& I) { return CrowdLimits::from(I.graphicsLimits); }

}  // namespace

void register_crowd_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"crowd.spawn", "Add agents to a Crowd, inside its spawn area or a box you give.",
         "Adds `count` agents (default 1) to the Crowd of `entity`, at random places of its `spawnArea` (or of `area`, "
         "a box "
         "{\"min\": [x, y, z], \"max\": [x, y, z]}; only x and z count, they walk on the plane of the spawn area). A "
         "Crowd that has "
         "not started yet spawns its own `count` first. The Crowd keeps at most 100000 agents, fewer on a graphics "
         "preset with a lower "
         "maxCrowdAgents: the rest are not spawned and the result says so. Result: {entity, spawned, total, capped, "
         "cap}. Example: "
         "crowd.spawn {\"entity\": \"plaza\", \"count\": 50}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id or name of an entity with a Crowd component."},
               "count":{"type":"integer","minimum":0,"maximum":100000,"default":1,"description":"How many agents to add."},
               "area":{"type":"object","description":"Box {\"min\": [x, y, z], \"max\": [x, y, z]} in world metres where the new agents appear; default: the Crowd's spawnArea."}}})"),
         false, "scene",
         "The agents are not entities: they do not appear in scene.list, and a saved scene keeps only the Crowd "
         "component (the agents "
         "spawn again, from its `count`, when the scene is loaded). Each new agent's place, phase, speed and tint come "
         "from the world's "
         "random generator and the Crowd's `seed`, so the same calls on the same frames give the same agents. A place "
         "that is blocked "
         "by a static collider is drawn again up to 8 times; when the eighth is blocked too, the agent stays there and "
         "walks out of it."},
        [&I](const Json& a) {
            const Entity e = crowd_entity(I, a, "crowd.spawn");
            int count = 1;
            if (const auto it = a.find("count"); it != a.end() && !it->is_null()) {
                if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() < 0.0 ||
                    it->get<double>() > 100000.0 || it->get<double>() != std::floor(it->get<double>()))
                    throw CommandError(
                        "invalid_argument",
                        std::format("crowd.spawn: `count` must be a whole number from 0 to 100000, got {}.",
                                    it->dump()),
                        "Example: crowd.spawn {\"entity\": \"plaza\", \"count\": 50}.");
                count = int(it->get<double>());
            }
            bool hasArea = false;
            Vec3 lo{}, hi{};
            if (const auto it = a.find("area"); it != a.end() && !it->is_null()) {
                const char* example =
                    "Example: crowd.spawn {\"entity\": \"plaza\", \"area\": {\"min\": [0, 0, 0], \"max\": [4, 0, 4]}}.";
                if (!it->is_object() || !it->contains("min") || !it->contains("max"))
                    throw CommandError("invalid_argument",
                                       "crowd.spawn: `area` must be {\"min\": [x, y, z], \"max\": [x, y, z]}.",
                                       example);
                lo = read_vec3((*it)["min"], "/area/min", "crowd.spawn", example);
                hi = read_vec3((*it)["max"], "/area/max", "crowd.spawn", example);
                hasArea = true;
            }
            auto r = I.crowds.spawn(I.world, e, count, hasArea, lo, hi, limits_of(I));
            if (!r.ok()) throw CommandError("invalid_argument", "crowd.spawn: " + r.error().message, r.error().hint);
            return Json::object({{"entity", I.world.id_of(e)},
                                 {"spawned", r.value().spawned},
                                 {"total", r.value().total},
                                 {"capped", r.value().capped},
                                 {"cap", r.value().cap}});
        });

    I.commands.add({"crowd.clear", "Remove every agent of a Crowd.",
                    "Removes all the agents of the Crowd of `entity`. It does not spawn its `count` again (change "
                    "`count` or call crowd.spawn "
                    "for that). Result: {entity, removed}. Example: crowd.clear {\"entity\": \"plaza\"}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id or name of an entity with a Crowd component."}}})"),
                    false, "scene"},
                   [&I](const Json& a) {
                       const Entity e = crowd_entity(I, a, "crowd.clear");
                       auto r = I.crowds.clear_agents(I.world, e, limits_of(I));
                       if (!r.ok())
                           throw CommandError("invalid_argument", "crowd.clear: " + r.error().message, r.error().hint);
                       return Json::object({{"entity", I.world.id_of(e)}, {"removed", r.value()}});
                   });

    I.commands.add(
        {"crowd.set_goal", "Send a Crowd somewhere else: one goal point or several.",
         "Sets where the agents of the Crowd of `entity` walk: `goal` [x, y, z] (only x and z count) or `goals`, a "
         "list of points "
         "(at most 32 count): each agent walks to the one its index picks. It writes the Crowd's `goal` and `goals` "
         "fields, so the "
         "scene saves them. Give exactly one of `goal` and `goals`. `run` true makes the agents run at the Crowd's "
         "maxSpeed (an alarm), "
         "false walks again; leave it out to keep how they move. Result: {entity, goals, run}. Example: "
         "crowd.set_goal {\"entity\": \"plaza\", \"goal\": [12, 0, -4], \"run\": true}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id or name of an entity with a Crowd component."},
               "goal":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"One point [x, y, z] in world metres."},
               "goals":{"type":"array","items":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3},"minItems":1,"maxItems":32,"description":"Several points [[x, y, z], ...]: each agent walks to one."},
               "run":{"type":"boolean","description":"true: run at maxSpeed; false: walk at speed. Default: unchanged."}}})"),
         false, "scene",
         "A goal outside the Crowd's `bounds` is the nearest cell of the grid. Agents that already stand at their goal "
         "walk again when "
         "the goals change. A goal the agents cannot reach (walled in) leaves them where they are."},
        [&I](const Json& a) {
            const Entity e = crowd_entity(I, a, "crowd.set_goal");
            const char* example = "Example: crowd.set_goal {\"entity\": \"plaza\", \"goal\": [12, 0, -4]}.";
            const bool hasGoal = a.contains("goal") && !a["goal"].is_null(),
                       hasGoals = a.contains("goals") && !a["goals"].is_null();
            if (hasGoal == hasGoals)
                throw CommandError(
                    "invalid_argument",
                    hasGoal ? "crowd.set_goal: give `goal` or `goals`, not both (/goal and /goals)."
                            : "crowd.set_goal: give `goal` [x, y, z] or `goals` [[x, y, z], ...] (neither is there).",
                    example);
            std::vector<Vec3> goals;
            if (hasGoal) {
                goals.push_back(read_vec3(a["goal"], "/goal", "crowd.set_goal", example));
            } else {
                const Json& list = a["goals"];
                if (!list.is_array() || list.empty() || list.size() > 32)
                    throw CommandError("invalid_argument",
                                       "crowd.set_goal: `goals` must be a list of 1 to 32 points [x, y, z] (/goals).",
                                       example);
                for (std::size_t i = 0; i < list.size(); ++i)
                    goals.push_back(read_vec3(list[i], std::format("/goals/{}", i), "crowd.set_goal", example));
            }
            int run = -1;
            if (const auto it = a.find("run"); it != a.end() && !it->is_null()) {
                if (!it->is_boolean())
                    throw CommandError("invalid_argument", "crowd.set_goal: `run` must be true or false (/run).",
                                       example);
                run = it->get<bool>() ? 1 : 0;
            }
            auto r = I.crowds.set_goal(I.world, e, goals, run);
            if (!r.ok()) throw CommandError("invalid_argument", "crowd.set_goal: " + r.error().message, r.error().hint);
            const Crowd* c = I.world.get<Crowd>(e);
            return Json::object({{"entity", I.world.id_of(e)},
                                 {"goals", int(goals.size())},
                                 {"run", c && run >= 0 ? Json(run > 0) : Json(nullptr)}});
        });

    I.commands.add({"crowd.info", "What a Crowd is doing: agents, how they are drawn, speed, stuck ones, the grid.",
                    "Describes the Crowd of `entity`. Result: {agents, full, baked, impostor, culled, meanSpeed, "
                    "stuck, goals, running, started, "
                    "grid: {columns, rows, cellSize, blocked}}. `full`, `baked`, `impostor` and `culled` count the "
                    "agents of each draw tier of the "
                    "last step (docs/NAVIGATION.md, \"Crowds\"); `meanSpeed` is in m/s; `stuck` counts the agents that "
                    "want to move and have not for "
                    "two seconds; `grid` is the navigation grid built from the static colliders (zeros before the "
                    "first step). Example: "
                    "crowd.info {\"entity\": \"plaza\"}",
                    parse_schema(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id or name of an entity with a Crowd component."}}})"),
                    true, "scene"},
                   [&I](const Json& a) {
                       const Entity e = crowd_entity(I, a, "crowd.info");
                       auto r = std::as_const(I.crowds).info(I.world, e);
                       if (!r.ok())
                           throw CommandError("invalid_argument", "crowd.info: " + r.error().message, r.error().hint);
                       Json out = r.value();
                       out["entity"] = I.world.id_of(e);
                       return out;
                   });

    declare_command_capabilities(I.commands, {{"crowd.spawn", capability_sets::changes_state()},
                                              {"crowd.clear", capability_sets::changes_state()},
                                              {"crowd.set_goal", capability_sets::changes_state()},
                                              {"crowd.info", capability_sets::reads()}});
}

}  // namespace fa
