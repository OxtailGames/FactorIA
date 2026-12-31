// Where the operating system keeps its interface font and a monospaced one. Only paths: the render module reads the file
// at run time (fa/render/text_layout.h, UiFont::system) and nothing of it is bundled or copied.
#pragma once

#include <filesystem>
#include <string>
#include <vector>

namespace fa {

struct SystemFontFile {
    std::filesystem::path file;  // empty: none
    int face = 0;                // the face of a .ttc collection
};

struct SystemFont {
    std::string family;
    SystemFontFile regular;
    SystemFontFile bold;  // empty when the family has no bold file of its own (a variable font, say)
};

enum class SystemFontRole { Interface, Monospace };

// The candidates for a role, best first. The files need not exist: the caller takes the first it can read and parse. Empty
// on the platforms where the engine looks for none (web, Android, iOS): the embedded font is used there.
//   macOS    the system face (SFNS.ttf), then Helvetica Neue; Menlo, then Monaco
//   Windows  Segoe UI Variable, then Segoe UI; Consolas, then Courier New (from the Fonts folder of Windows)
//   Linux    a few well-known families in the standard font folders (no fontconfig)
std::vector<SystemFont> system_font_candidates(SystemFontRole role);

}  // namespace fa
