// How the script module loader turns an import specifier into the file it loads. ScriptSystem's module normalizer and the
// project trust's import closure (fa/tooling/project_trust.h) both call it, so the file the trust hashes is the file the
// loader loads.
#pragma once

#include <functional>
#include <string>

#include "fa/core/types.h"

namespace fa {

// The module path `spec` names when the module `base` imports it.
//   base    the importing module's project path, without "?v=N" ("tools/spawn.js"); "", or a name that starts with '<'
//           (the REPL, an entry), when no project module imports it.
//   exists  whether a file exists at a path of the result's form (project-relative, or absolute): the loader asks the
//           project's file system, the trust its project folder.
// "factoria" and "factoria:test" come back as they are (built in). "./" and "../" are joined with the importer's folder
// (with no importing module: relative to the project root); anything else is from the project root (a leading '/' that is
// not an absolute path is dropped), and an absolute path stays one. The result is normalized: a path that climbs out of
// the root is an Error. A `*` is allowed in the file name of a ".json" glob only (an Error otherwise). ".js" is added when
// the path does not exist, has no extension and path + ".js" exists. A "?v=N" the spec carries stays in the result (the
// loader drops it when it reads the file: module_file_of). The Error's message is the loader's own text.
Result<std::string> resolve_module_path(const std::string& base, const std::string& spec,
                                        const std::function<bool(const std::string&)>& exists);

// The file a module name loads: the name without its "?v=N".
std::string module_file_of(const std::string& name);

}  // namespace fa
