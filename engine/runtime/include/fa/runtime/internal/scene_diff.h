// Scene diffs (scene_diff_commands.cpp): what an edit changed, as entities added, removed and changed with the field changes
// as JSON pointers. The building blocks are shared by `scene.diff` and by the `diff: true` argument of the scene editing commands.
#pragma once
#include <cstdint>
#include <functional>
#include <map>
#include <set>
#include <string>

#include "fa/core/json.h"
#include "fa/scene/world.h"

namespace fa {

// One entity as the diff sees it: its id, name, path ("Root/Child" of names, or ids where a name is empty), the edit revision
// and entity_to_json (defaults included, no children) plus "parent" (the parent's id, absent for a root).
struct SceneDiffEntity {
    std::string id, name, path;
    std::uint64_t revision = 0;
    Json json;
};
using SceneDiffSnapshot = std::map<std::string, SceneDiffEntity>;  // by id: the order is the diff's order

struct SceneDiffLimits {
    std::size_t maxEntities = 100;  // entities listed in each of added, removed and changed
    std::size_t maxChanges = 200;   // field changes listed over all changed entities
};

SceneDiffEntity scene_diff_snapshot_entity(const World& world, Entity e);
// The entities of `world` (all of them, or only the ones `skipSpawned` does not leave out), by id.
SceneDiffSnapshot scene_diff_snapshot_world(const World& world, bool skipSpawned);
// Compares two snapshots. `unchanged` holds ids known to be the same on both sides that are in neither map. The result is
// {identical, counts:{added,removed,changed,changes}, added:[], removed:[], changed:[], truncated?, omitted?}.
Json scene_diff_compare(const SceneDiffSnapshot& before, const SceneDiffSnapshot& after, const std::set<std::string>& unchanged,
                        const SceneDiffLimits& limits);

// Runs `run` (an editing command's handler). When `args` carries `diff: true` the entities the call names (`id`, `parent`, and
// with `withSubtree` the whole subtree of `id`) are read first, the entities the call created are found afterwards, and the
// result gains `diff` (the shape of scene.diff). Without it the result is exactly what `run` returned.
Json scene_run_with_diff(World& world, const Json& args, bool withSubtree, const std::function<Json()>& run);

}  // namespace fa
