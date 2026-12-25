#include "sidecar_name.h"

#include <cctype>
#include <string_view>

namespace fa::editor {

std::string sidecar_name(const std::string& projectPath) {
    // Injective: every '_' of the path is "_u", a separator "__", and a character a file name may not hold on Windows (or a
    // control character) "_" and two hex digits; so no two paths share a file.
    std::string name;
    for (char c : projectPath) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (c == '/' || c == '\\')
            name += "__";
        else if (c == '_')
            name += "_u";
        else if (u < 0x20 || u == 0x7f || std::string_view(":*?\"<>|").find(c) != std::string_view::npos) {
            static const char* hex = "0123456789abcdef";
            name += '_';
            name += hex[u >> 4];
            name += hex[u & 15];
        } else
            name += c;
    }
    // Windows reserves the names of devices whatever follows them ("con.dialogue.json" is the console): a name whose part before
    // the first '.' is one gets "_r" in front. No other name starts with "_r" ('_' is always followed by 'u' or a hex digit).
    std::string stem = name.substr(0, name.find('.'));
    for (char& c : stem) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    const bool numbered = stem.size() == 4 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) &&
                          stem[3] >= '1' && stem[3] <= '9';
    if (stem == "con" || stem == "prn" || stem == "aux" || stem == "nul" || numbered) name.insert(0, "_r");
    return name;
}

}  // namespace fa::editor
