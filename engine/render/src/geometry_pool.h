// Shared vertex and index buffers for static meshes (M129.1a, docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md): pages
// that hold the geometry of many meshes, so that one bound pair serves all of them. PageRanges is the bookkeeping alone
// (no device, no clock); GeometryPool makes the pages, copies the meshes in and keeps a freed range out of use while a
// frame in flight may still read it. Render thread only.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <deque>
#include <map>
#include <optional>
#include <set>
#include <tuple>
#include <unordered_map>
#include <vector>

#include "gpu/types.h"

namespace fa::gpu {
class CommandList;
class Device;
}  // namespace fa::gpu

namespace fa::render {

// Ranges of elements (vertices, or indices) in pages: the smallest free piece that fits, over every page; what is freed
// joins its free neighbours. A live range never moves.
class PageRanges {
public:
    struct Range {
        std::uint32_t page = 0;
        std::uint32_t offset = 0;
    };

    // A page of `capacity` elements (more than 0), all free. The index of a removed page is used again.
    std::uint32_t add_page(std::uint32_t capacity);
    // Only an empty page; anything else is ignored.
    void remove_page(std::uint32_t page);
    // nullopt: no page has `count` free elements in one piece (add one). `count` 0 is nullopt too.
    std::optional<Range> allocate(std::uint32_t count);
    // Exactly a range allocate() gave, with its count, once.
    void release(Range range, std::uint32_t count);

    bool empty(std::uint32_t page) const;              // a live page with nothing allocated
    std::uint32_t capacity(std::uint32_t page) const;  // 0: no such page
    std::uint32_t page_slots() const { return std::uint32_t(pages_.size()); }
    std::size_t pages() const;
    std::uint64_t used() const { return used_; }          // elements allocated
    std::uint64_t reserved() const { return reserved_; }  // elements of every page
    std::uint32_t largest_free() const;

private:
    struct Page {
        std::uint32_t capacity = 0;  // 0: a free slot
        std::uint32_t used = 0;
        std::map<std::uint32_t, std::uint32_t> free;  // offset -> size
    };
    void add_free(std::uint32_t page, std::uint32_t offset, std::uint32_t size);
    void drop_free(std::uint32_t page, std::uint32_t offset, std::uint32_t size);

    std::vector<Page> pages_;
    std::set<std::tuple<std::uint32_t, std::uint32_t, std::uint32_t>> bySize_;  // size, page, offset
    std::uint64_t used_ = 0;
    std::uint64_t reserved_ = 0;
};

// The elements of the page to add for a mesh of `count` elements of `stride` bytes, when `reservedBytes` are reserved
// already: a page grows with the pool (a thirty-second of it, in steps of 64 KiB, from `minBytes` to 8 MiB), which keeps the
// half-empty last page small beside what is in use. A mesh of more than a quarter of that gets a page of its own size.
std::uint32_t pool_page_capacity(std::uint64_t reservedBytes, std::uint32_t count, std::size_t stride,
                                 std::size_t minBytes);

// The vertex streams a mesh may have beside its vertices (M129.4c1): TEXCOORD_1 (two floats), COLOR_1 (four bytes) and the
// wind weights made of COLOR_1 (two floats). Each kind has pages of its own, with ranges of its own, so a mesh without
// the stream costs nothing there.
enum class PoolStream : std::uint8_t { Uv1, Color1, Wind };
constexpr std::size_t kPoolStreams = 3;
constexpr std::array<std::size_t, kPoolStreams> kPoolStreamStride = {8, 4, 8};

// Copies `bytes` of `data` into `dst` (usage.copyDst) at byte `offset` through a staging buffer, outside a pass;
// `index` when `dst` is an index buffer. False, with nothing recorded, when there is no memory for the staging buffer.
bool stage_copy(gpu::Device& device, gpu::CommandList& list, gpu::Buffer dst, std::size_t offset, const void* data,
                std::size_t bytes, bool index);

class GeometryPool {
public:
    // The data of each PoolStream of a mesh, one element per vertex; null = the mesh has no such stream.
    using Streams = std::array<const void*, kPoolStreams>;
    // One mesh in the pool. Its indices count from its own first vertex: draw it with `vb` bound from
    // baseVertex * stride (or with baseVertex as the draw's base vertex) and its indices from firstIndex of `ib`.
    struct Mesh {
        std::uint32_t id = 0;  // for release(); 0 = none
        gpu::Buffer vb{}, ib{};
        std::uint32_t baseVertex = 0;
        std::uint32_t firstIndex = 0;
        // The page of each stream the mesh has (id 0 = it has none) and its first element in it: bind it from
        // streamBase * kPoolStreamStride.
        std::array<gpu::Buffer, kPoolStreams> stream{};
        std::array<std::uint32_t, kPoolStreams> streamBase{};
    };
    struct Stats {
        std::uint32_t meshes = 0;            // live
        std::uint32_t pages = 0;             // vertex and index pages
        std::uint64_t usedBytes = 0;         // of the live meshes
        std::uint64_t pendingBytes = 0;      // released, still waiting for the frames in flight
        std::uint64_t reservedBytes = 0;     // of every page
        std::uint64_t largestFreeBytes = 0;  // the largest free piece of any page
    };

    GeometryPool(gpu::Device& device, std::size_t vertexStride);
    ~GeometryPool();
    GeometryPool(const GeometryPool&) = delete;
    GeometryPool& operator=(const GeometryPool&) = delete;

    // Puts a mesh in the pool: the data goes to immutable source buffers that the commands of `list` (outside a pass)
    // copy into the pages, so nothing waits for the GPU. nullopt: nothing to add, or a buffer could not be made; the
    // pool is as before (the streams go in with the mesh or nothing does). `frame` is Device::frame_index().
    std::optional<Mesh> add(gpu::CommandList& list, const void* vertices, std::size_t vertexCount,
                            const std::uint32_t* indices, std::size_t indexCount, std::uint64_t frame,
                            const Streams& streams = {});
    // add() in two halves, for a mesh that goes up over several frames: reserve() takes the ranges, with a stream for
    // each bit of `streamMask` (bit = PoolStream); nothing is in them yet, so it is not to be drawn until write() has
    // filled them all. release() gives them back.
    std::optional<Mesh> reserve(std::size_t vertexCount, std::size_t indexCount, std::uint8_t streamMask,
                                std::uint64_t frame);
    // Fills elements [first, first + count) of one buffer of a reserved mesh from `data` (the first of them): `what` is
    // kVertexData, kIndexData or kStreamData + PoolStream. False: not reserved, out of range or no source buffer.
    static constexpr std::size_t kVertexData = 0, kIndexData = 1, kStreamData = 2;
    bool write(gpu::CommandList& list, std::uint32_t id, std::size_t what, std::uint32_t first, const void* data,
               std::uint32_t count);
    // The mesh's ranges are free again once no frame in flight can read them. An id not in the pool is ignored.
    void release(std::uint32_t id, std::uint64_t frame);
    // Frees what has waited long enough, and destroys the pages left empty.
    void collect(std::uint64_t frame);
    Stats stats() const;

private:
    // One of the kinds of page.
    struct Space {
        PageRanges ranges;
        std::vector<gpu::Buffer> buffers;  // by page index
        std::size_t stride = 0;
        std::size_t minPageBytes = 0;
        bool index = false;
        const char* label = "";
    };
    struct Entry {
        PageRanges::Range vertices, indices;
        std::uint32_t vertexCount = 0, indexCount = 0;
        std::array<PageRanges::Range, kPoolStreams> streams{};
        std::uint8_t streamMask = 0;  // bit per PoolStream the mesh has, of vertexCount elements each
    };
    struct Pending {
        std::uint64_t frame = 0;
        Entry entry;
    };
    // A range of `count` elements, with a new page when none has room.
    std::optional<PageRanges::Range> take(Space& space, std::uint32_t count);
    // Records the copy of `count` elements to `at`, an element of `page`; false when the source buffer could not be
    // made.
    bool fill(gpu::CommandList& list, Space& space, std::uint32_t page, std::uint32_t at, const void* data,
              std::uint32_t count);
    void drop_empty_pages(Space& space);
    // The ranges of an entry back to their pages, then the pages left empty go.
    void give_back(const Entry& entry);
    void drop_empty_pages();
    std::array<Space*, 2 + kPoolStreams> spaces();
    std::array<const Space*, 2 + kPoolStreams> spaces() const;

    gpu::Device& device_;
    Space vertices_, indices_;
    std::array<Space, kPoolStreams> streams_;
    std::unordered_map<std::uint32_t, Entry> meshes_;
    std::deque<Pending> pending_;
    std::uint32_t nextId_ = 0;
};

}  // namespace fa::render
