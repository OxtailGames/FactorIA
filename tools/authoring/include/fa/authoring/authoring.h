// fa_authoring: the commands of the developer tools (CLI, editor, MCP/DAP/AI servers) that an exported game does not need.
//
// WHERE A COMMAND GOES. engine/ ships inside every game: a command there is in the player, a game script can see it, and its
// code is in every download. A command that only an author uses (it writes project files, bakes or imports assets, edits
// animations or levels) lives in tools/authoring; the factoria CLI, the editor and the servers register it, the player does not.
// Engine::runtime_command_names() lists what the player has.
//
// HOW IT IS WIRED. install() adds one extension to the process-wide list of fa/runtime/command_extension.h; every
// Engine::init after it calls the extension, which registers the authoring commands (src/authoring.cpp lists the files). A
// program that creates engines calls install() once, before the first Engine::init:
//   - the mains of tools/ (factoria, fa_editor_autotest) do it;
//   - the test executables of every module at or above fa_authoring get it from cmake/doctest_main.cpp;
//   - the runtime's own tests do not (they test what the player has).
// Nothing registers itself from a static initializer: a static library drops a file nothing refers to.
#pragma once

#include <functional>
#include <string>

#include "fa/core/json.h"

namespace fa {
class CommandRegistry;
struct LevelDoc;
}  // namespace fa

namespace fa::authoring {

// Registers the authoring commands as a command extension (fa::register_command_extension, name "authoring"), so that every
// Engine initialised after this call has them. Idempotent and safe to call from several threads: a second call does nothing.
// An Engine that was initialised before the first call does not get the commands.
void install();

// The `restore` call (a `level.restore` {command, args}) that puts the level document `path` back as it is on disk now: its
// document when the file is in canonical form (a `patch` when `next`, the document about to be written, is known and the old one
// has more than 64 brushes), else its raw bytes (a byte order mark included), null for a file that does not exist (restore deletes
// the new one). Null with `out["restoreSkipped"]` set when the old text is too big to keep. The editing commands of level.* and
// level.texture return it, so one undo works the same for all of them. Call it before the file is written.
Json level_restore_call(const std::string& path, Json& out, const LevelDoc* next = nullptr);

// data.set alone, for a registry of a thread's own (the editor's Table panel writes a cell of a big table off its main thread):
// it reads and writes the project's tables through the VFS, and `written` runs after a write, on the thread that wrote. Every
// Engine with these commands has it already, with `written` telling the engine to read its tables again.
void register_table_set_command(CommandRegistry& registry, std::function<void()> written);

// The voxel.* and level.* commands alone, for such a registry too (the editor writes a big model or level aside): they read
// and write project files through the VFS. voxel.from_heightmap and voxel.from_model take the default import limits there.
void register_document_commands(CommandRegistry& registry);

}  // namespace fa::authoring
