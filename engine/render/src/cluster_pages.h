// The cluster file of a model as the renderer keeps it (M129.3a, M129.4a; docs/design/ARCHITECTURE_MESH_CLUSTERS.md): its
// tables as GPU words, where each of its clusters goes within the slots of the pool, and which groups can be drawn with the
// pages that are resident. Nothing here touches the GPU.
#pragma once

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/scene/mesh_cluster_file.h"

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace fa::render {

// The parts (materials) of a model, and the levels of its hierarchy, that the culling kernels walk.
inline constexpr std::uint32_t kClusterMaxParts = 32;
inline constexpr std::uint32_t kClusterMaxLevels = 32;
// A slot of the pool: what the pages of the cluster files are cut into (32 KB). A file page of 128 KB takes a few hundred
// KB as words, and a cluster 4.6 KB at most, so a slot holds whole clusters.
inline constexpr std::uint32_t kClusterSlotWords = 8192;
inline constexpr std::size_t kClusterSlotBytes = std::size_t(kClusterSlotWords) * 4;
// The words of a model's tables: header, 4 a part, 4 a level, one a root, 12 a cluster and 7 a group.
inline constexpr std::uint32_t kClusterHeaderWords = 16, kClusterRecordWords = 12, kClusterGroupWords = 7;
// Of a skinned model, the joints of one cluster: how many and the first, then the others two a word.
inline constexpr std::uint32_t kClusterBoneWords = 8;
static_assert(1 + (clusters::kMaxClusterBones - 1 + 1) / 2 <= kClusterBoneWords);
// The words of a group record: the sphere (4), the error the kernels test (0 while its finer clusters are not resident),
// its real error and the file page that holds the clusters it replaces.
inline constexpr std::uint32_t kGroupErrorWord = 4, kGroupTrueErrorWord = 5, kGroupPageWord = 6;

struct ClusterPart {
    std::int32_t material = -1;  // of the model file, -1 none (SubMesh::gltfMaterial)
    std::uint32_t rootsOffset = 0, rootsCount = 0, leafClusters = 0,
                  clusters = 0;  // rootsOffset: from the tables' start
};

// Where a cluster's data is within its sub page.
struct ClusterPlace {
    std::uint32_t sub = 0, vertexAt = 0, triangleAt = 0;
};

// One page of the file, cut into sub pages of a slot each at most.
struct ClusterFilePage {
    std::vector<std::uint32_t> subWords;  // the words of each sub page
    std::vector<std::uint32_t> records;   // of the page's clusters, in the order of the file
    std::vector<std::uint32_t> groups;    // the groups whose clusters to replace are here
};

struct ClusterTables {
    // header, parts, levels, roots, cluster records (sorted by level; their vertex and triangle words are zero until a
    // page is placed) and groups. The offsets in the header count from the tables' start.
    std::vector<std::uint32_t> words;
    std::vector<ClusterPart> parts;
    std::uint32_t clusters = 0, levels = 0, stride = 4, attributes = 0;
    std::uint32_t joints = 0;         // of a skinned model's file, all its skins one after the other (0: not skinned)
    std::uint32_t residentPages = 0;  // the first pages of the file, which hold every root
    std::uint64_t sourceTriangles = 0;
    Vec3 boundsMin, boundsMax;
    std::vector<ClusterPlace> places;       // one per record
    std::vector<std::uint32_t> recordPage;  // the file page of each record
    std::vector<std::uint32_t> recordId;    // the file's cluster of each record
    std::vector<ClusterFilePage> pages;
    std::vector<std::uint32_t> groupPage;           // the file page of the clusters each group replaces
    std::vector<std::uint32_t> groupOrder;          // coarse first
    std::vector<std::uint32_t> parentsAt, parents;  // the groups that replace the clusters each group made (CSR)
    std::shared_ptr<const clusters::FileInfo> info;
    std::string file;            // what info was read from
    std::int64_t fileTime = -1;  // its time before it was read (-1: it was not there)
    std::string why, fix;        // why the model has none; both empty when it has

    std::size_t table_slots() const { return (words.size() + kClusterSlotWords - 1) / kClusterSlotWords; }
    std::size_t page_slots(std::uint32_t page) const { return pages[page].subWords.size(); }
};

// Reads the header and the tables of the cluster file of `model` (a project path): the package's `<model>.fclu` in an
// exported game, else the project's cache when it holds the model as it is now. ClusterTables::file is the one it went
// to, also when it could not be used (empty when none could be made). Not for the main thread.
ClusterTables load_cluster_tables(const std::string& model, const ImportLimits& limits);

// The words of the sub pages of one page of the file, read and checked against its hash. Empty, with `why`, when it
// cannot. Not for the main thread.
std::vector<std::vector<std::uint32_t>> load_cluster_page(const ClusterTables& tables, std::uint32_t page,
                                                          std::string& why);

// Which groups can be replaced by their finer clusters with these pages resident (one byte a file page): the page that
// holds those clusters is resident and every group that replaces one of the group's own clusters can be too. So the groups
// that can are closed upwards, as the groups whose error is too large are, and a cut over both has no open edge.
void usable_groups(const ClusterTables& tables, const std::vector<std::uint8_t>& resident,
                   std::vector<std::uint8_t>& usable);

// Writes `usable` into the group records and the smallest errors of the levels of `words` (the tables' words, or a copy
// of them). Appends the word offsets it changed to `changed`.
void apply_usable(const ClusterTables& tables, const std::vector<std::uint8_t>& usable,
                  std::vector<std::uint32_t>& words, std::vector<std::uint32_t>& changed);

}  // namespace fa::render
