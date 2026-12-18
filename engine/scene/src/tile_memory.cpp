#include "fa/scene/tile_memory.h"

#include <algorithm>

namespace fa {

bool tile_memory_fits(const TileMemory& memory, int width, int height) {
    if (width <= 0 || height <= 0) return false;
    if (memory.runs.empty()) return true;
    if (memory.width != width || memory.height != height) return false;
    std::int64_t sum = 0;
    const std::size_t n = memory.runs.size();
    for (std::size_t i = 0; i < n; ++i) {
        const std::int32_t run = std::as_const(memory.runs)[i];
        if (run < 0) return false;
        sum += run;
    }
    return sum == std::int64_t(width) * std::int64_t(height);
}

std::vector<std::uint8_t> tile_memory_decode(const TileMemory& memory, int width, int height) {
    std::vector<std::uint8_t> mask;
    if (width <= 0 || height <= 0) return mask;
    mask.assign(std::size_t(width) * std::size_t(height), 0);
    if (memory.runs.empty() || !tile_memory_fits(memory, width, height)) return mask;
    std::size_t at = 0;
    for (std::size_t i = 0; i < memory.runs.size(); ++i) {
        const std::size_t run = std::size_t(std::as_const(memory.runs)[i]);
        if (i % 2 == 1)
            std::fill(mask.begin() + std::ptrdiff_t(at), mask.begin() + std::ptrdiff_t(at + run), std::uint8_t(1));
        at += run;
    }
    return mask;
}

void tile_memory_encode(TileMemory& memory, int width, int height, const std::vector<std::uint8_t>& mask) {
    std::vector<std::int32_t> runs;
    bool any = false;
    bool seen = false;  // the kind of the run being counted; the first run is unseen
    std::int32_t length = 0;
    for (std::uint8_t cell : mask) {
        const bool s = cell != 0;
        any = any || s;
        if (s != seen) {
            runs.push_back(length);
            length = 0;
            seen = s;
        }
        ++length;
    }
    if (any)
        runs.push_back(length);
    else
        runs.clear();
    if (memory.width != width) memory.width = width;
    if (memory.height != height) memory.height = height;
    memory.runs.assign(runs.data(), runs.size());
}

std::uint64_t tile_memory_count(const TileMemory& memory, int width, int height) {
    if (memory.runs.empty() || !tile_memory_fits(memory, width, height)) return 0;
    std::uint64_t n = 0;
    for (std::size_t i = 1; i < memory.runs.size(); i += 2) n += std::uint64_t(std::as_const(memory.runs)[i]);
    return n;
}

}  // namespace fa
