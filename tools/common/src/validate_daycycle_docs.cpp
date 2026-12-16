// project.validate for day cycle documents (`*.daycycle.json`, docs/OUTDOORS.md, "`*.daycycle.json`"): every problem of a file is an
// error with its JSON pointer and the fix. The game's own parser (parse_daycycle) has the last word on the form; this file checks first
// what it does not or says without a pointer: a curve name that does not exist (with "did you mean"), a key outside the hours 0..24,
// a value a field cannot take (a negative light, cloud coverage above 1). Keys out of order and a day that does not join up at
// midnight are warnings: the game sorts the keys and plays the day as written.
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/time_of_day.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_daycycle_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const bool topBuild = it.depth() == 0 && it->path().filename() == "build";
        if (it->is_directory(ec) &&
            (topBuild || it->path().filename() == "node_modules" || starts_with(it->path().filename().string(), "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = stdfs::relative(it->path(), projectDir, ec).generic_string();
        if (ends_with(to_lower(rel), ".daycycle.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

struct Range {
    double lo, hi;
    const char* what;
};

// The values a curve may hold (the range of the SceneSettings or Light field it drives), or nullptr for a colour curve.
const Range* value_range(const std::string& name) {
    static const Range intensity{0.0, 1000.0, "a light intensity from 0 up"};
    static const Range density{0.0, 10.0, "a fog density from 0 to 10"};
    static const Range exposure{0.0, 16.0, "a sky exposure from 0 to 16"};
    static const Range unit{0.0, 1.0, "a value from 0 to 1"};
    if (name == "sunIntensity" || name == "moonIntensity") return &intensity;
    if (name == "fogDensity") return &density;
    if (name == "skyExposure") return &exposure;
    if (name == "cloudCoverage" || name == "skyStars") return &unit;
    return nullptr;
}

// The [position, value] pairs of a curve as written (the plain list, or the object's "keys"); empty when it has another form (the
// parser reports that).
const Json* key_list(const Json& curve) {
    if (curve.is_array()) return &curve;
    if (curve.is_object() && curve.contains("keys") && curve["keys"].is_array()) return &curve["keys"];
    return nullptr;
}

void check_one(const std::string& rel, const Json& json, std::vector<ValidationIssue>& errors,
               std::vector<ValidationIssue>& warnings) {
    if (!json.is_object()) return;  // parse_daycycle says it
    if (json.contains("curves") && json["curves"].is_object()) {
        const auto& names = daycycle_curve_names();
        for (auto it = json["curves"].begin(); it != json["curves"].end(); ++it) {
            const std::string name = it.key();
            const std::string ptr = "/curves/" + name;
            if (std::find(names.begin(), names.end(), name) == names.end()) {
                errors.push_back({rel, ptr, std::format("'{}' is not a curve a day cycle has.", name),
                                  did_you_mean(name, names) + " The curves are: " + join(names, ", ") + "."});
                continue;
            }
            const Json* keys = key_list(*it);
            const Range* range = value_range(name);
            if (it->is_number() && range) {
                const double v = it->get<double>();
                if (v < range->lo || v > range->hi)
                    errors.push_back(
                        {rel, ptr,
                         std::format("The value {} is outside {}..{} ({}).", v, range->lo, range->hi, range->what),
                         "Write a value inside that range."});
                continue;
            }
            if (!keys) continue;
            double prev = -1.0, firstHour = 0, firstValue = 0, lastHour = 0, lastValue = 0;
            bool haveFirst = false, outOfOrder = false;
            for (std::size_t i = 0; i < keys->size(); ++i) {
                const Json& k = (*keys)[i];
                if (!k.is_array() || k.size() != 2 || !k[0].is_number()) continue;  // the parser reports the form
                const std::string kp = ptr + (it->is_object() ? "/keys/" : "/") + std::to_string(i);
                const double hour = k[0].get<double>();
                if (!std::isfinite(hour) || hour < 0.0 || hour > 24.0) {
                    errors.push_back({rel, kp + "/0", std::format("The key is at hour {}, outside 0..24.", hour),
                                      "The x axis of a day cycle curve is the hour of the day: 0 is midnight, 12 noon, "
                                      "24 midnight again."});
                    continue;
                }
                if (range && k[1].is_number()) {
                    const double v = k[1].get<double>();
                    if (!(v >= range->lo && v <= range->hi))
                        errors.push_back(
                            {rel, kp + "/1",
                             std::format("The value {} is outside {}..{} ({}).", v, range->lo, range->hi, range->what),
                             "Write a value inside that range."});
                }
                if (hour < prev) outOfOrder = true;
                prev = std::max(prev, hour);
                if (k[1].is_number()) {  // only well-formed keys count for the join check below
                    if (!haveFirst) {
                        firstHour = hour;
                        firstValue = k[1].get<double>();
                        haveFirst = true;
                    }
                    lastHour = hour;
                    lastValue = k[1].get<double>();
                }
            }
            if (outOfOrder)
                warnings.push_back({rel, ptr, "The keys are not in order of hour.",
                                    "The game sorts them, but a list written in order is easier to read and edit."});
            else if (range && haveFirst && std::abs(firstValue - lastValue) > 1e-6 && firstHour <= 0.0 &&
                     lastHour >= 24.0)
                warnings.push_back({rel, ptr,
                                    std::format("The value at hour 0 ({}) is not the one at hour 24 ({}), so the day "
                                                "jumps at midnight.",
                                                firstValue, lastValue),
                                    "Give the keys at 0 and 24 the same value for a day that joins up."});
        }
    }
    if (json.contains("events") && json["events"].is_array()) {
        const Json& ev = json["events"];
        for (std::size_t i = 0; i < ev.size(); ++i) {
            if (!ev[i].is_object() || !ev[i].contains("hour") || !ev[i]["hour"].is_number()) continue;
            const double h = ev[i]["hour"].get<double>();
            if (!(h >= 0.0 && h < 24.0))
                errors.push_back({rel, "/events/" + std::to_string(i) + "/hour",
                                  std::format("The event is at hour {}, outside 0 up to (not including) 24.", h),
                                  "Write the hour of the day, 18.5 is half past six in the evening."});
        }
    }
}

}  // namespace

void check_daycycle_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings) {
    for (const std::string& rel : list_daycycle_documents(projectDir)) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The day cycle cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty()
                                  ? "Fix the JSON syntax; schemas/daycycle.schema.json describes the format."
                                  : json.error().hint});
            continue;
        }
        const std::size_t before = errors.size();
        check_one(rel, *json, errors, warnings);
        if (errors.size() != before) continue;  // the game's parser would stop at the first of these too
        auto doc = parse_daycycle(*json, rel);
        if (!doc.ok())
            errors.push_back({rel, "", doc.error().message,
                              doc.error().hint.empty() ? "Fix the day cycle (docs/OUTDOORS.md, "
                                                         "schemas/daycycle.schema.json)."
                                                       : doc.error().hint});
    }
}

}  // namespace fa::assets_detail
