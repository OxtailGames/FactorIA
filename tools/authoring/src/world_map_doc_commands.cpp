// biomes.create and worldmap.create (docs/BIG_WORLDS_WORLDMAP.md): write the two documents of "Worlds from a painted map". Each document is
// built as the data the game reads (BiomesDoc, WorldMapDoc), checked with the game's own parser and only then written, so the file always
// loads; an existing file is replaced only with `overwrite`, and `dryRun` reports what would be written and writes nothing. worldmap.create
// also writes a blank (a gentle island) 16-bit elevation picture next to the document when no `elevation` is named, so the World Map
// section of the editor has something to paint on.
#include <algorithm>
#include <cmath>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/world_map_doc.h"

namespace fa {

namespace {

constexpr const char* kBiomesSuffix = ".biomes.json";
constexpr const char* kWorldMapSuffix = ".worldmap.json";
constexpr int kDefaultResolution = 129;
constexpr int kMaxResolution = 4096;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message, hint);
}

std::string required_path(const Json& a, const char* command, const char* suffix, const char* example) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        bad("Missing 'path'.", std::string("Pass the file, e.g. \"") + example + "\".");
    const std::string path = resolve_caller_project_path(a["path"].get<std::string>(), command);
    if (!ends_with(to_lower(path), suffix))
        bad("'" + path + "' is not a " + suffix + " file name.",
            std::string("The file name ends in ") + suffix + ", e.g. " + example + ".");
    return path;
}

bool flag(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return false;
    if (!a[key].is_boolean()) bad(std::string("'") + key + "' must be true or false.", "Write true or false.");
    return a[key].get<bool>();
}

// The number `key` of `a` as a double when present (an error with the range when it is not a number or outside lo..hi).
bool number_arg(const Json& a, const char* key, double lo, double hi, double& out) {
    if (!a.contains(key) || a[key].is_null()) return false;
    if (!a[key].is_number())
        bad(std::string("'") + key + "' must be a number, got " + describe_json_value(a[key]) + ".",
            "Write a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    const double v = a[key].get<double>();
    if (!std::isfinite(v) || v < lo || v > hi)
        bad(std::string("'") + key + "' is " + a[key].dump() + ", outside " + std::to_string(lo) + " to " +
                std::to_string(hi) + ".",
            "Write a value inside that range.");
    out = v;
    return true;
}

std::string string_arg(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return {};
    if (!a[key].is_string())
        bad(std::string("'") + key + "' must be a project path (a string), got " + describe_json_value(a[key]) + ".",
            "Write a path such as assets/maps/island.png.");
    const std::string path = a[key].get<std::string>();
    bool outside = starts_with(path, "/") || starts_with(path, "\\") || path.find(':') != std::string::npos;
    std::string part;
    for (std::size_t i = 0; i <= path.size() && !outside; ++i) {
        if (i == path.size() || path[i] == '/' || path[i] == '\\') {
            outside = part == "..";
            part.clear();
        } else {
            part += path[i];
        }
    }
    if (outside)
        bad(std::string("'") + key + "' is '" + path + "', which is not a path inside the project.",
            "Write a project-relative path such as assets/maps/island.png; project.validate rejects any other.");
    return path;
}

// A gentle island: a dome about 0.5 high in the middle that falls to a sea floor of 0.05 at the rim (the default seaLevel is 0.1).
GrayImage16 gentle_island(int n) {
    GrayImage16 img;
    img.width = img.height = n;
    img.sixteenBit = true;
    img.samples.resize(std::size_t(n) * std::size_t(n));
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const double u = double(x) / double(n - 1) * 2.0 - 1.0;
            const double v = double(y) / double(n - 1) * 2.0 - 1.0;
            const double d = std::min(1.0, std::sqrt(u * u + v * v));
            const double s = 1.0 - d * d * (3.0 - 2.0 * d);  // smoothstep: 1 in the middle, 0 at the rim
            img.samples[std::size_t(y) * std::size_t(n) + std::size_t(x)] =
                std::uint16_t(std::lround((0.05 + 0.45 * s) * 65535.0));
        }
    return img;
}

void write_file(const std::string& path, const std::string& text) {
    if (auto w = fs::write_text(path, text); !w.ok())
        throw CommandError("failed", path + ": " + w.error().message,
                           w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
}

}  // namespace

void register_world_map_doc_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"biomes.create", "Write a new biome set file (*.biomes.json) from a preset.",
         "Creates the document that a *.worldmap.json names in its `biomes` field (docs/BIG_WORLDS_WORLDMAP.md, \"The "
         "*.biomes.json document\"): an ordered list of biomes, each a box of height, moisture and latitude with a "
         "terrain "
         "layer, a tilemap terrain and scatter rules; the first biome that holds a cell wins and the last is the "
         "fallback. "
         "`preset` is default (ocean, beach, snow, tundra, rock, desert, rainforest, forest, grassland; no scatter "
         "rules, "
         "add your own to a copy). The preset is checked with the game's own parser and nothing is written if it "
         "fails. "
         "It refuses to replace a file unless `overwrite` is true; with `dryRun` it only reports what it would write. "
         "Result: {path, preset, biomes, written, dryRun}. Then edit the file with fs.edit and run project.validate. "
         "Example: biomes.create {\"path\":\"assets/maps/island.biomes.json\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The biome set file (.biomes.json), inside the project (absolute paths need writeAnywhere)."},
               "preset":{"type":"string","enum":["default"],"default":"default","description":"The starting biomes: default."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."},
               "dryRun":{"type":"boolean","default":false,"description":"Only report what would be written; write nothing."}}})"),
         false, "scene"},
        [](const Json& a) {
            const std::string path = required_path(a, "biomes.create", kBiomesSuffix, "assets/maps/island.biomes.json");
            std::string name = "default";
            if (a.contains("preset") && !a["preset"].is_null()) {
                if (!a["preset"].is_string())
                    bad("'preset' must be the name of a preset, got " + describe_json_value(a["preset"]) + ".",
                        "The presets are: default.");
                name = a["preset"].get<std::string>();
            }
            if (name != "default")
                bad("'" + name + "' is not a biomes preset.",
                    did_you_mean(name, std::vector<std::string>{"default"}) + " The presets are: default.");
            const bool overwrite = flag(a, "overwrite"), dryRun = flag(a, "dryRun");
            if (fs::exists(path) && !overwrite)
                bad("'" + path + "' already exists.", "Pass overwrite: true to replace it, or edit it with fs.edit.");
            const BiomesDoc doc = default_biomes();
            const Json json = biomes_to_json(doc);
            auto checked = parse_biomes(json, path);
            if (!checked.ok()) bad(checked.error().message, checked.error().hint);
            if (!dryRun) write_file(path, dump_json(json, JsonFormat{}));
            return Json::object({{"path", path},
                                 {"preset", name},
                                 {"biomes", doc.biomes.size()},
                                 {"written", !dryRun},
                                 {"dryRun", dryRun}});
        });
    I.commands.add(
        {"worldmap.create",
         "Write a new world map file (*.worldmap.json) and, without `elevation`, a blank elevation picture.",
         "Creates the document that terrain.from_map reads (docs/BIG_WORLDS_WORLDMAP.md, \"The *.worldmap.json "
         "document\"): the "
         "painted elevation picture (and optionally a rainfall picture), the seed, the size in metres, the height of a "
         "white "
         "pixel and the biome set. When `elevation` is not given it writes a gentle island as a 16-bit grayscale PNG "
         "of "
         "`resolution` x `resolution` pixels (default 129) next to the document (same name, .png) and names it, so the "
         "World Map "
         "section has something to paint on; an existing picture is only replaced with `overwrite`. A given "
         "`elevation`, "
         "`rainfall` "
         "or `biomes` path is written as is (project.validate checks it; it need not exist yet). The document is "
         "checked with the "
         "game's own parser before anything is written; with `dryRun` nothing is written and the result says what "
         "would be. "
         "Result: {path, elevation, elevationWritten, resolution (only for a blank picture), written, dryRun}. "
         "Example: worldmap.create {\"path\":\"assets/maps/island.worldmap.json\",\"size\":4096,\"seed\":7}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The world map file (.worldmap.json), inside the project (absolute paths need writeAnywhere)."},
               "elevation":{"type":"string","description":"Project path of the elevation PNG (white = heightScale metres). Omit to get a blank gentle island written next to the document."},
               "rainfall":{"type":"string","description":"Project path of the rainfall PNG (white = wettest). Omit for uniform moisture."},
               "size":{"type":"number","default":2048,"description":"Metres of the terrain side, 1 to 1e6."},
               "heightScale":{"type":"number","default":400,"description":"Metres of a white pixel, 0.001 to 1e5."},
               "seed":{"type":"integer","default":0,"minimum":0,"description":"Seeds the detail noise and the erosion: the same seed and pictures give the same world."},
               "biomes":{"type":"string","description":"Project path of a *.biomes.json (see biomes.create). Omit for the built-in default set."},
               "resolution":{"type":"integer","default":129,"minimum":2,"maximum":4096,"description":"Pixels per side of the blank elevation picture; only used when `elevation` is omitted."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the document and the blank picture if they exist."},
               "dryRun":{"type":"boolean","default":false,"description":"Only report what would be written; write nothing."}}})"),
         false, "scene"},
        [](const Json& a) {
            const std::string path =
                required_path(a, "worldmap.create", kWorldMapSuffix, "assets/maps/island.worldmap.json");
            const bool overwrite = flag(a, "overwrite"), dryRun = flag(a, "dryRun");
            Json doc = Json::object({{"format", kWorldMapFormat}});
            std::string elevation = string_arg(a, "elevation");
            const bool blank = elevation.empty();
            int resolution = kDefaultResolution;
            if (double r = 0; number_arg(a, "resolution", 2, kMaxResolution, r)) {
                if (!a["resolution"].is_number_integer())
                    bad("'resolution' must be a whole number, got " + a["resolution"].dump() + ".",
                        "Write the pixels per side, 2 to 4096.");
                resolution = int(r);
            }
            std::string picture;
            if (blank) {
                picture = resolve_caller_project_path(
                    path.substr(0, path.size() - std::string(kWorldMapSuffix).size()) + ".png", "worldmap.create");
                elevation = picture;
            }
            doc["elevation"] = elevation;
            if (std::string s = string_arg(a, "rainfall"); !s.empty()) doc["rainfall"] = s;
            if (std::string s = string_arg(a, "biomes"); !s.empty()) doc["biomes"] = s;
            if (double v = 0; number_arg(a, "size", 1, 1e6, v)) doc["size"] = v;
            if (double v = 0; number_arg(a, "heightScale", 0.001, 1e5, v)) doc["heightScale"] = v;
            if (double v = 0; number_arg(a, "seed", 0, 9007199254740992.0, v)) {
                if (!a["seed"].is_number_integer())
                    bad("'seed' must be a whole number, got " + a["seed"].dump() + ".",
                        "Write an integer of 0 or more.");
                doc["seed"] = std::int64_t(v);
            }
            auto checked = parse_worldmap(doc, path);
            if (!checked.ok()) bad(checked.error().message, checked.error().hint);
            const Json canonical = worldmap_to_json(*checked);
            if (fs::exists(path) && !overwrite)
                bad("'" + path + "' already exists.", "Pass overwrite: true to replace it, or edit it with fs.edit.");
            if (blank && fs::exists(picture) && !overwrite)
                bad("The elevation picture '" + picture + "' already exists.",
                    "Pass overwrite: true to replace it, name it with `elevation` to use it as it is, or choose "
                    "another "
                    "path.");
            if (!dryRun) {
                if (blank) {
                    const auto png = encode_png_gray16(gentle_island(resolution));
                    if (auto w = fs::write_bytes(picture, png.data(), png.size()); !w.ok())
                        throw CommandError("failed", picture + ": " + w.error().message,
                                           w.error().hint.empty() ? "Check that the folder is writable."
                                                                  : w.error().hint);
                }
                write_file(path, dump_json(canonical, JsonFormat{}));
            }
            Json out = Json::object({{"path", path},
                                     {"elevation", elevation},
                                     {"elevationWritten", blank && !dryRun},
                                     {"written", !dryRun},
                                     {"dryRun", dryRun}});
            if (blank) out["resolution"] = resolution;
            return out;
        });
    declare_command_capabilities(I.commands, {{"biomes.create", capability_sets::writes_project()},
                                              {"worldmap.create", capability_sets::writes_project()}});
}

}  // namespace fa
