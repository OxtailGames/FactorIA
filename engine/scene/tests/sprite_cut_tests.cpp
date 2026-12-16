// M111.4c: sprites cut to the picture (fa/scene/sprite_cut.h, Sprite.cutBudget): the field is reflected with a doc string and a range, a scene
// that saves and loads it keeps it and one with a value out of range is reported, and the polygon is the same on every call, contains every
// pixel the quad would show (with the filtering margin), saves area on a round sprite and gives the quad back when there is nothing to save.
#include <doctest.h>

#include <cmath>
#include <vector>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/sprite_cut.h"

using namespace fa;

namespace {

// A disc of radius `r` texels in a w x h picture, alpha 255 inside and 0 outside.
std::vector<std::uint8_t> disc(int w, int h, double r) {
    std::vector<std::uint8_t> a(std::size_t(w) * std::size_t(h), 0);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const double dx = x + 0.5 - w * 0.5, dy = y + 0.5 - h * 0.5;
            if (dx * dx + dy * dy <= r * r) a[std::size_t(y) * std::size_t(w) + std::size_t(x)] = 255;
        }
    return a;
}

bool inside(const SpriteCutShape& s, double fx, double fy) {
    constexpr double eps = 1e-4;
    for (std::size_t q = 0; q + 3 < s.quads.size(); q += 4) {
        const std::uint32_t tri[2][3] = {{s.quads[q], s.quads[q + 1], s.quads[q + 2]},
                                         {s.quads[q], s.quads[q + 2], s.quads[q + 3]}};
        for (const auto& t : tri) {
            double p[3][2];
            for (int k = 0; k < 3; ++k) {
                p[k][0] = s.positions[std::size_t(t[k]) * 2];
                p[k][1] = s.positions[std::size_t(t[k]) * 2 + 1];
            }
            auto edge = [&](int a, int b) {
                return (p[b][0] - p[a][0]) * (fy - p[a][1]) - (p[b][1] - p[a][1]) * (fx - p[a][0]);
            };
            const double e0 = edge(0, 1), e1 = edge(1, 2), e2 = edge(2, 0);
            if ((e0 >= -eps && e1 >= -eps && e2 >= -eps) || (e0 <= eps && e1 <= eps && e2 <= eps)) return true;
        }
    }
    return false;
}

}  // namespace

TEST_CASE("sprite cut: Sprite.cutBudget is reflected with a doc string and a range, defaults to the quad and survives "
          "a save") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("Sprite");
    REQUIRE(t != nullptr);
    const FieldInfo* f = nullptr;
    for (const FieldInfo& fi : t->fields)
        if (fi.name == "cutBudget") f = &fi;
    REQUIRE(f != nullptr);
    CHECK(f->doc.size() > 100);
    CHECK(Sprite{}.cutBudget == 0);

    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1",
      "entities":[{"id":"tree","components":{"Sprite":{"texture":"assets/tree.png","cutBudget":24}}}]})");
    REQUIRE(load_scene(w, scene, "cut.scene.json").ok());
    CHECK(w.get<Sprite>(w.find("tree"))->cutBudget == 24);
    const Json saved = save_scene(w);
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    CHECK(again.get<Sprite>(again.find("tree"))->cutBudget == 24);
    CHECK(save_scene(again) == saved);

    World bad;
    CHECK_FALSE(load_scene(bad, Json::parse(R"({"format":"factoria.scene/1",
      "entities":[{"id":"tree","components":{"Sprite":{"texture":"assets/tree.png","cutBudget":5000}}}]})"),
                           "bad.scene.json")
                    .ok());
}

TEST_CASE("sprite cut: a budget below 1 is no cut, 1 to 3 act as 4 and a big one is the most the cutter takes") {
    CHECK(sprite_cut_budget(0) == -1);
    CHECK(sprite_cut_budget(-5) == -1);
    CHECK(sprite_cut_budget(1) == kCardCutMinBudget);
    CHECK(sprite_cut_budget(3) == kCardCutMinBudget);
    CHECK(sprite_cut_budget(16) == 16);
    CHECK(sprite_cut_budget(100000) == kCardCutMaxBudget);
}

TEST_CASE("sprite cut: a disc saves area, keeps every visible texel inside and is the same on every call") {
    const int w = 64, h = 64;
    const std::vector<std::uint8_t> a = disc(w, h, 28.0);
    auto shape = cut_sprite(a.data(), w, h, 0, 0, w, h, 16, 1);
    REQUIRE(shape.ok());
    REQUIRE_FALSE(shape->empty());
    CHECK(shape->vertex_count() <= 16);
    CHECK(shape->savedFraction > 0.15);  // a disc fills 60% of its square, the polygon around it about 65%
    CHECK(shape->savedFraction < 0.5);
    // every visible texel (its corners and its centre) is inside the polygon
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (!a[std::size_t(y) * std::size_t(w) + std::size_t(x)]) continue;
            for (double dy : {0.0, 0.5, 1.0})
                for (double dx : {0.0, 0.5, 1.0}) CHECK(inside(*shape, (x + dx) / w, (y + dy) / h));
        }
    // the vertices are fractions of the rectangle
    for (float p : shape->positions) {
        CHECK(p >= 0.0f);
        CHECK(p <= 1.0f);
    }
    auto again = cut_sprite(a.data(), w, h, 0, 0, w, h, 16, 1);
    REQUIRE(again.ok());
    CHECK(again->positions == shape->positions);
    CHECK(again->quads == shape->quads);
}

TEST_CASE("sprite cut: the margin grows the polygon, and a region of a sheet is cut on its own") {
    const int w = 64, h = 32;
    std::vector<std::uint8_t> a(std::size_t(w) * std::size_t(h), 0);
    // two frames of 32 x 32: a small square in the left one, nothing in the right one
    for (int y = 12; y < 20; ++y)
        for (int x = 12; x < 20; ++x) a[std::size_t(y) * std::size_t(w) + std::size_t(x)] = 200;
    auto tight = cut_sprite(a.data(), w, h, 0, 0, 32, 32, 8, 0);
    auto padded = cut_sprite(a.data(), w, h, 0, 0, 32, 32, 8, 2);
    REQUIRE(tight.ok());
    REQUIRE(padded.ok());
    REQUIRE_FALSE(tight->empty());
    REQUIRE_FALSE(padded->empty());
    CHECK(padded->savedFraction < tight->savedFraction);
    // 8 x 8 of 32 x 32 is 1/16 of the area; with two texels around it, 12 x 12
    CHECK(tight->savedFraction == doctest::Approx(1.0 - 64.0 / 1024.0).epsilon(0.01));
    CHECK(padded->savedFraction == doctest::Approx(1.0 - 144.0 / 1024.0).epsilon(0.01));
    // the empty frame has nothing to show: no polygon, and `transparent` says to draw nothing (not an error, not the quad)
    auto blank = cut_sprite(a.data(), w, h, 32, 0, 32, 32, 8, 2);
    REQUIRE(blank.ok());
    CHECK(blank->empty());
    CHECK(blank->transparent);
    CHECK_FALSE(tight->transparent);
}

TEST_CASE("sprite cut: a picture with nothing to save keeps its quad, and a bad request says what to fix") {
    const int w = 16, h = 16;
    const std::vector<std::uint8_t> opaque(std::size_t(w) * std::size_t(h), 255);
    auto full = cut_sprite(opaque.data(), w, h, 0, 0, w, h, 16, 1);
    REQUIRE(full.ok());
    CHECK(full->empty());

    auto outside = cut_sprite(opaque.data(), w, h, 8, 8, 16, 16, 16, 1);
    REQUIRE_FALSE(outside.ok());
    CHECK(outside.error().message.find("not inside") != std::string::npos);
    CHECK_FALSE(cut_sprite(opaque.data(), w, h, 0, 0, w, h, 3, 1).ok());
    CHECK_FALSE(cut_sprite(opaque.data(), w, h, 0, 0, w, h, 16, 9).ok());
    CHECK_FALSE(cut_sprite(nullptr, w, h, 0, 0, w, h, 16, 1).ok());
}

TEST_CASE("sprite cut: the triangles are paired into quads without losing or doubling a triangle") {
    // an L shape: its triangulation has more than one triangle, so some pair and some stand alone
    const int w = 32, h = 32;
    std::vector<std::uint8_t> a(std::size_t(w) * std::size_t(h), 0);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x)
            if (x < 10 || y >= 22) a[std::size_t(y) * std::size_t(w) + std::size_t(x)] = 255;
    auto shape = cut_sprite(a.data(), w, h, 0, 0, w, h, 8, 0);
    REQUIRE(shape.ok());
    REQUIRE_FALSE(shape->empty());
    CHECK(shape->quads.size() % 4 == 0);
    // the area of the quads (as the GPU draws them: two triangles) is the saved share's complement
    double area = 0;
    for (std::size_t q = 0; q + 3 < shape->quads.size(); q += 4) {
        const std::uint32_t t[2][3] = {{shape->quads[q], shape->quads[q + 1], shape->quads[q + 2]},
                                       {shape->quads[q], shape->quads[q + 2], shape->quads[q + 3]}};
        for (const auto& tr : t) {
            const float* p0 = &shape->positions[std::size_t(tr[0]) * 2];
            const float* p1 = &shape->positions[std::size_t(tr[1]) * 2];
            const float* p2 = &shape->positions[std::size_t(tr[2]) * 2];
            area += std::abs((double(p1[0]) - p0[0]) * (double(p2[1]) - p0[1]) -
                             (double(p2[0]) - p0[0]) * (double(p1[1]) - p0[1])) *
                    0.5;
        }
    }
    CHECK(area == doctest::Approx(1.0 - shape->savedFraction).epsilon(0.001));
}
