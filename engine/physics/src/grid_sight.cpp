// Symmetric shadowcasting on a tile grid: see fa/physics/grid_sight.h. The grid is scanned in four quadrants, row by
// row away from the viewer; a row is a range of columns between two slopes, a wall splits it, a floor cell is seen only when its CENTRE lies between the slopes (which is what makes A sees B
// equal B sees A), a wall is seen when any part of it does. The slopes are fractions of 64-bit integers.
#include "fa/physics/grid_sight.h"

#include <algorithm>
#include <cstdlib>
#include <limits>

namespace fa {

const char* sight_metric_name(SightMetric metric) {
    switch (metric) {
        case SightMetric::Euclidean: return "euclidean";
        case SightMetric::Chebyshev: return "chebyshev";
        case SightMetric::Manhattan: return "manhattan";
    }
    return "euclidean";
}

bool sight_metric_from_name(std::string_view name, SightMetric& out) {
    if (name == "euclidean")
        out = SightMetric::Euclidean;
    else if (name == "chebyshev")
        out = SightMetric::Chebyshev;
    else if (name == "manhattan")
        out = SightMetric::Manhattan;
    else
        return false;
    return true;
}

namespace {

using i64 = std::int64_t;

struct Slope {
    i64 n = 0, d = 1;  // n / d, d > 0
};

i64 floor_div(i64 a, i64 b) {  // b > 0
    i64 q = a / b;
    if ((a % b) != 0 && a < 0) --q;
    return q;
}
i64 ceil_div(i64 a, i64 b) { return -floor_div(-a, b); }

// The distance test of the options, on offsets from the viewer.
bool within(const SightOptions& o, i64 dx, i64 dy) {
    if (o.radius < 0) return true;
    const i64 r = o.radius;
    switch (o.metric) {
        case SightMetric::Euclidean: return dx * dx + dy * dy <= r * r;
        case SightMetric::Chebyshev: return std::max(std::llabs(dx), std::llabs(dy)) <= r;
        case SightMetric::Manhattan: return std::llabs(dx) + std::llabs(dy) <= r;
    }
    return false;
}

// One quadrant: (depth, col) -> grid cell is origin + depth * (dx, dy) + col * (cx, cy).
struct Quadrant {
    int dx, dy, cx, cy;
};
constexpr Quadrant kQuadrants[4] = {
    {0, -1, 1, 0}, {1, 0, 0, 1}, {0, 1, 1, 0}, {-1, 0, 0, 1}};  // north, east, south, west

struct Row {
    int depth;
    Slope start, end;
};

// Scans quadrant `q` from (ox, oy) down to `maxDepth` rows. `reveal(x, y, depth, col)` is called for every cell seen (a cell on a
// shared edge of two quadrants is called from both) and returns true to stop the scan.
template <class Reveal>
void scan_quadrant(int gridW, int gridH, const SightBlocks& blocks, int ox, int oy, const Quadrant& q, int maxDepth,
                   const Reveal& reveal) {
    // How far the grid reaches in this quadrant and how far its columns do.
    const int reach = q.dx > 0 ? gridW - 1 - ox : q.dx < 0 ? ox : q.dy > 0 ? gridH - 1 - oy : oy;
    const int depthLimit = std::min(maxDepth, reach);
    const int colLo = q.cx != 0 ? -ox : -oy;
    const int colHi = q.cx != 0 ? gridW - 1 - ox : gridH - 1 - oy;
    std::vector<Row> stack;
    stack.push_back({1, {-1, 1}, {1, 1}});
    while (!stack.empty()) {
        Row row = stack.back();
        stack.pop_back();
        if (row.depth > depthLimit) continue;
        const i64 depth = row.depth;
        // round_ties_up(depth * start) .. round_ties_down(depth * end)
        const i64 minCol = floor_div(2 * depth * row.start.n + row.start.d, 2 * row.start.d);
        const i64 maxCol = ceil_div(2 * depth * row.end.n - row.end.d, 2 * row.end.d);
        const int lo = int(std::max<i64>(minCol, colLo)), hi = int(std::min<i64>(maxCol, colHi));
        int prev = -1;  // -1 = none yet, 0 = floor, 1 = wall
        Slope start = row.start;
        for (int col = lo; col <= hi; ++col) {
            const int x = ox + q.dx * row.depth + q.cx * col;
            const int y = oy + q.dy * row.depth + q.cy * col;
            const bool wall = blocks(x, y);
            // A floor cell is seen when its centre is between the slopes: start <= col / depth <= end.
            const bool centred = i64(col) * start.d >= depth * start.n && i64(col) * row.end.d <= depth * row.end.n;
            if (wall || centred) {
                if (reveal(x, y, row.depth, col)) return;
            }
            if (prev == 1 && !wall) start = {2 * i64(col) - 1, 2 * depth};
            if (prev == 0 && wall) stack.push_back({row.depth + 1, start, {2 * i64(col) - 1, 2 * depth}});
            prev = wall ? 1 : 0;
        }
        if (prev == 0) stack.push_back({row.depth + 1, start, row.end});
    }
}

}  // namespace

SightField sight_fov(int gridWidth, int gridHeight, const SightBlocks& blocks, int col, int row,
                     const SightOptions& options) {
    SightField out;
    if (gridWidth <= 0 || gridHeight <= 0 || col < 0 || row < 0 || col >= gridWidth || row >= gridHeight) return out;
    const i64 r = options.radius < 0 ? i64(std::max(gridWidth, gridHeight)) : i64(options.radius);
    out.col0 = int(std::max<i64>(0, col - r));
    out.row0 = int(std::max<i64>(0, row - r));
    out.width = int(std::min<i64>(gridWidth - 1, col + r)) - out.col0 + 1;
    out.height = int(std::min<i64>(gridHeight - 1, row + r)) - out.row0 + 1;
    out.mask.assign(std::size_t(out.width) * std::size_t(out.height), 0);
    auto mark = [&](int x, int y) {
        if (!within(options, x - col, y - row)) return;
        std::uint8_t& m = out.mask[std::size_t(y - out.row0) * std::size_t(out.width) + std::size_t(x - out.col0)];
        if (!m) {
            m = 1;
            ++out.count;
        }
    };
    mark(col, row);
    const int maxDepth = int(std::min<i64>(r, std::max(gridWidth, gridHeight)));
    for (const Quadrant& q : kQuadrants) {
        scan_quadrant(gridWidth, gridHeight, blocks, col, row, q, maxDepth, [&](int x, int y, int, int) {
            mark(x, y);
            return false;
        });
    }
    return out;
}

bool sight_los(int gridWidth, int gridHeight, const SightBlocks& blocks, std::pair<int, int> from,
               std::pair<int, int> to, const SightOptions& options) {
    auto inside = [&](std::pair<int, int> c) {
        return c.first >= 0 && c.second >= 0 && c.first < gridWidth && c.second < gridHeight;
    };
    if (!inside(from) || !inside(to)) return false;
    const i64 dx = i64(to.first) - from.first, dy = i64(to.second) - from.second;
    if (!within(options, dx, dy)) return false;
    if (dx == 0 && dy == 0) return true;
    // Every quadrant that contains the target (a cell on a diagonal or an axis lies in two): the field of view is their union.
    for (const Quadrant& q : kQuadrants) {
        const i64 depth = dx * q.dx + dy * q.dy, col = dx * q.cx + dy * q.cy;
        if (depth < 1 || std::llabs(col) > depth) continue;
        bool found = false;
        scan_quadrant(gridWidth, gridHeight, blocks, from.first, from.second, q, int(depth),
                      [&](int x, int y, int, int) {
                          if (x == to.first && y == to.second) found = true;
                          return found;
                      });
        if (found) return true;
    }
    return false;
}

namespace {

// Walks the Bresenham line between `a` and `b` (a <= b) cell by cell, from a to b, calling visit(x, y) until it returns true.
template <class Visit>
void walk_line(std::pair<int, int> a, std::pair<int, int> b, Visit&& visit) {
    const i64 dx = std::llabs(i64(b.first) - a.first), dy = -std::llabs(i64(b.second) - a.second);
    const int sx = a.first < b.first ? 1 : -1, sy = a.second < b.second ? 1 : -1;
    i64 err = dx + dy;
    int x = a.first, y = a.second;
    for (;;) {
        if (visit(x, y)) return;
        if (x == b.first && y == b.second) return;
        const i64 e2 = 2 * err;
        if (e2 >= dy) {
            err += dy;
            x += sx;
        }
        if (e2 <= dx) {
            err += dx;
            y += sy;
        }
    }
}

}  // namespace

SightLine sight_line_scan(std::pair<int, int> from, std::pair<int, int> to, std::size_t maxCells,
                          const SightBlocks* blocks) {
    SightLine out;
    const bool flip = to < from;  // draw from the smaller endpoint so that a line and its reverse are the same cells
    const std::pair<int, int> a = flip ? to : from, b = flip ? from : to;
    const std::size_t cap = maxCells == 0 ? std::numeric_limits<std::size_t>::max() : maxCells;
    if (!flip) {
        // The walk starts at `from`: both the cells and the blocker are found in order, so the scan stops as soon as it has
        // both (the blocker is searched only when `blocks` is given).
        std::size_t index = 0;
        bool needBlocker = blocks != nullptr;
        walk_line(a, b, [&](int x, int y) {
            if (out.cells.size() < cap)
                out.cells.push_back({x, y});
            else
                out.truncated = true;
            if (needBlocker && index > 0 && (*blocks)(x, y)) {
                out.hasBlocker = true;
                out.blocker = {x, y};
                needBlocker = false;
            }
            ++index;
            return out.truncated && !needBlocker;
        });
        return out;
    }
    // The walk ends at `from`: the cells wanted are the LAST ones walked (kept in a ring of `cap` cells) and the blocker is the
    // last blocking cell walked before the end. Still one pass, with memory proportional to the cap, not to the line.
    std::vector<std::pair<int, int>> ring;
    std::size_t total = 0, head = 0;
    std::pair<int, int> prev{0, 0};
    bool havePrev = false;
    walk_line(a, b, [&](int x, int y) {
        if (havePrev && blocks && (*blocks)(prev.first, prev.second)) {
            out.hasBlocker = true;
            out.blocker = prev;
        }
        prev = {x, y};
        havePrev = true;
        if (ring.size() < cap) {
            ring.push_back({x, y});
        } else {
            ring[head] = {x, y};
            head = (head + 1) % cap;
        }
        ++total;
        return false;
    });
    out.truncated = total > ring.size();
    out.cells.reserve(ring.size());
    for (std::size_t i = ring.size(); i-- > 0;) out.cells.push_back(ring[(head + i) % ring.size()]);
    return out;
}

std::vector<std::pair<int, int>> sight_line(std::pair<int, int> from, std::pair<int, int> to, std::size_t maxCells) {
    return sight_line_scan(from, to, maxCells, nullptr).cells;
}

}  // namespace fa
