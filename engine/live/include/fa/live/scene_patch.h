// A scene edit as a patch of the running world: what the computer found different between the scene it sent before and
// the new one (tools/common/src/live_diff.cpp). Whatever the game changed and the edit did not touch keeps its value.
//
//   {"settings": {changed SceneSettings fields},
//    "spawn":  [{"parent": "<id>" | null, "index": n, "entity": {entity JSON without children}}],   parents first
//    "change": [{"id", "name"?, "tags"?, "active"?, "parent"?: "<id>" | null, "index"?,
//                "set": {"Component": {changed fields}}, "remove": ["Component"]}],
//    "destroy": ["<id>"],                                                                           subtree roots
//    "origin": [x, y, z]?}       the scene file's "origin": positions are relative to it, and the world may have rebased
#pragma once

#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa {
class World;
}

namespace fa::live {

struct PatchOutcome {
    int spawned = 0;
    int changed = 0;    // entities
    int destroyed = 0;  // subtree roots
    // What could not be applied (the game destroyed the target, took an id...), at most 32 lines.
    std::vector<std::string> notes;
    void note(std::string line);
};

// Game thread, between frames. Never throws: a part that does not apply is a note and the rest goes on.
PatchOutcome apply_scene_patch(World& world, const Json& patch);

}  // namespace fa::live
