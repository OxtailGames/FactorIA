// The CPU side of the virtual shadows of spot, point and area lights (src/shadow_light_pages.h). No GPU: the faces and their
// pages, the level of a pixel, what a box covers of a face, what turns a page dirty, the table a lookup reads and the order of
// importance.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <vector>

#include "shadow_light_pages.h"
#include "shadow_pages.h"

using namespace fa;
using namespace fa::render;

namespace {
// Clip space of a local point under `m`: x, y, z, w.
Vec4 clip(const Mat4& m, Vec3 p) {
    Vec4 c;
    c.x = m.at(0, 0) * p.x + m.at(1, 0) * p.y + m.at(2, 0) * p.z + m.at(3, 0);
    c.y = m.at(0, 1) * p.x + m.at(1, 1) * p.y + m.at(2, 1) * p.z + m.at(3, 1);
    c.z = m.at(0, 2) * p.x + m.at(1, 2) * p.y + m.at(2, 2) * p.z + m.at(3, 2);
    c.w = m.at(0, 3) * p.x + m.at(1, 3) * p.y + m.at(2, 3) * p.z + m.at(3, 3);
    return c;
}
// The point of a face's coordinates (u, v) at `depth` metres along its axis.
Vec3 on_face(const LightFace& f, float u, float v, float depth) {
    return f.position + (f.forward + f.right * ((2 * u - 1) * f.tanHalf) + f.up * ((2 * v - 1) * f.tanHalf)) * depth;
}
ShadowPageKey light_key(std::uint32_t light, int mip, int x, int y, int face = 0) {
    return ShadowPageKey{light, std::uint8_t(mip), std::uint8_t(face), x, y, 0};
}
}  // namespace

TEST_CASE("shadow light pages: the pyramid of a face and its offsets") {
    int entries = 0;
    for (int mip = 0; mip < kShadowFaceMips; ++mip) {
        CHECK(face_level_offset(0, mip) == entries);
        entries += face_pages(mip) * face_pages(mip);
    }
    CHECK(entries == kShadowFaceEntries);
    CHECK(face_level_offset(0, kShadowFaceMips) == entries);
    CHECK(face_level_offset(3, 4) == 16);
    CHECK(face_level_offset(3, 6) == 21);
    CHECK(face_level_offset(5, 6) == 1);
    CHECK(face_pages(6) == 0);
    CHECK(6 * kShadowFaceEntries <= kShadowLightMarkWords * 32);
}

TEST_CASE("shadow light pages: the level follows the size of a texel on screen") {
    // A cube face has 2 m / 4096 texels per metre of distance: a pixel as wide as a texel takes the finest level.
    const float texel = 2.0f / 4096.0f;
    CHECK(light_page_mip(texel, 1.0f, 1.0f, 0, 0) == 0);
    CHECK(light_page_mip(2.0f * texel, 1.0f, 1.0f, 0, 0) == 1);
    CHECK(light_page_mip(3.9f * texel, 1.0f, 1.0f, 0, 0) == 1);
    CHECK(light_page_mip(4.0f * texel, 1.0f, 1.0f, 0, 0) == 2);
    CHECK(light_page_mip(texel, 8.0f, 1.0f, 0, 0) == 0);            // never finer than the face has
    CHECK(light_page_mip(8.0f * texel, 1.0f, 1.0f, 1.0f, 0) == 4);  // a bias of one level
    CHECK(light_page_mip(1000.0f, 1.0f, 1.0f, 0, 0) == 5);
    CHECK(light_page_mip(texel, 1.0f, 1.0f, 0, 2) == 2);
    CHECK(light_page_mip(std::nanf(""), 1.0f, 1.0f, 0, 1) == 1);
    CHECK(finest_mip_for_resolution(0) == 0);
    CHECK(finest_mip_for_resolution(8192) == 0);
    CHECK(finest_mip_for_resolution(1024) == 2);
    CHECK(finest_mip_for_resolution(1000) == 2);
    CHECK(finest_mip_for_resolution(1025) == 1);
    CHECK(finest_mip_for_resolution(64) == 5);
}

TEST_CASE("shadow light pages: a rectangle of pages is drawn over its own part of the face") {
    for (int face = 0; face < 6; ++face) {
        const LightFace f = light_face({1, 2, 3}, {0, -1, 0}, 10.0f, 0.0f, true, face);
        CHECK(length(cross(f.forward, f.up) - f.right) < 1e-5f);
        PageRect rect;
        rect.level = 3;  // 4 pages a side
        rect.x = 1;
        rect.y = 2;
        rect.w = 2;
        rect.h = 1;
        const FaceRect uv = light_rect_uv(rect);
        CHECK(uv.u0 == doctest::Approx(0.25f - 0.25f / 32));
        CHECK(uv.u1 == doctest::Approx(0.75f + 0.25f / 32));
        CHECK(uv.v0 == doctest::Approx(0.5f - 0.25f / 32));
        for (const bool zeroToOne : {true, false}) {
            const Mat4 m = light_page_matrix(f, rect, zeroToOne, !zeroToOne);
            for (const float depth : {f.nearPlane, 4.0f, f.farPlane}) {
                const Vec4 lo = clip(m, on_face(f, uv.u0, uv.v0, depth)), hi = clip(m, on_face(f, uv.u1, uv.v1, depth));
                CHECK(lo.w == doctest::Approx(depth));
                CHECK(lo.x / lo.w == doctest::Approx(-1.0f));
                CHECK(lo.y / lo.w == doctest::Approx(-1.0f));
                CHECK(hi.x / hi.w == doctest::Approx(1.0f));
                CHECK(hi.y / hi.w == doctest::Approx(1.0f));
                // The stored depth is the atlas tiles': far (w - near) / (w (far - near)).
                const float stored = zeroToOne ? lo.z / lo.w : 0.5f * (lo.z / lo.w) + 0.5f;
                CHECK(stored ==
                      doctest::Approx(f.farPlane * (depth - f.nearPlane) / (depth * (f.farPlane - f.nearPlane)))
                          .epsilon(1e-4));
            }
        }
    }
    const LightFace spot = light_face({0, 0, 0}, {0, -1, 0}, 8.0f, 30.0f, false, 0);
    CHECK(spot.tanHalf == doctest::Approx(std::tan(radians(30.0f))));
    CHECK(spot.forward.y == doctest::Approx(-1.0f));
    CHECK(spot.nearPlane == doctest::Approx(0.05f));
    CHECK(spot.farPlane == 8.0f);
}

TEST_CASE("shadow light pages: what a box covers of a face, its guard included") {
    const LightFace f = light_face({0, 0, 0}, {0, 0, -1}, 10.0f, 45.0f, false, 0);  // tanHalf 1, looking down -z
    const auto box_at = [&](float u, float v, float depth, float half, FaceRect& out) {
        const Vec3 c = on_face(f, u, v, depth), h{half, half, half};
        return face_box_rect(f, c - h, c + h, out);
    };
    FaceRect r;
    REQUIRE(box_at(0.25f, 0.75f, 4.0f, 0.1f, r));
    CHECK(r.u0 > 0.2f);
    CHECK(r.u1 < 0.3f);
    CHECK(r.v0 > 0.7f);
    CHECK(r.v1 < 0.8f);
    CHECK_FALSE(box_at(1.5f, 0.5f, 4.0f, 0.1f, r));   // beside the face
    CHECK_FALSE(box_at(0.5f, 0.5f, 12.0f, 0.1f, r));  // past the range
    CHECK_FALSE(box_at(0.5f, 0.5f, -4.0f, 0.1f, r));  // behind the light
    // Just over the edge: inside the guard of the coarsest page.
    REQUIRE(box_at(1.02f, 0.5f, 4.0f, 0.001f, r));
    CHECK(r.u0 > 1.0f);
    // Around the light: the whole face.
    REQUIRE(face_box_rect(f, {-1, -1, -1}, {1, 1, 1}, r));
    CHECK(r.u0 == doctest::Approx(-kShadowFaceGuard));
    CHECK(r.u1 == doctest::Approx(1.0f + kShadowFaceGuard));
    CHECK_FALSE(face_box_rect(f, {1, 1, 1}, {0, 0, 0}, r));  // inside out

    FaceMask mask;
    CHECK_FALSE(mask.any());
    REQUIRE(box_at(0.26f, 0.74f, 4.0f, 0.01f, r));  // cell (8, 23) of 32
    mask.add(r);
    CHECK(mask.touches(0, 8, 23));
    CHECK(mask.touches(0, 9, 23));  // a neighbour keeps it in its guard
    CHECK_FALSE(mask.touches(0, 10, 23));
    CHECK(mask.touches(1, 4, 11));
    CHECK(mask.touches(5, 0, 0));
    CHECK_FALSE(mask.touches(2, 0, 0));
    CHECK_FALSE(mask.touches(0, 32, 0));
    mask.all();
    CHECK(mask.touches(0, 31, 31));
}

TEST_CASE("shadow light pages: a face is in view when its pyramid can be") {
    const Mat4 proj = Mat4::perspective(60.0f, 1.0f, 0.1f, 100.0f, true);
    const Mat4 view = Mat4::look_at({0, 0, 0}, {0, 0, -1}, {0, 1, 0});
    const Mat4 vp = proj * view;
    // A light 20 m ahead: all of its faces. The same light behind the camera: only none that looks away.
    for (int face = 0; face < 6; ++face)
        CHECK(face_in_view(light_face({0, 0, -20}, {0, 0, -1}, 3.0f, 0, true, face), vp));
    int behind = 0;
    for (int face = 0; face < 6; ++face)
        behind += face_in_view(light_face({0, 0, 20}, {0, 0, -1}, 3.0f, 0, true, face), vp) ? 1 : 0;
    CHECK(behind == 0);
    CHECK_FALSE(face_in_view(light_face({0, 40, -20}, {0, 1, 0}, 3.0f, 20.0f, false, 0), vp));
}

TEST_CASE("shadow light pages: a caster's box and a light's change turn their pages dirty") {
    ShadowPagePool pool;
    pool.reset(16);
    const ShadowPageKey keys[] = {light_key(7, 5, 0, 0), light_key(7, 0, 8, 23), light_key(7, 0, 0, 0),
                                  light_key(7, 0, 8, 23, 1), light_key(9, 0, 8, 23)};
    std::vector<int> slots;
    for (const ShadowPageKey& k : keys) {
        slots.push_back(pool.request(k, 1));
        pool.set_drawn(slots.back(), 1);
    }
    std::array<FaceMask, 6> masks{};
    masks[0].add({0.26f, 0.73f, 0.27f, 0.74f});
    CHECK(dirty_light_pages(pool, 7, 0, masks) == 2);
    const auto dirty = [&](int i) { return pool.pages()[std::size_t(slots[std::size_t(i)])].dirty; };
    CHECK(dirty(0));
    CHECK(dirty(1));
    CHECK_FALSE(dirty(2));
    CHECK_FALSE(dirty(3));  // another face
    CHECK_FALSE(dirty(4));  // another light
    pool.dirty_light(9, 0, false);
    CHECK(dirty(4));
    CHECK(pool.pages()[std::size_t(slots[4])].drawn);
    pool.dirty_light(9, 0, true);
    CHECK_FALSE(pool.pages()[std::size_t(slots[4])].drawn);

    ShadowLightShape a;
    a.position = {100000.0, 2.0, 3.0};
    a.range = 10.0f;
    a.cube = false;
    a.spotAngle = 30.0f;
    ShadowLightShape b = a;
    CHECK(light_change(a, b) == LightChange::None);
    b.position.x += 2e-4;  // a floating origin's rounding
    CHECK(light_change(a, b) == LightChange::None);
    b.position.x = a.position.x + 0.05;
    CHECK(light_change(a, b) == LightChange::Redraw);
    b.position.x = a.position.x + 3.0;
    CHECK(light_change(a, b) == LightChange::Jump);
    b = a;
    b.range = 10.3f;  // a flickering range
    CHECK(light_change(a, b) == LightChange::Redraw);
    b.range = 20.0f;
    CHECK(light_change(a, b) == LightChange::Jump);
    b = a;
    b.direction = normalize(Vec3{0.02f, 0, -1});
    CHECK(light_change(a, b) == LightChange::Redraw);
    b.direction = {1, 0, 0};
    CHECK(light_change(a, b) == LightChange::Jump);
    b = a;
    b.spotAngle = 33.0f;
    CHECK(light_change(a, b) == LightChange::Redraw);
    // A point light has no direction.
    a.cube = true;
    b = a;
    b.direction = {1, 0, 0};
    CHECK(light_change(a, b) == LightChange::None);
}

TEST_CASE("shadow light pages: the table of a face holds the drawn page of each place or a coarser one") {
    std::vector<float> table{9, 9, 9, 9};  // appended after what is there
    CHECK(pack_face_table({}, table) == -1);
    CHECK(table.size() == 4);
    const FacePage pages[] = {{3, 2, 1, 30.0f}, {5, 0, 0, 50.0f}, {4, 1, 1, 40.0f}};
    CHECK(pack_face_table(pages, table) == 3);
    REQUIRE(table.size() == 4 + 24);  // 16 + 4 + 1 entries, whole texels
    const float* t = table.data() + 4;
    CHECK(t[1 * 4 + 2] == 30.0f);  // its own page
    CHECK(t[0] == 50.0f);          // nothing finer than the whole face
    CHECK(t[3 * 4 + 3] == 40.0f);  // under the level 4 page of (1, 1)
    CHECK(t[face_level_offset(3, 4) + 3] == 40.0f);
    CHECK(t[face_level_offset(3, 4) + 1] == 50.0f);
    CHECK(t[face_level_offset(3, 5)] == 50.0f);
    // Without the coarsest page a place with nothing is 0.
    std::vector<float> fine;
    const FacePage one[] = {{4, 0, 0, 7.0f}};
    CHECK(pack_face_table(one, fine) == 4);
    REQUIRE(fine.size() == 8);
    CHECK(fine[0] == 7.0f);
    CHECK(fine[1] == 0.0f);
    CHECK(fine[4] == 0.0f);
}

TEST_CASE("shadow light pages: the mark words name the pages of a light") {
    std::vector<std::uint32_t> words(kShadowLightMarkWords, 0);
    const auto mark = [&](int face, int mip, int x, int y) {
        const int bit = face * kShadowFaceEntries + face_level_offset(0, mip) + y * face_pages(mip) + x;
        words[std::size_t(bit / 32)] |= std::uint32_t(1) << (bit % 32);
    };
    mark(0, 0, 0, 0);
    mark(0, 0, 31, 31);
    mark(2, 1, 3, 4);
    mark(5, 5, 0, 0);
    std::vector<ShadowPageKey> out;
    decode_light_marks(words, 12, 3, out);
    REQUIRE(out.size() == 4);
    CHECK(out[0] == ShadowPageKey{12, 0, 0, 0, 0, 3});
    CHECK(out[1] == ShadowPageKey{12, 0, 0, 31, 31, 3});
    CHECK(out[2] == ShadowPageKey{12, 1, 2, 3, 4, 3});
    CHECK(out[3] == ShadowPageKey{12, 5, 5, 0, 0, 3});
}

TEST_CASE("shadow light pages: a full pool leaves out the least important, and it is deterministic") {
    // Sun coarse, the lights' coarsest pages, then by rank with the coarser levels first.
    std::vector<std::pair<ShadowPageKey, int>> asked = {
        {light_key(3, 0, 0, 0), 2},          {light_key(2, 0, 0, 0), 1},           {light_key(2, 3, 0, 0), 1},
        {light_key(3, 5, 0, 0), 2},          {ShadowPageKey{0, 2, 0, 0, 0, 0}, 0}, {light_key(2, 5, 0, 0), 1},
        {ShadowPageKey{0, 9, 0, 0, 0, 0}, 0}};
    std::sort(asked.begin(), asked.end(),
              [](const auto& a, const auto& b) { return request_before(a.first, a.second, b.first, b.second, 9); });
    const std::vector<std::pair<int, int>> want = {{0, 9}, {2, 5}, {3, 5}, {0, 2}, {2, 3}, {2, 0}, {3, 0}};
    for (std::size_t i = 0; i < want.size(); ++i) {
        CHECK(int(asked[i].first.light) == want[i].first);
        CHECK(int(asked[i].first.level) == want[i].second);
    }
    ShadowPagePool pool;
    pool.reset(5);
    std::vector<bool> got;
    for (const auto& [key, rank] : asked) got.push_back(pool.request(key, 1) >= 0);
    CHECK(got == std::vector<bool>{true, true, true, true, true, false, false});

    // Over the budget the least important light that has detail to lose loses it: not one with its coarse pages only.
    std::vector<PageDemand> demands = {{600, 1e30f, 0, 0}, {6, 0.1f, 0, 6}, {300, 0.5f, 0, 6}, {200, 2.0f, 0, 6}};
    int cooldown = 0;
    CHECK(step_page_bias(demands, 1000, cooldown));  // what the first of them saves is enough
    CHECK(demands[0].bias == 0);
    CHECK(demands[1].bias == 0);
    CHECK(demands[2].bias == doctest::Approx(kShadowPageBiasStep));
    CHECK(demands[3].bias == 0);
    CHECK_FALSE(step_page_bias(demands, 900, cooldown));  // the marks that show it arrive late
}

TEST_CASE("shadow light pages: coarsest pages are drawn before finer ones") {
    ShadowPagePool pool;
    pool.reset(16);
    pool.request(light_key(1, 0, 0, 0), 1);
    pool.request(light_key(1, 4, 0, 0), 1);
    const int coarse = pool.request(light_key(1, 5, 0, 0, 1), 1);
    PageRects rects;
    build_page_rects(pool, 1, 1, rects, 0, 10);
    REQUIRE(rects.slots.size() == 1);
    CHECK(rects.slots[0] == coarse);
}

TEST_CASE(
    "shadow light pages: the budget step takes detail from the least important light and never its coarsest pages") {
    // The sun, a lamp that only has its coarsest pages (nothing to give up) and two more.
    std::array<PageDemand, 4> d{PageDemand{40, 1e30f, 0.0f, 0}, PageDemand{6, 0.1f, 0.0f, 6},
                                PageDemand{40, 0.5f, 0.0f, 6}, PageDemand{40, 4.0f, 0.0f, 6}};
    int cooldown = 0;
    // One step of the least important that has something to give is enough here (half a level halves what it has
    // beyond its coarsest pages: 126 asked becomes 109).
    CHECK(step_page_bias(d, 110, cooldown));
    CHECK(d[0].bias == 0.0f);
    CHECK(d[1].bias == 0.0f);
    CHECK(d[2].bias == kShadowPageBiasStep);
    CHECK(d[3].bias == 0.0f);
    // Where one is not enough, the next one steps in the same call: a hundred lights do not take a hundred calls. The
    // sun, the most important, is left alone, and nothing steps twice.
    for (PageDemand& p : d) p.bias = 0;
    cooldown = 0;
    CHECK(step_page_bias(d, 100, cooldown));
    CHECK(d[0].bias == 0.0f);
    CHECK(d[2].bias == kShadowPageBiasStep);
    CHECK(d[3].bias == kShadowPageBiasStep);
}
