// What changed between the scene a device has and the scene file now, as the patch fa_live applies
// (fa/live/scene_patch.h); or that the scene has to be loaded again, and why.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

struct SceneDiff {
    bool reload = false;              // a patch cannot say the change
    std::string reason;               // why, when `reload`
    Json patch;                       // otherwise; null when nothing that loads differs
    std::vector<std::string> errors;  // what does not load in `after` (at most 8 lines)
};

// Both are scene documents; `source` names the file in messages. Loads them into two worlds of its own (prefabs are read
// from the project that is open), so it needs the component types registered and nothing else.
SceneDiff diff_scenes(const Json& before, const Json& after, std::string_view source);

}  // namespace fa
