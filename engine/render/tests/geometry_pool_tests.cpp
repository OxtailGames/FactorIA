// The shared geometry buffers (geometry_pool.h): the ranges against a model, and the pool on the RecordingDevice.

#include <doctest.h>

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "geometry_pool.h"
#include "gpu/recording_device.h"

using namespace fa;
using namespace fa::gpu;
using namespace fa::render;

namespace {

// A repeatable sequence of numbers.
struct Sequence {
    std::uint64_t state = 12345;
    std::uint32_t next(std::uint32_t below) {
        state = state * 6364136223846793005ull + 1442695040888963407ull;
        return std::uint32_t((state >> 33) % below);
    }
};

constexpr std::size_t kStride = 52;  // MeshVertex

// The longest run of free cells of a page.
std::uint32_t longest_free(const std::vector<std::uint8_t>& cells) {
    std::uint32_t best = 0, run = 0;
    for (const std::uint8_t c : cells) {
        run = c ? 0u : run + 1u;
        best = std::max(best, run);
    }
    return best;
}

std::string joined(const std::vector<std::string>& lines) {
    std::string s;
    for (const std::string& l : lines) s += l + "\n";
    return s;
}

// The pool on a RecordingDevice, a frame at a time.
struct Rig {
    RecordingDevice dev;
    GeometryPool pool{dev, kStride};
    std::vector<std::uint8_t> bytes = std::vector<std::uint8_t>(4 * 1024 * 1024);

    std::optional<GeometryPool::Mesh> add(std::uint32_t vertices, std::uint32_t indices,
                                          const GeometryPool::Streams& streams = {}) {
        std::vector<std::uint32_t> idx(indices, 0u);
        CommandList& cl = dev.begin_commands("upload");
        auto mesh = pool.add(cl, bytes.data(), vertices, idx.data(), indices, dev.frame_index(), streams);
        dev.submit(cl);
        return mesh;
    }
    void release(std::uint32_t id) { pool.release(id, dev.frame_index()); }
    void frames(int n) {
        for (int i = 0; i < n; ++i) dev.commit();
        pool.collect(dev.frame_index());
    }
};

}  // namespace

TEST_CASE("geometry pool: 10,000 random allocations and frees match a model") {
    PageRanges ranges;
    struct Live {
        PageRanges::Range range;
        std::uint32_t count;
    };
    std::vector<std::vector<std::uint8_t>> model;  // by page: 1 where an element is taken
    std::vector<Live> live;
    Sequence seq;
    std::uint64_t used = 0;
    bool overlap = false, outside = false, refusedWithRoom = false, allocatedWithoutRoom = false;
    for (int step = 0; step < 10000; ++step) {
        if (live.empty() || seq.next(100) < 55) {
            const std::uint32_t count = 1 + seq.next(seq.next(10) == 0 ? 3000 : 200);
            bool room = false;
            for (const auto& cells : model) room = room || longest_free(cells) >= count;
            auto range = ranges.allocate(count);
            if (!range) {
                refusedWithRoom = refusedWithRoom || room;
                const std::uint32_t capacity = std::max(count, 4096u);
                const std::uint32_t page = ranges.add_page(capacity);
                if (model.size() <= page) model.resize(page + 1);
                model[page].assign(capacity, 0);
                range = ranges.allocate(count);
                REQUIRE(range);
            } else {
                allocatedWithoutRoom = allocatedWithoutRoom || !room;
            }
            auto& cells = model[range->page];
            if (std::size_t(range->offset) + count > cells.size()) {
                outside = true;
                break;
            }
            for (std::uint32_t i = 0; i < count; ++i) {
                overlap = overlap || cells[range->offset + i] != 0;
                cells[range->offset + i] = 1;
            }
            live.push_back({*range, count});
            used += count;
        } else {
            const std::uint32_t at = seq.next(std::uint32_t(live.size()));
            const Live l = live[at];
            live[at] = live.back();
            live.pop_back();
            ranges.release(l.range, l.count);
            for (std::uint32_t i = 0; i < l.count; ++i) model[l.range.page][l.range.offset + i] = 0;
            used -= l.count;
            if (ranges.empty(l.range.page) && seq.next(2) == 0) {
                ranges.remove_page(l.range.page);
                model[l.range.page].clear();
            }
        }
        if (step % 97 == 0) {
            std::uint32_t largest = 0;
            std::uint64_t reserved = 0;
            for (const auto& cells : model) {
                largest = std::max(largest, longest_free(cells));
                reserved += cells.size();
            }
            REQUIRE(ranges.used() == used);
            REQUIRE(ranges.reserved() == reserved);
            REQUIRE(ranges.largest_free() == largest);  // neighbours were joined
        }
    }
    CHECK_FALSE(overlap);
    CHECK_FALSE(outside);
    CHECK_FALSE(refusedWithRoom);
    CHECK_FALSE(allocatedWithoutRoom);
    for (const Live& l : live) ranges.release(l.range, l.count);
    CHECK(ranges.used() == 0);
    // Nothing leaked: every page is one free piece again, and can be removed.
    for (std::uint32_t page = 0; page < ranges.page_slots(); ++page) {
        const std::uint32_t capacity = ranges.capacity(page);
        if (!capacity) continue;
        CHECK(ranges.empty(page));
        ranges.remove_page(page);
    }
    CHECK(ranges.reserved() == 0);
    CHECK(ranges.pages() == 0);
    CHECK(ranges.largest_free() == 0);
    CHECK_FALSE(ranges.allocate(1));
}

TEST_CASE("geometry pool: a page grows with the pool and a large mesh has its own") {
    constexpr std::uint32_t kSmall = 128 * 1024 / kStride;
    CHECK(pool_page_capacity(0, 100, kStride, 128 * 1024) == kSmall);
    CHECK(pool_page_capacity(0, 1000, kStride, 128 * 1024) == 1000);  // more than a quarter of the page
    CHECK(pool_page_capacity(100 * 1024 * 1024, 1000, kStride, 128 * 1024) == 3200 * 1024 / kStride);
    CHECK(pool_page_capacity(std::uint64_t(1) << 40, 1000, kStride, 128 * 1024) == 8 * 1024 * 1024 / kStride);
    CHECK(pool_page_capacity(0, 1000000, kStride, 128 * 1024) == 1000000);  // larger than any page
}

TEST_CASE("geometry pool: meshes share buffers, a freed range waits for the frames in flight") {
    Rig r;
    const auto a = r.add(100, 300);
    const auto b = r.add(50, 90);
    REQUIRE(a);
    REQUIRE(b);
    CHECK(a->vb.id == b->vb.id);
    CHECK(a->ib.id == b->ib.id);
    CHECK(a->baseVertex == 0);
    CHECK(b->baseVertex == 100);
    CHECK(b->firstIndex == 300);
    CHECK(r.pool.stats().meshes == 2);
    CHECK(r.pool.stats().usedBytes == 150 * kStride + 390 * 4);
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
    CHECK(r.dev.stream_text().find("copy_buffer_to_buffer") != std::string::npos);

    // Reloaded while the frames that drew it may still be running: the new copy goes elsewhere.
    r.release(a->id);
    const auto again = r.add(100, 300);
    REQUIRE(again);
    CHECK(again->baseVertex == 150);
    CHECK(again->firstIndex == 390);
    CHECK(r.pool.stats().pendingBytes == 100 * kStride + 300 * 4);
    r.frames(kInflightFrames);  // still not: the frame of the release may be on the GPU
    CHECK(r.pool.stats().pendingBytes == 100 * kStride + 300 * 4);
    r.frames(1);
    CHECK(r.pool.stats().pendingBytes == 0);
    const auto reused = r.add(100, 300);
    REQUIRE(reused);
    CHECK(reused->baseVertex == 0);
    CHECK(reused->firstIndex == 0);
    r.release(12345);  // not in the pool
    CHECK(r.pool.stats().meshes == 3);
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
}

TEST_CASE("geometry pool: the streams of a mesh have pages and ranges of their own, and go back with it") {
    Rig r;
    const auto plain = r.add(100, 300);
    REQUIRE(plain);
    const std::uint32_t pages = r.pool.stats().pages;  // vertices and indices: no stream costs nothing
    CHECK(pages == 2);
    for (std::size_t k = 0; k < kPoolStreams; ++k) CHECK(plain->stream[k].id == 0);

    const std::vector<std::uint8_t> data(100 * 8, 0);
    const GeometryPool::Streams streams{data.data(), data.data(), data.data()};
    const auto a = r.add(100, 300, streams);
    const auto b = r.add(50, 90, streams);
    REQUIRE(a);
    REQUIRE(b);
    CHECK(r.pool.stats().pages == pages + 3);
    for (std::size_t k = 0; k < kPoolStreams; ++k) {
        CHECK(a->stream[k].id != 0);
        CHECK(a->stream[k].id != a->vb.id);
        CHECK(a->streamBase[k] == 0);  // its own range, wherever the vertices are
        CHECK(b->stream[k].id == a->stream[k].id);
        CHECK(b->streamBase[k] == 100);
    }
    CHECK(a->baseVertex == 100);
    CHECK(r.pool.stats().usedBytes == 250 * kStride + 690 * 4 + 150 * (8 + 4 + 8));
    r.release(a->id);
    CHECK(r.pool.stats().pendingBytes == 100 * (kStride + 8 + 4 + 8) + 300 * 4);
    r.frames(kInflightFrames + 1);
    CHECK(r.pool.stats().pendingBytes == 0);
    const auto again = r.add(100, 300, streams);
    REQUIRE(again);
    CHECK(again->streamBase[0] == 0);
    r.release(again->id);
    r.release(b->id);
    r.frames(kInflightFrames + 1);
    CHECK(r.pool.stats().pages == pages);  // the stream pages left empty are gone
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
}

TEST_CASE("geometry pool: a mesh bigger than a page, and nothing to add") {
    Rig r;
    const auto big = r.add(40000, 60000);  // about 2 MB of vertices
    REQUIRE(big);
    CHECK(big->baseVertex == 0);
    CHECK(r.pool.stats().reservedBytes == 40000 * kStride + 60000 * 4);
    CHECK(r.pool.stats().largestFreeBytes == 0);
    CHECK_FALSE(r.add(0, 3));
    CHECK_FALSE(r.add(3, 0));
    r.release(big->id);
    r.frames(kInflightFrames + 1);
    CHECK(r.pool.stats().pages == 0);
    CHECK(r.pool.stats().reservedBytes == 0);
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
}

TEST_CASE("geometry pool: 100 loads and unloads do not grow it") {
    Rig r;
    Sequence seq;
    std::vector<std::uint32_t> counts(60);
    for (std::uint32_t& c : counts) c = 24 + seq.next(2000);
    // A part that stays, so pages are reused and not only dropped.
    std::vector<std::uint32_t> resident;
    for (int i = 0; i < 20; ++i) resident.push_back(r.add(200, 600)->id);
    std::uint64_t first = 0, most = 0;
    for (int cycle = 0; cycle < 100; ++cycle) {
        std::vector<std::uint32_t> ids;
        for (const std::uint32_t c : counts) {
            const auto mesh = r.add(c, c * 3);
            REQUIRE(mesh);
            ids.push_back(mesh->id);
        }
        const std::uint64_t reserved = r.pool.stats().reservedBytes;
        if (cycle == 0) first = reserved;
        most = std::max(most, reserved);
        for (const std::uint32_t id : ids) r.release(id);
        r.frames(kInflightFrames + 1);
        CHECK(r.pool.stats().meshes == resident.size());
    }
    MESSAGE("geometry pool: reserved " << first << " bytes in the first cycle, at most " << most << " in 100");
    CHECK(most <= first + first / 8);
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
}

TEST_CASE("geometry pool: 1,000 different meshes reserve at most 10 % over their bytes") {
    Rig r;
    Sequence seq;
    for (int i = 0; i < 1000; ++i) {
        const std::uint32_t vertices = 24 + seq.next(seq.next(20) == 0 ? 20000 : 1500);
        REQUIRE(r.add(vertices, vertices * 3 + 3 * seq.next(100)));
    }
    const GeometryPool::Stats s = r.pool.stats();
    MESSAGE("geometry pool: 1,000 meshes, " << s.usedBytes << " bytes used, " << s.reservedBytes << " reserved in "
                                            << s.pages << " pages");
    CHECK(s.meshes == 1000);
    CHECK(s.reservedBytes * 10 <= s.usedBytes * 11);
    CHECK_MESSAGE(r.dev.errors().empty(), joined(r.dev.errors()));
}
