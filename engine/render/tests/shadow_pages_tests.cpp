// The CPU side of the virtual shadow maps (src/shadow_pages.h). No GPU: the clipmap's absolute page grid, the toroidal table, the
// pool and its eviction order, the budget's steps, the rectangles of dirty pages and what turns a page dirty.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <set>
#include <tuple>
#include <vector>

#include "shadow_light_pages.h"
#include "shadow_pages.h"

using namespace fa;
using namespace fa::render;

namespace {
ShadowPageKey key_at(int level, int x, int y) { return ShadowPageKey{0, std::uint8_t(level), 0, x, y}; }
LightBox box(double x0, double y0, double x1, double y1) { return LightBox{x0, y0, 0, x1, y1, 1}; }
constexpr float kNan = std::numeric_limits<float>::quiet_NaN();
constexpr float kInf = std::numeric_limits<float>::infinity();

// Requests and draws a page.
int resident(ShadowPagePool& pool, const ShadowPageKey& k, std::uint64_t frame) {
    const int s = pool.request(k, frame);
    if (s >= 0) pool.set_drawn(s);
    return s;
}
}  // namespace

TEST_CASE("shadow pages: levels, pages and the toroidal slot") {
    CHECK(page_metres(0) == doctest::Approx(0.125));
    CHECK(page_metres(3) == doctest::Approx(1.0));
    CHECK(page_texel_metres(0) == doctest::Approx(0.125 / 128));
    CHECK(page_index(0.0, 3) == 0);
    CHECK(page_index(-0.001, 3) == -1);
    CHECK(page_index(5.5, 3) == 5);
    // Floats at the limits: clamped, never an overflow.
    CHECK(page_index(1e300, 0) == 1073741824);
    CHECK(page_index(-1e300, 0) == -1073741824);
    CHECK(page_index(double(kNan), 0) == 0);

    CHECK(wrap_page(0) == 0);
    CHECK(wrap_page(65) == 1);
    CHECK(wrap_page(-1) == 63);
    CHECK(wrap_page(-64) == 0);
    for (const std::int32_t origin : {0, 17, -40, 1000000, -1000001}) {
        std::set<int> slots;
        for (int i = 0; i < kShadowPageGrid; ++i) {
            const std::int32_t page = origin + i;
            slots.insert(wrap_page(page));
            CHECK(unwrap_page(origin, wrap_page(page)) == page);
        }
        CHECK(slots.size() == std::size_t(kShadowPageGrid));
    }

    CHECK(coarsest_page_level(1.0f) == 2);
    CHECK(coarsest_page_level(200.0f) ==
          10);  // 128 m pages: 200 m around the camera are 4 pages and the one straddling
    CHECK(coarsest_page_level(1e30f) == kShadowSunLevels - 1);
    CHECK(coarsest_page_level(kInf) == kShadowSunLevels - 1);
    const float texel0 = float(page_texel_metres(0));
    CHECK(page_level(texel0, 0.0f, 11) == 0);
    CHECK(page_level(texel0 * 2.5f, 0.0f, 11) == 1);
    CHECK(page_level(texel0 * 2.5f, 1.0f, 11) == 2);
    CHECK(page_level(texel0 * 1e6f, 0.0f, 10) == 10);
    CHECK(page_level(0.0f, 0.0f, 10) == 0);
    CHECK(page_level(kNan, 0.0f, 10) == 0);
    CHECK(page_level(kInf, 0.0f, 10) == 10);
}

TEST_CASE("shadow pages: the grid is fixed in absolute space, at 100 km and across a floating origin") {
    const ClipmapBasis b = clipmap_basis(Vec3{0.3f, -1.0f, 0.2f});
    CHECK(dot(b.right, b.up) == doctest::Approx(0.0f));
    CHECK(dot(b.right, b.forward) == doctest::Approx(0.0f));
    CHECK(dot(b.up, b.forward) == doctest::Approx(0.0f));
    CHECK(dot(b.right, b.right) == doctest::Approx(1.0f));
    // A direction that says nothing: straight down -z, no NaN.
    CHECK(clipmap_basis(Vec3{0, 0, 0}).forward.z == -1.0f);
    CHECK(clipmap_basis(Vec3{kNan, 0, 0}).forward.z == -1.0f);
    CHECK(clipmap_basis(Vec3{0, -1, 0}).right.x != 0.0f);

    for (const DVec3 camera : {DVec3{3, 2, 5}, DVec3{100000.25, 40, -100000.75}, DVec3{-100000.0, -3, -7}}) {
        const PageWindows w = page_windows(b, camera);
        // The camera's own page is in the middle of every window.
        for (int level = 0; level < kShadowSunLevels; ++level) {
            const double u = camera.x * double(b.right.x) + camera.y * double(b.right.y) + camera.z * double(b.right.z);
            CHECK(page_index(u, level) - w[std::size_t(level)].x == kShadowPageGrid / 2);
        }
        // Less than a page of movement moves no window by more than one page, and the pages that stay keep their index.
        const PageWindows moved = page_windows(b, camera + DVec3{0.1, 0, 0});
        CHECK(std::abs(moved[0].x - w[0].x) <= 1);
        CHECK(moved[5] == page_windows(b, camera + DVec3{0.1, 0, 0})[5]);
    }
    // The same absolute camera through another origin is the same window (the origin is only a split of the number).
    const DVec3 local{12.5, 1, -3}, origin{65536, 0, -131072};
    CHECK(page_windows(b, local + origin) == page_windows(b, DVec3{65548.5, 1, -131075}));
}

TEST_CASE("shadow pages: the pool gives slots, keeps what is asked and evicts the oldest first") {
    ShadowPagePool pool;
    pool.reset(4);
    CHECK(pool.size() == 4);
    CHECK(resident(pool, key_at(2, 0, 0), 1) == 0);
    CHECK(resident(pool, key_at(2, 1, 0), 1) == 1);
    CHECK(resident(pool, key_at(5, 0, 0), 2) == 2);
    CHECK(resident(pool, key_at(2, 2, 0), 2) == 3);
    CHECK(pool.resident() == 4);
    CHECK(pool.find(key_at(2, 1, 0)) == 1);
    CHECK(pool.find(key_at(2, 1, 1)) == -1);
    // Asked again: the same slot, still drawn.
    CHECK(pool.request(key_at(2, 1, 0), 3) == 1);
    CHECK(pool.pages()[1].drawn);
    CHECK_FALSE(pool.pages()[1].dirty);
    CHECK(pool.asked_in(3) == 1);
    // Full: slot 0 was asked longest ago (frame 1).
    CHECK(pool.request(key_at(2, 9, 9), 3) == 0);
    CHECK(pool.pages()[0].dirty);
    CHECK_FALSE(pool.pages()[0].drawn);
    CHECK(pool.find(key_at(2, 0, 0)) == -1);
    // Among pages of the same age the finest goes first: the level 2 page of frame 2 before the level 5 one.
    CHECK(pool.request(key_at(2, 8, 8), 3) == 3);
    CHECK(pool.request(key_at(2, 7, 7), 3) == 2);
    // Every slot is asked for in this frame: nothing is evicted.
    CHECK(pool.request(key_at(2, 6, 6), 3) == -1);
    CHECK(pool.resident() == 4);
    // The next frame they can go again, the last in page order first.
    CHECK(pool.request(key_at(2, 6, 6), 4) >= 0);

    pool.release_light(0);
    CHECK(pool.resident() == 0);
    CHECK(pool.request(key_at(1, 0, 0), 5) >= 0);
    pool.reset(100000);
    CHECK(pool.size() == kShadowPageBudgetMax);
    pool.reset(-3);
    CHECK(pool.size() == 1);
}

TEST_CASE("shadow pages: dirty_all keeps the pictures readable, lose_all does not") {
    ShadowPagePool pool;
    pool.reset(8);
    resident(pool, key_at(3, 0, 0), 1);
    pool.dirty_all();
    CHECK(pool.pages()[0].dirty);
    CHECK(pool.pages()[0].drawn);
    pool.lose_all();
    CHECK_FALSE(pool.pages()[0].drawn);
    CHECK(pool.resident() == 1);
}

TEST_CASE("shadow pages: the budget grows the least important bias in steps, with hysteresis") {
    std::array<PageDemand, 2> d{PageDemand{600, 10.0f, 0.0f}, PageDemand{500, 1.0f, 0.0f}};  // the sun, a lamp
    int cooldown = 0;
    CHECK(step_page_bias(d, 900, cooldown));
    CHECK(d[0].bias == 0.0f);
    CHECK(d[1].bias == kShadowPageBiasStep);
    CHECK(cooldown == 3);
    // The marks of the new bias have not arrived: wait.
    for (int i = 0; i < 3; ++i) CHECK_FALSE(step_page_bias(d, 900, cooldown));
    CHECK(step_page_bias(d, 900, cooldown));
    CHECK(d[1].bias == 2 * kShadowPageBiasStep);
    // The lamp at the most: then the sun.
    d[1].bias = kShadowPageBiasMax;
    cooldown = 0;
    CHECK(step_page_bias(d, 900, cooldown));
    CHECK(d[0].bias == kShadowPageBiasStep);
    // Between 40 % and the budget nothing moves (no flapping).
    cooldown = 0;
    d[0].asked = 300;
    d[1].asked = 100;
    CHECK_FALSE(step_page_bias(d, 900, cooldown));
    // Under 40 %: the most important one comes back first, then the other.
    d[0].asked = 100;
    d[1].asked = 100;
    CHECK(step_page_bias(d, 900, cooldown));
    CHECK(d[0].bias == 0.0f);
    cooldown = 0;
    CHECK(step_page_bias(d, 900, cooldown));
    CHECK(d[1].bias == kShadowPageBiasMax - kShadowPageBiasStep);
    // Everything at the most and still over: no change, no loop.
    std::array<PageDemand, 1> full{PageDemand{5000, 1.0f, kShadowPageBiasMax}};
    cooldown = 0;
    CHECK_FALSE(step_page_bias(full, 64, cooldown));
}

TEST_CASE("shadow pages: dirty pages become filled rectangles, coarse first, up to the bound") {
    ShadowPagePool pool;
    pool.reset(256);
    for (int y = 0; y < 3; ++y)
        for (int x = 0; x < 4; ++x) pool.request(key_at(1, x - 2, y - 1), 1);
    pool.request(key_at(1, 2, -1), 1);  // a tail on the first row
    pool.request(key_at(9, 0, 0), 1);
    PageRects rects;
    build_page_rects(pool, 1, 1000, rects);
    REQUIRE(rects.rects.size() == 3);
    CHECK(rects.rects[0].level == 9);  // coarse first
    CHECK(rects.rects[1].x == -2);
    CHECK(rects.rects[1].y == -1);
    CHECK(rects.rects[1].w == 5);
    CHECK(rects.rects[1].h == 1);  // the next row is one page shorter: no hole inside a rectangle
    CHECK(rects.rects[2].w == 4);  // ... so the rows above form their own
    CHECK(rects.rects[2].h == 2);
    CHECK(rects.slots.size() == 14);

    // Every page of every rectangle is the page its place says, none twice, and all 14 come in the end.
    std::set<int> seen;
    int rounds = 0;
    for (; rounds < 10; ++rounds) {
        build_page_rects(pool, 1, 4, rects);
        if (rects.rects.empty()) break;
        int pages = 0;
        for (const PageRect& r : rects.rects) {
            for (int j = 0; j < r.h; ++j)
                for (int i = 0; i < r.w; ++i) {
                    const int s = rects.slots[std::size_t(r.first + j * r.w + i)];
                    CHECK(pool.pages()[std::size_t(s)].key == key_at(r.level, r.x + i, r.y + j));
                    CHECK(seen.insert(s).second);
                    ++pages;
                    pool.set_drawn(s);
                }
        }
        CHECK(pages <= 4);
    }
    CHECK(seen.size() == 14);
    CHECK(rounds == 4);

    // A rectangle is no wider than the scratch allows.
    pool.reset(256);
    for (int x = 0; x < 30; ++x) pool.request(key_at(2, x, 0), 1);
    build_page_rects(pool, 1, 1000, rects);
    for (const PageRect& r : rects.rects) CHECK(r.w <= kShadowPageMaxRect);
    CHECK(rects.slots.size() == 30);

    // A dirty page nobody asked for any more is dropped: its old picture must not be there to fall back to.
    pool.reset(8);
    resident(pool, key_at(2, 0, 0), 1);
    pool.set_dirty(0);
    build_page_rects(pool, 2, 100, rects);
    CHECK(rects.rects.empty());
    CHECK(pool.resident() == 0);
}

TEST_CASE("shadow pages: the rectangles are placed in the scratch target in rounds") {
    PageRects rects;
    for (int i = 0; i < 5; ++i) {
        PageRect r;
        r.w = r.h = 7;  // 904 texels
        rects.rects.push_back(r);
    }
    pack_page_rects(rects, 1920);
    CHECK(rects.rounds == 2);
    for (std::size_t a = 0; a < rects.rects.size(); ++a) {
        const PageRect& p = rects.rects[a];
        CHECK(p.sx + p.texels_w() <= 1920);
        CHECK(p.sy + p.texels_h() <= 1920);
        for (std::size_t c = a + 1; c < rects.rects.size(); ++c) {
            const PageRect& q = rects.rects[c];
            const bool apart = p.round != q.round || p.sx + p.texels_w() <= q.sx || q.sx + q.texels_w() <= p.sx ||
                               p.sy + p.texels_h() <= q.sy || q.sy + q.texels_h() <= p.sy;
            CHECK(apart);
        }
    }
    rects.rects.clear();
    pack_page_rects(rects, 1920);
    CHECK(rects.rounds == 0);
}

TEST_CASE("shadow pages: a changed box dirties the pages it touches, guard border included") {
    ShadowPagePool pool;
    pool.reset(512);
    for (int y = -4; y < 4; ++y)
        for (int x = -4; x < 4; ++x) resident(pool, key_at(3, x, y), 1);  // 1 m pages
    const int coarse = resident(pool, key_at(9, 0, 0), 1);                // a 64 m page
    const LightBox inside[] = {box(0.4, 0.4, 0.6, 0.6)};
    CHECK(dirty_pages(pool, 0, inside) == 2);  // its own 1 m page and the 64 m one
    CHECK(pool.pages()[std::size_t(pool.find(key_at(3, 0, 0)))].dirty);
    CHECK_FALSE(pool.pages()[std::size_t(pool.find(key_at(3, 1, 0)))].dirty);
    CHECK(pool.pages()[std::size_t(coarse)].dirty);
    for (int s = 0; s < pool.size(); ++s)
        if (pool.pages()[std::size_t(s)].used) pool.set_drawn(s);
    // Within the guard of the next page: both.
    const LightBox near_edge[] = {box(0.4, 0.4, 0.98, 0.6)};
    CHECK(dirty_pages(pool, 0, near_edge) == 3);
    for (int s = 0; s < pool.size(); ++s)
        if (pool.pages()[std::size_t(s)].used) pool.set_drawn(s);
    // A caster larger than a level dirties all of it (the pages are looked at instead of every index of the box).
    const LightBox huge[] = {box(-1e9, -1e9, 1e9, 1e9)};
    CHECK(dirty_pages(pool, 0, huge) == 65);
    CHECK(dirty_pages(pool, 0, huge) == 0);  // already dirty
    CHECK(dirty_pages(pool, 7, huge) == 0);  // another light's pages are not there
}

TEST_CASE("shadow pages: boxes in light space, and what is not a box") {
    const ClipmapBasis b = clipmap_basis(Vec3{0, 0, -1});  // right +x, up +y
    LightBox out;
    REQUIRE(light_box(b, DVec3{100000, 0, 0}, Vec3{1, 2, 3}, Vec3{2, 4, 6}, out));
    CHECK(out.x0 == doctest::Approx(100001.0));
    CHECK(out.x1 == doctest::Approx(100002.0));
    CHECK(out.y0 == doctest::Approx(2.0));
    CHECK(out.y1 == doctest::Approx(4.0));
    CHECK(out.z0 == doctest::Approx(-6.0));
    CHECK(out.z1 == doctest::Approx(-3.0));
    CHECK_FALSE(light_box(b, DVec3{}, Vec3{1, 1, 1}, Vec3{0, 2, 2}, out));  // inside out
    CHECK_FALSE(light_box(b, DVec3{}, Vec3{kNan, 0, 0}, Vec3{1, 1, 1}, out));
    CHECK_FALSE(light_box(b, DVec3{}, Vec3{0, 0, 0}, Vec3{kInf, 1, 1}, out));
}

TEST_CASE("shadow pages: the depth range keeps still until the casters leave it") {
    PageDepthRange r;
    CHECK(update_depth_range(r, -5.0, 40.0));
    CHECK(r.near <= -5.0);
    CHECK(r.far >= 40.0);
    CHECK(std::fmod(r.near, 16.0) == 0.0);
    CHECK_FALSE(update_depth_range(r, -6.0, 41.0));
    CHECK(update_depth_range(r, -6.0, 90.0));
    CHECK(update_depth_range(r, -6.0, 400.0));
    CHECK(update_depth_range(r, 0.0, 1.0));  // four times too long
    CHECK_FALSE(update_depth_range(r, double(kNan), 1.0));
    CHECK_FALSE(update_depth_range(r, 2.0, 1.0));
}

TEST_CASE("shadow pages: only what changed is a changed box") {
    CasterTracker t;
    std::vector<LightBox> changed;
    const auto frame = [&](std::uint64_t sigA, const LightBox& boxA, bool withB, bool alwaysB) {
        changed.clear();
        t.begin();
        t.add(1, sigA, boxA, false);
        if (withB) t.add(2, 7, box(5, 5, 6, 6), alwaysB);
        t.end(changed);
        return changed.size();
    };
    CHECK(frame(1, box(0, 0, 1, 1), true, false) == 2);       // both new
    CHECK(frame(1, box(0, 0, 1, 1), true, false) == 0);       // still
    CHECK(frame(1, box(0.5, 0, 1.5, 1), true, false) == 2);   // moved: where it was and where it is
    CHECK(frame(2, box(0.5, 0, 1.5, 1), true, false) == 1);   // another material: the same place
    CHECK(frame(2, box(0.5, 0, 1.5, 1), false, false) == 1);  // gone
    CHECK(changed[0].x0 == 5.0);
    CHECK(t.size() == 1);
    CHECK(frame(2, box(0.5, 0, 1.5, 1), true, true) == 1);  // back, one that always changes
    CHECK(frame(2, box(0.5, 0, 1.5, 1), true, true) == 1);
    // Two casters under one id are one shadow.
    changed.clear();
    t.clear();
    t.begin();
    t.add(9, 1, box(0, 0, 1, 1), false);
    t.add(9, 2, box(3, 3, 4, 4), false);
    t.end(changed);
    REQUIRE(changed.size() == 1);
    CHECK(changed[0].x1 == 4.0);
}

TEST_CASE("shadow pages: casters that come in another order, or with one missing, are still the same casters") {
    CasterTracker t;
    std::vector<LightBox> changed;
    const auto frame = [&](std::initializer_list<int> ids) {
        changed.clear();
        t.begin();
        for (const int id : ids) t.add(std::uint64_t(id), 1, box(id, 0, id + 0.5, 1), false);
        t.end(changed);
        return changed.size();
    };
    CHECK(frame({1, 2, 3, 4}) == 4);
    CHECK(frame({4, 3, 2, 1}) == 0);
    CHECK(frame({4, 2, 1}) == 1);  // one gone from the middle, so the places after it shift
    CHECK(changed[0].x0 == 3.0);
    CHECK(t.size() == 3);
    CHECK(frame({4, 2, 1}) == 0);
    CHECK(frame({5, 4, 2, 1}) == 1);  // one more in front
    CHECK(changed[0].x0 == 5.0);
    CHECK(frame({}) == 4);
    CHECK(t.size() == 0);
    CHECK(frame({1}) == 1);
}

TEST_CASE("shadow pages: the table holds the drawn pages of the window, the marks name pages") {
    const ClipmapBasis b = clipmap_basis(Vec3{0, 0, -1});
    const DVec3 camera{100000.3, -20.2, 0};
    const DVec3 origin{65536, 0, 0};
    const PageWindows w = page_windows(b, camera);
    ShadowPagePool pool;
    pool.reset(16);
    const ShadowPageKey here = key_at(3, w[3].x + 32, w[3].y + 5);
    const int slot = resident(pool, here, 1);
    pool.request(key_at(3, w[3].x + 33, w[3].y + 5), 1);  // asked, not drawn
    resident(pool, key_at(3, w[3].x + 200, w[3].y), 1);   // drawn, outside the window
    std::vector<float> texels(std::size_t(kShadowPageTableTexels) * 4, -1.0f);
    write_page_table(pool, w, texels.data());
    const std::size_t row = 3 * 1024 * 4;  // level 3
    const float named = float(slot + 1 + 3 * kShadowPageEntryLevel);
    CHECK(texels[row + std::size_t(wrap_page(here.y) * 64 + wrap_page(here.x))] == named);
    // The one drawn page of the window: in its level once, in the finer levels under the places it covers, nowhere coarser.
    for (int level = 0; level < kShadowSunLevels; ++level) {
        const PageWindow& lw = w[std::size_t(level)];
        const int up = 3 - level;  // levels below the page
        int entries = 0, expected = 0;
        for (int dy = 0; dy < 64; ++dy)
            for (int dx = 0; dx < 64; ++dx) {
                const std::int32_t x = lw.x + dx, y = lw.y + dy;
                const bool under = up >= 0 && (x >> up) == here.x && (y >> up) == here.y;
                expected += under ? 1 : 0;
                const float e = texels[std::size_t(level) * 1024 * 4 + std::size_t(wrap_page(y) * 64 + wrap_page(x))];
                entries += e != 0.0f ? 1 : 0;
                if (under) CHECK(e == named);
            }
        CHECK(entries == expected);
    }
    // A page coarser than the coarsest level in use is left over from a longer distance: nothing reads it.
    write_page_table(pool, w, texels.data(), 0, 2);
    CHECK(std::all_of(texels.begin(), texels.end(), [](float e) { return e == 0.0f; }));
    // The header gives the shader the window's corner relative to the origin, in float range.
    std::vector<float> head(std::size_t(kShadowSunLevels) * 4, -1.0f);
    page_window_header(b, origin, w, head.data());
    CHECK(double(head[12]) == doctest::Approx(double(w[3].x) * 1.0 - 65536.0));
    CHECK(head[14] == float(wrap_page(w[3].x)));

    std::vector<std::uint32_t> marks(std::size_t(kShadowPageMarkWords), 0u);
    const int bit = 3 * kShadowPageLevelEntries + wrap_page(here.y) * 64 + wrap_page(here.x);
    marks[std::size_t(bit / 32)] |= 1u << (bit % 32);
    std::vector<ShadowPageKey> asked;
    decode_page_marks(marks, w, asked);
    REQUIRE(asked.size() == 1);
    CHECK(asked[0] == here);

    asked.clear();
    const int f = coarsest_page_level(200.0f);
    range_pages(b, camera, f, 200.0f, asked);
    CHECK(asked.size() >= 9);
    CHECK(asked.size() <= 25);
    for (const ShadowPageKey& k : asked) CHECK(w[std::size_t(f)].holds(k.x, k.y));
}

TEST_CASE("shadow pages: each camera has its own pages, in the pool, the dirty boxes and the table") {
    ShadowPagePool pool;
    pool.reset(16);
    ShadowPageKey mine = key_at(2, 3, 4), theirs = mine;
    mine.view = 1;
    theirs.view = 2;
    const int a = resident(pool, mine, 1), b = resident(pool, theirs, 1);
    REQUIRE(a >= 0);
    REQUIRE(b >= 0);
    CHECK(a != b);
    const double side = page_metres(2);
    const LightBox at = box(3 * side + 0.1, 4 * side + 0.1, 3 * side + 0.2, 4 * side + 0.2);
    CHECK(dirty_pages(pool, 0, std::span<const LightBox>(&at, 1), 1) == 1);
    CHECK(pool.pages()[std::size_t(a)].dirty);
    CHECK_FALSE(pool.pages()[std::size_t(b)].dirty);

    PageRects rects;
    build_page_rects(pool, 1, 8, rects, 2);
    CHECK(rects.slots.empty());  // the other camera's page is not this one's to draw
    build_page_rects(pool, 1, 8, rects, 1);
    REQUIRE(rects.slots.size() == 1);
    CHECK(rects.slots[0] == a);

    pool.release_view(1);
    CHECK(pool.resident() == 1);
    CHECK(pool.find(mine) == -1);
    CHECK(pool.find(theirs) == b);
}

TEST_CASE("shadow pages: slots kept back for the cameras still to ask") {
    ShadowPagePool pool;
    pool.reset(8);
    for (int i = 0; i < 8; ++i) {
        const int slot = pool.request(key_at(0, i, 0), 1, 3);
        CHECK((slot >= 0) == (i < 5));
    }
    CHECK(pool.request(key_at(0, 0, 0), 1, 3) >= 0);  // asked already this frame: it takes no new slot
    for (int i = 0; i < 3; ++i) CHECK(pool.request(key_at(4, i, 0), 1) >= 0);
    CHECK(pool.request(key_at(4, 3, 0), 1) == -1);
}

TEST_CASE("shadow pages: with more changing pages than a frame draws, every one has its turn") {
    ShadowPagePool pool;
    pool.reset(32);
    std::vector<int> slots;
    for (int i = 0; i < 12; ++i) slots.push_back(pool.request(key_at(1, i * 2, 0), 1));
    const int coarse = pool.request(key_at(9, 0, 0), 1);
    std::vector<int> turns(32, 0);
    std::vector<std::uint64_t> last(32, 1);
    PageRects rects;
    for (std::uint64_t frame = 1; frame <= 19; ++frame) {
        for (int i = 0; i < 12; ++i) pool.request(key_at(1, i * 2, 0), frame);
        pool.request(key_at(9, 0, 0), frame);
        for (const int s : slots) pool.set_dirty(s);
        if (frame == 1) pool.set_dirty(coarse);
        build_page_rects(pool, frame, 4, rects, kShadowAnyView, 9);
        REQUIRE(rects.slots.size() == 4);
        if (frame == 1) CHECK(std::count(rects.slots.begin(), rects.slots.end(), coarse) == 1);
        for (const int s : rects.slots) {
            ++turns[std::size_t(s)];
            CHECK(frame - last[std::size_t(s)] <= 6);  // never left behind for long
            last[std::size_t(s)] = frame;
            pool.set_drawn(s, frame);
        }
    }
    // 75 draws of fine pages among 12: six each, or seven.
    for (const int s : slots) {
        CHECK(turns[std::size_t(s)] >= 6);
        CHECK(turns[std::size_t(s)] <= 7);
    }
}

TEST_CASE("shadow pages: lamps that lose their picture every frame take turns and leave the still ones theirs") {
    constexpr int kMost = 8, kLamps = 30, kStill = 6;
    ShadowPagePool pool;
    pool.reset(256);
    std::vector<ShadowPageKey> keys;
    for (int i = 0; i < kLamps; ++i) keys.push_back({std::uint32_t(i + 1), std::uint8_t(kShadowFaceMips - 1), 0, 0, 0});
    for (int i = 0; i < kStill; ++i) keys.push_back({100, 0, 0, i * 2, 0});
    std::vector<int> slots;
    for (const ShadowPageKey& k : keys) slots.push_back(pool.request(k, 1));
    PageRects rects;
    build_page_rects(pool, 1, 1000, rects);
    for (const int s : rects.slots) pool.set_drawn(s, 1);
    REQUIRE(rects.slots.size() == keys.size());

    std::vector<std::uint64_t> last(256, 1);
    for (std::uint64_t frame = 2; frame <= 60; ++frame) {
        for (const ShadowPageKey& k : keys) pool.request(k, frame);
        for (int i = 0; i < kLamps; ++i) pool.dirty_light(std::uint32_t(i + 1), 0, true);
        for (int i = 0; i < kStill; ++i) pool.set_dirty(slots[std::size_t(kLamps + i)]);
        build_page_rects(pool, frame, kMost, rects);
        CHECK(rects.slots.size() == std::size_t(kMost));
        for (const int s : rects.slots) {
            last[std::size_t(s)] = frame;
            pool.set_drawn(s, frame);
        }
        // Six places a frame for the thirty lamps, two for the six pages that keep a picture.
        for (const int s : slots) CHECK(frame - last[std::size_t(s)] <= 6);
    }
}

TEST_CASE("shadow pages: more wide pages changing than a frame draws leave no fine page behind") {
    // Lamps that move dirty the one wide page of each face every frame; the sun's coarse levels do the same when it turns.
    constexpr int kMost = 8, kCoarsest = 9;
    ShadowPagePool pool;
    pool.reset(256);
    std::vector<ShadowPageKey> keys;
    for (std::uint32_t light = 1; light <= 20; ++light)  // lamps: the whole face in one page
        keys.push_back({light, std::uint8_t(kShadowFaceMips - 1), 0, 0, 0});
    for (int i = 0; i < 4; ++i) keys.push_back({0, std::uint8_t(kCoarsest), 0, i, 0});  // the sun's widest
    for (int i = 0; i < 5; ++i) keys.push_back({0, 1, 0, i * 2, 0});                    // ... and fine pages of both
    for (int i = 0; i < 5; ++i) keys.push_back({1, 0, 0, i * 2, 0});
    std::vector<int> slots;
    for (const ShadowPageKey& k : keys) slots.push_back(pool.request(k, 1));
    PageRects rects;
    build_page_rects(pool, 1, 1000, rects, 0, kCoarsest);
    for (const int s : rects.slots) pool.set_drawn(s, 1);
    REQUIRE(rects.slots.size() == keys.size());

    const std::uint64_t within = (keys.size() + kMost - 1) / kMost + 1;
    std::vector<std::uint64_t> last(256, 1);
    for (std::uint64_t frame = 2; frame <= 40; ++frame) {
        for (const ShadowPageKey& k : keys) pool.request(k, frame);
        for (const int s : slots) pool.set_dirty(s);
        build_page_rects(pool, frame, kMost, rects, 0, kCoarsest);
        CHECK(rects.slots.size() == std::size_t(kMost));
        for (const int s : rects.slots) {
            last[std::size_t(s)] = frame;
            pool.set_drawn(s, frame);
        }
        for (const int s : slots) CHECK(frame - last[std::size_t(s)] < within);
    }

    // A page that changed once, among wide ones that change every frame.
    const int still = slots.back();
    for (const ShadowPageKey& k : keys) pool.request(k, 41);
    build_page_rects(pool, 41, 1000, rects, 0, kCoarsest);
    for (const int s : rects.slots) pool.set_drawn(s, 41);
    pool.set_dirty(still);
    bool done = false;
    for (std::uint64_t frame = 42; frame < 42 + within && !done; ++frame) {
        for (const ShadowPageKey& k : keys) pool.request(k, frame);
        for (std::size_t i = 0; i < 24; ++i) pool.set_dirty(slots[i]);
        build_page_rects(pool, frame, kMost, rects, 0, kCoarsest);
        for (const int s : rects.slots) {
            done = done || s == still;
            pool.set_drawn(s, frame);
        }
    }
    CHECK(done);
}

TEST_CASE("shadow pages: what is looked up without the prepass asks for the pages under its boxes in the view") {
    const ClipmapBasis b = clipmap_basis(Vec3{0, 0, -1});  // right +x, up +y
    // A camera at the origin looking down -z, 90 degrees both ways: at view depth d it sees x and y in -d..d.
    DepthRays rays;
    const Vec3 to[4] = {{-1, -1, -1}, {1, -1, -1}, {1, 1, -1}, {-1, 1, -1}};
    for (int i = 0; i < 4; ++i) rays.at[i] = {}, rays.step[i] = to[i];
    const int level = 3;  // pages of 1 m
    const PageWindow window = page_window(b, DVec3{}, level);
    const auto pages = [&](std::initializer_list<std::pair<Vec3, Vec3>> world, const PageWindow& w) {
        std::vector<LightBox> boxes;
        for (const auto& [bmin, bmax] : world) {
            LightBox lb;
            REQUIRE(light_box(b, DVec3{}, bmin, bmax, lb));
            boxes.push_back(lb);
        }
        std::vector<ShadowPageKey> out;
        slab_pages(b, DVec3{}, rays, 10.0f, 20.0f, boxes, level, w, 7, out);
        for (const ShadowPageKey& k : out) CHECK((k.view == 7 && k.level == level && w.holds(k.x, k.y)));
        return out.size();
    };
    const std::pair<Vec3, Vec3> inside{{0.25f, 0.25f, -15}, {3.75f, 1.75f, -14}};
    CHECK(pages({inside}, window) == 8);
    CHECK(pages({inside, inside}, window) == 8);                                   // each page once
    CHECK(pages({{{0.25f, 0.25f, -9}, {3.75f, 1.75f, -8}}}, window) == 0);         // nearer than the slab
    CHECK(pages({{{0.25f, 0.25f, -31}, {3.75f, 1.75f, -30}}}, window) == 0);       // farther
    CHECK(pages({{{15.25f, 0.25f, -11}, {16.75f, 1.75f, -10.5f}}}, window) == 0);  // beside the view at its depth
    CHECK(pages({inside}, PageWindow{2, 0}) == 4);                                 // only what the window holds
    CHECK(pages({{{-1000, 0.25f, -15}, {1000, 0.75f, -14}}}, window) >= 30);  // a wide floor: the view's width of it
    CHECK(pages({{{-1000, 0.25f, -15}, {1000, 0.75f, -14}}}, window) <= 32);
}
