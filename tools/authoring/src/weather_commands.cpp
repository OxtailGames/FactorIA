// weather.create (docs/OUTDOORS.md, "Weather"): writes a weather state document (*.weather.json) that starts from one of the built-in
// states. The document is checked with the game's own parser (parse_weather_state) before anything is written, so the file always
// loads; an existing file is only replaced with `overwrite`. Checking the project's files is project.validate.
#include <cmath>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/weather.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round3(float v) { return std::round(double(v) * 1000.0) / 1000.0; }

// The document of a built-in state: every value it sets, so the file shows what there is to edit.
Json document_of(const WeatherState& s) {
    Json j = Json::object();
    j["version"] = 1;
    if (s.cloudCoverage) j["cloudCoverage"] = round3(*s.cloudCoverage);
    if (s.cloudDensity) j["cloudDensity"] = round3(*s.cloudDensity);
    j["fogDensity"] = round3(s.fogDensity);
    if (s.fogColor) j["fogColor"] = Json::array({round3(s.fogColor->r), round3(s.fogColor->g), round3(s.fogColor->b)});
    if (s.wind) j["wind"] = Json::array({round3(s.wind->x), round3(s.wind->y), round3(s.wind->z)});
    if (s.windSpeed) j["windSpeed"] = round3(*s.windSpeed);
    if (s.windGust) j["windGust"] = round3(*s.windGust);
    j["sunDim"] = round3(s.sunDim);
    j["exposure"] = round3(s.exposure);
    j["precipitation"] = round3(s.precipitation);
    static const char* const kinds[] = {"none", "rain", "snow", "dust"};
    j["precipitationKind"] = kinds[int(s.precipitationKind)];
    j["wetness"] = round3(s.wetness);
    j["snowCover"] = round3(s.snowCover);
    j["puddles"] = round3(s.puddles);
    j["lightning"] = round3(s.lightning);
    return j;
}

}  // namespace

void register_weather_authoring_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"weather.create", "Write a new weather state file (*.weather.json) that starts from a built-in state.",
         "Creates the document that Weather.state (or a schedule or pool entry) names (docs/OUTDOORS.md, \"Weather\"): "
         "targets for cloud cover, fog, wind, sun dimming, precipitation, wetness, snow, puddles and lightning. "
         "`preset` is the built-in state to start from: rain (default), clear, cloudy, storm, snow, fog or sandstorm. "
         "The document is checked with the game's own parser and nothing is written if it fails. It refuses to replace "
         "a file unless `overwrite` is true. Result: {path, preset, keys}. Then edit the values with fs.edit (an "
         "`ambience` clip, `ambienceVolume` and `thunder` clips can be added), set Weather.state to the path and run "
         "project.validate. Example: weather.create "
         "{\"path\":\"assets/weather/monsoon.weather.json\",\"preset\":\"storm\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The weather state file (.weather.json), inside the project (absolute paths need writeAnywhere)."},
               "preset":{"type":"string","enum":["clear","cloudy","rain","storm","snow","fog","sandstorm"],"default":"rain","description":"The built-in state whose values the file starts with."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."}}})"),
         false, "scene"},
        [](const Json& a) {
            if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
                throw CommandError("invalid_argument", "Missing 'path'.",
                                   "Pass the file, e.g. \"assets/weather/monsoon.weather.json\".");
            const std::string path = resolve_caller_project_path(a["path"].get<std::string>(), "weather.create");
            if (!ends_with(to_lower(path), ".weather.json"))
                throw CommandError(
                    "invalid_argument", "'" + path + "' is not a weather state file name.",
                    "Weather state files end in .weather.json, e.g. assets/weather/monsoon.weather.json.");
            std::string name = "rain";
            if (a.contains("preset") && !a["preset"].is_null()) {
                if (!a["preset"].is_string())
                    throw CommandError("invalid_argument",
                                       "'preset' must be the name of a built-in state, got " +
                                           describe_json_value(a["preset"]) + ".",
                                       did_you_mean(a["preset"].dump(), builtin_weather_state_names()) +
                                           " The presets are: " + join(builtin_weather_state_names(), ", ") + ".");
                name = a["preset"].get<std::string>();
            }
            const auto state = builtin_weather_state(name);
            if (!state)
                throw CommandError("invalid_argument", "'" + name + "' is not a built-in weather state.",
                                   did_you_mean(name, builtin_weather_state_names()) +
                                       " The presets are: " + join(builtin_weather_state_names(), ", ") + ".");
            if (fs::exists(path) && !a.value("overwrite", false))
                throw CommandError("invalid_argument", "'" + path + "' already exists.",
                                   "Pass overwrite: true to replace it, or edit it with fs.edit.");
            const Json json = document_of(*state);
            auto doc = parse_weather_state(json, path);
            if (!doc.ok()) throw CommandError("invalid_argument", doc.error().message, doc.error().hint);
            if (auto w = fs::write_text(path, dump_json(json, JsonFormat{})); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_weather_cache();
            Json keys = Json::array();
            for (auto it = json.begin(); it != json.end(); ++it)
                if (it.key() != "version") keys.push_back(it.key());
            return Json::object({{"path", path}, {"preset", name}, {"keys", keys}});
        });
    declare_command_capabilities(I.commands, {{"weather.create", capability_sets::writes_project()}});
}

}  // namespace fa
