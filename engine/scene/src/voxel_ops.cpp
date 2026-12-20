#include "fa/scene/voxel_ops.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <limits>
#include <string>
#include <utility>

namespace fa {

namespace {

using Changes = std::vector<VoxelChange>;
using std::int64_t;
using std::uint64_t;

Error grid_error(const VoxelGrid& g) {
    return Error{"the voxel grid is " + std::to_string(g.sx) + " x " + std::to_string(g.sy) + " x " +
                     std::to_string(g.sz) + " with " + std::to_string(g.cells.size()) +
                     " cells: it is not a valid grid",
                 "A grid has sides 1.." + std::to_string(kVoxelMaxSide) + ", at most " +
                     std::to_string(kVoxelMaxCells) + " cells, and exactly sx * sy * sz entries in `cells`."};
}

bool grid_ok(const VoxelGrid& g) {
    return voxel_grid_size_ok(g.sx, g.sy, g.sz) &&
           g.cells.size() == std::size_t(g.sx) * std::size_t(g.sy) * std::size_t(g.sz);
}

Error too_many_error(const char* what, uint64_t n) {
    return Error{std::string(what) + " holds " +
                     (n == std::numeric_limits<uint64_t>::max() ? "more than " + std::to_string(kVoxelMaxCells)
                                                                : std::to_string(n)) +
                     " cells, more than the " + std::to_string(kVoxelMaxCells) + " one edit may touch",
                 "Split it into smaller edits, or use a smaller region."};
}

// dx * dy * dz, or max uint64 when over kVoxelMaxCells (each side is below 2^33, so no step overflows).
uint64_t volume_capped(int64_t dx, int64_t dy, int64_t dz) {
    uint64_t n = uint64_t(dx);
    if (n > kVoxelMaxCells) return std::numeric_limits<uint64_t>::max();
    n *= uint64_t(dy);
    if (n > kVoxelMaxCells) return std::numeric_limits<uint64_t>::max();
    n *= uint64_t(dz);
    if (n > kVoxelMaxCells) return std::numeric_limits<uint64_t>::max();
    return n;
}

// Collects the writes of one call. `dedup` is for the operations that may write a cell twice: they log every effective
// write and finish() folds the log (first `before`, last `after`, first-write order) with a sort, no hash map.
class Writer {
public:
    Writer(VoxelGrid& g, bool dedup) : g_(g), dedup_(dedup) {}

    void write(int x, int y, int z, std::uint8_t v) {
        if (!g_.in_bounds(x, y, z)) return;
        std::uint8_t& c = g_.cells[g_.index(x, y, z)];
        if (c == v) return;
        out_.push_back({{x, y, z}, c, v});
        c = v;
    }

    Changes finish() {
        if (!dedup_ || out_.size() < 2) {
            if (dedup_)
                out_.erase(
                    std::remove_if(out_.begin(), out_.end(), [](const VoxelChange& c) { return c.before == c.after; }),
                    out_.end());
            return std::move(out_);
        }
        // (cell index, sequence) sorted: a group is one cell, its first entry holds the original value.
        std::vector<std::pair<std::size_t, std::size_t>> order(out_.size());
        for (std::size_t i = 0; i < out_.size(); ++i) {
            order[i] = {g_.index(out_[i].at.x, out_[i].at.y, out_[i].at.z), i};
        }
        std::sort(order.begin(), order.end());
        std::vector<std::size_t> keep;  // sequence of the first write of every cell that really changed
        for (std::size_t i = 0; i < order.size();) {
            std::size_t j = i;
            while (j + 1 < order.size() && order[j + 1].first == order[i].first) ++j;
            const std::size_t first = order[i].second, last = order[j].second;
            if (out_[first].before != out_[last].after) {
                out_[first].after = out_[last].after;  // folded in place: no second copy of the log
                keep.push_back(first);
            }
            i = j + 1;
        }
        std::sort(keep.begin(), keep.end());
        for (std::size_t i = 0; i < keep.size(); ++i)
            out_[i] = out_[keep[i]];  // keep[i] >= i: never overwrites a pending entry
        out_.resize(keep.size());
        return std::move(out_);
    }

private:
    VoxelGrid& g_;
    bool dedup_;
    Changes out_;
};

// Calls f(x, y, z) for every cell of the box [lo, hi] clipped to the grid, in ORDER.
template <class F>
void each_in_box(const VoxelGrid& g, VoxelCoord lo, VoxelCoord hi, F&& f) {
    const int x0 = std::max(lo.x, 0), x1 = std::min(hi.x, g.sx - 1);
    const int y0 = std::max(lo.y, 0), y1 = std::min(hi.y, g.sy - 1);
    const int z0 = std::max(lo.z, 0), z1 = std::min(hi.z, g.sz - 1);
    for (int y = y0; y <= y1; ++y)
        for (int z = z0; z <= z1; ++z)
            for (int x = x0; x <= x1; ++x) f(x, y, z);
}

Result<void> check_box(VoxelCoord a, VoxelCoord b, VoxelCoord& lo, VoxelCoord& hi) {
    lo = {std::min(a.x, b.x), std::min(a.y, b.y), std::min(a.z, b.z)};
    hi = {std::max(a.x, b.x), std::max(a.y, b.y), std::max(a.z, b.z)};
    const uint64_t n = volume_capped(int64_t(hi.x) - lo.x + 1, int64_t(hi.y) - lo.y + 1, int64_t(hi.z) - lo.z + 1);
    if (n > kVoxelMaxCells) return too_many_error("the box", n);
    return {};
}

Result<void> check_sphere(VoxelCoord c, int radius, VoxelCoord& lo, VoxelCoord& hi) {
    if (radius < 0) {
        return Error{"the sphere radius is " + std::to_string(radius) + ", below 0",
                     "Use a radius of 0 (one cell) or more."};
    }
    const int64_t side = 2 * int64_t(radius) + 1;
    const uint64_t n = volume_capped(side, side, side);
    if (n > kVoxelMaxCells) return too_many_error("the box of the sphere", n);
    // 64-bit sums clamped to int: the walk clips to the grid anyway, and a centre near INT_MAX must not overflow.
    auto lim = [](int64_t v) {
        return int(std::clamp<int64_t>(v, std::numeric_limits<int>::min(), std::numeric_limits<int>::max()));
    };
    lo = {lim(int64_t(c.x) - radius), lim(int64_t(c.y) - radius), lim(int64_t(c.z) - radius)};
    hi = {lim(int64_t(c.x) + radius), lim(int64_t(c.y) + radius), lim(int64_t(c.z) + radius)};
    return {};
}

template <class F>
void each_in_sphere(const VoxelGrid& g, VoxelCoord c, int radius, VoxelCoord lo, VoxelCoord hi, F&& f) {
    const int64_t r2 = int64_t(radius) * radius;
    each_in_box(g, lo, hi, [&](int x, int y, int z) {
        const int64_t dx = int64_t(x) - c.x, dy = int64_t(y) - c.y, dz = int64_t(z) - c.z;
        if (dx * dx + dy * dy + dz * dz <= r2) f(x, y, z);
    });
}

Result<void> check_paint_color(std::uint8_t color) {
    if (color == 0) {
        return Error{"the paint colour is 0 (empty)",
                     "Paint with a palette index 1..255; to remove cells use voxel.box or voxel.set with value 0."};
    }
    return {};
}

int axis_value(VoxelCoord c, int axis) { return axis == 0 ? c.x : axis == 1 ? c.y : c.z; }
void axis_set(VoxelCoord& c, int axis, int v) { (axis == 0 ? c.x : axis == 1 ? c.y : c.z) = v; }
int axis_size(const VoxelGrid& g, int axis) { return axis == 0 ? g.sx : axis == 1 ? g.sy : g.sz; }

}  // namespace

VoxelCoord voxel_face_normal(VoxelFace face) {
    switch (face) {
        case VoxelFace::PosX: return {1, 0, 0};
        case VoxelFace::NegX: return {-1, 0, 0};
        case VoxelFace::PosY: return {0, 1, 0};
        case VoxelFace::NegY: return {0, -1, 0};
        case VoxelFace::PosZ: return {0, 0, 1};
        case VoxelFace::NegZ: return {0, 0, -1};
    }
    return {};
}

std::size_t voxel_apply_changes(VoxelGrid& grid, std::span<const VoxelChange> changes, bool undo) {
    if (!grid_ok(grid)) return 0;
    std::size_t n = 0;
    for (std::size_t i = 0; i < changes.size(); ++i) {
        const VoxelChange& c = changes[undo ? changes.size() - 1 - i : i];
        if (!grid.in_bounds(c.at.x, c.at.y, c.at.z)) continue;
        grid.cells[grid.index(c.at.x, c.at.y, c.at.z)] = undo ? c.before : c.after;
        ++n;
    }
    return n;
}

Result<Changes> voxel_set(VoxelGrid& grid, std::span<const VoxelCell> cells) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (cells.size() > kVoxelMaxCells) return too_many_error("the list", cells.size());
    Writer w(grid, true);
    for (const VoxelCell& c : cells) w.write(c.at.x, c.at.y, c.at.z, c.value);
    return w.finish();
}

Result<Changes> voxel_box(VoxelGrid& grid, VoxelCoord a, VoxelCoord b, std::uint8_t value) {
    if (!grid_ok(grid)) return grid_error(grid);
    VoxelCoord lo, hi;
    if (auto r = check_box(a, b, lo, hi); !r) return r.error();
    Writer w(grid, false);
    each_in_box(grid, lo, hi, [&](int x, int y, int z) { w.write(x, y, z, value); });
    return w.finish();
}

Result<Changes> voxel_sphere(VoxelGrid& grid, VoxelCoord centre, int radius, std::uint8_t value) {
    if (!grid_ok(grid)) return grid_error(grid);
    VoxelCoord lo, hi;
    if (auto r = check_sphere(centre, radius, lo, hi); !r) return r.error();
    Writer w(grid, false);
    each_in_sphere(grid, centre, radius, lo, hi, [&](int x, int y, int z) { w.write(x, y, z, value); });
    return w.finish();
}

Result<Changes> voxel_fill(VoxelGrid& grid, VoxelCoord from, std::uint8_t value) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (!grid.in_bounds(from.x, from.y, from.z)) {
        return Error{"the fill starts at (" + std::to_string(from.x) + ", " + std::to_string(from.y) + ", " +
                         std::to_string(from.z) + "), outside the " + std::to_string(grid.sx) + " x " +
                         std::to_string(grid.sy) + " x " + std::to_string(grid.sz) + " grid",
                     "Start the fill on a cell inside the grid."};
    }
    const std::uint8_t target = grid.cells[grid.index(from.x, from.y, from.z)];
    if (target == value) return Changes{};
    // The region is read before it is written, so the walk never meets a cell it has already filled.
    std::vector<std::uint8_t> seen(grid.cells.size(), 0);
    std::vector<VoxelCoord> queue;
    queue.push_back(from);
    seen[grid.index(from.x, from.y, from.z)] = 1;
    static const int kStep[6][3] = {{-1, 0, 0}, {1, 0, 0}, {0, -1, 0}, {0, 1, 0}, {0, 0, -1}, {0, 0, 1}};
    for (std::size_t head = 0; head < queue.size(); ++head) {
        const VoxelCoord c = queue[head];
        for (const auto& s : kStep) {
            const int x = c.x + s[0], y = c.y + s[1], z = c.z + s[2];
            if (!grid.in_bounds(x, y, z)) continue;
            const std::size_t i = grid.index(x, y, z);
            if (seen[i] || grid.cells[i] != target) continue;
            seen[i] = 1;
            queue.push_back({x, y, z});
        }
    }
    Writer w(grid, false);
    for (const VoxelCoord& c : queue) w.write(c.x, c.y, c.z, value);
    return w.finish();
}

Result<Changes> voxel_extrude(VoxelGrid& grid, VoxelCoord cell, VoxelFace face, int layers, bool sameColorOnly) {
    if (!grid_ok(grid)) return grid_error(grid);
    const VoxelCoord n = voxel_face_normal(face);
    const int axis = n.x != 0 ? 0 : n.y != 0 ? 1 : 2;
    const int sign = axis_value(n, axis);
    const int ua = (axis + 1) % 3, va = (axis + 2) % 3;
    if (!grid.in_bounds(cell.x, cell.y, cell.z) || grid.get(cell.x, cell.y, cell.z) == 0) {
        return Error{"the extrude starts at (" + std::to_string(cell.x) + ", " + std::to_string(cell.y) + ", " +
                         std::to_string(cell.z) + "), which is not a filled cell of the grid",
                     "Pick a filled cell: the face tool grows the face of a voxel."};
    }
    auto exposed = [&](VoxelCoord c) { return grid.get(c.x + n.x, c.y + n.y, c.z + n.z) == 0; };
    if (!exposed(cell)) {
        return Error{"the face of the cell (" + std::to_string(cell.x) + ", " + std::to_string(cell.y) + ", " +
                         std::to_string(cell.z) + ") towards (" + std::to_string(n.x) + ", " + std::to_string(n.y) +
                         ", " + std::to_string(n.z) + ") is covered by another cell",
                     "Pick a face that touches empty space, or the opposite face."};
    }
    if (layers == 0) return Changes{};
    const std::uint8_t startValue = grid.get(cell.x, cell.y, cell.z);
    // The region: 4-connected in the plane of the face (axes ua, va).
    const int su = axis_size(grid, ua), sv = axis_size(grid, va);
    std::vector<std::uint8_t> seen(std::size_t(su) * std::size_t(sv), 0);
    auto plane_index = [&](VoxelCoord c) {
        return std::size_t(axis_value(c, ua)) + std::size_t(su) * std::size_t(axis_value(c, va));
    };
    auto member = [&](VoxelCoord c) {
        if (!grid.in_bounds(c.x, c.y, c.z)) return false;
        const std::uint8_t v = grid.cells[grid.index(c.x, c.y, c.z)];
        return v != 0 && (!sameColorOnly || v == startValue) && exposed(c);
    };
    std::vector<VoxelCoord> region;
    region.push_back(cell);
    seen[plane_index(cell)] = 1;
    for (std::size_t head = 0; head < region.size(); ++head) {
        const VoxelCoord c = region[head];
        for (int k = 0; k < 4; ++k) {
            VoxelCoord d = c;
            axis_set(d, k < 2 ? ua : va, axis_value(d, k < 2 ? ua : va) + ((k & 1) ? 1 : -1));
            if (!member(d)) continue;
            const std::size_t pi = plane_index(d);
            if (seen[pi]) continue;
            seen[pi] = 1;
            region.push_back(d);
        }
    }
    const int side = axis_size(grid, axis);
    const int count = int(std::min<int64_t>(std::abs(int64_t(layers)), side));
    // The region values are read first: the writes below may overwrite cells of the region itself (negative layers).
    std::vector<std::uint8_t> values;
    values.reserve(region.size());
    for (const VoxelCoord& c : region) values.push_back(grid.cells[grid.index(c.x, c.y, c.z)]);
    Writer w(grid, false);  // every (layer, region cell) is a distinct cell
    for (int k = 1; k <= count; ++k) {
        for (std::size_t i = 0; i < region.size(); ++i) {
            VoxelCoord c = region[i];
            if (layers > 0) {
                axis_set(c, axis, axis_value(c, axis) + sign * k);
                w.write(c.x, c.y, c.z, values[i]);
            } else {
                axis_set(c, axis, axis_value(c, axis) - sign * (k - 1));
                w.write(c.x, c.y, c.z, 0);
            }
        }
    }
    return w.finish();
}

Result<Changes> voxel_mirror(VoxelGrid& grid, VoxelAxis axisEnum, VoxelMirrorMode mode) {
    if (!grid_ok(grid)) return grid_error(grid);
    const int axis = int(axisEnum);
    const int s = axis_size(grid, axis);
    const int half = s / 2;
    Writer w(grid, false);
    // Walks the cells of the source half (or of the first half for Flip) in ORDER; the partner has the mirrored coordinate.
    const int from = mode == VoxelMirrorMode::HighToLow ? s - half : 0;
    const int to = mode == VoxelMirrorMode::HighToLow ? s : half;
    for (int y = 0; y < grid.sy; ++y)
        for (int z = 0; z < grid.sz; ++z)
            for (int x = 0; x < grid.sx; ++x) {
                VoxelCoord c{x, y, z};
                const int a = axis_value(c, axis);
                if (a < from || a >= to) continue;
                VoxelCoord m = c;
                axis_set(m, axis, s - 1 - a);
                const std::uint8_t vc = grid.cells[grid.index(c.x, c.y, c.z)];
                const std::uint8_t vm = grid.cells[grid.index(m.x, m.y, m.z)];
                if (mode == VoxelMirrorMode::Flip) {
                    w.write(c.x, c.y, c.z, vm);
                    w.write(m.x, m.y, m.z, vc);
                } else {
                    w.write(m.x, m.y, m.z, vc);
                }
            }
    return w.finish();
}

Result<Changes> voxel_paint_box(VoxelGrid& grid, VoxelCoord a, VoxelCoord b, std::uint8_t color,
                                std::uint8_t onlyIndex) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (auto r = check_paint_color(color); !r) return r.error();
    VoxelCoord lo, hi;
    if (auto r = check_box(a, b, lo, hi); !r) return r.error();
    Writer w(grid, false);
    each_in_box(grid, lo, hi, [&](int x, int y, int z) {
        const std::uint8_t v = grid.cells[grid.index(x, y, z)];
        if (v != 0 && (onlyIndex == 0 || v == onlyIndex)) w.write(x, y, z, color);
    });
    return w.finish();
}

Result<Changes> voxel_paint_sphere(VoxelGrid& grid, VoxelCoord centre, int radius, std::uint8_t color,
                                   std::uint8_t onlyIndex) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (auto r = check_paint_color(color); !r) return r.error();
    VoxelCoord lo, hi;
    if (auto r = check_sphere(centre, radius, lo, hi); !r) return r.error();
    Writer w(grid, false);
    each_in_sphere(grid, centre, radius, lo, hi, [&](int x, int y, int z) {
        const std::uint8_t v = grid.cells[grid.index(x, y, z)];
        if (v != 0 && (onlyIndex == 0 || v == onlyIndex)) w.write(x, y, z, color);
    });
    return w.finish();
}

Result<Changes> voxel_paint_cells(VoxelGrid& grid, std::span<const VoxelCoord> cells, std::uint8_t color,
                                  std::uint8_t onlyIndex) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (auto r = check_paint_color(color); !r) return r.error();
    if (cells.size() > kVoxelMaxCells) return too_many_error("the list", cells.size());
    Writer w(grid, true);
    for (const VoxelCoord& c : cells) {
        if (!grid.in_bounds(c.x, c.y, c.z)) continue;
        const std::uint8_t v = grid.cells[grid.index(c.x, c.y, c.z)];
        if (v != 0 && (onlyIndex == 0 || v == onlyIndex)) w.write(c.x, c.y, c.z, color);
    }
    return w.finish();
}

Result<Changes> voxel_boolean(VoxelGrid& a, const VoxelGrid& b, VoxelCoord offset, VoxelBoolean mode) {
    if (!grid_ok(a)) return grid_error(a);
    if (!grid_ok(b)) return grid_error(b);
    if (&a == &b) {
        return Error{"voxel_boolean was given the same grid as target and operand",
                     "Copy the operand first: VoxelGrid copy = grid."};
    }
    Writer w(a, false);
    if (mode == VoxelBoolean::Intersect) {
        for (int y = 0; y < a.sy; ++y)
            for (int z = 0; z < a.sz; ++z)
                for (int x = 0; x < a.sx; ++x) {
                    if (a.cells[a.index(x, y, z)] == 0) continue;
                    const int64_t bx = int64_t(x) - offset.x, by = int64_t(y) - offset.y, bz = int64_t(z) - offset.z;
                    const bool in = bx >= 0 && by >= 0 && bz >= 0 && bx < b.sx && by < b.sy && bz < b.sz;
                    if (!in || b.cells[b.index(int(bx), int(by), int(bz))] == 0) w.write(x, y, z, 0);
                }
    } else {
        for (int y = 0; y < b.sy; ++y)
            for (int z = 0; z < b.sz; ++z)
                for (int x = 0; x < b.sx; ++x) {
                    const std::uint8_t v = b.cells[b.index(x, y, z)];
                    if (v == 0) continue;
                    // 64-bit sums: a hostile offset must not overflow.
                    const int64_t ax = int64_t(x) + offset.x, ay = int64_t(y) + offset.y, az = int64_t(z) + offset.z;
                    if (ax < 0 || ay < 0 || az < 0 || ax >= a.sx || ay >= a.sy || az >= a.sz) continue;
                    w.write(int(ax), int(ay), int(az), mode == VoxelBoolean::Union ? v : std::uint8_t(0));
                }
    }
    return w.finish();
}

std::uint8_t voxel_palette_nearest(const VoxelPalette& palette, VoxelColor color) {
    int best = 0;
    int bestD = std::numeric_limits<int>::max();
    for (int i = 1; i < 256; ++i) {
        const VoxelColor& p = palette[std::size_t(i)];
        if (p.a == 0) continue;
        const int dr = int(p.r) - color.r, dg = int(p.g) - color.g, db = int(p.b) - color.b;
        const int d = dr * dr + dg * dg + db * db;
        if (d < bestD) {
            bestD = d;
            best = i;
        }
    }
    return std::uint8_t(best);
}

Result<Changes> voxel_from_heightmap(VoxelGrid& grid, const Image& image, int maxHeight, std::uint8_t colorIndex,
                                     const VoxelPalette* palette) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (image.empty() || image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4) {
        return Error{"the heightmap image is empty or its pixels are missing (" + std::to_string(image.width) + " x " +
                         std::to_string(image.height) + ", " + std::to_string(image.rgba.size()) + " bytes)",
                     "Pass a decoded RGBA8 picture: width * height * 4 bytes."};
    }
    if (maxHeight < 1 || maxHeight > kVoxelMaxSide) {
        return Error{"maxHeight is " + std::to_string(maxHeight) + ", outside 1.." + std::to_string(kVoxelMaxSide),
                     "maxHeight is the height in cells of a white pixel."};
    }
    if (colorIndex == 0 && palette == nullptr) {
        return Error{"the heightmap has no colour: colorIndex is 0 and no palette was given",
                     "Give a palette index 1..255, or a palette to take the nearest colour of every pixel."};
    }
    if (colorIndex == 0) {
        bool used = false;
        for (int i = 1; i < 256; ++i) used = used || (*palette)[std::size_t(i)].a != 0;
        if (!used) {
            return Error{"the palette has no used colour (every entry 1..255 has alpha 0)",
                         "Give the palette at least one colour with alpha above 0, or a colorIndex 1..255."};
        }
    }
    const int w = std::min(image.width, grid.sx), d = std::min(image.height, grid.sz);
    Writer wr(grid, false);
    std::vector<int> heights(std::size_t(w) * std::size_t(d));
    std::vector<std::uint8_t> colors(heights.size());
    for (int pz = 0; pz < d; ++pz)
        for (int px = 0; px < w; ++px) {
            const std::uint8_t* p = &image.rgba[(std::size_t(pz) * std::size_t(image.width) + std::size_t(px)) * 4];
            const int lum = (54 * p[0] + 183 * p[1] + 19 * p[2]) >> 8;  // weights sum to 256: 0..255
            const std::size_t i = std::size_t(pz) * std::size_t(w) + std::size_t(px);
            heights[i] = std::min((lum * maxHeight + 127) / 255, grid.sy);
            colors[i] =
                colorIndex != 0 ? colorIndex : voxel_palette_nearest(*palette, VoxelColor{p[0], p[1], p[2], 255});
        }
    for (int y = 0; y < grid.sy; ++y)
        for (int z = 0; z < d; ++z)
            for (int x = 0; x < w; ++x) {
                const std::size_t i = std::size_t(z) * std::size_t(w) + std::size_t(x);
                wr.write(x, y, z, y < heights[i] ? colors[i] : std::uint8_t(0));
            }
    return wr.finish();
}

Result<Changes> voxel_replace_color(VoxelGrid& grid, std::uint8_t from, std::uint8_t to) {
    if (!grid_ok(grid)) return grid_error(grid);
    if (from == 0) {
        return Error{"replace_color starts from index 0 (empty)",
                     "Name a palette index 1..255 to replace; to fill empty cells use voxel.fill."};
    }
    Writer w(grid, false);
    for (int y = 0; y < grid.sy; ++y)
        for (int z = 0; z < grid.sz; ++z)
            for (int x = 0; x < grid.sx; ++x)
                if (grid.cells[grid.index(x, y, z)] == from) w.write(x, y, z, to);
    return w.finish();
}

namespace {

// The walk of voxel_raycast over any cells: `cell_at(x, y, z)` gives the palette index of a cell inside the grid.
template <class CellAt>
VoxelRayHit ray_walk(int sx, int sy, int sz, const CellAt& cell_at, Vec3 origin, Vec3 dirIn, float maxDistance) {
    VoxelRayHit miss;
    if (!(maxDistance > 0.0f)) return miss;
    double o[3] = {origin.x, origin.y, origin.z};
    double d[3] = {dirIn.x, dirIn.y, dirIn.z};
    const double len = std::sqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]);
    if (!std::isfinite(len) || len <= 0.0 || !std::isfinite(o[0] + o[1] + o[2])) return miss;
    for (double& v : d) v /= len;
    const int size[3] = {sx, sy, sz};
    const double maxT = maxDistance;

    int cell[3];
    int normal[3] = {0, 0, 0};
    double t0 = 0;
    bool inside = true;
    for (int i = 0; i < 3; ++i) inside = inside && o[i] >= 0.0 && o[i] < size[i];
    if (!inside) {
        // Slab test against the box of the grid.
        double tmin = -std::numeric_limits<double>::infinity(), tmax = std::numeric_limits<double>::infinity();
        int enterAxis = -1;
        for (int i = 0; i < 3; ++i) {
            if (d[i] == 0.0) {
                if (o[i] < 0.0 || o[i] >= size[i]) return miss;
                continue;
            }
            double ta = (0.0 - o[i]) / d[i], tb = (double(size[i]) - o[i]) / d[i];
            if (ta > tb) std::swap(ta, tb);
            if (ta > tmin) {
                tmin = ta;
                enterAxis = i;
            }
            tmax = std::min(tmax, tb);
        }
        if (tmin > tmax || tmin > maxT || tmax < 0.0 || enterAxis < 0) return miss;
        t0 = std::max(tmin, 0.0);
        normal[enterAxis] = d[enterAxis] > 0 ? -1 : 1;
        for (int i = 0; i < 3; ++i) {
            // Floating point may leave the entry point a hair outside: clamp it into the grid.
            cell[i] = int(std::clamp(std::floor(o[i] + d[i] * t0), 0.0, double(size[i] - 1)));
        }
    } else {
        for (int i = 0; i < 3; ++i) cell[i] = int(std::floor(o[i]));
    }
    auto hit_at = [&](double t) {
        VoxelRayHit h;
        h.hit = true;
        h.cell = {cell[0], cell[1], cell[2]};
        h.normal = {normal[0], normal[1], normal[2]};
        h.before = {cell[0] + normal[0], cell[1] + normal[1], cell[2] + normal[2]};
        h.distance = float(t);
        return h;
    };
    if (cell_at(cell[0], cell[1], cell[2]) != 0) return hit_at(t0);

    int step[3];
    double tMax[3], tDelta[3];
    for (int i = 0; i < 3; ++i) {
        if (d[i] == 0.0) {
            step[i] = 0;
            tMax[i] = tDelta[i] = std::numeric_limits<double>::infinity();
        } else {
            step[i] = d[i] > 0 ? 1 : -1;
            tDelta[i] = 1.0 / std::abs(d[i]);
            tMax[i] = ((d[i] > 0 ? cell[i] + 1 : cell[i]) - o[i]) / d[i];
        }
    }
    for (;;) {
        int a = 0;
        if (tMax[1] < tMax[a]) a = 1;
        if (tMax[2] < tMax[a]) a = 2;
        const double t = tMax[a];
        if (!(t <= maxT)) return miss;
        cell[a] += step[a];
        if (cell[a] < 0 || cell[a] >= size[a]) return miss;
        normal[0] = normal[1] = normal[2] = 0;
        normal[a] = -step[a];
        if (cell_at(cell[0], cell[1], cell[2]) != 0) return hit_at(t);
        tMax[a] += tDelta[a];
    }
}

}  // namespace

VoxelRayHit voxel_raycast(const VoxelGrid& grid, Vec3 origin, Vec3 dir, float maxDistance) {
    if (!grid_ok(grid)) return {};
    return ray_walk(
        grid.sx, grid.sy, grid.sz, [&](int x, int y, int z) { return grid.cells[grid.index(x, y, z)]; }, origin, dir,
        maxDistance);
}

VoxelRayHit voxel_raycast_cells(const std::uint8_t* cells, VoxelCoord size, Vec3 origin, Vec3 dir, float maxDistance) {
    if (cells == nullptr || !voxel_grid_size_ok(size.x, size.y, size.z)) return {};
    return ray_walk(
        size.x, size.y, size.z,
        [&](int x, int y, int z) {
            return cells[std::size_t(x) +
                         std::size_t(size.x) * (std::size_t(z) + std::size_t(size.z) * std::size_t(y))];
        },
        origin, dir, maxDistance);
}

}  // namespace fa
