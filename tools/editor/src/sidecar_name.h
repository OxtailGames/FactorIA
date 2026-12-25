// The name of the file the editor keeps under .factoria/ for one file of the project (a dialogue's node layout, a scene's
// editor camera).
#pragma once

#include <string>

namespace fa::editor {

// A file name (no folder, no extension) for the project-relative path `projectPath` (UTF-8). Injective: no two paths share one,
// and it is a name Windows accepts.
std::string sidecar_name(const std::string& projectPath);

}  // namespace fa::editor
