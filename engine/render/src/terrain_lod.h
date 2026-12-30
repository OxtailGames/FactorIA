// The level of detail of a Terrain (M75-P5a, CDLOD: "Continuous Distance-Dependent Level of Detail for Rendering Heightmaps"): the CPU
// side, free of any GPU call so tests can look at it.
//
// The terrain is a quadtree of square nodes. A node of level l covers 32 * 2^l cells of the grid and is drawn as ONE shared patch of
// 33 x 33 vertices (kTerrainPatch), instanced, each instance placed over its cells; level 0 has a vertex on every sample, level l one
// on every 2^l-th. The vertex shader (shaders/terrain.glsl) reads each height from the height texture and, for the vertices of an odd
// row or column, blends it toward the height of the coarser level (the vertex "morphs") as the camera moves away, so a node that
// changes level never pops, and two neighbours of different levels share their edge exactly (no cracks): terrain_vertex_raw() is the
// same formula on the CPU, which the tests use to prove it.
//
// Everything here is in the terrain's LOCAL space (before Transform): x = -sizeX / 2 + column * cellX, z the same with the row, y =
// heightOffset + heightScale * raw / 65535.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_relief.h"

namespace fa::render {

inline constexpr int kTerrainPatch = 33;                      // vertices per side of the shared patch (32 cells)
inline constexpr int kTerrainPatchCells = kTerrainTileCells;  // 32
inline constexpr int kTerrainTrianglesPerNode = kTerrainPatchCells * kTerrainPatchCells * 2;

// The shape of a terrain in local space.
struct TerrainGrid {
    int samples = 0;  // per side, 2^k + 1
    float cellX = 1.0f, cellZ = 1.0f;
    float heightScale = 1.0f, heightOffset = 0.0f;

    int cells() const { return samples - 1; }
    // Levels of the quadtree: the root node covers the whole grid.
    int levels() const;
    float x_of(float column) const { return (column - 0.5f * float(cells())) * cellX; }
    float z_of(float row) const { return (row - 0.5f * float(cells())) * cellZ; }
    float y_of(float raw) const { return heightOffset + heightScale * raw * (1.0f / kTerrainRawMax); }
};
TerrainGrid terrain_grid_of(const Terrain3D& t, int samples);

// The lowest and highest sample of every node (so its box in local space), for every level. Level 0 tiles are 32 cells; a tile at level l
// covers 32 * 2^l cells and is made from its four children.
class TerrainTileBounds {
public:
    void build(const fa::TerrainHeights& h);
    // Recomputes what changed in `rect` (samples) of the same grid.
    void update(const fa::TerrainHeights& h, fa::TerrainRect rect);
    int levels() const { return int(levelDims_.size()); }
    int tiles_per_side(int level) const { return levelDims_[std::size_t(level)]; }
    std::uint16_t min_raw(int level, int tx, int ty) const { return min_[std::size_t(level)][index(level, tx, ty)]; }
    std::uint16_t max_raw(int level, int tx, int ty) const { return max_[std::size_t(level)][index(level, tx, ty)]; }
    bool built() const { return !levelDims_.empty(); }
    int samples() const { return samples_; }

private:
    std::size_t index(int level, int tx, int ty) const {
        return std::size_t(ty) * std::size_t(levelDims_[std::size_t(level)]) + std::size_t(tx);
    }
    void recompute_tile0(const fa::TerrainHeights& h, int tx, int ty);
    void recompute_parent(int level, int tx, int ty);  // level >= 1: from its four children
    int samples_ = 0;
    std::vector<int> levelDims_;  // tiles per side of each level
    std::vector<std::vector<std::uint16_t>> min_, max_;
};

// The distances of the levels: level l is drawn from range[l - 1] to range[l] (level 0 from the camera to range[0]); its vertices morph
// toward level l + 1 between morph_start(l) and range[l].
struct TerrainLodRanges {
    std::vector<float> range;  // one per level; the last is where the root node's vertices are fully coarse
    static TerrainLodRanges make(const TerrainGrid& g, int levels, float lodQuality);
    float morph_start(int level) const;
    float morph_end(int level) const { return range[std::size_t(level)]; }
    // The morph factor 0..1 of a vertex of a node of `level` at `distance` from the camera.
    float morph(int level, float distance) const;
};

// One node of the selection.
struct TerrainNode {
    std::uint8_t level = 0;
    std::uint16_t tx = 0, ty = 0;  // tile index at its level
    std::uint16_t minRaw = 0, maxRaw = 0;
    // Relief (Terrain.displacement): levels under level 0, whose vertices are 1/2, 1/4... of a cell apart. `level` is 0 then.
    std::uint8_t fine = 0;
    int cells() const { return fine ? kTerrainPatchCells >> fine : kTerrainPatchCells << level; }  // along a side
    int first_column() const { return int(tx) * cells(); }
    int first_row() const { return int(ty) * cells(); }
    int step() const { return 1 << level; }  // samples between two vertices of a node with no `fine`
    float spacing() const { return fine ? 1.0f / float(1 << fine) : float(step()); }  // in cells
};

inline constexpr int kTerrainMaxFineLevels = 5;  // 32 cells down to one: vertices 1/32 of a cell apart

// The relief of one terrain for one camera (in the terrain's local space).
struct TerrainReliefView {
    bool on = false;
    int levels = 0;          // the fine levels under level 0
    float distance = 0.0f;   // the relief fades out from 0.7 to 1 times this, in a straight line from the camera
    float cell = 1.0f;       // the larger side of a cell
    float amplitude = 0.0f;  // the most it moves a point
    Vec3 camera;
    // How far the vertices of fine level j (1 .. levels) reach before they are the ones of level j - 1 (0 above `levels`).
    float range(int j) const;
    float morph_start(int j) const { return range(j + 1) + 0.5f * (range(j) - range(j + 1)); }
    // The metres between two vertices the height maps are filtered for at `distance` from the camera.
    float spacing(float d) const;
    float fade(float d) const;
};

// The most triangles the fine levels can draw with these numbers, over every place of the camera and every direction.
std::uint64_t terrain_relief_triangles(float cell, int levels, float distance);
// The relief view of a terrain: off when `triangleBudget` is 0, the layers have no map, or the finest level of `ranges` is not drawn.
// The fine levels reach vertices 1/32 of the smallest tileSize apart, fewer when that would pass the budget. None of it depends on
// where the camera looks, so a turning camera changes nothing.
TerrainReliefView terrain_relief_view(const TerrainGrid& g, const TerrainLodRanges& ranges,
                                      const fa::TerrainReliefLayers& layers, float distance, int triangleBudget,
                                      Vec3 cameraLocal);

struct TerrainSelection {
    std::vector<TerrainNode> nodes;
    std::uint32_t visited = 0;  // nodes looked at (the work of the selection)
};

// The local-space box of a node.
void terrain_node_box(const TerrainGrid& g, const TerrainNode& n, Vec3& bmin, Vec3& bmax);

// Picks the nodes that draw the terrain for a camera at `cameraLocal`: from the root, a node splits into its four children while the
// camera is nearer (on the ground plane: the heights do not count) than the range of the next finer level; a node whose box `visible` rejects (the frustum test, in local space; null =
// all visible) is dropped with everything under it. The order is deterministic (depth first, row by row).
// With `relief`, a level 0 node near the camera splits further (TerrainNode::fine) and the boxes `visible` sees are its higher.
void select_terrain_nodes(const TerrainGrid& g, const TerrainTileBounds& bounds, const TerrainLodRanges& ranges,
                          Vec3 cameraLocal, const std::function<bool(Vec3, Vec3)>& visible, TerrainSelection& out,
                          const TerrainReliefView* relief = nullptr);

// The height (raw sample units, fractional once morphed) of vertex (gx, gz) (0..32) of `node` for a camera at `cameraLocal`: the CPU
// twin of the vertex shader. gx and gz of a vertex of the node's edge name the same point as the neighbour's vertex there.
float terrain_vertex_raw(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                         const TerrainNode& node, int gx, int gz, Vec3 cameraLocal);
// The local position of that vertex.
Vec3 terrain_vertex_position(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                             const TerrainNode& node, int gx, int gz, Vec3 cameraLocal);

// What the relief reads.
struct TerrainReliefSource {
    const fa::TerrainReliefMaps* maps = nullptr;
    const fa::TerrainReliefLayers* layers = nullptr;
    float heightBlend = 0.0f;
};
// The height (raw units) of the drawn surface of level 0 at a point given in cells, level 0's morph included.
float terrain_level0_raw(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                         float column, float row, Vec3 cameraLocal);
// The local position of a vertex with the relief, for a node of level 0 (fine or not) or above: the CPU twin of the vertex shader.
Vec3 terrain_relief_position(const fa::TerrainHeights& h, const TerrainGrid& g, const TerrainLodRanges& ranges,
                             const TerrainReliefView& view, const TerrainReliefSource& source, const TerrainNode& node,
                             int gx, int gz);

// A terrain with relief, for what stands on it (the Foliage instances): the renderer makes one per drawn terrain and camera.
struct TerrainReliefGround {
    Mat4 model, inverse;
    TerrainGrid grid;
    TerrainReliefView view;  // its camera in the terrain's local space
    std::shared_ptr<const fa::TerrainHeights> heights;
    std::shared_ptr<const fa::TerrainReliefMaps> maps;
    fa::TerrainReliefLayers layers;
    float heightBlend = 0.0f;
    std::uint64_t key = 0;  // changes with everything the lift at full strength depends on
};
// How far (in the world) the relief moves what stands at `world`, along the terrain's up: the CPU sample of the height the vertices
// take, at the finest spacing. Zero unless the point is over the terrain and within kTerrainStandTolerance of its heightmap's surface.
// `faded`: with the camera's fade and the spacing of its distance; without, the full relief wherever the camera is.
inline constexpr float kTerrainStandTolerance = 0.5f;  // metres, in the terrain's local space
// The textures the terrain's vertex shader reads with relief on: heights, holes, control and the layers' height maps.
inline constexpr int kTerrainReliefVertexTextures = 4;
// Whether a GPU whose vertex shaders read `vertexTextureUnits` textures at most (0 = no such limit) can draw the relief.
inline bool terrain_relief_fits(int vertexTextureUnits) {
    return vertexTextureUnits <= 0 || vertexTextureUnits >= kTerrainReliefVertexTextures;
}
Vec3 terrain_relief_lift(const TerrainReliefGround& ground, Vec3 world, bool faded);

}  // namespace fa::render
