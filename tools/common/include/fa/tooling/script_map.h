// The script map of a release export that strips the debug information of its scripts (export.scriptDebugInfo false), and
// script.symbolicate, which reads a stack trace with it (docs/EXPORTING.md, "Scripts without their map").
//
// A compiled script without debug info has no per-function file name and no line table: QuickJS prints a frame as
// "    at onUpdate (<null>:0:1)", the function's own name and nothing else. (The module names and the import specifiers stay in
// the bytecode, as do function and variable names and string literals: stripping hides line numbers, not the paths.) The map, which the developer keeps and the game never ships,
// holds what is missing: per module its path and the modules it imports, per function its name, the line and column where
// it is defined. A frame is resolved by its function name; a name shared by several functions ("onUpdate") is narrowed by
// the frame that called it (the callee is in the caller's module or in a module the caller imports) and otherwise listed
// as candidates. The line that FAILED inside the function is not recoverable: the line table is gone.
#pragma once

#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

struct ScriptMapFunction {
    std::string name;       // the name QuickJS prints in a stack frame: "onUpdate", "<eval>" (the module's top level)
    std::string qualified;  // for people: "Player.onUpdate"
    int line = 0;           // 1-based, in the module's source: where the function starts
    int column = 0;         // 1-based UTF-8 byte column
    int endLine = 0;
};

struct ScriptMapModule {
    std::string file;                  // project-relative, "scripts/player.js"
    std::vector<std::string> imports;  // the project-relative modules it imports (as far as they are in the map)
    std::vector<ScriptMapFunction> functions;
    bool analysed =
        true;  // false: the functions could not be listed (the warning says why); frames resolve to the module only
};

struct ScriptMap {
    std::string game;     // the project's name
    std::string engine;   // script_bytecode_tag(): who compiled the scripts
    std::string buildId;  // script_build_id(): 16 hex digits, also in the pack and in the game's log
    std::vector<ScriptMapModule> modules;
    // Modules that keep their file names and line tables in the pack (they use import() or import.meta): a frame of theirs
    // is readable as it is, and the map lists them so that `script.symbolicate` can say so.
    std::vector<std::string> keptDebugInfo;

    Json to_json() const;
};

// The id of a build: the first 16 hex digits of the SHA-256 over every compiled script (path, size, bytes) in path order.
// `scripts` is (project-relative path, compiled bytes); any order.
std::string script_build_id(std::vector<std::pair<std::string, std::string>> scripts);

// The map entry of one module: its functions, from the instrumenter's parse of `source` (the debugger's parser). A source
// the parser cannot read gives `analysed` false and `warning` says why; the module is still listed.
ScriptMapModule make_script_map_module(const std::string& file, std::string_view source,
                                       const std::vector<std::string>& imports, std::string& warning);

// Reads a map file's text. Errors say what is wrong and name the JSON pointer.
Result<ScriptMap> parse_script_map(std::string_view text, const std::string& where);

// The result of script.symbolicate: see the command's documentation.
Result<Json> symbolicate_trace(const ScriptMap& map, std::string_view trace);

void register_script_map_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
