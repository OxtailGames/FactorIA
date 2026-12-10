// Which feature a command of the runtime belongs to (docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
//
// One static table, the single source for the guards of register_builtin_commands (a profile without the feature leaves the
// command out and marks its name unavailable, so a call answers the teaching "not in this player" error) and for the export
// check of a game against the playable player (tools/common/src/export_playable_features.cpp reads it for the `fa.call("name")`
// literals of the shipped scripts), which runs in a CLI that has every command registered and so
// cannot learn this from registration.
#pragma once

#include <span>
#include <string_view>

#include "fa/core/features.h"

namespace fa {

// A command the profile leaves out when `feature` is not in it.
struct CommandFeature {
    std::string_view
        name;  // a command name ("game.screenshot"), or a prefix that ends in '.' ("compute.") for the whole group
    Feature feature;
};

// Every command (or command group) of the runtime that needs a feature, in blocks of one feature (each block sorted by name). A
// command that is not in the table works in every profile. Add a command that belongs to a feature here, then guard its registration with
// feature_on(player_features(), <feature>) in register_builtin_commands.
std::span<const CommandFeature> command_features();

// The feature `name` needs: the exact entry first, then the longest prefix entry ('.' groups); false when no entry covers it.
bool command_feature_of(std::string_view name, Feature& out);

}  // namespace fa
