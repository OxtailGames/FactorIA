// M111.4a: the card cutter (fa/scene/card_cut.h): the polygon covers every visible texel, stays inside the vertex budget, is the same
// on every call, and the edge cases (empty picture, opaque picture, several islands, holes, corners that touch, strips) hold.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <functional>
#include <vector>

#include "fa/core/image.h"
#include "fa/scene/card_cut.h"

using namespace fa;

namespace {

Image make(int w, int h, const std::function<bool(int, int)>& visible) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
            p[0] = 40, p[1] = 160, p[2] = 60;
            p[3] = visible(x, y) ? 255 : 0;
        }
    return img;
}

bool in_triangles(const CardCutResult& r, double px, double py) {
    constexpr double eps = 1e-3;  // texels; the vertices are floats
    for (std::size_t t = 0; t + 2 < r.indices.size() + 0; t += 3) {
        double q[3][2];
        for (int k = 0; k < 3; ++k) {
            q[k][0] = r.positions[std::size_t(r.indices[t + std::size_t(k)]) * 2];
            q[k][1] = r.positions[std::size_t(r.indices[t + std::size_t(k)]) * 2 + 1];
        }
        auto edge = [&](int a, int b) {
            return (q[b][0] - q[a][0]) * (py - q[a][1]) - (q[b][1] - q[a][1]) * (px - q[a][0]);
        };
        if (edge(0, 1) >= -eps && edge(1, 2) >= -eps && edge(2, 0) >= -eps) return true;
    }
    return false;
}

// Every visible texel: its four corners and its centre are inside the triangles.
bool covers_all(const Image& img, const CardCutResult& r, int alpha = 128) {
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            if (img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4 + 3] < alpha) continue;
            for (double dy : {0.0, 0.5, 1.0})
                for (double dx : {0.0, 0.5, 1.0})
                    if (!in_triangles(r, x + dx, y + dy)) return false;
        }
    return true;
}

double tri_area(const CardCutResult& r) {
    double a = 0;
    for (std::size_t t = 0; t + 2 < r.indices.size(); t += 3) {
        const float* p0 = &r.positions[std::size_t(r.indices[t]) * 2];
        const float* p1 = &r.positions[std::size_t(r.indices[t + 1]) * 2];
        const float* p2 = &r.positions[std::size_t(r.indices[t + 2]) * 2];
        a += 0.5 *
             ((double(p1[0]) - p0[0]) * (double(p2[1]) - p0[1]) - (double(p1[1]) - p0[1]) * (double(p2[0]) - p0[0]));
    }
    return a;
}

CardCutResult cut(const Image& img, int budget, int strips = 1, int alpha = 128) {
    CardCutParams p;
    p.budget = budget;
    p.strips = strips;
    p.alpha = alpha;
    auto r = cut_card(img, p);
    REQUIRE_MESSAGE(r.ok(), r.error().to_string());
    return r.value();
}

bool disc(int x, int y) {
    const double dx = x + 0.5 - 32, dy = y + 0.5 - 32;
    return dx * dx + dy * dy <= 28 * 28;
}

}  // namespace

TEST_CASE("card cut: a disc is covered whatever the budget, the budget holds, the area shrinks toward the disc") {
    const Image img = make(64, 64, disc);
    double last = 1e9;
    for (int budget : {4, 6, 8, 12, 16, 32, 64}) {
        INFO("budget " << budget);
        const CardCutResult r = cut(img, budget);
        CHECK(int(r.vertex_count()) <= budget);
        CHECK(covers_all(img, r));
        CHECK(r.areaTexels == doctest::Approx(tri_area(r)).epsilon(1e-4));
        CHECK(r.areaTexels <= last + 1e-6);  // more vertices never cover more
        CHECK(r.areaTexels <= r.quadAreaTexels + 1e-9);
        last = r.areaTexels;
    }
    const CardCutResult r16 = cut(img, 16);
    CHECK(r16.savedTexels() >
          0.15 * r16.quadAreaTexels);  // a disc fills 60% of its square: an octagon saves most of the rest
}

TEST_CASE("card cut: the same picture and parameters give the same bytes") {
    const Image img = make(64, 64, [](int x, int y) { return disc(x, y) || (x > 50 && y < 10); });
    const CardCutResult a = cut(img, 20), b = cut(img, 20);
    CHECK(a.positions == b.positions);
    CHECK(a.indices == b.indices);
    const CardCutResult sa = cut(img, 20, 3), sb = cut(img, 20, 3);
    CHECK(sa.positions == sb.positions);
    CHECK(sa.indices == sb.indices);
}

TEST_CASE("card cut: an empty picture gives nothing, an opaque one gives its quad") {
    const Image none = make(16, 8, [](int, int) { return false; });
    const CardCutResult e = cut(none, 16);
    CHECK(e.empty());
    CHECK(e.polygons == 0);
    CHECK(e.visibleTexels == 0);
    CHECK(e.savedTexels() == doctest::Approx(128.0));

    const Image full = make(16, 8, [](int, int) { return true; });
    const CardCutResult f = cut(full, 16);
    CHECK(f.polygons == 1);
    CHECK(f.vertex_count() == 4);
    CHECK(f.indices.size() == 6);
    CHECK(f.areaTexels == doctest::Approx(128.0));
    CHECK(f.savedTexels() == doctest::Approx(0.0));
    CHECK(f.visibleTexels == 128);
}

TEST_CASE("card cut: the alpha threshold decides which texels are visible") {
    Image img = make(8, 8, [](int x, int) { return x < 4; });
    for (int y = 0; y < 8; ++y)
        for (int x = 4; x < 8; ++x) img.rgba[(std::size_t(y) * 8 + std::size_t(x)) * 4 + 3] = 100;
    CHECK(cut(img, 8, 1, 128).areaTexels == doctest::Approx(32.0));
    CHECK(cut(img, 8, 1, 100).areaTexels == doctest::Approx(64.0));
    CHECK(cut(img, 8, 1, 101).areaTexels == doctest::Approx(32.0));
}

TEST_CASE("card cut: several islands are cut on their own, and too many for the budget share one hull") {
    const Image three = make(48, 16, [](int x, int y) {
        const int cx = x < 16 ? 8 : (x < 32 ? 24 : 40);
        const double dx = x + 0.5 - cx, dy = y + 0.5 - 8;
        return dx * dx + dy * dy <= 49;
    });
    const CardCutResult r = cut(three, 24);
    CHECK(r.polygons == 3);
    CHECK(int(r.vertex_count()) <= 24);
    CHECK(covers_all(three, r));
    CHECK(r.areaTexels < 0.8 * r.quadAreaTexels);  // the gaps between the islands are not drawn

    const CardCutResult tight = cut(three, 8);  // 3 islands need 12
    CHECK(tight.polygons == 1);
    CHECK(int(tight.vertex_count()) <= 8);
    CHECK(covers_all(three, tight));

    // specks: many one-texel islands
    const Image specks = make(32, 32, [](int x, int y) { return x % 4 == 1 && y % 4 == 1; });
    const CardCutResult sp = cut(specks, 16);
    CHECK(int(sp.vertex_count()) <= 16);
    CHECK(covers_all(specks, sp));
}

TEST_CASE("card cut: a hole is filled, a concave shape stays covered, corners that touch are two islands") {
    const Image ring = make(32, 32, [](int x, int y) {
        const double dx = x + 0.5 - 16, dy = y + 0.5 - 16, d2 = dx * dx + dy * dy;
        return d2 <= 14 * 14 && d2 >= 6 * 6;
    });
    const CardCutResult rr = cut(ring, 16);
    CHECK(rr.polygons == 1);  // the island inside the hole of another would add nothing
    CHECK(covers_all(ring, rr));

    const Image ell = make(32, 32, [](int x, int y) { return x < 8 || y >= 24; });  // an L
    const CardCutResult el = cut(ell, 6);
    CHECK(int(el.vertex_count()) <= 6);
    CHECK(covers_all(ell, el));
    CHECK(cut(ell, 8).areaTexels == doctest::Approx(8.0 * 32 + 24.0 * 8));  // exactly the L: 6 corners

    const Image diag = make(8, 8, [](int x, int y) { return (x < 4 && y < 4) || (x >= 4 && y >= 4); });
    const CardCutResult dg = cut(diag, 8);
    CHECK(dg.polygons == 2);
    CHECK(dg.areaTexels == doctest::Approx(32.0));
    CHECK(covers_all(diag, dg));

    const Image nested = make(32, 32, [](int x, int y) {
        const double dx = x + 0.5 - 16, dy = y + 0.5 - 16, d2 = dx * dx + dy * dy;
        return (d2 <= 14 * 14 && d2 >= 10 * 10) || d2 <= 3 * 3;  // a ring with a dot in its hole
    });
    CHECK(cut(nested, 16).polygons == 1);
}

TEST_CASE("card cut: strips cut a tall plant in bands, each covered, and save more than one region") {
    // a blade that leans: 24 wide, 96 tall, 6 texels wide at every row, the column moves with the row
    const Image blade = make(24, 96, [](int x, int y) { return x >= y / 6 && x < y / 6 + 6; });
    const CardCutResult one = cut(blade, 16, 1);
    const CardCutResult four = cut(blade, 16, 4);
    CHECK(one.polygons == 1);
    CHECK(four.polygons == 4);
    CHECK(int(four.vertex_count()) <= 16);
    CHECK(covers_all(blade, one));
    CHECK(covers_all(blade, four));
    CHECK(four.areaTexels <= one.areaTexels);
    CHECK(four.visibleTexels == one.visibleTexels);

    // a plant that jumps sideways: one region of 8 vertices must bridge the jumps, three bands of 4 vertices each are exact
    const Image zig = make(24, 96, [](int x, int y) { return (y / 32) % 2 == 0 ? x < 4 : (x >= 18 && x < 22); });
    const CardCutResult zo = cut(zig, 8, 1), zs = cut(zig, 12, 3);
    CHECK(covers_all(zig, zo));
    CHECK(covers_all(zig, zs));
    CHECK(zs.areaTexels == doctest::Approx(3.0 * 4 * 32));
    CHECK(zs.areaTexels < zo.areaTexels);
}

TEST_CASE("card cut: a rectangle of a bigger picture is cut with texels of the whole picture") {
    const Image img = make(64, 32, [](int x, int y) { return x >= 32 && x < 48 && y >= 8 && y < 24; });
    CardCutParams p;
    auto r = cut_card(img.rgba.data(), 64, 32, p, 32, 0, 64, 32);
    REQUIRE(r.ok());
    CHECK(r->quadAreaTexels == doctest::Approx(32.0 * 32));
    CHECK(r->areaTexels == doctest::Approx(16.0 * 16));
    for (std::size_t i = 0; i < r->positions.size(); i += 2) {
        CHECK(r->positions[i] >= 32.0f);
        CHECK(r->positions[i] <= 48.0f);
    }
    auto none = cut_card(img.rgba.data(), 64, 32, p, 0, 0, 32, 32);
    REQUIRE(none.ok());
    CHECK(none->empty());
}

TEST_CASE("card cut: errors name the value and the way out") {
    const Image img = make(8, 8, [](int, int) { return true; });
    CardCutParams p;
    p.budget = 3;
    CHECK_FALSE(cut_card(img, p).ok());
    p.budget = 16;
    p.alpha = 300;
    CHECK_FALSE(cut_card(img, p).ok());
    p.alpha = 128;
    p.strips = 5;
    p.budget = 16;  // 5 strips need 20
    auto e = cut_card(img, p);
    REQUIRE_FALSE(e.ok());
    CHECK(e.error().hint.find("20") != std::string::npos);
    p.strips = 1;
    CHECK_FALSE(cut_card(img.rgba.data(), 8, 8, p, 4, 4, 2, 2).ok());
    CHECK_FALSE(cut_card(img.rgba.data(), 20000, 8, p).ok());
    Image broken = img;
    broken.rgba.resize(10);
    CHECK_FALSE(cut_card(broken, p).ok());
}

namespace {

// A small deterministic generator (no rand(): the same masks on every platform).
struct Lcg {
    std::uint64_t s;
    explicit Lcg(std::uint64_t seed) : s(seed * 6364136223846793005ull + 1442695040888963407ull) {}
    int next(int n) {
        s = s * 6364136223846793005ull + 1442695040888963407ull;
        return int((s >> 33) % std::uint64_t(n));
    }
};

// A random mask: a few discs and rectangles, some holes and specks, so islands, holes, diagonals and concave outlines all occur.
Image random_mask(std::uint64_t seed, int w, int h) {
    Lcg rng(seed);
    std::vector<std::uint8_t> m(std::size_t(w) * std::size_t(h), 0);
    const int shapes = 1 + rng.next(5);
    for (int s = 0; s < shapes; ++s) {
        const int kind = rng.next(3);
        const int cx = rng.next(w), cy = rng.next(h), r = 1 + rng.next(std::max(2, std::min(w, h) / 3));
        const std::uint8_t value = kind == 2 ? 0 : 1;  // kind 2 digs a hole
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                const bool in = kind == 1 ? (std::abs(x - cx) <= r && std::abs(y - cy) <= r / 2 + 1)
                                          : ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r);
                if (in) m[std::size_t(y) * std::size_t(w) + std::size_t(x)] = value;
            }
    }
    const int specks = rng.next(6);
    for (int s = 0; s < specks; ++s) m[std::size_t(rng.next(h)) * std::size_t(w) + std::size_t(rng.next(w))] = 1;
    return make(w, h, [&](int x, int y) { return m[std::size_t(y) * std::size_t(w) + std::size_t(x)] != 0; });
}

}  // namespace

TEST_CASE(
    "card cut: random masks are always covered, inside the budget and deterministic (budgets 4..32, strips 1..4)") {
    int cases = 0;
    for (std::uint64_t seed = 1; seed <= 60; ++seed) {
        Lcg rng(seed * 7919);
        const int w = 8 + rng.next(40), h = 8 + rng.next(40);
        const Image img = random_mask(seed, w, h);
        const int strips = 1 + rng.next(4);
        const int budget = std::max(kCardCutMinBudget * strips, kCardCutMinBudget + rng.next(29));  // 4..32
        INFO("seed " << seed << " size " << w << "x" << h << " budget " << budget << " strips " << strips);
        const CardCutResult r = cut(img, budget, strips);
        CHECK(int(r.vertex_count()) <= budget);
        CHECK(covers_all(img, r));
        CHECK(r.areaTexels == doctest::Approx(tri_area(r)).epsilon(1e-4));
        CHECK(r.areaTexels <= r.quadAreaTexels + 1e-6);
        const CardCutResult again = cut(img, budget, strips);
        CHECK(again.positions == r.positions);
        CHECK(again.indices == r.indices);
        ++cases;
    }
    CHECK(cases == 60);
}

TEST_CASE("card cut: a big picture with a noisy edge and thousands of specks finishes within the vertex budget") {
    // 768 x 768: a disc whose radius wobbles per angle step plus a lattice of one-texel specks: thousands of outline vertices and
    // islands, the work the quadratic spots used to multiply.
    const int n = 768;
    const Image img = make(n, n, [](int x, int y) {
        const double dx = x + 0.5 - n / 2, dy = y + 0.5 - n / 2;
        const double wobble = double((x * 31 + y * 17) % 7);
        if (dx * dx + dy * dy <= (300 + wobble) * (300 + wobble)) return true;
        return x % 5 == 2 && y % 5 == 2;
    });
    for (int budget : {8, 32, 256}) {
        INFO("budget " << budget);
        const CardCutResult r = cut(img, budget);
        CHECK(int(r.vertex_count()) <= budget);
        CHECK(r.areaTexels >= double(r.visibleTexels));  // the polygon holds at least every visible texel
        CHECK(r.areaTexels <= r.quadAreaTexels);
    }
}
