// tilemap.fov and tilemap.line_of_sight: sight on the cells of a Tilemap (M103.4). The algorithms are in
// engine/physics/src/grid_sight.cpp (symmetric shadowcasting); this file reads the Tilemap, checks the arguments with errors
// that teach, and writes the "explored" memory (TileMemory, fa/scene/tile_memory.h).
#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "level_gen_common.h"
#include "fa/core/capability.h"
#include "fa/core/strings.h"
#include "fa/physics/grid_sight.h"
#include "fa/scene/tile_memory.h"
#include "fa/scene/tilemap.h"

namespace fa {

namespace {

using level_gen_detail::bad_arg;
using level_gen_detail::bool_arg;
using level_gen_detail::int_arg;
using level_gen_detail::whole_number;

constexpr std::size_t kMaxRowsCells = 16384;  // `rows` is left out when the window is bigger than this many cells
constexpr std::size_t kMaxListed = 4096;      // cells listed by `cells` / a line, at most
constexpr int kMaxRadius = 1000000;

void check_keys(const Json& a, std::initializer_list<const char*> allowed) {
    std::vector<std::string> names;
    for (const char* n : allowed) names.emplace_back(n);
    if (!a.is_object()) bad_arg("The arguments must be an object, got " + describe_json_value(a));
    for (auto it = a.begin(); it != a.end(); ++it) {
        if (std::find(names.begin(), names.end(), it.key()) != names.end()) continue;
        std::string valid;
        for (const std::string& n : names) valid += (valid.empty() ? "" : ", ") + n;
        bad_arg("Unknown argument '" + it.key() + "'. " + did_you_mean(it.key(), names),
                "Valid arguments: " + valid + ".");
    }
}

std::pair<int, int> cell_arg(const Json& a, const char* key, int width, int height) {
    const std::string ptr = std::string("/") + key;
    if (!a.contains(key))
        bad_arg("Missing '" + std::string(key) + "' (" + ptr + ")",
                "Pass a cell [col, row], 0-based, row 0 = the TOP row. Example: \"" + std::string(key) + "\": [3, 2].");
    const Json& v = a[key];
    long long c = 0, r = 0;
    if (!v.is_array() || v.size() != 2 || !whole_number(v[0], c) || !whole_number(v[1], r))
        bad_arg("'" + std::string(key) + "' (" + ptr + ") must be a cell [col, row] of two whole numbers, got " +
                    describe_json_value(v),
                "Example: \"" + std::string(key) + "\": [3, 2] (col 3, row 2; row 0 is the TOP row).");
    if (c < 0 || r < 0 || c >= width || r >= height)
        bad_arg("'" + std::string(key) + "' (" + ptr + ") is the cell [" + std::to_string(c) + ", " +
                    std::to_string(r) + "], outside the " + std::to_string(width) + " x " + std::to_string(height) +
                    " map",
                "Columns run 0.." + std::to_string(width - 1) + " and rows 0.." + std::to_string(height - 1) +
                    " (row 0 is the TOP row). tilemap.cell_at turns a world position into a cell.");
    return {int(c), int(r)};
}

// The Tilemap of the entity `a[key]` and its size; the entity too.
struct MapRef {
    Entity entity;
    const Tilemap* tm = nullptr;
    TilemapSize size;
};

MapRef need_map(Engine::Impl& I, const Json& a, const char* key) {
    MapRef m;
    if (!a.contains(key))
        bad_arg(
            "Missing '" + std::string(key) + "': the id of an entity with a Tilemap",
            "Example: {\"tilemap\": \"ground\", \"from\": [3, 2], \"radius\": 8}. scene.list_entities lists the ids.");
    m.entity = need_entity(I.world, a, key);
    m.tm = I.world.get<Tilemap>(m.entity);
    if (!m.tm)
        bad_arg("Entity '" + a[key].get<std::string>() + "' has no Tilemap component",
                "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap').");
    m.size = tilemap_size(*m.tm);
    if (!tilemap_cells_ok(m.size))
        bad_arg("The Tilemap of '" + a[key].get<std::string>() + "' has no cells to look at (" +
                    std::to_string(m.size.width) + " x " + std::to_string(m.size.height) + ")",
                "Give the Tilemap a width, a height and tiles first.");
    return m;
}

// The tiles that block sight: `blocking` (tile numbers; -1 = the empty cells), else the Tilemap's solidTiles.
std::vector<int> blocking_tiles(const Json& a, const Tilemap& tm) {
    std::vector<int> out;
    const Json* list = &tm.solidTiles;
    const char* where = "Tilemap.solidTiles";
    if (a.contains("blocking")) {
        list = &a["blocking"];
        where = "blocking";
    }
    if (!list->is_array()) {
        bad_arg(std::string("'") + where + "' must be an array of tile numbers, got " + describe_json_value(*list),
                "Example: \"blocking\": [1, 4] (tiles 1 and 4 block sight; -1 would make the empty cells block).");
    }
    for (std::size_t i = 0; i < list->size(); ++i) {
        long long v = 0;
        if (!whole_number((*list)[i], v) || v < -1 || v > kTileIndexMask)
            bad_arg("'/blocking/" + std::to_string(i) +
                        "' must be a tile number (a whole number, -1 for empty cells), got " +
                        describe_json_value((*list)[i]),
                    "A tile number is the index in the tileset; flip flags are not part of it.");
        out.push_back(int(v));
    }
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
    return out;
}

SightBlocks blocks_of(const Tilemap& tm, const TilemapSize& size, const std::vector<int>& blocking) {
    return [&tm, size, &blocking](int c, int r) {
        const int t = tile_index(tilemap_tile_at(tm, size, c, r));
        return std::binary_search(blocking.begin(), blocking.end(), t);
    };
}

SightOptions sight_options(const Json& a) {
    SightOptions o;
    o.radius = int_arg(a, "radius", -1, -1, kMaxRadius,
                       "Radius in cells (0 = only your own cell); leave it out, or pass -1, for no limit.");
    if (a.contains("metric")) {
        const std::vector<std::string> names = {"euclidean", "chebyshev", "manhattan"};
        if (!a["metric"].is_string() || !sight_metric_from_name(a["metric"].get<std::string>(), o.metric)) {
            const std::string got =
                a["metric"].is_string() ? a["metric"].get<std::string>() : describe_json_value(a["metric"]);
            bad_arg("'metric' (/metric) must be one of euclidean, chebyshev, manhattan, got '" + got + "'. " +
                        did_you_mean(got, names),
                    "euclidean (default) is a disc, chebyshev a square, manhattan a diamond.");
        }
    }
    return o;
}

Json cell_json(int c, int r) { return Json::array({c, r}); }

const char* kSightDetails =
    "Sight treats the cells as a square grid, also on an isometric Tilemap. The viewer always sees its own cell, even "
    "when that cell blocks; cells outside the map are never seen. Blocking cells (walls) are themselves seen when any "
    "part of them is reached. Sight is symmetric: two open cells within the radius see each other or neither does. "
    "`blocking` is a list of tile numbers (flip flags are not part of them); left out, the Tilemap's `solidTiles` "
    "block, "
    "which are also the tiles that stop Light2D shadows when `occludesLight` is on, so a lit game and its fog agree. ";

}  // namespace

void register_sight_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    const char* blockingDoc =
        "Tile numbers that block sight; -1 means the empty cells. Default: the Tilemap's solidTiles.";
    const Json fovSchema = Json::parse(std::string(R"json({"type":"object","required":["tilemap","from"],"properties":{
        "tilemap":{"type":"string","description":"Id or name of the entity with the Tilemap."},
        "from":{"type":"array","items":{"type":"integer"},"description":"The viewer's cell [col, row], 0-based, row 0 = the TOP row. It must be inside the map."},
        "radius":{"type":"integer","minimum":-1,"maximum":1000000,"description":"How far the viewer sees, in cells, measured by `metric` (0 = only its own cell). Default: no limit (the whole map)."},
        "metric":{"type":"string","enum":["euclidean","chebyshev","manhattan"],"default":"euclidean","description":"How the radius measures distance: euclidean = a disc (dx*dx + dy*dy <= radius*radius), chebyshev = a square, manhattan = a diamond."},
        "blocking":{"type":"array","items":{"type":"integer"},"description":")json") +
                                       blockingDoc + R"json("},
        "memory":{"type":"string","description":"Id or name of an entity with a TileMemory component: the cells in sight are marked as explored there (the memory starts over when the map's size changed). Without it nothing is written."},
        "cells":{"type":"boolean","default":false,"description":"Also list the cells in sight as [[col,row],...] in row-major order (at most 4096; `cellsTruncated` says when more were left out)."},
        "rows":{"type":"boolean","default":true,"description":"Return the window of cells as `rows`: one string per row, '#' = in sight, '.' = not. Left out automatically (rowsOmitted) when the window is over 16384 cells."}}})json");
    I.commands.add(
        {"tilemap.fov",
         "Field of view on a Tilemap: which cells a viewer sees, with walls that block, and optional fog-of-war "
         "memory.",
         "Symmetric shadowcasting from the cell `from`, up to `radius` cells (measured by `metric`), walls = "
         "`blocking` "
         "(default the Tilemap's solidTiles). With `memory` (an entity with TileMemory) the cells in sight are also "
         "marked "
         "explored. Example: {\"tilemap\":\"ground\",\"from\":[12,7],\"radius\":8,\"memory\":\"player\"}. Returns "
         "{from, "
         "radius, metric, window:{col,row,width,height}, count, rows, memory?}." FA_COMMAND_DETAILS
         "Read-only unless `memory` is given. " +
             std::string(kSightDetails) +
             "RESULT: `window` is the box of cells that was looked at (the radius clipped to the map); `rows` is that "
             "box as strings ('#' in sight), left out with `rowsOmitted: true` when it is over 16384 cells (use "
             "`cells` or "
             "a smaller radius); `count` is the number of cells in sight, also when `rows` is left out; `cells` (when "
             "asked) "
             "lists them, at most 4096. With `memory`: `memory: {entity, newlyExplored, explored, total, reset}`, "
             "where "
             "`reset` is true when the memory belonged to another map size and started over. Writing the memory "
             "decodes "
             "and encodes the whole map (width * height cells), so on a big map call it once per move, not per frame.",
         fovSchema, false, "scene"},
        [&I](const Json& a) {
            check_keys(a, {"tilemap", "from", "radius", "metric", "blocking", "memory", "cells", "rows"});
            const MapRef m = need_map(I, a, "tilemap");
            const auto from = cell_arg(a, "from", m.size.width, m.size.height);
            const SightOptions opt = sight_options(a);
            const std::vector<int> blocking = blocking_tiles(a, *m.tm);
            const bool wantCells = bool_arg(a, "cells", false);
            const bool wantRows = bool_arg(a, "rows", true);
            Entity memEntity;
            TileMemory* mem = nullptr;
            if (a.contains("memory") && !a["memory"].is_null()) {
                memEntity = need_entity(I.world, a, "memory");
                mem = I.world.get<TileMemory>(memEntity);
                if (!mem)
                    bad_arg("Entity '" + a["memory"].get<std::string>() + "' has no TileMemory component (/memory)",
                            "Add one: scene.add_component {\"entity\":\"" + a["memory"].get<std::string>() +
                                "\",\"component\":\"TileMemory\"}. It stores which cells were explored.");
            }
            const SightField f = sight_fov(m.size.width, m.size.height, blocks_of(*m.tm, m.size, blocking), from.first,
                                           from.second, opt);
            Json out = Json::object();
            out["from"] = cell_json(from.first, from.second);
            out["radius"] = opt.radius;
            out["metric"] = sight_metric_name(opt.metric);
            out["window"] = Json::object({{"col", f.col0}, {"row", f.row0}, {"width", f.width}, {"height", f.height}});
            out["count"] = f.count;
            if (wantRows) {
                if (std::size_t(f.width) * std::size_t(f.height) > kMaxRowsCells) {
                    out["rowsOmitted"] = true;
                } else {
                    Json rows = Json::array();
                    for (int r = 0; r < f.height; ++r) {
                        std::string s(std::size_t(f.width), '.');
                        for (int c = 0; c < f.width; ++c)
                            if (f.mask[std::size_t(r) * std::size_t(f.width) + std::size_t(c)]) s[std::size_t(c)] = '#';
                        rows.push_back(s);
                    }
                    out["rows"] = rows;
                }
            }
            if (wantCells) {
                Json cells = Json::array();
                for (int r = 0; r < f.height; ++r)
                    for (int c = 0; c < f.width; ++c)
                        if (f.mask[std::size_t(r) * std::size_t(f.width) + std::size_t(c)]) {
                            if (cells.size() >= kMaxListed) {
                                out["cellsTruncated"] = true;
                                r = f.height;
                                break;
                            }
                            cells.push_back(cell_json(f.col0 + c, f.row0 + r));
                        }
                out["cells"] = cells;
            }
            if (mem) {
                const int w = m.size.width, h = m.size.height;
                const bool reset = !mem->runs.empty() && !tile_memory_fits(*mem, w, h);
                std::vector<std::uint8_t> mask = tile_memory_decode(*mem, w, h);
                std::uint64_t fresh = 0, total = 0;
                for (int r = 0; r < f.height; ++r)
                    for (int c = 0; c < f.width; ++c) {
                        if (!f.mask[std::size_t(r) * std::size_t(f.width) + std::size_t(c)]) continue;
                        std::uint8_t& cell = mask[std::size_t(f.row0 + r) * std::size_t(w) + std::size_t(f.col0 + c)];
                        if (!cell) {
                            cell = 1;
                            ++fresh;
                        }
                    }
                for (std::uint8_t v : mask) total += v;
                if (fresh > 0 || reset || mem->width != w || mem->height != h) {
                    tile_memory_encode(*mem, w, h, mask);
                    I.world.bump_revision(memEntity);
                }
                out["memory"] = Json::object({{"entity", I.world.id_of(memEntity)},
                                              {"newlyExplored", fresh},
                                              {"explored", total},
                                              {"total", std::uint64_t(w) * std::uint64_t(h)},
                                              {"reset", reset}});
            }
            return out;
        });

    const Json losSchema =
        Json::parse(std::string(R"json({"type":"object","required":["tilemap","from","to"],"properties":{
        "tilemap":{"type":"string","description":"Id or name of the entity with the Tilemap."},
        "from":{"type":"array","items":{"type":"integer"},"description":"The viewer's cell [col, row], 0-based, row 0 = the TOP row."},
        "to":{"type":"array","items":{"type":"integer"},"description":"The cell looked at [col, row]."},
        "radius":{"type":"integer","minimum":-1,"maximum":1000000,"description":"Optional limit, in cells measured by `metric`: a target farther away is not visible. Default: no limit."},
        "metric":{"type":"string","enum":["euclidean","chebyshev","manhattan"],"default":"euclidean","description":"How the radius measures distance."},
        "blocking":{"type":"array","items":{"type":"integer"},"description":")json") +
                    blockingDoc + R"json("}}})json");
    I.commands.add(
        {"tilemap.line_of_sight",
         "Can one cell of a Tilemap see another? Returns visible, the cells on the line and the first cell in the way.",
         "The same test as tilemap.fov asked about one cell, so `visible` is true exactly when `to` is in the field of "
         "view of `from` (same radius, metric and blocking). Example: "
         "{\"tilemap\":\"ground\",\"from\":[2,3],\"to\":[9,3]}. "
         "Returns {from, to, visible, distance, cells, blocker}." FA_COMMAND_DETAILS "Read-only. " +
             std::string(kSightDetails) +
             "RESULT: `visible` is the answer. `cells` are the cells of the straight line from `from` to `to` "
             "(Bresenham, "
             "both ends included, at most 4096; `cellsTruncated` when longer), the same line in both directions; "
             "`blocker` "
             "is the first blocking cell of that line after `from`, or null. The line is a different test from the "
             "shadowcasting that decides `visible`: at a corner they can disagree (a seen cell with a blocker on the "
             "line, "
             "or a hidden cell with none), so use `visible` to decide and `cells`/`blocker` to show what is in the "
             "way. "
             "`distance` is the Chebyshev distance in cells (steps of a king).",
         losSchema, true, "scene"},
        [&I](const Json& a) {
            check_keys(a, {"tilemap", "from", "to", "radius", "metric", "blocking"});
            const MapRef m = need_map(I, a, "tilemap");
            const auto from = cell_arg(a, "from", m.size.width, m.size.height);
            const auto to = cell_arg(a, "to", m.size.width, m.size.height);
            const SightOptions opt = sight_options(a);
            const std::vector<int> blocking = blocking_tiles(a, *m.tm);
            const SightBlocks blocks = blocks_of(*m.tm, m.size, blocking);
            const bool visible = sight_los(m.size.width, m.size.height, blocks, from, to, opt);
            Json out = Json::object();
            out["from"] = cell_json(from.first, from.second);
            out["to"] = cell_json(to.first, to.second);
            out["visible"] = visible;
            out["distance"] = std::max(std::abs(to.first - from.first), std::abs(to.second - from.second));
            const std::vector<std::pair<int, int>> line = sight_line(from, to, kMaxListed + 1);
            Json cells = Json::array();
            Json blocker = nullptr;
            for (std::size_t i = 0; i < line.size() && i < kMaxListed; ++i) {
                cells.push_back(cell_json(line[i].first, line[i].second));
            }
            if (line.size() > kMaxListed) out["cellsTruncated"] = true;
            // The blocker is searched on the whole line, not only on the listed part.
            for (const auto& c : sight_line(from, to)) {
                if (c == from) continue;
                if (blocks(c.first, c.second)) {
                    blocker = cell_json(c.first, c.second);
                    break;
                }
            }
            out["cells"] = cells;
            out["blocker"] = blocker;
            return out;
        });

    declare_command_capabilities(I.commands, {
                                                 {"tilemap.fov", capability_sets::changes_state()},
                                                 {"tilemap.line_of_sight", capability_sets::reads()},
                                             });
}

}  // namespace fa
