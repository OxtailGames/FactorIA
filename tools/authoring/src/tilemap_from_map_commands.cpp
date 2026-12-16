// tilemap.from_map: a 2D overworld Tilemap from a painted map (M112, docs/BIG_WORLDS_WORLDMAP.md). The painted elevation (and
// rainfall) are resampled to the size of the region, the moisture is computed with the rain shadow, every cell gets a biome (the
// same classifier the 3D terrain uses) and every biome names a terrain of the Tilemap (`tilemapTerrain` in the biomes document);
// fill_terrain_region() places those terrains and re-tiles the transitions, in one write.
#include <algorithm>
#include <cmath>
#include <map>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/core/world_map.h"
#include "fa/scene/terrain_fill.h"
#include "fa/scene/world_map_doc.h"

namespace fa {

namespace {

constexpr int kMaxSide = 4096;  // cells of one side of the region

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

// A project-relative path the caller names (read only: a dry run needs no write rules).
std::string read_path(const Json& a, const char* key, const char* extension) {
    const std::string pointer = std::string("/") + key;
    if (!a[key].is_string() || a[key].get<std::string>().empty())
        bad(pointer, "'" + std::string(key) + "' is " + describe_json_value(a[key]) + ", not a path",
            std::string("Give a project path such as assets/maps/island") + extension + ".");
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok()) bad(pointer, norm.error().message, norm.error().hint);
    if (fs::is_absolute(*norm))
        bad(pointer, "'" + *norm + "' is an absolute path", "Use a project-relative path such as assets/maps/island.png.");
    return *norm;
}

Result<WorldGrid> load_painted(const std::string& path, const ImportLimits& limits) {
    auto bytes = fs::read_bytes(path);
    if (!bytes.ok())
        return make_error(path + ": cannot read the picture: " + bytes.error().message,
                          bytes.error().hint.empty() ? "Check the path: maps are gray PNG files of the project."
                                                     : bytes.error().hint);
    auto img = decode_gray16(bytes->data(), bytes->size(), limits, path);
    if (!img.ok()) return img.error();
    return world_grid_from_u16(img->samples, img->width, img->height, 1.0f);
}

// `src` resampled to w x h with the sample() convention (first and last sample on the edges).
WorldGrid resample(const WorldGrid& src, int w, int h, float cellSize) {
    WorldGrid out = make_world_grid(w, h, cellSize);
    for (int r = 0; r < h; ++r)
        for (int c = 0; c < w; ++c)
            out.v[std::size_t(r) * std::size_t(w) + std::size_t(c)] =
                src.sample(w > 1 ? float(c) / float(w - 1) : 0.5f, h > 1 ? float(r) / float(h - 1) : 0.5f);
    return out;
}

int whole_arg(const Json& a, const char* key, int lo, int hi, int fallback) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    const Json& v = a[key];
    if (!v.is_number() || v.get<double>() != std::floor(v.get<double>()) || v.get<double>() < lo ||
        v.get<double>() > hi)
        bad(std::string("/") + key, std::string("'") + key + "' is " + describe_json_value(v) + ", not a whole number " +
                                        std::to_string(lo) + ".." + std::to_string(hi),
            "Use an integer in that range.");
    return int(v.get<double>());
}

Json counts_json(const std::vector<std::pair<std::string, int>>& v) {
    Json out = Json::object();
    for (const auto& [name, n] : v) out[name] = n;
    return out;
}

}  // namespace

void register_tilemap_from_map_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"tilemap.from_map",
         "Fill a Tilemap with a 2D overworld made from a painted map: a biome per cell, painted as autotile terrains.",
         "Reads a painted elevation PNG (a `*.worldmap.json` `map`, or `elevation` directly, plus optional `rainfall` "
         "and `biomes`), resamples it to `width` x `height` cells, dries the rainfall behind the mountains, classifies every "
         "cell into a biome (the same rules as terrain.from_map) and writes the terrain the biome's `tilemapTerrain` names "
         "into the Tilemap on `entity`, starting at cell `origin` ([column, row], default [0, 0]). The grid's row 0 (north, "
         "the top of the picture) is the Tilemap's row `origin[1]`, its top. The terrains must be in Tilemap.terrains "
         "(tilemap.set_terrains). The transitions between terrains are re-tiled with their autotile rules. A biome with "
         "no `tilemapTerrain` leaves its cells as they are. One write, one undo: run the lines of `undo` in order. "
         "`dryRun` computes and reports without writing. Result: {entity, width, height, origin, cells, filled, outside, "
         "changed, terrains {name: cells}, biomes {name: cells}, untouchedBiomes {name: cells}, dryRun, undo}. Example: "
         "tilemap.from_map {\"entity\":\"map\",\"map\":\"assets/maps/island.worldmap.json\",\"width\":128,\"height\":128}"
         FA_COMMAND_DETAILS
         "Give `map` or `elevation`, not both. With `map` the document supplies the seed, size, sea level, latitudes, wind and "
         "the biomes file; `rainfall`, `biomes` and `seed` given here replace the document's. `width` and `height` default "
         "to the size of the elevation picture (at most 4096 each, 1,048,576 cells in all); the Tilemap does not have to "
         "be that size: cells that fall outside it are skipped and counted in `outside`. The elevation is sampled so "
         "that the first and last pixel sit on the edges of the region. `changed` counts every cell whose tile is now "
         "different, which includes the neighbours the retiling touched. Without `biomes` the built-in default set is "
         "used (docs BIG_WORLDS_WORLDMAP.md). An unknown terrain name in a biome is an error that names the cell, the biome "
         "and the terrains the Tilemap has. Terrains are placed with their first tile and then re-tiled over the whole "
         "map: terrain cells outside the region can be re-tiled too if they touch it.",
         parse_schema(R"json({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id (or name) of the entity that has the Tilemap to fill."},
               "map":{"type":"string","x-fa-path":"read","description":"Project path of a *.worldmap.json: the elevation, rainfall, biomes, seed, size, latitude and wind come from it. Give this or `elevation`."},
               "elevation":{"type":"string","x-fa-path":"read","description":"Project path of the painted elevation PNG (gray, 8 or 16 bit; white = highest). Give this or `map`."},
               "rainfall":{"type":"string","x-fa-path":"read","description":"Project path of the painted rainfall PNG (white = wettest). Replaces the map's. Without any, moisture is uniform 0.5."},
               "biomes":{"type":"string","x-fa-path":"read","description":"Project path of a *.biomes.json. Replaces the map's. Without any, the built-in default set is used."},
               "seed":{"type":"integer","minimum":0,"description":"World seed handed to the map algorithms (replaces the map's). The result is deterministic for a seed."},
               "width":{"type":"integer","minimum":1,"maximum":4096,"description":"Cells of the region across (default: the width of the elevation picture)."},
               "height":{"type":"integer","minimum":1,"maximum":4096,"description":"Cells of the region down (default: the height of the elevation picture)."},
               "origin":{"type":"array","items":{"type":"integer"},"minItems":2,"maxItems":2,"description":"[column, row] of the Tilemap cell that gets the top-left cell of the region. Default [0, 0]."},
               "dryRun":{"type":"boolean","description":"Report what would be written (counts per terrain and biome) and change nothing."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            Entity e = need_entity(I.world, a, "entity");
            Tilemap* tm = I.world.get<Tilemap>(e);
            if (!tm)
                bad("/entity", "Entity '" + I.world.id_of(e) + "' has no Tilemap component",
                    "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap').");
            const bool hasMap = a.contains("map") && !a["map"].is_null();
            const bool hasElevation = a.contains("elevation") && !a["elevation"].is_null();
            if (hasMap && hasElevation)
                bad("/elevation", "both /map and /elevation are given",
                    "Give one: `map` (a *.worldmap.json that names the picture) or `elevation` (the picture itself).");
            if (!hasMap && !hasElevation)
                bad("/map", "neither /map nor /elevation is given",
                    "Pass `map` (assets/maps/island.worldmap.json) or `elevation` (assets/maps/island.png).");
            const bool dryRun = a.contains("dryRun") && a["dryRun"].is_boolean() && a["dryRun"].get<bool>();
            if (a.contains("dryRun") && !a["dryRun"].is_boolean())
                bad("/dryRun", "'dryRun' is " + describe_json_value(a["dryRun"]) + ", not true or false", "Use true or false.");

            WorldMapDoc doc;
            if (hasMap) {
                auto loaded = load_worldmap(read_path(a, "map", ".worldmap.json"));
                if (!loaded.ok()) throw CommandError("invalid_argument", loaded.error().message, loaded.error().hint);
                doc = *loaded;
            } else {
                doc.elevation = read_path(a, "elevation", ".png");
            }
            if (a.contains("rainfall") && !a["rainfall"].is_null()) doc.rainfall = read_path(a, "rainfall", ".rain.png");
            if (a.contains("biomes") && !a["biomes"].is_null()) doc.biomes = read_path(a, "biomes", ".biomes.json");
            if (a.contains("seed") && !a["seed"].is_null()) doc.seed = std::uint64_t(whole_arg(a, "seed", 0, 2147483647, 0));

            int originCol = 0, originRow = 0;
            if (a.contains("origin") && !a["origin"].is_null()) {
                const Json& o = a["origin"];
                if (!o.is_array() || o.size() != 2 || !o[0].is_number() || !o[1].is_number() ||
                    std::abs(o[0].get<double>()) > 1e9 || std::abs(o[1].get<double>()) > 1e9)
                    bad("/origin", "'origin' is " + describe_json_value(o) + ", not [column, row]",
                        "Example: \"origin\": [0, 0]; negative values start the region off the map's top-left corner.");
                originCol = int(std::floor(o[0].get<double>()));
                originRow = int(std::floor(o[1].get<double>()));
            }

            // The pictures and the biomes: everything is read and checked before the Tilemap is touched.
            auto elevation = load_painted(doc.elevation, I.world.import_limits());
            if (!elevation.ok()) throw CommandError("invalid_argument", elevation.error().message, elevation.error().hint);
            const int width = whole_arg(a, "width", 1, kMaxSide, std::min(elevation->w, kMaxSide));
            const int height = whole_arg(a, "height", 1, kMaxSide, std::min(elevation->h, kMaxSide));
            if (std::uint64_t(width) * std::uint64_t(height) > kMaxTileEditCells)
                bad("/width", "the region is " + std::to_string(width) + " x " + std::to_string(height) +
                                  " cells, more than " + std::to_string(kMaxTileEditCells),
                    "Use a smaller `width` and `height`, or fill the map in several regions with `origin`.");
            WorldGrid rainfall;
            if (!doc.rainfall.empty()) {
                auto r = load_painted(doc.rainfall, I.world.import_limits());
                if (!r.ok()) throw CommandError("invalid_argument", r.error().message, r.error().hint);
                rainfall = std::move(*r);
            }
            BiomesDoc biomes;
            if (doc.biomes.empty()) {
                biomes = default_biomes();
            } else {
                auto b = load_biomes(doc.biomes);
                if (!b.ok()) throw CommandError("invalid_argument", b.error().message, b.error().hint);
                biomes = std::move(*b);
            }

            const WorldMapParams params = world_map_params(doc);
            const float cell = params.size / float(std::max(std::max(width, height) - 1, 1));
            WorldGrid heights = resample(*elevation, width, height, cell);
            for (float& v : heights.v) v *= params.heightScale;  // painted 0..1 -> metres
            const WorldGrid rain = rainfall.empty() ? make_world_grid(width, height, cell, kDefaultRainfall)
                                                    : resample(rainfall, width, height, cell);
            auto moisture = rain_shadow(heights, rain, params);
            if (!moisture.ok()) throw CommandError("invalid_argument", moisture.error().message, moisture.error().hint);
            const std::vector<BiomeRule> rules = biome_rules(biomes);
            auto ids = classify_biomes(heights, *moisture, params, rules);
            if (!ids.ok()) throw CommandError("invalid_argument", ids.error().message, ids.error().hint);

            std::vector<int> perBiome(biomes.biomes.size(), 0);
            std::vector<std::string> names(ids->size());
            for (std::size_t i = 0; i < ids->size(); ++i) {
                const std::size_t id = (*ids)[i];
                ++perBiome[id];
                names[i] = biomes.biomes[id].tilemapTerrain;
            }

            // A biome that names a terrain the Tilemap lacks: say which biome, before anything is written.
            Json terrainNames = Json::array();
            if (tm->terrains.is_array())
                for (const Json& t : tm->terrains)
                    if (t.is_object() && t.contains("name") && t["name"].is_string()) terrainNames.push_back(t["name"]);
            std::vector<std::string> have;
            for (const Json& n : terrainNames) have.push_back(n.get<std::string>());
            for (std::size_t b = 0; b < biomes.biomes.size(); ++b) {
                const std::string& t = biomes.biomes[b].tilemapTerrain;
                if (perBiome[b] == 0 || t.empty() || std::find(have.begin(), have.end(), t) != have.end()) continue;
                bad("/biomes/" + std::to_string(b) + "/tilemapTerrain",
                    "biome '" + biomes.biomes[b].name + "' paints the terrain '" + t + "' but Tilemap '" +
                        I.world.id_of(e) + "' has " + (have.empty() ? "no terrains" : "only " + join(have, ", ")),
                    have.empty() ? "Add the terrain rules with tilemap.set_terrains (image.tileset.build writes them), "
                                   "or leave tilemapTerrain empty in the biome."
                                 : did_you_mean(t, have) + " Add the terrain to Tilemap.terrains, or change the biome's "
                                                           "tilemapTerrain in " +
                                       (doc.biomes.empty() ? std::string("a copy of the default biomes") : doc.biomes) + ".");
            }

            auto filled = fill_terrain_region(*tm, originCol, originRow, width, height, names, !dryRun);
            if (!filled.ok()) throw CommandError("invalid_argument", filled.error().message, filled.error().hint);
            if (!dryRun && filled->changed > 0) I.world.bump_revision(e);

            Json biomeCounts = Json::object(), untouched = Json::object();
            for (std::size_t b = 0; b < biomes.biomes.size(); ++b) {
                if (perBiome[b] == 0) continue;
                biomeCounts[biomes.biomes[b].name] = perBiome[b];
                if (biomes.biomes[b].tilemapTerrain.empty()) untouched[biomes.biomes[b].name] = perBiome[b];
            }
            Json cells = Json::array();
            for (const TileCell& c : filled->previous)
                cells.push_back(Json::object({{"col", c.col}, {"row", c.row}, {"tile", c.value}}));
            Json undo = Json::array();
            if (!dryRun && filled->changed > 0)
                undo.push_back("tilemap.set_tiles " +
                               Json::object({{"id", I.world.id_of(e)}, {"cells", cells}}).dump());
            Json out = Json::object({{"entity", I.world.id_of(e)},
                                     {"width", width},
                                     {"height", height},
                                     {"origin", Json::array({originCol, originRow})},
                                     {"cells", width * height},
                                     {"filled", filled->filled},
                                     {"outside", filled->outside},
                                     {"changed", filled->changed},
                                     {"terrains", counts_json(filled->perTerrain)},
                                     {"biomes", biomeCounts},
                                     {"untouchedBiomes", untouched},
                                     {"dryRun", dryRun},
                                     {"undo", undo}});
            return out;
        });
    // It reads project files and changes the running world only (the scene is saved by scene.save).
    declare_command_capabilities(I.commands, {{"tilemap.from_map", capability_sets::changes_state()}});
}

}  // namespace fa
