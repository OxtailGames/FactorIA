#include "fa/core/web_host.h"

#include "fa/core/strings.h"

namespace fa {

namespace {

struct HostPort {
    std::string host;  // lower case, no trailing dot
    std::string port;  // "" = none
};

HostPort split_host_port(std::string_view s) {
    HostPort out;
    std::string_view host = s;
    if (!s.empty() && s[0] == '[') {
        const std::size_t close = s.find(']');
        if (close != std::string_view::npos) {
            host = s.substr(0, close + 1);
            if (close + 1 < s.size() && s[close + 1] == ':') out.port = std::string(s.substr(close + 2));
        }
    } else if (const std::size_t colon = s.find(':'); colon != std::string_view::npos && s.find(':', colon + 1) == s.npos) {
        host = s.substr(0, colon);
        out.port = std::string(s.substr(colon + 1));
    }
    out.host = to_lower(host);
    while (!out.host.empty() && out.host.back() == '.' && out.host.size() > 1) out.host.pop_back();
    return out;
}

}  // namespace

bool web_host_allowed(std::string_view host, std::span<const std::string> allowed) {
    if (allowed.empty()) return true;
    const HostPort h = split_host_port(host);
    if (h.host.empty()) return false;
    for (const std::string& entry : allowed) {
        const HostPort e = split_host_port(entry);
        if (e.host.empty()) continue;
        if (!e.port.empty() && e.port != h.port) continue;
        if (e.host.size() > 2 && e.host[0] == '*' && e.host[1] == '.') {
            const std::string_view suffix = std::string_view(e.host).substr(1);  // ".example.com"
            if (h.host.size() > suffix.size() && ends_with(h.host, suffix)) return true;
        } else if (e.host == h.host) {
            return true;
        }
    }
    return false;
}

}  // namespace fa
