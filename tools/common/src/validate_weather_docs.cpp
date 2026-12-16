// project.validate for weather state documents (`*.weather.json`, docs/OUTDOORS.md, "Weather"): every problem of a file is an error
// with its JSON pointer and the fix. The game's own parser (parse_weather_state) has the last word on the form; this file checks first
// what it says without a pointer or does not know: unknown keys, a value of the wrong type or outside its range, a bad
// `precipitationKind`, and the clips the ambience keys name (they must exist). A state that says something that cannot do what it
// reads like (rain that falls nothing, a precipitation with kind none) is a warning. It never indexes a value before checking its type:
// a malformed document gives errors, never an exception.
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/weather.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_weather_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = fs::os_path(fs::path_from_utf8(projectDir));
    if (!stdfs::is_directory(root, ec)) return out;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        const bool topBuild = it.depth() == 0 && name == "build";
        if (it->is_directory(ec) && (topBuild || name == "node_modules" || starts_with(name, "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        std::string generic = rel;
        std::replace(generic.begin(), generic.end(), '\\', '/');
        if (ends_with(to_lower(generic), ".weather.json")) out.push_back(generic);
    }
    std::sort(out.begin(), out.end());
    return out;
}

struct NumberKey {
    const char* name;
    double lo, hi;
    const char* what;
};

// The numeric keys of a state and the range the parser accepts for each.
const NumberKey kNumberKeys[] = {
    {"cloudCoverage", 0, 1, "a cloud cover from 0 (clear sky) to 1 (overcast)"},
    {"cloudDensity", 0, 1, "a cloud density from 0 to 1"},
    {"fogDensity", 0, 10, "a fog density from 0 to 10 (it is added to the scene's fog)"},
    {"windSpeed", 0, 1000, "a speed in metres per second from 0 to 1000"},
    {"windGust", 0, 1, "a gust strength from 0 to 1"},
    {"precipitation", 0, 1, "how much falls, from 0 to 1"},
    {"wetness", 0, 1, "a wetness target from 0 to 1"},
    {"snowCover", 0, 1, "a snow cover target from 0 to 1"},
    {"puddles", 0, 1, "a puddle target from 0 to 1"},
    {"lightning", 0, 120, "flashes per minute from 0 to 120"},
    {"sunDim", 0, 1, "how much the sun and the moon are dimmed, from 0 to 1"},
    {"exposure", -4, 4, "stops of sky exposure from -4 to 4"},
};

// The keys of the ambience that the runtime parser may not know yet: checked here, hidden from the parser.
const char* const kAmbienceKeys[] = {"ambience", "ambienceVolume", "thunder"};

const std::vector<std::string>& precipitation_kinds() {
    static const std::vector<std::string> names = {"none", "rain", "snow", "dust"};
    return names;
}

std::vector<std::string> all_keys() {
    std::vector<std::string> keys = {"version", "fogColor", "wind", "precipitationKind"};
    for (const NumberKey& k : kNumberKeys) keys.push_back(k.name);
    for (const char* k : kAmbienceKeys) keys.push_back(k);
    return keys;
}

bool inside_project(const std::string& p) {
    if (p.empty() || p.front() == '/' || p.front() == '\\' || p.find(':') != std::string::npos) return false;
    std::string slashed = p;
    std::replace(slashed.begin(), slashed.end(), '\\', '/');
    for (const std::string& part : split(slashed, '/'))
        if (part == "..") return false;
    return true;
}

// The path as it is on disk when it differs from `path` only by upper and lower case in some part ("" when every part is exact,
// or a part cannot be listed). A file system that ignores case (Windows, macOS) finds it either way, Linux and Android do not.
std::string on_disk_case(const std::string& projectDir, const std::string& path) {
    stdfs::path dir = fs::os_path(fs::path_from_utf8(projectDir));
    std::string actual;
    bool differs = false;
    for (const std::string& part : split(path, '/')) {
        if (part.empty() || part == ".") continue;
        std::error_code ec;
        std::string found;
        bool exact = false;
        for (const auto& e : stdfs::directory_iterator(dir, ec)) {
            const std::string name = fs::path_to_utf8(e.path().filename());
            if (name == part) {
                exact = true;
                found = name;
                break;
            }
            if (found.empty() && iequals(name, part)) found = name;
        }
        if (ec || found.empty()) return {};
        differs = differs || !exact;
        actual += (actual.empty() ? "" : "/") + found;
        dir /= fs::os_path(fs::path_from_utf8(found));
    }
    return differs ? actual : std::string();
}

// A clip the document names: it must be an audio file of the project.
void check_clip(const std::string& projectDir, const std::string& rel, const std::string& pointer, const Json& value,
                std::vector<ValidationIssue>& errors, std::vector<ValidationIssue>& warnings) {
    if (!value.is_string()) {
        errors.push_back({rel, pointer, "A clip is the project path of an audio file, written as text.",
                          "Write a path such as \"assets/audio/rain_loop.ogg\"."});
        return;
    }
    const std::string path = value.get<std::string>();
    if (path.empty()) {
        errors.push_back(
            {rel, pointer, "The clip path is empty.", "Write the project path of an audio file, or remove the key."});
        return;
    }
    if (path.find('\\') != std::string::npos) {
        errors.push_back(
            {rel, pointer, std::format("'{}' has a backslash: project paths are written with forward slashes.", path),
             "Write the path with '/', e.g. \"assets/audio/rain_loop.ogg\" (a backslash path only works on Windows)."});
        return;
    }
    if (!inside_project(path)) {
        errors.push_back({rel, pointer, std::format("'{}' is not a path inside the project.", path),
                          "Write a project-relative path with forward slashes, e.g. \"assets/audio/rain_loop.ogg\"."});
        return;
    }
    std::error_code ec;
    const stdfs::path full = fs::os_path(fs::path_from_utf8(projectDir) / fs::path_from_utf8(path));
    if (!stdfs::exists(full, ec)) {
        std::string hint = "Create or import the file, or fix the path (project-relative, forward slashes).";
        const stdfs::path parent = full.parent_path();
        if (stdfs::is_directory(parent, ec)) {
            std::vector<std::string> names;
            for (const auto& e : stdfs::directory_iterator(parent, ec))
                names.push_back(fs::path_to_utf8(e.path().filename()));
            const std::string leaf =
                path.substr(path.find_last_of('/') == std::string::npos ? 0 : path.find_last_of('/') + 1);
            const std::string m = closest_match(leaf, names);
            if (!m.empty()) {
                const std::size_t slash = path.find_last_of('/');
                hint = "Did you mean '" + (slash == std::string::npos ? m : path.substr(0, slash + 1) + m) + "'?";
            }
        }
        errors.push_back({rel, pointer, std::format("The audio clip '{}' does not exist.", path), hint});
        return;
    }
    if (asset_type_of(path) != "audio")
        errors.push_back({rel, pointer, std::format("'{}' is not an audio file the engine plays.", path),
                          "Use a .wav, .ogg, .mp3 or .qoa file."});
    if (const std::string actual = on_disk_case(projectDir, path); !actual.empty())
        warnings.push_back(
            {rel, pointer,
             std::format("'{}' is '{}' on disk: the letter case differs, so it loads on Windows and macOS and "
                         "is not found on Linux or Android.",
                         path, actual),
             std::format("Write the path exactly as on disk: \"{}\".", actual)});
}

void check_one(const std::string& projectDir, const std::string& rel, const Json& json,
               std::vector<ValidationIssue>& errors, std::vector<ValidationIssue>& warnings) {
    if (!json.is_object()) return;  // parse_weather_state says it
    const std::vector<std::string> keys = all_keys();
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            errors.push_back({rel, "/" + it.key(), std::format("Unknown key '{}'.", it.key()),
                              did_you_mean(it.key(), keys) + " A weather state has: " + join(keys, ", ") + "."});
    for (const NumberKey& k : kNumberKeys) {
        const auto it = json.find(k.name);
        if (it == json.end()) continue;
        const std::string ptr = std::string("/") + k.name;
        if (!it->is_number()) {
            errors.push_back(
                {rel, ptr, std::format("\"{}\" must be a number ({}).", k.name, k.what), "Write a number, e.g. 0.5."});
            continue;
        }
        const double v = it->get<double>();
        if (!std::isfinite(v) || v < k.lo || v > k.hi)
            errors.push_back({rel, ptr, std::format("The value {} is outside {}..{} ({}).", v, k.lo, k.hi, k.what),
                              "Write a value inside that range."});
    }
    if (const auto it = json.find("precipitationKind"); it != json.end()) {
        const auto& names = precipitation_kinds();
        if (!it->is_string())
            errors.push_back({rel, "/precipitationKind", "\"precipitationKind\" must be text.",
                              "Write one of: " + join(names, ", ") + "."});
        else if (std::find(names.begin(), names.end(), it->get<std::string>()) == names.end())
            errors.push_back(
                {rel, "/precipitationKind", std::format("'{}' is not a kind of precipitation.", it->get<std::string>()),
                 did_you_mean(it->get<std::string>(), names) + " The kinds are: " + join(names, ", ") + "."});
    }
    if (const auto it = json.find("ambienceVolume"); it != json.end()) {
        if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() < 0 || it->get<double>() > 1)
            errors.push_back({rel, "/ambienceVolume", "\"ambienceVolume\" must be a number from 0 to 1.",
                              "Write the loudness of the ambience, 1 is the clip as it is."});
    }
    if (const auto it = json.find("ambience"); it != json.end())
        check_clip(projectDir, rel, "/ambience", *it, errors, warnings);
    if (const auto it = json.find("thunder"); it != json.end()) {
        if (!it->is_array())
            errors.push_back({rel, "/thunder", "\"thunder\" must be a list of audio file paths.",
                              "Write [\"assets/audio/thunder1.ogg\", \"assets/audio/thunder2.ogg\"]."});
        else
            for (std::size_t i = 0; i < it->size(); ++i)
                check_clip(projectDir, rel, "/thunder/" + std::to_string(i), (*it)[i], errors, warnings);
    }

    // Warnings: a state that reads like something it does not do.
    auto number_of = [&](const char* key) {
        const auto it = json.find(key);
        return it != json.end() && it->is_number() ? it->get<double>() : 0.0;
    };
    const auto kind = json.find("precipitationKind");
    const bool kindText = kind != json.end() && kind->is_string();
    const std::string kindName = kindText ? kind->get<std::string>() : std::string();
    if (kindName == "none" && number_of("precipitation") > 0)
        warnings.push_back({rel, "/precipitationKind",
                            "\"precipitation\" is above 0 but \"precipitationKind\" is \"none\", so nothing falls.",
                            "Set the kind to rain, snow or dust, or set \"precipitation\" to 0."});
    else if ((kindName == "rain" || kindName == "snow" || kindName == "dust") && number_of("precipitation") <= 0)
        warnings.push_back({rel, "/precipitationKind",
                            std::format("\"precipitationKind\" is \"{}\" but \"precipitation\" is 0 or missing, so "
                                        "nothing falls.",
                                        kindName),
                            "Add \"precipitation\" (0..1), e.g. 0.6, or remove the kind."});
    if (const auto it = json.find("thunder");
        it != json.end() && it->is_array() && !it->empty() && number_of("lightning") <= 0)
        warnings.push_back({rel, "/thunder", "The state has thunder clips but \"lightning\" is 0, so they never play.",
                            "Set \"lightning\" (flashes per minute, e.g. 4) or remove \"thunder\"."});
    if (const auto it = json.find("ambienceVolume"); it != json.end() && json.find("ambience") == json.end())
        warnings.push_back({rel, "/ambienceVolume", "\"ambienceVolume\" has no \"ambience\" clip to set the volume of.",
                            "Add an \"ambience\" clip or remove \"ambienceVolume\"."});
    if (json.empty() || (json.size() == 1 && json.contains("version")))
        warnings.push_back(
            {rel, "", "The state sets nothing, so entering it changes nothing.",
             "Add keys such as cloudCoverage, precipitation or windSpeed (docs/OUTDOORS.md, \"Weather\")."});
}

}  // namespace

bool path_inside_project(const std::string& path) { return inside_project(path); }

void check_weather_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                             std::vector<ValidationIssue>& warnings) {
    for (const std::string& rel : list_weather_documents(projectDir)) {
        auto text = tooling_detail::read_file(fs::os_path(fs::path_from_utf8(projectDir) / fs::path_from_utf8(rel)));
        if (!text) {
            errors.push_back({rel, "", "The weather state cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty()
                                  ? "Fix the JSON syntax; schemas/weather.schema.json describes the format."
                                  : json.error().hint});
            continue;
        }
        const std::size_t before = errors.size();
        check_one(projectDir, rel, *json, errors, warnings);
        if (errors.size() != before) continue;       // the game's parser would stop at the first of these too
        auto doc = parse_weather_state(*json, rel);  // the parser has the last word (e.g. at most 16 thunder clips)
        if (!doc.ok())
            errors.push_back({rel, "", doc.error().message,
                              doc.error().hint.empty() ? "Fix the weather state (docs/OUTDOORS.md, "
                                                         "schemas/weather.schema.json)."
                                                       : doc.error().hint});
    }
}

}  // namespace fa::assets_detail
