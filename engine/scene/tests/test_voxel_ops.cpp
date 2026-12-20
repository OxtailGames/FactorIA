#include <doctest.h>

#include <cmath>
#include <limits>

#include "fa/scene/voxel_ops.h"

using namespace fa;

namespace {

VoxelCoord C(int x, int y, int z) { return {x, y, z}; }

// An edit must list each cell once and undo/redo must be exact.
template <class F>
std::vector<VoxelChange> checked(VoxelGrid& g, F&& edit) {
    const VoxelGrid before = g;
    auto r = edit(g);
    REQUIRE(r.ok());
    const VoxelGrid after = g;
    const auto& ch = r.value();
    for (std::size_t i = 0; i < ch.size(); ++i) {
        CHECK(ch[i].before != ch[i].after);
        CHECK(before.get(ch[i].at.x, ch[i].at.y, ch[i].at.z) == ch[i].before);
        CHECK(after.get(ch[i].at.x, ch[i].at.y, ch[i].at.z) == ch[i].after);
        for (std::size_t j = i + 1; j < ch.size(); ++j) CHECK_FALSE(ch[i].at == ch[j].at);
    }
    CHECK(voxel_apply_changes(g, ch, true) == ch.size());
    CHECK(g == before);
    CHECK(voxel_apply_changes(g, ch, false) == ch.size());
    CHECK(g == after);
    return ch;
}

}  // namespace

TEST_CASE("voxel_ops: set, clipping and duplicates") {
    VoxelGrid g(3, 3, 3);
    std::vector<VoxelCell> cells = {{C(0, 0, 0), 5},  {C(1, 1, 1), 2}, {C(9, 0, 0), 1},
                                    {C(-1, 0, 0), 1}, {C(0, 0, 0), 7}, {C(1, 1, 1), 0}};
    auto ch = checked(g, [&](VoxelGrid& x) { return voxel_set(x, cells); });
    REQUIRE(ch.size() == 1);  // (1,1,1) went back to 0, so it is not a change
    CHECK(ch[0].at == C(0, 0, 0));
    CHECK(ch[0].before == 0);
    CHECK(ch[0].after == 7);
    CHECK(g.filled() == 1);
}

TEST_CASE("voxel_ops: box in any order, clipped, order of changes") {
    VoxelGrid g(4, 4, 4);
    auto ch = checked(g, [](VoxelGrid& x) { return voxel_box(x, C(2, 1, -3), C(1, 0, 1), 3); });
    CHECK(ch.size() == 2 * 2 * 2);
    CHECK(ch[0].at == C(1, 0, 0));  // y outer, then z, then x
    CHECK(ch[1].at == C(2, 0, 0));
    CHECK(ch[2].at == C(1, 0, 1));
    CHECK(g.get(2, 1, 1) == 3);
    CHECK(g.get(2, 2, 1) == 0);
    // Removing writes 0.
    auto rm = checked(g, [](VoxelGrid& x) { return voxel_box(x, C(0, 0, 0), C(3, 3, 3), 0); });
    CHECK(rm.size() == 8);
    CHECK(g.filled() == 0);
}

TEST_CASE("voxel_ops: caps are refused before anything is written") {
    VoxelGrid g(4, 4, 4);
    const VoxelGrid orig = g;
    CHECK_FALSE(voxel_box(g, C(0, 0, 0), C(1 << 20, 1 << 20, 1 << 20), 1).ok());
    CHECK_FALSE(voxel_box(g, C(-2147483647, 0, 0), C(2147483647, 0, 0), 1).ok());
    CHECK_FALSE(voxel_sphere(g, C(0, 0, 0), 200, 1).ok());
    CHECK_FALSE(voxel_sphere(g, C(0, 0, 0), 2147483647, 1).ok());
    CHECK_FALSE(voxel_sphere(g, C(0, 0, 0), -1, 1).ok());
    CHECK_FALSE(voxel_paint_box(g, C(0, 0, 0), C(1 << 20, 0, 1 << 20), 1).ok());
    auto e = voxel_box(g, C(0, 0, 0), C(1 << 20, 1 << 20, 1 << 20), 1);
    CHECK_FALSE(e.error().hint.empty());
    CHECK(g == orig);
    // A box big but within the cap is allowed and clipped.
    CHECK(voxel_box(g, C(-100, -100, -100), C(100, 100, 100), 1).ok());
    CHECK(g.filled() == 64);
    // A broken grid is refused.
    VoxelGrid bad;
    bad.sx = bad.sy = bad.sz = 2;
    CHECK_FALSE(voxel_box(bad, C(0, 0, 0), C(1, 1, 1), 1).ok());
}

TEST_CASE("voxel_ops: sphere is symmetric and uses dx2+dy2+dz2 <= r2") {
    VoxelGrid g(9, 9, 9);
    auto ch = checked(g, [](VoxelGrid& x) { return voxel_sphere(x, C(4, 4, 4), 2, 1); });
    CHECK(ch.size() == 33);  // 1 + 6 + 12 + 8 + 6 (the 6 at distance 2)
    CHECK(g.get(6, 4, 4) == 1);
    CHECK(g.get(5, 5, 5) == 1);
    CHECK(g.get(6, 5, 4) == 0);  // 5 > 4
    for (int x = 0; x < 9; ++x)
        for (int y = 0; y < 9; ++y)
            for (int z = 0; z < 9; ++z) {
                CHECK(g.get(x, y, z) == g.get(8 - x, y, z));
                CHECK(g.get(x, y, z) == g.get(x, 8 - y, z));
                CHECK(g.get(x, y, z) == g.get(x, y, 8 - z));
                CHECK(g.get(x, y, z) == g.get(y, x, z));
            }
    VoxelGrid one(3, 3, 3);
    CHECK(voxel_sphere(one, C(1, 1, 1), 0, 2).value().size() == 1);
    // A centre outside the grid is clipped.
    VoxelGrid h(3, 3, 3);
    auto r = voxel_sphere(h, C(-1, 1, 1), 2, 1);
    REQUIRE(r.ok());
    CHECK(h.get(0, 1, 1) == 1);
    CHECK(h.get(1, 1, 1) == 1);
    CHECK(h.get(2, 1, 1) == 0);
}

TEST_CASE("voxel_ops: flood fill") {
    VoxelGrid g(5, 3, 1);
    // A wall at x == 2 splits the grid in two.
    for (int y = 0; y < 3; ++y) g.set(2, y, 0, 4);
    auto ch = checked(g, [](VoxelGrid& x) { return voxel_fill(x, C(0, 0, 0), 9); });
    CHECK(ch.size() == 6);
    CHECK(g.get(1, 2, 0) == 9);
    CHECK(g.get(3, 0, 0) == 0);
    CHECK(ch[0].at == C(0, 0, 0));
    // Fill the wall (same value 4 region) with 6.
    auto w = checked(g, [](VoxelGrid& x) { return voxel_fill(x, C(2, 1, 0), 6); });
    CHECK(w.size() == 3);
    // Same value: nothing. Outside: an error.
    CHECK(voxel_fill(g, C(0, 0, 0), 9).value().empty());
    CHECK_FALSE(voxel_fill(g, C(5, 0, 0), 1).ok());
    // Diagonals are not connected.
    VoxelGrid d(2, 2, 1);
    d.set(0, 0, 0, 1);
    d.set(1, 1, 0, 1);
    CHECK(voxel_fill(d, C(0, 0, 0), 2).value().size() == 1);
    // Fill empty with value 0 -> 3 over a whole empty grid
    VoxelGrid e(3, 3, 3);
    CHECK(voxel_fill(e, C(1, 1, 1), 3).value().size() == 27);
}

TEST_CASE("voxel_ops: extrude +2, -1, region and errors") {
    VoxelGrid g(5, 5, 1);
    // A 2x2 plate of colours 1 (3 cells) and 2 at y = 0, an unrelated cell at x = 4.
    g.set(0, 0, 0, 1);
    g.set(1, 0, 0, 1);
    g.set(0, 1, 0, 2);
    g.set(4, 0, 0, 1);
    // Top faces (+Y). Cell (0,1) is on top of (0,0); (1,0) top is exposed, (0,0) top is covered.
    auto ch = checked(g, [](VoxelGrid& x) { return voxel_extrude(x, C(1, 0, 0), VoxelFace::PosY, 2, false); });
    // Region: (1,0) only (4-connected in the x-z plane at the same exposed face: (0,0) is covered, (4,0) is not adjacent).
    CHECK(ch.size() == 2);
    CHECK(g.get(1, 1, 0) == 1);
    CHECK(g.get(1, 2, 0) == 1);
    CHECK(g.get(4, 1, 0) == 0);

    // Colour-restricted and any-colour regions along +X faces.
    VoxelGrid h(6, 1, 3);
    h.set(2, 0, 0, 1);
    h.set(2, 0, 1, 2);
    h.set(2, 0, 2, 1);
    auto same = checked(h, [](VoxelGrid& x) { return voxel_extrude(x, C(2, 0, 0), VoxelFace::PosX, 1, true); });
    CHECK(same.size() == 1);
    CHECK(h.get(3, 0, 0) == 1);
    CHECK(h.get(3, 0, 1) == 0);
    VoxelGrid k(6, 1, 3);
    k.set(2, 0, 0, 1);
    k.set(2, 0, 1, 2);
    k.set(2, 0, 2, 1);
    auto many = checked(k, [](VoxelGrid& x) { return voxel_extrude(x, C(2, 0, 1), VoxelFace::PosX, 2, false); });
    CHECK(many.size() == 6);
    CHECK(k.get(3, 0, 1) == 2);  // each copy keeps its own colour
    CHECK(k.get(4, 0, 2) == 1);
    CHECK(many[0].at == C(3, 0, 1));  // nearest layer first, the picked cell first in it

    // Negative: removes the face layer.
    VoxelGrid m(3, 3, 1);
    (void)voxel_box(m, C(0, 0, 0), C(2, 2, 0), 5);
    auto neg = checked(m, [](VoxelGrid& x) { return voxel_extrude(x, C(1, 2, 0), VoxelFace::PosY, -1, true); });
    CHECK(neg.size() == 3);
    CHECK(m.get(1, 2, 0) == 0);
    CHECK(m.get(1, 1, 0) == 5);
    auto neg2 = checked(m, [](VoxelGrid& x) { return voxel_extrude(x, C(0, 1, 0), VoxelFace::PosY, -2, true); });
    CHECK(neg2.size() == 6);  // layers y=1 and y=0 of the 3 columns
    CHECK(m.filled() == 0);

    // Errors: covered face, empty cell, outside; layers 0 does nothing.
    VoxelGrid e(2, 2, 1);
    (void)voxel_box(e, C(0, 0, 0), C(1, 1, 0), 1);
    CHECK_FALSE(voxel_extrude(e, C(0, 0, 0), VoxelFace::PosY, 1, false).ok());
    CHECK_FALSE(voxel_extrude(e, C(5, 0, 0), VoxelFace::PosY, 1, false).ok());
    CHECK(voxel_extrude(e, C(0, 1, 0), VoxelFace::PosY, 0, false).value().empty());
    // Clipped by the border.
    CHECK(voxel_extrude(e, C(0, 1, 0), VoxelFace::PosY, 5, false).value().empty());
}

TEST_CASE("voxel_ops: mirror modes") {
    VoxelGrid base(5, 1, 1);
    base.set(0, 0, 0, 1);
    base.set(1, 0, 0, 2);
    base.set(2, 0, 0, 3);
    base.set(4, 0, 0, 9);
    {
        VoxelGrid g = base;
        checked(g, [](VoxelGrid& x) { return voxel_mirror(x, VoxelAxis::X, VoxelMirrorMode::LowToHigh); });
        const std::uint8_t want[5] = {1, 2, 3, 2, 1};
        for (int i = 0; i < 5; ++i) CHECK(g.get(i, 0, 0) == want[i]);
    }
    {
        VoxelGrid g = base;
        checked(g, [](VoxelGrid& x) { return voxel_mirror(x, VoxelAxis::X, VoxelMirrorMode::HighToLow); });
        const std::uint8_t want[5] = {9, 0, 3, 0, 9};
        for (int i = 0; i < 5; ++i) CHECK(g.get(i, 0, 0) == want[i]);
    }
    {
        VoxelGrid g = base;
        auto ch = checked(g, [](VoxelGrid& x) { return voxel_mirror(x, VoxelAxis::X, VoxelMirrorMode::Flip); });
        const std::uint8_t want[5] = {9, 0, 3, 2, 1};
        for (int i = 0; i < 5; ++i) CHECK(g.get(i, 0, 0) == want[i]);
        CHECK(ch.size() == 4);
    }
    // Even side and another axis.
    VoxelGrid e(1, 4, 1);
    e.set(0, 0, 0, 1);
    e.set(0, 1, 0, 2);
    checked(e, [](VoxelGrid& x) { return voxel_mirror(x, VoxelAxis::Y, VoxelMirrorMode::LowToHigh); });
    CHECK(e.get(0, 2, 0) == 2);
    CHECK(e.get(0, 3, 0) == 1);
    // Z axis flip
    VoxelGrid z(1, 1, 3);
    z.set(0, 0, 0, 4);
    checked(z, [](VoxelGrid& x) { return voxel_mirror(x, VoxelAxis::Z, VoxelMirrorMode::Flip); });
    CHECK(z.get(0, 0, 2) == 4);
    CHECK(z.get(0, 0, 0) == 0);
}

TEST_CASE("voxel_ops: paint recolours only filled cells") {
    VoxelGrid g(4, 1, 1);
    g.set(0, 0, 0, 1);
    g.set(1, 0, 0, 2);
    g.set(2, 0, 0, 1);
    auto a = checked(g, [](VoxelGrid& x) { return voxel_paint_box(x, C(0, 0, 0), C(3, 0, 0), 7, 1); });
    CHECK(a.size() == 2);
    CHECK(g.get(0, 0, 0) == 7);
    CHECK(g.get(1, 0, 0) == 2);
    CHECK(g.get(3, 0, 0) == 0);
    auto b = checked(g, [](VoxelGrid& x) { return voxel_paint_box(x, C(0, 0, 0), C(3, 0, 0), 5); });
    CHECK(b.size() == 3);
    CHECK(g.get(3, 0, 0) == 0);
    VoxelGrid s(5, 5, 5);
    (void)voxel_box(s, C(0, 0, 0), C(4, 4, 4), 1);
    auto sp = checked(s, [](VoxelGrid& x) { return voxel_paint_sphere(x, C(2, 2, 2), 1, 3); });
    CHECK(sp.size() == 7);
    std::vector<VoxelCoord> list = {C(0, 0, 0), C(0, 0, 0), C(9, 9, 9), C(4, 4, 4)};
    auto l = checked(s, [&](VoxelGrid& x) { return voxel_paint_cells(x, list, 8); });
    CHECK(l.size() == 2);
    CHECK_FALSE(voxel_paint_box(s, C(0, 0, 0), C(1, 1, 1), 0).ok());
}

TEST_CASE("voxel_ops: boolean modes") {
    VoxelGrid a(4, 1, 1);
    a.set(0, 0, 0, 1);
    a.set(1, 0, 0, 1);
    a.set(2, 0, 0, 1);
    VoxelGrid b(3, 1, 1);
    b.set(0, 0, 0, 5);
    b.set(1, 0, 0, 6);
    // b at offset 1: its cells land on x = 1 and x = 2 (x = 3 would be its empty cell 2).
    {
        VoxelGrid g = a;
        checked(g, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(1, 0, 0), VoxelBoolean::Union); });
        const std::uint8_t want[4] = {1, 5, 6, 0};
        for (int i = 0; i < 4; ++i) CHECK(g.get(i, 0, 0) == want[i]);
    }
    {
        VoxelGrid g = a;
        checked(g, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(1, 0, 0), VoxelBoolean::Subtract); });
        const std::uint8_t want[4] = {1, 0, 0, 0};
        for (int i = 0; i < 4; ++i) CHECK(g.get(i, 0, 0) == want[i]);
    }
    {
        VoxelGrid g = a;
        checked(g, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(1, 0, 0), VoxelBoolean::Intersect); });
        const std::uint8_t want[4] = {0, 1, 1, 0};
        for (int i = 0; i < 4; ++i) CHECK(g.get(i, 0, 0) == want[i]);
    }
    // A union hanging over the border is clipped; a huge offset is harmless.
    VoxelGrid g = a;
    CHECK(voxel_boolean(g, b, C(3, 0, 0), VoxelBoolean::Union).value().size() == 1);
    CHECK(voxel_boolean(g, b, C(2147483647, 0, 0), VoxelBoolean::Union).value().empty());
}

TEST_CASE("voxel_ops: palette nearest and replace_color") {
    VoxelPalette p{};
    p[1] = {255, 0, 0, 255};
    p[2] = {0, 255, 0, 255};
    p[3] = {255, 0, 0, 255};  // same as 1: the tie goes to 1
    p[4] = {0, 0, 255, 0};    // unused
    CHECK(voxel_palette_nearest(p, {250, 10, 0, 255}) == 1);
    CHECK(voxel_palette_nearest(p, {0, 200, 0, 7}) == 2);
    CHECK(voxel_palette_nearest(p, {0, 0, 255, 255}) != 4);
    VoxelPalette none{};
    none.fill(VoxelColor{0, 0, 0, 0});
    CHECK(voxel_palette_nearest(none, {1, 2, 3, 255}) == 0);

    VoxelGrid g(3, 1, 1);
    g.set(0, 0, 0, 1);
    g.set(1, 0, 0, 2);
    g.set(2, 0, 0, 1);
    auto ch = checked(g, [](VoxelGrid& x) { return voxel_replace_color(x, 1, 9); });
    CHECK(ch.size() == 2);
    CHECK(g.get(0, 0, 0) == 9);
    checked(g, [](VoxelGrid& x) { return voxel_replace_color(x, 9, 0); });
    CHECK(g.filled() == 1);
    CHECK_FALSE(voxel_replace_color(g, 0, 1).ok());
}

TEST_CASE("voxel_ops: heightmap from a 4x4 image") {
    Image img;
    img.width = 4;
    img.height = 4;
    img.rgba.assign(4 * 4 * 4, 255);
    auto px = [&](int x, int y, std::uint8_t v) {
        for (int c = 0; c < 3; ++c) img.rgba[(std::size_t(y) * 4 + std::size_t(x)) * 4 + std::size_t(c)] = v;
    };
    for (int y = 0; y < 4; ++y)
        for (int x = 0; x < 4; ++x) px(x, y, 0);
    px(0, 0, 255);         // white -> full height at x=0, z=0
    px(3, 0, 128);         // mid -> 2 of 4
    px(1, 3, 255);         // bottom row -> z = 3
    VoxelGrid g(3, 4, 4);  // one column narrower than the picture: x = 3 is clipped
    g.set(0, 3, 0, 1);     // old cell above: replaced
    g.set(2, 0, 2, 1);     // column of black: emptied
    auto ch = checked(g, [&](VoxelGrid& x) { return voxel_from_heightmap(x, img, 4, 6, nullptr); });
    CHECK(g.get(0, 0, 0) == 6);
    CHECK(g.get(0, 3, 0) == 6);
    CHECK(g.get(1, 3, 3) == 6);
    CHECK(g.get(1, 0, 0) == 0);
    CHECK(g.get(2, 0, 2) == 0);
    CHECK(g.filled() == 8);
    CHECK(ch.size() == 9);  // 8 cells set (the old (0,3,0) 1 -> 6 included) and the old (2,0,2) removed
    // Nearest palette colour.
    VoxelPalette pal{};
    pal[10] = {255, 255, 255, 255};
    pal[11] = {0, 0, 0, 255};
    VoxelGrid h(4, 2, 4);
    auto r = voxel_from_heightmap(h, img, 2, 0, &pal);
    REQUIRE(r.ok());
    CHECK(h.get(0, 0, 0) == 10);
    CHECK(h.get(3, 0, 0) == 10);  // 128 is nearer to white (127 away) than to black (128)
    CHECK(h.get(3, 1, 0) == 0);   // its height is 1 of 2
    CHECK_FALSE(voxel_from_heightmap(h, img, 2, 0, nullptr).ok());
    CHECK_FALSE(voxel_from_heightmap(h, img, 0, 3, nullptr).ok());
    CHECK_FALSE(voxel_from_heightmap(h, Image{}, 2, 3, nullptr).ok());
}

TEST_CASE("voxel_ops: raycast") {
    VoxelGrid g(4, 4, 4);
    g.set(2, 1, 1, 1);
    g.set(0, 0, 0, 1);
    // From outside along +X into (2,1,1): enters the grid at x = 0.
    auto h = voxel_raycast(g, Vec3(-3, 1.5f, 1.5f), Vec3(1, 0, 0), 100);
    REQUIRE(h.hit);
    CHECK(h.cell == C(2, 1, 1));
    CHECK(h.normal == C(-1, 0, 0));
    CHECK(h.before == C(1, 1, 1));
    CHECK(h.distance == doctest::Approx(5.0f));
    // From inside, a non-normalised direction, towards -Y onto a top face.
    auto t = voxel_raycast(g, Vec3(2.5f, 3.5f, 1.5f), Vec3(0, -7, 0), 100);
    REQUIRE(t.hit);
    CHECK(t.cell == C(2, 1, 1));
    CHECK(t.normal == C(0, 1, 0));
    CHECK(t.before == C(2, 2, 1));
    CHECK(t.distance == doctest::Approx(1.5f));
    // Max distance too short.
    CHECK_FALSE(voxel_raycast(g, Vec3(-3, 1.5f, 1.5f), Vec3(1, 0, 0), 4.9f).hit);
    // Origin inside a filled cell.
    auto in = voxel_raycast(g, Vec3(2.5f, 1.5f, 1.5f), Vec3(0, 1, 0), 10);
    REQUIRE(in.hit);
    CHECK(in.normal == C(0, 0, 0));
    CHECK(in.distance == 0.0f);
    // A miss: passes beside, points away, zero direction, outside the box.
    CHECK_FALSE(voxel_raycast(g, Vec3(-3, 3.5f, 1.5f), Vec3(1, 0, 0), 100).hit);
    CHECK_FALSE(voxel_raycast(g, Vec3(-3, 1.5f, 1.5f), Vec3(-1, 0, 0), 100).hit);
    CHECK_FALSE(voxel_raycast(g, Vec3(0, 0, 0), Vec3(0, 0, 0), 100).hit);
    CHECK_FALSE(voxel_raycast(g, Vec3(-3, 1.5f, 9.5f), Vec3(1, 0, 0), 100).hit);
    // Diagonal from outside hits the corner cell on the face it crosses.
    auto d = voxel_raycast(g, Vec3(-1.5f, -1.4f, -1.45f), Vec3(1, 1, 1), 100);
    REQUIRE(d.hit);
    CHECK(d.cell == C(0, 0, 0));
    // Along an edge: the ray runs on the line y = 1, z = 1, the lower axis steps first.
    VoxelGrid e(3, 3, 3);
    e.set(1, 1, 1, 1);
    auto edge = voxel_raycast(e, Vec3(-1, 1, 1), Vec3(1, 0, 0), 100);
    CHECK(edge.hit);
    // Parallel to an axis, from above the grid, through the whole column.
    VoxelGrid col(2, 5, 2);
    col.set(1, 0, 1, 2);
    auto down = voxel_raycast(col, Vec3(1.5f, 10, 1.5f), Vec3(0, -1, 0), 100);
    REQUIRE(down.hit);
    CHECK(down.cell == C(1, 0, 1));
    CHECK(down.normal == C(0, 1, 0));
    CHECK(down.distance == doctest::Approx(9.0f));
    // Ray that leaves the grid without a hit.
    CHECK_FALSE(voxel_raycast(col, Vec3(0.5f, 10, 0.5f), Vec3(0, -1, 0), 100).hit);
}

TEST_CASE("voxel_ops: extreme coordinates do not overflow") {
    constexpr int kMax = std::numeric_limits<int>::max();
    constexpr int kMin = std::numeric_limits<int>::min();
    VoxelGrid a(3, 1, 1);
    voxel_box(a, C(0, 0, 0), C(2, 0, 0), 1).value();
    VoxelGrid b(2, 1, 1);
    voxel_box(b, C(0, 0, 0), C(1, 0, 0), 2).value();
    auto r = voxel_boolean(a, b, C(kMin, 0, 0), VoxelBoolean::Intersect);
    REQUIRE(r.ok());
    CHECK(r.value().size() == 3);  // nothing of b is over a: everything is emptied
    CHECK(a.filled() == 0);
    VoxelGrid g(4, 4, 4);
    CHECK(voxel_sphere(g, C(kMax, 0, 0), 5, 1).value().empty());
    CHECK(voxel_sphere(g, C(kMin, kMin, kMin), 5, 1).value().empty());
    voxel_box(g, C(0, 0, 0), C(3, 3, 3), 1).value();
    CHECK(voxel_paint_sphere(g, C(kMin, 0, 0), 5, 2).value().empty());
    CHECK(voxel_paint_sphere(g, C(kMax, kMax, kMax), 5, 2).value().empty());
}

TEST_CASE("voxel_ops: edge cases the header promises") {
    // Tie-break: the diagonal ray (1,1,0) from (0.5,0.5,0.5) crosses the edge x=1,y=1 exactly: x is crossed first.
    VoxelGrid g(3, 3, 1);
    g.set(1, 0, 0, 1);
    g.set(0, 1, 0, 1);
    g.set(1, 1, 0, 1);
    auto h = voxel_raycast(g, Vec3(0.5f, 0.5f, 0.5f), Vec3(1, 1, 0), 10);
    REQUIRE(h.hit);
    CHECK(h.cell == C(1, 0, 0));
    CHECK(h.normal == C(-1, 0, 0));
    VoxelGrid g2(3, 3, 1);
    g2.set(1, 1, 0, 1);
    auto h2 = voxel_raycast(g2, Vec3(0.5f, 0.5f, 0.5f), Vec3(1, 1, 0), 10);
    REQUIRE(h2.hit);
    CHECK(h2.cell == C(1, 1, 0));
    CHECK(h2.normal == C(0, -1, 0));  // the y step came last
    // maxDistance infinite hits, NaN misses; a NaN direction misses.
    CHECK(voxel_raycast(g, Vec3(0.5f, 0.5f, 0.5f), Vec3(1, 1, 0), std::numeric_limits<float>::infinity()).hit);
    CHECK_FALSE(voxel_raycast(g, Vec3(0.5f, 0.5f, 0.5f), Vec3(1, 1, 0), std::nanf("")).hit);
    CHECK_FALSE(voxel_raycast(g, Vec3(0.5f, 0.5f, 0.5f), Vec3(std::nanf(""), 0, 0), 10).hit);

    // Negative extrude at the grid edge removes whole columns (clamped to the grid).
    VoxelGrid e(3, 3, 1);
    voxel_box(e, C(0, 0, 0), C(2, 2, 0), 5).value();
    auto ne = checked(e, [](VoxelGrid& x) { return voxel_extrude(x, C(1, 2, 0), VoxelFace::PosY, -50, true); });
    CHECK(ne.size() == 9);
    // A covered face is an error also with any colour.
    VoxelGrid c(2, 2, 1);
    voxel_box(c, C(0, 0, 0), C(1, 1, 0), 1).value();
    CHECK_FALSE(voxel_extrude(c, C(0, 0, 0), VoxelFace::PosY, 1, false).ok());

    // Boolean with a negative offset and a larger b.
    VoxelGrid a(2, 1, 1);
    voxel_box(a, C(0, 0, 0), C(1, 0, 0), 1).value();
    VoxelGrid b(4, 1, 1);
    b.set(1, 0, 0, 7);
    b.set(2, 0, 0, 8);
    b.set(3, 0, 0, 9);
    VoxelGrid u = a;
    checked(u, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(-1, 0, 0), VoxelBoolean::Union); });
    CHECK(u.get(0, 0, 0) == 7);
    CHECK(u.get(1, 0, 0) == 8);
    VoxelGrid i = a;
    CHECK(checked(i, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(-1, 0, 0), VoxelBoolean::Intersect); }).empty());
    VoxelGrid s = a;
    checked(s, [&](VoxelGrid& x) { return voxel_boolean(x, b, C(-1, 0, 0), VoxelBoolean::Subtract); });
    CHECK(s.filled() == 0);
    CHECK_FALSE(voxel_boolean(a, a, C(0, 0, 0), VoxelBoolean::Union).ok());

    // Fill with 0 removes a region; replace_color from == to changes nothing.
    VoxelGrid f(3, 1, 1);
    voxel_box(f, C(0, 0, 0), C(1, 0, 0), 3).value();
    CHECK(checked(f, [](VoxelGrid& x) { return voxel_fill(x, C(0, 0, 0), 0); }).size() == 2);
    CHECK(voxel_replace_color(f, 3, 3).value().empty());

    // apply_changes skips cells outside the grid and takes a repeated cell.
    VoxelGrid ap(2, 1, 1);
    std::vector<VoxelChange> list = {{C(0, 0, 0), 0, 5}, {C(9, 9, 9), 0, 1}, {C(0, 0, 0), 5, 6}};
    CHECK(voxel_apply_changes(ap, list, false) == 2);
    CHECK(ap.get(0, 0, 0) == 6);
    CHECK(voxel_apply_changes(ap, list, true) == 2);
    CHECK(ap.get(0, 0, 0) == 0);

    // A heightmap smaller than the grid keeps the columns it does not cover.
    Image img;
    img.width = 2;
    img.height = 2;
    img.rgba.assign(16, 255);
    VoxelGrid hg(4, 2, 4);
    hg.set(3, 0, 3, 4);
    CHECK(voxel_from_heightmap(hg, img, 2, 6, nullptr).ok());
    CHECK(hg.get(3, 0, 3) == 4);
    CHECK(hg.get(1, 1, 1) == 6);
    // Truncated pixels and a palette with no used colour are errors.
    Image cut = img;
    cut.rgba.resize(10);
    CHECK_FALSE(voxel_from_heightmap(hg, cut, 2, 6, nullptr).ok());
    VoxelPalette dead{};
    dead.fill(VoxelColor{0, 0, 0, 0});
    auto bad = voxel_from_heightmap(hg, img, 2, 0, &dead);
    REQUIRE_FALSE(bad.ok());
    CHECK_FALSE(bad.error().hint.empty());
}

TEST_CASE("voxel_ops: an empty 0x0x0 grid is refused everywhere") {
    VoxelGrid z;
    VoxelGrid one(1, 1, 1);
    Image img;
    img.width = img.height = 1;
    img.rgba.assign(4, 255);
    std::vector<VoxelCell> cells = {{C(0, 0, 0), 1}};
    std::vector<VoxelCoord> coords = {C(0, 0, 0)};
    CHECK_FALSE(voxel_set(z, cells).ok());
    CHECK_FALSE(voxel_box(z, C(0, 0, 0), C(1, 1, 1), 1).ok());
    CHECK_FALSE(voxel_sphere(z, C(0, 0, 0), 1, 1).ok());
    CHECK_FALSE(voxel_fill(z, C(0, 0, 0), 1).ok());
    CHECK_FALSE(voxel_extrude(z, C(0, 0, 0), VoxelFace::PosY, 1, false).ok());
    CHECK_FALSE(voxel_mirror(z, VoxelAxis::X, VoxelMirrorMode::Flip).ok());
    CHECK_FALSE(voxel_paint_box(z, C(0, 0, 0), C(1, 1, 1), 1).ok());
    CHECK_FALSE(voxel_paint_sphere(z, C(0, 0, 0), 1, 1).ok());
    CHECK_FALSE(voxel_paint_cells(z, coords, 1).ok());
    CHECK_FALSE(voxel_boolean(z, one, C(0, 0, 0), VoxelBoolean::Union).ok());
    CHECK_FALSE(voxel_boolean(one, z, C(0, 0, 0), VoxelBoolean::Union).ok());
    CHECK_FALSE(voxel_from_heightmap(z, img, 1, 1, nullptr).ok());
    CHECK_FALSE(voxel_replace_color(z, 1, 2).ok());
    CHECK(voxel_apply_changes(z, std::vector<VoxelChange>{{C(0, 0, 0), 0, 1}}, false) == 0);
    CHECK_FALSE(voxel_raycast(z, Vec3(0, 0, 0), Vec3(1, 0, 0), 10).hit);
}
