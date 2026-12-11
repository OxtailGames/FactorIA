#include "fa/scene/tilemap_edit.h"

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

namespace fa {

namespace {

constexpr int kMaxLogicValue = 65535;

// A signed permutation of the two axes (a 2x2 matrix with one non-zero entry per row and column) acting on the picture of a tile.
struct Mat {
    int a = 1, b = 0, c = 0, d = 1;  // [[a, b], [c, d]]
};
Mat operator*(const Mat& l, const Mat& r) {  // l applied after r
    return {l.a * r.a + l.b * r.c, l.a * r.b + l.b * r.d, l.c * r.a + l.d * r.c, l.c * r.b + l.d * r.d};
}
// The picture is transposed first, then mirrored in x, then in y (see kTileFlipX): (x, y) -> (y, x) -> (-y, x) -> ...
Mat mat_of_flags(int flags) {
    const int sx = (flags & kTileFlipX) ? -1 : 1, sy = (flags & kTileFlipY) ? -1 : 1;
    if (flags & kTileTranspose) return {0, sx, sy, 0};
    return {sx, 0, 0, sy};
}
int flags_of_mat(const Mat& m) {
    int flags = 0;
    int sx = 0, sy = 0;
    if (m.a != 0) {
        sx = m.a;
        sy = m.d;
    } else {
        flags |= kTileTranspose;
        sx = m.b;
        sy = m.c;
    }
    if (sx < 0) flags |= kTileFlipX;
    if (sy < 0) flags |= kTileFlipY;
    return flags;
}
// Rotation clockwise on a picture with y down: (x, y) -> (-y, x).
Mat transform_mat(bool flipX, bool flipY, int rotate) {
    Mat g;
    for (int i = 0; i < ((rotate / 90) % 4 + 4) % 4; ++i) g = Mat{0, -1, 1, 0} * g;
    if (flipX) g = Mat{-1, 0, 0, 1} * g;
    if (flipY) g = Mat{1, 0, 0, -1} * g;
    return g;
}

std::size_t size_index(const TilemapSize& s, int col, int row) {
    return std::size_t(row) * std::size_t(s.width) + std::size_t(col);
}

int read_cell(const Tilemap& tm, TileLayer layer, const TilemapSize& size, int col, int row) {
    return layer == TileLayer::Tiles ? tilemap_tile_at(tm, size, col, row) : tilemap_logic_at(tm, size, col, row);
}
bool write_cell(Tilemap& tm, TileLayer layer, int col, int row, int value) {
    return layer == TileLayer::Tiles ? set_tilemap_tile(tm, col, row, value) : set_tilemap_logic(tm, col, row, value);
}

const char* layer_name(TileLayer l) { return l == TileLayer::Tiles ? "tiles" : "logic"; }

Error no_cells_error() {
    return Error{
        "The Tilemap has no cells (its width x height is empty)",
        "Give it a grid first: set Tilemap.width, height and tiles (scene.set_component, or scene.place_ascii)."};
}

// A map whose width x height is more than a Tilemap array can hold (a hostile or half-loaded map) is refused by every edit,
// with this error, before anything is written or sized from the claim.
Error too_many_cells_error(const TilemapSize& size) {
    return Error{"the map is " + std::to_string(size.width) + " x " + std::to_string(size.height) +
                     " cells, more than the " + std::to_string(kMaxTypedArrayElements) + " a Tilemap can hold",
                 "Set Tilemap.width and height to the size of `tiles` (width * height entries), then try again."};
}

// Collects the writes of one command and keeps the first old value of every cell.
struct Writer {
    Tilemap& tm;
    TileLayer layer;
    TilemapSize size;
    std::vector<TileCell> previous;
    // The cells in `previous`: a sorted list while the edit is small (one brush dab must not allocate a bitmap of a whole big
    // map), then a bitmap with one bit per cell (at most kMaxTypedArrayElements bits, made once).
    static constexpr std::size_t kSmallEdit = 2048;
    std::vector<std::size_t> small;
    std::vector<std::uint64_t> seen;
    int outside = 0;

    Writer(Tilemap& t, TileLayer l) : tm(t), layer(l), size(tilemap_size(t)) {}

    void put(int col, int row, int value) {
        if (col < 0 || row < 0 || col >= size.width || row >= size.height) {
            ++outside;
            return;
        }
        const int old = read_cell(tm, layer, size, col, row);
        if (old == value) return;
        if (!write_cell(tm, layer, col, row, value)) return;  // values are checked before; a stale size would land here
        const std::size_t idx =
            size_index(size, col, row);  // a write that worked means the map has at most kMaxTypedArrayElements cells
        if (seen.empty()) {
            const auto it = std::lower_bound(small.begin(), small.end(), idx);
            if (it != small.end() && *it == idx) return;
            if (small.size() < kSmallEdit) {
                small.insert(it, idx);
                previous.push_back({col, row, old});
                return;
            }
            seen.assign((tilemap_cell_count(size) + 63) / 64, 0);
            for (std::size_t s : small) seen[s / 64] |= std::uint64_t(1) << (s % 64);
            small = {};
        }
        std::uint64_t& word = seen[idx / 64];
        const std::uint64_t bit = std::uint64_t(1) << (idx % 64);
        if (!(word & bit)) {
            word |= bit;
            previous.push_back({col, row, old});
        }
    }
    TileEditOutcome finish() {
        TileEditOutcome out;
        for (const TileCell& p : previous)  // a cell written back to its old value did not change
            if (read_cell(tm, layer, size, p.col, p.row) != p.value) out.previous.push_back(p);
        out.changed = int(out.previous.size());
        out.outside = outside;
        return out;
    }
};

std::string value_error(TileLayer layer, int value, int tileCount, const std::string& where) {
    const std::string why = tile_edit_value_problem(layer, value, tileCount);
    return why.empty() ? std::string() : where + " " + why;
}

Error value_hint_error(const std::string& message, TileLayer layer, int tileCount) {
    if (layer == TileLayer::Logic) return Error{message, "Logic values are whole numbers 0..65535 (0 = empty)."};
    return Error{message, tileCount > 0
                              ? "Use -1 (empty) or a tileset index 0.." + std::to_string(tileCount - 1) +
                                    " (plus optional flip bits, see make_tile)."
                              : "Use -1 (empty) or a tileset index (plus optional flip bits, see make_tile)."};
}

}  // namespace

std::string tile_edit_value_problem(TileLayer layer, int value, int tileCount) {
    if (layer == TileLayer::Logic) {
        if (value >= 0 && value <= kMaxLogicValue) return {};
        return "is " + std::to_string(value) + ", not a logic value (0..65535)";
    }
    if (value < -1) return "is " + std::to_string(value) + ", below -1 (empty)";
    if (value >= 0 && tileCount > 0 && tile_index(value) >= tileCount)
        return "uses tile " + std::to_string(tile_index(value)) + " but the tileset holds only " +
               std::to_string(tileCount) + " tiles (0.." + std::to_string(tileCount - 1) + ")";
    return {};
}

int transform_tile_value(int value, bool flipX, bool flipY, int rotate) {
    if (value < 0) return value;
    const Mat total = transform_mat(flipX, flipY, rotate) * mat_of_flags(tile_flags(value));
    return tile_index(value) | flags_of_mat(total);
}

TileBlock transform_tile_block(const TileBlock& block, TileLayer layer, bool flipX, bool flipY, int rotate) {
    const int turns = ((rotate / 90) % 4 + 4) % 4;
    TileBlock out;
    out.w = (turns & 1) ? block.h : block.w;
    out.h = (turns & 1) ? block.w : block.h;
    if (block.w <= 0 || block.h <= 0 || block.tiles.size() != std::size_t(block.w) * std::size_t(block.h)) {
        out.w = out.h = 0;
        return out;
    }
    out.tiles.assign(block.tiles.size(), -1);
    for (int j = 0; j < block.h; ++j)
        for (int i = 0; i < block.w; ++i) {
            int x = i, y = j;
            switch (turns) {  // clockwise
                case 1:
                    x = block.h - 1 - j;
                    y = i;
                    break;
                case 2:
                    x = block.w - 1 - i;
                    y = block.h - 1 - j;
                    break;
                case 3:
                    x = j;
                    y = block.w - 1 - i;
                    break;
                default: break;
            }
            if (flipX) x = out.w - 1 - x;
            if (flipY) y = out.h - 1 - y;
            const int v = block.tiles[std::size_t(j) * std::size_t(block.w) + std::size_t(i)];
            out.tiles[std::size_t(y) * std::size_t(out.w) + std::size_t(x)] =
                layer == TileLayer::Tiles ? transform_tile_value(v, flipX, flipY, rotate) : v;
        }
    return out;
}

Result<TileEditOutcome> tilemap_set_cells(Tilemap& tm, TileLayer layer, std::span<const TileCell> cells,
                                          int tileCount) {
    if (cells.size() > kMaxTileEditCells)
        return Error{"cells lists " + std::to_string(cells.size()) + " cells, more than " +
                         std::to_string(kMaxTileEditCells),
                     "Split the stroke into several calls."};
    Writer w(tm, layer);
    if (w.size.empty()) return no_cells_error();
    if (!tilemap_cells_ok(w.size)) return too_many_cells_error(w.size);
    for (std::size_t i = 0; i < cells.size(); ++i) {
        const std::string bad = value_error(layer, cells[i].value, tileCount, "cells[" + std::to_string(i) + "]");
        if (!bad.empty()) return value_hint_error(bad, layer, tileCount);
    }
    for (const TileCell& c : cells) w.put(c.col, c.row, c.value);
    return w.finish();
}

Result<TileEditOutcome> tilemap_fill_rect(Tilemap& tm, TileLayer layer, int col, int row, int w, int h, int value,
                                          int tileCount) {
    Writer wr(tm, layer);
    if (wr.size.empty()) return no_cells_error();
    if (!tilemap_cells_ok(wr.size)) return too_many_cells_error(wr.size);
    if (w < 0 || h < 0)
        return Error{"rect w and h cannot be negative",
                     "Example: \"rect\": {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}."};
    const std::string bad = value_error(layer, value, tileCount, "value");
    if (!bad.empty()) return value_hint_error(bad, layer, tileCount);
    const std::int64_t c0 = std::max<std::int64_t>(col, 0), r0 = std::max<std::int64_t>(row, 0);
    const std::int64_t c1 = std::min<std::int64_t>(std::int64_t(col) + w, wr.size.width);
    const std::int64_t r1 = std::min<std::int64_t>(std::int64_t(row) + h, wr.size.height);
    const std::int64_t inside = (c1 > c0 && r1 > r0) ? (c1 - c0) * (r1 - r0) : 0;
    if (std::uint64_t(inside) > kMaxTileEditCells)
        return Error{"rect covers " + std::to_string(inside) + " cells of the map, more than " +
                         std::to_string(kMaxTileEditCells),
                     "Fill a smaller rectangle."};
    wr.outside = int(std::min<std::int64_t>(std::int64_t(w) * h - inside, 2'000'000'000));
    for (std::int64_t r = r0; r < r1; ++r)
        for (std::int64_t c = c0; c < c1; ++c) wr.put(int(c), int(r), value);
    return wr.finish();
}

Result<TileEditOutcome> tilemap_fill_flood(Tilemap& tm, TileLayer layer, int col, int row, int value, bool diagonal,
                                           int tileCount) {
    Writer wr(tm, layer);
    if (wr.size.empty()) return no_cells_error();
    const std::string bad = value_error(layer, value, tileCount, "value");
    if (!bad.empty()) return value_hint_error(bad, layer, tileCount);
    const TilemapSize size = wr.size;
    if (col < 0 || row < 0 || col >= size.width || row >= size.height)
        return Error{"flood start cell (" + std::to_string(col) + ", " + std::to_string(row) + ") is outside the " +
                         std::to_string(size.width) + " x " + std::to_string(size.height) + " map",
                     "col is 0.." + std::to_string(size.width - 1) + ", row is 0.." + std::to_string(size.height - 1) +
                         " (row 0 = top)."};
    if (!tilemap_cells_ok(size)) return too_many_cells_error(size);
    const int target = read_cell(tm, layer, size, col, row);
    if (target == value) return wr.finish();                     // nothing to change
    std::vector<bool> visited(tilemap_cell_count(size), false);  // one bit per cell: at most 2 MB
    std::vector<std::size_t>
        region;  // cell indices in the order they were reached (breadth first, N E S W then diagonals)
    region.push_back(size_index(size, col, row));
    visited[region[0]] = true;
    static const int dx[8] = {0, 1, 0, -1, 1, 1, -1, -1};
    static const int dy[8] = {-1, 0, 1, 0, -1, 1, 1, -1};
    for (std::size_t head = 0; head < region.size(); ++head) {
        const int c = int(region[head] % std::size_t(size.width)), r = int(region[head] / std::size_t(size.width));
        for (int k = 0; k < (diagonal ? 8 : 4); ++k) {
            const int nc = c + dx[k], nr = r + dy[k];
            if (nc < 0 || nr < 0 || nc >= size.width || nr >= size.height) continue;
            const std::size_t idx = size_index(size, nc, nr);
            if (visited[idx] || read_cell(tm, layer, size, nc, nr) != target) continue;
            visited[idx] = true;
            if (region.size() >= kMaxTileEditCells)
                return Error{"the flood fill region is over " + std::to_string(kMaxTileEditCells) +
                                 " cells, so nothing was changed",
                             "Fill a rect instead, or fill in smaller parts."};
            region.push_back(idx);
        }
    }
    for (std::size_t idx : region)
        wr.put(int(idx % std::size_t(size.width)), int(idx / std::size_t(size.width)), value);
    return wr.finish();
}

Result<TileEditOutcome> tilemap_stamp_block(Tilemap& tm, TileLayer layer, int col, int row, const TileBlock& block,
                                            bool flipX, bool flipY, int rotate, int tileCount) {
    if (rotate != 0 && rotate != 90 && rotate != 180 && rotate != 270)
        return Error{"rotate is " + std::to_string(rotate) + ", not 0, 90, 180 or 270",
                     "Turns are clockwise quarter turns: 0, 90, 180, 270."};
    if (block.w < 0 || block.h < 0 || std::uint64_t(block.w) * std::uint64_t(block.h) > kMaxTileEditCells ||
        block.tiles.size() != std::size_t(block.w) * std::size_t(block.h))
        return Error{
            "block.tiles has " + std::to_string(block.tiles.size()) + " entries for a " + std::to_string(block.w) +
                " x " + std::to_string(block.h) + " block (at most " + std::to_string(kMaxTileEditCells) + " cells)",
            "A block is {\"w\": 2, \"h\": 3, \"tiles\": [...]} with w * h entries, row 0 first; -1 leaves the cell."};
    Writer wr(tm, layer);
    if (wr.size.empty()) return no_cells_error();
    if (!tilemap_cells_ok(wr.size)) return too_many_cells_error(wr.size);
    for (std::size_t i = 0; i < block.tiles.size(); ++i) {
        if (block.tiles[i] == -1) continue;
        const std::string bad = value_error(layer, block.tiles[i], tileCount, "block.tiles[" + std::to_string(i) + "]");
        if (!bad.empty()) return value_hint_error(bad, layer, tileCount);
    }
    const TileBlock t = transform_tile_block(block, layer, flipX, flipY, rotate);
    for (int j = 0; j < t.h; ++j)
        for (int i = 0; i < t.w; ++i) {
            const int v = t.tiles[std::size_t(j) * std::size_t(t.w) + std::size_t(i)];
            if (v == -1) continue;
            const std::int64_t c = std::int64_t(col) + i, r = std::int64_t(row) + j;
            if (c < 0 || r < 0 || c >= wr.size.width || r >= wr.size.height) {
                ++wr.outside;
                continue;
            }
            wr.put(int(c), int(r), v);
        }
    return wr.finish();
}

Result<TileBlock> tilemap_copy_block(const Tilemap& tm, TileLayer layer, int col, int row, int w, int h) {
    if (w < 0 || h < 0 || std::uint64_t(w) * std::uint64_t(h) > kMaxTileEditCells)
        return Error{"the " + std::string(layer_name(layer)) + " block to copy is " + std::to_string(w) + " x " +
                         std::to_string(h) + " cells, over " + std::to_string(kMaxTileEditCells) + " (or negative)",
                     "Copy a smaller rectangle."};
    const TilemapSize size = tilemap_size(tm);
    TileBlock out;
    out.w = w;
    out.h = h;
    out.tiles.assign(std::size_t(w) * std::size_t(h), layer == TileLayer::Tiles ? -1 : 0);
    for (int j = 0; j < h; ++j)
        for (int i = 0; i < w; ++i) {
            const std::int64_t c = std::int64_t(col) + i, r = std::int64_t(row) + j;
            if (c < 0 || r < 0 || c >= size.width || r >= size.height) continue;
            out.tiles[std::size_t(j) * std::size_t(w) + std::size_t(i)] = read_cell(tm, layer, size, int(c), int(r));
        }
    return out;
}

}  // namespace fa
