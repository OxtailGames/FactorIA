// The two documents of "Worlds from a painted map" (M112, docs/BIG_WORLDS_WORLDMAP.md): `*.biomes.json` (what grows where) and
// `*.worldmap.json` (the painted pictures, the seed and the size of one world). Both are plain data: this file parses them,
// writes them back (Json both ways: a parse of what a writer wrote is equal to the original) and maps them onto the pure
// algorithms of fa/core/world_map.h. Neither touches a World, a terrain or a picture; the commands (terrain.from_map and the
// others) read the pictures and build the world.
//
// ---- `*.biomes.json` ----
//   {"format": "factoria.biomes/1",
//    "biomes": [{"name": "forest", "minHeight": 0.14, "maxHeight": 0.65, "minMoisture": 0.45, "maxMoisture": 1,
//                "minLatitude": 0, "maxLatitude": 90, "layer": 4, "tilemapTerrain": "forest",
//                "scatter": [{"meshes": [{"mesh": "assets/models/oak.glb", "weight": 1}], "density": 0.02}]}, ...]}
// A biome is a box in (height, moisture, |latitude|); every range is inclusive. The list is ORDERED: the FIRST biome whose box
// holds a cell wins, so the specific biomes (snow, beach) go before the general ones; a cell no biome holds takes the LAST
// biome, so the last one is the fallback and should cover everything. Height is 0..1 of the world map's `heightScale`, moisture
// 0..1, latitude the absolute degrees 0..90.
//
// ---- `*.worldmap.json` ----
//   {"format": "factoria.worldmap/1", "elevation": "assets/maps/island.png", "rainfall": "assets/maps/island.rain.png",
//    "seed": 7, "size": 2048, "heightScale": 400, "seaLevel": 0.1, "latitude": [30, 50], "windDirection": 90,
//    "biomes": "assets/maps/island.biomes.json", "sculpt": "assets/maps/island.sculpt.png"}
// Only "elevation" is required; every other field has the default of WorldMapDoc.
//
// Errors are the engine's usual teaching errors: the file, the JSON pointer, what is wrong, how to fix it, and a "did you mean"
// for an unknown key (as parse_daycycle).
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/core/world_map.h"

namespace fa {

inline constexpr const char* kBiomesFormat = "factoria.biomes/1";
inline constexpr const char* kWorldMapFormat = "factoria.worldmap/1";
inline constexpr int kMaxBiomeScatterRules = 8;  // `scatter` entries of one biome

// ----------------------------------------------------------------------------------------------------------- biomes --
struct BiomeDef {
    std::string name;  // unique in the document, non-empty: "forest". Messages, tests and the editor use it
    // The box the biome holds, every range inclusive and min <= max.
    float minHeight = 0.0f, maxHeight = 1.0f;       // 0..1 of the world map's heightScale
    float minMoisture = 0.0f, maxMoisture = 1.0f;   // 0..1 (after the rain shadow)
    float minLatitude = 0.0f, maxLatitude = 90.0f;  // degrees, absolute latitude: 0 = equator, 90 = a pole
    // The terrain layer (Terrain.layers index, 0..7) painted where the biome is; -1 = none (the cell keeps the layer it has).
    int layer = -1;
    // The name of a terrain of the Tilemap's `terrains` (autotile) that tilemap.from_map paints for the biome; "" = the
    // biome is left empty in the 2D map.
    std::string tilemapTerrain;
    // ScatterRule component fields (fa/scene/components_world.h), at most kMaxBiomeScatterRules: each is an object with the
    // JSON keys of a ScatterRule ("meshes" (required, at least one {"mesh","weight"}), "density", "minSpacing", "slopeRange",
    // "heightRange", "scaleRange", "alignToNormal", "seed"). The command sets `layerMask` to the bit of `layer` and `terrain` to
    // the terrain, so the document may set neither (and a biome with scatter needs a `layer` >= 0). Kept as the JSON the
    // author wrote (parse checks the keys and the shape, the scatter command checks the values with scatter_rule_problems).
    Json scatter = Json::array();
};

struct BiomesDoc {
    std::vector<BiomeDef> biomes;  // 1..kMaxBiomes, ordered: the first match wins, the last is the fallback
};

// Parses a document. `source` names it in errors (the file path).
Result<BiomesDoc> parse_biomes(const Json& json, std::string_view source);
// The canonical JSON of a document (every key written, "scatter" only when not empty); parse_biomes(biomes_to_json(d)) == d.
Json biomes_to_json(const BiomesDoc& doc);
// Reads and parses `path` (through fa::fs, so a packed game reads it too).
Result<BiomesDoc> load_biomes(std::string_view path);
// The biomes a world map uses when it names none: ocean, beach, snow, tundra, rock, desert, rainforest, forest and grassland (the
// fallback), on the terrain layers 0 grass, 1 sand, 2 rock, 3 snow, 4 forest floor. No scatter (the engine ships no tree models).
BiomesDoc default_biomes();
// The classifier rules of a document, in order: what classify_biomes takes. The biome id of a cell is the index in the list.
std::vector<BiomeRule> biome_rules(const BiomesDoc& doc);

// ---------------------------------------------------------------------------------------------------------- worldmap --
struct WorldMapDoc {
    std::string
        elevation;  // project path of the elevation PNG (8 or 16 bit gray; a colour PNG is read as its luminance). Required
    std::string
        rainfall;  // project path of the rainfall PNG, same kinds; "" = none (uniform moisture 0.5 before the rain shadow)
    std::uint64_t seed = 0;       // the same seed and pictures give the same world
    float size = 2048.0f;         // metres of the terrain side (the terrain is square)
    float heightScale = 400.0f;   // metres of a white pixel
    float seaLevel = 0.1f;        // 0..1 of heightScale: the sea surface; rivers end there, no lake forms under it
    float latitudeMin = 30.0f;    // degrees of the south (bottom) edge
    float latitudeMax = 50.0f;    // degrees of the north (top) edge
    float windDirection = 90.0f;  // compass bearing the wind blows TOWARDS, 0..360 (90 = towards east: westerly wind)
    std::string biomes;           // project path of a *.biomes.json; "" = default_biomes()
    // Project path of the hand-sculpt layer: a 16-bit gray PNG at the terrain's resolution (or any size, sampled
    // bilinearly), 32768 = no change, one unit = heightScale / 65535 metres; added after the generation, so repainting the map keeps
    // the sculpting. "" = none.
    std::string sculpt;
};

// Parses a document (see the header comment for the form; the defaults are those of WorldMapDoc).
Result<WorldMapDoc> parse_worldmap(const Json& json, std::string_view source);
// The canonical JSON of a document (every key; the optional paths only when not empty); parse_worldmap(worldmap_to_json(d)) == d.
Json worldmap_to_json(const WorldMapDoc& doc);
Result<WorldMapDoc> load_worldmap(std::string_view path);
// The parameters the algorithms of fa/core/world_map.h take, from the document (every other parameter keeps its default).
WorldMapParams world_map_params(const WorldMapDoc& doc);

bool operator==(const BiomeDef& a, const BiomeDef& b);
bool operator==(const BiomesDoc& a, const BiomesDoc& b);
bool operator==(const WorldMapDoc& a, const WorldMapDoc& b);

}  // namespace fa
