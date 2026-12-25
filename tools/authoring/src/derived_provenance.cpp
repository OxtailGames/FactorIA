// The assets.json record of a file made out of other asset files: a wheel split out of a model, a recording of a mesh.
// It states about who made it what the records of those files state, and nothing they do not.
#include <algorithm>
#include <cstddef>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

std::string record_text(const Json& record, const char* key) {
    const auto it = record.find(key);
    return it != record.end() && it->is_string() ? it->get<std::string>() : std::string();
}

void add_distinct(std::vector<std::string>& list, const std::string& value) {
    if (!value.empty() && std::find(list.begin(), list.end(), value) == list.end()) list.push_back(value);
}

}  // namespace

void inherit_provenance(Json& provenance, const std::vector<std::string>& inputs) {
    std::vector<Json> records;  // one per input file; {} for a file with no record
    for (const std::string& input : inputs) {
        if (!fs::exists(input)) continue;  // a built-in shape or a mesh a script made: not a file
        const Json entry = assets::entry(input);
        const auto it = entry.find("provenance");
        records.push_back(it != entry.end() && it->is_object() ? *it : Json::object());
    }
    if (records.empty()) return;

    std::vector<std::string> origins, ids;
    bool anyAi = false, allSaidNotAi = true, sameId = true;
    for (const Json& r : records) {
        const std::string origin = record_text(r, "origin");
        add_distinct(origins, origin.empty() ? std::string("imported") : origin);
        const auto ai = r.find("ai");
        const bool said = ai != r.end() && ai->is_boolean();
        anyAi = anyAi || (said && ai->get<bool>());
        allSaidNotAi = allSaidNotAi && said && !ai->get<bool>();
        const std::string id = record_text(r, "licenseId");
        add_distinct(ids, id);
        if (id.empty() && !record_text(r, "license").empty()) sameId = false;
    }
    const bool generated = std::find(origins.begin(), origins.end(), "generated") != origins.end();
    provenance["origin"] = origins.size() == 1 ? origins.front() : generated ? "generated" : "imported";
    if (anyAi)
        provenance["ai"] = true;
    else if (allSaidNotAi)
        provenance["ai"] = false;

    // One license id only when every license stated is that one; else the licenses are listed as words.
    const bool oneId = sameId && ids.size() == 1;
    if (oneId) provenance["licenseId"] = ids.front();
    std::vector<std::string> licenses;
    for (const Json& r : records) {
        const std::string text = record_text(r, "license");
        add_distinct(licenses, !text.empty() || oneId ? text : record_text(r, "licenseId"));
    }
    if (!licenses.empty()) provenance["license"] = join(licenses, "; ");

    for (const char* key : {"author", "attribution", "source", "provider", "model"}) {
        std::vector<std::string> values;
        for (const Json& r : records) add_distinct(values, record_text(r, key));
        if (!values.empty()) provenance[key] = join(values, "; ");
    }
    std::string date;
    for (const Json& r : records) date = std::max(date, record_text(r, "date"));
    if (!date.empty()) provenance["date"] = date;
}

}  // namespace fa
