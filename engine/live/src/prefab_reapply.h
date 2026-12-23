// A prefab that changed, carried to the instances already in the running game (docs/LIVE_EDITS.md): a field the edit
// changed goes to an instance that still has the old value. What the scene overrode or the game changed keeps its value.
#pragma once

#include <memory>
#include <string>

#include "fa/live/scene_patch.h"
#include "fa/scene/world.h"

namespace fa::live {

// The prefab as it loads now, in a world of its own: what the instances are compared with.
struct PrefabShot {
    World world;
    Entity root = kNullEntity;
};

// null when no entity of `live` is an instance of `path`, or the prefab does not load: there is nothing to compare.
std::unique_ptr<PrefabShot> shoot_prefab(const World& live, const std::string& path);

// Applies what differs between `before` and `after` to every instance of `path` in `live`. `out.changed` counts the
// entities that changed; `out.notes` says what was left alone.
void reapply_prefab(World& live, const std::string& path, const PrefabShot& before, const PrefabShot& after,
                    PatchOutcome& out);

}  // namespace fa::live
