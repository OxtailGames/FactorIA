// Scripts as QuickJS bytecode: what a `--release` desktop export can ship in the game pack instead of the plain .js files
// (docs/EXPORTING.md, "Release build"). The module loader of ScriptSystem accepts such a file wherever it accepts a .js:
// the file keeps its name ("scripts/player.js"), only its content differs, and `import` between modules works as ever.
//
// A compiled script is
//
//   "FAQJSBC" + u8 format version (1)   8 bytes
//   u16 length (little-endian) + tag    who wrote it: "FactorIA <version>; QuickJS <version>"
//   the bytecode of the module          JS_WriteObject, the source text left out; the file name and the line table KEPT
//                                       (an error still says "scripts/player.js:12:7") unless the export strips them
//                                       (ScriptBytecodeOptions::debugInfo false): then a frame is "at onUpdate (<null>:0:1)"
//
// Bytecode is only valid for the QuickJS it was written by. The tag names the FactorIA and QuickJS versions, and QuickJS
// checks its own bytecode version and a checksum on top: a script from another version fails to load with an error that says
// to export the game again, never with a crash.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

// True when `data` starts like a compiled script (it may still be damaged or from another version: see the loader's errors).
bool is_script_bytecode(std::string_view data);

// "FactorIA 0.1.4; QuickJS 0.17.0": the tag this build writes into every compiled script and requires when it loads one.
std::string script_bytecode_tag();

// The pack file a release export without debug info adds: the id of the build (hex, no newline) the game logs at start and
// the script map of the export carries.
inline constexpr const char* kScriptBuildFile = ".script-build";

struct ScriptBytecodeOptions {
    // Keep the module's file name and the line tables of its functions (what export.scriptDebugInfo says). false: the
    // bytecode holds neither, so a stack trace names functions only; the export's script map brings the files and lines back.
    bool debugInfo = true;
    // Out: the names the module imports ("factoria", "./lib.js" as QuickJS resolves them against `moduleName`, in order of
    // first use, no repeats). Null: not wanted.
    std::vector<std::string>* imports = nullptr;
};

// True when the source uses `import(...)` or `import.meta`. QuickJS finds the importing module's name through the file name
// of the running function, so a module compiled without debug info cannot use them (import() throws "no function filename
// for import()"): the export keeps the debug info of such a module. A text search: a comment or string that says it counts too.
bool script_needs_module_location(std::string_view source);

// Compiles `source` as an ES module with the QuickJS the player embeds. `moduleName` is the module's project-relative path
// ("scripts/player.js"); it is what stack traces and errors name. A syntax error is returned as
// "scripts/player.js:3:5: SyntaxError: ..." with a hint.
Result<std::vector<std::uint8_t>> compile_script_bytecode(std::string_view source, std::string_view moduleName,
                                                          const ScriptBytecodeOptions& options = {});

// The QuickJS bytecode inside a compiled script, after checking that this build wrote it. `file` only names the script in
// the error: "scripts/player.js was compiled by FactorIA 0.1.3 (...) but this is FactorIA 0.1.4 (...)" with the hint to
// export the game again with this FactorIA version.
Result<std::string_view> script_bytecode_payload(std::string_view data, std::string_view file);

}  // namespace fa
