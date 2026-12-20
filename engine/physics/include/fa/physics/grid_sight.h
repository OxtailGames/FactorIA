// Sight on a tile grid: field of view, line of sight and the cells on a line (M103.4). Pure code over a predicate "this cell
// blocks sight" and the size of the grid: nothing here reads a Tilemap (tilemap.fov / tilemap.line_of_sight in
// engine/runtime/src/sight_commands.cpp do), and nothing is floating point except the Euclidean radius, which is compared as
// an integer (dx * dx + dy * dy <= r * r).
//
// Cells are (col, row), row 0 = the TOP row, like Tilemap. The field of view is SYMMETRIC SHADOWCASTING (the slopes are
// exact rationals, no float decision anywhere): for two OPEN cells A and B within the radius, A sees B exactly when B sees A.
// A blocking cell (a wall) is seen when a ray reaches any part of its near face, so a wall beside a corridor is visible, a
// pillar casts a clean shadow with no gap on the diagonals, and the viewer always sees its own cell, also when that cell blocks
// (a torch in a wall niche still sees out). Cells outside the grid are never seen.
//
// Line of sight is the same algorithm asked about one cell: sight_los(a, b) is true exactly when b is in sight_fov(a)'s
// result (same radius and metric), so the two never disagree. The cells of a line (sight_line) are a symmetric Bresenham line,
// which can pass a corner the shadowcasting refuses (or the other way round): use sight_los to know whether b is seen and
// sight_line to know which cells lie between (the first blocking cell on it is what a game shows as "what is in the way").
#pragma once

#include <cstdint>
#include <functional>
#include <string_view>
#include <utility>
#include <vector>

namespace fa {

// How a radius measures the distance between two cells (dx, dy are the column and row differences).
enum class SightMetric : std::uint8_t {
    Euclidean,  // dx * dx + dy * dy <= radius * radius: a disc (the default)
    Chebyshev,  // max(|dx|, |dy|) <= radius: a square
    Manhattan,  // |dx| + |dy| <= radius: a diamond
};
const char* sight_metric_name(SightMetric metric);
// False when `name` is not "euclidean", "chebyshev" or "manhattan".
bool sight_metric_from_name(std::string_view name, SightMetric& out);

// True when the cell (col, row) blocks sight. Only called for cells inside the grid.
using SightBlocks = std::function<bool(int col, int row)>;

struct SightOptions {
    int radius = -1;  // cells; < 0 = no limit (the whole grid). 0 = only the viewer's own cell
    SightMetric metric = SightMetric::Euclidean;
};

// The cells in sight: a mask over the window [col0, col0 + width) x [row0, row0 + height), clipped to the grid (a small radius
// on a big map costs the window, not the map). `mask` is row-major, 1 = seen.
struct SightField {
    int col0 = 0, row0 = 0;
    int width = 0, height = 0;
    std::vector<std::uint8_t> mask;
    std::uint64_t count = 0;  // cells seen, the viewer's own included
    bool visible(int col, int row) const {
        const int c = col - col0, r = row - row0;
        return c >= 0 && r >= 0 && c < width && r < height &&
               mask[std::size_t(r) * std::size_t(width) + std::size_t(c)] != 0;
    }
};

// The field of view of the cell (col, row) on a grid of gridWidth x gridHeight cells. A viewer outside the grid sees nothing
// (an empty field). The result is the same on every machine.
SightField sight_fov(int gridWidth, int gridHeight, const SightBlocks& blocks, int col, int row,
                     const SightOptions& options = {});

// Whether `to` is in the field of view of `from` (same answer as sight_fov(...).visible(to)), without computing the whole
// field: the scan stops at the target and never goes deeper than it. False when either cell is outside the grid.
bool sight_los(int gridWidth, int gridHeight, const SightBlocks& blocks, std::pair<int, int> from,
               std::pair<int, int> to, const SightOptions& options = {});

// The cells of the line from `from` to `to`, both included, from `from` on: Bresenham, with the line drawn from the smaller
// endpoint (by col, then row) so that sight_line(a, b) is sight_line(b, a) reversed. Cells may lie outside any grid: the
// caller clips. Capped at `maxCells` (0 = no cap) cells: a longer line is cut short.
std::vector<std::pair<int, int>> sight_line(std::pair<int, int> from, std::pair<int, int> to, std::size_t maxCells = 0);

// A line cut to its first `maxCells` cells (from `from` on) and the first blocking cell on the WHOLE line after `from`.
struct SightLine {
    std::vector<std::pair<int, int>> cells;  // the same cells as sight_line(from, to, maxCells)
    bool truncated = false;                  // the line has more cells than `cells`
    bool hasBlocker = false;
    std::pair<int, int> blocker{0, 0};  // the first cell after `from` for which `blocks` is true (when hasBlocker)
};
// One pass over the line, with memory proportional to `maxCells` (0 = no cap) and not to the line: a line that starts at the
// smaller endpoint stops as soon as it has the cells and the blocker; the other direction walks the whole line once (the walk
// is defined from the smaller endpoint) keeping only the last cells. `blocks` may be null (no blocker is looked for).
SightLine sight_line_scan(std::pair<int, int> from, std::pair<int, int> to, std::size_t maxCells,
                          const SightBlocks* blocks);

}  // namespace fa
