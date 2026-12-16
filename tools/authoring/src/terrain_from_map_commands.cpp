// terrain.from_map: a whole 3D world from a painted map (M112, docs/BIG_WORLDS_WORLDMAP.md). The painted elevation is refined to the
// terrain's resolution (detail noise and erosion on top of the painting), the hand-sculpt layer is added, the rain is dried behind the
// mountains, every cell gets a biome that paints the splat maps, rivers run downhill as Spline + Water entities that carve the bed,
// lakes fill the basins, and every biome that names scatter rules gets its ScatterRule entities.
//
// ONE UNDO STEP for the terrain: the heights, the splat maps and the splat files the command made are one TerrainStep (terrain.undo).
// The entities it makes (rivers, lakes, rules) and the terrain fields it sets are reported as command lines in `undo`, to run in order.
// Everything the command makes is named "<terrain>_map_river_<n>", "<terrain>_map_lake_<n>" or "<terrain>_map_scatter_...": running it
// again first removes every entity with those prefixes (and the carve of each river: terrain_spline_remove puts the ground back), so
// rivers never stack.
#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/core/world_map.h"
#include "fa/scene/components_world.h"
#include "fa/scene/spline.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_spline.h"
#include "fa/scene/world_map_doc.h"
#include "terrain3d_internal.h"
#include "world_map_load.h"

namespace fa {

namespace {

constexpr int kMaxLakes = 64;          // lakes one run makes (the largest basins first); the rest is reported
constexpr int kMaxRiverPoints = 1000;  // points of one river's Spline (kSplineMaxPoints is 1024)

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message + " (at " + pointer + ")", hint);
}
[[noreturn]] void fail(const Error& e) { throw CommandError("invalid_argument", e.message, e.hint); }

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

bool bool_arg(const Json& a, const char* key, bool fallback) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    if (!a[key].is_boolean())
        bad(std::string("/") + key,
            std::string("'") + key + "' is " + describe_json_value(a[key]) + ", not true or false",
            "Use true or false.");
    return a[key].get<bool>();
}

// A command through the registry; a refusal is rethrown with its own code, message and hint.
Json run(Engine::Impl& I, const char* name, const Json& args) {
    CommandResult r = I.commands.call(name, args);
    if (!r.ok) {
        auto text = [&](const char* k, const char* d) {
            return r.error.is_object() && r.error.contains(k) && r.error[k].is_string() ? r.error[k].get<std::string>()
                                                                                        : std::string(d);
        };
        throw CommandError(text("code", "invalid_argument"),
                           text("message", "The command failed.") + " (in " + name + ")", text("hint", ""));
    }
    return r.result;
}

std::string line(const char* name, const Json& args) { return std::string(name) + " " + args.dump(); }

bool starts_with(const std::string& s, const std::string& prefix) { return s.compare(0, prefix.size(), prefix) == 0; }

// The samples per side a map gets when `resolution` is not given: 4 times the longer side of the painting, 2^k + 1 between 129 and 1025.
int default_samples(const WorldGrid& painted) {
    const int want = std::clamp(4 * std::max(painted.w, painted.h), 128, 1024);
    int cells = 128;
    while (cells < want) cells *= 2;
    return cells + 1;
}

// ---------------------------------------------------------------------------------------------------------- scatter rules

// The ScatterRule a biome's JSON describes (the parser checked its keys and shapes), with the layer mask of the biome.
ScatterRule scatter_rule_of(const Json& j, int layer) {
    ScatterRule r;
    if (j.contains("meshes")) r.meshes = j["meshes"];
    auto num = [&](const char* k, float& f) {
        if (j.contains(k) && j[k].is_number()) f = float(j[k].get<double>());
    };
    auto pair = [&](const char* k, Vec2& v) {
        if (j.contains(k) && j[k].is_array() && j[k].size() == 2 && j[k][0].is_number() && j[k][1].is_number())
            v = {float(j[k][0].get<double>()), float(j[k][1].get<double>())};
    };
    num("density", r.density);
    num("minSpacing", r.minSpacing);
    num("alignToNormal", r.alignToNormal);
    pair("slopeRange", r.slopeRange);
    pair("heightRange", r.heightRange);
    pair("scaleRange", r.scaleRange);
    if (j.contains("seed") && j["seed"].is_number())
        r.seed = std::int32_t(std::clamp(j["seed"].get<double>(), -2147483648.0, 2147483647.0));
    r.layerMask = std::int32_t(1) << layer;
    return r;
}

// ---------------------------------------------------------------------------------------------------------- the old run

struct Removed {
    std::vector<std::string> ids;  // every entity a former run made, rivers' Waters included
    int rivers = 0, lakes = 0, rules = 0;
    std::vector<std::string> foreign;  // ids under a prefix that are none of the things a run makes (a user's entity)
};

std::vector<std::string> made_prefixes(const std::string& terrainId) {
    return {terrainId + "_map_river_", terrainId + "_map_lake_", terrainId + "_map_scatter_"};
}

Removed find_made(Engine::Impl& I, const std::string& terrainId) {
    Removed out;
    const auto prefixes = made_prefixes(terrainId);
    for (Entity en : I.world.entities()) {
        const std::string id = I.world.id_of(en);
        for (std::size_t k = 0; k < prefixes.size(); ++k) {
            if (!starts_with(id, prefixes[k])) continue;
            out.ids.push_back(id);
            if (k == 0 && I.world.get<Spline>(en)) ++out.rivers;
            if (k == 1 && I.world.get<Water>(en)) ++out.lakes;
            if (k == 2 && I.world.get<ScatterRule>(en)) ++out.rules;
            const bool ours = (k == 0 && (I.world.get<Spline>(en) || I.world.get<Water>(en))) ||
                              (k == 1 && I.world.get<Water>(en)) ||
                              (k == 2 && (I.world.get<ScatterRule>(en) || I.world.get<Foliage>(en)));
            if (!ours) out.foreign.push_back(id);
            break;
        }
    }
    return out;
}

// The entities of the last run go, rivers' carve first (the ground comes back bit for bit).
void remove_made(Engine::Impl& I, Entity terrain, const Removed& old) {
    for (const std::string& id : old.ids) {
        const Entity en = I.world.find_by_id(id);
        if (!en || !I.world.get<Spline>(en) || !terrain) continue;
        if (const TerrainSplineState* st = terrain_spline_state(I.world, terrain))
            for (const TerrainSplineEntry& entry : st->entries)
                if (entry.spline == en) {
                    auto r = terrain_spline_remove(I.world, terrain, en);
                    if (!r.ok()) fail(r.error());
                    break;
                }
    }
    for (const std::string& id : old.ids)
        if (I.world.find_by_id(id)) run(I, "scene.destroy", Json::object({{"id", id}}));
}

// ---------------------------------------------------------------------------------------------------------- the terrain's grid

// Where a sample (column, row) of the grid is in the world: the terrain is centred on its entity, row 0 is -Z.
struct TerrainFrame {
    Mat4 m;
    float size = 0.0f;
    int n = 0;
    float scale = 1.0f;  // Terrain.heightScale
    const std::vector<std::uint16_t>* raw = nullptr;

    float local_x(float col) const { return -size * 0.5f + col * size / float(n - 1); }
    float ground(float col, float row) const {  // bilinear local height of the quantized samples, in metres
        const float x = std::clamp(col, 0.0f, float(n - 1)), y = std::clamp(row, 0.0f, float(n - 1));
        const int x0 = std::min(int(x), n - 2), y0 = std::min(int(y), n - 2);
        const float fx = x - float(x0), fy = y - float(y0);
        auto at = [&](int c, int r) { return float((*raw)[std::size_t(r) * std::size_t(n) + std::size_t(c)]); };
        const float top = at(x0, y0) * (1.0f - fx) + at(x0 + 1, y0) * fx;
        const float bottom = at(x0, y0 + 1) * (1.0f - fx) + at(x0 + 1, y0 + 1) * fx;
        return (top * (1.0f - fy) + bottom * fy) * scale / kTerrainRawMax;
    }
    Vec3 world(float col, float row, float height) const {
        return m.transform_point({local_x(col), height, local_x(row)});
    }
};

std::uint16_t raw_of(float metres, float scale) {
    return std::uint16_t(std::floor(std::clamp(metres / scale, 0.0f, 1.0f) * kTerrainRawMax + 0.5f));
}

// ---------------------------------------------------------------------------------------------------------- the command

Json do_from_map(Engine::Impl& I, const Json& a) {
    // ---- the arguments (all checked before any work)
    if (!a.contains("entity") || !a["entity"].is_string() || a["entity"].get<std::string>().empty())
        bad("/entity",
            "'entity' is " + (a.contains("entity") ? describe_json_value(a["entity"]) : std::string("missing")) +
                ", not an entity id",
            "Give the id of the terrain entity, such as \"ground\"; it is made when no entity has that id.");
    const std::string id = a["entity"].get<std::string>();
    const bool hasMap = a.contains("map") && !a["map"].is_null();
    const bool hasElevation = a.contains("elevation") && !a["elevation"].is_null();
    if (hasMap && hasElevation)
        bad("/elevation", "both /map and /elevation are given",
            "Give one: `map` (a *.worldmap.json that names the picture) or `elevation` (the picture itself).");
    if (!hasMap && !hasElevation)
        bad("/map", "neither /map nor /elevation is given",
            "Pass `map` (assets/maps/island.worldmap.json) or `elevation` (assets/maps/island.png).");
    const bool dryRun = bool_arg(a, "dryRun", false);
    const bool wantRivers = bool_arg(a, "rivers", true);
    const bool wantLakes = bool_arg(a, "lakes", true);
    const bool wantScatter = bool_arg(a, "scatter", false);
    const bool save = bool_arg(a, "save", false);
    if (dryRun && save)
        bad("/save", "`save` is true and so is `dryRun`", "A dry run writes nothing: drop `save`, or drop `dryRun`.");

    WorldMapDoc doc;
    if (hasMap) {
        auto loaded = load_worldmap(world_map_read_path(a, "map", ".worldmap.json"));
        if (!loaded.ok()) fail(loaded.error());
        doc = *loaded;
    } else {
        doc.elevation = world_map_read_path(a, "elevation", ".png");
    }
    if (a.contains("rainfall") && !a["rainfall"].is_null())
        doc.rainfall = world_map_read_path(a, "rainfall", ".rain.png");
    if (a.contains("biomes") && !a["biomes"].is_null()) doc.biomes = world_map_read_path(a, "biomes", ".biomes.json");
    if (a.contains("seed") && !a["seed"].is_null())
        doc.seed = std::uint64_t(world_map_whole_arg(a, "seed", 0, 2147483647, 0));
    int resolution = 0;
    if (a.contains("resolution") && !a["resolution"].is_null())
        resolution = terrain_checked_samples(a["resolution"], "/resolution");
    const WorldMapParams params = world_map_params(doc);
    if (auto r = validate_world_map_params(params); !r.ok()) fail(r.error());

    // ---- the terrain entity: it exists with a Terrain, or it is made
    Entity e = I.world.find_by_id(id);
    Terrain3D* t = e ? I.world.get<Terrain3D>(e) : nullptr;
    if (e && !t)
        bad("/entity", "Entity '" + id + "' has no Terrain component",
            "Use the id of a terrain, or an id that no entity has (terrain.from_map makes the terrain). Terrains: "
            "terrain.create makes one.");
    const bool creating = !e;
    const bool hadFile = t && !t->heightmap.empty();
    std::shared_ptr<TerrainHeights> h;
    int n = 0;

    // ---- the pictures and the biomes
    auto elevation = load_painted_grid(doc.elevation, I.world.import_limits());
    if (!elevation.ok()) fail(elevation.error());
    WorldGrid rainfall;
    if (!doc.rainfall.empty()) {
        auto r = load_painted_grid(doc.rainfall, I.world.import_limits());
        if (!r.ok()) fail(r.error());
        rainfall = std::move(*r);
    }
    auto loadedBiomes = load_biomes_or_default(doc.biomes);
    if (!loadedBiomes.ok()) fail(loadedBiomes.error());
    const BiomesDoc biomes = std::move(*loadedBiomes);

    if (hadFile) {
        std::string problem;
        h = I.world.terrain().heights(I.world, e, &problem);
        if (!h)
            throw CommandError("invalid_argument",
                               problem.empty() ? "The heightmap of '" + id + "' cannot be used." : problem,
                               "Fix Terrain.heightmap, or clear it so terrain.from_map makes a new one.");
        n = h->samples;
        if (resolution != 0 && resolution != n)
            bad("/resolution", std::format("'{}' already has a {} x {} heightmap", id, n, n),
                "Leave resolution out to keep its size, or clear Terrain.heightmap to make a new grid.");
    } else {
        n = resolution != 0 ? resolution : default_samples(*elevation);
    }

    // The layers the biomes paint must exist (a terrain with no layers yet accepts any).
    const int layerCount = t && t->layers.is_array() ? int(t->layers.size()) : 0;
    for (std::size_t b = 0; b < biomes.biomes.size(); ++b) {
        const BiomeDef& bd = biomes.biomes[b];
        if (bd.layer >= 0 && layerCount > 0 && bd.layer >= layerCount)
            bad("/biomes/" + std::to_string(b) + "/layer",
                std::format("biome '{}' paints layer {} but Terrain.layers of '{}' has {} layer(s)", bd.name, bd.layer,
                            id, layerCount),
                "Add the layers to Terrain.layers (scene.set_component), or use a biomes file whose layers fit (" +
                    (doc.biomes.empty() ? std::string("a copy of the default biomes") : doc.biomes) + ").");
        for (std::size_t k = 0; k < bd.scatter.size(); ++k) {
            const std::string where = "/biomes/" + std::to_string(b) + "/scatter/" + std::to_string(k);
            const ScatterRule rule = scatter_rule_of(bd.scatter[k], std::max(bd.layer, 0));
            if (bd.layer < 0)
                bad(where, "biome '" + bd.name + "' has scatter rules but no `layer`",
                    "Give the biome a terrain layer (0..7): its rules grow where that layer is painted.");
            for (const WorldProblem& p : scatter_rule_problems(rule))
                if (p.error)
                    bad(where + p.pointer, "the scatter rule of biome '" + bd.name + "': " + p.message, p.hint);
            if (!(rule.density > 0.0f) || !std::isfinite(rule.density))
                bad(where + "/density",
                    "the scatter rule of biome '" + bd.name + "' has density " + std::to_string(rule.density),
                    "Write instances per square metre, above 0, for example 0.02.");
        }
    }

    // The files a new heightmap and new splat maps would get: judged by the write rules now, so a refusal changes nothing.
    std::string newHeightmap;
    if (!hadFile && !dryRun)
        newHeightmap = terrain_default_path(I, terrain_file_stem(id), "height", "png", "Terrain.heightmap");

    // ---- the grids (pure functions of the pictures and the parameters)
    auto refined = refine_detail(*elevation, params, n);
    if (!refined.ok()) fail(refined.error());
    WorldGrid heights = std::move(*refined);
    if (!doc.sculpt.empty())
        if (auto r = add_sculpt_layer(doc.sculpt, I.world.import_limits(), params.heightScale, heights); !r.ok())
            fail(r.error());
    const float cell = heights.cellSize;
    const WorldGrid rain =
        rainfall.empty() ? make_world_grid(n, n, cell, kDefaultRainfall) : resample_grid(rainfall, n, n, cell);
    auto moisture = rain_shadow(heights, rain, params);
    if (!moisture.ok()) fail(moisture.error());
    const std::vector<BiomeRule> rules = biome_rules(biomes);
    auto ids = classify_biomes(heights, *moisture, params, rules);
    if (!ids.ok()) fail(ids.error());

    // The Terrain's own range: heights are stored from 0 (heightOffset 0) up to heightScale, which is the map's, or the highest point
    // (rounded up to whole metres) when the detail rose above it. Heights below 0 are cut at 0.
    float peak = 0.0f;
    for (float& v : heights.v) {
        v = std::max(v, 0.0f);
        peak = std::max(peak, v);
    }
    const float terrainScale = std::max(params.heightScale, std::ceil(peak));
    std::vector<std::uint16_t> raw(heights.v.size());
    std::uint16_t minRaw = 65535, maxRaw = 0;
    for (std::size_t i = 0; i < raw.size(); ++i) {
        raw[i] = raw_of(heights.v[i], terrainScale);
        minRaw = std::min(minRaw, raw[i]);
        maxRaw = std::max(maxRaw, raw[i]);
    }

    std::vector<std::uint64_t> perBiome(biomes.biomes.size(), 0);
    for (std::uint8_t b : *ids) ++perBiome[b];

    // Water, from the refined heights.
    std::vector<RiverPath> riverPaths;
    std::vector<LakeBasin> basins;
    if (wantRivers) {
        auto flow = flow_accumulation(heights, rain);
        if (!flow.ok()) fail(flow.error());
        auto traced = trace_rivers(heights, *flow, params);
        if (!traced.ok()) fail(traced.error());
        riverPaths = std::move(*traced);
    }
    if (wantLakes) {
        auto found = fill_basins(heights, params);
        if (!found.ok()) fail(found.error());
        basins = std::move(*found);
    }

    // ---- the splat maps: each texel takes the layers of the four nearest cells' biomes (bilinear), so a border is one cell wide
    const bool paintsLayers = std::any_of(biomes.biomes.begin(), biomes.biomes.end(), [&](const BiomeDef& b) {
        return b.layer >= 0 && perBiome[std::size_t(&b - biomes.biomes.data())] > 0;
    });
    int highestLayer = -1;
    for (std::size_t b = 0; b < biomes.biomes.size(); ++b)
        if (perBiome[b] > 0) highestLayer = std::max(highestLayer, biomes.biomes[b].layer);
    int splatSize = 0, wantMaps = 0;
    std::vector<std::uint8_t> before[2], after[2];
    std::uint64_t paintedTexels = 0;
    if (paintsLayers) {
        wantMaps = (highestLayer >= 4 || (h && h->splat[1].valid())) ? 2 : 1;
        for (int k = 0; k < kTerrainSplatMaps; ++k)
            if (h && h->splat[std::size_t(k)].valid()) {
                if (splatSize != 0 && splatSize != h->splat[std::size_t(k)].size)
                    throw CommandError(
                        "invalid_argument",
                        std::format("Splat map 0 is {0} x {0} and splat map 1 is {1} x {1} pixels: they must be the "
                                    "same size to paint (at /splatMaps).",
                                    splatSize, h->splat[std::size_t(k)].size),
                        "Resize one of the two PNGs so both have the same size.");
                splatSize = h->splat[std::size_t(k)].size;
            }
        if (splatSize == 0) splatSize = std::min(n - 1, 1024);
        const std::size_t texels = std::size_t(splatSize) * std::size_t(splatSize);
        for (int k = 0; k < wantMaps; ++k) {
            const bool have = h && h->splat[std::size_t(k)].valid();
            before[k].assign(texels * 4, 0);
            if (have)
                before[k] = h->splat[std::size_t(k)].rgba;
            else if (k == 0)
                for (std::size_t p = 0; p < before[k].size(); p += 4) before[k][p] = 255;
            after[k] = before[k];
        }
        const int channels = 4 * wantMaps;
        for (int j = 0; j < splatSize; ++j) {
            const float py = (float(j) + 0.5f) / float(splatSize) * float(n - 1);
            const int y0 = std::min(int(py), n - 2);
            const float fy = py - float(y0);
            for (int i = 0; i < splatSize; ++i) {
                const float px = (float(i) + 0.5f) / float(splatSize) * float(n - 1);
                const int x0 = std::min(int(px), n - 2);
                const float fx = px - float(x0);
                const std::size_t at = (std::size_t(j) * std::size_t(splatSize) + std::size_t(i)) * 4;
                float w[8] = {};
                for (int q = 0; q < 4; ++q) {
                    const int cx = x0 + (q & 1), cy = y0 + (q >> 1);
                    const float weight = ((q & 1) ? fx : 1.0f - fx) * ((q >> 1) ? fy : 1.0f - fy);
                    if (weight <= 0.0f) continue;
                    const int layer = biomes.biomes[(*ids)[std::size_t(cy) * std::size_t(n) + std::size_t(cx)]].layer;
                    if (layer >= 0) {
                        w[layer] += weight;
                        continue;
                    }
                    float have[8] = {}, sum = 0.0f;  // a biome with no layer keeps what the texel has
                    for (int k = 0; k < wantMaps; ++k)
                        for (int c = 0; c < 4; ++c) {
                            have[k * 4 + c] = float(before[k][at + std::size_t(c)]);
                            sum += have[k * 4 + c];
                        }
                    if (sum <= 0.0f) {
                        w[0] += weight;
                    } else {
                        for (int c = 0; c < channels; ++c) w[c] += weight * have[c] / sum;
                    }
                }
                float total = 0.0f;
                for (int c = 0; c < channels; ++c) total += w[c];
                for (int c = 0; c < channels; ++c) w[c] = total > 0.0f ? w[c] / total : (c == 0 ? 1.0f : 0.0f);
                std::uint8_t bytes[8];
                terrain_quantize_weights(w, channels, bytes);
                for (int k = 0; k < wantMaps; ++k)
                    for (int c = 0; c < 4; ++c) after[k][at + std::size_t(c)] = bytes[k * 4 + c];
            }
        }
        for (int k = 0; k < wantMaps; ++k)
            for (std::size_t p = 0; p < before[k].size(); p += 4)
                if (std::memcmp(before[k].data() + p, after[k].data() + p, 4) != 0) ++paintedTexels;
    }

    // The files new splat maps would get (checked now: a refusal changes nothing).
    struct Fresh {
        int k;
        std::string path;
    };
    std::vector<Fresh> fresh;
    if (paintsLayers && !dryRun)
        for (int k = 0; k < wantMaps; ++k) {
            if (h && h->splat[std::size_t(k)].valid()) continue;
            std::string path;
            if (t && t->splatMaps.is_array() && std::size_t(k) < t->splatMaps.size() &&
                t->splatMaps[std::size_t(k)].is_string())
                path = t->splatMaps[std::size_t(k)].get<std::string>();
            const std::string where = "Terrain.splatMaps[" + std::to_string(k) + "]";
            if (!path.empty() && fs::exists(path))
                throw CommandError(
                    "invalid_argument",
                    where + " '" + path + "' exists but could not be loaded: " +
                        (h ? h->planesProblem
                           : "'" + id +
                                 "' has no heightmap yet, so the file is not read and painting would overwrite it"),
                    "Fix or delete the file, clear Terrain.splatMaps, or point it at another path.");
            if (!path.empty()) path = terrain_write_target(where, path);  // the project write rules, before any edit
            fresh.push_back({k, path});
        }
    if (!dryRun)
        for (Fresh& f : fresh) {
            const std::string where = "Terrain.splatMaps[" + std::to_string(f.k) + "]";
            f.path = f.path.empty()
                         ? terrain_default_path(I, terrain_file_stem(id), "splat" + std::to_string(f.k), "png", where)
                         : f.path;
        }

    // The rivers this run makes: the largest flows first, within the 64 modifiers a terrain holds (the ones it has of others count).
    int otherModifiers = 0;
    if (e)
        if (const TerrainSplineState* st = terrain_spline_state(I.world, e)) {
            const std::string prefix = id + "_map_river_";
            for (const TerrainSplineEntry& entry : st->entries)
                if (!starts_with(entry.splineId, prefix)) ++otherModifiers;
        }
    const int riverRoom = std::max(kTerrainSplineMaxModifiers - otherModifiers, 0);
    const int riversWanted = int(riverPaths.size());
    const int riversMade = std::min(riversWanted, riverRoom);
    const int lakesWanted = int(basins.size());
    const int lakesMade = std::min(lakesWanted, kMaxLakes);
    Json warnings = Json::array();
    if (riversMade < riversWanted)
        warnings.push_back(std::format(
            "{} river(s) were left out: a terrain holds {} spline modifiers and {} belong to other splines. "
            "Raise `riverThreshold` in the map or remove modifiers with terrain.remove_spline.",
            riversWanted - riversMade, kTerrainSplineMaxModifiers, otherModifiers));
    if (lakesMade < lakesWanted)
        warnings.push_back(std::format("{} lake(s) were left out: one run makes at most {} (the largest basins).",
                                       lakesWanted - lakesMade, kMaxLakes));
    if (layerCount == 0 && paintsLayers)
        warnings.push_back(
            "Terrain.layers is empty: the splat maps are painted but nothing shows them until the layers (each with an "
            "albedo texture) are added with scene.set_component.");
    if (otherModifiers > 0)
        warnings.push_back(std::format(
            "The terrain has {} spline modifier(s) of other splines (roads, rivers of your own): their "
            "pristine ground is the old heights, so apply them again (terrain.apply_spline) after this run.",
            otherModifiers));

    const Removed old = find_made(I, id);
    for (const std::string& fid : old.foreign)
        warnings.push_back("The entity '" + fid +
                           "' has the name prefix of the entities this command makes but is not a "
                           "river, lake or scatter rule of it: it is deleted with the rest. Rename it to keep it.");

    Json biomeCounts = Json::object();
    for (std::size_t b = 0; b < biomes.biomes.size(); ++b)
        if (perBiome[b] > 0) biomeCounts[biomes.biomes[b].name] = perBiome[b];
    Json layersPainted = Json::array();
    if (paintsLayers) {
        std::vector<bool> used(8, false);
        for (std::size_t b = 0; b < biomes.biomes.size(); ++b)
            if (perBiome[b] > 0 && biomes.biomes[b].layer >= 0) used[std::size_t(biomes.biomes[b].layer)] = true;
        for (int l = 0; l < 8; ++l)
            if (used[std::size_t(l)]) layersPainted.push_back(l);
    }
    int scatterRules = 0;
    for (const BiomeDef& b : biomes.biomes) scatterRules += int(b.scatter.size());

    Json out = Json::object(
        {{"entity", id},
         {"samples", n},
         {"size", round3(double(params.size))},
         {"heightScale", round3(double(terrainScale))},
         {"seaLevel", round3(double(params.seaLevel) * double(params.heightScale))},
         {"minHeight", round3(double(terrainScale) * double(minRaw) / 65535.0)},
         {"maxHeight", round3(double(terrainScale) * double(maxRaw) / 65535.0)},
         {"biomes", biomeCounts},
         {"layersPainted", layersPainted},
         {"paintedTexels", paintedTexels},
         {"rivers", riversMade},
         {"riversLeftOut", riversWanted - riversMade},
         {"lakes", lakesMade},
         {"lakesLeftOut", lakesWanted - lakesMade},
         {"scatterRules", scatterRules},
         {"replaced", Json::object({{"rivers", old.rivers}, {"lakes", old.lakes}, {"scatterRules", old.rules}})},
         {"createdEntity", creating},
         {"dryRun", dryRun}});
    if (dryRun) {
        out["undo"] = Json::array();
        out["warnings"] = warnings;
        return out;
    }

    // ================================================================================== from here on, the world changes
    std::vector<std::string> undoNewestFirst;  // in the order things were made: the undo runs it backwards
    remove_made(I, e, old);

    Json oldFields = Json::object();
    if (creating) {
        const Json spec = Json::object(
            {{"id", id},
             {"name", id},
             {"components",
              Json::object({{"Terrain", Json::object({{"size", Json::array({double(params.size), double(params.size)})},
                                                      {"heightScale", double(terrainScale)},
                                                      {"heightOffset", 0.0}})}})}});
        run(I, "scene.spawn", spec);
        e = I.world.find_by_id(id);
        t = e ? I.world.get<Terrain3D>(e) : nullptr;
        if (!t)
            throw CommandError("internal_error", "The terrain entity could not be made.", "This is a bug: report it.");
        undoNewestFirst.push_back(line("scene.destroy", Json::object({{"id", id}})));
    } else {
        Json want = Json::object({{"size", Json::array({double(params.size), double(params.size)})},
                                  {"heightScale", double(terrainScale)},
                                  {"heightOffset", 0.0}});
        Json was = Json::object({{"size", Json::array({double(t->size.x), double(t->size.y)})},
                                 {"heightScale", double(t->heightScale)},
                                 {"heightOffset", double(t->heightOffset)}});
        if (t->size.x != params.size || t->size.y != params.size || t->heightScale != terrainScale ||
            t->heightOffset != 0.0f) {
            run(I, "scene.set_component", Json::object({{"id", id}, {"component", "Terrain"}, {"fields", want}}));
            oldFields = was;
            out["sceneChanged"] = true;
        }
    }
    if (!hadFile) {
        h = TerrainHeights::flat(n, 0);
        I.world.terrain().adopt(e, newHeightmap, h);
        t->heightmap = newHeightmap;
        out["sceneChanged"] = true;
        if (!creating) oldFields["heightmap"] = "";
    }
    out["heightmap"] = t->heightmap;

    TerrainStep step;
    step.label = "terrain.from_map";
    {
        TerrainPatch p;
        p.plane = TerrainPlane::Heights;
        p.w = p.h = n;
        p.before.resize(raw.size() * 2);
        p.after.resize(raw.size() * 2);
        std::memcpy(p.before.data(), h->data.data(), p.before.size());
        std::memcpy(p.after.data(), raw.data(), p.after.size());
        std::uint64_t changed = 0;
        for (std::size_t i = 0; i < raw.size(); ++i)
            if (h->data[i] != raw[i]) ++changed;
        out["changedSamples"] = changed;
        if (changed > 0 || !hadFile) step.patches.push_back(std::move(p));
    }
    for (int k = 0; k < wantMaps; ++k) {
        if (before[k] == after[k]) continue;
        TerrainPatch p;
        p.plane = k == 0 ? TerrainPlane::Splat0 : TerrainPlane::Splat1;
        p.w = p.h = splatSize;
        p.before = before[k];
        p.after = after[k];
        step.patches.push_back(std::move(p));
    }
    if (!fresh.empty() &&
        !step.patches.empty()) {  // what terrain.undo puts back: the maps do not exist, Terrain.splatMaps as it is now
        step.created.splatMapsBefore = t->splatMaps;
        step.created.splatSize = splatSize;
        Json created = Json::array();
        for (const Fresh& f : fresh) {
            step.created.splat[std::size_t(f.k)] = true;
            step.created.splatPath[std::size_t(f.k)] = f.path;
            TerrainSplat& m = h->splat[std::size_t(f.k)];
            m = TerrainSplat{};
            m.size = splatSize;
            m.rgba.assign(std::size_t(splatSize) * std::size_t(splatSize) * 4, 0);
            if (f.k == 0)
                for (std::size_t p = 0; p < m.rgba.size(); p += 4) m.rgba[p] = 255;
            m.source = f.path;
            m.unsaved = true;
            ++m.version;
            if (!t->splatMaps.is_array()) t->splatMaps = Json::array();
            while (t->splatMaps.size() <= std::size_t(f.k)) t->splatMaps.push_back("");
            t->splatMaps[std::size_t(f.k)] = f.path;
            created.push_back(f.path);
        }
        out["createdFiles"] = created;
        out["sceneChanged"] = true;
    }
    const bool stepped = !step.patches.empty();
    // The Terrain fields come back AFTER terrain.undo (the lines run backwards): clearing Terrain.heightmap first would drop the
    // heightmap the step belongs to, and terrain.undo would find no history.
    if (!oldFields.empty() && !creating)
        undoNewestFirst.push_back(
            line("scene.set_component", Json::object({{"id", id}, {"component", "Terrain"}, {"fields", oldFields}})));
    if (stepped) {
        std::string why;
        if (!h->apply_step(std::move(step), &why))
            throw CommandError("internal_error", "The generated terrain did not fit its grid: " + why,
                               "This is a bug: report it.");
        undoNewestFirst.push_back(line("terrain.undo", Json::object({{"entity", id}})));
    }

    // ---- rivers and lakes (the ground is final: the carve is applied over it)
    TerrainFrame frame;
    frame.m = I.world.world_matrix(e);
    frame.size = params.size;
    frame.n = n;
    frame.scale = terrainScale;
    frame.raw = &raw;
    int riversDone = 0;
    for (int r = 0; r < riversMade; ++r) {
        const RiverPath& path = riverPaths[std::size_t(r)];
        if (path.points.size() < 2) continue;
        const int step2 =
            std::max(1, int((path.points.size() + std::size_t(kMaxRiverPoints) - 1) / std::size_t(kMaxRiverPoints)));
        std::vector<std::size_t> picks;
        for (std::size_t i = 0; i < path.points.size(); i += std::size_t(step2)) picks.push_back(i);
        if (picks.back() != path.points.size() - 1) picks.push_back(path.points.size() - 1);
        const float mouth =
            std::clamp(std::max(2.0f * cell, 3.0f + 60.0f * std::sqrt(std::max(path.flow, 0.0f))), 1.0f, 2000.0f);
        Json points = Json::array();
        float level =
            std::numeric_limits<float>::max();  // the water only runs downhill: the curve is the lowest ground so far
        for (std::size_t k = 0; k < picks.size(); ++k) {
            const Vec2 p = path.points[picks[k]];
            level = std::min(level, frame.ground(p.x, p.y));
            const Vec3 w = frame.world(p.x, p.y, level);
            const float along = picks.size() > 1 ? float(k) / float(picks.size() - 1) : 1.0f;
            points.push_back(Json::object({{"position", Json::array({double(w.x), double(w.y), double(w.z)})},
                                           {"width", double(mouth * (0.5f + 0.5f * along))}}));
        }
        const std::string splineId = id + "_map_river_" + std::to_string(r + 1);
        const Json spec = Json::object(
            {{"id", splineId},
             {"name", "river " + std::to_string(r + 1)},
             {"components", Json::object({{"Spline", Json::object({{"points", points}, {"width", double(mouth)}})}})}});
        try {
            run(I, "scene.spawn", spec);
            const Json river = run(I, "water.add_river",
                                   Json::object({{"spline", splineId},
                                                 {"terrain", id},
                                                 {"depth", double(std::clamp(0.12f * mouth, 1.0f, 8.0f))},
                                                 {"falloff", double(std::clamp(0.5f * mouth, 4.0f, 60.0f))}}));
            undoNewestFirst.push_back(line("scene.destroy", Json::object({{"id", splineId}})));
            undoNewestFirst.push_back(
                line("scene.destroy", Json::object({{"id", river.value("water", splineId + "_water")}})));
            undoNewestFirst.push_back(
                line("terrain.remove_spline", Json::object({{"terrain", id}, {"spline", splineId}})));
            ++riversDone;
        } catch (const CommandError& err) {
            if (I.world.find_by_id(splineId)) run(I, "scene.destroy", Json::object({{"id", splineId}}));
            warnings.push_back("river " + std::to_string(r + 1) + " was left out: " + err.what());
        }
    }
    out["rivers"] = riversDone;
    int lakesDone = 0;
    for (int k = 0; k < lakesMade; ++k) {
        const LakeBasin& basin = basins[std::size_t(k)];
        if (basin.cells.empty()) continue;
        int c0 = n, c1 = -1, r0 = n, r1 = -1;
        for (std::uint32_t c : basin.cells) {
            const int col = int(c % std::uint32_t(n)), row = int(c / std::uint32_t(n));
            c0 = std::min(c0, col);
            c1 = std::max(c1, col);
            r0 = std::min(r0, row);
            r1 = std::max(r1, row);
        }
        const float lakeLevel = std::max(basin.level - 0.05f, 0.0f);
        float minX = std::numeric_limits<float>::max(), maxX = -minX, minZ = minX, maxZ = -minX, worldY = 0.0f;
        for (int q = 0; q < 4; ++q) {
            const Vec3 w = frame.world(float((q & 1) ? c1 : c0) + ((q & 1) ? 0.5f : -0.5f),
                                       float((q & 2) ? r1 : r0) + ((q & 2) ? 0.5f : -0.5f), lakeLevel);
            minX = std::min(minX, w.x);
            maxX = std::max(maxX, w.x);
            minZ = std::min(minZ, w.z);
            maxZ = std::max(maxZ, w.z);
            worldY = w.y;
        }
        const std::string lakeId = id + "_map_lake_" + std::to_string(k + 1);
        try {
            const Json lake = run(I, "water.add_lake",
                                  Json::object({{"id", lakeId},
                                                {"name", "lake " + std::to_string(k + 1)},
                                                {"position", Json::array({double((minX + maxX) * 0.5f), double(worldY),
                                                                          double((minZ + maxZ) * 0.5f)})},
                                                {"size", Json::array({double(std::max(maxX - minX, 0.1f)),
                                                                      double(std::max(maxZ - minZ, 0.1f))})}}));
            undoNewestFirst.push_back(line("scene.destroy", Json::object({{"id", lake.value("water", lakeId)}})));
            ++lakesDone;
        } catch (const CommandError& err) {
            warnings.push_back("lake " + std::to_string(k + 1) + " was left out: " + err.what());
        }
    }
    out["lakes"] = lakesDone;

    // ---- the scatter rules of the biomes (one entity with a Foliage and a ScatterRule per rule), and optionally the scatter itself
    int rulesMade = 0;
    std::uint64_t instances = 0;
    for (std::size_t b = 0; b < biomes.biomes.size(); ++b) {
        const BiomeDef& bd = biomes.biomes[b];
        for (std::size_t k = 0; k < bd.scatter.size(); ++k) {
            const std::string ruleId = id + "_map_scatter_" + std::to_string(b) + "_" + terrain_file_stem(bd.name) +
                                       "_" + std::to_string(k + 1);
            Json rule = bd.scatter[k];
            rule["layerMask"] = std::int64_t(scatter_rule_of(bd.scatter[k], bd.layer).layerMask);
            rule["terrain"] = id;
            try {
                run(I, "scene.spawn",
                    Json::object({{"id", ruleId},
                                  {"name", bd.name + " scatter " + std::to_string(k + 1)},
                                  {"components", Json::object({{"Foliage", Json::object()}, {"ScatterRule", rule}})}}));
                undoNewestFirst.push_back(line("scene.destroy", Json::object({{"id", ruleId}})));
                ++rulesMade;
                if (wantScatter && perBiome[b] > 0) {
                    const Json r = run(I, "foliage.scatter", Json::object({{"entity", ruleId}}));
                    instances += r.value("instances", std::uint64_t(0));
                }
            } catch (const CommandError& err) {
                warnings.push_back("the scatter rule " + std::to_string(k + 1) + " of biome '" + bd.name +
                                   "' was left out: " + err.what());
            }
        }
    }
    out["scatterRules"] = rulesMade;
    if (wantScatter) out["instances"] = instances;

    I.world.bump_revision(e);
    if (save) {
        std::vector<std::string> written;
        auto r = save_terrain_files(I.world, e, &written, caller_capabilities().has(Capability::WriteAnywhere));
        if (!r.ok())
            throw CommandError("write_failed",
                               r.error().message + " The edit stays in memory (terrain.undo reverts it).",
                               r.error().hint);
        Json files = Json::array();
        for (const std::string& f : written) files.push_back(f);
        out["saved"] = files;
    }
    out["unsaved"] = h->any_unsaved();
    out["undoDepth"] = h->undo_depth();
    // the last thing made is the first thing taken away
    Json undo = Json::array();
    for (auto it = undoNewestFirst.rbegin(); it != undoNewestFirst.rend(); ++it) undo.push_back(*it);
    out["undo"] = undo;
    out["warnings"] = warnings;
    return out;
}

}  // namespace

void register_terrain_from_map_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"terrain.from_map",
         "Build a whole 3D world from a painted map: heights with detail, biome paint, rivers, lakes and scatter "
         "rules.",
         "Reads a painted elevation PNG (a `*.worldmap.json` `map`, or `elevation` directly, plus optional `rainfall` "
         "and "
         "`biomes`) and fills the Terrain of `entity` (made when no entity has that id): the painting is refined to "
         "`resolution` "
         "samples (noise and erosion add the detail a painting cannot hold; the painted mountains stay), the "
         "document's sculpt "
         "layer is added, the rain is dried behind the mountains, every cell gets a biome and the biome's `layer` is "
         "painted into "
         "the splat maps. Rivers become Spline + Water entities that carve their bed (water.add_river) and lakes "
         "become Water "
         "planes over the basins (water.add_lake). The biomes' scatter rules become ScatterRule entities; `scatter` "
         "also runs "
         "foliage.scatter. The terrain edit is ONE undo step (terrain.undo); `undo` lists every command line to run, "
         "in order. "
         "`dryRun` computes and reports without writing. Example: terrain.from_map {\"entity\":\"world\",\"map\":"
         "\"assets/maps/island.worldmap.json\",\"resolution\":513}" FA_COMMAND_DETAILS
         "Result: {entity, samples, size, heightScale, seaLevel, minHeight, maxHeight, biomes {name: samples}, "
         "layersPainted, "
         "paintedTexels, rivers, riversLeftOut, lakes, lakesLeftOut, scatterRules, instances?, replaced, "
         "createdEntity, "
         "dryRun, heightmap, changedSamples, saved?, unsaved, undoDepth, undo, warnings}. "
         "Give `map` or `elevation`, not both. With `map` the document supplies the seed, size, heightScale, seaLevel, "
         "latitudes, wind, the biomes file and the sculpt layer; `rainfall`, `biomes` and `seed` given here replace "
         "the "
         "document's. ORIENTATION: row 0 of the picture (its top, north) is the -Z edge of the terrain and its left "
         "column the "
         "-X edge; the terrain is centred on its entity. The command sets Terrain.size to [size, size], "
         "Terrain.heightScale to "
         "the document's heightScale (higher when the detail rises above it, rounded up to whole metres) and "
         "Terrain.heightOffset to 0 (heights are stored from 0 up; the sculpt layer and the detail cannot dig below "
         "0). "
         "`resolution` is samples per side (2^k + 1, 33..4097; default 4 times the picture's longer side between 129 "
         "and "
         "1025); a terrain that has a heightmap keeps its size. Rivers: every river the map holds, the largest flow "
         "first, at "
         "most 64 splines modifiers on the terrain (`riversLeftOut` counts the rest); each is a Spline entity "
         "`<entity>_map_river_<n>` with its Water `<entity>_map_river_<n>_water`; the curve is the lowest ground so "
         "far "
         "(water only runs downhill) and widens from the source to the mouth. Lakes: `<entity>_map_lake_<n>`, the "
         "largest "
         "basins first (at most 64), a rectangle over the basin's bounding box at its level (on a rotated terrain, the "
         "axis-aligned world box of the box's four corners). Scatter rules: "
         "`<entity>_map_scatter_<biomeIndex>_<biomeName>_<k>` (a Foliage with the biome's ScatterRule, limited to the "
         "biome's layer and "
         "this "
         "terrain). RUNNING IT AGAIN replaces: every entity of those names is removed first and every river's carve is "
         "taken back, so rivers never stack; rename an entity of yours if its id starts with one of those prefixes. A "
         "foliage "
         "file a former `scatter` wrote stays on disk. Rivers and lakes are skipped with `rivers`/`lakes` false. The "
         "undo "
         "lines remove what this run made and put the terrain back; the entities an earlier run made are not brought "
         "back "
         "(run the command again with the old inputs). Splat maps are painted at their size (or 1024 texels, at most "
         "the "
         "heightmap's cells) with a border one cell wide; a biome with no `layer` keeps the weights the texel has. The "
         "ocean "
         "is yours: `seaLevel` in the result is the height in metres for water.add_ocean. With no Terrain.layers the "
         "paint is "
         "stored but nothing shows it (`warnings`). `save` writes the terrain files.",
         parse_schema(R"json({"type":"object","additionalProperties":false,"required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id of the terrain entity (it has a Terrain component). An id that no entity has makes a new terrain."},
               "map":{"type":"string","x-fa-path":"read","description":"Project path of a *.worldmap.json: the elevation, rainfall, biomes, seed, size, latitude, wind and sculpt layer come from it. Give this or `elevation`."},
               "elevation":{"type":"string","x-fa-path":"read","description":"Project path of the painted elevation PNG (gray, 8 or 16 bit; white = highest). Give this or `map`."},
               "rainfall":{"type":"string","x-fa-path":"read","description":"Project path of the painted rainfall PNG (white = wettest). Replaces the map's. Without any, moisture is uniform 0.5."},
               "biomes":{"type":"string","x-fa-path":"read","description":"Project path of a *.biomes.json. Replaces the map's. Without any, the built-in default set is used."},
               "seed":{"type":"integer","minimum":0,"maximum":2147483647,"description":"World seed (replaces the map's): the same seed and pictures give the same world."},
               "resolution":{"type":"integer","minimum":33,"maximum":4097,"description":"Samples per side of the heightmap: 2^k + 1 (33 ... 4097). Default: 4 times the picture's longer side, 129 to 1025. A terrain that has a heightmap keeps its size."},
               "rivers":{"type":"boolean","default":true,"description":"Make the rivers (a Spline + Water each, carved into the ground)."},
               "lakes":{"type":"boolean","default":true,"description":"Make the lakes (a Water plane over each basin)."},
               "scatter":{"type":"boolean","default":false,"description":"Also run foliage.scatter on the ScatterRule entities of the biomes (the rules are made either way)."},
               "save":{"type":"boolean","default":false,"description":"Also write the changed terrain files now (atomic)."},
               "dryRun":{"type":"boolean","description":"Report what would be made (counts, biomes, rivers, lakes) and change nothing."}}})json"),
         false, "world"},
        [&I](const Json& a) { return do_from_map(I, a); });
    declare_command_capabilities(I.commands, {{"terrain.from_map", capability_sets::edits_project()}});
}

}  // namespace fa
