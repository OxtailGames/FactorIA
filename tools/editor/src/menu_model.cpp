#include "menu_model.h"

#include <algorithm>
#include <cctype>

namespace fa::editor::menu {

Shortcut parse_shortcut(const std::string& text) {
    Shortcut s;
    std::size_t start = 0;
    while (start <= text.size()) {
        std::size_t plus = text.find('+', start);
        // A trailing "+" is the key itself ("Ctrl++"): the part after the last separator is empty.
        if (plus == start && start + 1 == text.size()) {
            s.key = "+";
            break;
        }
        const std::string part = text.substr(start, plus == std::string::npos ? std::string::npos : plus - start);
        std::string low;
        for (char c : part) low += char(std::tolower(static_cast<unsigned char>(c)));
        if (plus == std::string::npos) {
            if (low == "comma") low = ",";
            if (low == "period") low = ".";
            s.key = low;
            break;
        }
        if (low == "ctrl" || low == "cmd" || low == "command" || low == "super")
            s.ctrl = true;
        else if (low == "shift")
            s.shift = true;
        else if (low == "alt" || low == "option" || low == "opt")
            s.alt = true;
        else
            return Shortcut{};  // an unknown modifier: not a shortcut
        start = plus + 1;
    }
    return s;
}

std::string shortcut_label(const std::string& neutral, bool apple) {
    if (!apple || neutral.empty()) return neutral;
    std::string out;
    std::size_t start = 0;
    while (start <= neutral.size()) {
        const std::size_t plus = neutral.find('+', start);
        const std::string part = neutral.substr(start, plus == std::string::npos ? std::string::npos : plus - start);
        if (!out.empty()) out += '+';
        out += part == "Ctrl" ? "Cmd" : part == "Alt" ? "Option" : part;
        if (plus == std::string::npos) break;
        start = plus + 1;
    }
    return out;
}

}  // namespace fa::editor::menu
