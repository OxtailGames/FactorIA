#include <doctest.h>

#include <cstring>

#include "fa/core/virtual_texture_file.h"

using namespace fa;

namespace {

Image pattern(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * h * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = img.rgba.data() + (std::size_t(y) * w + x) * 4;
            p[0] = std::uint8_t(x);
            p[1] = std::uint8_t(y);
            p[2] = std::uint8_t((x / 16 + y / 16) * 40);
            p[3] = std::uint8_t(255 - (x % 3));
        }
    return img;
}

// Every page of every level holds that level of mip_chain, its border wrapped around the picture.
void check_pages(const Image& picture, bool srgb) {
    VtWriteOptions options;
    options.srgb = srgb;
    options.source = "note";
    const auto file = encode_virtual_texture(picture, options);
    REQUIRE(file);
    const Ktx2Reader read = ktx2_memory_reader(file->data(), file->size());
    const auto info = read_vt_info(read, file->size(), "t");
    REQUIRE(info);
    CHECK(info->width == picture.width);
    CHECK(info->height == picture.height);
    CHECK(info->srgb == srgb);
    CHECK(info->source == "note");
    const std::vector<Image> chain = mip_chain(picture, srgb);
    int wrong = 0;
    for (int level = 0; level < info->levels(); ++level) {
        REQUIRE(level < int(chain.size()));
        const Image& want = chain[std::size_t(level)];
        REQUIRE(info->level_width(level) == want.width);
        REQUIRE(info->level_height(level) == want.height);
        for (int py = 0; py < info->pages_y(level); ++py)
            for (int px = 0; px < info->pages_x(level); ++px) {
                const auto page = read_vt_page(read, *info, info->page_index(level, px, py), "t");
                REQUIRE(page);
                for (int y = 0; y < kVtPageTexels; ++y)
                    for (int x = 0; x < kVtPageTexels; ++x) {
                        const int sx = ((px * kVtPageSize - kVtBorder + x) % want.width + want.width) % want.width;
                        const int sy = ((py * kVtPageSize - kVtBorder + y) % want.height + want.height) % want.height;
                        if (std::memcmp(page->data() + (std::size_t(y) * kVtPageTexels + x) * 4,
                                        want.rgba.data() + (std::size_t(sy) * want.width + sx) * 4, 4) != 0)
                            ++wrong;
                    }
            }
        const auto whole = assemble_vt_level(read, *info, level, "t");
        REQUIRE(whole);
        CHECK(whole->rgba == want.rgba);
    }
    CHECK(wrong == 0);
}

}  // namespace

TEST_CASE("virtual texture file: levels and pages") {
    const VtGeometry g{32768, 32768};
    CHECK(g.levels() == 9);
    CHECK(g.pages_x(0) == 256);
    CHECK(g.pages_x(g.levels() - 1) == 1);
    CHECK(g.page_count() == 87381);
    CHECK(VtGeometry{128, 128}.levels() == 1);
    CHECK(VtGeometry{129, 1}.levels() == 2);
    CHECK(VtGeometry{257, 600}.pages_x(1) == 1);
    CHECK(vt_level_within(g, 512) == 6);
    CHECK(vt_level_within(VtGeometry{64, 64}, 512) == 0);
}

TEST_CASE("virtual texture file: pages hold the mip chain, borders repeating the picture") {
    check_pages(pattern(1024, 1024), false);
    check_pages(pattern(700, 901), true);    // odd sizes, several page rows cut while rows arrive
    check_pages(pattern(1300, 200), false);  // wide and short
    check_pages(pattern(130, 3), false);
    check_pages(pattern(64, 64), true);
}

TEST_CASE("virtual texture file: the same picture gives the same bytes, and a page encoder is used") {
    const Image picture = pattern(600, 600);
    const auto a = encode_virtual_texture(picture);
    const auto b = encode_virtual_texture(picture);
    REQUIRE(a);
    REQUIRE(b);
    CHECK(*a == *b);
    VtWriteOptions options;
    options.encoding = VtEncoding::Ktx2;
    options.encoder = [](const std::vector<std::uint8_t>& rgba) -> Result<std::vector<std::uint8_t>> {
        return std::vector<std::uint8_t>(16, rgba[0]);
    };
    const auto c = encode_virtual_texture(picture, options);
    REQUIRE(c);
    const Ktx2Reader read = ktx2_memory_reader(c->data(), c->size());
    const auto info = read_vt_info(read, c->size(), "t");
    REQUIRE(info);
    CHECK(info->encoding == VtEncoding::Ktx2);
    const auto page = read_vt_page(read, *info, 0, "t");
    REQUIRE(page);
    CHECK(page->size() == 16);
    CHECK_FALSE(assemble_vt_level(read, *info, 0, "t"));
    options.encoder = [](const std::vector<std::uint8_t>&) -> Result<std::vector<std::uint8_t>> {
        return Error{"no encoder", ""};
    };
    CHECK_FALSE(encode_virtual_texture(picture, options));
}

TEST_CASE("virtual texture file: hostile and damaged files are errors") {
    const auto file = encode_virtual_texture(pattern(300, 300));
    REQUIRE(file);
    auto check = [](const std::vector<std::uint8_t>& bytes) {
        const Ktx2Reader read = ktx2_memory_reader(bytes.data(), bytes.size());
        const auto info = read_vt_info(read, bytes.size(), "bad.fvt");
        if (!info) return false;
        for (int i = 0; i < int(info->pages.size()); ++i)
            if (!read_vt_page(read, *info, i, "bad.fvt")) return false;
        return true;
    };
    CHECK(check(*file));
    for (std::size_t cut : {std::size_t(0), std::size_t(10), std::size_t(31), std::size_t(33), file->size() - 1}) {
        const std::vector<std::uint8_t> bytes(file->begin(), file->begin() + std::ptrdiff_t(cut));
        CHECK_FALSE(check(bytes));
    }
    auto patched = [&](std::size_t at, std::uint32_t value) {
        std::vector<std::uint8_t> bytes = *file;
        for (int i = 0; i < 4; ++i) bytes[at + std::size_t(i)] = std::uint8_t(value >> (8 * i));
        return check(bytes);
    };
    CHECK_FALSE(patched(0, 0));            // magic
    CHECK_FALSE(patched(4, 9));            // version
    CHECK_FALSE(patched(8, 0x7FFFFFFF));   // width
    CHECK_FALSE(patched(12, 0));           // height
    CHECK_FALSE(patched(16, 7));           // encoding
    CHECK_FALSE(patched(24, 0xFFFFFFFF));  // note length
    CHECK_FALSE(patched(28, 0xFFFFFFFF));  // page count
    CHECK_FALSE(patched(32, 0xFFFFFFF0));  // first page's offset
    CHECK_FALSE(patched(36, 1));           // its high half
    CHECK_FALSE(patched(40, 0xFFFFFFFF));  // its length
    VtWriteOptions options;
    CHECK_FALSE(encode_virtual_texture(Image{}, options));
    CHECK_FALSE(encode_virtual_texture(40000, 16, [](int, std::uint8_t*) -> Result<void> { return {}; }, options));
}

TEST_CASE("virtual texture: what the import setting cuts into pages") {
    CHECK(vt_wanted("auto", 16384, 16384, false));
    CHECK(vt_wanted("auto", 2048, 12000, false));
    CHECK_FALSE(vt_wanted("auto", 8192, 8192, false));
    CHECK_FALSE(vt_wanted("auto", 16388, 4, false));  // a strip stays a plain texture
    CHECK(vt_wanted("auto", 1024, 1024, true));
    CHECK(vt_wanted("on", 256, 16, false));
    CHECK_FALSE(vt_wanted("on", 128, 128, false));  // one page: nothing to page
    CHECK_FALSE(vt_wanted("off", 32768, 32768, true));
}
