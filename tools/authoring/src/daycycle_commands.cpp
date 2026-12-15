// daycycle.create (docs/OUTDOORS.md, "`*.daycycle.json`"): writes a day cycle document from a named preset. The preset is checked with
// the game's own parser (parse_daycycle) before anything is written, so the file always loads; an existing file is only replaced with
// `overwrite`. Reading a cycle back is timeofday.evaluate (runtime), checking the project's files is project.validate.
#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/time_of_day.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

struct Preset {
    const char* name;
    const char* about;
    const char* json;
};

// Every curve starts and ends on the same value, so the day joins up at midnight.
const Preset kPresets[] = {
    {"temperate", "A mild day: sunrise about 6, sunset about 19, a dark blue night, a thin morning haze.",
     R"({"version":1,"curves":{
        "sunIntensity":[[0,0],[5.5,0],[7,1],[17,1],[19,0],[24,0]],
        "sunColor":[[0,"#ffffff"],[6,"#ff9a5a"],[9,"#fff4e0"],[17,"#fff4e0"],[19,"#ff7a3a"],[24,"#ffffff"]],
        "moonIntensity":[[0,0.25],[5,0.25],[7,0],[18,0],[20,0.25],[24,0.25]],
        "moonColor":[[0,"#a8b8e8"],[24,"#a8b8e8"]],
        "ambientLight":[[0,"#080c18"],[5.5,"#101830"],[7,"#506080"],[12,"#8090b0"],[17,"#7080a0"],[19,"#504860"],[21,"#101830"],[24,"#080c18"]],
        "fogColor":[[0,"#101828"],[6,"#c0a090"],[9,"#b0c4d8"],[17,"#b0c4d8"],[19,"#c08060"],[21,"#101828"],[24,"#101828"]],
        "fogDensity":[[0,0.02],[8,0.008],[17,0.008],[21,0.02],[24,0.02]]},
      "events":[{"hour":6,"name":"dawn"},{"hour":12,"name":"noon"},{"hour":19,"name":"dusk"},{"hour":22,"name":"night"}]})"},
    {"desert", "A hard, dry day: a white-hot noon, little fog, a clear cold night full of stars.",
     R"({"version":1,"curves":{
        "sunIntensity":[[0,0],[5.5,0],[6.5,1.2],[12,1.6],[17.5,1.2],[18.5,0],[24,0]],
        "sunColor":[[0,"#ffe0b0"],[6,"#ffa860"],[9,"#fff0d0"],[12,"#ffffff"],[16,"#fff0d0"],[18.5,"#ff7040"],[24,"#ffe0b0"]],
        "moonIntensity":[[0,0.35],[5,0.35],[6.5,0],[18,0],[19.5,0.35],[24,0.35]],
        "moonColor":[[0,"#c8d0f0"],[24,"#c8d0f0"]],
        "ambientLight":[[0,"#101828"],[6,"#403848"],[8,"#a08868"],[12,"#c0a078"],[17,"#a08060"],[19,"#483838"],[21,"#101828"],[24,"#101828"]],
        "fogColor":[[0,"#202838"],[6,"#e0a070"],[10,"#e8d0a8"],[17,"#e8d0a8"],[19,"#d08050"],[22,"#202838"],[24,"#202838"]],
        "fogDensity":[[0,0.004],[24,0.004]],
        "cloudCoverage":[[0,0.05],[24,0.05]],
        "skyStars":[[0,1],[5,1],[6.5,0],[18.5,0],[20,1],[24,1]]},
      "events":[{"hour":6,"name":"dawn"},{"hour":12,"name":"noon"},{"hour":18.5,"name":"dusk"}]})"},
    {"arctic",
     "A low, long-lit sun that never gets high: pale blue light, a long dusk, dense cold fog, a green-tinted night.",
     R"({"version":1,"curves":{
        "sunIntensity":[[0,0],[8,0],[10,0.6],[12,0.7],[14,0.6],[16,0],[24,0]],
        "sunColor":[[0,"#ffd0b0"],[9,"#ffb090"],[12,"#e8f0ff"],[15,"#ffb090"],[24,"#ffd0b0"]],
        "moonIntensity":[[0,0.3],[7,0.3],[10,0],[14,0],[17,0.3],[24,0.3]],
        "moonColor":[[0,"#b0d8e8"],[24,"#b0d8e8"]],
        "ambientLight":[[0,"#101c28"],[8,"#203848"],[12,"#7090a8"],[16,"#283c50"],[24,"#101c28"]],
        "fogColor":[[0,"#182430"],[10,"#a8c0d0"],[14,"#a8c0d0"],[17,"#182430"],[24,"#182430"]],
        "fogDensity":[[0,0.03],[12,0.02],[24,0.03]],
        "cloudCoverage":[[0,0.5],[24,0.5]],
        "skyStars":[[0,1],[8,0.6],[10,0],[14,0],[16,0.6],[18,1],[24,1]]},
      "events":[{"hour":10,"name":"dawn"},{"hour":16,"name":"dusk"}]})"},
    {"alien",
     "A strange world: a violet sun, a green night ambient, a thick coloured fog and a bright, dense starfield.",
     R"({"version":1,"curves":{
        "sunIntensity":[[0,0],[5,0],[7,0.9],[17,0.9],[19,0],[24,0]],
        "sunColor":[[0,"#c070ff"],[6,"#ff60c0"],[9,"#d0a0ff"],[17,"#d0a0ff"],[19,"#ff4090"],[24,"#c070ff"]],
        "moonIntensity":[[0,0.5],[5,0.5],[7,0],[17,0],[19,0.5],[24,0.5]],
        "moonColor":[[0,"#60ffb0"],[24,"#60ffb0"]],
        "ambientLight":[[0,"#08281c"],[6,"#402050"],[12,"#6050a0"],[18,"#402050"],[24,"#08281c"]],
        "fogColor":[[0,"#103828"],[6,"#a05090"],[12,"#7060c0"],[18,"#a05090"],[24,"#103828"]],
        "fogDensity":[[0,0.04],[12,0.025],[24,0.04]],
        "skyExposure":[[0,1.4],[12,0.9],[24,1.4]],
        "skyStars":[[0,1],[5,1],[7,0.2],[17,0.2],[19,1],[24,1]]},
      "events":[{"hour":6,"name":"dawn"},{"hour":19,"name":"dusk"}]})"}};

std::vector<std::string> preset_names() {
    std::vector<std::string> out;
    for (const Preset& p : kPresets) out.push_back(p.name);
    return out;
}

}  // namespace

void register_daycycle_authoring_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"daycycle.create", "Write a new day cycle file (*.daycycle.json) from a preset.",
         "Creates the document that a TimeOfDay names in its `cycle` field (docs/OUTDOORS.md, \"`*.daycycle.json`\"): "
         "curves "
         "over the 24 hours for the sun and moon light, ambient light, fog and stars, and named events. `preset` is "
         "temperate (default: a mild day, sunrise about 6, sunset about 19), desert (a hard bright noon, a clear night "
         "full of stars), arctic (a low short-lived sun, dense cold fog) or alien (violet sun, green night, coloured "
         "fog). "
         "The preset is checked with the game's own parser and nothing is written if it fails. It refuses to replace a "
         "file unless `overwrite` is true. Result: {path, preset, curves, events}. Then set TimeOfDay.cycle to the "
         "path "
         "and read what it gives with timeofday.evaluate; edit the curves with fs.edit and run project.validate. "
         "Example: daycycle.create {\"path\":\"assets/cycles/forest.daycycle.json\",\"preset\":\"temperate\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The day cycle file (.daycycle.json), inside the project (absolute paths need writeAnywhere)."},
               "preset":{"type":"string","enum":["temperate","desert","arctic","alien"],"default":"temperate","description":"The starting curves: temperate, desert, arctic or alien."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."}}})"),
         false, "scene"},
        [](const Json& a) {
            if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
                throw CommandError("invalid_argument", "Missing 'path'.",
                                   "Pass the file, e.g. \"assets/cycles/forest.daycycle.json\".");
            const std::string path = resolve_caller_project_path(a["path"].get<std::string>(), "daycycle.create");
            if (!ends_with(to_lower(path), ".daycycle.json"))
                throw CommandError("invalid_argument", "'" + path + "' is not a day cycle file name.",
                                   "Day cycle files end in .daycycle.json, e.g. assets/cycles/forest.daycycle.json.");
            std::string name = "temperate";
            if (a.contains("preset") && !a["preset"].is_null()) {
                if (!a["preset"].is_string())
                    throw CommandError("invalid_argument",
                                       "'preset' must be the name of a preset, got " +
                                           describe_json_value(a["preset"]) + ".",
                                       did_you_mean(a["preset"].dump(), preset_names()) +
                                           " The presets are: " + join(preset_names(), ", ") + ".");
                name = a["preset"].get<std::string>();
            }
            const Preset* preset = nullptr;
            for (const Preset& p : kPresets)
                if (name == p.name) preset = &p;
            if (!preset)
                throw CommandError("invalid_argument", "'" + name + "' is not a day cycle preset.",
                                   did_you_mean(name, preset_names()) +
                                       " The presets are: " + join(preset_names(), ", ") + ".");
            if (fs::exists(path) && !a.value("overwrite", false))
                throw CommandError("invalid_argument", "'" + path + "' already exists.",
                                   "Pass overwrite: true to replace it, or edit it with fs.edit.");
            auto json = parse_json(preset->json, preset->name);
            FA_ASSERT(json.ok(), "invalid built-in day cycle preset");
            auto doc = parse_daycycle(*json, path);
            if (!doc.ok()) throw CommandError("invalid_argument", doc.error().message, doc.error().hint);
            if (auto w = fs::write_text(path, dump_json(*json, JsonFormat{})); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_daycycle_cache();
            Json curves = Json::array();
            for (const std::string& c : daycycle_curve_names())
                if ((*json)["curves"].contains(c)) curves.push_back(c);
            return Json::object(
                {{"path", path}, {"preset", name}, {"curves", curves}, {"events", (*json)["events"].size()}});
        });
    declare_command_capabilities(I.commands, {{"daycycle.create", capability_sets::writes_project()}});
}

}  // namespace fa
