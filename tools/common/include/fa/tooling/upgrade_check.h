// `project.upgrade_check`: what changes for a game when it moves to a newer engine version. Read-only: it never edits the
// project. The report is {from, to, installed, summary{breaking, new, deprecated, kit}, components[], commands[],
// script[], menuKit{files[]}, edits[], nextSteps[]} (docs in the command's description).
#pragma once

#include <array>
#include <string>
#include <string_view>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct UpgradeCheckOptions {
    std::string projectDir;  // folder containing factoria.json
    std::string to;          // the version to check against ("" = the installed engine, FA_ENGINE_VERSION)
};

// Parses an engine version: "0.52" or "0.52.1" (one to three numbers separated by dots; a missing one is 0). False for
// anything else ("", "unreleased", "0.5.x", a number over 9999).
bool parse_engine_version(std::string_view text, std::array<int, 3>& out);

// -1, 0 or 1 when a is older than, equal to or newer than b ("0.52" equals "0.52.0"). An unparsable text compares as
// "0.0.0": check with parse_engine_version first.
int compare_engine_versions(std::string_view a, std::string_view b);

// The report described above. Errors: no factoria.json, a project written by a newer engine than `to` (or than the
// installed one), a version text that is not "0.52" / "0.52.1". Today the report carries from/to/installed and empty
// sections: the full report lands with M89.
Result<Json> upgrade_check(const UpgradeCheckOptions& options);

// Registers `project.upgrade_check` (read-only) for the project at `projectDir`.
void register_upgrade_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
