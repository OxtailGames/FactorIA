// TileMemory (components.h): the explored cells of a Tilemap, kept as run lengths. These helpers decode a memory into a mask,
// write a mask back and say whether a memory still fits a map. Nothing here touches the Tilemap.
#pragma once

#include <cstdint>
#include <vector>

#include "fa/scene/components.h"

namespace fa {

// True when `memory` was written for a map of width x height cells and its runs are well formed (no negative run, the sum is
// width * height). A memory with no runs fits any size and means nothing explored.
bool tile_memory_fits(const TileMemory& memory, int width, int height);

// The explored cells as a mask of width * height bytes (row-major, 1 = explored). All zeros when the memory does not fit the
// size (stale or malformed) or is empty. `width * height` must be at most kMaxTypedArrayElements (callers check tilemap_cells_ok).
std::vector<std::uint8_t> tile_memory_decode(const TileMemory& memory, int width, int height);

// Writes `mask` (width * height bytes, non-zero = explored) as the memory of a width x height map. A mask that is all zeros
// stores no runs. Does not touch `runs` when nothing changes (the array's version stays).
void tile_memory_encode(TileMemory& memory, int width, int height, const std::vector<std::uint8_t>& mask);

// Number of explored cells (0 when the memory does not fit the size).
std::uint64_t tile_memory_count(const TileMemory& memory, int width, int height);

}  // namespace fa
