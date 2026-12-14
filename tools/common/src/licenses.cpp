#include "fa/tooling/licenses.h"

#include <vector>

#include "fa/core/strings.h"

namespace fa {

namespace {

//                    id                 name                                           known attrib commercial shareAlike noDerivs
// OFL-1.1 shareAlike=false: only a modified font must stay under the OFL, bundling one in a game does not. GPL and LGPL are
// shareAlike: a game that links GPL code is itself under the GPL.
const std::vector<LicenseInfo>& table() {
    static const std::vector<LicenseInfo> t = {
        {"CC0-1.0", "Creative Commons Zero 1.0 Universal (public domain dedication)", true, false, true, false, false},
        {"CC-BY-3.0", "Creative Commons Attribution 3.0", true, true, true, false, false},
        {"CC-BY-4.0", "Creative Commons Attribution 4.0 International", true, true, true, false, false},
        {"CC-BY-SA-3.0", "Creative Commons Attribution-ShareAlike 3.0", true, true, true, true, false},
        {"CC-BY-SA-4.0", "Creative Commons Attribution-ShareAlike 4.0 International", true, true, true, true, false},
        {"CC-BY-NC-4.0", "Creative Commons Attribution-NonCommercial 4.0 International", true, true, false, false,
         false},
        {"CC-BY-NC-SA-4.0", "Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International", true, true,
         false, true, false},
        {"CC-BY-ND-4.0", "Creative Commons Attribution-NoDerivatives 4.0 International", true, true, true, false, true},
        {"OFL-1.1", "SIL Open Font License 1.1", true, true, true, false, false},
        {"MIT", "MIT License", true, true, true, false, false},
        {"Apache-2.0", "Apache License 2.0", true, true, true, false, false},
        {"BSD-2-Clause", "BSD 2-Clause License", true, true, true, false, false},
        {"BSD-3-Clause", "BSD 3-Clause License", true, true, true, false, false},
        {"Zlib", "zlib License", true, false, true, false, false},
        {"Unlicense", "The Unlicense (public domain)", true, false, true, false, false},
        {"GPL-3.0-only", "GNU General Public License v3.0 only", true, true, true, true, false},
        {"LGPL-3.0-only", "GNU Lesser General Public License v3.0 only", true, true, true, true, false},
    };
    return t;
}

Error too_long(const std::string& where, const char* what) {
    return Error{where + ": " + what + " is too long (at most 1000 characters)",
                 "Keep it to a sentence or two; longer notes go in `notes`."};
}

}  // namespace

std::span<const LicenseInfo> known_licenses() { return table(); }

std::vector<std::string> known_license_ids() {
    std::vector<std::string> ids;
    for (const LicenseInfo& l : table()) ids.push_back(l.id);
    return ids;
}

bool is_license_ref(std::string_view id) {
    constexpr std::string_view prefix = "LicenseRef-";
    if (id.size() <= prefix.size() || id.substr(0, prefix.size()) != prefix) return false;
    for (char c : id.substr(prefix.size())) {
        const bool ok =
            (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.' || c == '-';
        if (!ok) return false;
    }
    return true;
}

std::optional<LicenseInfo> license_info(std::string_view id) {
    for (const LicenseInfo& l : table())
        if (l.id == id) return l;
    if (is_license_ref(id)) {
        LicenseInfo l;
        l.id = std::string(id);
        l.name = "A licence of its own (" + std::string(id) + ")";
        l.known = false;
        return l;
    }
    return std::nullopt;
}

Result<void> validate_license_id(std::string_view id, const std::string& pointer) {
    if (license_info(id)) return {};
    const std::vector<std::string> ids = known_license_ids();
    std::string message = pointer + ": '" + std::string(id) + "' is not an SPDX licence id the engine knows";
    std::string hint;
    if (id.substr(0, 11) == "LicenseRef-")
        hint = "A LicenseRef- id is followed by letters, digits, '.' or '-' (LicenseRef-Proprietary, "
               "LicenseRef-MyStudio-Pack).";
    else
        hint = did_you_mean(id, ids) +
               " For a licence that is not in the list write LicenseRef-<name> (LicenseRef-Proprietary for a purchased "
               "asset), and put its terms in `license`.";
    return Error{message, hint};
}

Result<void> validate_provenance_extras(const Json& provenance, const std::string& pointer) {
    if (!provenance.is_object())
        return Error{pointer + ": expected an object", "Write a provenance record as {\"origin\": ...}."};
    for (const char* key : {"licenseId", "caption", "attribution"}) {
        auto it = provenance.find(key);
        if (it == provenance.end() || it->is_null()) continue;
        const std::string where = pointer + "/" + key;
        if (!it->is_string())
            return Error{where + ": expected a string, got " + describe_json_value(*it),
                         std::string("Write ") + key + " as text, or remove the key."};
        const std::string& v = it->get<std::string>();
        if (v.empty()) return Error{where + ": is empty", "Remove the key, or give it a value."};
        if (!is_valid_utf8(v)) return Error{where + ": is not valid UTF-8", "Write the text as UTF-8."};
        if (std::string_view(key) == "licenseId") {
            if (auto r = validate_license_id(v, where); !r) return r.error();
        } else if (v.size() > 1000) {
            return too_long(where, key);
        }
    }
    // `tags`: short words assets.search matches (at most 32, each 1 to 40 characters of valid UTF-8).
    if (auto it = provenance.find("tags"); it != provenance.end() && !it->is_null()) {
        const std::string where = pointer + "/tags";
        if (!it->is_array())
            return Error{where + ": expected a list of strings, got " + describe_json_value(*it),
                         "Write tags as [\"forest\", \"night\"], or remove the key."};
        if (it->size() > 32)
            return Error{where + ": has " + std::to_string(it->size()) + " tags; the most is 32",
                         "Keep the few words someone would search for."};
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& t = (*it)[i];
            const std::string at = where + "/" + std::to_string(i);
            if (!t.is_string())
                return Error{at + ": expected a string, got " + describe_json_value(t), "Write each tag as text."};
            const std::string& v = t.get<std::string>();
            if (v.empty() || v.size() > 40)
                return Error{at + ": a tag has 1 to 40 characters, this one has " + std::to_string(v.size()),
                             "Use a short word or two: \"forest\", \"low-poly\"."};
            if (!is_valid_utf8(v)) return Error{at + ": is not valid UTF-8", "Write the tag as UTF-8."};
        }
    }
    return {};
}

}  // namespace fa
