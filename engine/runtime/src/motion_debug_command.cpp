// anim3d.motion_debug (docs/animation/ANIMATION_3D_MOTION.md, "Debug view"): what the MotionMatcher of an entity is doing, read from the
// running world: the path it asked the database for, the path of the frame playing, which clip and frame that is, what the last search
// cost, the last jumps and the foot lock. The Animation panel of the editor draws the same numbers (motion_match_debug).
#include <format>
#include <vector>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/motion_match.h"

namespace fa {

void register_motion_debug_commands(Engine& /*engine*/, Engine::Impl& I) {
    auto schema = parse_json(
        R"({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
            "entity":{"type":"string","description":"Id or name of an entity with a MotionMatcher component."}}})",
        "command schema");
    FA_ASSERT(schema.ok(), "invalid built-in command schema");
    I.commands.add(
        {"anim3d.motion_debug",
         "What a MotionMatcher is doing: the wanted and matched paths, the clip and frame, the cost, the last jumps.",
         "Describes the MotionMatcher of `entity` in the running world (a scene that has not stepped yet answers "
         "`ready: false` with a "
         "hint). Result: {entity, position, database, footLock, ready, steps, searches, jumps, rowsVisited, cost: "
         "{trajectory, feet, hips, total}, "
         "rows, playing: {row, clip, clipIndex, frame, time, duration, mirrored, tags}, desired: {velocity, facing, "
         "trajectory: [{t, "
         "local: [x, z], world: [x, y, z], facing}]}, matched: {trajectory: [...]}, recentJumps: [{step, from, "
         "fromClip, to, toClip, "
         "cost, stayCost}], feet: [{foot, contact, pinned, weight, target}]} (numbers rounded to 4 decimals; facing in "
         "degrees). "
         "`desired` is the path the matcher asks the database for (0.2, 0.4 and 0.6 s ahead, in metres and world "
         "space); `matched` is the "
         "path of the row now playing, in the entity's heading; `cost` is the last search's weighted cost of the row "
         "it chose; "
         "`recentJumps` lists the last eight changes of row, oldest first, with what staying on the old row would have "
         "cost. `error` or "
         "`hint` say why `ready` is false. Example: anim3d.motion_debug {\"entity\": \"hero\"}",
         schema.value(), true, "scene"},
        [&I](const Json& a) {
            const auto it = a.find("entity");
            if (it == a.end() || !it->is_string())
                throw CommandError(
                    "invalid_argument",
                    "anim3d.motion_debug: `entity` must be the id or name of an entity with a MotionMatcher component.",
                    "Example: anim3d.motion_debug {\"entity\": \"hero\"}.");
            const std::string id = it->get<std::string>();
            const Entity e = I.world.find(id);
            if (!e || !I.world.get<MotionMatcher>(e)) {
                std::vector<std::string> names;
                I.world.each<MotionMatcher>([&](Entity c, MotionMatcher&) {
                    names.push_back(I.world.id_of(c));
                    if (!I.world.info(c).name.empty()) names.push_back(I.world.info(c).name);
                });
                throw CommandError("not_found",
                                   std::format("anim3d.motion_debug: `entity` '{}' is {}. {}", id,
                                               e ? "an entity with no MotionMatcher component" : "not an entity",
                                               did_you_mean(id, names)),
                                   "Pass the id or name of an entity that has a MotionMatcher component (add one with "
                                   "scene.set_component).");
            }
            auto r = motion_match_debug(I.world, e);
            if (!r.ok())
                throw CommandError("invalid_argument", "anim3d.motion_debug: " + r.error().message, r.error().hint);
            return r.value();
        });
    declare_command_capabilities(I.commands, {{"anim3d.motion_debug", capability_sets::reads()}});
}

}  // namespace fa
