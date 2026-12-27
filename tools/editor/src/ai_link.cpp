#include "ai_link.h"

#include <cctype>
#include <string_view>

#include "log_panel.h"

namespace fa::editor {

namespace {

// "name:" before anything else, as a URL starts. One letter is a drive, not a scheme.
std::string scheme_of(std::string_view target) {
    std::size_t n = 0;
    while (n < target.size()) {
        const auto c = static_cast<unsigned char>(target[n]);
        if (!std::isalnum(c) && c != '+' && c != '-' && c != '.') break;
        ++n;
    }
    if (n < 2 || n >= target.size() || target[n] != ':') return {};
    std::string scheme(target.substr(0, n));
    for (char& c : scheme) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return scheme;
}

// A network share: looking at one already talks to the machine it names.
bool is_share(std::string_view path) {
    if (path.starts_with("res://")) path.remove_prefix(6);
    return path.size() > 1 && (path[0] == '/' || path[0] == '\\') && (path[1] == '/' || path[1] == '\\');
}

// An address as it can be read: printable ASCII, so nothing in it hides or imitates.
bool plain_address(std::string_view url) {
    for (const char c : url)
        if (static_cast<unsigned char>(c) <= 0x20 || static_cast<unsigned char>(c) >= 0x7F) return false;
    return true;
}

}  // namespace

AiLink ai_link(const std::string& target, const std::filesystem::path& root,
               const std::function<bool(const std::string& name)>& hasEntity) {
    AiLink link;
    const std::string scheme = scheme_of(target);
    if (scheme == "http" || scheme == "https") {
        const std::size_t host = scheme.size() + 3;
        if (target.compare(scheme.size(), 3, "://") == 0 && target.size() > host && plain_address(target))
            link.kind = AiLinkKind::Web;
        return link;
    }
    // Any other scheme (file:, javascript:, data:...) goes nowhere; "res:" is the project's own.
    if (!scheme.empty() && !target.starts_with("res://")) return link;
    if (target.empty() || is_share(target)) return link;
    if (std::optional<std::filesystem::path> file = log_project_file(root, target)) {
        link.kind = AiLinkKind::File;
        link.file = std::move(*file);
    } else if (hasEntity && hasEntity(target)) {
        link.kind = AiLinkKind::Entity;
    }
    return link;
}

std::optional<std::filesystem::path> ai_picture_file(const std::filesystem::path& root, const std::string& path) {
    const std::string scheme = scheme_of(path);
    if ((!scheme.empty() && !path.starts_with("res://")) || is_share(path)) return std::nullopt;
    return log_project_file(root, path);
}

}  // namespace fa::editor
