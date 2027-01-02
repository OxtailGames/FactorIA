#pragma once
// The .fclu file (M129.2; docs/design/ARCHITECTURE_MESH_CLUSTERS.md): a cluster hierarchy (mesh_clusters.h) on disk.
// A header and tables that say everything a cut needs (parts, groups, clusters, page directory), then pages of a fixed
// size with the clusters' own data, compressed. The coarsest clusters are in the first page. Every page decodes alone.
// Readers check every size before they use it and verify a hash of the tables and of each page.

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>
#include <vector>

#include "fa/core/ktx2_file.h"
#include "fa/scene/mesh_clusters.h"

namespace fa::clusters {

inline constexpr std::uint32_t kFileVersion = 1;
inline constexpr std::uint32_t kPageBytes = 128 * 1024;
inline constexpr std::size_t kHeaderBytes = 160;
inline constexpr std::uint32_t kMaxTableBytes = 256u << 20;  // a header that asks for more is refused

// Reads `size` bytes at `offset`: a file (fs::read_range), a package entry or memory (ktx2_memory_reader).
using Reader = Ktx2Reader;
// What a file was made from (the model's bytes, the settings and kBuilderVersion); the cache compares it.
using Key = std::array<std::uint8_t, 32>;

struct PageInfo {
    std::uint32_t bytes = 0;  // at most kPageBytes; only the last page of the file is shorter in the file
    std::uint32_t clusters = 0;
    std::uint64_t hash = 0;
    std::vector<std::uint32_t> parents;   // pages with the clusters that replace this page's clusters
    std::vector<std::uint32_t> children;  // pages with the clusters that this page's clusters replace
};

struct ClusterSlot {
    std::uint32_t page = 0;
    std::uint16_t index = 0;  // within the page
};

// The joints a skinned cluster follows, for its bound in a pose: the file lists up to kMaxClusterBones.
inline constexpr std::uint32_t kMaxClusterBones = 14;
// As ClusterBones::count: the cluster follows more joints than the list holds, so its bound is the whole mesh's.
inline constexpr std::uint16_t kWholeMeshBound = 0xFFFF;
// As an entry of ClusterBones::bones: the cluster has vertices that no joint moves.
inline constexpr std::uint16_t kNoJoint = 0xFFFF;

struct ClusterBones {
    std::uint16_t count = 0;                              // of `bones`, or kWholeMeshBound
    std::array<std::uint16_t, kMaxClusterBones> bones{};  // ascending; 0 past count
};

// Everything but the clusters' data. clusters[i] has its part, links, bounds and counts; its first* fields are 0.
struct FileInfo {
    Quantisation grid;
    std::uint32_t attributes = 0;
    Vec3 boundsMin, boundsMax;
    std::vector<SourcePart> parts;  // indexCount: 3 * the part's source triangles
    std::vector<Group> groups;
    std::vector<Cluster> clusters;
    std::vector<ClusterSlot> slots;   // one per cluster
    std::uint32_t joints = 0;         // of a skinned mesh (kHasSkin)
    std::vector<ClusterBones> bones;  // one per cluster of a skinned mesh, else empty
    std::vector<PageInfo> pages;
    std::uint32_t residentPages = 0;  // the first pages, which hold every root
    std::uint32_t levels = 0;
    std::uint64_t sourceTriangles = 0;
    std::uint64_t coarsestTriangles = 0;
    Key key{};
    std::uint64_t pagesOffset = 0;
    std::uint64_t fileBytes = 0;
};

// The hash of the header, the tables and each page. It tells a damaged file from a whole one; it is no signature.
std::uint64_t cluster_file_hash(std::span<const std::uint8_t> bytes);

// The whole file. The same Built and key give the same bytes on every platform and with any number of threads.
Result<std::vector<std::uint8_t>> write_cluster_file(const Built& built, const Key& key);

// The header and the tables. `name` is what messages call the file.
// The clusters of the cut that is within `error` metres of the source: each one whose own error is at most that and
// whose replacement's is above it. They fit together with no crack.
std::vector<std::uint32_t> cut_at(const FileInfo& info, float error);

Result<FileInfo> read_cluster_info(const Reader& read, std::uint64_t fileBytes, std::string_view name);
// One page's bytes, read and checked against the directory.
Result<std::vector<std::uint8_t>> read_cluster_page(const Reader& read, const FileInfo& info, std::uint32_t page,
                                                    std::string_view name);

// A cluster as it is on the grid (what a GPU page holds).
struct PackedCluster {
    std::vector<Vertex> vertices;         // part set from the cluster
    std::vector<std::uint8_t> triangles;  // 3 per triangle, into vertices
};
// A cluster in floats, for the CPU: the reference the GPU decoder is checked against.
struct DecodedCluster {
    std::uint32_t part = 0;
    std::vector<Vec3> positions, normals;
    std::vector<Vec4> tangents;  // empty without kHasTangents, and so on
    std::vector<Vec2> uv0, uv1;
    std::vector<std::uint32_t> colors, colors1;
    std::vector<std::array<std::uint16_t, 4>> joints, weights;  // as Vertex keeps them (kHasSkin)
    std::vector<std::uint8_t> triangles;
};

// `page` is what read_cluster_page returned for the page that holds `cluster` (info.slots).
Result<PackedCluster> unpack_cluster(const FileInfo& info, std::span<const std::uint8_t> page, std::uint32_t cluster);
Result<DecodedCluster> decode_cluster(const FileInfo& info, std::span<const std::uint8_t> page, std::uint32_t cluster);

}  // namespace fa::clusters
