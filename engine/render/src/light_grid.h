// A grid of lights in world space (docs/design/ARCHITECTURE_LIGHT_GRID.md): any point of the world, on screen or not, gets the
// short list of lights that reach it and a way to choose one of them at random with a known probability. The clusters of
// light_clusters.h belong to a camera's frustum; this belongs to the world, for effects that light points a ray hit.
//
// A sparse hashed grid with several cell sizes: a light goes to the level whose cell side is the smallest power of two at or
// above its reach (plus, far from the origin, the margin for what floats lose there), so it covers about 27 cells at most
// whatever its size and place. Cells are anchored in absolute world space, so a move of
// the floating origin does not change which cells a point and a light share. Directional lights are kept apart, and lights
// whose reach is beyond the biggest cell are in one "global" list every point has.
//
// No GPU here: the arrays below are exactly what the shaders read (shaders/rt/rt_light_grid.hlsli and .msli), and lookup() and
// pick() are the same code in C++.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/math.h"

namespace fa::render {

// Level l has cells of side 2^(l - 2): 0.25 to 4096 world units.
constexpr std::uint32_t kLightGridLevels = 15;
constexpr std::uint32_t kLightGridListCapacity = 32;  // the length of a cell's list
constexpr std::uint32_t kLightGridMaxLights = 16384;  // point, spot, area and emitters; the nearest to the camera stay
constexpr std::uint32_t kLightGridMaxDirectional = 64;
constexpr std::uint32_t kLightGridMaxEmitters = 1024;
constexpr std::uint32_t kLightGridMaxTriangles = 65536;  // of all emitters together
// Of one part of one mesh: every primitive mesh fits (the capsule's 1024 triangles are the most of them).
constexpr std::uint32_t kLightGridTrianglesPerEmitter = 1024;
// Above this many local lights each takes the next level up: looser lists, about a third of the cells.
constexpr std::uint32_t kLightGridFineLights = 8192;

enum class GridLightType : std::uint32_t { Directional = 0, Point = 1, Spot = 2, Area = 3, Emitter = 4 };
constexpr std::uint32_t kGridLightCastsShadow = 1u << 0;
// The lit pass's light loop has it whatever the reservoirs do (light_in_loop, mesh_batch.h): baked, a light function, or off
// light channel 0.
constexpr std::uint32_t kGridLightBaked = 1u << 1;
constexpr std::uint32_t kGridLightTwoSided = 1u << 2;
constexpr std::uint32_t kGridLightCookie = 1u << 3;  // RtGridLight::first is its cookie's tile in the light atlas
constexpr std::uint32_t kGridLightIes = 1u << 4;     // RtGridLight::count is its IES profile's tile

// ---- what the shaders read (std430; only 4-byte scalars) ----
struct RtGridLight {
    float posRange[4];    // xyz position (renderer space), w Light.range
    float colorType[4];   // rgb colour * intensity in linear light (an emitter: its radiance), w GridLightType
    float dirCos[4];      // xyz direction the light faces, w cos of the outer angle
    float axisU[4];       // area: xyz u axis, w half width; emitter: w its area (world units^2)
    float axisV[4];       // area: xyz v axis, w half height
    float cosInner;       // spot: cos of Light.innerAngle (2 = the default fade)
    float extent;         // the radius around posRange the range is measured from (area and emitters)
    float shape;          // area: LightShape
    float power;          // the luminance that ranks it (an emitter: radiance * area / pi)
    std::uint32_t id;     // the entity's index part, to tell lights apart
    std::uint32_t flags;  // kGridLight*
    std::uint32_t first;  // emitter: its first triangle; kGridLightCookie: its tile's x | y << 16
    std::uint32_t count;  // emitter: its triangle count; kGridLightIes: its tile's x | y << 16
};

struct RtGridTriangle {
    float v0Area[4];  // xyz corner, w the area this triangle stands for (world units^2)
    float e1Cdf
        [4];  // xyz edge to the second corner, w cumulative fraction of the emitter's area up to and including this one
    float e2[4];  // xyz edge to the third corner, w 0
};

struct RtGridCell {
    std::int32_t x, y, z;
    std::uint32_t level;  // bits 0-7 the level; bits 8 and up how many of the cell's lights are emitters
    std::uint32_t first;  // into the entries
    std::uint32_t count;  // the list: the first `count` entries (lamps first, then emitters, each the biggest first)
    std::uint32_t total;  // every light that reaches the cell (0: an empty slot); pick() chooses among all of them
    float weight;         // the sum of the selection weights
};

struct RtGridEntry {
    std::uint32_t light;
    float cdf;  // cumulative probability inside the cell, 1 at the last entry
};

struct RtGridParams {
    float anchor[4];  // xyz: the floating origin modulo the biggest cell, added to a position before it is quantised
    std::uint32_t levelMask;         // bit l: level l holds a cell
    std::uint32_t tableMask;         // slots of the cell table - 1
    std::uint32_t maxProbe;          // the longest probe sequence in the table
    std::uint32_t directionalCount;  // lights [0, directionalCount) are the directional ones
    std::uint32_t globalFirst, globalCount, globalTotal;
    float globalWeight;
    std::uint32_t lightCount, triangleCount;
    std::uint32_t globalEmitters;  // how many of the global list's lights are emitters
    std::uint32_t pad1;
};

static_assert(sizeof(RtGridLight) == 112 && sizeof(RtGridTriangle) == 48);
static_assert(sizeof(RtGridCell) == 32 && sizeof(RtGridEntry) == 8 && sizeof(RtGridParams) == 64);

// ---- input ----
struct GridLight {
    std::uint64_t id = 0;
    GridLightType type = GridLightType::Point;
    Vec3 position{0, 0, 0};
    float range = 0;
    Vec3 color{0, 0, 0};  // linear, times intensity
    Vec3 direction{0, 0, -1};
    float cosOuter = -1, cosInner = 2;
    Vec3 axisU{1, 0, 0}, axisV{0, 1, 0};
    float halfWidth = 0, halfHeight = 0;
    float extent = 0;
    float shape = 0;
    std::uint32_t flags = 0;
    std::uint32_t cookie = 0, ies = 0;  // not an emitter: the tiles' origins (x | y << 16), with the flags that say so
};

// A triangle of an emissive mesh in renderer space. `factor` * its area is the area it stands for.
struct GridTriangle {
    Vec3 a, b, c;
    float factor = 1;
};

// The triangles of one part of a mesh that stand for it as a light, in the mesh's own space: all of the part's triangles when
// they are kLightGridTrianglesPerEmitter or fewer, else that many picked at even steps of cumulative area, each standing for
// its step(s). The renderer gives the grid only whole ones: a path tracer cannot weigh a picked few against the rays it finds.
struct EmitterGeometry {
    std::vector<GridTriangle> triangles;
    std::uint64_t serial = 0;  // its own for each one make_emitter_geometry fills: tells that a part changed
    bool whole = false;        // `triangles` are all of the part's (not a picked few)
};
// `vertices`: `stride` bytes per vertex, each starting with three floats x, y, z. Triangles with a bad index, a non-finite
// corner or no area are left out.
EmitterGeometry make_emitter_geometry(const void* vertices, std::size_t stride, std::size_t vertexCount,
                                      const std::uint32_t* indices, std::size_t indexCount,
                                      std::uint32_t maxTriangles = kLightGridTrianglesPerEmitter);

// How far an emitter of radiance `luminance` and area `area` is listed: where radiance * area / (pi d^2) falls to 1/256.
float emitter_reach(float luminance, float area);

struct LightGridStats {
    std::uint32_t lights = 0;  // in the grid: directional, point, spot, area and emitters
    std::uint32_t directional = 0;
    std::uint32_t emitters = 0;
    std::uint32_t cells = 0;
    std::uint32_t dropped = 0;  // cell entries past the list capacity (still reachable by pick())
    std::uint32_t refused = 0;  // lights with a non-finite value or a range of 0 or less
    std::uint32_t overCap = 0;  // lights and emitters past a cap (the farthest from the camera)
    std::uint32_t global = 0;   // lights every point gets
};

struct GridPick {
    std::int32_t light = -1;  // -1: no light reaches the point
    float pdf = 0;
};
struct GridCandidate {
    std::uint32_t light = 0;
    float pdf = 0;
    bool listed = false;  // in the cell's short list
};

// Who a light of the grid is from one build to the next, where its index moves as others come and go.
struct GridLightKey {
    std::uint64_t id = 0;
    std::uint32_t type = 0;  // GridLightType
    bool operator==(const GridLightKey&) const = default;
};
// For each light of `before`, its index in `now`; -1 when it is gone. Both in the grid's order (the directional ones by id,
// then the others by id). Lights of one id (a Light and the emitter of one entity, the emissive parts of a mesh) are matched
// by type, in their order.
void light_grid_remap(std::span<const GridLightKey> before, std::span<const GridLightKey> now,
                      std::vector<std::int32_t>& out);

class LightGrid {
public:
    // The input of the next build(). Order does not matter: the grid sorts by id.
    void begin();
    void add(const GridLight& light);
    // An emissive mesh part: `radiance` in linear light. Triangles with a non-finite corner are left out. Returns which input
    // light it is (light_order()), -1 when nothing was added.
    std::int32_t add_emitter(std::uint64_t id, const Vec3& radiance, bool twoSided,
                             std::span<const GridTriangle> triangles);
    // Builds from the input. `origin` is the floating origin (World::origin), `camera` decides only what stays when a cap is
    // reached. False: what the grid would hold is what the last build made and nothing was done.
    bool build(const DVec3& origin, const Vec3& camera);
    void clear();  // frees everything

    // The short list of a point: the directional lights, the global list and the list of its cell at each level.
    void lookup(const Vec3& point, std::vector<std::uint32_t>& out) const;
    // One light that may reach the point (directional ones apart), chosen with u in [0, 1), and its probability.
    GridPick pick(const Vec3& point, float u) const;
    // Every light pick() can choose at the point, with its probability (tests, debugging).
    void candidates(const Vec3& point, std::vector<GridCandidate>& out) const;

    const RtGridParams& params() const { return params_; }
    std::span<const RtGridLight> lights() const { return lights_; }
    std::span<const RtGridTriangle> triangles() const { return triangles_; }
    std::span<const RtGridCell> table() const { return table_; }
    std::span<const RtGridEntry> entries() const { return entries_; }
    const LightGridStats& stats() const { return stats_; }
    // For each of lights(): which input light it is, counting what add() and add_emitter() took since begin().
    std::span<const std::uint32_t> light_order() const { return order_; }
    // For each of lights(): who it is (light_grid_remap).
    std::span<const GridLightKey> light_keys() const { return keys_; }

private:
    struct Source {
        GridLight light;
        std::uint32_t firstTriangle = 0, triangleCount = 0;
    };
    struct BuildCell {
        std::int32_t x, y, z;
        std::uint32_t level, total, first;
    };
    struct Pair {
        std::uint32_t cell, light;
        float weight;
    };
    struct Ranked {
        std::uint32_t light;
        float weight;
    };

    const RtGridCell* find(const Vec3& point, std::uint32_t level) const;
    std::uint32_t found_cells(const Vec3& point, RtGridCell (&out)[kLightGridLevels + 1]) const;
    std::uint32_t build_cell(std::int32_t x, std::int32_t y, std::int32_t z, std::uint32_t level);
    // Orders ranked_, writes its entries at `first` and returns the sum of the selection weights.
    float write_entries(std::uint32_t first);
    void insert(const RtGridCell& cell);

    std::vector<Source> input_;
    std::vector<GridTriangle> inputTriangles_;
    std::uint32_t inputRefused_ = 0;
    std::uint64_t builtHash_ = 0;
    bool built_ = false;

    std::vector<std::uint32_t> order_, buildSlots_;
    std::vector<BuildCell> cells_;
    std::vector<Pair> pairs_;
    std::vector<Ranked> scattered_, ranked_;
    std::vector<std::uint32_t> global_;

    RtGridParams params_{};
    std::vector<RtGridLight> lights_;
    std::vector<GridLightKey> keys_;
    std::vector<RtGridTriangle> triangles_;
    std::vector<RtGridCell> table_;
    std::vector<RtGridEntry> entries_;
    LightGridStats stats_;
};

}  // namespace fa::render
