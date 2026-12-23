// animator.state, .set, .trigger and .scrub (docs/animation/ANIMATION_GRAPH_COMMANDS.md): what an Animator does in the running
// world, and the inputs of its machine. The commands that write graphs are in tools/authoring (animator_commands.cpp).
#include <format>
#include <limits>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"

namespace fa {

namespace {

constexpr std::size_t kMaxScrubBones = 128;

// The entity of `entity`, which has an Animator.
Entity animator_entity(World& w, const Json& args, const char* command) {
    const Entity e = need_entity(w, args, "entity");
    if (w.get<Animator>(e)) return e;
    std::vector<std::string> names;
    w.each<Animator>([&](Entity c, Animator&) { names.push_back(w.id_of(c)); });
    throw CommandError("not_found",
                       std::format("{}: entity '{}' has no Animator component.", command, w.id_of(e)),
                       names.empty() ? "Add one: scene.set_component {id, component: \"Animator\"}."
                                     : "Entities with an Animator: " + join(names, ", ") + ".");
}

template <typename T>
T value_of(Result<T> r, const char* command) {
    if (!r) throw CommandError("invalid_argument", std::format("{}: {}", command, r.error().message), r.error().hint);
    return std::move(r).value();
}

void done(const Result<void>& r, const char* command) {
    if (!r) throw CommandError("invalid_argument", std::format("{}: {}", command, r.error().message), r.error().hint);
}

Json schema_of(const char* text) {
    auto schema = parse_json(text, "command schema");
    FA_ASSERT(schema.ok(), "invalid built-in command schema");
    return schema.value();
}

}  // namespace

void register_animator_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"animator.state",
         "What an Animator is doing now: open states, weights, layers, parameters and its last transitions.",
         "Describes the Animator of `entity` in the running world. Result: {entity, kind: skeletal|clips, playing, "
         "state, clip, time, speed, graph?, open: [{path, name, history?}] (the states `state` goes through, outermost "
         "first), cycles (played since the state was entered), values, triggers, sources: [{clip, time, weight, loop?, "
         "fade?: {elapsed, duration}, frozen?, blend?: {phase, clips: [{clip, weight, time}]}}] (bottom first), layers: "
         "[{name, mode: override|additive, weight, share, playing, state, clip, sources}], transitions: [{step, layer?, "
         "from, to, reason}] (the last 32, oldest first; `step` is the world's frame, `reason` the condition, "
         "onFinish, exitTime or `direct`), problem?}. Numbers are rounded to 4 decimals. An Animator that has not "
         "stepped yet (a scene in edit mode) has no sources. Example: animator.state {\"entity\": \"hero\"}",
         schema_of(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
            "entity":{"type":"string","description":"Id or name of an entity with an Animator."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            const Entity e = animator_entity(I.world, a, "animator.state");
            return value_of(animator_describe(I.world, e), "animator.state");
        });

    I.commands.add(
        {"animator.set", "Set a parameter of an Animator's state machine, or go to a state.",
         "Writes the value of a parameter (a number or a boolean) the machine reads at its next step. With `name` "
         "\"state\" and a state path, the machine goes there instead, without a transition. Result: {entity, name, "
         "value}. Example: animator.set {\"entity\": \"hero\", \"name\": \"speed\", \"value\": 3.5}",
         schema_of(R"({"type":"object","additionalProperties":false,"required":["entity","name","value"],"properties":{
            "entity":{"type":"string","description":"Id or name of an entity with an Animator."},
            "name":{"type":"string","description":"A parameter of the machine, or \"state\"."},
            "value":{"type":["number","boolean","string"],"description":"A number or boolean; a state path with name \"state\"."}}})"),
         false, "scene"},
        [&I](const Json& a) {
            const Entity e = animator_entity(I.world, a, "animator.set");
            const std::string name = a["name"].get<std::string>();
            done(animator_set(I.world, e, name, a["value"]), "animator.set");
            return Json::object({{"entity", I.world.id_of(e)}, {"name", name}, {"value", a["value"]}});
        });

    I.commands.add(
        {"animator.trigger", "Fire a trigger of an Animator's state machine for its next step.",
         "Makes `name` true in the `when` conditions of the next step only (a one-shot input such as \"attack\"). "
         "Result: {entity, name}. Example: animator.trigger {\"entity\": \"hero\", \"name\": \"attack\"}",
         schema_of(R"({"type":"object","additionalProperties":false,"required":["entity","name"],"properties":{
            "entity":{"type":"string","description":"Id or name of an entity with an Animator."},
            "name":{"type":"string","description":"The name the `when` conditions read."}}})"),
         false, "scene"},
        [&I](const Json& a) {
            const Entity e = animator_entity(I.world, a, "animator.trigger");
            const std::string name = a["name"].get<std::string>();
            done(animator_trigger(I.world, e, name), "animator.trigger");
            return Json::object({{"entity", I.world.id_of(e)}, {"name", name}});
        });

    I.commands.add(
        {"animator.scrub",
         "What an Animator would show in a state at a time: evaluated on a copy, the world does not change.",
         "Evaluates the Animator of `entity` in the state `state` (default: the one that plays, else the start state) at "
         "`time` seconds, with `values` in place of its parameters. No event fires, nothing moves and the scene stays "
         "as it was, so it works in edit mode and in a paused game. The layers that weigh something are posed too. "
         "Result for a glTF model: {entity, kind: \"skeletal\", state, clip, time, values, sources, layers, bones: "
         "[{bone, position: [x, y, z]}]} (sources and layers as in animator.state; positions in model space). For 2D "
         "clips: {entity, kind: \"clips\", state, clip, time, tracks: [{path, component, field, value}]}. Example: "
         "animator.scrub {\"entity\": \"hero\", \"state\": \"locomotion\", \"time\": 0.3, \"values\": {\"speed\": 2}, "
         "\"bones\": [\"hand_r\"]}",
         schema_of(R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
            "entity":{"type":"string","description":"Id or name of an entity with an Animator."},
            "state":{"type":"string","description":"A state path of its machine; empty: the one that plays."},
            "time":{"type":"number","description":"Seconds into the state's clip (it wraps when it loops)."},
            "values":{"type":"object","description":"Parameters to evaluate with, e.g. {\"speed\": 2}."},
            "bones":{"type":"array","maxItems":128,"items":{"type":"string"},"description":"glTF bones whose position to list."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            const Entity e = animator_entity(I.world, a, "animator.scrub");
            AnimatorScrub request;
            if (a.contains("state")) request.state = a["state"].get<std::string>();
            if (a.contains("time")) {
                const double t = a["time"].get<double>();
                if (!(t >= -1.0e6 && t <= 1.0e6))
                    throw CommandError("invalid_argument", "animator.scrub: `time` must be between -1e6 and 1e6 s.",
                                       "It is a time inside a clip, in seconds.");
                request.time = float(t);
            }
            if (a.contains("values")) request.values = a["values"];
            if (a.contains("bones")) {
                const Json& bones = a["bones"];
                if (bones.size() > kMaxScrubBones)
                    throw CommandError("invalid_argument",
                                       std::format("animator.scrub: {} bones asked, at most {}.", bones.size(),
                                                   kMaxScrubBones),
                                       "Ask for the ones you need.");
                for (const Json& b : bones) request.bones.push_back(b.get<std::string>());
            }
            return value_of(animator_scrub(I.world, e, request), "animator.scrub");
        });

    declare_command_capabilities(I.commands, {{"animator.state", capability_sets::reads()},
                                              {"animator.set", capability_sets::changes_state()},
                                              {"animator.trigger", capability_sets::changes_state()},
                                              {"animator.scrub", capability_sets::reads()}});
}

}  // namespace fa
