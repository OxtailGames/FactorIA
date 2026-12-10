// The script natives a player profile can leave out (docs/design/ARCHITECTURE_CORE.md, "Feature profiles"; M89).
//
// The JS prelude (factoria.js) wraps native functions of one object (`N.raycast3d(...)`). A player whose profile lacks the feature a
// native belongs to still installs a function under that name, but one that throws the teaching error "physics.raycast3d() is
// not in this player: the 'playable' profile has no 3D physics ...", never a TypeError on `undefined`. This list is the single source of
// which natives those are: the installer of the natives reads the same table, and the export check of the CLI reads it to say which
// script APIs a project calls that the playable player lacks.
#pragma once

#include <span>
#include <string_view>

#include "fa/core/features.h"

namespace fa {

struct ScriptNativeFeature {
    std::string_view native;  // the name on the native object ("raycast3d")
    Feature feature;          // the feature that has to be on for the native to work
    std::string_view api;     // the script API it serves, as a game writes the call ("nav.bake()"): what the error names
};

// Every native that belongs to a feature, in a fixed order. A native not in the list works in every profile.
std::span<const ScriptNativeFeature> script_native_features();

}  // namespace fa
