#pragma once
// Meshes cut into clusters (M129.2; docs/design/ARCHITECTURE_MESH_CLUSTERS.md). A dense static mesh becomes clusters of
// at most 128 triangles and 128 vertices at every level of detail: neighbouring clusters are grouped, the group is
// simplified with the vertices it shares with other groups locked, and the result is cut into clusters again, until
// nothing gets smaller. A cut of that hierarchy that takes every cluster whose own error is small enough and whose
// replacement's error is not is one surface with no cracks, so the level of detail can change from place to place.
//
// The builder is pure CPU code and gives the same bytes on every platform and with any number of worker threads. The
// file that keeps the result is in mesh_cluster_file.h.

#include <array>
#include <atomic>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::clusters {

inline constexpr std::uint32_t kMaxClusterTriangles = 128;
inline constexpr std::uint32_t kMaxClusterVertices = 128;
inline constexpr std::uint32_t kGroupClusters = 16;     // the size the grouping aims at
inline constexpr std::uint32_t kMaxGroupClusters = 24;  // no group is ever larger (a page holds whole groups)
inline constexpr std::uint32_t kBuilderVersion = 1;     // part of every cache key: change it when the bytes change
inline constexpr std::uint64_t kMaxSourceTriangles = 8'000'000;  // checked before anything is allocated

// What the mesh has beyond positions, normals and indices.
inline constexpr std::uint32_t kHasTangents = 1u << 0;
inline constexpr std::uint32_t kHasUv0 = 1u << 1;
inline constexpr std::uint32_t kHasUv1 = 1u << 2;
inline constexpr std::uint32_t kHasColors = 1u << 3;
// The second colour set, COLOR_1: the wind weights of a plant (r trunk, g branch, b leaf, a phase of the branch).
inline constexpr std::uint32_t kHasColors1 = 1u << 4;
// Four joints and their weights per vertex: a skinned mesh, cut from its bind pose.
inline constexpr std::uint32_t kHasSkin = 1u << 5;
inline constexpr std::uint32_t kAttributeMask = kHasTangents | kHasUv0 | kHasUv1 | kHasColors | kHasColors1 | kHasSkin;
// The joints of a skinned mesh, all its skins together: a joint index is 16 bits and 0xFFFF means "no joint".
inline constexpr std::uint32_t kMaxMeshJoints = 65535;

// One material range of the source mesh: a cluster never mixes two of them.
struct SourcePart {
    std::string name;
    std::int32_t material = -1;  // the model file's material, -1 for none
    bool doubleSided = false;
    bool alphaClip = false;
    std::uint32_t firstIndex = 0;
    std::uint32_t indexCount = 0;  // a multiple of 3
};

// A triangle mesh in model space. An attribute array is empty or has one entry per position.
struct Source {
    std::vector<Vec3> positions;
    std::vector<Vec3> normals;   // empty: made from the triangles
    std::vector<Vec4> tangents;  // w is the side of the bitangent, -1 or 1
    std::vector<Vec2> uv0, uv1;
    std::vector<std::uint32_t> colors;   // RGBA8, red in the low byte
    std::vector<std::uint32_t> colors1;  // the same; 0 = a vertex the wind does not move
    std::vector<std::uint32_t> indices;
    std::vector<SourcePart> parts;  // in order, covering every index; empty: one part with all of them
    // A skinned mesh, in its bind pose: empty, or one entry per position. A vertex's four weights are unorm16 and add up
    // to 65535, or are all 0 for one that no joint moves. `jointCount` is the joints of all the mesh's skins together and
    // `pivots` their places in the bind pose (empty: the middle of the mesh), for the reference poses of the builder.
    std::vector<std::array<std::uint16_t, 4>> joints, weights;
    std::uint32_t jointCount = 0;
    std::vector<Vec3> pivots;
};

// The grid every position and texture coordinate of a mesh is on. A position is origin + q * step, a texture coordinate
// q * uvStep. Both steps are powers of two.
struct Quantisation {
    Vec3 origin;
    float step = 0;
    float uvStep = 0;
};

// A vertex as the file keeps it: on the grid, with packed directions.
struct Vertex {
    std::array<std::int32_t, 3> position{};
    std::array<std::int16_t, 2> normal{};  // octahedral, -2047 to 2047
    std::int16_t tangent = 0;              // the angle around the normal (12 bits) * 2, plus 1 for a negative side
    std::int16_t pad = 0;
    std::array<std::int32_t, 2> uv0{};
    std::array<std::int32_t, 2> uv1{};
    std::uint32_t color = 0;
    std::uint32_t part = 0;  // two parts never share a vertex: a material border is a seam
    // The second colour (the wind weights), 0 without one. After the others, so a mesh without it hashes the bytes it
    // always had.
    std::uint32_t color1 = 0;
    // The skin (Source::joints and weights), all 0 without one. Vertices with different weights are never merged, so the
    // two sides of a border between clusters move together.
    std::array<std::uint16_t, 4> joints{}, weights{};
};
static_assert(sizeof(Vertex) == 64, "Vertex has no padding: it is compared and hashed as bytes");

struct Sphere {
    Vec3 center;
    float radius = 0;
};

// The clusters that replace a set of finer ones. Its error (metres) and sphere are never below / never smaller than
// those of the groups its children came from: that is what makes a cut closed.
struct Group {
    Sphere sphere;
    float error = 0;
    std::uint32_t level = 0;  // 1 for groups of source clusters
};

struct Cluster {
    std::uint32_t part = 0;
    std::int32_t group = -1;   // the group that made it; -1 for a cluster of source triangles
    std::int32_t parent = -1;  // the group that replaces it; -1 for a root (always drawn when its own error is)
    Sphere bounds;             // of its own triangles, for culling
    std::array<std::int8_t, 3> coneAxis{};
    std::int8_t coneCutoff = 127;  // meshopt's s8 normal cone: 127 never culls
    std::uint8_t wind = 0;  // the largest wind weight of its vertices (COLOR_1 r, g or b): how far the wind may move it
    std::uint32_t firstVertex = 0, vertexCount = 0;      // into Built::clusterVertices
    std::uint32_t firstTriangle = 0, triangleCount = 0;  // into Built::triangles (3 bytes each)
};

struct Built {
    Quantisation grid;
    std::uint32_t attributes = 0;  // kHas*
    std::uint32_t joints = 0;      // of a skinned mesh (Source::jointCount)
    Vec3 boundsMin, boundsMax;
    std::vector<SourcePart> parts;  // firstIndex/indexCount count the triangles that were kept
    std::vector<Vertex> vertices;
    std::vector<std::uint32_t> clusterVertices;  // indices into vertices
    std::vector<std::uint8_t> triangles;         // indices into the cluster's vertices
    std::vector<Cluster> clusters;
    std::vector<Group> groups;
    std::uint64_t sourceTriangles = 0;    // triangles of the source that were kept
    std::uint64_t droppedTriangles = 0;   // with two corners on the same grid point
    std::uint64_t coarsestTriangles = 0;  // triangles of the roots: what the coarsest cut draws
    std::uint32_t rootClusters = 0;
    std::uint32_t levels = 0;         // 1 when nothing could be simplified
    std::uint32_t clampedUvs = 0;     // texture coordinates outside the grid's range
    std::uint32_t refusedGroups = 0;  // simplifications thrown away because they would have opened the surface

    std::size_t vertex_of(const Cluster& c, std::size_t local) const { return clusterVertices[c.firstVertex + local]; }
};

struct BuildOptions {
    const std::atomic<bool>* cancel = nullptr;  // checked between groups and levels
};

// Builds the hierarchy, with the groups of a level simplified as jobs (jobs::parallel_for). Hostile input (positions that
// are not finite, indices out of range, parts that do not cover the indices, too many triangles) is an error; degenerate,
// duplicate and non-manifold triangles give a sound result.
Result<Built> build(const Source& source, const BuildOptions& options = {});

// Where the cut is chosen from. pixelsPerUnit is how many pixels one metre covers at one metre: the height of the
// picture in pixels / (2 tan(vertical field of view / 2)).
struct View {
    Vec3 eye;  // in the mesh's space
    float pixelsPerUnit = 1;
    float nearDistance = 0.1f;
};

// The clusters to draw so that no part of the mesh is off by more than pixelError pixels: the reference of the choice
// the renderer makes. A cluster is taken when its own error is small enough and its replacement's is not (a root has no
// replacement); the result is one surface without cracks, whatever the view. Ascending.
std::vector<std::uint32_t> choose_clusters(const std::vector<Cluster>& clusters, const std::vector<Group>& groups,
                                           const View& view, float pixelError);

// The grid a mesh with these bounds is put on: the step is the smallest power of two that spans the mesh in 65,535
// steps, or about a millimetre when that is coarser (up to the 1,048,575 steps a mesh may use).
Quantisation choose_grid(Vec3 boundsMin, Vec3 boundsMax);

Vec3 decode_position(const Quantisation& grid, const std::array<std::int32_t, 3>& q);
std::array<std::int16_t, 2> encode_normal(Vec3 n);
Vec3 decode_normal(const std::array<std::int16_t, 2>& packed);
std::int16_t encode_tangent(Vec3 normal, Vec4 tangent);  // normal: the decoded one
Vec4 decode_tangent(Vec3 normal, std::int16_t packed);

}  // namespace fa::clusters
