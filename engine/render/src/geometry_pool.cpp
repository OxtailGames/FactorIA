#include "geometry_pool.h"

#include <algorithm>
#include <iterator>
#include <limits>

#include "gpu/device.h"

namespace fa::render {

std::uint32_t PageRanges::add_page(std::uint32_t capacity) {
    std::uint32_t at = 0;
    while (at < pages_.size() && pages_[at].capacity != 0) ++at;
    if (at == pages_.size()) pages_.emplace_back();
    pages_[at].capacity = capacity;
    pages_[at].used = 0;
    reserved_ += capacity;
    add_free(at, 0, capacity);
    return at;
}

void PageRanges::remove_page(std::uint32_t page) {
    if (!empty(page)) return;
    Page& p = pages_[page];
    drop_free(page, 0, p.capacity);  // an empty page is one free piece
    reserved_ -= p.capacity;
    p.capacity = 0;
}

std::optional<PageRanges::Range> PageRanges::allocate(std::uint32_t count) {
    if (count == 0) return std::nullopt;
    const auto it = bySize_.lower_bound({count, 0u, 0u});
    if (it == bySize_.end()) return std::nullopt;
    const auto [size, page, offset] = *it;
    drop_free(page, offset, size);
    if (size > count) add_free(page, offset + count, size - count);
    pages_[page].used += count;
    used_ += count;
    return Range{page, offset};
}

void PageRanges::release(Range range, std::uint32_t count) {
    if (range.page >= pages_.size() || count == 0) return;
    Page& p = pages_[range.page];
    if (count > p.used || range.offset > p.capacity || count > p.capacity - range.offset) return;
    std::uint32_t offset = range.offset;
    std::uint32_t size = count;
    const auto next = p.free.lower_bound(offset);
    if (next != p.free.begin()) {
        const auto prev = std::prev(next);
        if (prev->first + prev->second == offset) {
            offset = prev->first;
            size += prev->second;
            drop_free(range.page, prev->first, prev->second);
        }
    }
    const auto after = p.free.find(range.offset + count);
    if (after != p.free.end()) {
        const std::uint32_t joined = after->second;
        drop_free(range.page, after->first, joined);
        size += joined;
    }
    add_free(range.page, offset, size);
    p.used -= count;
    used_ -= count;
}

void PageRanges::add_free(std::uint32_t page, std::uint32_t offset, std::uint32_t size) {
    pages_[page].free.emplace(offset, size);
    bySize_.insert({size, page, offset});
}

void PageRanges::drop_free(std::uint32_t page, std::uint32_t offset, std::uint32_t size) {
    bySize_.erase({size, page, offset});
    pages_[page].free.erase(offset);
}

bool PageRanges::empty(std::uint32_t page) const {
    return page < pages_.size() && pages_[page].capacity != 0 && pages_[page].used == 0;
}

std::uint32_t PageRanges::capacity(std::uint32_t page) const {
    return page < pages_.size() ? pages_[page].capacity : 0u;
}

std::size_t PageRanges::pages() const {
    return std::size_t(std::count_if(pages_.begin(), pages_.end(), [](const Page& p) { return p.capacity != 0; }));
}

std::uint32_t PageRanges::largest_free() const { return bySize_.empty() ? 0u : std::get<0>(*bySize_.rbegin()); }

std::uint32_t pool_page_capacity(std::uint64_t reservedBytes, std::uint32_t count, std::size_t stride,
                                 std::size_t minBytes) {
    constexpr std::uint64_t kStep = 64 * 1024, kMost = 8 * 1024 * 1024;
    const std::uint64_t grown = (reservedBytes / 32 + kStep - 1) / kStep * kStep;
    const std::uint64_t page = std::min(std::max<std::uint64_t>(grown, minBytes), kMost);
    const std::uint64_t request = std::uint64_t(count) * stride;
    if (request > page / 4) return count;
    return std::uint32_t(page / stride);
}

GeometryPool::GeometryPool(gpu::Device& device, std::size_t vertexStride) : device_(device) {
    vertices_.stride = vertexStride;
    vertices_.minPageBytes = 128 * 1024;
    vertices_.label = "geometry-pool-vertices";
    indices_.stride = sizeof(std::uint32_t);
    indices_.minPageBytes = 64 * 1024;
    indices_.index = true;
    indices_.label = "geometry-pool-indices";
    constexpr std::array<const char*, kPoolStreams> kLabels = {"geometry-pool-uv1", "geometry-pool-color1",
                                                               "geometry-pool-wind"};
    for (std::size_t i = 0; i < kPoolStreams; ++i) {
        streams_[i].stride = kPoolStreamStride[i];
        streams_[i].minPageBytes = 64 * 1024;
        streams_[i].label = kLabels[i];
    }
}

GeometryPool::~GeometryPool() {
    for (Space* s : spaces())
        for (const gpu::Buffer& b : s->buffers)
            if (b.id) device_.destroy_buffer(b);
}

std::array<GeometryPool::Space*, 2 + kPoolStreams> GeometryPool::spaces() {
    return {&vertices_, &indices_, &streams_[0], &streams_[1], &streams_[2]};
}

std::array<const GeometryPool::Space*, 2 + kPoolStreams> GeometryPool::spaces() const {
    return {&vertices_, &indices_, &streams_[0], &streams_[1], &streams_[2]};
}

void GeometryPool::give_back(const Entry& entry) {
    vertices_.ranges.release(entry.vertices, entry.vertexCount);
    indices_.ranges.release(entry.indices, entry.indexCount);
    for (std::size_t i = 0; i < kPoolStreams; ++i)
        if (entry.streamMask & (1u << i)) streams_[i].ranges.release(entry.streams[i], entry.vertexCount);
}

std::optional<PageRanges::Range> GeometryPool::take(Space& space, std::uint32_t count) {
    if (auto range = space.ranges.allocate(count)) return range;
    const std::uint32_t capacity =
        pool_page_capacity(space.ranges.reserved() * space.stride, count, space.stride, space.minPageBytes);
    gpu::BufferDesc d;
    d.size = std::size_t(capacity) * space.stride;
    d.usage.vertexBuffer = !space.index;
    d.usage.indexBuffer = space.index;
    d.usage.copyDst = true;
    d.label = space.label;
    const gpu::Buffer buffer = device_.make_buffer(d);
    if (!buffer.id || device_.state(buffer) != gpu::ResourceState::Valid) {
        if (buffer.id) device_.destroy_buffer(buffer);
        return std::nullopt;
    }
    const std::uint32_t page = space.ranges.add_page(capacity);
    if (space.buffers.size() <= page) space.buffers.resize(page + 1);
    space.buffers[page] = buffer;
    return space.ranges.allocate(count);
}

bool stage_copy(gpu::Device& device, gpu::CommandList& list, gpu::Buffer dst, std::size_t offset, const void* data,
                std::size_t bytes, bool index) {
    gpu::BufferDesc d;
    d.size = bytes;
    d.usage.vertexBuffer = !index;
    d.usage.indexBuffer = index;
    d.usage.copySrc = true;
    d.data = gpu::Range{data, bytes};
    d.label = "geometry-upload";
    const gpu::Buffer source = device.make_buffer(d);
    if (!source.id || device.state(source) != gpu::ResourceState::Valid) {
        if (source.id) device.destroy_buffer(source);
        return false;
    }
    gpu::BufferCopy c;
    c.src = source;
    c.dst = dst;
    c.dstOffset = offset;
    c.size = bytes;
    list.copy_buffer_to_buffer(c);
    device.destroy_buffer(source);  // every backend keeps it until the copy has run
    return true;
}

bool GeometryPool::fill(gpu::CommandList& list, Space& space, std::uint32_t page, std::uint32_t at, const void* data,
                        std::uint32_t count) {
    return stage_copy(device_, list, space.buffers[page], std::size_t(at) * space.stride, data,
                      std::size_t(count) * space.stride, space.index);
}

std::optional<GeometryPool::Mesh> GeometryPool::add(gpu::CommandList& list, const void* vertices,
                                                    std::size_t vertexCount, const std::uint32_t* indices,
                                                    std::size_t indexCount, std::uint64_t frame,
                                                    const Streams& streams) {
    std::uint8_t mask = 0;
    for (std::size_t k = 0; k < kPoolStreams; ++k)
        if (streams[k]) mask |= std::uint8_t(1u << k);
    const std::optional<Mesh> out = reserve(vertexCount, indexCount, mask, frame);
    if (!out) return std::nullopt;
    const std::uint32_t v = std::uint32_t(vertexCount);
    bool ok = write(list, out->id, kVertexData, 0, vertices, v) &&
              write(list, out->id, kIndexData, 0, indices, std::uint32_t(indexCount));
    for (std::size_t k = 0; ok && k < kPoolStreams; ++k)
        if (streams[k]) ok = write(list, out->id, kStreamData + k, 0, streams[k], v);
    if (ok) return out;
    const auto it = meshes_.find(out->id);  // nothing drew it: back at once
    give_back(it->second);
    meshes_.erase(it);
    drop_empty_pages();
    return std::nullopt;
}

std::optional<GeometryPool::Mesh> GeometryPool::reserve(std::size_t vertexCount, std::size_t indexCount,
                                                        std::uint8_t streamMask, std::uint64_t frame) {
    collect(frame);
    // Byte offsets are bound as int (gpu::Bindings): a mesh past that stays in buffers of its own.
    constexpr std::size_t kMostBytes = std::size_t(std::numeric_limits<std::int32_t>::max()) / 2;
    if (vertexCount == 0 || indexCount == 0 || vertexCount > kMostBytes / vertices_.stride ||
        indexCount > kMostBytes / indices_.stride)
        return std::nullopt;
    Entry e;
    e.vertexCount = std::uint32_t(vertexCount);
    e.indexCount = std::uint32_t(indexCount);
    const auto v = take(vertices_, e.vertexCount);
    if (!v) return std::nullopt;
    const auto i = take(indices_, e.indexCount);
    bool ok = i.has_value();
    e.vertices = *v;
    if (i) e.indices = *i;
    for (std::size_t k = 0; ok && k < kPoolStreams; ++k) {
        if (!(streamMask & (1u << k))) continue;
        const auto r = take(streams_[k], e.vertexCount);
        if (r) {
            e.streams[k] = *r;
            e.streamMask |= std::uint8_t(1u << k);
        }
        ok = r.has_value();
    }
    if (!ok) {
        if (!i) e.indexCount = 0;  // nothing was taken there
        give_back(e);
        drop_empty_pages();
        return std::nullopt;
    }
    Mesh out;
    out.id = ++nextId_;
    out.vb = vertices_.buffers[v->page];
    out.ib = indices_.buffers[i->page];
    out.baseVertex = v->offset;
    out.firstIndex = i->offset;
    for (std::size_t k = 0; k < kPoolStreams; ++k) {
        if (!(e.streamMask & (1u << k))) continue;
        out.stream[k] = streams_[k].buffers[e.streams[k].page];
        out.streamBase[k] = e.streams[k].offset;
    }
    meshes_.emplace(out.id, e);
    return out;
}

bool GeometryPool::write(gpu::CommandList& list, std::uint32_t id, std::size_t what, std::uint32_t first,
                         const void* data, std::uint32_t count) {
    const auto it = meshes_.find(id);
    if (it == meshes_.end() || what >= kStreamData + kPoolStreams) return false;
    const Entry& e = it->second;
    const std::uint32_t size = what == kIndexData ? e.indexCount : e.vertexCount;
    if (first > size || count > size - first) return false;
    if (what >= kStreamData && !(e.streamMask & (1u << (what - kStreamData)))) return false;
    if (count == 0) return true;
    Space& space = what == kVertexData ? vertices_ : what == kIndexData ? indices_ : streams_[what - kStreamData];
    const PageRanges::Range range = what == kVertexData  ? e.vertices
                                    : what == kIndexData ? e.indices
                                                         : e.streams[what - kStreamData];
    return fill(list, space, range.page, range.offset + first, data, count);
}

void GeometryPool::release(std::uint32_t id, std::uint64_t frame) {
    const auto it = meshes_.find(id);
    if (it != meshes_.end()) {
        pending_.push_back({frame, it->second});
        meshes_.erase(it);
    }
    collect(frame);
}

void GeometryPool::collect(std::uint64_t frame) {
    bool freed = false;
    // A frame recorded `kInflightFrames` commits ago may still be on the GPU; one more, and it is done.
    while (!pending_.empty() && frame > pending_.front().frame + gpu::kInflightFrames) {
        give_back(pending_.front().entry);
        pending_.pop_front();
        freed = true;
    }
    if (freed) drop_empty_pages();
}

void GeometryPool::drop_empty_pages() {
    for (Space* s : spaces()) drop_empty_pages(*s);
}

void GeometryPool::drop_empty_pages(Space& space) {
    for (std::uint32_t page = 0; page < space.ranges.page_slots(); ++page) {
        if (!space.ranges.empty(page)) continue;
        space.ranges.remove_page(page);
        device_.destroy_buffer(space.buffers[page]);
        space.buffers[page] = {};
    }
}

GeometryPool::Stats GeometryPool::stats() const {
    Stats s;
    s.meshes = std::uint32_t(meshes_.size());
    for (const Space* p : spaces()) {
        s.pages += std::uint32_t(p->ranges.pages());
        s.usedBytes += p->ranges.used() * p->stride;
        s.reservedBytes += p->ranges.reserved() * p->stride;
        s.largestFreeBytes = std::max(s.largestFreeBytes, std::uint64_t(p->ranges.largest_free()) * p->stride);
    }
    for (const Pending& p : pending_) {
        std::uint64_t perVertex = vertices_.stride;
        for (std::size_t i = 0; i < kPoolStreams; ++i)
            if (p.entry.streamMask & (1u << i)) perVertex += streams_[i].stride;
        s.pendingBytes +=
            std::uint64_t(p.entry.vertexCount) * perVertex + std::uint64_t(p.entry.indexCount) * indices_.stride;
    }
    s.usedBytes -= s.pendingBytes;
    return s;
}

}  // namespace fa::render
