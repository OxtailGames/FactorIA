// The credits of a game and the licence check of its assets, both read from the provenance records of assets.json
// (schemas/assets.schema.json) and the licence table (fa/tooling/licenses.h).
//
//   project.credits        the credit lines (grouped by author, AI-made assets as a group of their own) and the software
//                          inside the engine runtime; with `write`, data/credits.json for the menu kit's credits screen
//   assets.check_licenses  what is wrong or worth knowing about the licence of each asset, with the command that fixes it
//
// `factoria export` runs the same check before it writes anything (export.licenseCheck, docs/EXPORTING.md, "Asset source
// and licence check"). Both read files only; they never change assets.json.
#pragma once

#include <optional>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa {

inline constexpr const char* kCreditsFile = "data/credits.json";
inline constexpr const char* kCreditsFormat = "factoria.credits/1";

struct LicenseFinding {
    // "error": the licence does not allow the use (stops an export with export.licenseCheck "error"); "warning": the
    // licence is missing, unclear or asks for something the credits must carry.
    std::string severity;
    // "noLicense" | "unknownLicense" | "forbidsUse" | "attributionMissing" | "shareAlike" | "noDerivatives" |
    // "noRedistribution"
    std::string kind;
    std::string path;     // the asset, project-relative
    std::string pointer;  // JSON pointer into assets.json
    std::string message;  // what is wrong and what it means for the game
    Json fix;             // {command, args}: the call that fixes it (assets.set_provenance replaces the whole record)
};

// The SPDX id a free licence text probably means ("CC0" -> "CC0-1.0", "cc by 4.0" -> "CC-BY-4.0", "MIT (the template)" ->
// "MIT"), or nullopt.
std::optional<std::string> guess_license_id(const std::string& text);

// Findings for the assets of `manifest` (the parsed assets.json; a null or empty one has none) that are among `files`
// (project-relative paths of the files that ship; an asset file under assets/ without a record counts as having no
// licence). `commercial`: the game is sold, so a non-commercial licence is an error. Sorted by path, errors first.
std::vector<LicenseFinding> check_asset_licenses(const Json& manifest, const std::vector<std::string>& files,
                                                 bool commercial);

// "path (assets.json#pointer): message" lines of the findings, for errors and warnings; at most `maxLines` of them, then
// a line that says how many more there are.
std::string format_license_findings(const std::vector<LicenseFinding>& findings, std::size_t maxLines = 12);

// The credits object (docs/EXPORTING.md "Credits file"): {format, groups[{title, kind "author"|"ai", lines[], assets[]}],
// software[{name, license, url, usedFor}], noticesFile, uncredited}. `files` as for check_asset_licenses.
Json build_credits(const Json& manifest, const std::vector<std::string>& files);

// The project's files for these two (project-relative, forward slashes, sorted): the files an export ships (export.exclude,
// dev-only folders, hidden names and the folders of earlier exports are left out).
std::vector<std::string> credit_files_of(const std::string& projectDir);

void register_credits_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
