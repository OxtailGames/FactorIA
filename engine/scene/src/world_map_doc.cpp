#include "fa/scene/world_map_doc.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components_world.h"

namespace fa {

namespace {

const char* kBiomesForm =
    "A biomes document is {\"format\": \"factoria.biomes/1\", \"biomes\": [{\"name\": \"forest\", \"minHeight\": 0.14, "
    "\"maxHeight\": 0.65, \"minMoisture\": 0.45, \"maxMoisture\": 1, \"layer\": 4}]}; every range key is optional.";
const char* kWorldMapForm =
    "A world map is {\"format\": \"factoria.worldmap/1\", \"elevation\": \"assets/maps/island.png\", \"seed\": 7, "
    "\"size\": 2048, \"heightScale\": 400, \"latitude\": [30, 50]}; only \"elevation\" is required.";

Error doc_error(std::string_view source, const std::string& pointer, const std::string& message,
                const std::string& hint) {
    return Error{std::format("{}: {}: {}", source, pointer.empty() ? "/" : pointer, message), hint};
}

// Refuses a key of `obj` that is not in `known`, with a did-you-mean.
Result<void> check_keys(const Json& obj, const std::string& base, const std::vector<std::string>& known,
                        std::string_view source, const std::string& form, const char* what) {
    for (auto it = obj.begin(); it != obj.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            return doc_error(source, base + "/" + it.key(), std::format("unknown key '{}' in {}", it.key(), what),
                             did_you_mean(it.key(), known) + " " + form);
    return {};
}

// A number in [lo, hi] at obj[key] (absent: `out` is kept).
Result<void> read_number(const Json& obj, const char* key, const std::string& base, std::string_view source, double lo,
                         double hi, float& out, const char* unit = "") {
    if (!obj.contains(key)) return {};
    const Json& v = obj[key];
    const std::string ptr = base + "/" + key;
    if (!v.is_number() || !std::isfinite(v.get<double>()))
        return doc_error(source, ptr, std::format("\"{}\" must be a number", key),
                         std::format("Write \"{}\": a number from {} to {}{}.", key, lo, hi, unit));
    const double d = v.get<double>();
    if (d < lo || d > hi)
        return doc_error(source, ptr, std::format("\"{}\" is {}, outside {} to {}{}", key, d, lo, hi, unit),
                         std::format("Use a number from {} to {}{}.", lo, hi, unit));
    out = float(d);
    return {};
}

// Both ends of a [min, max] pair given as separate keys must stay ordered.
Result<void> check_order(std::string_view source, const std::string& base, const char* lo, const char* hi, float a,
                         float b) {
    if (a > b)
        return doc_error(
            source, base + "/" + lo, std::format("\"{}\" {} is above \"{}\" {}", lo, a, hi, b),
            std::format("Make \"{}\" at most \"{}\": the range holds the values from min to max.", lo, hi));
    return {};
}

bool ends_with_png(const std::string& s) {
    if (s.size() < 4) return false;
    std::string tail = s.substr(s.size() - 4);
    for (char& c : tail) c = char(std::tolower(static_cast<unsigned char>(c)));
    return tail == ".png";
}

// A project path string at obj[key]: non-empty; `png` = must end in .png.
Result<void> read_path(const Json& obj, const char* key, std::string_view source, bool png, std::string& out) {
    if (!obj.contains(key)) return {};
    const Json& v = obj[key];
    const std::string ptr = std::string("/") + key;
    if (!v.is_string() || v.get<std::string>().empty())
        return doc_error(source, ptr, std::format("\"{}\" must be a project path (a non-empty string)", key),
                         std::format("Write \"{}\": \"assets/maps/island{}\", or leave the key out.", key,
                                     png ? ".png" : ".biomes.json"));
    const std::string path = v.get<std::string>();
    if (png && !ends_with_png(path))
        return doc_error(source, ptr, std::format("\"{}\" is \"{}\", which is not a PNG", key, path),
                         "Maps are gray PNG pictures (8 or 16 bit): save the painting as a .png file.");
    out = path;
    return {};
}

// ---- the scatter rules of a biome -------------------------------------------------------------------------------

Result<void> check_pair(const Json& rule, const char* key, const std::string& base, std::string_view source) {
    if (!rule.contains(key)) return {};
    const Json& v = rule[key];
    const std::string ptr = base + "/" + key;
    if (!v.is_array() || v.size() != 2 || !v[0].is_number() || !v[1].is_number() ||
        !std::isfinite(v[0].get<double>()) || !std::isfinite(v[1].get<double>()))
        return doc_error(source, ptr, std::format("\"{}\" must be a [min, max] pair of numbers", key),
                         std::format("Write \"{}\": [min, max], for example [0, 35].", key));
    if (v[0].get<double>() > v[1].get<double>())
        return doc_error(source, ptr,
                         std::format("\"{}\" has min {} above max {}", key, v[0].get<double>(), v[1].get<double>()),
                         "Give the smaller number first.");
    return {};
}

Result<void> check_scatter_rule(const Json& rule, const std::string& base, std::string_view source) {
    static const std::vector<std::string> known = {"meshes",      "density",    "minSpacing",    "slopeRange",
                                                   "heightRange", "scaleRange", "alignToNormal", "seed"};
    if (!rule.is_object())
        return doc_error(
            source, base, "a scatter rule is an object with the fields of a ScatterRule",
            "Write {\"meshes\": [{\"mesh\": \"assets/models/oak.glb\", \"weight\": 1}], \"density\": 0.02}.");
    for (const char* owned : {"layerMask", "terrain"})
        if (rule.contains(owned))
            return doc_error(source, base + "/" + owned,
                             std::format("\"{}\" is set by terrain.from_map and cannot be written here", owned),
                             std::string(std::string_view(owned) == "layerMask"
                                             ? "Remove it: the rule is limited to the biome's \"layer\" automatically."
                                             : "Remove it: the rule scatters on the terrain the command builds."));
    if (auto r = check_keys(rule, base, known, source,
                            "A scatter rule has the keys of ScatterRule: meshes, density, minSpacing, slopeRange, "
                            "heightRange, scaleRange, alignToNormal and seed.",
                            "a scatter rule");
        !r)
        return r;
    if (!rule.contains("meshes") || !rule["meshes"].is_array() || rule["meshes"].empty() ||
        int(rule["meshes"].size()) > kMaxScatterMeshes)
        return doc_error(
            source, base + "/meshes",
            std::format("\"meshes\" must be an array of 1 to {} {{\"mesh\", \"weight\"}} objects", kMaxScatterMeshes),
            "Add at least one mesh: [{\"mesh\": \"assets/models/oak.glb\", \"weight\": 1}].");
    static const std::vector<std::string> meshKeys = {"mesh", "weight"};
    for (std::size_t i = 0; i < rule["meshes"].size(); ++i) {
        const Json& m = rule["meshes"][i];
        const std::string mp = base + "/meshes/" + std::to_string(i);
        if (!m.is_object() || !m.contains("mesh") || !m["mesh"].is_string() || m["mesh"].get<std::string>().empty())
            return doc_error(source, mp, "a mesh entry is {\"mesh\": path, \"weight\": number}",
                             "Write {\"mesh\": \"assets/models/oak.glb\", \"weight\": 1}.");
        if (auto r = check_keys(m, mp, meshKeys, source, "A mesh entry has \"mesh\" and \"weight\".", "a mesh entry");
            !r)
            return r;
        if (m.contains("weight") && (!m["weight"].is_number() || !(m["weight"].get<double>() >= 0.0) ||
                                     !std::isfinite(m["weight"].get<double>())))
            return doc_error(source, mp + "/weight", "\"weight\" must be a number of 0 or more",
                             "The weight is the chance of this mesh against the others.");
    }
    float scratch = 0;
    if (auto r = read_number(rule, "density", base, source, 0.0, 1000.0, scratch, " instances per square metre"); !r)
        return r;
    if (auto r = read_number(rule, "minSpacing", base, source, 0.0, 10000.0, scratch, " metres"); !r) return r;
    if (auto r = read_number(rule, "alignToNormal", base, source, 0.0, 1.0, scratch); !r) return r;
    for (const char* pair : {"slopeRange", "heightRange", "scaleRange"})
        if (auto r = check_pair(rule, pair, base, source); !r) return r;
    if (rule.contains("seed") && !rule["seed"].is_number_integer())
        return doc_error(source, base + "/seed", "\"seed\" must be an integer",
                         "The same rule and seed scatter the same instances.");
    return {};
}

bool same_json(const Json& a, const Json& b) { return a == b; }

}  // namespace

// ----------------------------------------------------------------------------------------------------------- biomes --
Result<BiomesDoc> parse_biomes(const Json& json, std::string_view source) {
    if (!json.is_object()) return doc_error(source, "", "a biomes document is a JSON object", kBiomesForm);
    static const std::vector<std::string> topKeys = {"format", "biomes"};
    if (auto r = check_keys(json, "", topKeys, source, kBiomesForm, "a biomes document"); !r) return r.error();
    if (!json.contains("format") || !json["format"].is_string() || json["format"].get<std::string>() != kBiomesFormat)
        return doc_error(source, "/format", std::format("\"format\" must be \"{}\"", kBiomesFormat),
                         std::string("Add \"format\": \"") + kBiomesFormat + "\". " + kBiomesForm);
    if (!json.contains("biomes") || !json["biomes"].is_array() || json["biomes"].empty() ||
        json["biomes"].size() > std::size_t(kMaxBiomes))
        return doc_error(source, "/biomes", std::format("\"biomes\" must be an array of 1 to {} biomes", kMaxBiomes),
                         std::string("List the biomes in order (the first match wins, the last is the fallback). ") +
                             kBiomesForm);

    static const std::vector<std::string> keys = {"name",           "minHeight",   "maxHeight",   "minMoisture",
                                                  "maxMoisture",    "minLatitude", "maxLatitude", "layer",
                                                  "tilemapTerrain", "scatter"};
    BiomesDoc doc;
    std::set<std::string> seen;
    for (std::size_t i = 0; i < json["biomes"].size(); ++i) {
        const Json& b = json["biomes"][i];
        const std::string ptr = "/biomes/" + std::to_string(i);
        if (!b.is_object())
            return doc_error(source, ptr, "a biome is an object {\"name\": \"forest\", ...}", kBiomesForm);
        if (auto r = check_keys(b, ptr, keys, source, kBiomesForm, "a biome"); !r) return r.error();
        BiomeDef d;
        if (!b.contains("name") || !b["name"].is_string() || b["name"].get<std::string>().empty())
            return doc_error(source, ptr + "/name", "every biome needs a \"name\" (a non-empty string)",
                             "Write \"name\": \"forest\".");
        d.name = b["name"].get<std::string>();
        if (!seen.insert(d.name).second)
            return doc_error(source, ptr + "/name", std::format("two biomes are named '{}'", d.name),
                             "Give every biome its own name.");
        if (auto r = read_number(b, "minHeight", ptr, source, 0.0, 1.0, d.minHeight, " (of heightScale)"); !r)
            return r.error();
        if (auto r = read_number(b, "maxHeight", ptr, source, 0.0, 1.0, d.maxHeight, " (of heightScale)"); !r)
            return r.error();
        if (auto r = read_number(b, "minMoisture", ptr, source, 0.0, 1.0, d.minMoisture); !r) return r.error();
        if (auto r = read_number(b, "maxMoisture", ptr, source, 0.0, 1.0, d.maxMoisture); !r) return r.error();
        if (auto r = read_number(b, "minLatitude", ptr, source, 0.0, 90.0, d.minLatitude, " degrees"); !r)
            return r.error();
        if (auto r = read_number(b, "maxLatitude", ptr, source, 0.0, 90.0, d.maxLatitude, " degrees"); !r)
            return r.error();
        if (auto r = check_order(source, ptr, "minHeight", "maxHeight", d.minHeight, d.maxHeight); !r) return r.error();
        if (auto r = check_order(source, ptr, "minMoisture", "maxMoisture", d.minMoisture, d.maxMoisture); !r)
            return r.error();
        if (auto r = check_order(source, ptr, "minLatitude", "maxLatitude", d.minLatitude, d.maxLatitude); !r)
            return r.error();
        if (b.contains("layer")) {
            const Json& l = b["layer"];
            if (!l.is_number_integer() || l.get<long long>() < -1 || l.get<long long>() >= kMaxTerrainLayers)
                return doc_error(source, ptr + "/layer",
                                 std::format("\"layer\" must be a terrain layer index 0 to {}, or -1 for none",
                                             kMaxTerrainLayers - 1),
                                 "The index is the position in Terrain.layers (a terrain has at most 8 layers).");
            d.layer = int(l.get<long long>());
        }
        if (b.contains("tilemapTerrain")) {
            if (!b["tilemapTerrain"].is_string())
                return doc_error(
                    source, ptr + "/tilemapTerrain",
                    "\"tilemapTerrain\" must be a string (a terrain name of the Tilemap)",
                    "Write the name of a terrain of Tilemap.terrains, e.g. \"grass\", or leave the key out.");
            d.tilemapTerrain = b["tilemapTerrain"].get<std::string>();
        }
        if (b.contains("scatter")) {
            const Json& s = b["scatter"];
            if (!s.is_array() || int(s.size()) > kMaxBiomeScatterRules)
                return doc_error(
                    source, ptr + "/scatter",
                    std::format("\"scatter\" must be an array of at most {} scatter rules", kMaxBiomeScatterRules),
                    "Each rule has the fields of a ScatterRule component: meshes, density, slopeRange...");
            if (!s.empty() && d.layer < 0)
                return doc_error(source, ptr + "/scatter",
                                 "a biome with scatter rules needs a terrain \"layer\" (0 to 7)",
                                 "The rules grow only where the biome's layer is painted: add \"layer\": 0 (or the "
                                 "layer index you use).");
            for (std::size_t k = 0; k < s.size(); ++k)
                if (auto r = check_scatter_rule(s[k], ptr + "/scatter/" + std::to_string(k), source); !r)
                    return r.error();
            d.scatter = s;
        }
        doc.biomes.push_back(std::move(d));
    }
    return doc;
}

Json biomes_to_json(const BiomesDoc& doc) {
    Json out = Json::object();
    out["format"] = kBiomesFormat;
    out["biomes"] = Json::array();
    for (const BiomeDef& d : doc.biomes) {
        Json b = Json::object();
        b["name"] = d.name;
        b["minHeight"] = to_json(d.minHeight);
        b["maxHeight"] = to_json(d.maxHeight);
        b["minMoisture"] = to_json(d.minMoisture);
        b["maxMoisture"] = to_json(d.maxMoisture);
        b["minLatitude"] = to_json(d.minLatitude);
        b["maxLatitude"] = to_json(d.maxLatitude);
        b["layer"] = d.layer;
        b["tilemapTerrain"] = d.tilemapTerrain;
        if (!d.scatter.empty()) b["scatter"] = d.scatter;
        out["biomes"].push_back(std::move(b));
    }
    return out;
}

Result<BiomesDoc> load_biomes(std::string_view path) {
    auto text = fs::read_text(path);
    if (!text)
        return make_error(std::format("{}: cannot read the biomes document: {}", path, text.error().message),
                          text.error().hint.empty() ? "Biomes are *.biomes.json files; check the path."
                                                    : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    return parse_biomes(*json, path);
}

BiomesDoc default_biomes() {
    auto make = [](const char* name, float h0, float h1, float m0, float m1, float l0, float l1, int layer,
                   const char* tiles) {
        BiomeDef d;
        d.name = name;
        d.minHeight = h0;
        d.maxHeight = h1;
        d.minMoisture = m0;
        d.maxMoisture = m1;
        d.minLatitude = l0;
        d.maxLatitude = l1;
        d.layer = layer;
        d.tilemapTerrain = tiles;
        return d;
    };
    // Layers: 0 grass, 1 sand, 2 rock, 3 snow, 4 forest floor. Order matters (first match wins, the last is the fallback).
    BiomesDoc doc;
    doc.biomes = {
        make("ocean", 0.0f, 0.10f, 0.0f, 1.0f, 0.0f, 90.0f, 1, "water"),
        make("beach", 0.0f, 0.14f, 0.0f, 1.0f, 0.0f, 90.0f, 1, "sand"),
        make("snow", 0.85f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f, 3, "snow"),
        make("tundra", 0.0f, 1.0f, 0.0f, 1.0f, 60.0f, 90.0f, 4, "dirt"),
        make("rock", 0.65f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f, 2, "rock"),
        make("desert", 0.0f, 1.0f, 0.0f, 0.25f, 0.0f, 90.0f, 1, "sand"),
        make("rainforest", 0.0f, 1.0f, 0.70f, 1.0f, 0.0f, 25.0f, 4, "forest"),
        make("forest", 0.0f, 1.0f, 0.45f, 1.0f, 0.0f, 90.0f, 4, "forest"),
        make("grassland", 0.0f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f, 0, "grass"),
    };
    return doc;
}

std::vector<BiomeRule> biome_rules(const BiomesDoc& doc) {
    std::vector<BiomeRule> rules;
    rules.reserve(doc.biomes.size());
    for (const BiomeDef& d : doc.biomes)
        rules.push_back(
            BiomeRule{d.name, d.minHeight, d.maxHeight, d.minMoisture, d.maxMoisture, d.minLatitude, d.maxLatitude});
    return rules;
}

// ---------------------------------------------------------------------------------------------------------- worldmap --
Result<WorldMapDoc> parse_worldmap(const Json& json, std::string_view source) {
    if (!json.is_object()) return doc_error(source, "", "a world map is a JSON object", kWorldMapForm);
    static const std::vector<std::string> keys = {"format",        "elevation",   "rainfall", "seed",
                                                  "size",          "heightScale", "seaLevel", "latitude",
                                                  "windDirection", "biomes",      "sculpt"};
    if (auto r = check_keys(json, "", keys, source, kWorldMapForm, "a world map"); !r) return r.error();
    if (!json.contains("format") || !json["format"].is_string() || json["format"].get<std::string>() != kWorldMapFormat)
        return doc_error(source, "/format", std::format("\"format\" must be \"{}\"", kWorldMapFormat),
                         std::string("Add \"format\": \"") + kWorldMapFormat + "\". " + kWorldMapForm);
    WorldMapDoc d;
    if (!json.contains("elevation"))
        return doc_error(
            source, "/elevation", "\"elevation\" is missing: a world map needs its painted elevation",
            std::string("Add \"elevation\": \"assets/maps/island.png\" (a gray PNG; white is the highest). ") +
                kWorldMapForm);
    if (auto r = read_path(json, "elevation", source, true, d.elevation); !r) return r.error();
    if (auto r = read_path(json, "rainfall", source, true, d.rainfall); !r) return r.error();
    if (auto r = read_path(json, "biomes", source, false, d.biomes); !r) return r.error();
    if (auto r = read_path(json, "sculpt", source, true, d.sculpt); !r) return r.error();
    if (json.contains("seed")) {
        const Json& s = json["seed"];
        if (!s.is_number_integer() || (s.is_number_integer() && !s.is_number_unsigned() && s.get<long long>() < 0))
            return doc_error(source, "/seed", "\"seed\" must be an integer of 0 or more",
                             "Write \"seed\": 7. The same seed and maps always build the same world.");
        d.seed = s.get<std::uint64_t>();
    }
    if (auto r = read_number(json, "size", "", source, 1.0, 1.0e6, d.size, " metres"); !r) return r.error();
    if (auto r = read_number(json, "heightScale", "", source, 0.001, 1.0e5, d.heightScale, " metres"); !r)
        return r.error();
    if (auto r = read_number(json, "seaLevel", "", source, 0.0, 1.0, d.seaLevel, " (of heightScale)"); !r)
        return r.error();
    if (auto r = read_number(json, "windDirection", "", source, 0.0, 360.0, d.windDirection, " degrees"); !r)
        return r.error();
    if (json.contains("latitude")) {
        const Json& l = json["latitude"];
        if (!l.is_array() || l.size() != 2 || !l[0].is_number() || !l[1].is_number() ||
            !std::isfinite(l[0].get<double>()) || !std::isfinite(l[1].get<double>()))
            return doc_error(source, "/latitude",
                             "\"latitude\" must be [min, max]: two numbers, the south and north edge in degrees",
                             "Write \"latitude\": [30, 50] (north is the top of the picture).");
        for (int i = 0; i < 2; ++i) {
            const double v = l[std::size_t(i)].get<double>();
            if (v < -90.0 || v > 90.0)
                return doc_error(source, "/latitude/" + std::to_string(i),
                                 std::format("latitude {} is outside -90 to 90 degrees", v),
                                 "Latitudes run from -90 (south pole) to 90 (north pole).");
        }
        if (l[0].get<double>() > l[1].get<double>())
            return doc_error(source, "/latitude/0",
                             std::format("latitude min {} is above max {}", l[0].get<double>(), l[1].get<double>()),
                             "Write the south edge first: [min, max]. The top (north) of the picture gets the max.");
        d.latitudeMin = float(l[0].get<double>());
        d.latitudeMax = float(l[1].get<double>());
    }
    return d;
}

Json worldmap_to_json(const WorldMapDoc& doc) {
    Json out = Json::object();
    out["format"] = kWorldMapFormat;
    out["elevation"] = doc.elevation;
    if (!doc.rainfall.empty()) out["rainfall"] = doc.rainfall;
    out["seed"] = doc.seed;
    out["size"] = to_json(doc.size);
    out["heightScale"] = to_json(doc.heightScale);
    out["seaLevel"] = to_json(doc.seaLevel);
    out["latitude"] = Json::array({to_json(doc.latitudeMin), to_json(doc.latitudeMax)});
    out["windDirection"] = to_json(doc.windDirection);
    if (!doc.biomes.empty()) out["biomes"] = doc.biomes;
    if (!doc.sculpt.empty()) out["sculpt"] = doc.sculpt;
    return out;
}

Result<WorldMapDoc> load_worldmap(std::string_view path) {
    auto text = fs::read_text(path);
    if (!text)
        return make_error(std::format("{}: cannot read the world map document: {}", path, text.error().message),
                          text.error().hint.empty() ? "World maps are *.worldmap.json files; check the path."
                                                    : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    return parse_worldmap(*json, path);
}

WorldMapParams world_map_params(const WorldMapDoc& doc) {
    WorldMapParams p;
    p.seed = doc.seed;
    p.size = doc.size;
    p.heightScale = doc.heightScale;
    p.seaLevel = doc.seaLevel;
    p.latitudeMin = doc.latitudeMin;
    p.latitudeMax = doc.latitudeMax;
    p.windDirection = doc.windDirection;
    return p;
}

bool operator==(const BiomeDef& a, const BiomeDef& b) {
    return a.name == b.name && a.minHeight == b.minHeight && a.maxHeight == b.maxHeight &&
           a.minMoisture == b.minMoisture && a.maxMoisture == b.maxMoisture && a.minLatitude == b.minLatitude &&
           a.maxLatitude == b.maxLatitude && a.layer == b.layer && a.tilemapTerrain == b.tilemapTerrain &&
           same_json(a.scatter, b.scatter);
}
bool operator==(const BiomesDoc& a, const BiomesDoc& b) { return a.biomes == b.biomes; }
bool operator==(const WorldMapDoc& a, const WorldMapDoc& b) {
    return a.elevation == b.elevation && a.rainfall == b.rainfall && a.seed == b.seed && a.size == b.size &&
           a.heightScale == b.heightScale && a.seaLevel == b.seaLevel && a.latitudeMin == b.latitudeMin &&
           a.latitudeMax == b.latitudeMax && a.windDirection == b.windDirection && a.biomes == b.biomes &&
           a.sculpt == b.sculpt;
}

}  // namespace fa
