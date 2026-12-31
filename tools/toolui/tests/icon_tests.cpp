#include "fa/toolui/icons.h"

#include <doctest.h>

#include <algorithm>
#include <set>
#include <string>

using namespace fa;
using namespace fa::toolui;

TEST_CASE("icons: every icon has a name of its own and ink of its own, inside its box") {
    const std::vector<std::string> names = icon_names();
    REQUIRE(names.size() == kIconCount);
    CHECK(kIconCount >= 40);
    CHECK(std::set<std::string>(names.begin(), names.end()).size() == kIconCount);
    std::set<std::string> pictures;  // text: GCC 13 warns of comparing vectors of bytes in a set
    for (std::size_t i = 0; i < kIconCount; ++i) {
        const Icon icon = Icon(i);
        CAPTURE(names[i]);
        CHECK(icon_name(icon) == names[i]);
        CHECK(icon_from_name(names[i]) == icon);
        for (const int size : {16, 32}) {
            const std::vector<std::uint8_t> coverage = rasterize_icon(icon, size);
            REQUIRE(coverage.size() == std::size_t(size * size));
            int ink = 0;
            int area = 0;  // of the coverage, in 255ths of a pixel
            bool edge = false;
            for (int y = 0; y < size; ++y) {
                for (int x = 0; x < size; ++x) {
                    const std::uint8_t c = coverage[std::size_t(y * size + x)];
                    ink += c > 127;
                    area += c;
                    edge = edge || ((x == 0 || y == 0 || x == size - 1 || y == size - 1) && c > 96);
                }
            }
            CHECK(ink >= size);
            CHECK(area < size * size * 255 / 2);  // an outline, not a blot
            CHECK_FALSE(edge);
            pictures.insert(std::string(coverage.begin(), coverage.end()));
        }
    }
    CHECK(pictures.size() == kIconCount * 2);
    CHECK_FALSE(icon_from_name("floppy").has_value());
}

TEST_CASE("icons: the line is one and a half pixels wide at 16 px and grows with the size") {
    const auto ink = [](int size) {
        float sum = 0;
        for (const std::uint8_t c : rasterize_icon(Icon::Remove, size)) sum += float(c) / 255.0f;
        return sum;
    };
    // A line 10 grid units long with round ends.
    CHECK(ink(16) == doctest::Approx(10 * 1.5 + 0.75 * 0.75 * 3.14159).epsilon(0.08));
    CHECK(ink(32) == doctest::Approx(4 * (10 * 1.5 + 0.75 * 0.75 * 3.14159)).epsilon(0.04));
    CHECK(rasterize_icon(Icon::Play, -3).size() == 1);
    CHECK(rasterize_icon(Icon::Play, 100000).size() == std::size_t(kMaxIconPixels) * kMaxIconPixels);
    CHECK(rasterize_icon(Icon::Count, 8) == std::vector<std::uint8_t>(64, 0));
}

TEST_CASE("icons: the atlas caches by size and shares its commands with the shapes") {
    IconAtlas atlas(1.5f, true);
    atlas.attach(5);
    const IconSlot play = atlas.slot(Icon::Play, 16);
    REQUIRE(play.valid());
    const IconSlot again = atlas.slot(Icon::Play, 16);
    CHECK(again.uv0 == play.uv0);
    CHECK(atlas.cached() == 1);
    const IconSlot large = atlas.slot(Icon::Play, 32);
    CHECK(large.pixels == 32);
    CHECK_FALSE(large.uv0 == play.uv0);
    CHECK(atlas.cached() == 2);
    CHECK_FALSE(atlas.slot(Icon::Play, 0).valid());
    CHECK_FALSE(atlas.slot(Icon::Count, 16).valid());

    // The white pixel every untextured shape samples.
    const WhiteTexel white = atlas.white();
    CHECK(white.view == 5);
    const int tx = int(white.u * IconAtlas::kPageSize);
    const int ty = int(white.v * IconAtlas::kPageSize);
    for (int y = ty - 1; y <= ty; ++y)
        for (int x = tx - 1; x <= tx; ++x)
            for (int c = 0; c < 4; ++c) REQUIRE(atlas.pixels()[(y * IconAtlas::kPageSize + x) * 4 + c] == 255);
    // The slot holds the icon's coverage as alpha.
    const std::vector<std::uint8_t> coverage = rasterize_icon(Icon::Play, 16);
    const int sx = int(play.uv0.x * IconAtlas::kPageSize + 0.5f);
    const int sy = int(play.uv0.y * IconAtlas::kPageSize + 0.5f);
    bool same = true;
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x)
            same = same && atlas.pixels()[((sy + y) * IconAtlas::kPageSize + sx + x) * 4 + 3] ==
                               coverage[std::size_t(y * 16 + x)];
    CHECK(same);

    DrawList list;
    list.begin({128, 128, 1.5f}, atlas.white());
    list.rect({0, 0, 40, 40}, {1, 1, 1, 1});
    atlas.draw(list, Icon::Play, {10.3f, 10, 20, 20}, 16, {1, 1, 1, 1});
    CHECK(list.command_count() == 1);
    const auto v = list.vertices(Layer::Content);
    REQUIRE(v.size() == 8);
    CHECK(v[4].x == doctest::Approx(12 / 1.5));  // on a whole pixel
    CHECK(v[4].y == doctest::Approx(12 / 1.5));
    CHECK(v[6].x - v[4].x == doctest::Approx(16 / 1.5));
}

TEST_CASE("icons: a full page empties at the next frame, never during one") {
    IconAtlas atlas;
    int fitted = 0;
    IconSlot last;
    for (int size = kMaxIconPixels; size > 0; --size) {
        last = atlas.slot(Icon::Save, size);
        if (!last.valid()) break;
        ++fitted;
    }
    CHECK(fitted > 8);
    REQUIRE_FALSE(last.valid());
    CHECK(atlas.full());
    CHECK(atlas.cached() == std::size_t(fitted));
    CHECK(atlas.slot(Icon::Save, kMaxIconPixels).valid());  // what is there stays
    atlas.begin_frame();
    CHECK_FALSE(atlas.full());
    CHECK(atlas.cached() == 0);
    CHECK(atlas.slot(Icon::Save, 16).valid());
    atlas.begin_frame();
    CHECK(atlas.cached() == 1);
}

TEST_CASE("icons: an atlas keeps no copy of its picture, and a lost context forgets the icons") {
    IconAtlas atlas;
    CHECK(atlas.pixels() == nullptr);
    REQUIRE(atlas.slot(Icon::Play, 16).valid());
    CHECK(atlas.cached() == 1);
    atlas.device_lost();
    CHECK(atlas.cached() == 0);
    CHECK(atlas.view() == 0);
    CHECK(atlas.slot(Icon::Play, 16).valid());
}
