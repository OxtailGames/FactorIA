#include "fa/tooling/export_settings.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <regex>
#include <optional>

#include "fa/core/strings.h"
#include "fa/core/web_host.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/tooling/ios_privacy.h"
#include "fa/tooling/json_patch.h"
#include "fa/tooling/setup.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

// ===========================================================================
// Defaults and small helpers
// ===========================================================================

std::string ProjectExportSettings::icon_for(const std::string& platform) const {
    const std::string* own = nullptr;
    if (platform == "windows")
        own = &windows.icon;
    else if (platform == "macos")
        own = &macos.icon;
    else if (platform == "linux")
        own = &linux.icon;
    else if (platform == "android")
        own = &android.icon;
    else if (platform == "ios" || platform == "visionos")  // the two Apple apps of one game share it
        own = &ios.icon;
    return own && !own->empty() ? *own : icon;
}

const std::vector<std::string>& license_check_modes() {
    static const std::vector<std::string> modes = {"error", "warn", "off"};
    return modes;
}

bool mesh_step_enabled(const std::string& mode, bool quantizeStep, const std::string& platform) {
    if (mode == "on") return true;
    if (mode == "off") return false;
    // auto: compression is lossless, so every platform has it; quantisation loses a little and saves memory the phones and
    // browsers are short of, so only those get it.
    if (!quantizeStep) return true;
    return platform == "android" || platform == "ios" || platform == "visionos" || platform == "web";
}

int android_version_code_from(const std::string& v) {
    long parts[3] = {0, 0, 0};
    int idx = 0;
    std::size_t i = 0;
    while (idx < 3 && i < v.size() && std::isdigit(static_cast<unsigned char>(v[i]))) {
        long n = 0;
        while (i < v.size() && std::isdigit(static_cast<unsigned char>(v[i])))
            n = std::min(n * 10 + (v[i++] - '0'), 99L);
        parts[idx++] = n;
        if (i < v.size() && v[i] == '.')
            ++i;
        else
            break;
    }
    const long code = parts[0] * 10000 + parts[1] * 100 + parts[2];
    return int(code < 1 ? 1 : code);
}

const std::vector<std::string>& android_headsets() {
    static const std::vector<std::string> list = {"none", "quest", "pico", "androidxr"};
    return list;
}

int ProjectExportSettings::android_version_code() const {
    return android.versionCode > 0 ? android.versionCode : android_version_code_from(projectVersion);
}

std::string ProjectExportSettings::ios_build_number() const {
    return !ios.buildNumber.empty() ? ios.buildNumber : projectVersion;
}

std::string ProjectExportSettings::msix_version() const {
    if (!windows.msix.version.empty()) return windows.msix.version;
    // The first three numbers of "version" (a part that is not a number counts as 0); the fourth is 0: the Store reserves it.
    std::string out;
    std::size_t i = 0;
    for (int part = 0; part < 3; ++part) {
        long n = 0;
        while (i < projectVersion.size() && std::isdigit(static_cast<unsigned char>(projectVersion[i])))
            n = std::min(n * 10 + (projectVersion[i++] - '0'), 65535L);
        while (i < projectVersion.size() && projectVersion[i] != '.') ++i;  // "1.2.3-beta": the suffix is dropped
        if (i < projectVersion.size()) ++i;
        out += std::to_string(n) + ".";
    }
    return out + "0";
}

std::vector<std::string> ProjectExportSettings::msix_languages() const {
    std::vector<std::string> out;
    for (const std::string& l : !windows.msix.languages.empty() ? windows.msix.languages : projectLanguages)
        out.push_back(to_lower(l));
    if (out.empty()) out.push_back("en-us");
    return out;
}

bool is_msix_version(const std::string& v) {
    static const std::regex re("^[0-9]{1,5}(\\.[0-9]{1,5}){3}$");
    if (!std::regex_match(v, re)) return false;
    for (const std::string& part : split(v, '.'))
        if (std::stoi(part) > 65535) return false;
    return true;
}

std::string ProjectExportSettings::macos_build_number() const {
    return !macos.buildNumber.empty() ? macos.buildNumber : projectVersion;
}

namespace {

// "factoria.json#/export/android/minSdk: message"
std::string issue_message(const ExportSettingsIssue& i) {
    std::string s = std::string(kProjectFileName);
    if (!i.pointer.empty()) s += "#" + i.pointer;
    return s + ": " + i.message;
}

}  // namespace

std::string ExportSettingsIssue::to_string() const {
    std::string s = issue_message(*this);
    if (!hint.empty()) s += " (hint: " + hint + ")";
    return s;
}

namespace {

constexpr const char* kPlatformNames[] = {"windows", "macos", "linux", "android", "ios"};
constexpr const char* kConfigFormat = "factoria.export-config/1";

std::vector<std::string> names_of(std::initializer_list<const char*> list) {
    return std::vector<std::string>(list.begin(), list.end());
}

bool is_hex_color(const std::string& s) {
    static const std::regex re("^#[0-9A-Fa-f]{6}$");
    return std::regex_match(s, re);
}

bool is_dotted_version(const std::string& s) {
    static const std::regex re("^[0-9]+(\\.[0-9]+){0,2}$");
    return std::regex_match(s, re);
}

// ---- export.steam / export.web / export.android.signingCerts: the text checks ------------------------------------

// What is wrong with a host entry ("example.com", "games.example.com:8080", "*.example.com", "[::1]"), or "" when it is fine.
// `hint` gets the way out. `allowWildcard`: "*.example.com" is an entry of allowedHosts and frameAncestors, not of a URL.
// `locationHost`: the entry is compared with location.host (allowedHosts), which leaves out a scheme's default port, so a
// ":80" or ":443" there could never match.
std::string host_entry_problem(const std::string& v, bool allowWildcard, std::string& hint, bool locationHost = false) {
    const std::string example = "Write the host the way the browser's address bar shows it, e.g. \"example.com\", "
                                "\"games.example.com:8080\" or \"*.example.com\" (any subdomain).";
    hint = example;
    if (v.empty()) return "is empty";
    if (const std::size_t scheme = v.find("://"); scheme != std::string::npos) {
        std::string rest = v.substr(scheme + 3);
        rest = rest.substr(0, rest.find_first_of("/?#"));
        if (const std::size_t at = rest.rfind('@'); at != std::string::npos) rest = rest.substr(at + 1);
        hint = rest.empty() ? example : "Write the host only, without the scheme or a path: \"" + rest + "\".";
        return "is a URL, not a host";
    }
    for (char c : v)
        if (static_cast<unsigned char>(c) <= ' ' || static_cast<unsigned char>(c) >= 0x7f) {
            hint =
                "A host has only ASCII letters, digits, '-' and '.'; write an internationalized name in its punycode "
                "form (xn--...), the way the browser reports it. " +
                example;
            return "has a space or a character outside ASCII";
        }
    if (v.find_first_of("/?#@\\") != std::string::npos) {
        const std::string host = v.substr(0, v.find_first_of("/?#"));
        hint = host.find('@') == std::string::npos && !host.empty()
                   ? "Write the host only, without a path: \"" + host + "\"."
                   : example;
        return "is not a host (it has a path, query or login)";
    }
    std::string host = v, port;
    bool bracketed = false, hasPort = false;
    if (v[0] == '[') {
        const std::size_t close = v.find(']');
        if (close == std::string::npos) return "has a '[' without its ']'";
        host = v.substr(0, close + 1);
        if (close + 1 < v.size()) {
            if (v[close + 1] != ':') return "has text after the ']'";
            port = v.substr(close + 2);
            hasPort = true;
        }
        bracketed = true;
        if (host.size() <= 2) return "is not an IPv6 address";
        const std::optional<std::string> canonical = canonical_ipv6(host.substr(1, host.size() - 2));
        if (!canonical) {
            hint =
                "Write an IPv6 address in brackets the way the browser shows it, e.g. \"[::1]\" or \"[2001:db8::1]\".";
            return "is not an IPv6 address";
        }
        if (*canonical != host.substr(1, host.size() - 2)) {
            hint = "A browser reports an IPv6 address in its shortest lower-case form, and the entry is compared with "
                   "what it reports: write \"[" +
                   *canonical + "]\".";
            return "is not the canonical form of that IPv6 address";
        }
    } else if (const std::size_t colon = v.find(':'); colon != std::string::npos) {
        if (v.find(':', colon + 1) != std::string::npos) {
            hint = "Write an IPv6 address in brackets, e.g. \"[::1]\" or \"[::1]:8080\".";
            return "has more than one ':'";
        }
        host = v.substr(0, colon);
        port = v.substr(colon + 1);
        hasPort = true;
    }
    if (hasPort) {
        long n = 0;
        bool digits = !port.empty() && port.size() <= 5;
        for (char c : port) digits = digits && std::isdigit(static_cast<unsigned char>(c));
        if (digits) n = std::stol(port);
        if (!digits || n < 1 || n > 65535) {
            hint = "A port is a number from 1 to 65535: \"games.example.com:8080\". Leave it out to allow every port.";
            return "has a port '" + port + "' that is not a number from 1 to 65535";
        }
        if (port[0] == '0') {
            hint = "Write the port without its leading zeros: \"" + host + ":" + std::to_string(n) + "\".";
            return "has a port '" + port + "' with a leading zero, which the browser never reports";
        }
        if (locationHost && (n == 80 || n == 443)) {
            hint =
                "The browser leaves out a scheme's default port (80 for http, 443 for https) from the address, so an "
                "entry with it never matches: write the host without the port, \"" +
                host + "\".";
            return "has the default port " + port;
        }
    }
    if (bracketed) return "";
    std::string name = host;
    if (name.size() > 2 && name[0] == '*' && name[1] == '.') {
        if (!allowWildcard) {
            hint = "Write the host without the '*'.";
            return "has a '*', which only allowedHosts and frameAncestors accept";
        }
        name = name.substr(2);
        if (name.find('.') == std::string::npos) {
            hint = "A wildcard names the domain's own name and its suffix, e.g. \"*.example.com\"; to allow every host "
                   "leave allowedHosts out.";
            return "would match a whole top-level domain";
        }
        // The runtime's rule (web_host.cpp, last_label_numeric): a name whose last label is digits is an address to a
        // browser, so "*.example.1" validates nowhere else and would never match.
        const std::string last = name.substr(name.rfind('.') + 1);
        if (!last.empty() && last.find_first_not_of("0123456789") == std::string::npos) {
            hint = "A wildcard covers the subdomains of a domain name, and a name whose last label is a number (like "
                   "\"1.2.3.4\" or \"example.1\") is an IP address to a browser, which has none. Write the address "
                   "itself, e.g. \"" +
                   name + "\".";
            return "is a wildcard on an IP address, or on a name that ends in a number";
        }
    }
    if (name.find('*') != std::string::npos) {
        hint = "A '*' is accepted only at the start, as \"*.example.com\" (any subdomain). To allow every host leave "
               "the key out.";
        return "has a '*' that is not the leading \"*.\"";
    }
    if (!name.empty() && name.back() == '.') name.pop_back();
    if (name.empty() || name.size() > 253) return "is not a host name";
    for (const std::string& label : split(name, '.', /*skipEmpty=*/false)) {
        bool ok = !label.empty() && label.size() <= 63 && label.front() != '-' && label.back() != '-';
        for (char c : label) ok = ok && (std::isalnum(static_cast<unsigned char>(c)) || c == '-');
        if (!ok) {
            hint = "A host name is labels of ASCII letters, digits and '-' separated by single dots, e.g. "
                   "\"games.example.com\". " +
                   example;
            return "is not a host name";
        }
    }
    return "";
}

// "https://host[:port]" (no path), "https://*.host" when `allowWildcard`; "" when fine.
std::string origin_problem(const std::string& v, std::string& hint) {
    static const std::string example =
        "Write an origin: the scheme and host, with no path, e.g. \"https://itch.io\" or "
        "\"https://*.itch.zone\".";
    hint = example;
    const std::size_t scheme = v.find("://");
    if (scheme == std::string::npos) {
        std::string h;
        if (host_entry_problem(v, true, h).empty()) hint = "Add the scheme: \"https://" + v + "\".";
        return "has no scheme";
    }
    const std::string s = to_lower(v.substr(0, scheme));
    if (s != "https" && s != "http") return "has the scheme '" + v.substr(0, scheme) + "', not https or http";
    std::string authority = v.substr(scheme + 3);
    if (const std::size_t cut = authority.find_first_of("/?#"); cut != std::string::npos) {
        hint = "An origin has no path: \"" + v.substr(0, scheme + 3) + authority.substr(0, cut) + "\".";
        return "has a path, query or fragment";
    }
    std::string h;
    if (const std::string why = host_entry_problem(authority, true, h); !why.empty()) {
        hint = example + " (The host " + why + ".)";
        return "has a host that " + why;
    }
    return "";
}

// "localhost", "127.0.0.1" or "[::1]", with or without a port (`authority` has passed host_entry_problem).
bool is_loopback_host(const std::string& authority) {
    std::string h = to_lower(authority);
    const std::size_t colon = h.rfind(':');
    if (colon != std::string::npos && (h[0] != '[' || colon > h.find(']'))) h = h.substr(0, colon);
    return h == "localhost" || h == "127.0.0.1" || h == "[::1]";
}

// `fallbackUrl`: "https://host/path", or http only for localhost, 127.0.0.1 and [::1]; "" when fine.
std::string fallback_url_problem(const std::string& v, std::string& hint) {
    hint = "Write the full address of your page, e.g. \"https://example.com/play\".";
    const std::size_t scheme = v.find("://");
    if (scheme == std::string::npos) {
        std::string h;
        if (host_entry_problem(v.substr(0, v.find_first_of("/?#")), false, h).empty())
            hint = "Add the scheme: \"https://" + v + "\".";
        return "is not an https URL (no scheme)";
    }
    const std::string s = to_lower(v.substr(0, scheme));
    std::string authority = v.substr(scheme + 3);
    authority = authority.substr(0, authority.find_first_of("/?#"));
    for (char c : v) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (u <= ' ' || u == 0x7f || c == '\\') return "has a space, a control character or a backslash";
        if (c == '"' || c == '\'' || c == '<' || c == '>') {
            hint = "Percent-encode the character (\"%22\", \"%27\", \"%3C\", \"%3E\"), or leave it out: the player "
                   "hands the address to the browser's location.replace and never writes it into the page.";
            return std::string("has a '") + c + "', which an address of the page must not carry";
        }
    }
    if (authority.find('@') != std::string::npos) return "carries a login (user@host), which a link must not";
    std::string h;
    if (const std::string why = host_entry_problem(authority, false, h); !why.empty()) {
        hint += " (The host " + why + ".)";
        return "has a host that " + why;
    }
    if (s == "https") return "";
    if (s == "http") {
        if (is_loopback_host(authority)) return "";
        hint =
            "Players' browsers block or warn about plain http: use \"https://" + v.substr(scheme + 3) +
            "\". (http is accepted only for localhost, 127.0.0.1 and [::1], to try the export on your own computer.)";
        return "is plain http";
    }
    return "has the scheme '" + v.substr(0, scheme) + "', not https";
}

// "AA:BB:..." or "aabb..." -> 64 lower-case hex digits; "" when it is not a SHA-256 fingerprint. `why` says what is wrong.
std::string normalise_sha256(const std::string& v, std::string& why) {
    std::string out;
    for (char c : v) {
        if (c == ':') continue;
        if (!std::isxdigit(static_cast<unsigned char>(c))) {
            why = "has a character that is not a hex digit ('" + std::string(1, c) + "')";
            return "";
        }
        out += static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    }
    if (out.size() != 64) {
        why = "has " + std::to_string(out.size()) + " hex digits, a SHA-256 fingerprint has 64" +
              (out.size() == 40 ? " (40 is a SHA-1 fingerprint: use the SHA-256 line)" : "");
        return "";
    }
    return out;
}

// ===========================================================================
// Reading factoria.json
// ===========================================================================

struct Reader : tooling_detail::SettingsReader<ExportSettingsParse> {
    bool take_string(const Json& obj, const std::string& base, const char* key, std::string& out,
                     const std::string& hint) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return false;
        if (!it->is_string()) {
            error(base + "/" + key, "expected a string, got " + describe_json_value(*it), hint);
            return false;
        }
        out = it->get<std::string>();
        return true;
    }

    // A non-empty string.
    bool take_nonempty(const Json& obj, const std::string& base, const char* key, std::string& out,
                       const std::string& hint) {
        std::string v;
        if (!take_string(obj, base, key, v, hint)) return false;
        if (v.empty()) {
            error(base + "/" + key, "must not be empty", hint);
            return false;
        }
        out = v;
        return true;
    }

    // Checks a project-relative file path (backslashes become forward slashes); records an error and returns false when
    // it is absolute (unless allowed) or leaves the project. "" is fine: it means "not set".
    bool check_path(const std::string& pointer, std::string& v, bool allowAbsolute) {
        std::replace(v.begin(), v.end(), '\\', '/');
        const bool absolute = !v.empty() && (v[0] == '/' || (v.size() >= 2 && v[1] == ':'));
        if (absolute && !allowAbsolute) {
            error(pointer, "'" + v + "' is an absolute path",
                  "Copy the file into the project and write its path relative to factoria.json, e.g. "
                  "\"assets/icon.png\".");
            return false;
        }
        if (!absolute) {
            for (const std::string& seg : split(v, '/'))
                if (seg == "..") {
                    error(
                        pointer, "'" + v + "' leaves the project folder",
                        "The file must be inside the project: move it there and use a path like \"assets/icon.png\".");
                    return false;
                }
        }
        return true;
    }

    // A project-relative file (forward slashes; backslashes are converted). "" means "not set".
    bool take_path(const Json& obj, const std::string& base, const char* key, std::string& out,
                   bool allowAbsolute = false) {
        std::string v;
        if (!take_string(obj, base, key, v,
                         "Use a path relative to factoria.json with forward slashes, e.g. \"assets/icon.png\"."))
            return false;
        if (!check_path(base + "/" + key, v, allowAbsolute)) return false;
        out = v;
        return true;
    }

    // A whole number in [minValue, maxValue].
    bool take_int(const Json& obj, const std::string& base, const char* key, int& out, int minValue, int maxValue,
                  const std::string& hint) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return false;
        if (!it->is_number_integer()) {
            error(base + "/" + key, "expected a whole number, got " + describe_json_value(*it), hint);
            return false;
        }
        const long long v = it->get<long long>();
        if (v < minValue) {
            error(base + "/" + key, "value " + std::to_string(v) + " is below the minimum " + std::to_string(minValue),
                  hint);
            return false;
        }
        if (v > maxValue) {
            error(base + "/" + key, "value " + std::to_string(v) + " is above the maximum " + std::to_string(maxValue),
                  hint);
            return false;
        }
        out = int(v);
        return true;
    }

    bool take_hex_color(const Json& obj, const std::string& base, const char* key, std::string& out) {
        std::string v;
        const std::string hint = "Write the colour as \"#RRGGBB\", e.g. \"#FFFFFF\" for white.";
        if (!take_string(obj, base, key, v, hint)) return false;
        if (!is_hex_color(v)) {
            error(base + "/" + key, "'" + v + "' is not a colour", hint);
            return false;
        }
        out = v;
        return true;
    }

    // ---- platforms ---------------------------------------------------------------------------------------------

    void msix(const Json& o, const std::string& base, WindowsMsixSettings& s) {
        const std::string partner = "Copy it from Partner Center > your app > Product management > Product identity.";
        std::string v;
        if (take_string(o, base, "identityName", v, partner)) {
            static const std::regex re("^[A-Za-z0-9][A-Za-z0-9.\\-]{1,48}[A-Za-z0-9]$");
            if (v.empty()) {
                // "" = not set
            } else if (!std::regex_match(v, re)) {
                error(base + "/identityName", "'" + v + "' is not a package identity name",
                      "An identity name has 3 to 50 characters: letters, digits, '.' and '-', starting and ending with "
                      "a letter or digit "
                      "(e.g. \"12345MyStudio.MyGame\"). " +
                          partner);
            } else {
                s.identityName = v;
            }
        }
        if (take_string(o, base, "publisher", v, partner)) {
            if (!v.empty() && (v.size() < 4 || to_lower(v.substr(0, 3)) != "cn=")) {
                error(base + "/publisher", "'" + v + "' is not a publisher",
                      "The publisher is the subject of your certificate and starts with \"CN=\", e.g. "
                      "\"CN=0123ABCD-4567-89EF-0123-456789ABCDEF\". " +
                          partner);
            } else {
                s.publisher = v;
            }
        }
        take_string(o, base, "publisherDisplayName", s.publisherDisplayName,
                    "Write the name players see as the publisher, e.g. \"My Studio\". " + partner);
        take_string(o, base, "displayName", s.displayName,
                    "Write the app name as text, or remove the key to use the game's name.");
        take_string(o, base, "description", s.description,
                    "Write a short description as text, or remove the key to use the display name.");
        if (take_string(o, base, "backgroundColor", v, "Use \"#RRGGBB\" (e.g. \"#2B3350\") or \"transparent\".")) {
            if (v != "transparent" && !is_hex_color(v))
                error(base + "/backgroundColor", "'" + v + "' is not a colour",
                      "Use \"#RRGGBB\" (e.g. \"#2B3350\") or \"transparent\".");
            else
                s.backgroundColor = v;
        }
        if (take_string(
                o, base, "version", v,
                "Write four numbers, e.g. \"1.2.3.0\"; remove the key to derive it from the project's \"version\".")) {
            if (v.empty()) {
                // "" = derived
            } else if (!is_msix_version(v)) {
                error(base + "/version", "'" + v + "' is not a package version",
                      "An MSIX version is four numbers from 0 to 65535 separated by dots, e.g. \"1.2.3.0\". Remove the "
                      "key to derive it from "
                      "\"version\" (1.2.3 -> 1.2.3.0).");
            } else {
                s.version = v;
                if (split(v, '.')[3] != "0")
                    warn(base + "/version", "the fourth number of '" + v + "' is not 0",
                         "The Microsoft Store reserves the fourth number of the version and rejects a package where it "
                         "is not 0: use e.g. \"" +
                             split(v, '.')[0] + "." + split(v, '.')[1] + "." + split(v, '.')[2] +
                             ".0\" (a Store upload only needs the first three to grow).");
            }
        }
        if (take_string(o, base, "minVersion", v,
                        "Write four numbers, e.g. \"10.0.17763.0\" (Windows 10 version 1809).")) {
            if (!is_msix_version(v))
                error(base + "/minVersion", "'" + v + "' is not a Windows version",
                      "Write four numbers separated by dots, e.g. \"10.0.17763.0\" (Windows 10 version 1809, the "
                      "oldest the engine's player runs on).");
            else
                s.minVersion = v;
        }
        if (auto it = o.find("languages"); it != o.end() && !it->is_null()) {
            const std::string hint = "Write an array of language tags, e.g. [\"en-us\", \"es-es\"]; remove the key to "
                                     "use localization.languages.";
            if (!it->is_array()) {
                error(base + "/languages", "expected an array of strings, got " + describe_json_value(*it), hint);
            } else {
                static const std::regex re("^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$");
                std::vector<std::string> languages;
                bool ok = true;
                for (std::size_t i = 0; i < it->size(); ++i) {
                    const Json& e = (*it)[i];
                    const std::string ptr = base + "/languages/" + std::to_string(i);
                    if (!e.is_string()) {
                        error(ptr, "expected a string, got " + describe_json_value(e), hint);
                        ok = false;
                    } else if (!std::regex_match(e.get<std::string>(), re)) {
                        error(ptr, "'" + e.get<std::string>() + "' is not a language tag", hint);
                        ok = false;
                    } else {
                        languages.push_back(e.get<std::string>());
                    }
                }
                if (ok) s.languages = std::move(languages);
            }
        }
        unknown_keys(o, base,
                     names_of({"identityName", "publisher", "publisherDisplayName", "displayName", "description",
                               "backgroundColor", "version", "minVersion", "languages"}));
    }

    // buildNumber -> CFBundleVersion (iOS and macOS).
    void take_build_number(const Json& o, const std::string& base, std::string& out) {
        if (auto it = o.find("buildNumber"); it != o.end() && !it->is_null()) {
            const std::string hint =
                "CFBundleVersion is up to three whole numbers separated by dots, e.g. \"42\" or \"1.2.3\".";
            std::string v;
            bool valid = true;
            if (it->is_string())
                v = it->get<std::string>();
            else if (it->is_number_integer())
                v = std::to_string(it->get<long long>());
            else {
                error(base + "/buildNumber", "expected a string, got " + describe_json_value(*it), hint);
                valid = false;
            }
            if (valid) {
                if (!v.empty() && !is_dotted_version(v))
                    error(base + "/buildNumber", "'" + v + "' is not a build number", hint);
                else
                    out = v;
            }
        }
    }

    // vulkanPlayer (linux, android): whether the export ships the Vulkan variant of the player next to the GL one.
    void take_vulkan_player(const Json& o, const std::string& base, bool& out) {
        if (auto it = o.find("vulkanPlayer"); it != o.end() && !it->is_null()) {
            if (!it->is_boolean())
                error(base + "/vulkanPlayer", "expected true or false, got " + describe_json_value(*it),
                      "Write false to ship only the GL player; remove the key for the default, true (the Vulkan "
                      "player, which falls back to the GL one where Vulkan cannot start).");
            else
                out = it->get<bool>();
        }
    }

    // usesNonExemptEncryption -> ITSAppUsesNonExemptEncryption (iOS and macOS).
    void take_encryption_flag(const Json& o, const std::string& base, bool& out, const char* os) {
        if (auto it = o.find("usesNonExemptEncryption"); it != o.end() && !it->is_null()) {
            if (!it->is_boolean())
                error(base + "/usesNonExemptEncryption", "expected true or false, got " + describe_json_value(*it),
                      std::string("Write true only when the game uses encryption beyond what ") + os +
                          " provides (HTTPS through the system is exempt); remove the key for the default, false.");
            else
                out = it->get<bool>();
        }
    }

    void windows(const Json& o, const std::string& base, WindowsExportSettings& s) {
        take_path(o, base, "icon", s.icon);
        std::string format;
        if (take_string(o, base, "format", format, "Use \"folder\" or \"msix\".")) {
            const auto allowed = names_of({"folder", "msix"});
            if (std::find(allowed.begin(), allowed.end(), format) == allowed.end())
                error(base + "/format", "unknown format '" + format + "'", did_you_mean(format, allowed));
            else
                s.format = format;
        }
        if (const Json* m = object_member(o, base, "msix",
                                          "{\"identityName\": \"12345MyStudio.MyGame\", \"publisher\": \"CN=...\", "
                                          "\"publisherDisplayName\": \"My Studio\"}"))
            msix(*m, base + "/msix", s.msix);
        unknown_keys(o, base, names_of({"icon", "format", "msix"}));
    }

    void macos(const Json& o, const std::string& base, MacosExportSettings& s) {
        take_path(o, base, "icon", s.icon);
        take_nonempty(o, base, "category", s.category,
                      "Use an LSApplicationCategoryType such as \"public.app-category.games\" (or remove the key for "
                      "that default).");
        std::string minVersion;
        if (take_nonempty(o, base, "minimumSystemVersion", minVersion,
                          "Use a macOS version like \"11.0\" (or remove the key for that default).")) {
            if (!is_dotted_version(minVersion))
                error(base + "/minimumSystemVersion", "'" + minVersion + "' is not a macOS version",
                      "Write it as major.minor, e.g. \"11.0\" or \"13.3\".");
            else if (std::atoi(minVersion.c_str()) < 11)
                error(base + "/minimumSystemVersion", "'" + minVersion + "' is older than macOS 11.0",
                      "FactorIA's macOS player needs macOS 11.0 or newer: use \"11.0\" or higher.");
            else
                s.minimumSystemVersion = minVersion;
        }
        take_string(o, base, "copyright", s.copyright, "Write the notice as text, e.g. \"Copyright 2026 My Studio\".");
        take_build_number(o, base, s.buildNumber);
        take_encryption_flag(o, base, s.usesNonExemptEncryption, "macOS");
        if (const Json* e = object_member(o, base, "entitlements", "{\"com.apple.security.network.client\": true}"))
            entitlements(*e, base + "/entitlements", s.entitlements);
        unknown_keys(o, base,
                     names_of({"icon", "category", "minimumSystemVersion", "copyright", "buildNumber",
                               "usesNonExemptEncryption", "entitlements"}));
    }

    // export.macos.entitlements: the sandbox capabilities a game adds to its Mac App Store signature.
    void entitlements(const Json& o, const std::string& base, Json& out) {
        static const std::vector<std::string> sandboxKeys = {"com.apple.security.network.client",
                                                             "com.apple.security.network.server",
                                                             "com.apple.security.files.user-selected.read-only",
                                                             "com.apple.security.files.user-selected.read-write",
                                                             "com.apple.security.files.downloads.read-only",
                                                             "com.apple.security.files.downloads.read-write",
                                                             "com.apple.security.device.audio-input",
                                                             "com.apple.security.device.camera",
                                                             "com.apple.security.device.usb",
                                                             "com.apple.security.device.bluetooth",
                                                             "com.apple.security.personal-information.location",
                                                             "com.apple.security.print",
                                                             "com.apple.security.cs.allow-jit",
                                                             "com.apple.security.cs.disable-library-validation",
                                                             "com.apple.security.application-groups"};
        static const std::vector<std::string> owned = {
            "com.apple.security.app-sandbox", "com.apple.application-identifier", "com.apple.developer.team-identifier",
            "com.apple.security.inherit"};
        Json clean = Json::object();
        bool ok = true;
        for (auto it = o.begin(); it != o.end(); ++it) {
            const std::string key = it.key();
            const std::string ptr = base + "/" + tooling_detail::escape_token(key);
            const Json& v = it.value();
            if (key.empty() || key.find_first_of(" \t\r\n<>&\"") != std::string::npos) {
                error(ptr, "'" + key + "' is not an entitlement name",
                      "An entitlement is a reverse-DNS key such as \"com.apple.security.network.client\".");
                ok = false;
                continue;
            }
            if (std::find(owned.begin(), owned.end(), key) != owned.end()) {
                if (key == "com.apple.security.app-sandbox" && v == true) continue;  // redundant, harmless
                error(ptr, "'" + key + "' is set by sign.macos itself",
                      key == "com.apple.security.app-sandbox"
                          ? "The Mac App Store requires the sandbox: remove the key (sign.macos with distribution "
                            "\"appStore\" turns it on)."
                          : "Remove the key: sign.macos fills it in from the provisioning profile (or the nested "
                            "helper's signature).");
                ok = false;
                continue;
            }
            const bool stringArray =
                v.is_array() && std::all_of(v.begin(), v.end(), [](const Json& x) { return x.is_string(); });
            if (!(v.is_boolean() || v.is_string() || v.is_number_integer() || stringArray)) {
                error(ptr,
                      "expected true/false, a string, a whole number or an array of strings, got " +
                          describe_json_value(v),
                      "Most entitlements are booleans: \"" + key + "\": true.");
                ok = false;
                continue;
            }
            if (starts_with(key, "com.apple.security.") &&
                std::find(sandboxKeys.begin(), sandboxKeys.end(), key) == sandboxKeys.end()) {
                const std::string guess = did_you_mean(key, sandboxKeys);
                if (!guess.empty())
                    warn(ptr,
                         "'" + key +
                             "' is not a sandbox entitlement FactorIA knows; it is written to the signature as it is.",
                         guess);
            }
            clean[key] = v;
        }
        if (ok) out = std::move(clean);
    }

    void linux_(const Json& o, const std::string& base, LinuxExportSettings& s) {
        take_path(o, base, "icon", s.icon);
        if (auto it = o.find("categories"); it != o.end() && !it->is_null()) {
            const std::string hint = "Write an array of freedesktop categories, e.g. [\"Game\", \"ActionGame\"].";
            if (!it->is_array()) {
                error(base + "/categories", "expected an array of strings, got " + describe_json_value(*it), hint);
            } else {
                std::vector<std::string> cats;
                bool ok = true;
                for (std::size_t i = 0; i < it->size(); ++i) {
                    const Json& e = (*it)[i];
                    const std::string ptr = base + "/categories/" + std::to_string(i);
                    if (!e.is_string()) {
                        error(ptr, "expected a string, got " + describe_json_value(e), hint);
                        ok = false;
                    } else if (e.get<std::string>().empty() || e.get<std::string>().find(';') != std::string::npos) {
                        error(ptr, "category names must be non-empty and must not contain ';'",
                              "Each array element is one category: [\"Game\", \"ActionGame\"]; FactorIA joins them "
                              "with ';'.");
                        ok = false;
                    } else {
                        cats.push_back(e.get<std::string>());
                    }
                }
                if (ok) s.categories = std::move(cats);
            }
        }
        take_vulkan_player(o, base, s.vulkanPlayer);
        unknown_keys(o, base, names_of({"icon", "categories", "vulkanPlayer"}));
    }

    void adaptive_icon(const Json& o, const std::string& base, AndroidAdaptiveIconSettings& s) {
        take_path(o, base, "foreground", s.foreground);
        take_path(o, base, "monochrome", s.monochrome);
        std::string bg;
        if (take_string(o, base, "background", bg, "Use \"#RRGGBB\" or the project-relative path of an image.")) {
            if (bg.empty()) {
                error(base + "/background", "must not be empty",
                      "Use \"#RRGGBB\" (default \"#FFFFFF\") or the path of an image.");
            } else if (bg[0] == '#') {
                if (is_hex_color(bg))
                    s.background = bg;
                else
                    error(base + "/background", "'" + bg + "' is not a colour",
                          "Write the colour as \"#RRGGBB\", e.g. \"#202020\".");
            } else if (check_path(base + "/background", bg, false)) {
                s.background = bg;
            }
        }
        unknown_keys(o, base, names_of({"foreground", "background", "monochrome"}));
    }

    // An array of strings in obj[key]: each goes through `check` (it may rewrite the value, e.g. normalise it; returns what
    // is wrong with it, or "", and sets the hint), repeats are dropped. Nothing is stored unless every element is fine.
    template <class Check>
    void take_checked_list(const Json& obj, const std::string& base, const char* key, std::vector<std::string>& out,
                           const std::string& arrayHint, Check check) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return;
        const std::string pointer = base + "/" + key;
        if (!it->is_array()) {
            error(pointer, "expected an array of strings, got " + describe_json_value(*it), arrayHint);
            return;
        }
        std::vector<std::string> values;
        bool ok = true;
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& e = (*it)[i];
            const std::string ptr = pointer + "/" + std::to_string(i);
            if (!e.is_string()) {
                error(ptr, "expected a string, got " + describe_json_value(e), arrayHint);
                ok = false;
                continue;
            }
            std::string value = e.get<std::string>(), hint;
            if (const std::string why = check(value, hint); !why.empty()) {
                error(ptr, "'" + e.get<std::string>() + "' " + why, hint);
                ok = false;
                continue;
            }
            if (std::find(values.begin(), values.end(), value) == values.end()) values.push_back(value);
        }
        if (ok) out = std::move(values);
    }

    void steam(const Json& o, const std::string& base, SteamExportSettings& s) {
        const std::string idHint = "Use the number of your game from Steamworks (partner.steamgames.com > your app: it "
                                   "is in the store page address, store.steampowered.com/app/<number>), e.g. 480.";
        bool appIdBad = false;
        if (auto it = o.find("appId"); it != o.end() && !it->is_null()) {
            if (!it->is_number_integer() && !it->is_number_unsigned()) {
                error(base + "/appId", "expected a whole number, got " + describe_json_value(*it), idHint);
                appIdBad = true;
            } else if (!it->is_number_unsigned() &&
                       it->get<long long>() < 1) {  // before get<long long> of a huge value
                error(base + "/appId", "value " + std::to_string(it->get<long long>()) + " is not an app id", idHint);
                appIdBad = true;
            } else if (it->is_number_unsigned() && it->get<unsigned long long>() == 0) {
                error(base + "/appId", "value 0 is not an app id", idHint);
                appIdBad = true;
            } else if (it->get<unsigned long long>() > 4294967295ULL) {
                error(base + "/appId", "value " + std::to_string(it->get<unsigned long long>()) + " is not an app id",
                      idHint + " An app id is at most 4294967295.");
                appIdBad = true;
            } else {
                s.app_id = static_cast<std::uint32_t>(it->get<unsigned long long>());
            }
        }
        if (auto it = o.find("requireSteam"); it != o.end() && !it->is_null()) {
            if (!it->is_boolean()) {
                error(
                    base + "/requireSteam", "expected true or false, got " + describe_json_value(*it),
                    "Write \"requireSteam\": false to let a --release export run outside Steam, or remove the key (the "
                    "default, on for a release export that ships the Steam plugin).");
            } else {
                s.require_steam = it->get<bool>();
                if (*s.require_steam && !s.app_id && !appIdBad)
                    error(
                        base + "/requireSteam",
                        "requireSteam is true but export.steam.appId is not set: the game cannot ask Steam to start it "
                        "without its app id",
                        "Add \"appId\" next to it. " + idHint);
            }
        }
        unknown_keys(o, base, names_of({"appId", "requireSteam"}));
    }

    void web(const Json& o, const std::string& base, WebExportSettings& s) {
        take_checked_list(
            o, base, "allowedHosts", s.allowedHosts,
            "Write an array of hosts, e.g. [\"example.com\", \"*.itch.zone\"]; remove the key to run on any host.",
            [](std::string& v, std::string& hint) {
                std::string why = host_entry_problem(v, /*allowWildcard=*/true, hint, /*locationHost=*/true);
                if (why.empty()) v = to_lower(v);  // hosts are case-insensitive: one spelling, so a repeat is found
                return why;
            });
        std::string url;
        if (take_string(o, base, "fallbackUrl", url, "Write an https address, e.g. \"https://example.com/play\".")) {
            std::string hint;
            const std::string why = url.empty() ? std::string() : fallback_url_problem(url, hint);
            if (why.empty())
                s.fallbackUrl = url;
            else
                error(base + "/fallbackUrl", "'" + url + "' " + why, hint);
        }
        take_checked_list(o, base, "frameAncestors", s.frameAncestors,
                          "Write an array of origins, e.g. [\"https://itch.io\"]; remove the key to let only the "
                          "page's own origin frame "
                          "it.",
                          [](std::string& v, std::string& hint) {
                              std::string why = origin_problem(v, hint);
                              if (why.empty()) v = to_lower(v);
                              return why;
                          });
        if (const Json* x = object_member(o, base, "xr", "{\"mode\": \"vr\", \"button\": {\"text\": \"Enter VR\"}}"))
            web_xr(*x, base + "/xr", s.xr);
        unknown_keys(o, base, names_of({"allowedHosts", "fallbackUrl", "frameAncestors", "xr"}));
    }

    // One of `allowed`, or "" when it is not set.
    void take_choice(const Json& o, const std::string& base, const char* key, std::string& out,
                     const std::vector<std::string>& allowed) {
        std::string hint = "Write \"" + allowed[0] + "\" (the default)";
        for (std::size_t i = 1; i < allowed.size(); ++i) hint += " or \"" + allowed[i] + "\"";
        hint += ".";
        std::string v;
        if (!take_string(o, base, key, v, hint)) return;
        if (std::find(allowed.begin(), allowed.end(), v) == allowed.end())
            error(base + "/" + key, "unknown value '" + v + "'", did_you_mean(v, allowed) + " " + hint);
        else
            out = v;
    }

    // A number in [lowest, highest].
    void take_range(const Json& o, const std::string& base, const char* key, std::optional<double>& out, double lowest,
                    double highest, const std::string& hint) {
        const auto it = o.find(key);
        if (it == o.end() || it->is_null()) return;
        if (!it->is_number()) {
            error(base + "/" + key, "expected a number, got " + describe_json_value(*it), hint);
            return;
        }
        const double v = it->get<double>();
        if (!(v >= lowest && v <= highest))
            error(base + "/" + key, "value " + it->dump() + " is out of range", hint);
        else
            out = v;
    }

    void web_xr(const Json& o, const std::string& base, WebXrExportSettings& s) {
        take_choice(o, base, "mode", s.mode, names_of({"vr", "ar"}));
        if (const Json* b = object_member(o, base, "button", "{\"text\": \"Enter VR\", \"position\": \"center\"}")) {
            const std::string at = base + "/button";
            take_nonempty(*b, at, "text", s.buttonText,
                          "Write the button's words, or remove the key for \"Enter VR\".");
            take_nonempty(*b, at, "key", s.buttonKey,
                          "Write a key of the project's translations, or remove it to show \"text\".");
            take_nonempty(*b, at, "color", s.buttonColor, "Write a CSS colour, e.g. \"#ffffff\".");
            take_nonempty(*b, at, "background", s.buttonBackground, "Write a CSS colour, e.g. \"#000000c0\".");
            take_choice(*b, at, "position", s.buttonPosition, names_of({"bottom", "center"}));
            unknown_keys(*b, at, names_of({"text", "key", "color", "background", "position"}));
        }
        take_range(o, base, "framebufferScale", s.framebufferScale, 0.25, 2.0,
                   "Write a number from 0.25 to 2: 1 is the size the browser recommends, less is faster.");
        take_range(o, base, "foveation", s.foveation, 0.0, 1.0,
                   "Write a number from 0 (none) to 1 (the most), or remove the key to keep the browser's own.");
        unknown_keys(o, base, names_of({"mode", "button", "framebufferScale", "foveation"}));
    }

    void meshes(const Json& o, const std::string& base, MeshExportSettings& s) {
        const auto allowed = names_of({"auto", "on", "off"});
        const std::pair<const char*, std::string*> keys[] = {{"quantize", &s.quantize}, {"compress", &s.compress}};
        for (const auto& [key, field] : keys) {
            std::string v;
            if (!take_string(o, base, key, v, "Write \"auto\" (the default: the platform decides), \"on\" or \"off\"."))
                continue;
            if (std::find(allowed.begin(), allowed.end(), v) == allowed.end())
                error(base + "/" + key, "unknown value '" + v + "'",
                      did_you_mean(v, allowed) + " Write \"auto\", \"on\" or \"off\".");
            else
                *field = v;
        }
        unknown_keys(o, base, names_of({"quantize", "compress"}));
    }

    void signing(const Json& o, const std::string& base, AndroidSigningSettings& s) {
        take_path(o, base, "keystore", s.keystore, /*allowAbsolute=*/true);
        take_string(o, base, "alias", s.alias, "Write the key alias as text, e.g. \"upload\".");
        unknown_keys(o, base, names_of({"keystore", "alias"}));
        if (!s.keystore.empty() && s.alias.empty())
            warn(base + "/alias", "signing.keystore is set but signing.alias is not",
                 "Add \"alias\": \"<key alias>\" (the name you gave the key in keytool -genkeypair -alias ...); a "
                 "release build cannot be signed without it.");
        if (s.keystore.empty() && !s.alias.empty())
            warn(base + "/keystore", "signing.alias is set but signing.keystore is not",
                 "Add \"keystore\": \"<path to the .keystore or .jks file>\"; a release build cannot be signed without "
                 "it.");
    }

    void android(const Json& o, const std::string& base, AndroidExportSettings& s) {
        take_path(o, base, "icon", s.icon);
        std::string format;
        if (take_string(o, base, "format", format, "Use \"apk\", \"aab\" or \"gradle\".")) {
            const auto allowed = names_of({"apk", "aab", "gradle"});
            if (std::find(allowed.begin(), allowed.end(), format) == allowed.end())
                error(base + "/format", "unknown format '" + format + "'", did_you_mean(format, allowed));
            else
                s.format = format;
        }
        if (const Json* a = object_member(o, base, "adaptiveIcon",
                                          "{\"foreground\": \"assets/icon_fg.png\", \"background\": \"#FFFFFF\"}"))
            adaptive_icon(*a, base + "/adaptiveIcon", s.adaptiveIcon);
        take_int(o, base, "versionCode", s.versionCode, 1, 2100000000,
                 "Use a whole number from 1 up; every upload to Google Play needs a higher one. Remove the key to "
                 "derive it from \"version\" (1.2.3 -> 10203).");
        int minSdk = s.minSdk, targetSdk = s.targetSdk;
        const std::size_t errorsBefore = result.errors.size();
        take_int(o, base, "minSdk", minSdk, 26, 99, "Use an Android API level of at least 26 (Android 8.0), e.g. 26.");
        take_int(o, base, "targetSdk", targetSdk, 26, 99,
                 "Use an Android API level of at least 26; Google Play asks for the latest one (default 36).");
        if (result.errors.size() == errorsBefore) {
            if (minSdk > targetSdk)
                error(base + "/minSdk",
                      "minSdk (" + std::to_string(minSdk) + ") is higher than targetSdk (" + std::to_string(targetSdk) +
                          ")",
                      "Keep 26 <= minSdk <= targetSdk: lower minSdk or raise targetSdk.");
            else {
                s.minSdk = minSdk;
                s.targetSdk = targetSdk;
            }
        }
        if (auto it = o.find("permissions"); it != o.end() && !it->is_null()) {
            const std::string hint =
                "Write an array of Android permission names, e.g. [\"android.permission.VIBRATE\"].";
            if (!it->is_array()) {
                error(base + "/permissions", "expected an array of strings, got " + describe_json_value(*it), hint);
            } else {
                static const std::regex re("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+$");
                std::vector<std::string> perms;
                bool ok = true;
                for (std::size_t i = 0; i < it->size(); ++i) {
                    const Json& e = (*it)[i];
                    const std::string ptr = base + "/permissions/" + std::to_string(i);
                    if (!e.is_string()) {
                        error(ptr, "expected a string, got " + describe_json_value(e), hint);
                        ok = false;
                    } else if (!std::regex_match(e.get<std::string>(), re)) {
                        error(ptr, "'" + e.get<std::string>() + "' is not a permission name",
                              "Permission names are dotted, e.g. \"android.permission.VIBRATE\" or "
                              "\"com.google.android.gms.permission.AD_ID\".");
                        ok = false;
                    } else {
                        perms.push_back(e.get<std::string>());
                    }
                }
                if (ok) s.permissions = std::move(perms);
            }
        }
        if (const Json* sg =
                object_member(o, base, "signing", "{\"keystore\": \"keys/upload.keystore\", \"alias\": \"upload\"}"))
            signing(*sg, base + "/signing", s.signing);
        take_checked_list(
            o, base, "signingCerts", s.signingCerts,
            "Write an array of SHA-256 fingerprints, e.g. [\"AA:BB:...\"] (64 hex digits, colons optional).",
            [](std::string& v, std::string& hint) {
                std::string why;
                const std::string hex = normalise_sha256(v, why);
                if (hex.empty()) {
                    hint =
                        "Copy the SHA-256 certificate fingerprint: Play Console > your app > Test and release > Setup "
                        "> App signing > \"App signing key certificate\", or `keytool -list -v -keystore <file>`. It "
                        "is 32 bytes, written AA:BB:... or as 64 hex digits.";
                    return why;
                }
                v = hex;
                return std::string();
            });
        take_vulkan_player(o, base, s.vulkanPlayer);
        std::string headset;
        if (take_string(o, base, "headset", headset, "Use \"none\", \"quest\", \"pico\" or \"androidxr\".")) {
            const std::vector<std::string>& allowed = android_headsets();
            if (std::find(allowed.begin(), allowed.end(), headset) == allowed.end())
                error(base + "/headset", "unknown headset '" + headset + "'", did_you_mean(headset, allowed));
            else
                s.headset = headset == "none" ? std::string() : headset;
        }
        unknown_keys(o, base,
                     names_of({"icon", "format", "adaptiveIcon", "versionCode", "minSdk", "targetSdk", "permissions",
                               "signing", "signingCerts", "vulkanPlayer", "headset"}));
    }

    void visionos(const Json& o, const std::string& base, VisionosExportSettings& s) {
        std::string immersion;
        if (take_string(o, base, "immersion", immersion, "Use \"full\" or \"mixed\".")) {
            if (immersion == "full" || immersion == "mixed")
                s.immersion = immersion;
            else
                error(base + "/immersion", "'" + immersion + "' is not an immersion style",
                      "Use \"full\" (the game is all the player sees) or \"mixed\" (the room shows behind).");
        }
        const std::string hint = "Say in one sentence, to the player, what the game does with it.";
        take_nonempty(o, base, "handsPurpose", s.handsPurpose, hint);
        take_nonempty(o, base, "roomPurpose", s.roomPurpose, hint);
        take_nonempty(o, base, "controllersPurpose", s.controllersPurpose, hint);
        unknown_keys(o, base, names_of({"immersion", "handsPurpose", "roomPurpose", "controllersPurpose"}));
    }
    void ios(const Json& o, const std::string& base, IosExportSettings& s) {
        take_path(o, base, "icon", s.icon);
        take_hex_color(o, base, "iconBackground", s.iconBackground);
        std::string team;
        if (take_string(o, base, "teamId", team,
                        "Use the 10-character Team ID of your Apple developer account, e.g. \"ABCDE12345\".")) {
            static const std::regex re("^[A-Z0-9]{10}$");
            if (!team.empty() && !std::regex_match(team, re))
                error(base + "/teamId", "'" + team + "' is not a team ID",
                      "A Team ID is 10 capital letters and digits (developer.apple.com/account > Membership details), "
                      "e.g. \"ABCDE12345\".");
            else
                s.teamId = team;
        }
        take_build_number(o, base, s.buildNumber);
        take_encryption_flag(o, base, s.usesNonExemptEncryption, "iOS");
        if (const Json* pv = object_member(
                o, base, "privacy", "{\"accessedApis\": [{\"category\": \"DiskSpace\", \"reasons\": [\"E174.1\"]}]}"))
            privacy(*pv, base + "/privacy", s.privacy);
        unknown_keys(
            o, base,
            names_of({"icon", "iconBackground", "teamId", "buildNumber", "usesNonExemptEncryption", "privacy"}));
    }

    // An array of strings, each checked against `allowed` (when not empty) with a "did you mean"; duplicates are dropped.
    // Returns false (after recording the errors) when the array or an element is wrong.
    bool take_names(const Json& obj, const std::string& base, const char* key, const std::string& hint,
                    const std::vector<std::string>& allowed, std::vector<std::string>& out) {
        auto it = obj.find(key);
        if (it == obj.end() || it->is_null()) return true;
        if (!it->is_array()) {
            error(base + "/" + key, "expected an array of strings, got " + describe_json_value(*it), hint);
            return false;
        }
        std::vector<std::string> names;
        bool ok = true;
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& e = (*it)[i];
            const std::string ptr = base + "/" + key + "/" + std::to_string(i);
            if (!e.is_string()) {
                error(ptr, "expected a string, got " + describe_json_value(e), hint);
                ok = false;
                continue;
            }
            const std::string v = e.get<std::string>();
            if (!allowed.empty() && std::find(allowed.begin(), allowed.end(), v) == allowed.end()) {
                error(ptr, "'" + v + "' is not a value Apple accepts here", did_you_mean(v, allowed) + " " + hint);
                ok = false;
                continue;
            }
            if (std::find(names.begin(), names.end(), v) == names.end()) names.push_back(v);
        }
        if (ok) out = std::move(names);
        return ok;
    }

    // export.ios.privacy: what the game adds to the privacy manifest (the engine's own entries are always there).
    void privacy(const Json& o, const std::string& base, IosPrivacySettings& s) {
        if (auto it = o.find("tracking"); it != o.end() && !it->is_null()) {
            if (!it->is_boolean())
                error(base + "/tracking", "expected true or false, got " + describe_json_value(*it),
                      "Write true only when the app or an SDK in it tracks users (NSPrivacyTracking); the default is "
                      "false.");
            else
                s.tracking = it->get<bool>();
        }
        take_names(o, base, "trackingDomains", "Write the domains that are used to track, e.g. [\"ads.example.com\"].",
                   {}, s.trackingDomains);
        if (s.tracking && s.trackingDomains.empty())
            warn(base + "/tracking", "tracking is true but trackingDomains is empty",
                 "Apple expects the domains that connect to tracking services in trackingDomains; list them, or set "
                 "tracking back to false.");
        std::vector<std::string> categoryNames;
        for (const IosPrivacyApiCategory& c : ios_privacy_api_categories()) categoryNames.push_back(c.category);
        if (auto it = o.find("accessedApis"); it != o.end() && !it->is_null()) {
            const std::string hint = "Write [{\"category\": \"DiskSpace\", \"reasons\": [\"E174.1\"]}]; docs/MOBILE.md "
                                     "lists the categories and codes.";
            if (!it->is_array()) {
                error(base + "/accessedApis", "expected an array of objects, got " + describe_json_value(*it), hint);
            } else {
                std::vector<IosPrivacyApi> apis;
                bool ok = true;
                for (std::size_t i = 0; i < it->size(); ++i) {
                    const Json& e = (*it)[i];
                    const std::string ptr = base + "/accessedApis/" + std::to_string(i);
                    if (!e.is_object()) {
                        error(ptr, "expected an object, got " + describe_json_value(e), hint);
                        ok = false;
                        continue;
                    }
                    std::string category;
                    if (!take_nonempty(e, ptr, "category", category, "Name the API category, e.g. \"DiskSpace\".")) {
                        if (!e.contains("category"))
                            error(ptr + "/category", "missing", "Name the API category, e.g. \"DiskSpace\".");
                        ok = false;
                        continue;
                    }
                    const auto known =
                        std::find_if(ios_privacy_api_categories().begin(), ios_privacy_api_categories().end(),
                                     [&](const IosPrivacyApiCategory& c) { return c.category == category; });
                    if (known == ios_privacy_api_categories().end()) {
                        error(ptr + "/category", "'" + category + "' is not a required-reason API category",
                              did_you_mean(category, categoryNames));
                        ok = false;
                        continue;
                    }
                    const std::string reasonHint =
                        "Pick from " + join(known->reasons, ", ") + " (docs/MOBILE.md says what each one allows).";
                    IosPrivacyApi api;
                    api.category = category;
                    if (!e.contains("reasons") || !e["reasons"].is_array() || e["reasons"].empty()) {
                        error(ptr + "/reasons", "missing or empty: Apple wants at least one reason code per category",
                              reasonHint);
                        ok = false;
                        continue;
                    }
                    if (!take_names(e, ptr, "reasons", reasonHint, known->reasons, api.reasons)) {
                        ok = false;
                        continue;
                    }
                    unknown_keys(e, ptr, names_of({"category", "reasons"}));
                    apis.push_back(std::move(api));
                }
                if (ok) s.accessedApis = std::move(apis);
            }
        }
        if (auto it = o.find("collectedData"); it != o.end() && !it->is_null()) {
            const std::string hint =
                "Write [{\"type\": \"PurchaseHistory\", \"linked\": true, \"purposes\": [\"AppFunctionality\"]}].";
            if (!it->is_array()) {
                error(base + "/collectedData", "expected an array of objects, got " + describe_json_value(*it), hint);
            } else {
                std::vector<IosPrivacyCollectedData> items;
                bool ok = true;
                for (std::size_t i = 0; i < it->size(); ++i) {
                    const Json& e = (*it)[i];
                    const std::string ptr = base + "/collectedData/" + std::to_string(i);
                    if (!e.is_object()) {
                        error(ptr, "expected an object, got " + describe_json_value(e), hint);
                        ok = false;
                        continue;
                    }
                    std::string type;
                    if (!take_nonempty(e, ptr, "type", type, "Name the kind of data, e.g. \"PurchaseHistory\".")) {
                        if (!e.contains("type"))
                            error(ptr + "/type", "missing", "Name the kind of data, e.g. \"PurchaseHistory\".");
                        ok = false;
                        continue;
                    }
                    if (std::find(ios_privacy_data_types().begin(), ios_privacy_data_types().end(), type) ==
                        ios_privacy_data_types().end()) {
                        error(ptr + "/type", "'" + type + "' is not a data type of Apple's privacy manifest",
                              did_you_mean(type, ios_privacy_data_types()) + " docs/MOBILE.md lists them.");
                        ok = false;
                        continue;
                    }
                    IosPrivacyCollectedData d;
                    d.type = type;
                    for (const char* flag : {"linked", "tracking"}) {
                        auto f = e.find(flag);
                        if (f == e.end() || f->is_null()) continue;
                        if (!f->is_boolean()) {
                            error(ptr + "/" + flag, "expected true or false, got " + describe_json_value(*f), hint);
                            ok = false;
                        } else {
                            (std::string(flag) == "linked" ? d.linked : d.tracking) = f->get<bool>();
                        }
                    }
                    const std::string purposeHint = "Pick from " + join(ios_privacy_purposes(), ", ") + ".";
                    if (!e.contains("purposes") || !e["purposes"].is_array() || e["purposes"].empty()) {
                        error(ptr + "/purposes",
                              "missing or empty: Apple wants at least one purpose per collected data type",
                              purposeHint);
                        ok = false;
                    } else if (!take_names(e, ptr, "purposes", purposeHint, ios_privacy_purposes(), d.purposes)) {
                        ok = false;
                    }
                    unknown_keys(e, ptr, names_of({"type", "linked", "tracking", "purposes"}));
                    items.push_back(std::move(d));
                }
                if (ok) s.collectedData = std::move(items);
            }
        }
        unknown_keys(o, base, names_of({"tracking", "trackingDomains", "accessedApis", "collectedData"}));
    }
};

}  // namespace

ExportSettingsParse parse_export_settings(const Json& pj) {
    Reader r;
    ProjectExportSettings& s = r.result.settings;
    if (!pj.is_object()) return r.result;
    if (auto it = pj.find("version"); it != pj.end() && it->is_string()) s.projectVersion = it->get<std::string>();
    r.take_path(pj, "", "icon", s.icon);
    if (auto loc = pj.find("localization"); loc != pj.end() && loc->is_object())
        if (auto langs = loc->find("languages"); langs != loc->end() && langs->is_array())
            for (const Json& l : *langs)
                if (l.is_string() && !l.get<std::string>().empty()) s.projectLanguages.push_back(l.get<std::string>());

    auto it = pj.find("export");
    if (it == pj.end() || it->is_null()) return r.result;
    if (!it->is_object()) {
        r.error("/export", "expected an object with one entry per platform, got " + describe_json_value(*it),
                "Write it as {\"android\": {\"format\": \"aab\"}}; platforms: windows, macos, linux, android, ios.");
        return r.result;
    }
    const Json& exp = *it;
    std::vector<std::string> known(std::begin(kPlatformNames), std::end(kPlatformNames));
    known.push_back("scriptBytecode");
    known.push_back("scriptDebugInfo");
    known.push_back("exclude");
    known.push_back("secretScan");
    known.push_back("pack");
    known.push_back("protect");
    known.push_back("steam");
    known.push_back("web");
    known.push_back("meshes");
    known.push_back("keepAssetSource");
    known.push_back("licenseCheck");
    known.push_back("rayTracingShaders");
    known.push_back("visionos");
    r.unknown_keys(exp, "/export", known);
    if (auto b = exp.find("scriptBytecode"); b != exp.end() && !b->is_null()) {
        if (!b->is_boolean())
            r.error("/export/scriptBytecode", "expected true or false, got " + describe_json_value(*b),
                    "Write \"scriptBytecode\": false to ship the scripts of a --release export as plain source, or "
                    "remove the key "
                    "(the default, true, compiles them to bytecode).");
        else
            s.scriptBytecode = b->get<bool>();
    }
    if (auto b = exp.find("keepAssetSource"); b != exp.end() && !b->is_null()) {
        if (!b->is_boolean())
            r.error(
                "/export/keepAssetSource", "expected true or false, got " + describe_json_value(*b),
                "Write \"keepAssetSource\": true to ship the source info (author, licence, recipe) inside the exported "
                "asset files, or remove the key (the default, false, strips it).");
        else
            s.keepAssetSource = b->get<bool>();
    }
    if (auto m = exp.find("licenseCheck"); m != exp.end() && !m->is_null()) {
        if (!m->is_string())
            r.error("/export/licenseCheck", "expected \"error\", \"warn\" or \"off\", got " + describe_json_value(*m),
                    "Write \"licenseCheck\": \"warn\" to report licence problems without stopping the export.");
        else if (const std::string v = m->get<std::string>();
                 std::find(license_check_modes().begin(), license_check_modes().end(), v) ==
                 license_check_modes().end())
            r.error("/export/licenseCheck", "unknown value '" + v + "'",
                    did_you_mean(v, license_check_modes()) +
                        " Write \"error\" (the default: stop), \"warn\" (report and go on) or \"off\".");
        else
            s.licenseCheck = v;
    }
    if (auto m = exp.find("rayTracingShaders"); m != exp.end() && !m->is_null()) {
        const std::vector<std::string> modes{"auto", "on", "off"};
        const std::string hint =
            "Write \"auto\" (the default: when the game can turn ray tracing on), \"on\" or \"off\".";
        if (!m->is_string())
            r.error("/export/rayTracingShaders", "expected \"auto\", \"on\" or \"off\", got " + describe_json_value(*m),
                    hint);
        else if (const std::string v = m->get<std::string>(); std::find(modes.begin(), modes.end(), v) == modes.end())
            r.error("/export/rayTracingShaders", "unknown value '" + v + "'", did_you_mean(v, modes) + " " + hint);
        else
            s.rayTracingShaders = v;
    }
    if (auto b = exp.find("scriptDebugInfo"); b != exp.end() && !b->is_null()) {
        if (!b->is_boolean())
            r.error("/export/scriptDebugInfo", "expected true or false, got " + describe_json_value(*b),
                    "Write \"scriptDebugInfo\": true to keep file names and line numbers in the compiled scripts of a "
                    "--release export, false to strip them (the default for --release; the export then writes a script "
                    "map beside it), or remove the key.");
        else
            s.scriptDebugInfo = b->get<bool>();
    }
    if (auto ex = exp.find("exclude"); ex != exp.end() && !ex->is_null()) {
        const std::string hint =
            "Write a list of project-relative globs, e.g. \"exclude\": [\"store/**\", \"levels/*.tmx\"].";
        if (!ex->is_array()) {
            r.error("/export/exclude", "expected an array of glob strings, got " + describe_json_value(*ex), hint);
        } else {
            for (std::size_t i = 0; i < ex->size(); ++i) {
                const std::string ptr = "/export/exclude/" + std::to_string(i);
                if (!(*ex)[i].is_string()) {
                    r.error(ptr, "expected a glob string, got " + describe_json_value((*ex)[i]), hint);
                    continue;
                }
                std::string g = (*ex)[i].get<std::string>();
                if (g.empty())
                    r.error(ptr, "the glob is empty", hint);
                else if (r.check_path(ptr, g, false))
                    s.exclude.push_back(g);
            }
        }
    }
    if (const Json* o =
            r.object_member(exp, "/export", "secretScan",
                            "{\"allow\": [{\"path\": \"assets/data/ids.json\", \"rule\": \"high-entropy-string\"}]}")) {
        r.unknown_keys(*o, "/export/secretScan", names_of({"allow"}));
        const std::string hint =
            "Write a list of project-relative globs or objects, e.g. \"allow\": [\"data/ids.json\", {\"path\": "
            "\"data/**\", \"rule\": \"high-entropy-string\"}]; the rule names are the ones a finding prints.";
        if (auto al = o->find("allow"); al != o->end() && !al->is_null()) {
            if (!al->is_array()) {
                r.error("/export/secretScan/allow", "expected an array, got " + describe_json_value(*al), hint);
            } else {
                for (std::size_t i = 0; i < al->size(); ++i) {
                    const std::string ptr = "/export/secretScan/allow/" + std::to_string(i);
                    const Json& e = (*al)[i];
                    SecretScanAllow a;
                    if (e.is_string()) {
                        a.path = e.get<std::string>();
                    } else if (e.is_object()) {
                        r.unknown_keys(e, ptr, names_of({"path", "rule"}));
                        if (auto pv = e.find("path"); pv != e.end() && pv->is_string())
                            a.path = pv->get<std::string>();
                        else {
                            r.error(ptr + "/path", "expected the glob of the file to accept", hint);
                            continue;
                        }
                        if (auto rv = e.find("rule"); rv != e.end() && !rv->is_null()) {
                            if (!rv->is_string()) {
                                r.error(ptr + "/rule", "expected a rule name, got " + describe_json_value(*rv), hint);
                                continue;
                            }
                            a.rule = rv->get<std::string>();
                            if (!a.rule.empty() && !find_secret_scan_rule(a.rule)) {
                                std::vector<std::string> ids;
                                for (const SecretScanRule& sr : secret_scan_rules()) ids.push_back(sr.id);
                                std::string all;
                                for (const std::string& id : ids) all += (all.empty() ? "" : ", ") + id;
                                r.error(ptr + "/rule", "unknown rule '" + a.rule + "'",
                                        did_you_mean(a.rule, ids) + " The rules: " + all + ".");
                                continue;
                            }
                        }
                    } else {
                        r.error(ptr, "expected a glob string or {\"path\", \"rule\"}, got " + describe_json_value(e),
                                hint);
                        continue;
                    }
                    if (a.path.empty()) {
                        r.error(ptr, "the path glob is empty", hint);
                        continue;
                    }
                    if (r.check_path(ptr, a.path, false)) s.secretScanAllow.push_back(std::move(a));
                }
            }
        }
    }
    if (const Json* o =
            r.object_member(exp, "/export", "pack", "{\"codecs\": {\".json\": \"zstd\"}, \"useLoadOrder\": true}")) {
        r.unknown_keys(*o, "/export/pack",
                       names_of({"codec", "codecs", "directStorage", "useLoadOrder", "vendorSdks"}));
        if (auto b = o->find("useLoadOrder"); b != o->end() && !b->is_null()) {
            if (!b->is_boolean())
                r.error("/export/pack/useLoadOrder", "expected true or false, got " + describe_json_value(*b),
                        "Write \"useLoadOrder\": false to pack the files by path, or remove the key (the default, "
                        "true, packs them in "
                        "the order play sessions first read them).");
            else
                s.pack.useLoadOrder = b->get<bool>();
        }
        if (auto b = o->find("directStorage"); b != o->end() && !b->is_null()) {
            if (!b->is_boolean())
                r.error("/export/pack/directStorage", "expected true or false, got " + describe_json_value(*b),
                        "Write \"directStorage\": true to let a Windows export pack with the codec DirectStorage "
                        "reads (gdeflate) and ship its DLLs, or remove the key (the default, false).");
            else
                s.pack.directStorage = b->get<bool>();
        }
        if (auto v = o->find("vendorSdks"); v != o->end() && !v->is_null()) {
            const std::string hint = "Write \"auto\" (the default: ship each installed SDK the project's render "
                                     "settings can use), \"none\", or "
                                     "an array of ids such as [\"streamline\", \"xess\"] (" +
                                     join(vendor_sdk_ids(), ", ") + ") to ship exactly those.";
            if (v->is_string()) {
                const std::string mode = v->get<std::string>();
                if (mode == "auto" || mode == "none")
                    s.pack.vendorSdks = mode;
                else
                    r.error("/export/pack/vendorSdks", "unknown value \"" + mode + "\"",
                            hint + did_you_mean(mode, std::vector<std::string>{"auto", "none"}));
            } else if (v->is_array()) {
                s.pack.vendorSdks = "list";
                const std::vector<std::string> knownSdks = vendor_sdk_ids();
                for (std::size_t i = 0; i < v->size(); ++i) {
                    const std::string ptr = "/export/pack/vendorSdks/" + std::to_string(i);
                    if (!(*v)[i].is_string()) {
                        r.error(ptr, "expected a vendor SDK id, got " + describe_json_value((*v)[i]), hint);
                        continue;
                    }
                    const std::string id = (*v)[i].get<std::string>();
                    if (std::find(knownSdks.begin(), knownSdks.end(), id) == knownSdks.end())
                        r.error(ptr, "unknown vendor SDK \"" + id + "\"", hint + did_you_mean(id, knownSdks));
                    else if (std::find(s.pack.vendorSdkIds.begin(), s.pack.vendorSdkIds.end(), id) ==
                             s.pack.vendorSdkIds.end())
                        s.pack.vendorSdkIds.push_back(id);
                }
                if (s.pack.vendorSdkIds.empty()) s.pack.vendorSdks = "none";  // [] ships none
            } else {
                r.error("/export/pack/vendorSdks",
                        "expected \"auto\", \"none\" or an array of ids, got " + describe_json_value(*v), hint);
            }
        }
        if (auto c = o->find("codec"); c != o->end() && !c->is_null()) {
            static const std::array<std::string, 4> kChoices{"auto", "lz4", "zstd", "gdeflate"};
            const std::string hint =
                "\"auto\" (the default) picks each file type's codec; \"lz4\", \"zstd\" or \"gdeflate\" packs every "
                "file that would be compressed with that codec (export.pack.codecs still wins per extension).";
            if (!c->is_string()) {
                r.error("/export/pack/codec",
                        "expected \"auto\", \"lz4\", \"zstd\" or \"gdeflate\", got " + describe_json_value(*c), hint);
            } else if (const std::string v = c->get<std::string>();
                       std::find(kChoices.begin(), kChoices.end(), v) == kChoices.end()) {
                r.error("/export/pack/codec", "unknown pack codec \"" + v + "\"", hint + did_you_mean(v, kChoices));
            } else {
                s.pack.codec = v;
            }
        }
        if (const Json* c =
                r.object_member(*o, "/export/pack", "codecs", "{\".json\": \"zstd\", \".bin\": \"store\"}")) {
            for (auto e = c->begin(); e != c->end(); ++e) {
                const std::string ptr = "/export/pack/codecs/" + tooling_detail::escape_token(e.key());
                const std::string& ext = e.key();
                if (ext.size() < 2 || ext[0] != '.' || ext.find_first_of("/\\") != std::string::npos ||
                    ext.find('.', 1) != std::string::npos) {
                    r.error(ptr, "'" + ext + "' is not a file extension",
                            "Write the extension with its dot and nothing before it, e.g. \".json\" (a scene.json "
                            "counts as .json).");
                    continue;
                }
                std::string lower = ext;
                for (char& ch : lower) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
                if (!e->is_string()) {
                    r.error(ptr,
                            "expected \"store\", \"lz4\", \"zstd\" or \"gdeflate\", got " + describe_json_value(*e),
                            "lz4 decodes fastest, zstd packs smallest, gdeflate is for the DirectStorage reader, store "
                            "keeps the bytes as "
                            "they are.");
                    continue;
                }
                auto codec = parse_codec(e->get<std::string>());
                if (!codec.ok()) {
                    r.error(ptr, codec.error().message, codec.error().hint);
                    continue;
                }
                s.pack.codecs[lower] = codec.value();
            }
        }
    }
    if (const Json* o = r.object_member(exp, "/export", "protect", "{\"encrypt\": true, \"sign\": true}")) {
        r.unknown_keys(*o, "/export/protect", names_of({"encrypt", "sign"}));
        const struct {
            const char* key;
            const char* what;
        } kFlags[] = {
            {"encrypt",
             "Write \"encrypt\": true to encrypt game.pak in a --release export (the exe carries the key), or "
             "remove the key (the default, false, leaves the files readable)."},
            {"sign", "Write \"sign\": false to ship a --release export without a signature, or remove the key (the "
                     "default, true, signs game.pak and makes the player refuse a pack that key did not sign)."}};
        for (const auto& flag : kFlags) {
            auto b = o->find(flag.key);
            if (b == o->end() || b->is_null()) continue;
            if (!b->is_boolean()) {
                r.error(std::string("/export/protect/") + flag.key,
                        "expected true or false, got " + describe_json_value(*b), flag.what);
                continue;
            }
            if (std::string_view(flag.key) == "encrypt")
                s.protect.encrypt = b->get<bool>();
            else
                s.protect.sign = b->get<bool>();
        }
    }
    if (const Json* o = r.object_member(exp, "/export", "steam", "{\"appId\": 480, \"requireSteam\": true}"))
        r.steam(*o, "/export/steam", s.steam);
    if (const Json* o =
            r.object_member(exp, "/export", "web", "{\"allowedHosts\": [\"example.com\", \"*.itch.zone\"]}"))
        r.web(*o, "/export/web", s.web);
    if (const Json* o = r.object_member(exp, "/export", "meshes", "{\"quantize\": \"auto\", \"compress\": \"on\"}"))
        r.meshes(*o, "/export/meshes", s.meshes);
    if (const Json* o = r.object_member(exp, "/export", "windows", "{\"icon\": \"assets/icon.png\"}"))
        r.windows(*o, "/export/windows", s.windows);
    if (const Json* o = r.object_member(exp, "/export", "macos", "{\"category\": \"public.app-category.games\"}"))
        r.macos(*o, "/export/macos", s.macos);
    if (const Json* o = r.object_member(exp, "/export", "linux", "{\"categories\": [\"Game\"]}"))
        r.linux_(*o, "/export/linux", s.linux);
    if (const Json* o = r.object_member(exp, "/export", "android", "{\"format\": \"apk\"}"))
        r.android(*o, "/export/android", s.android);
    if (const Json* o = r.object_member(exp, "/export", "ios", "{\"teamId\": \"ABCDE12345\"}"))
        r.ios(*o, "/export/ios", s.ios);
    if (const Json* o = r.object_member(exp, "/export", "visionos", "{\"immersion\": \"mixed\"}"))
        r.visionos(*o, "/export/visionos", s.visionos);
    return r.result;
}

bool project_ships_steam_plugin(const std::string& projectDir, const ProjectSettings& project,
                                const std::string& platform, const std::vector<std::string>* shippedPlugins) {
    if (platform != "windows" && platform != "macos" && platform != "linux") return false;
    for (const PluginSettings& p : project.plugins) {
        const std::vector<std::string> platforms = project.plugin_platforms(p);
        if (std::find(platforms.begin(), platforms.end(), platform) == platforms.end()) continue;
        if (shippedPlugins &&
            std::find(shippedPlugins->begin(), shippedPlugins->end(), p.name) == shippedPlugins->end())
            continue;
        if (p.name == "steam") return true;
        auto folder = plugin_folder(projectDir, p);
        if (!folder.ok()) continue;
        std::error_code ec;
        if (stdfs::is_regular_file(fs::path_from_utf8(folder.value()) / "src" / "steam_loader.cpp", ec)) return true;
    }
    return false;
}

namespace {

std::optional<std::string> read_project_file(const std::string& projectDir, std::string* path) {
    const stdfs::path p = stdfs::path(projectDir.empty() ? "." : projectDir) / kProjectFileName;
    if (path) *path = p.generic_string();
    return tooling_detail::read_file(p);
}

}  // namespace

Result<ProjectExportSettings> load_export_settings(const std::string& projectDir, std::vector<std::string>* warnings) {
    std::string path;
    const auto text = read_project_file(projectDir, &path);
    if (!text)
        return make_error("Cannot read " + path + ".",
                          "Run from the project folder or pass the folder that contains factoria.json.");
    auto parsed = parse_json(*text, path);
    if (!parsed.ok()) return parsed.error();
    if (!parsed->is_object())
        return make_error(path + ": the project file must be a JSON object, got " + describe_json_value(*parsed),
                          "Start from {\"format\": \"factoria.project/1\", \"name\": \"My Game\"}.");
    ExportSettingsParse r = parse_export_settings(*parsed);
    if (warnings)
        for (const auto& w : r.warnings) warnings->push_back(w.to_string());
    if (!r.errors.empty()) {
        const ExportSettingsIssue& first = r.errors.front();
        std::string hint = first.hint;
        if (r.errors.size() > 1)
            hint += (hint.empty() ? "" : " ") + std::string("(") + std::to_string(r.errors.size() - 1) +
                    " more problem(s) in icon/export: run `factoria validate` to list them all.)";
        return make_error(issue_message(first), hint);
    }
    return std::move(r.settings);
}

// ===========================================================================
// Writing factoria.json: patch the text of `icon` and `export` only (fa/tooling/json_patch.h)
// ===========================================================================

namespace {

// Sets (or, when `now` is the default, removes) obj[key] if it changed.
template <class T>
void sync_field(Json& obj, const char* key, const T& before, const T& now, const T& def) {
    if (now == before) return;
    if (now == def)
        obj.erase(key);
    else
        obj[key] = now;
}

Json& object_at(Json& parent, const char* key) {
    if (!parent.contains(key) || !parent[key].is_object()) parent[key] = Json::object();
    return parent[key];
}

}  // namespace

Result<void> save_export_settings(const std::string& projectDir, const ProjectExportSettings& now) {
    std::string path;
    const auto fileText = read_project_file(projectDir, &path);
    if (!fileText)
        return make_error("Cannot save the export settings: " + path + " does not exist.",
                          "Create the project with `factoria new` or pass the folder that contains factoria.json.");
    const std::string& text = *fileText;
    auto parsed = parse_json(text, path);
    if (!parsed.ok())
        return make_error(
            parsed.error().message,
            "Fix the JSON syntax of factoria.json first; the export settings are not saved over a broken file.");
    if (!parsed->is_object())
        return make_error(path + ": the project file must be a JSON object, got " + describe_json_value(*parsed),
                          "Start from {\"format\": \"factoria.project/1\", \"name\": \"My Game\"}.");
    const ProjectExportSettings before = parse_export_settings(*parsed).settings;
    const ProjectExportSettings def;

    const bool iconChanged = before.icon != now.icon;

    // The new `export` object: the existing one with the changed fields updated (unknown keys stay).
    Json exp = parsed->contains("export") && (*parsed)["export"].is_object() ? (*parsed)["export"] : Json::object();
    bool exportChanged = false;
    auto finish = [&](const char* platform) {  // a platform whose fields are all defaults leaves no object behind
        exportChanged = true;
        if (exp.contains(platform) && exp[platform].is_object() && exp[platform].empty()) exp.erase(platform);
    };
    if (!(before.windows == now.windows)) {
        Json& o = object_at(exp, "windows");
        sync_field(o, "icon", before.windows.icon, now.windows.icon, def.windows.icon);
        sync_field(o, "format", before.windows.format, now.windows.format, def.windows.format);
        if (!(before.windows.msix == now.windows.msix)) {
            Json& m = object_at(o, "msix");
            const WindowsMsixSettings &b = before.windows.msix, &n = now.windows.msix, &d = def.windows.msix;
            sync_field(m, "identityName", b.identityName, n.identityName, d.identityName);
            sync_field(m, "publisher", b.publisher, n.publisher, d.publisher);
            sync_field(m, "publisherDisplayName", b.publisherDisplayName, n.publisherDisplayName,
                       d.publisherDisplayName);
            sync_field(m, "displayName", b.displayName, n.displayName, d.displayName);
            sync_field(m, "description", b.description, n.description, d.description);
            sync_field(m, "backgroundColor", b.backgroundColor, n.backgroundColor, d.backgroundColor);
            sync_field(m, "version", b.version, n.version, d.version);
            sync_field(m, "minVersion", b.minVersion, n.minVersion, d.minVersion);
            sync_field(m, "languages", b.languages, n.languages, d.languages);
            if (m.empty()) o.erase("msix");
        }
        finish("windows");
    }
    if (!(before.macos == now.macos)) {
        Json& o = object_at(exp, "macos");
        sync_field(o, "icon", before.macos.icon, now.macos.icon, def.macos.icon);
        sync_field(o, "category", before.macos.category, now.macos.category, def.macos.category);
        sync_field(o, "minimumSystemVersion", before.macos.minimumSystemVersion, now.macos.minimumSystemVersion,
                   def.macos.minimumSystemVersion);
        sync_field(o, "copyright", before.macos.copyright, now.macos.copyright, def.macos.copyright);
        sync_field(o, "buildNumber", before.macos.buildNumber, now.macos.buildNumber, def.macos.buildNumber);
        sync_field(o, "usesNonExemptEncryption", before.macos.usesNonExemptEncryption,
                   now.macos.usesNonExemptEncryption, def.macos.usesNonExemptEncryption);
        sync_field(o, "entitlements", before.macos.entitlements, now.macos.entitlements, def.macos.entitlements);
        finish("macos");
    }
    if (!(before.linux == now.linux)) {
        Json& o = object_at(exp, "linux");
        sync_field(o, "icon", before.linux.icon, now.linux.icon, def.linux.icon);
        sync_field(o, "categories", before.linux.categories, now.linux.categories, def.linux.categories);
        finish("linux");
    }
    if (!(before.android == now.android)) {
        Json& o = object_at(exp, "android");
        const AndroidExportSettings &b = before.android, &n = now.android, &d = def.android;
        sync_field(o, "icon", b.icon, n.icon, d.icon);
        sync_field(o, "format", b.format, n.format, d.format);
        if (!(b.adaptiveIcon == n.adaptiveIcon)) {
            Json& a = object_at(o, "adaptiveIcon");
            sync_field(a, "foreground", b.adaptiveIcon.foreground, n.adaptiveIcon.foreground,
                       d.adaptiveIcon.foreground);
            sync_field(a, "background", b.adaptiveIcon.background, n.adaptiveIcon.background,
                       d.adaptiveIcon.background);
            sync_field(a, "monochrome", b.adaptiveIcon.monochrome, n.adaptiveIcon.monochrome,
                       d.adaptiveIcon.monochrome);
            if (a.empty()) o.erase("adaptiveIcon");
        }
        sync_field(o, "versionCode", b.versionCode, n.versionCode, d.versionCode);
        sync_field(o, "minSdk", b.minSdk, n.minSdk, d.minSdk);
        sync_field(o, "targetSdk", b.targetSdk, n.targetSdk, d.targetSdk);
        // A Quest build has defaults of its own (headset_sdk()): there the engine's default is a choice to write down.
        if (n.headset == "quest") {
            if (b.minSdk != n.minSdk) o["minSdk"] = n.minSdk;
            if (b.targetSdk != n.targetSdk) o["targetSdk"] = n.targetSdk;
        }
        sync_field(o, "permissions", b.permissions, n.permissions, d.permissions);
        sync_field(o, "signingCerts", b.signingCerts, n.signingCerts, d.signingCerts);
        sync_field(o, "headset", b.headset, n.headset, d.headset);
        if (!(b.signing == n.signing)) {
            Json& s = object_at(o, "signing");
            sync_field(s, "keystore", b.signing.keystore, n.signing.keystore, d.signing.keystore);
            sync_field(s, "alias", b.signing.alias, n.signing.alias, d.signing.alias);
            if (s.empty()) o.erase("signing");
        }
        finish("android");
    }
    if (!(before.ios == now.ios)) {
        Json& o = object_at(exp, "ios");
        sync_field(o, "icon", before.ios.icon, now.ios.icon, def.ios.icon);
        sync_field(o, "iconBackground", before.ios.iconBackground, now.ios.iconBackground, def.ios.iconBackground);
        sync_field(o, "teamId", before.ios.teamId, now.ios.teamId, def.ios.teamId);
        sync_field(o, "buildNumber", before.ios.buildNumber, now.ios.buildNumber, def.ios.buildNumber);
        sync_field(o, "usesNonExemptEncryption", before.ios.usesNonExemptEncryption, now.ios.usesNonExemptEncryption,
                   def.ios.usesNonExemptEncryption);
        // export.ios.privacy is edited in factoria.json only: a save leaves it as it is.
        finish("ios");
    }
    if (!(before.steam == now.steam)) {
        Json& o = object_at(exp, "steam");
        if (before.steam.app_id != now.steam.app_id) {
            if (now.steam.app_id)
                o["appId"] = *now.steam.app_id;
            else
                o.erase("appId");
        }
        if (before.steam.require_steam != now.steam.require_steam) {
            if (now.steam.require_steam)
                o["requireSteam"] = *now.steam.require_steam;
            else
                o.erase("requireSteam");
        }
        finish("steam");
    }
    if (!(before.web == now.web)) {
        Json& o = object_at(exp, "web");
        sync_field(o, "allowedHosts", before.web.allowedHosts, now.web.allowedHosts, def.web.allowedHosts);
        sync_field(o, "fallbackUrl", before.web.fallbackUrl, now.web.fallbackUrl, def.web.fallbackUrl);
        sync_field(o, "frameAncestors", before.web.frameAncestors, now.web.frameAncestors, def.web.frameAncestors);
        if (!(before.web.xr == now.web.xr)) {
            const WebXrExportSettings &b = before.web.xr, &n = now.web.xr, &d = def.web.xr;
            Json& x = object_at(o, "xr");
            sync_field(x, "mode", b.mode, n.mode, d.mode);
            Json& button = object_at(x, "button");
            sync_field(button, "text", b.buttonText, n.buttonText, d.buttonText);
            sync_field(button, "key", b.buttonKey, n.buttonKey, d.buttonKey);
            sync_field(button, "color", b.buttonColor, n.buttonColor, d.buttonColor);
            sync_field(button, "background", b.buttonBackground, n.buttonBackground, d.buttonBackground);
            sync_field(button, "position", b.buttonPosition, n.buttonPosition, d.buttonPosition);
            if (button.empty()) x.erase("button");
            const auto number = [&](const char* key, const std::optional<double>& was,
                                    const std::optional<double>& is) {
                if (was == is) return;
                if (is)
                    x[key] = *is;
                else
                    x.erase(key);
            };
            number("framebufferScale", b.framebufferScale, n.framebufferScale);
            number("foveation", b.foveation, n.foveation);
            if (x.empty()) o.erase("xr");
        }
        finish("web");
    }
    if (!(before.meshes == now.meshes)) {
        Json& o = object_at(exp, "meshes");
        sync_field(o, "quantize", before.meshes.quantize, now.meshes.quantize, def.meshes.quantize);
        sync_field(o, "compress", before.meshes.compress, now.meshes.compress, def.meshes.compress);
        finish("meshes");
    }
    if (before.scriptBytecode != now.scriptBytecode) {
        sync_field(exp, "scriptBytecode", before.scriptBytecode, now.scriptBytecode, def.scriptBytecode);
        exportChanged = true;
    }
    if (before.keepAssetSource != now.keepAssetSource) {
        sync_field(exp, "keepAssetSource", before.keepAssetSource, now.keepAssetSource, def.keepAssetSource);
        exportChanged = true;
    }
    if (before.licenseCheck != now.licenseCheck) {
        sync_field(exp, "licenseCheck", before.licenseCheck, now.licenseCheck, def.licenseCheck);
        exportChanged = true;
    }
    if (before.scriptDebugInfo != now.scriptDebugInfo) {
        if (now.scriptDebugInfo)
            exp["scriptDebugInfo"] = *now.scriptDebugInfo;
        else
            exp.erase("scriptDebugInfo");
        exportChanged = true;
    }
    if (!iconChanged && !exportChanged) return {};

    std::vector<JsonPatchOp> ops;
    if (iconChanged) ops.push_back({{"icon"}, now.icon.empty() ? std::nullopt : std::optional<Json>(Json(now.icon))});
    if (exportChanged) ops.push_back({{"export"}, exp.empty() ? std::nullopt : std::optional<Json>(exp)});
    auto patched = patch_json_text(text, ops, path);
    if (!patched.ok()) return patched.error();
    std::string err;
    if (!tooling_detail::write_file(stdfs::path(path), *patched, &err))
        return make_error("Cannot write " + path + ": " + err, "Check that the folder is writable.");
    return {};
}

// ===========================================================================
// Machine settings: ~/.factoria/export.json
// ===========================================================================

ExportEnvLookup system_export_env() {
    return [](const std::string& name) -> std::string {
        const char* v = std::getenv(name.c_str());
        return v ? v : "";
    };
}

std::string machine_export_config_path(const ExportEnvLookup& env) {
    if (auto o = env("FACTORIA_EXPORT_CONFIG"); !o.empty()) return o;
    if (auto h = env("FACTORIA_HOME"); !h.empty()) return (stdfs::path(h) / "export.json").string();
#ifdef _WIN32
    if (auto h = env("USERPROFILE"); !h.empty()) return (stdfs::path(h) / ".factoria" / "export.json").string();
#else
    if (auto h = env("HOME"); !h.empty()) return (stdfs::path(h) / ".factoria" / "export.json").string();
#endif
    return ".factoria/export.json";
}

Result<MachineToolFound> find_machine_tool(const MachineTool& tool, const ExportEnvLookup& env,
                                           const std::string& configPathIn) {
    const std::string configPath = configPathIn.empty() ? machine_export_config_path(env) : configPathIn;
    const std::string where = "To set it up: download it from " + tool.download + ", then put it on PATH, set " +
                              tool.envVar + " to the executable (or its folder), or write {\"publish\": {\"" +
                              tool.configKey + "\": \"<path>\"}} in " + configPath + ".";
    const auto generic = [](const stdfs::path& p) { return p.generic_string(); };
    // `value` names the executable, or the folder that holds it. "" when there is none.
    const auto resolve = [&](const std::string& value) -> std::string {
        const stdfs::path p(tooling_detail::expand_home(value, env));
        std::error_code ec;
        if (stdfs::is_regular_file(fs::os_path(p), ec)) return generic(p);
        if (stdfs::is_directory(fs::os_path(p), ec))
            for (const std::string& name : tool.exeNames) {
#ifdef _WIN32
                const std::vector<std::string> files = {name + ".exe", name + ".cmd", name + ".bat", name};
#else
                const std::vector<std::string> files = {name};
#endif
                for (const std::string& file : files)
                    if (stdfs::is_regular_file(fs::os_path(p / file), ec)) return generic(p / file);
            }
        return {};
    };
    if (const std::string value = env(tool.envVar); !value.empty()) {
        if (std::string found = resolve(value); !found.empty()) return MachineToolFound{found, tool.envVar};
        return make_error(tool.label + ": " + tool.envVar + " is '" + value + "', which is not " + tool.tool +
                              " (it must be the executable or the folder that holds it)",
                          "Fix or unset " + tool.envVar + ". " + where);
    }
    std::error_code ec;
    if (stdfs::exists(stdfs::path(configPath), ec)) {
        auto text = tooling_detail::read_file(stdfs::path(configPath));
        auto parsed = text ? parse_json(*text, configPath)
                           : Result<Json>(Error{"Cannot read " + configPath + ".", "Check that the file is readable."});
        if (!parsed.ok())
            return make_error(tool.label + ": " + parsed.error().message,
                              "Fix the JSON of " + configPath + " (or delete it).");
        if (parsed->is_object())
            if (auto pub = parsed->find("publish"); pub != parsed->end() && pub->is_object())
                if (auto v = pub->find(tool.configKey);
                    v != pub->end() && v->is_string() && !v->get<std::string>().empty()) {
                    if (std::string found = resolve(v->get<std::string>()); !found.empty())
                        return MachineToolFound{found, "export.json"};
                    return make_error(tool.label + ": " + configPath + "#/publish/" + tool.configKey + " is '" +
                                          v->get<std::string>() + "', which is not " + tool.tool +
                                          " (it must be the executable or the folder that holds it)",
                                      "Fix or remove that entry. " + where);
                }
    }
    for (const std::string& name : tool.exeNames)
        if (std::string found = which(name); !found.empty())
            return MachineToolFound{generic(stdfs::path(found)), "PATH"};
    return make_error(tool.label + ": " + tool.tool + " was not found on this computer (not on PATH, " + tool.envVar +
                          " is not set, and " + configPath + " has no publish." + tool.configKey + ")",
                      where + " Nothing is downloaded for you.");
}

Result<MachineToolFound> find_ffmpeg(const ExportEnvLookup& env, const std::string& configPath,
                                     const std::string& installedPath) {
    auto found = find_machine_tool(
        {"ffmpeg", "ffmpeg", "FACTORIA_FFMPEG", "ffmpeg", {"ffmpeg"}, "https://ffmpeg.org/download.html"}, env,
        configPath);
    if (found.ok() || found.error().message.find("was not found on this computer") == std::string::npos) return found;
    // Not named anywhere and not on PATH: the copy `factoria setup ffmpeg` installs, when it is there.
    SetupContext context;
    context.env = env;
    std::error_code ec;
    const stdfs::path installed = stdfs::path(installedPath.empty() ? ffmpeg_install_path(context) : installedPath);
    if (stdfs::is_regular_file(fs::os_path(installed), ec))
        return MachineToolFound{installed.generic_string(), "factoria setup ffmpeg"};
    return make_error(found.error().message,
                      "Run `factoria setup ffmpeg` to download one (setup.install {\"component\":\"ffmpeg\"}). " +
                          found.error().hint);
}

namespace {

std::string config_path_or_default(const std::string& path) {
    return path.empty() ? machine_export_config_path() : path;
}

}  // namespace

Result<MachineExportConfig> load_machine_export_config(const std::string& pathIn) {
    const std::string path = config_path_or_default(pathIn);
    MachineExportConfig cfg;
    std::error_code ec;
    if (!stdfs::exists(stdfs::path(path), ec)) return cfg;
    auto text = tooling_detail::read_file(stdfs::path(path));
    if (!text)
        return make_error("Cannot read " + path + ".", "Check that the file is readable, or delete it to start over.");
    auto parsed = parse_json(*text, path);
    if (!parsed.ok())
        return make_error(
            parsed.error().message,
            "Fix the JSON syntax or delete the file; the editor's Platform settings > Android rewrites it.");
    const Json& j = *parsed;
    const std::string fix = "Expected {\"format\": \"" + std::string(kConfigFormat) +
                            "\", \"android\": {\"sdk\": \"...\", \"jdk\": \"...\", \"keystorePassword\": \"...\", "
                            "\"keyPassword\": \"...\"}}.";
    if (!j.is_object()) return make_error(path + ": expected a JSON object, got " + describe_json_value(j), fix);
    if (auto it = j.find("format"); it != j.end() && (!it->is_string() || it->get<std::string>() != kConfigFormat))
        return make_error(path + "#/format: unsupported format " + describe_json_value(*it),
                          "Use \"" + std::string(kConfigFormat) + "\" (or remove the key).");
    if (auto it = j.find("android"); it != j.end() && !it->is_null()) {
        if (!it->is_object())
            return make_error(path + "#/android: expected an object, got " + describe_json_value(*it), fix);
        auto read = [&](const char* key, std::string& out) -> Result<void> {
            auto f = it->find(key);
            if (f == it->end() || f->is_null()) return {};
            if (!f->is_string())
                return make_error(path + "#/android/" + key + ": expected a string, got " + describe_json_value(*f),
                                  fix);
            out = f->get<std::string>();
            return {};
        };
        const std::pair<const char*, std::string*> fields[] = {{"sdk", &cfg.androidSdk},
                                                               {"jdk", &cfg.androidJdk},
                                                               {"keystorePassword", &cfg.androidKeystorePassword},
                                                               {"keyPassword", &cfg.androidKeyPassword}};
        for (const auto& [key, out] : fields) {
            auto r = read(key, *out);
            if (!r.ok()) return r.error();
        }
    }
    cfg.sourcePath = path;
#ifndef _WIN32
    if (!cfg.androidKeystorePassword.empty() || !cfg.androidKeyPassword.empty()) {
        const auto perms = stdfs::status(stdfs::path(path), ec).permissions();
        if ((perms & (stdfs::perms::group_read | stdfs::perms::others_read)) != stdfs::perms::none)
            cfg.warnings.push_back(
                path + " contains Android signing passwords but other users can read it. Run: chmod 600 " + path);
    }
#endif
    return cfg;
}

Result<void> save_machine_export_config(const MachineExportConfig& cfg, const std::string& pathIn) {
    const std::string path = config_path_or_default(pathIn);
    Json j = Json::object();
    std::error_code ec;
    if (stdfs::exists(stdfs::path(path), ec)) {
        auto text = tooling_detail::read_file(stdfs::path(path));
        if (text) {
            auto parsed = parse_json(*text, path);
            if (parsed.ok() && parsed->is_object()) j = std::move(*parsed);
        }
    }
    j["format"] = kConfigFormat;
    Json android = j.contains("android") && j["android"].is_object() ? j["android"] : Json::object();
    auto put = [&](const char* key, const std::string& v) {
        if (v.empty())
            android.erase(key);
        else
            android[key] = v;
    };
    put("sdk", cfg.androidSdk);
    put("jdk", cfg.androidJdk);
    put("keystorePassword", cfg.androidKeystorePassword);
    put("keyPassword", cfg.androidKeyPassword);
    if (android.empty())
        j.erase("android");
    else
        j["android"] = android;

    const stdfs::path p(path);
    if (p.has_parent_path()) stdfs::create_directories(p.parent_path(), ec);
    {
        std::ofstream f(p, std::ios::binary | std::ios::trunc);
        if (!f) return make_error("Cannot write " + path, "Check that the folder exists and is writable.");
#ifndef _WIN32
        stdfs::permissions(p, stdfs::perms::owner_read | stdfs::perms::owner_write, ec);  // before the passwords go in
#endif
        f << dump_json(j);
        if (!f) return make_error("Cannot write " + path, "Check that the disk is not full and the file is writable.");
    }
    return {};
}

AndroidSigningSecrets resolve_android_signing_secrets(const MachineExportConfig& cfg, const ExportEnvLookup& env) {
    AndroidSigningSecrets s;
    if (auto v = env("FACTORIA_ANDROID_KEYSTORE_PASSWORD"); !v.empty()) {
        s.keystorePassword = v;
        s.keystorePasswordFrom = "FACTORIA_ANDROID_KEYSTORE_PASSWORD";
    } else if (!cfg.androidKeystorePassword.empty()) {
        s.keystorePassword = cfg.androidKeystorePassword;
        s.keystorePasswordFrom = "export.json";
    }
    if (auto v = env("FACTORIA_ANDROID_KEY_PASSWORD"); !v.empty()) {
        s.keyPassword = v;
        s.keyPasswordFrom = "FACTORIA_ANDROID_KEY_PASSWORD";
    } else if (!cfg.androidKeyPassword.empty()) {
        s.keyPassword = cfg.androidKeyPassword;
        s.keyPasswordFrom = "export.json";
    } else if (!s.keystorePassword.empty()) {
        s.keyPassword = s.keystorePassword;
        s.keyPasswordFrom = "keystore password";
    }
    return s;
}

// ===========================================================================
// Android toolchain
// ===========================================================================

Json AndroidToolchain::to_json() const {
    Json j = Json::object(
        {{"ok", ok()}, {"jdk", jdk}, {"jdkFrom", jdkFrom}, {"jdkMajor", jdkMajor}, {"sdk", sdk}, {"sdkFrom", sdkFrom}});
    j["problems"] = problems;
    j["warnings"] = warnings;
    return j;
}

namespace {

// Compares "6000.0.70f1" with "2022.3.10f1": digit runs numerically, other text as is.
bool natural_less(const std::string& a, const std::string& b) {
    std::size_t i = 0, j = 0;
    while (i < a.size() && j < b.size()) {
        if (std::isdigit(static_cast<unsigned char>(a[i])) && std::isdigit(static_cast<unsigned char>(b[j]))) {
            std::size_t ie = i, je = j;
            while (ie < a.size() && std::isdigit(static_cast<unsigned char>(a[ie]))) ++ie;
            while (je < b.size() && std::isdigit(static_cast<unsigned char>(b[je]))) ++je;
            std::string na = a.substr(i, ie - i), nb = b.substr(j, je - j);
            na.erase(0, std::min(na.find_first_not_of('0'), na.size()));
            nb.erase(0, std::min(nb.find_first_not_of('0'), nb.size()));
            if (na.size() != nb.size()) return na.size() < nb.size();
            if (na != nb) return na < nb;
            i = ie;
            j = je;
        } else {
            if (a[i] != b[j]) return a[i] < b[j];
            ++i;
            ++j;
        }
    }
    return (a.size() - i) < (b.size() - j);
}

// A path whose segments may be "*": every existing match, newest version first.
void expand_pattern(const stdfs::path& done, std::vector<stdfs::path> rest, std::vector<std::string>& out) {
    std::error_code ec;
    if (rest.empty()) {
        if (stdfs::exists(done, ec)) out.push_back(done.string());
        return;
    }
    const stdfs::path head = rest.front();
    rest.erase(rest.begin());
    if (head.string() != "*") {
        expand_pattern(done / head, std::move(rest), out);
        return;
    }
    std::vector<std::string> names;
    for (const auto& e : stdfs::directory_iterator(done, ec))
        if (e.is_directory(ec)) names.push_back(e.path().filename().string());
    std::sort(names.begin(), names.end(),
              [](const std::string& a, const std::string& b) { return natural_less(b, a); });
    for (const std::string& n : names) expand_pattern(done / n, rest, out);
}

std::vector<std::string> expand_candidate(const std::string& pattern) {
    std::vector<std::string> out;
    if (pattern.empty()) return out;
    // Path components: "/" "Applications" "Unity" ... (or "C:" "\\" "Program Files" ... on Windows); "*" expands.
    const stdfs::path pat(pattern);
    auto it = pat.begin();
    if (it == pat.end()) return out;
    const stdfs::path first = *it;
    std::vector<stdfs::path> parts(++it, pat.end());
    expand_pattern(first, std::move(parts), out);
    return out;
}

using tooling_detail::expand_home;

bool is_dir(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_directory(p, ec);
}
bool is_file(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_regular_file(p, ec);
}

constexpr int kMinJdk = 17;

// "" when `dir` is a JDK of Java 17+; otherwise what is wrong with it. `exists` tells whether the folder is there.
std::string jdk_issue(const std::string& dir, int& major, bool& exists) {
    major = 0;
    exists = is_dir(dir);
    if (!exists) return "'" + dir + "' does not exist.";
    const stdfs::path root(dir);
    if (!is_file(root / "bin" / "java") && !is_file(root / "bin" / "java.exe"))
        return "'" + dir +
               "' has no bin/java, so it is not a JDK folder (it must be the folder that contains bin/, lib/ and "
               "release).";
    if (!is_file(root / "bin" / "javac") && !is_file(root / "bin" / "javac.exe"))
        return "'" + dir + "' is a Java runtime without javac; Gradle needs a full JDK.";
    major = jdk_major_version(dir);
    if (major == 0)
        return "Cannot tell the Java version of '" + dir + "': its 'release' file is missing or has no JAVA_VERSION.";
    if (major < kMinJdk)
        return "'" + dir + "' is Java " + std::to_string(major) + "; the Android Gradle plugin needs Java " +
               std::to_string(kMinJdk) + " or newer.";
    return {};
}

// "" when `dir` looks like an Android SDK.
std::string sdk_issue(const std::string& dir, bool& exists) {
    exists = is_dir(dir);
    if (!exists) return "'" + dir + "' does not exist.";
    const stdfs::path root(dir);
    if (!is_dir(root / "platform-tools") && !is_dir(root / "platforms") && !is_dir(root / "licenses"))
        return "'" + dir +
               "' does not look like an Android SDK (it has no platform-tools, platforms or licenses folder).";
    return {};
}

// One folder to try. `explicitEntry` marks the folders the user named (the config file, an environment variable): when
// one of them is not usable the toolchain says so, with `fix` telling how to correct it.
struct Entry {
    std::string path;
    std::string from;
    std::string label;  // "The JDK folder in ~/.factoria/export.json", "JAVA_HOME"
    std::string fix;
    bool explicitEntry = false;
};

void add_explicit(std::vector<Entry>& v, const std::string& path, const std::string& from, const std::string& label,
                  const std::string& fix) {
    if (!path.empty()) v.push_back({path, from, label, fix, true});
}

void add_candidates(std::vector<Entry>& v, const std::vector<AndroidToolchainCandidate>& list) {
    for (const auto& c : list)
        for (const std::string& p : expand_candidate(c.path)) v.push_back({p, c.from, {}, {}, false});
}

// Picks the first usable entry. `issueOf` returns "" for a usable folder (and sets `exists`/`major`).
struct Pick {
    const Entry* chosen = nullptr;
    int chosenMajor = 0;
    const Entry* unusable = nullptr;  // the first folder that exists but does not qualify, to show it
    int unusableMajor = 0;
    std::string unusableIssue;
    std::vector<std::string> explicitIssues;  // one sentence per configured folder that does not qualify
};

template <class IssueFn>
Pick pick_entry(const std::vector<Entry>& entries, IssueFn issueOf) {
    Pick pick;
    for (const Entry& e : entries) {
        int major = 0;
        bool exists = false;
        const std::string issue = issueOf(e.path, major, exists);
        if (issue.empty()) {
            pick.chosen = &e;
            pick.chosenMajor = major;
            break;
        }
        if (e.explicitEntry) pick.explicitIssues.push_back(e.label + " is not usable: " + issue + " " + e.fix);
        if (exists && !pick.unusable) {
            pick.unusable = &e;
            pick.unusableMajor = major;
            pick.unusableIssue = issue;
        }
    }
    return pick;
}

}  // namespace

int jdk_major_version(const std::string& jdkDir) {
    auto text = tooling_detail::read_file(stdfs::path(jdkDir) / "release");
    if (!text) return 0;
    for (const std::string& line : split(*text, '\n')) {
        const std::string_view l = trim(line);
        if (l.rfind("JAVA_VERSION=", 0) != 0) continue;
        std::string v(l.substr(13));
        v.erase(std::remove(v.begin(), v.end(), '"'), v.end());
        if (v.empty() || !std::isdigit(static_cast<unsigned char>(v[0]))) return 0;
        int first = std::atoi(v.c_str());
        if (first == 1) {  // "1.8.0_392" -> 8
            const std::size_t dot = v.find('.');
            return dot == std::string::npos ? 1 : std::atoi(v.c_str() + dot + 1);
        }
        return first;
    }
    return 0;
}

AndroidToolchainSearch default_android_toolchain_search(const ExportEnvLookup& envLookup) {
    AndroidToolchainSearch s;
    if (envLookup) s.env = envLookup;
    const ExportEnvLookup& env = s.env;
    std::string home = env("HOME");
    if (home.empty()) home = env("USERPROFILE");
    [[maybe_unused]] auto under = [&](const char* rel) {
        return home.empty() ? std::string() : (stdfs::path(home) / rel).string();
    };
    // What `factoria setup android` installs (fa/tooling/setup.h) comes first: the user asked FactorIA to provide it.
    const stdfs::path factoriaHome = factoria_home(env);
    s.jdk.push_back({(factoriaHome / "android" / "jdk").string(), "FactorIA"});
    s.sdk.push_back({(factoriaHome / "android" / "sdk").string(), "FactorIA"});
#if defined(__APPLE__)
    s.jdk.push_back({"/Applications/Android Studio.app/Contents/jbr/Contents/Home", "Android Studio"});
    if (!home.empty())
        s.jdk.push_back({under("Applications/Android Studio.app/Contents/jbr/Contents/Home"), "Android Studio"});
    s.jdk.push_back({"/Applications/Unity/Hub/Editor/*/PlaybackEngines/AndroidPlayer/OpenJDK", "Unity Hub"});
    if (!home.empty()) s.sdk.push_back({under("Library/Android/sdk"), "default location"});
    s.sdk.push_back({"/Applications/Unity/Hub/Editor/*/PlaybackEngines/AndroidPlayer/SDK", "Unity Hub"});
#elif defined(_WIN32)
    std::string programFiles = env("ProgramFiles");
    if (programFiles.empty()) programFiles = "C:\\Program Files";
    s.jdk.push_back({(stdfs::path(programFiles) / "Android" / "Android Studio" / "jbr").string(), "Android Studio"});
    s.jdk.push_back({(stdfs::path(programFiles) / "Unity" / "Hub" / "Editor" / "*" / "Editor" / "Data" /
                      "PlaybackEngines" / "AndroidPlayer" / "OpenJDK")
                         .string(),
                     "Unity Hub"});
    if (auto local = env("LOCALAPPDATA"); !local.empty())
        s.sdk.push_back({(stdfs::path(local) / "Android" / "Sdk").string(), "default location"});
    s.sdk.push_back({(stdfs::path(programFiles) / "Unity" / "Hub" / "Editor" / "*" / "Editor" / "Data" /
                      "PlaybackEngines" / "AndroidPlayer" / "SDK")
                         .string(),
                     "Unity Hub"});
#else
    s.jdk.push_back({"/opt/android-studio/jbr", "Android Studio"});
    if (!home.empty()) s.jdk.push_back({under("android-studio/jbr"), "Android Studio"});
    s.jdk.push_back({"/snap/android-studio/current/android-studio/jbr", "Android Studio"});
    if (!home.empty())
        s.jdk.push_back({under("Unity/Hub/Editor/*/Editor/Data/PlaybackEngines/AndroidPlayer/OpenJDK"), "Unity Hub"});
    if (!home.empty()) s.sdk.push_back({under("Android/Sdk"), "default location"});
    if (!home.empty())
        s.sdk.push_back({under("Unity/Hub/Editor/*/Editor/Data/PlaybackEngines/AndroidPlayer/SDK"), "Unity Hub"});
#endif
    return s;
}

AndroidToolchain find_android_toolchain(const MachineExportConfig& config, const AndroidToolchainSearch& search) {
    AndroidToolchain tc;
    const ExportEnvLookup env = search.env ? search.env : system_export_env();
    const std::string configFile = config.sourcePath.empty() ? "~/.factoria/export.json" : config.sourcePath;
    const std::string editor = "Platform settings > Android in the editor";

    // ---- JDK -------------------------------------------------------------------------------------------------
    {
        std::vector<Entry> entries;
        add_explicit(entries, expand_home(config.androidJdk, env), "config", "The JDK folder in " + configFile,
                     "Fix or clear it in " + editor + " or in " + configFile + ".");
        add_explicit(entries, expand_home(env("JAVA_HOME"), env), "JAVA_HOME", "JAVA_HOME",
                     "Fix or unset JAVA_HOME, or choose the JDK in " + editor + ".");
        add_candidates(entries, search.jdk);
        const Pick pick = pick_entry(entries, jdk_issue);
        if (pick.chosen) {
            tc.jdk = pick.chosen->path;
            tc.jdkFrom = pick.chosen->from;
            tc.jdkMajor = pick.chosenMajor;
            for (const std::string& w : pick.explicitIssues)
                tc.warnings.push_back(w + " Using the " + pick.chosen->from + " JDK at '" + pick.chosen->path +
                                      "' instead.");
        } else {
            tc.problems = pick.explicitIssues;
            if (pick.unusable) {
                tc.jdk = pick.unusable->path;
                tc.jdkFrom = pick.unusable->from;
                tc.jdkMajor = pick.unusableMajor;
                if (!pick.unusable->explicitEntry)
                    tc.problems.push_back("The JDK found at '" + pick.unusable->path + "' (" + pick.unusable->from +
                                          ") is not usable: " + pick.unusableIssue);
            }
            tc.problems.push_back(
                "No JDK " + std::to_string(kMinJdk) +
                " or newer found. Quickest: run `factoria setup android` (the command `setup.install` does the same), "
                "which downloads a JDK and the Android SDK for you. Or install Android Studio (it bundles a JDK) or a "
                "JDK " +
                std::to_string(kMinJdk) + "+ (https://adoptium.net), then point FactorIA at it: " + editor +
                ", \"android\": {\"jdk\": \"<folder>\"} in " + configFile +
                ", or the JAVA_HOME environment variable. The folder is the one that contains bin/java and release.");
        }
    }

    // ---- SDK -------------------------------------------------------------------------------------------------
    {
        std::vector<Entry> entries;
        const std::string fixSdk = "Fix or clear it in " + editor + " or in " + configFile + ".";
        add_explicit(entries, expand_home(config.androidSdk, env), "config", "The SDK folder in " + configFile, fixSdk);
        add_explicit(entries, expand_home(env("ANDROID_HOME"), env), "ANDROID_HOME", "ANDROID_HOME",
                     "Fix or unset ANDROID_HOME, or choose the SDK in " + editor + ".");
        add_explicit(entries, expand_home(env("ANDROID_SDK_ROOT"), env), "ANDROID_SDK_ROOT", "ANDROID_SDK_ROOT",
                     "Fix or unset ANDROID_SDK_ROOT, or choose the SDK in " + editor + ".");
        add_candidates(entries, search.sdk);
        const Pick pick =
            pick_entry(entries, [](const std::string& dir, int&, bool& exists) { return sdk_issue(dir, exists); });
        if (pick.chosen) {
            tc.sdk = pick.chosen->path;
            tc.sdkFrom = pick.chosen->from;
            for (const std::string& w : pick.explicitIssues)
                tc.warnings.push_back(w + " Using the SDK at '" + pick.chosen->path + "' (" + pick.chosen->from +
                                      ") instead.");
            if (!is_file(stdfs::path(pick.chosen->path) / "licenses" / "android-sdk-license"))
                tc.warnings.push_back(
                    "The Android SDK at '" + pick.chosen->path +
                    "' has no accepted license (licenses/android-sdk-license): Gradle cannot download a "
                    "missing SDK platform until you accept the licenses. Run `factoria setup android` (it shows the "
                    "license and records it once you "
                    "agree), `sdkmanager --licenses` (cmdline-tools/<revision>/bin) or open Android Studio's SDK "
                    "Manager.");
        } else {
            tc.problems.insert(tc.problems.end(), pick.explicitIssues.begin(), pick.explicitIssues.end());
            if (pick.unusable) {
                tc.sdk = pick.unusable->path;
                tc.sdkFrom = pick.unusable->from;
                if (!pick.unusable->explicitEntry)
                    tc.problems.push_back("The folder found at '" + pick.unusable->path + "' (" + pick.unusable->from +
                                          ") is not usable: " + pick.unusableIssue);
            }
            tc.problems.push_back("No Android SDK found. Quickest: run `factoria setup android` (the command "
                                  "`setup.install` does the same), which downloads the SDK "
                                  "and a JDK for you. Or install Android Studio (its SDK Manager downloads the SDK) or "
                                  "the command-line tools "
                                  "(https://developer.android.com/studio#command-line-tools-only, then `sdkmanager "
                                  "\"platform-tools\"`), then point FactorIA at the "
                                  "SDK folder: " +
                                  editor + ", \"android\": {\"sdk\": \"<folder>\"} in " + configFile +
                                  ", or the ANDROID_HOME environment variable.");
        }
    }
    return tc;
}

}  // namespace fa
