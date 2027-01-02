// The relief of a Terrain (Terrain.displacement, docs/BIG_WORLDS_RELIEF.md): the height maps of its layers move the ground
// up and down. The renderer's vertex stage (engine/render/shaders/terrain.glsl) and the functions here compute the same height, so
// what stands on the ground on the CPU (foliage, the collider) stands on what is drawn. GPU-free and deterministic.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/scene/terrain.h"

namespace fa {

inline constexpr int kTerrainReliefMaxSide = 1024;  // texels a side of the height maps (larger ones are filtered down)
inline constexpr float kTerrainBlendDepth = 0.2f;   // how deep Terrain.heightBlend looks below the highest layer

// The keys of one of Terrain.layers: displacementMap, displacementChannel, displacementScale, displacementMiddle.
struct TerrainReliefLayer {
    std::string map;      // "" = the layer does not move the ground
    int channel = 0;      // 0..3 = r, g, b, a
    float scale = 0.05f;  // metres from the map's 0 to its 1, in the terrain's local space
    float middle = 0.5f;  // the value of the map that does not move the ground
    float tileSize = 4.0f;
};
struct TerrainReliefLayers {
    int count = 0;  // the layers of the terrain (at most 8)
    std::array<TerrainReliefLayer, kMaxTerrainLayers> layer;
    unsigned mask() const;        // the layers with a map
    float amplitude() const;      // the most the relief moves a point up or down
    float smallest_tile() const;  // the smallest tileSize of the layers with a map (0 without any)
};
TerrainReliefLayers terrain_relief_layers(const Terrain3D& t);
// The channel a layer's "displacementChannel" names (-1 = none of "r", "g", "b", "a").
int terrain_relief_channel(const std::string& name);

// The layers' height maps at one square size (a power of two, at most kTerrainReliefMaxSide), 16 bits, with mips.
struct TerrainReliefMaps {
    int size = 1;    // texels a side of level 0
    int slices = 0;  // one per layer of the terrain (a layer without a map holds 32768, never read)
    std::vector<std::vector<std::uint16_t>> levels;  // level l: slices x (size >> l) x (size >> l), row by row
    unsigned mask = 0;                               // the layers whose map was read
    std::vector<std::string> problems;               // one per map that could not be read (that layer stays flat)
    std::size_t bytes() const;
    int side(int level) const { return std::max(1, size >> level); }
    // The value 0..1 of a layer's map at (u, v), repeating, bilinear in the level and linear between the two levels of `lod`.
    float sample(int slice, float u, float v, float lod) const;
};
TerrainReliefMaps load_terrain_relief_maps(const TerrainReliefLayers& layers, const ImportLimits& limits);

// Terrain.heightBlend: moves the splat weights `w` of `n` layers toward the layer whose height `h` (0..1) stands out, by `blend`
// (0 = the splat weights as they are, 1 = the highest wins with a short transition). The weights keep adding up to 1 and a layer of
// weight 0 keeps 0. The fragment and vertex stages of shaders/terrain.glsl do the same.
void terrain_blend_heights(float* w, const float* h, int n, float blend);

// The metres the relief adds (up) to the heightmap's surface at a point of the terrain's local plane, where the drawn vertices are
// `spacing` metres apart (0 = the finest detail of the maps). `u`, `v` are 0..1 across the terrain (the splat maps).
float terrain_relief_height(const TerrainReliefMaps& maps, const TerrainReliefLayers& layers, const TerrainHeights& h,
                            float heightBlend, float u, float v, float localX, float localZ, float spacing);

}  // namespace fa
