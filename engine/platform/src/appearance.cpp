// The parts of fa/platform/appearance.h that need no system, and the answer of the systems that say nothing.
#include <charconv>

#include "fa/platform/appearance.h"

namespace fa {

std::optional<bool> parse_color_scheme(std::string_view text) {
    if (text.find("prefer-dark") != std::string_view::npos) return true;
    if (text.find("prefer-light") != std::string_view::npos || text.find("default") != std::string_view::npos)
        return false;
    return std::nullopt;
}

std::optional<float> parse_xft_dpi(std::string_view resources) {
    constexpr std::string_view kKey = "Xft.dpi:";
    std::size_t line = 0;
    while (line < resources.size()) {
        std::size_t end = resources.find('\n', line);
        if (end == std::string_view::npos) end = resources.size();
        std::string_view text = resources.substr(line, end - line);
        line = end + 1;
        if (text.substr(0, kKey.size()) != kKey) continue;
        text.remove_prefix(kKey.size());
        while (!text.empty() && (text.front() == ' ' || text.front() == '\t')) text.remove_prefix(1);
        // Whole dots per inch and, when written, a fraction: from_chars for floats is missing on some standard libraries.
        int whole = 0;
        const auto parsed = std::from_chars(text.data(), text.data() + text.size(), whole);
        if (parsed.ec != std::errc()) return std::nullopt;
        float dpi = static_cast<float>(whole);
        float digit = 0.1f;
        for (const char* p = parsed.ptr; p != text.data() + text.size(); ++p) {
            if (p == parsed.ptr && *p == '.') continue;
            if (*p < '0' || *p > '9') break;
            dpi += digit * static_cast<float>(*p - '0');
            digit *= 0.1f;
        }
        if (dpi < 48.0f || dpi > 960.0f) return std::nullopt;
        return dpi;
    }
    return std::nullopt;
}

#if defined(__ANDROID__) || defined(__EMSCRIPTEN__)
std::optional<bool> app_system_dark_mode() { return std::nullopt; }
#endif

}  // namespace fa
