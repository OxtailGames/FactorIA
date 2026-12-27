#include <doctest.h>

#include <atomic>
#include <cstring>
#include <map>
#include <set>

#include "fa/core/virtual_texture_file.h"
#include "fa/core/virtual_texture_plan.h"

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

TEST_CASE("virtual texture file: handed out piece by piece it is the same file, and can be given up") {
    const Image picture = pattern(600, 600);
    const auto whole = encode_virtual_texture(picture);
    REQUIRE(whole);
    const auto rows = [&](int y, std::uint8_t* out) -> Result<void> {
        std::memcpy(out, picture.rgba.data() + std::size_t(y) * 600 * 4, 600 * 4);
        return {};
    };
    std::vector<std::uint8_t> pieces;
    int count = 0;
    std::uint64_t told = 0;
    const VtSink sink = [&](const std::uint8_t* data, std::size_t size, std::uint64_t total) -> Result<void> {
        ++count;
        told = total;
        pieces.insert(pieces.end(), data, data + size);
        return {};
    };
    REQUIRE(write_virtual_texture(600, 600, rows, {}, sink));
    CHECK(pieces == *whole);
    CHECK(told == whole->size());
    CHECK(count == 1 + VtGeometry{600, 600}.page_count());  // the header with the directory, then a page each
    std::atomic<bool> cancel{true};
    VtWriteOptions options;
    options.cancel = &cancel;
    count = 0;
    CHECK_FALSE(write_virtual_texture(600, 600, rows, options, sink));
    CHECK(count == 0);
}

TEST_CASE("virtual texture file: a set of tiles is put together, each tile decoded once") {
    const std::vector<std::vector<std::string>> tiles = {{"a", "b"}, {"c", "d"}};
    std::map<std::string, int> loads;
    const auto file = encode_virtual_texture_tiles(tiles,
                                                   [&](const std::string& name) -> Result<Image> {
                                                       ++loads[name];
                                                       Image img = pattern(128, 128);
                                                       for (std::size_t i = 0; i < img.rgba.size(); i += 4)
                                                           img.rgba[i + 3] = std::uint8_t(name[0]);
                                                       return img;
                                                   },
                                                   {});
    REQUIRE(file);
    CHECK(loads == std::map<std::string, int>{{"a", 1}, {"b", 1}, {"c", 1}, {"d", 1}});
    const Ktx2Reader read = ktx2_memory_reader(file->data(), file->size());
    const auto info = read_vt_info(read, file->size(), "set");
    REQUIRE(info);
    const auto level = assemble_vt_level(read, *info, 0, "set");
    REQUIRE(level);
    const auto alpha = [&](int x, int y) { return level->rgba[(std::size_t(y) * 256 + std::size_t(x)) * 4 + 3]; };
    CHECK(alpha(10, 10) == 'a');  // tile row 0 first: the usual mapping of a set
    CHECK(alpha(200, 10) == 'b');
    CHECK(alpha(10, 200) == 'c');
    CHECK(alpha(200, 200) == 'd');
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
    CHECK(vt_wanted("auto", 16384, 16384));
    CHECK(vt_wanted("auto", 2048, 12000));
    CHECK_FALSE(vt_wanted("auto", 8192, 8192));
    CHECK_FALSE(vt_wanted("auto", 16388, 4));  // a strip stays a plain texture
    CHECK(vt_wanted("on", 256, 16));
    CHECK_FALSE(vt_wanted("on", 128, 128));  // one page: nothing to page
    CHECK_FALSE(vt_wanted("off", 32768, 32768));
}

TEST_CASE("virtual texture: \"auto\" pages what only meshes draw, and only \"on\" joins numbered tiles") {
    std::map<std::string, std::string> files = {
        {"scenes/a.scene.json", R"({"entities": [
            {"components": {"MeshRenderer": {"texture": "assets/wall.png", "normalMap": "./assets/wall_n.png"}}},
            {"components": {"MeshRenderer": {"texture": "assets/both.png"}, "Sprite": {"texture": "assets/hud.png"}}},
            {"components": {"Sprite": {"texture": "assets/both.png"}}}]})"},
        {"models/rock.gltf", R"({"images": [{"uri": "rock%20face.png"}, {"uri": "data:image/png;base64,AA"}]})"},
        {"models/crate.mtl", "newmtl a\n  map_Kd -s 1 1 crate.png\r\nbump wood grain.png\n"},
        {"materials/m.material.json",
         R"({"shader": "shaders/m.glsl", "textures": {"height": {"default": "assets/height.png", "data": true}}})"},
        {"scripts/game.js", "load('assets/scripted.png')"},
        {"assets.json", R"({"assets": {"assets/wall.png": {}}})"},
        {"tools/bake.js", "'assets/wall.png'"},
        {"out/.factoria-export", ""},
        {"out/scenes/a.scene.json", R"({"Sprite": "assets/wall.png"})"},
    };
    std::vector<std::string> names;
    for (const auto& [name, text] : files) names.push_back(name);
    const VtReadFile read = [&](const std::string& f) -> std::optional<std::string> {
        const auto it = files.find(f);
        if (it == files.end()) return std::nullopt;
        return it->second;
    };
    const auto uses = [&](const std::string& path) { return vt_texture_uses(path, names, read); };
    const auto meshOnly = [&](const std::string& path) {
        const VtUses u = uses(path);
        return u.mesh && !u.other;
    };
    CHECK(meshOnly("assets/wall.png"));
    CHECK(meshOnly("assets/wall_n.png"));
    CHECK(meshOnly("models/rock face.png"));
    CHECK(meshOnly("models/crate.png"));
    CHECK(meshOnly("models/wood grain.png"));
    CHECK_FALSE(meshOnly("assets/both.png"));
    CHECK_FALSE(meshOnly("assets/hud.png"));
    CHECK_FALSE(meshOnly("assets/scripted.png"));
    CHECK_FALSE(meshOnly("assets/nobody.png"));
    CHECK(uses("assets/height.png").data);
    CHECK_FALSE(uses("assets/height.png").mesh);
    CHECK_FALSE(uses("assets/wall.png").data);

    std::set<std::string> there = {"assets/wall.png", "t.1001.png", "t.1002.png", "assets/both.png"};
    VtQuestion q;
    q.exists = [&](const std::string& f) { return there.count(f) > 0; };
    q.size = [](const std::string&) -> std::optional<std::pair<int, int>> { return std::pair{10000, 4000}; };
    int asked = 0;
    q.uses = [&](const std::string&) {
        ++asked;
        VtUses u;
        u.mesh = true;
        return u;
    };
    q.path = "t.1001.png";
    q.mode = "auto";
    VtPlan plan = vt_plan(q);
    CHECK_FALSE(plan.joined);
    CHECK(plan.hint);
    CHECK(plan.pages);  // by its own size, as one picture
    CHECK(plan.width == 10000);
    q.mode = "on";  // the project's default joins nothing
    CHECK_FALSE(vt_plan(q).joined);
    q.own = "on";
    plan = vt_plan(q);
    CHECK(plan.joined);
    CHECK_FALSE(plan.hint);
    CHECK(plan.width == 20000);
    CHECK(plan.tiles.front().size() == 2);
    q.own = "auto";
    CHECK_FALSE(vt_plan(q).joined);
    CHECK_FALSE(vt_plan(q).hint);

    q.path = "assets/wall.png";
    q.own = "";
    q.mode = "auto";
    CHECK(vt_plan(q).pages);
    q.uses = [](const std::string&) {
        VtUses u;
        u.mesh = u.other = true;
        return u;
    };
    CHECK_FALSE(vt_plan(q).pages);
    q.mode = "on";
    CHECK(vt_plan(q).pages);
    q.mode = "auto";
    asked = 0;
    q.size = [](const std::string&) -> std::optional<std::pair<int, int>> { return std::pair{2048, 2048}; };
    CHECK_FALSE(vt_plan(q).pages);
    CHECK(asked == 0);  // a small picture is left alone without reading the project
}

TEST_CASE("virtual texture: the index of who names a picture reads each file once, and again only when it changes") {
    std::map<std::string, std::string> files = {
        {"scenes/a.scene.json", R"({"components": {"MeshRenderer": {"texture": "assets/wall.png"}}})"},
        {"scenes/b.scene.json", R"({"components": {"Transform": {}}})"},
        {"scripts/game.js", "const a = 1;\nload('assets/hud.png');\n"},
    };
    std::vector<std::string> names;
    for (const auto& [name, text] : files) names.push_back(name);
    std::map<std::string, int> versions;
    std::vector<std::string> readFiles;
    const VtReadFile read = [&](const std::string& f) -> std::optional<std::string> {
        const auto it = files.find(f);
        if (it == files.end()) return std::nullopt;
        readFiles.push_back(f);
        return it->second;
    };
    const VtFileStamp stamp = [&](const std::string& f) { return "v" + std::to_string(versions[f]); };
    VtUseIndex index;
    index.refresh(names, read, stamp);
    CHECK(readFiles.size() == 3);
    CHECK(index.uses_of("assets/wall.png").mesh);
    CHECK_FALSE(index.uses_of("assets/wall.png").other);
    CHECK(index.uses_of("assets/hud.png").other);
    CHECK_FALSE(index.uses_of("assets/nobody.png").named());

    readFiles.clear();
    index.refresh(names, read, stamp);
    CHECK(readFiles.empty());
    CHECK(index.uses_of("assets/wall.png").mesh);

    files["scenes/b.scene.json"] = R"({"components": {"Sprite": {"texture": "assets/wall.png"}}})";
    ++versions["scenes/b.scene.json"];
    index.refresh(names, read, stamp);
    CHECK(readFiles == std::vector<std::string>{"scenes/b.scene.json"});
    CHECK(index.uses_of("assets/wall.png").other);

    names.pop_back();  // the script is gone
    index.refresh(names, read, stamp);
    CHECK_FALSE(index.uses_of("assets/hud.png").named());
}
