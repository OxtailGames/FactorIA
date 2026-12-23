// ragdoll.activate and ragdoll.recover: the two requests a game or a tool makes of a Ragdoll (fa/scene/ragdoll.h). They
// only write the component; the step does the rest (fa/runtime/ragdoll.h). The command that makes the bodies,
// ragdoll.create, writes project content and lives in tools/authoring.
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/scene/ragdoll.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

Vec3 read_impulse(const Json& a) {
    const auto it = a.find("impulse");
    if (it == a.end() || it->is_null()) return {};
    float v[3] = {0.0f, 0.0f, 0.0f};
    bool good = it->is_array() && it->size() == 3;
    for (std::size_t i = 0; good && i < 3; ++i) {
        const Json& n = (*it)[i];
        good = n.is_number() && std::fabs(n.get<double>()) <= 1e9;
        if (good) v[i] = float(n.get<double>());
    }
    if (!good)
        throw CommandError("invalid_argument", "/impulse: expected [x, y, z] in newton seconds",
                           "For a shove forward of an 80 kg character, \"impulse\": [0, 40, -200].");
    return {v[0], v[1], v[2]};
}

Json reply(const World& world, Entity e) {
    const Ragdoll* r = world.get<Ragdoll>(e);
    const char* state = !r || r->state == RagdollState::Animated ? "animated"
                        : r->state == RagdollState::Ragdoll      ? "ragdoll"
                                                                 : "gettingUp";
    return Json{{"entity", world.id_of(e)}, {"state", state}};
}

}  // namespace

void register_ragdoll_play_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"ragdoll.activate", "Make a character with a Ragdoll go limp, with an optional shove.",
         "Its bodies leave their bones with the pose and the speed they have, in the next fixed step, and its model "
         "follows them. `impulse` (N*s, world axes) is shared by the bodies as one change of speed, or goes to the "
         "body "
         "of `bone` only. Animated root motion, IK3D and the character controller of that character stop until it has "
         "got up; ragdoll.recover gets it up. The same as `ragdoll.activate(entity, opts)` in a script. The entity "
         "needs the Ragdoll component and bodies: ragdoll.create makes both. Example: ragdoll.activate "
         "{\"entity\": \"hero\", \"impulse\": [0, 60, -150], \"bone\": \"spine_02\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Ragdoll component."},
               "impulse":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"[x, y, z] in newton seconds, world axes."},
               "bone":{"type":"string","description":"The bone whose body takes the whole impulse. Default: every body, by its mass."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            const Entity e = need_entity(I.world, a, "entity");
            const std::string bone = a.contains("bone") && a["bone"].is_string() ? a["bone"].get<std::string>() : "";
            auto r = ragdoll_activate(I.world, e, read_impulse(a), bone);
            if (!r.ok())
                throw CommandError("invalid_argument", "ragdoll.activate: " + r.error().message, r.error().hint);
            return reply(I.world, e);
        });
    I.commands.add(
        {"ragdoll.recover", "Get a limp character up.",
         "In the next fixed step the pose of its bodies is compared with the first pose of each get-up clip "
         "(Ragdoll.getUpClips), the character is placed and turned as it lies, and it blends into the nearest clip. It "
         "needs ground under its pelvis and room to stand: without them it stays down, tries again every "
         "Ragdoll.settleTime and the event ragdoll.state says why (`blocked`: \"air\" or \"room\"). The same as "
         "`ragdoll.recover(entity)` in a script. Example: ragdoll.recover {\"entity\": \"hero\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Ragdoll component that is limp."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            const Entity e = need_entity(I.world, a, "entity");
            auto r = ragdoll_recover(I.world, e);
            if (!r.ok())
                throw CommandError("invalid_argument", "ragdoll.recover: " + r.error().message, r.error().hint);
            return reply(I.world, e);
        });
    declare_command_capabilities(I.commands, {{"ragdoll.activate", capability_sets::changes_state()},
                                              {"ragdoll.recover", capability_sets::changes_state()}});
}

}  // namespace fa
