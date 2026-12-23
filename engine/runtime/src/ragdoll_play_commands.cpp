// ragdoll.activate, recover, hit, grab and release: what a game or a tool asks of a Ragdoll (fa/scene/ragdoll.h). They
// write the component (and a grab its joint); the step does the rest (fa/runtime/ragdoll.h). The command that makes the
// bodies, ragdoll.create, writes project content and lives in tools/authoring.
#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <utility>

#include "engine_impl.h"
#include "fa/scene/ragdoll.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// [x, y, z] in `a[key]`, or zero when it is absent.
Vec3 read_vector(const Json& a, const char* key, const char* hint) {
    const auto it = a.find(key);
    if (it == a.end() || it->is_null()) return {};
    float v[3] = {0.0f, 0.0f, 0.0f};
    bool good = it->is_array() && it->size() == 3;
    for (std::size_t i = 0; good && i < 3; ++i) {
        const Json& n = (*it)[i];
        good = n.is_number() && std::fabs(n.get<double>()) <= 1e9;
        if (good) v[i] = float(n.get<double>());
    }
    if (!good) throw CommandError("invalid_argument", std::format("/{}: expected [x, y, z]", key), hint);
    return {v[0], v[1], v[2]};
}

Vec3 read_impulse(const Json& a) {
    return read_vector(a, "impulse",
                       "Newton seconds, world axes. For a shove forward of an 80 kg character: [0, 40, -200].");
}

// The character `entity` names, and in `bone` the one given or the one of the body that was named.
Entity read_character(World& world, const Json& a, std::string& bone) {
    const auto [e, of_body] = ragdoll_of(world, need_entity(world, a, "entity"));
    const auto it = a.find("bone");
    bone = it != a.end() && it->is_string() ? it->get<std::string>() : of_body;
    return e;
}

template <class T>
T done(Result<T> r, const char* command) {
    if (!r.ok())
        throw CommandError("invalid_argument", std::string(command) + ": " + r.error().message, r.error().hint);
    return std::move(r).value();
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
         "Ragdoll.settleTime and the event ragdoll.state says why (`blocked`: \"air\" or \"room\"). Every hold of "
         "ragdoll.grab is let go as soon as this is asked, with ragdoll.released, also if it then has to wait. "
         "The same as "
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
    I.commands.add(
        {"ragdoll.hit", "Hit a character with a Ragdoll: the struck part gives, then returns to the animation.",
         "The struck bone and everything below it goes physical in the next fixed step, takes `impulse` as one change "
         "of speed (with spin when `point` is given), is left with `strength` of its muscles and gets them and the "
         "animation back over `duration`; hits overlap, and a character at Ragdoll.power 0 holds itself too. The legs "
         "of an arm hit never leave the animation. An impulse of at least Ragdoll.fallImpulse knocks the whole "
         "character down instead. `entity` may be the character or one of its bodies: pass what a raycast hit, with "
         "its point. The same as `ragdoll.hit(entity, opts)` in a script. Example: ragdoll.hit {\"entity\": "
         "\"hero\", \"bone\": \"head\", \"impulse\": [0, 0, -20]}",
         parse_schema(R"({"type":"object","required":["entity","impulse"],"properties":{
               "entity":{"type":"string","description":"A character with a Ragdoll, or one of its bodies (id or name)."},
               "impulse":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"[x, y, z] in newton seconds, world axes."},
               "bone":{"type":"string","description":"The bone struck. Default: the body `entity` names, else the body nearest to `point`."},
               "point":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"[x, y, z] in the world where it was struck."},
               "duration":{"type":"number","minimum":0,"maximum":60,"description":"Seconds to recover (default 0.6)."},
               "strength":{"type":"number","minimum":0,"maximum":1,"description":"What is left of the muscles at the blow (default 0.1; 0 = fully loose)."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            RagdollHit hit;
            const Entity e = read_character(I.world, a, hit.bone);
            hit.impulse = read_impulse(a);
            if (a.contains("point") && !a["point"].is_null())
                hit.point = read_vector(a, "point", "Where it was struck, in world units.");
            hit.duration = float(std::clamp(a.value("duration", 0.6), 0.0, 60.0));
            hit.strength = float(std::clamp(a.value("strength", 0.1), 0.0, 1.0));
            const RagdollHitResult r = done(ragdoll_hit(I.world, e, hit), "ragdoll.hit");
            Json out = reply(I.world, e);
            out["bone"] = r.bone;
            out["knockedDown"] = r.knockedDown;
            out["ignored"] = r.ignored;
            return out;
        });
    I.commands.add(
        {"ragdoll.grab", "Hold a bone of a character with a joint, to drag it, carry it or hang it.",
         "A ball joint from the body of `bone` to a world point, or to another entity: a body without a joint of its "
         "own is tied both ways (a crate, a hook), anything else is followed (a hand bone, a moving marker). The held "
         "part goes physical; held by the pelvis the character goes limp. Grabbing the same bone again moves the hold, "
         "so dragging is this command with a new `to`. A limp character does not get up while it is held. A hold with "
         "`breakForce` lets go over it. Every end of a hold (ragdoll.release, ragdoll.recover, breakForce, losing what "
         "it holds, the character going away) emits ragdoll.released {id, bone, broken}; moving a hold does not. The "
         "same as `ragdoll.grab(entity, opts)` in a script. Example: ragdoll.grab {\"entity\": \"hero\", \"bone\": "
         "\"hand_r\", \"to\": "
         "[0, 1.5, 0]}",
         parse_schema(R"({"type":"object","required":["entity","to"],"properties":{
               "entity":{"type":"string","description":"A character with a Ragdoll, or one of its bodies (id or name)."},
               "bone":{"type":"string","description":"The bone held. Default: the body `entity` names."},
               "to":{"type":["array","string"],"description":"[x, y, z] in the world, or the entity (id or name) to hold on to."},
               "breakForce":{"type":"number","minimum":0,"description":"Newtons over which the hold lets go (default 0: never). Loaded joints do not break in their first 0.2 s."},
               "strength":{"type":"number","minimum":0,"maximum":1,"description":"Muscles of the held part (default 0: it hangs loose)."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            RagdollGrab grab;
            const Entity e = read_character(I.world, a, grab.bone);
            const Json& to = a.at("to");
            if (to.is_string())
                grab.to = need_entity(I.world, a, "to");
            else
                grab.point = read_vector(a, "to", "A point [x, y, z] in the world, or an entity id.");
            grab.breakForce = float(std::clamp(a.value("breakForce", 0.0), 0.0, 1e12));
            grab.strength = float(std::clamp(a.value("strength", 0.0), 0.0, 1.0));
            const Entity joint = done(ragdoll_grab(I.world, e, grab), "ragdoll.grab");
            Json out = reply(I.world, e);
            out["joint"] = I.world.id_of(joint);
            return out;
        });
    I.commands.add(
        {"ragdoll.release", "Let go of what ragdoll.grab holds.",
         "Takes away the joint of the hold on `bone`, or every hold without it. The part keeps its speed, then blends "
         "back into the animation over Ragdoll.blendTime; a limp character stays limp. The same as "
         "`ragdoll.release(entity, opts)` in a script. Example: ragdoll.release {\"entity\": \"hero\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"A character with a Ragdoll, or one of its bodies (id or name)."},
               "bone":{"type":"string","description":"The held bone to let go of. Default: the body `entity` names, else all."}}})"),
         false, "physics"},
        [&I](const Json& a) {
            std::string bone;
            const Entity e = read_character(I.world, a, bone);
            const int count = done(ragdoll_release(I.world, e, bone), "ragdoll.release");
            Json out = reply(I.world, e);
            out["released"] = count;
            return out;
        });
    declare_command_capabilities(I.commands, {{"ragdoll.activate", capability_sets::changes_state()},
                                              {"ragdoll.recover", capability_sets::changes_state()},
                                              {"ragdoll.hit", capability_sets::changes_state()},
                                              {"ragdoll.grab", capability_sets::changes_state()},
                                              {"ragdoll.release", capability_sets::changes_state()}});
}

}  // namespace fa
