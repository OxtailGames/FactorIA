#include "fa/scene/terrain_fill.h"

#include <algorithm>
#include <map>

#include "fa/core/strings.h"
#include "fa/scene/autotile.h"

namespace fa {

Result<TerrainFillResult> fill_terrain_region(Tilemap& tm, int col, int row, int w, int h,
                                              std::span<const std::string> names, bool apply) {
    if (w < 0 || h < 0)
        return make_error("The region is " + std::to_string(w) + " x " + std::to_string(h) + " cells",
                          "Give a width and a height of 0 or more.");
    if (std::uint64_t(w) * std::uint64_t(h) > kMaxTileEditCells)
        return make_error("The region is " + std::to_string(w) + " x " + std::to_string(h) + " cells, more than " +
                              std::to_string(kMaxTileEditCells),
                          "Fill the map in several smaller regions.");
    if (names.size() != std::size_t(w) * std::size_t(h))
        return make_error("The grid holds " + std::to_string(names.size()) + " terrain names but the region is " +
                              std::to_string(w) + " x " + std::to_string(h) + " = " + std::to_string(w * h) + " cells",
                          "Give one name per cell, row by row, row 0 = the top row (an empty name leaves the cell).");
    auto parsed = parse_terrains(tm.terrains);
    if (!parsed.ok())
        return make_error("This tilemap's terrain rules are invalid: " + parsed.error().message, parsed.error().hint);
    const std::vector<Terrain>& terrains = *parsed;
    const TilemapGrid grid = tilemap_grid(tm);
    if (grid.empty())
        return make_error("The tilemap has no cells",
                          "Give the Tilemap a size first (width, height and tiles, e.g. fill `tiles` with -1).");
    if (!tilemap_cells_ok(tm))
        return make_error("The tilemap is too large to edit", "Split the map into smaller ones.");

    std::vector<std::string> known;
    std::map<std::string, int> indexOf;
    for (std::size_t i = 0; i < terrains.size(); ++i) {
        known.push_back(terrains[i].name);
        indexOf[terrains[i].name] = int(i);
    }
    for (std::size_t i = 0; i < names.size(); ++i) {
        if (names[i].empty() || indexOf.count(names[i])) continue;
        const std::string where = "cell (" + std::to_string(int(i % std::size_t(w))) + ", " +
                                  std::to_string(int(i / std::size_t(w))) + ") of the grid";
        if (known.empty())
            return make_error(
                "Unknown terrain '" + names[i] + "' at " + where + ": this tilemap has no terrains",
                "Add rules to the Tilemap component's \"terrains\" (tilemap.set_terrains, or "
                "image.tileset.build writes them), e.g. {\"name\": \"grass\", \"mode\": \"blob47\", \"first\": 0}.");
        return make_error("Unknown terrain '" + names[i] + "' at " + where, did_you_mean(names[i], known));
    }

    std::vector<int> tiles = grid.tiles;
    std::vector<int> count(terrains.size(), 0);
    TerrainFillResult out;
    for (int r = 0; r < h; ++r)
        for (int c = 0; c < w; ++c) {
            const std::string& name = names[std::size_t(r) * std::size_t(w) + std::size_t(c)];
            if (name.empty()) continue;
            const std::int64_t mc = std::int64_t(col) + c, mr = std::int64_t(row) + r;
            if (mc < 0 || mr < 0 || mc >= grid.width || mr >= grid.height) {
                ++out.outside;
                continue;
            }
            const int t = indexOf[name];
            tiles[std::size_t(mr) * std::size_t(grid.width) + std::size_t(mc)] = terrains[std::size_t(t)].slots[0][0];
            ++count[std::size_t(t)];
            ++out.filled;
        }
    retile_terrain_grid(terrains, grid.width, grid.height, tiles);

    std::vector<TileCell> changes;
    for (int r = 0; r < grid.height; ++r)
        for (int c = 0; c < grid.width; ++c) {
            const std::size_t i = std::size_t(r) * std::size_t(grid.width) + std::size_t(c);
            if (tiles[i] != grid.tiles[i]) changes.push_back({c, r, tiles[i]});
        }
    out.changed = int(changes.size());
    for (std::size_t i = 0; i < terrains.size(); ++i)
        if (count[i] > 0) out.perTerrain.push_back({terrains[i].name, count[i]});
    for (const TileCell& cell : changes)
        out.previous.push_back(
            {cell.col, cell.row, grid.tiles[std::size_t(cell.row) * std::size_t(grid.width) + std::size_t(cell.col)]});
    if (apply && !changes.empty()) {
        auto written = tilemap_set_cells(tm, TileLayer::Tiles, changes, 0);
        if (!written.ok()) return written.error();
    }
    return out;
}

}  // namespace fa
