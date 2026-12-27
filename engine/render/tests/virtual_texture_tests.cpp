// The page cache of virtual texturing (virtual_texture.h): no GPU and no files.
#include <doctest.h>

#include <algorithm>
#include <cmath>

#include "virtual_texture.h"

using namespace fa;
using namespace fa::render;

namespace {

struct Entry {
    int slotX = -1, slotY = -1, level = -1;
};
Entry entry_of(const VirtualCache& cache, std::uint32_t id, int level, int x, int y) {
    const VtGeometry& g = *cache.geometry(id);
    const float v = cache.table(id)[std::size_t(kVtTableHeader * 4 + g.page_index(level, x, y))];
    if (v == 0.0f) return {};
    const int bits = int(v) - 1;
    return {bits % 64, (bits / 64) % 64, bits / 4096};
}

// Every entry names the finest resident page over its own (what the shader relies on).
void check_table(const VirtualCache& cache, std::uint32_t id) {
    const VtGeometry& g = *cache.geometry(id);
    int wrong = 0;
    for (int level = 0; level < g.levels(); ++level)
        for (int y = 0; y < g.pages_y(level); ++y)
            for (int x = 0; x < g.pages_x(level); ++x) {
                int l = level, px = x, py = y;
                while (l < g.levels() && !cache.resident(id, l, px, py)) {
                    ++l;
                    if (l >= g.levels()) break;
                    px = std::min(px >> 1, g.pages_x(l) - 1);
                    py = std::min(py >> 1, g.pages_y(l) - 1);
                }
                const Entry e = entry_of(cache, id, level, x, y);
                if (e.level != (l < g.levels() ? l : -1)) ++wrong;
            }
    CHECK(wrong == 0);
}

int run(VirtualCache& cache, int max) {
    const std::vector<VtLoad> loads = cache.plan(max);
    for (const VtLoad& l : loads) CHECK(cache.loaded(l));
    return int(loads.size());
}

}  // namespace

TEST_CASE("virtual texture cache: the coarsest page first, then coarse to fine, and the table follows") {
    VirtualCache cache;
    const int pool = cache.add_pool(8);
    const std::uint32_t id = cache.add_texture({2048, 1024}, pool);
    CHECK_FALSE(cache.ready(id));
    CHECK(run(cache, 4) == 1);
    CHECK(cache.ready(id));
    check_table(cache, id);
    cache.begin_frame(2);
    cache.want(id, 0, 9, 5);
    const std::vector<VtLoad> loads = cache.plan(16);
    REQUIRE(loads.size() == 4);  // the levels over it: 3, 2, 1, 0
    for (std::size_t i = 0; i < loads.size(); ++i) CHECK(loads[i].level == 3 - int(i));
    // Out of order: the table still names the finest one.
    CHECK(cache.loaded(loads[3]));
    check_table(cache, id);
    CHECK(cache.loaded(loads[1]));
    check_table(cache, id);
    CHECK(cache.loaded(loads[0]));
    CHECK(cache.loaded(loads[2]));
    check_table(cache, id);
    CHECK(entry_of(cache, id, 0, 9, 5).level == 0);
    CHECK(entry_of(cache, id, 0, 8, 4).level == 1);
    CHECK(entry_of(cache, id, 0, 0, 0).level == 4);
    CHECK_FALSE(cache.loaded(loads[0]));  // once
}

TEST_CASE("virtual texture cache: least recently wanted leaves, a set that does not fit stays put") {
    VirtualCache cache;
    const int pool = cache.add_pool(3);  // 9 slots
    const std::uint32_t id = cache.add_texture({1024, 1024}, pool);
    std::uint64_t frame = 1;
    auto step = [&](int x0, int count) {
        cache.begin_frame(++frame);
        for (int i = 0; i < count; ++i) cache.want(id, 0, x0 + i, 0);
        const int n = run(cache, 64);
        check_table(cache, id);
        return n;
    };
    CHECK(step(0, 2) == 5);  // 2 pages of level 0 and one of each of the three levels over them
    for (int i = 0; i < int(kVtKeepFrames) + 2; ++i) step(0, 2);
    CHECK(cache.stats().resident == 5);
    step(4, 4);  // the other side of the picture, 4 + 2 + 1 new pages: the old ones are still too fresh to leave
    CHECK(cache.stats().resident == 9);
    CHECK(cache.stats().evictions == 0);
    for (int i = 0; i < int(kVtKeepFrames); ++i) step(0, 0);  // nothing is wanted for a while
    step(4, 4);                                               // the three pages that did not fit take old ones' places
    CHECK(cache.stats().resident == 9);
    CHECK(cache.stats().evictions == 3);
    CHECK(cache.resident(id, 3, 0, 0));
    // All of level 0 does not fit: after one frame nothing moves any more.
    step(0, 8);
    const std::uint64_t loads = cache.stats().loads, evictions = cache.stats().evictions;
    for (int i = 0; i < 40; ++i) {
        cache.begin_frame(++frame);
        for (int y = 0; y < 8; ++y)
            for (int x = 0; x < 8; ++x) cache.want(id, 0, x, y);
        run(cache, 64);
    }
    CHECK(cache.stats().loads <= loads + 9);
    CHECK(cache.stats().evictions <= evictions + 9);
    CHECK(cache.stats().missing > 0);
    check_table(cache, id);
    cache.clear();
    CHECK(cache.stats().resident == 1);
    check_table(cache, id);
}

TEST_CASE("virtual texture cache: odd sizes, several textures, removal and failed loads") {
    VirtualCache cache;
    const int pool = cache.add_pool(16);
    const std::uint32_t a = cache.add_texture({257, 600}, pool), b = cache.add_texture({4000, 130}, pool);
    CHECK(a != b);
    CHECK(run(cache, 8) == 2);
    cache.begin_frame(2);
    for (int y = 0; y < 5; ++y)
        for (int x = 0; x < 3; ++x) cache.want(a, 0, x, y);
    cache.want(b, 0, 31, 1);
    cache.want(b, 7, -5, 99);  // clamped
    cache.want(99, 0, 0, 0);   // no such texture
    std::vector<VtLoad> loads = cache.plan(64);
    REQUIRE(loads.size() > 3);
    cache.failed(loads[1]);
    CHECK_FALSE(cache.loaded(loads[1]));
    for (const VtLoad& l : loads) cache.loaded(l);
    check_table(cache, a);
    check_table(cache, b);
    cache.remove_texture(a);
    CHECK_FALSE(cache.ready(a));
    CHECK(cache.table(a).empty());
    check_table(cache, b);
    const std::uint32_t c = cache.add_texture({64, 64}, pool);
    CHECK(c == a);
    cache.begin_frame(3);
    loads = cache.plan(8);
    REQUIRE(loads.size() == 1);
    cache.remove_texture(c);
    CHECK_FALSE(cache.loaded(loads[0]));  // its texture left
}

TEST_CASE("virtual texture cache: the level follows the shorter axis up to the anisotropy") {
    CHECK(vt_level_of(1, 0, 0, 1, 4) == doctest::Approx(0.0f));
    CHECK(vt_level_of(4, 0, 0, 4, 4) == doctest::Approx(2.0f));
    CHECK(vt_level_of(8, 0, 0, 2, 4) == doctest::Approx(1.0f));
    CHECK(vt_level_of(32, 0, 0, 1, 4) == doctest::Approx(3.0f));
}

TEST_CASE("virtual texture cache: a full atlas is looked through once a plan, and a resized one starts again") {
    VirtualCache cache;
    const int pool = cache.add_pool(3);  // 9 slots
    const std::uint32_t id = cache.add_texture({2048, 2048}, pool);
    auto everything = [&](std::uint64_t frame) {
        cache.begin_frame(frame);
        for (int y = 0; y < 16; ++y)
            for (int x = 0; x < 16; ++x) cache.want(id, 0, x, y);
        run(cache, 1000);
    };
    everything(2);
    CHECK(cache.stats().resident == 9);
    CHECK(cache.stats().scans == 10);  // nine that found a slot and the one that did not
    everything(3);
    CHECK(cache.stats().scans == 11);
    cache.resize_pool(pool, 2);
    CHECK_FALSE(cache.ready(id));
    CHECK(cache.stats().resident == 0);
    CHECK(cache.stats().capacity == 4);
    check_table(cache, id);
    everything(4);
    CHECK(cache.stats().resident == 4);
    CHECK(cache.ready(id));
    check_table(cache, id);
}
