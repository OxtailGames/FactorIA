// The .fclu writer and reader (mesh_cluster_file.h). Little-endian, as every platform the engine runs on.

#include "fa/core/features.h"
#include "fa/scene/mesh_cluster_file.h"

#include <meshoptimizer.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>
#include <string_view>
#include <utility>

#include "fa/core/jobs.h"

namespace fa::clusters {
namespace {

// How much of a material's name the file keeps: 255 bytes at most, never half a UTF-8 character.
std::size_t name_bytes(std::string_view name) {
    if (name.size() <= 255) return name.size();
    std::size_t n = 255;
    while (n > 0 && (std::uint8_t(name[n]) & 0xC0) == 0x80) --n;
    return n;
}

constexpr std::uint32_t kFileMagic = 0x554C4346u;  // "FCLU"
constexpr std::uint32_t kPageMagic = 0x47504346u;  // "FCPG"
constexpr std::size_t kPageHeader = 16;
constexpr std::size_t kBlockHeader = 36;
constexpr std::size_t kPartBytes = 16, kGroupBytes = 24, kClusterBytes = 44, kPageEntryBytes = 24;
constexpr std::size_t kOpenPages = 4;  // pages the packer still looks into
// A skinned file's tables end with the joint count and one list of joints per cluster.
constexpr std::size_t kBoneBytes = 4 + std::size_t(kMaxClusterBones) * 2;
static_assert(kBoneBytes % 4 == 0);

ClusterBones bones_of(const Built& b, const Cluster& c) {
    std::vector<std::uint16_t> used;
    for (std::size_t i = 0; i < c.vertexCount; ++i) {
        const Vertex& v = b.vertices[b.vertex_of(c, i)];
        bool moved = false;
        for (std::size_t k = 0; k < 4; ++k)
            if (v.weights[k] != 0) {
                used.push_back(v.joints[k]);
                moved = true;
            }
        if (!moved) used.push_back(kNoJoint);
    }
    std::sort(used.begin(), used.end());
    used.erase(std::unique(used.begin(), used.end()), used.end());
    ClusterBones out;
    if (used.size() > kMaxClusterBones) {
        out.count = kWholeMeshBound;
        return out;
    }
    out.count = std::uint16_t(used.size());
    std::copy(used.begin(), used.end(), out.bones.begin());
    return out;
}

}  // namespace

std::uint64_t cluster_file_hash(std::span<const std::uint8_t> bytes) {
    const std::uint8_t* data = bytes.data();
    const std::size_t size = bytes.size();
    std::uint64_t h = 0x9E3779B97F4A7C15ull ^ size;
    auto mix = [&](std::uint64_t word) {
        h ^= word;
        h = (h << 29 | h >> 35) * 0xBF58476D1CE4E5B9ull;
    };
    std::size_t i = 0;
    for (; i + 8 <= size; i += 8) {
        std::uint64_t word = 0;
        std::memcpy(&word, data + i, 8);
        mix(word);
    }
    if (i < size) {
        std::uint64_t word = 0;
        std::memcpy(&word, data + i, size - i);
        mix(word);
    }
    return h ^ (h >> 32);
}

namespace {

struct Writer {
    std::vector<std::uint8_t> bytes;
    template <class T>
    void put(T value) {
        const std::size_t at = bytes.size();
        bytes.resize(at + sizeof(T));
        std::memcpy(bytes.data() + at, &value, sizeof(T));
    }
    void put_vec(Vec3 v) {
        put(v.x);
        put(v.y);
        put(v.z);
    }
    void put_bytes(const void* data, std::size_t size) {
        const std::size_t at = bytes.size();
        bytes.resize(at + size);
        if (size > 0) std::memcpy(bytes.data() + at, data, size);
    }
    void align(std::size_t to) { bytes.resize((bytes.size() + to - 1) / to * to, 0); }
};

// Reads in order from a block whose size was checked first; past the end it gives zeros and remembers.
struct Cursor {
    std::span<const std::uint8_t> bytes;
    std::size_t at = 0;
    bool over = false;
    template <class T>
    T get() {
        T value{};
        if (bytes.size() - at < sizeof(T)) {
            over = true;
            at = bytes.size();
            return value;
        }
        std::memcpy(&value, bytes.data() + at, sizeof(T));
        at += sizeof(T);
        return value;
    }
    Vec3 get_vec() {
        const float x = get<float>(), y = get<float>(), z = get<float>();
        return {x, y, z};
    }
};

std::size_t stride_of(std::uint32_t attributes) {
    std::size_t words = 4;  // position and normal
    for (const std::uint32_t bit : {kHasTangents, kHasUv0, kHasUv1, kHasColors, kHasColors1})
        if (attributes & bit) ++words;
    if (attributes & kHasSkin) words += 4;  // four joints and four weights, 16 bits each
    return words * 4;
}

// The texture coordinates of a cluster: a base and 16-bit offsets, shifted when the cluster spans more than that.
struct UvRange {
    std::array<std::int32_t, 2> base{};
    std::uint8_t shift = 0;
};

UvRange uv_range(const Built& b, const Cluster& c, bool second) {
    UvRange range;
    std::array<std::int32_t, 2> high{};
    for (std::size_t i = 0; i < c.vertexCount; ++i) {
        const Vertex& v = b.vertices[b.vertex_of(c, i)];
        const auto& uv = second ? v.uv1 : v.uv0;
        for (std::size_t k = 0; k < 2; ++k) {
            range.base[k] = i == 0 ? uv[k] : std::min(range.base[k], uv[k]);
            high[k] = i == 0 ? uv[k] : std::max(high[k], uv[k]);
        }
    }
    const std::int64_t wide = std::max(std::int64_t(high[0]) - range.base[0], std::int64_t(high[1]) - range.base[1]);
    while ((wide >> range.shift) > 65535) ++range.shift;
    return range;
}

std::uint32_t uv_offset(const std::array<std::int32_t, 2>& uv, const UvRange& range) {
    std::uint32_t out = 0;
    for (std::size_t k = 0; k < 2; ++k) {
        std::int64_t d = std::int64_t(uv[k]) - range.base[k];
        if (range.shift > 0) d = (d + (std::int64_t(1) << (range.shift - 1))) >> range.shift;
        out |= std::uint32_t(std::clamp<std::int64_t>(d, 0, 65535)) << (16 * k);
    }
    return out;
}

// One cluster's block: its header and its two compressed streams.
std::vector<std::uint8_t> encode_cluster(const Built& b, std::uint32_t id) {
    const Cluster& c = b.clusters[id];
    const std::size_t stride = stride_of(b.attributes);
    const UvRange uv0 = (b.attributes & kHasUv0) ? uv_range(b, c, false) : UvRange{};
    const UvRange uv1 = (b.attributes & kHasUv1) ? uv_range(b, c, true) : UvRange{};
    std::vector<std::uint32_t> words;
    words.reserve(std::size_t(c.vertexCount) * stride / 4);
    for (std::size_t i = 0; i < c.vertexCount; ++i) {
        const Vertex& v = b.vertices[b.vertex_of(c, i)];
        for (const std::int32_t q : v.position) words.push_back(std::uint32_t(q));
        words.push_back(std::uint32_t(std::uint16_t(v.normal[0])) | std::uint32_t(std::uint16_t(v.normal[1])) << 16);
        if (b.attributes & kHasTangents) words.push_back(std::uint32_t(std::uint16_t(v.tangent)));
        if (b.attributes & kHasUv0) words.push_back(uv_offset(v.uv0, uv0));
        if (b.attributes & kHasUv1) words.push_back(uv_offset(v.uv1, uv1));
        if (b.attributes & kHasColors) words.push_back(v.color);
        if (b.attributes & kHasColors1) words.push_back(v.color1);
        if (b.attributes & kHasSkin)
            for (const auto* four : {&v.joints, &v.weights})
                for (std::size_t k = 0; k < 4; k += 2)
                    words.push_back(std::uint32_t((*four)[k]) | std::uint32_t((*four)[k + 1]) << 16);
    }
    std::vector<std::uint8_t> vertices(meshopt_encodeVertexBufferBound(c.vertexCount, stride));
    vertices.resize(
        meshopt_encodeVertexBufferLevel(vertices.data(), vertices.size(), words.data(), c.vertexCount, stride, 2, 1));
    std::vector<std::uint8_t> triangles(meshopt_encodeMeshletBound(kMaxClusterVertices, kMaxClusterTriangles));
    triangles.resize(meshopt_encodeMeshlet(triangles.data(), triangles.size(), nullptr, 0,
                                           b.triangles.data() + std::size_t(c.firstTriangle) * 3, c.triangleCount));
    Writer w;
    w.put(id);
    w.put(std::uint16_t(c.vertexCount));
    w.put(std::uint16_t(c.triangleCount));
    for (const std::int32_t v : uv0.base) w.put(v);
    for (const std::int32_t v : uv1.base) w.put(v);
    w.put(uv0.shift);
    w.put(uv1.shift);
    w.put(std::uint16_t(0));
    w.put(std::uint32_t(vertices.size()));
    w.put(std::uint32_t(triangles.size()));
    w.put_bytes(vertices.data(), vertices.size());
    w.put_bytes(triangles.data(), triangles.size());
    w.align(4);
    return std::move(w.bytes);
}

// 10 bits per axis of a point within the bounds, interleaved: neighbours in space are close in this order.
std::uint32_t morton(Vec3 p, Vec3 lo, Vec3 hi) {
    std::uint32_t code = 0;
    for (int axis = 0; axis < 3; ++axis) {
        const float size = hi[axis] - lo[axis];
        const float t = size > 0 ? std::clamp((p[axis] - lo[axis]) / size, 0.0f, 1.0f) : 0.0f;
        std::uint32_t v = std::uint32_t(t * 1023.0f);
        v = (v | v << 16) & 0x030000FFu;
        v = (v | v << 8) & 0x0300F00Fu;
        v = (v | v << 4) & 0x030C30C3u;
        v = (v | v << 2) & 0x09249249u;
        code |= v << axis;
    }
    return code;
}

// Clusters that must be in one page: those one group replaces. The roots that one group made stay together too, but may
// be split.
struct Unit {
    std::uint32_t level = 0;  // coarser first
    std::uint32_t place = 0;  // morton code
    std::int64_t group = 0;
    std::vector<std::uint32_t> clusters;
};

std::vector<Unit> units_of(const Built& b) {
    std::vector<std::vector<std::uint32_t>> children(b.groups.size()), roots(b.groups.size() + 1);
    for (std::size_t i = 0; i < b.clusters.size(); ++i) {
        const Cluster& c = b.clusters[i];
        if (c.parent >= 0)
            children[std::size_t(c.parent)].push_back(std::uint32_t(i));
        else
            roots[c.group < 0 ? b.groups.size() : std::size_t(c.group)].push_back(std::uint32_t(i));
    }
    std::vector<Unit> units;
    for (std::size_t g = 0; g < children.size(); ++g)
        if (!children[g].empty())
            units.push_back({b.groups[g].level, morton(b.groups[g].sphere.center, b.boundsMin, b.boundsMax),
                             std::int64_t(g), std::move(children[g])});
    for (std::size_t g = 0; g < roots.size(); ++g) {
        for (std::size_t first = 0; first < roots[g].size(); first += kGroupClusters) {
            const std::size_t end = std::min(first + kGroupClusters, roots[g].size());
            Unit unit;
            unit.level = b.levels + 1;
            unit.place = morton(b.clusters[roots[g][first]].bounds.center, b.boundsMin, b.boundsMax);
            unit.group = std::int64_t(b.groups.size() + roots[g][first]);
            unit.clusters.assign(roots[g].begin() + std::ptrdiff_t(first), roots[g].begin() + std::ptrdiff_t(end));
            units.push_back(std::move(unit));
        }
    }
    std::sort(units.begin(), units.end(), [](const Unit& l, const Unit& r) {
        if (l.level != r.level) return l.level > r.level;
        if (l.place != r.place) return l.place < r.place;
        return l.group < r.group;
    });
    return units;
}

void sort_unique(std::vector<std::uint32_t>& v) {
    std::sort(v.begin(), v.end());
    v.erase(std::unique(v.begin(), v.end()), v.end());
}

Error damaged(std::string_view name, std::string_view what) {
    return {std::format("{} is damaged: {}", name, what),
            "Delete it: the engine builds it again from the model (export the project again for a packaged game)."};
}

}  // namespace

Result<std::vector<std::uint8_t>> write_cluster_file(const Built& b, const Key& key) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    if (b.clusters.empty()) return Error{"there is no cluster to write", "Build the hierarchy first."};
    std::vector<std::vector<std::uint8_t>> blocks(b.clusters.size());
    if (auto done = jobs::parallel_for("clusters.encode", blocks.size(), 64,
                                       [&](const jobs::Chunk& chunk) {
                                           for (std::size_t i = chunk.begin; i < chunk.end; ++i)
                                               blocks[i] = encode_cluster(b, std::uint32_t(i));
                                       });
        !done)
        return done.error();

    // Which page each cluster goes into.
    struct Page {
        std::vector<std::uint32_t> clusters;
        std::size_t bytes = kPageHeader;
    };
    std::vector<Page> pages;
    std::vector<ClusterSlot> slots(b.clusters.size());
    std::uint32_t residentPages = 0;
    for (const Unit& unit : units_of(b)) {
        std::size_t need = 0;
        for (const std::uint32_t id : unit.clusters) need += blocks[id].size() + 4;
        if (need + kPageHeader > kPageBytes)
            return Error{std::format("a group of {} clusters does not fit in a page", unit.clusters.size()),
                         "This is a bug of the cluster builder: report it with the model."};
        std::size_t p = pages.size() > kOpenPages ? pages.size() - kOpenPages : 0;
        while (p < pages.size() && pages[p].bytes + need > kPageBytes) ++p;
        if (p == pages.size()) pages.emplace_back();
        for (const std::uint32_t id : unit.clusters) {
            slots[id] = {std::uint32_t(p), std::uint16_t(pages[p].clusters.size())};
            pages[p].clusters.push_back(id);
        }
        pages[p].bytes += need;
        if (unit.level == b.levels + 1) residentPages = std::max(residentPages, std::uint32_t(p) + 1);
    }

    // The pages' bytes.
    std::vector<std::vector<std::uint8_t>> data(pages.size());
    for (std::size_t p = 0; p < pages.size(); ++p) {
        Writer w;
        w.put(kPageMagic);
        w.put(std::uint32_t(p));
        w.put(std::uint32_t(pages[p].clusters.size()));
        w.put(std::uint32_t(pages[p].bytes));
        std::size_t at = kPageHeader + pages[p].clusters.size() * 4;
        for (const std::uint32_t id : pages[p].clusters) {
            w.put(std::uint32_t(at));
            at += blocks[id].size();
        }
        for (const std::uint32_t id : pages[p].clusters) w.put_bytes(blocks[id].data(), blocks[id].size());
        data[p] = std::move(w.bytes);
    }

    // The pages each page's clusters are replaced by, and replace.
    std::vector<std::vector<std::uint32_t>> made(b.groups.size()), consumed(b.groups.size());
    for (std::size_t i = 0; i < b.clusters.size(); ++i) {
        if (b.clusters[i].group >= 0) made[std::size_t(b.clusters[i].group)].push_back(slots[i].page);
        if (b.clusters[i].parent >= 0) consumed[std::size_t(b.clusters[i].parent)].push_back(slots[i].page);
    }
    for (auto& v : made) sort_unique(v);
    for (auto& v : consumed) sort_unique(v);
    std::vector<std::vector<std::uint32_t>> parents(pages.size()), children(pages.size());
    for (std::size_t i = 0; i < b.clusters.size(); ++i) {
        const Cluster& c = b.clusters[i];
        const std::uint32_t p = slots[i].page;
        if (c.parent >= 0)
            for (const std::uint32_t q : made[std::size_t(c.parent)])
                if (q != p) parents[p].push_back(q);
        if (c.group >= 0)
            for (const std::uint32_t q : consumed[std::size_t(c.group)])
                if (q != p) children[p].push_back(q);
    }
    std::size_t links = 0;
    for (std::size_t p = 0; p < pages.size(); ++p) {
        sort_unique(parents[p]);
        sort_unique(children[p]);
        links += parents[p].size() + children[p].size();
    }

    Writer tables;
    std::size_t nameBytes = 0;
    for (const SourcePart& part : b.parts) {
        tables.put(part.material);
        tables.put(std::uint32_t((part.doubleSided ? 1u : 0u) | (part.alphaClip ? 2u : 0u)));
        tables.put(std::uint32_t(part.indexCount / 3));
        const std::size_t length = name_bytes(part.name);
        tables.put(std::uint32_t(length));
        nameBytes += length;
    }
    for (const SourcePart& part : b.parts) tables.put_bytes(part.name.data(), name_bytes(part.name));
    tables.align(4);
    for (const Group& g : b.groups) {
        tables.put_vec(g.sphere.center);
        tables.put(g.sphere.radius);
        tables.put(g.error);
        tables.put(g.level);
    }
    for (std::size_t i = 0; i < b.clusters.size(); ++i) {
        const Cluster& c = b.clusters[i];
        tables.put(c.part);
        tables.put(c.group);
        tables.put(c.parent);
        tables.put(slots[i].page);
        tables.put(slots[i].index);
        tables.put(std::uint16_t(c.triangleCount));
        tables.put(std::uint16_t(c.vertexCount));
        for (const std::int8_t v : c.coneAxis) tables.put(v);
        tables.put(c.coneCutoff);
        tables.put(c.wind);  // was padding, written as 0: a file without the wind stream has these bytes
        tables.put(std::uint8_t(0));
        tables.put_vec(c.bounds.center);
        tables.put(c.bounds.radius);
    }
    for (std::size_t p = 0; p < pages.size(); ++p) {
        tables.put(std::uint32_t(data[p].size()));
        tables.put(std::uint32_t(pages[p].clusters.size()));
        tables.put(std::uint32_t(parents[p].size()));
        tables.put(std::uint32_t(children[p].size()));
        tables.put(cluster_file_hash(data[p]));
    }
    for (std::size_t p = 0; p < pages.size(); ++p) {
        for (const std::uint32_t q : parents[p]) tables.put(q);
        for (const std::uint32_t q : children[p]) tables.put(q);
    }
    if (b.attributes & kHasSkin) {
        tables.put(b.joints);
        for (const Cluster& c : b.clusters) {
            const ClusterBones bones = bones_of(b, c);
            tables.put(bones.count);
            for (const std::uint16_t joint : bones.bones) tables.put(joint);
            tables.put(std::uint16_t(0));
        }
    }
    if (tables.bytes.size() > kMaxTableBytes)
        return Error{"the mesh's cluster tables are too large", "Split the model into smaller ones."};

    Writer out;
    out.put(kFileMagic);
    out.put(kFileVersion);
    out.put(std::uint32_t(kHeaderBytes + tables.bytes.size()));
    out.put(kPageBytes);
    out.put(b.attributes);
    out.put(std::uint32_t(b.parts.size()));
    out.put(std::uint32_t(b.groups.size()));
    out.put(std::uint32_t(b.clusters.size()));
    out.put(std::uint32_t(pages.size()));
    out.put(residentPages);
    out.put(b.levels);
    out.put(std::uint32_t(links));
    out.put(std::uint64_t(b.sourceTriangles));
    out.put(std::uint64_t(b.coarsestTriangles));
    out.put_vec(b.grid.origin);
    out.put(b.grid.step);
    out.put(b.grid.uvStep);
    out.put_vec(b.boundsMin);
    out.put_vec(b.boundsMax);
    out.put(std::uint32_t(nameBytes));
    out.put_bytes(key.data(), key.size());
    out.put(cluster_file_hash(tables.bytes));
    out.put(cluster_file_hash(out.bytes));
    out.put_bytes(tables.bytes.data(), tables.bytes.size());
    out.align(16);
    const std::size_t first = out.bytes.size();
    for (std::size_t p = 0; p < pages.size(); ++p) {
        out.bytes.resize(first + p * kPageBytes, 0);
        out.put_bytes(data[p].data(), data[p].size());
    }
    return std::move(out.bytes);
}

std::vector<std::uint32_t> cut_at(const FileInfo& info, float error) {
    std::vector<std::uint32_t> out;
    for (std::size_t i = 0; i < info.clusters.size(); ++i) {
        const Cluster& c = info.clusters[i];
        const float own = c.group >= 0 ? info.groups[std::size_t(c.group)].error : 0.0f;
        if (own <= error && (c.parent < 0 || info.groups[std::size_t(c.parent)].error > error))
            out.push_back(std::uint32_t(i));
    }
    return out;
}

Result<FileInfo> read_cluster_info(const Reader& read, std::uint64_t fileBytes, std::string_view name) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    if (fileBytes < kHeaderBytes) return damaged(name, std::format("{} bytes are less than a header", fileBytes));
    auto head = read(0, kHeaderBytes);
    if (!head) return head.error();
    if (head->size() != kHeaderBytes) return damaged(name, "the header cannot be read");
    Cursor h{*head};
    if (h.get<std::uint32_t>() != kFileMagic)
        return Error{std::format("{} is not a mesh cluster file", name), "A .fclu file starts with \"FCLU\"."};
    const std::uint32_t version = h.get<std::uint32_t>();
    if (version != kFileVersion)
        return Error{std::format("{} is version {} of the mesh cluster file, not {}", name, version, kFileVersion),
                     "Delete it, or export the project again with this engine."};
    const std::uint32_t headerBytes = h.get<std::uint32_t>(), pageBytes = h.get<std::uint32_t>();
    FileInfo info;
    info.attributes = h.get<std::uint32_t>();
    const std::uint32_t parts = h.get<std::uint32_t>(), groups = h.get<std::uint32_t>();
    const std::uint32_t clusters = h.get<std::uint32_t>(), pages = h.get<std::uint32_t>();
    info.residentPages = h.get<std::uint32_t>();
    info.levels = h.get<std::uint32_t>();
    const std::uint32_t links = h.get<std::uint32_t>();
    info.sourceTriangles = h.get<std::uint64_t>();
    info.coarsestTriangles = h.get<std::uint64_t>();
    info.grid.origin = h.get_vec();
    info.grid.step = h.get<float>();
    info.grid.uvStep = h.get<float>();
    info.boundsMin = h.get_vec();
    info.boundsMax = h.get_vec();
    const std::uint32_t nameBytes = h.get<std::uint32_t>();
    for (std::uint8_t& k : info.key) k = h.get<std::uint8_t>();
    const std::uint64_t tablesHash = h.get<std::uint64_t>();
    const std::size_t hashed = h.at;
    if (h.get<std::uint64_t>() != cluster_file_hash(std::span(*head).first(hashed)))
        return damaged(name, "the header's hash differs");
    if (pageBytes != kPageBytes || (info.attributes & ~kAttributeMask) != 0)
        return damaged(name, "the header has a page size or attributes this engine does not know");

    // Every count is bounded by the file before anything is made of it.
    const bool skinned = (info.attributes & kHasSkin) != 0;
    const std::uint64_t tableBytes = std::uint64_t(parts) * kPartBytes + (std::uint64_t(nameBytes) + 3) / 4 * 4 +
                                     std::uint64_t(groups) * kGroupBytes + std::uint64_t(clusters) * kClusterBytes +
                                     std::uint64_t(pages) * kPageEntryBytes + std::uint64_t(links) * 4 +
                                     (skinned ? 4 + std::uint64_t(clusters) * kBoneBytes : 0);
    if (parts == 0 || clusters == 0 || pages == 0 || info.residentPages == 0 || info.residentPages > pages ||
        info.levels == 0 || pages > clusters || tableBytes > kMaxTableBytes ||
        std::uint64_t(headerBytes) != kHeaderBytes + tableBytes || headerBytes > fileBytes)
        return damaged(name, "the header's counts do not agree with each other or with the file's size");
    info.pagesOffset = (std::uint64_t(headerBytes) + 15) / 16 * 16;
    auto bytes = read(kHeaderBytes, tableBytes);
    if (!bytes) return bytes.error();
    if (bytes->size() != tableBytes) return damaged(name, "the tables cannot be read");
    if (cluster_file_hash(*bytes) != tablesHash) return damaged(name, "the tables' hash differs");

    Cursor t{*bytes};
    auto finite = [](Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); };
    auto not_negative = [](float v) { return std::isfinite(v) && v >= 0; };
    if (!finite(info.grid.origin) || !not_negative(info.grid.step) || !not_negative(info.grid.uvStep) ||
        !finite(info.boundsMin) || !finite(info.boundsMax))
        return damaged(name, "the grid or the bounds are not numbers");
    info.parts.resize(parts);
    std::vector<std::uint32_t> lengths(parts);
    std::uint64_t named = 0;
    for (std::uint32_t i = 0; i < parts; ++i) {
        SourcePart& part = info.parts[i];
        part.material = t.get<std::int32_t>();
        const std::uint32_t flags = t.get<std::uint32_t>(), triangles = t.get<std::uint32_t>();
        part.doubleSided = (flags & 1u) != 0;
        part.alphaClip = (flags & 2u) != 0;
        if (triangles > kMaxSourceTriangles) return damaged(name, "a part has too many triangles");
        part.indexCount = triangles * 3;
        lengths[i] = t.get<std::uint32_t>();
        named += lengths[i];
    }
    if (named != nameBytes) return damaged(name, "the part names do not add up");
    for (std::uint32_t i = 0; i < parts; ++i) {
        info.parts[i].name.assign(reinterpret_cast<const char*>(bytes->data()) + t.at, lengths[i]);
        t.at += lengths[i];
    }
    t.at = (t.at + 3) / 4 * 4;
    info.groups.resize(groups);
    for (Group& g : info.groups) {
        g.sphere.center = t.get_vec();
        g.sphere.radius = t.get<float>();
        g.error = t.get<float>();
        g.level = t.get<std::uint32_t>();
        if (!finite(g.sphere.center) || !not_negative(g.sphere.radius) || !not_negative(g.error) || g.level == 0 ||
            g.level >= info.levels)
            return damaged(name, "a group has a sphere, an error or a level out of range");
    }
    info.clusters.resize(clusters);
    info.slots.resize(clusters);
    std::vector<std::uint32_t> perPage(pages, 0);
    for (std::uint32_t i = 0; i < clusters; ++i) {
        Cluster& c = info.clusters[i];
        c.part = t.get<std::uint32_t>();
        c.group = t.get<std::int32_t>();
        c.parent = t.get<std::int32_t>();
        info.slots[i].page = t.get<std::uint32_t>();
        info.slots[i].index = t.get<std::uint16_t>();
        c.triangleCount = t.get<std::uint16_t>();
        c.vertexCount = t.get<std::uint16_t>();
        for (std::int8_t& v : c.coneAxis) v = t.get<std::int8_t>();
        c.coneCutoff = t.get<std::int8_t>();
        c.wind = t.get<std::uint8_t>();
        (void)t.get<std::uint8_t>();
        c.bounds.center = t.get_vec();
        c.bounds.radius = t.get<float>();
        const auto in_groups = [&](std::int32_t g) { return g == -1 || (g >= 0 && std::uint32_t(g) < groups); };
        if (c.part >= parts || !in_groups(c.group) || !in_groups(c.parent) || info.slots[i].page >= pages ||
            c.triangleCount == 0 || c.triangleCount > kMaxClusterTriangles || c.vertexCount < 3 ||
            c.vertexCount > kMaxClusterVertices || !finite(c.bounds.center) || !not_negative(c.bounds.radius))
            return damaged(name, std::format("cluster {} is out of range", i));
        // A parent is coarser than the group that made the cluster: a walk up the hierarchy ends.
        if (c.group >= 0 && c.parent >= 0 &&
            info.groups[std::size_t(c.parent)].level <= info.groups[std::size_t(c.group)].level)
            return damaged(name, std::format("cluster {} is replaced by a finer group", i));
        ++perPage[info.slots[i].page];
    }
    info.pages.resize(pages);
    std::vector<std::pair<std::uint32_t, std::uint32_t>> counts(pages);
    std::uint64_t listed = 0;
    for (std::uint32_t p = 0; p < pages; ++p) {
        PageInfo& page = info.pages[p];
        page.bytes = t.get<std::uint32_t>();
        page.clusters = t.get<std::uint32_t>();
        counts[p].first = t.get<std::uint32_t>();
        counts[p].second = t.get<std::uint32_t>();
        page.hash = t.get<std::uint64_t>();
        listed += std::uint64_t(counts[p].first) + counts[p].second;
        if (page.bytes < kPageHeader || page.bytes > kPageBytes || page.clusters != perPage[p] || page.clusters == 0 ||
            page.clusters > (page.bytes - kPageHeader) / (kBlockHeader + 4))
            return damaged(name, std::format("page {} of the directory is out of range", p));
    }
    if (listed != links) return damaged(name, "the page links do not add up");
    for (std::uint32_t p = 0; p < pages; ++p) {
        for (auto [list, count] : {std::pair{&info.pages[p].parents, counts[p].first},
                                   std::pair{&info.pages[p].children, counts[p].second}}) {
            list->resize(count);
            for (std::uint32_t& q : *list) {
                q = t.get<std::uint32_t>();
                if (q >= pages) return damaged(name, "a page link is past the last page");
            }
        }
    }
    if (skinned) {
        info.joints = t.get<std::uint32_t>();
        if (info.joints == 0 || info.joints > kMaxMeshJoints)
            return damaged(name, std::format("its skin has {} joints, not 1 to {}", info.joints, kMaxMeshJoints));
        info.bones.resize(clusters);
        for (std::uint32_t i = 0; i < clusters; ++i) {
            ClusterBones& b = info.bones[i];
            b.count = t.get<std::uint16_t>();
            for (std::uint16_t& joint : b.bones) joint = t.get<std::uint16_t>();
            (void)t.get<std::uint16_t>();
            bool sound = b.count == kWholeMeshBound || (b.count > 0 && b.count <= kMaxClusterBones);
            for (std::size_t k = 0; sound && b.count != kWholeMeshBound && k < b.count; ++k)
                sound = b.bones[k] == kNoJoint || b.bones[k] < info.joints;
            if (!sound) return damaged(name, std::format("the joints of cluster {} are out of range", i));
        }
    }
    if (t.over || t.at != bytes->size()) return damaged(name, "the tables end in the wrong place");
    // Every slot of a page is taken by one cluster.
    std::vector<std::vector<bool>> taken(pages);
    for (std::uint32_t p = 0; p < pages; ++p) taken[p].resize(info.pages[p].clusters);
    for (std::uint32_t i = 0; i < clusters; ++i) {
        const ClusterSlot& s = info.slots[i];
        if (s.index >= taken[s.page].size() || taken[s.page][s.index])
            return damaged(name, "two clusters have the same place in a page");
        taken[s.page][s.index] = true;
    }
    info.fileBytes = info.pagesOffset + std::uint64_t(pages - 1) * kPageBytes + info.pages.back().bytes;
    if (info.fileBytes != fileBytes)
        return damaged(name, std::format("it has {} bytes, not the {} of its directory", fileBytes, info.fileBytes));
    return info;
}

Result<std::vector<std::uint8_t>> read_cluster_page(const Reader& read, const FileInfo& info, std::uint32_t page,
                                                    std::string_view name) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    if (page >= info.pages.size())
        return Error{std::format("{} has {} pages, not a page {}", name, info.pages.size(), page),
                     "Take the page from FileInfo::slots."};
    const PageInfo& entry = info.pages[page];
    auto bytes = read(info.pagesOffset + std::uint64_t(page) * kPageBytes, entry.bytes);
    if (!bytes) return bytes.error();
    if (bytes->size() != entry.bytes) return damaged(name, std::format("page {} is cut short", page));
    if (cluster_file_hash(*bytes) != entry.hash) return damaged(name, std::format("the hash of page {} differs", page));
    Cursor c{*bytes};
    if (c.get<std::uint32_t>() != kPageMagic || c.get<std::uint32_t>() != page ||
        c.get<std::uint32_t>() != entry.clusters || c.get<std::uint32_t>() != entry.bytes)
        return damaged(name, std::format("page {} does not start as the directory says", page));
    return std::move(*bytes);
}

Result<PackedCluster> unpack_cluster(const FileInfo& info, std::span<const std::uint8_t> page, std::uint32_t cluster) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    // Made only on failure: a page's clusters are decoded one after another.
    auto bad = [&] { return damaged("a cluster page", std::format("cluster {} cannot be decoded", cluster)); };
    if (cluster >= info.clusters.size() || cluster >= info.slots.size()) return bad();
    const Cluster& c = info.clusters[cluster];
    const ClusterSlot& slot = info.slots[cluster];
    Cursor table{page};
    table.at = std::min(page.size(), kPageHeader + std::size_t(slot.index) * 4);
    const std::uint32_t offset = table.get<std::uint32_t>();
    if (table.over || offset > page.size() || page.size() - offset < kBlockHeader) return bad();
    Cursor h{page.subspan(offset)};
    const std::uint32_t id = h.get<std::uint32_t>();
    const std::uint32_t vertexCount = h.get<std::uint16_t>(), triangleCount = h.get<std::uint16_t>();
    UvRange uv0, uv1;
    for (std::int32_t& v : uv0.base) v = h.get<std::int32_t>();
    for (std::int32_t& v : uv1.base) v = h.get<std::int32_t>();
    uv0.shift = h.get<std::uint8_t>();
    uv1.shift = h.get<std::uint8_t>();
    (void)h.get<std::uint16_t>();
    const std::uint32_t vertexBytes = h.get<std::uint32_t>(), triangleBytes = h.get<std::uint32_t>();
    if (id != cluster || vertexCount != c.vertexCount || triangleCount != c.triangleCount || vertexCount < 3 ||
        vertexCount > kMaxClusterVertices || triangleCount == 0 || triangleCount > kMaxClusterTriangles ||
        uv0.shift > 16 || uv1.shift > 16 || std::uint64_t(vertexBytes) + triangleBytes > h.bytes.size() - kBlockHeader)
        return bad();
    const std::size_t stride = stride_of(info.attributes);
    std::vector<std::uint32_t> words(std::size_t(vertexCount) * stride / 4);
    const std::uint8_t* vertexData = h.bytes.data() + kBlockHeader;
    if (meshopt_decodeVertexBuffer(words.data(), vertexCount, stride, vertexData, vertexBytes) != 0) return bad();
    // The triangle decoder writes whole words.
    std::array<std::uint32_t, (kMaxClusterTriangles * 3 + 3) / 4> packed{};
    if (meshopt_decodeMeshlet(static_cast<unsigned int*>(nullptr), 0, 4, packed.data(), triangleCount, 3,
                              vertexData + vertexBytes, triangleBytes) != 0)
        return bad();
    PackedCluster out;
    out.triangles.resize(std::size_t(triangleCount) * 3);
    std::memcpy(out.triangles.data(), packed.data(), out.triangles.size());
    for (const std::uint8_t i : out.triangles)
        if (i >= vertexCount) return bad();
    out.vertices.resize(vertexCount);
    const std::uint32_t* w = words.data();
    for (Vertex& v : out.vertices) {
        for (std::int32_t& q : v.position) q = std::int32_t(*w++ & 0x00FFFFFFu);
        const std::uint32_t n = *w++;
        v.normal = {std::int16_t(std::uint16_t(n)), std::int16_t(std::uint16_t(n >> 16))};
        if (info.attributes & kHasTangents) v.tangent = std::int16_t(std::uint16_t(*w++));
        auto uv = [&](const UvRange& range) {
            const std::uint32_t o = *w++;
            std::array<std::int32_t, 2> value{};
            for (std::size_t k = 0; k < 2; ++k)
                value[k] = std::int32_t(std::int64_t(range.base[k]) +
                                        (std::int64_t((o >> (16 * k)) & 0xFFFFu) << range.shift));
            return value;
        };
        if (info.attributes & kHasUv0) v.uv0 = uv(uv0);
        if (info.attributes & kHasUv1) v.uv1 = uv(uv1);
        if (info.attributes & kHasColors) v.color = *w++;
        if (info.attributes & kHasColors1) v.color1 = *w++;
        if (info.attributes & kHasSkin) {
            for (auto* four : {&v.joints, &v.weights})
                for (std::size_t k = 0; k < 4; k += 2) {
                    const std::uint32_t two = *w++;
                    (*four)[k] = std::uint16_t(two & 0xFFFFu);
                    (*four)[k + 1] = std::uint16_t(two >> 16);
                }
            for (std::size_t k = 0; k < 4; ++k)
                if (v.weights[k] != 0 && v.joints[k] >= info.joints) return bad();
        }
        v.part = c.part;
    }
    return out;
}

Result<DecodedCluster> decode_cluster(const FileInfo& info, std::span<const std::uint8_t> page, std::uint32_t cluster) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    auto packed = unpack_cluster(info, page, cluster);
    if (!packed) return packed.error();
    DecodedCluster out;
    out.part = info.clusters[cluster].part;
    out.triangles = std::move(packed->triangles);
    for (const Vertex& v : packed->vertices) {
        out.positions.push_back(decode_position(info.grid, v.position));
        const Vec3 normal = decode_normal(v.normal);
        out.normals.push_back(normal);
        if (info.attributes & kHasTangents) out.tangents.push_back(decode_tangent(normal, v.tangent));
        const float step = info.grid.uvStep;
        if (info.attributes & kHasUv0) out.uv0.push_back({float(v.uv0[0]) * step, float(v.uv0[1]) * step});
        if (info.attributes & kHasUv1) out.uv1.push_back({float(v.uv1[0]) * step, float(v.uv1[1]) * step});
        if (info.attributes & kHasColors) out.colors.push_back(v.color);
        if (info.attributes & kHasColors1) out.colors1.push_back(v.color1);
        if (info.attributes & kHasSkin) {
            out.joints.push_back(v.joints);
            out.weights.push_back(v.weights);
        }
    }
    return out;
}

}  // namespace fa::clusters
