// The menu kit of docs/MENUS.md as a command: project.add_menu_kit copies the parts of templates/menus/ a game asks for
// (main menu, options, pause, ...) into the game and merges their strings into the game's locales/<language>.json.
//
// templates/menus/kit.json lists the parts: each has the files it copies, the parts it needs and the top-level keys of the
// string tables it brings. The kit is not a project template (it has no factoria.json, `factoria new` does not list it).
#pragma once

#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct MenuKitOptions {
    std::string projectDir;
    std::vector<std::string> parts;  // empty = every part
    bool overwrite = false;  // replace a kit file the game has changed (string keys the game has are never replaced)
};

// {parts[], requiredBy{}, added[], unchanged[], overwritten[], skipped[{file,reason}], locales[{file,created,merged[],skipped[]}],
//  settings[], nextSteps[]}. Fails (with the list of parts) for an unknown part, and for a folder without factoria.json.
Result<Json> add_menu_kit(const MenuKitOptions& options);

// add_menu_kit also writes `menu-kit.lock.json` at the project root (committed with the game, so the record survives a
// clone): engine version, kit version when kit.json has a "version" (it has none today, so the lock has no `kitVersion`), the parts added so far and per kit file the SHA-256 of the
// text the kit wrote (line endings ignored). The result gains `manifest`.

// Where each kit file stands, for project.upgrade_check: {manifest, engine?, kitVersion? (only when the lock has one), parts[], note?, attention,
// files[{file, part, status, edit?}]}. With a lock the status is unchanged | kit_changed | game_changed | both_changed |
// not_added (comparing the game's file, the recorded hash and the current kit file after the same transform); without
// one (a copy made before the lock) it is identical | differs, and `note` says why it cannot tell who changed a file.
// `attention` counts the files that need a decision (kit_changed, both_changed, differs). Never throws, never writes.
Json menu_kit_status(const std::string& projectDir);

// Names of the kit's parts, in kit order.
std::vector<std::string> menu_kit_parts();

void register_menu_kit_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
