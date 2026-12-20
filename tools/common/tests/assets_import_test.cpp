// assets.import: where files land, provenance, the copied formats, Aseprite, PSD.
#include <doctest.h>

#include <cstring>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/audio/analysis.h"
#include "fa/core/asset_manifest.h"
#include "fa/scene/voxel_doc.h"
#include "fa/tooling/audio_analysis.h"
#include "fa/tooling/validate.h"

extern "C" unsigned char* stbi_zlib_compress(unsigned char* data, int data_len, int* out_len,
                                             int quality);  // stb_image_write

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

// ---- a tiny Aseprite writer ------------------------------------------------------------------------------

struct Bytes {
    std::vector<std::uint8_t> v;
    Bytes& u8(unsigned x) {
        v.push_back(std::uint8_t(x));
        return *this;
    }
    Bytes& u16(unsigned x) { return u8(x & 255).u8(x >> 8); }
    Bytes& u32(unsigned x) { return u16(x & 0xffff).u16(x >> 16); }
    Bytes& zeros(int n) {
        v.insert(v.end(), std::size_t(n), 0);
        return *this;
    }
    Bytes& str(const std::string& s) {
        u16(unsigned(s.size()));
        v.insert(v.end(), s.begin(), s.end());
        return *this;
    }
    Bytes& add(const Bytes& b) {
        v.insert(v.end(), b.v.begin(), b.v.end());
        return *this;
    }
};

Bytes chunk(unsigned type, const Bytes& data) { return Bytes().u32(unsigned(data.v.size()) + 6).u16(type).add(data); }

Bytes layer(const std::string& name, unsigned flags = 1, unsigned blend = 0, unsigned opacity = 255, unsigned type = 0,
            unsigned level = 0) {
    return chunk(0x2004,
                 Bytes().u16(flags).u16(type).u16(level).u16(0).u16(0).u16(blend).u8(opacity).zeros(3).str(name));
}

Bytes cel_header(unsigned layerIndex, int x, int y, unsigned opacity, unsigned type, int z = 0) {
    return Bytes()
        .u16(layerIndex)
        .u16(unsigned(x) & 0xffff)
        .u16(unsigned(y) & 0xffff)
        .u8(opacity)
        .u16(type)
        .u16(unsigned(z) & 0xffff)
        .zeros(5);
}

Bytes cel_raw(unsigned layerIndex, int x, int y, int w, int h, const std::vector<std::uint8_t>& pixels,
              unsigned opacity = 255) {
    Bytes b = cel_header(layerIndex, x, y, opacity, 0);
    b.u16(unsigned(w)).u16(unsigned(h));
    b.v.insert(b.v.end(), pixels.begin(), pixels.end());
    return chunk(0x2005, b);
}

Bytes cel_zlib(unsigned layerIndex, int x, int y, int w, int h, const std::vector<std::uint8_t>& pixels,
               unsigned opacity = 255) {
    int length = 0;
    std::vector<std::uint8_t> copy = pixels;
    unsigned char* z = stbi_zlib_compress(copy.data(), int(copy.size()), &length, 8);
    REQUIRE(z != nullptr);
    Bytes b = cel_header(layerIndex, x, y, opacity, 2);
    b.u16(unsigned(w)).u16(unsigned(h));
    b.v.insert(b.v.end(), z, z + length);
    std::free(z);
    return chunk(0x2005, b);
}

Bytes cel_linked(unsigned layerIndex, unsigned frame) {
    return chunk(0x2005, cel_header(layerIndex, 0, 0, 255, 1).u16(frame));
}

// from, to, direction, name
Bytes tags(const std::vector<std::tuple<int, int, int, std::string>>& list) {
    Bytes b;
    b.u16(unsigned(list.size())).zeros(8);
    for (const auto& [from, to, dir, name] : list)
        b.u16(unsigned(from)).u16(unsigned(to)).u8(unsigned(dir)).u16(0).zeros(6).zeros(3).u8(0).str(name);
    return chunk(0x2018, b);
}

// from, to, direction, repeat, name
Bytes tags_repeat(const std::vector<std::tuple<int, int, int, int, std::string>>& list) {
    Bytes b;
    b.u16(unsigned(list.size())).zeros(8);
    for (const auto& [from, to, dir, repeat, name] : list)
        b.u16(unsigned(from))
            .u16(unsigned(to))
            .u8(unsigned(dir))
            .u16(unsigned(repeat))
            .zeros(6)
            .zeros(3)
            .u8(0)
            .str(name);
    return chunk(0x2018, b);
}

Bytes palette(const std::vector<Rgba>& colors) {
    Bytes b;
    b.u32(unsigned(colors.size())).u32(0).u32(unsigned(colors.size()) - 1).zeros(8);
    for (const Rgba& c : colors) b.u16(0).u8(c.r).u8(c.g).u8(c.b).u8(c.a);
    return chunk(0x2019, b);
}

Bytes frame(unsigned durationMs, const std::vector<Bytes>& chunks) {
    Bytes body;
    for (const Bytes& c : chunks) body.add(c);
    Bytes b;
    b.u32(unsigned(body.v.size()) + 16).u16(0xF1FA).u16(unsigned(chunks.size())).u16(durationMs).zeros(2).u32(0);
    return b.add(body);
}

std::string aseprite(int w, int h, int depth, const std::vector<Bytes>& frames, unsigned transparentIndex = 0) {
    Bytes body;
    for (const Bytes& f : frames) body.add(f);
    Bytes b;
    b.u32(unsigned(body.v.size()) + 128)
        .u16(0xA5E0)
        .u16(unsigned(frames.size()))
        .u16(unsigned(w))
        .u16(unsigned(h))
        .u16(unsigned(depth));
    b.u32(1).u16(100).u32(0).u32(0).u8(transparentIndex).zeros(3).u16(0).u8(1).u8(1).zeros(8).zeros(84);
    REQUIRE(b.v.size() == 128);
    b.add(body);
    return std::string(b.v.begin(), b.v.end());
}

std::vector<std::uint8_t> rgba_block(int count, Rgba c) {
    // Sized up front and filled by index: GCC 13 at -O2 reads the inlined initializer_list insert as a 4-byte write
    // into an empty buffer (-Werror=stringop-overflow) in the small player profile's build.
    std::vector<std::uint8_t> v(static_cast<std::size_t>(count > 0 ? count : 0) * 4);
    for (std::size_t i = 0; i + 3 < v.size(); i += 4) {
        v[i] = c.r;
        v[i + 1] = c.g;
        v[i + 2] = c.b;
        v[i + 3] = c.a;
    }
    return v;
}

const Json* find_clip(const Json& sheet, const std::string& name) {
    for (const Json& c : sheet["clips"])
        if (c["name"] == name) return &c;
    return nullptr;
}

// A file from elsewhere on the machine: outside the project folder.
std::string art(AssetsProject& p, const std::string& name, const std::string& bytes) {
    const stdfs::path file = p.tmp.path / "art" / name;
    write_all(file, bytes);
    return file.string();
}

}  // namespace

TEST_CASE("assets.import: Aseprite flat: true makes one sheet and its clips, no document") {
    AssetsProject p;
    const Rgba red{255, 0, 0, 255}, blue{0, 0, 255, 255};
    // Layers: 0 "body", 1 "hidden" (not visible), 2 "half" (layer opacity 128), 3 "glow" (addition blend mode).
    std::vector<Bytes> first = {layer("body"), layer("hidden", 0), layer("half", 1, 0, 128), layer("glow", 1, 16)};
    first.push_back(cel_zlib(0, 0, 0, 4, 2, rgba_block(8, red)));   // a compressed cel: the whole frame red
    first.push_back(cel_zlib(1, 0, 0, 4, 2, rgba_block(8, blue)));  // on a hidden layer: must not show
    first.push_back(tags({{0, 1, 0, "idle"}, {2, 3, 2, "run"}}));   // "run" is ping-pong
    std::vector<Bytes> frames;
    frames.push_back(frame(100, first));
    frames.push_back(frame(100, {cel_linked(0, 0)}));  // a linked cel: red again
    frames.push_back(
        frame(50, {cel_raw(0, 1, 1, 2, 1, rgba_block(2, {0, 255, 0, 255}), 128)}));  // raw, partial, cel opacity 128
    frames.push_back(frame(50, {cel_raw(2, 0, 0, 1, 1, rgba_block(1, red))}));       // on the layer with opacity 128
    const std::string source = art(p, "hero.aseprite", aseprite(4, 2, 32, frames));

    const Json r = p.ok("assets.import", {{"source", source}, {"license", "CC0"}, {"author", "Ana"}, {"flat", true}});
    CHECK(r["importer"] == "aseprite");
    CHECK_FALSE(p.exists("assets/hero.image.json"));
    CHECK(r["path"] == "assets/hero.png");
    const Json& sheet = r["sheet"];
    CHECK(sheet["columns"] == 2);
    CHECK(sheet["rows"] == 2);
    CHECK(sheet["frameWidth"] == 4);
    CHECK(sheet["frameHeight"] == 2);
    CHECK(sheet["frames"] == 4);
    REQUIRE(sheet["clips"].size() == 2);
    const Json* idle = find_clip(sheet, "idle");
    const Json* run = find_clip(sheet, "run");
    REQUIRE((idle && run));
    CHECK((*idle)["firstFrame"] == 0);
    CHECK((*idle)["lastFrame"] == 1);
    CHECK((*idle)["fps"] == 10);
    CHECK((*run)["firstFrame"] == 2);
    CHECK((*run)["lastFrame"] == 3);
    CHECK((*run)["fps"] == 20);
    CHECK(has_text(r["warnings"], "'run' (ping-pong)"));
    CHECK(has_text(r["warnings"], "'glow' (addition)"));
    CHECK(has_text(r["nextSteps"], "SpriteAnimator"));

    const Image img = read_png(p.file("assets/hero.png"));
    REQUIRE(img.width == 8);
    REQUIRE(img.height == 4);
    CHECK(get(img, 0, 0) == red);  // frame 0: red everywhere, the hidden blue layer is not drawn
    CHECK(get(img, 3, 1) == red);
    CHECK(get(img, 4, 0) == red);  // frame 1: the linked cel
    CHECK(get(img, 7, 1) == red);
    CHECK(get(img, 0, 2).a == 0);  // frame 2: only the partial cel
    CHECK(get(img, 1, 3) == Rgba{0, 255, 0, 128});
    CHECK(get(img, 2, 3) == Rgba{0, 255, 0, 128});
    CHECK(get(img, 3, 3).a == 0);
    CHECK(get(img, 4, 2) == Rgba{255, 0, 0, 128});  // frame 3: layer opacity 128
    CHECK(get(img, 5, 2).a == 0);

    const Json entry = p.manifest()["assets"]["assets/hero.png"];
    CHECK(entry["sheet"] == sheet);
    CHECK(entry["provenance"]["origin"] == "imported");
    CHECK(entry["provenance"]["license"] == "CC0");
    CHECK(entry["provenance"]["author"] == "Ana");
    CHECK(entry["provenance"]["date"] == assets::today());
    CHECK(entry["provenance"]["source"].get<std::string>().find("hero.aseprite") != std::string::npos);
    CHECK_FALSE(entry["provenance"].contains("ai"));

    // `columns` lays the frames out in one row.
    const Json row =
        p.ok("assets.import", {{"source", source}, {"path", "assets/row.png"}, {"columns", 4}, {"flat", true}});
    CHECK(row["sheet"]["columns"] == 4);
    CHECK(row["sheet"]["rows"] == 1);
    CHECK(read_png(p.file("assets/row.png")).width == 16);
}

TEST_CASE("assets.import: an Aseprite file becomes an image document with layers, cels, durations and tags") {
    AssetsProject p;
    const Rgba red{255, 0, 0, 255}, blue{0, 0, 255, 255};
    // Layers: 0 "body", 1 "hidden" (not visible), 2 "glow" (multiply blend, opacity 128), 3 "odd" (divide: no equivalent), 4 an empty one.
    std::vector<Bytes> first = {layer("body"), layer("hidden", 0), layer("glow", 1, 1, 128), layer("odd", 1, 18),
                                layer("nothing")};
    first.push_back(cel_zlib(0, 0, 0, 2, 2, rgba_block(4, red)));
    first.push_back(cel_zlib(1, 0, 0, 2, 2, rgba_block(4, blue)));
    first.push_back(cel_raw(2, 1, 0, 1, 1, rgba_block(1, blue)));
    first.push_back(cel_raw(3, 0, 1, 1, 1, rgba_block(1, blue)));
    first.push_back(
        tags_repeat({{0, 1, 0, 0, "idle"}, {2, 3, 2, 2, "run"}, {3, 3, 3, 0, "idle"}, {1, 9, 0, 0, "gone"}}));
    std::vector<Bytes> frames;
    frames.push_back(frame(100, first));
    frames.push_back(frame(100, {cel_linked(0, 0), cel_linked(2, 0)}));  // body and glow link frame 0
    frames.push_back(frame(250, {cel_raw(0, 1, 0, 1, 2, rgba_block(2, {0, 255, 0, 255}), 128),
                                 cel_linked(2, 0)}));                   // a new body cel, cel opacity 128
    frames.push_back(frame(50, {cel_linked(0, 0), cel_linked(2, 0)}));  // the body is frame 0's again
    frames.push_back(frame(30, {cel_linked(2, 0)}));                    // no body cel: nothing
    const std::string source = art(p, "hero.aseprite", aseprite(2, 2, 32, frames));

    const Json r = p.ok("assets.import", {{"source", source}, {"license", "CC0"}, {"author", "Ana"}});
    CHECK(r["importer"] == "aseprite");
    CHECK(r["path"] == "assets/hero.png");
    CHECK(r["details"]["frames"] == 5);
    CHECK(r["details"]["document"] == "assets/hero.image.json");

    const Json doc = parse_json(read_all(p.file("assets/hero.image.json")), "hero.image.json").value();
    REQUIRE(doc["frames"].size() == 5);
    CHECK(doc["frames"][2]["duration"] == 250);
    CHECK(doc["frames"][3]["duration"] == 50);
    REQUIRE(doc["tags"].size() == 3);  // "gone" is out of range and skipped; the second "idle" is renamed
    CHECK(doc["tags"][2]["name"] == "idle 2");
    CHECK(doc["tags"][0]["name"] == "idle");
    CHECK_FALSE(doc["tags"][0].contains("direction"));
    CHECK(doc["tags"][1]["name"] == "run");
    CHECK(doc["tags"][1]["direction"] == "pingpong");
    CHECK(doc["tags"][1]["repeat"] == 2);
    REQUIRE(doc["layers"].size() == 4);  // the empty layer is left out; the hidden one stays, hidden
    CHECK(doc["layers"][1]["name"] == "hidden");
    CHECK(doc["layers"][1]["visible"] == false);
    const Json& body = doc["layers"][0];
    CHECK(body["name"] == "body");
    CHECK(body["kind"] == "pixels");
    CHECK(body["source"].get<std::string>().find("assets/hero.layers/") == 0);
    REQUIRE(body["cels"].size() == 3);  // frame 1 shows frame 0's cel again: it holds, and needs no cel
    CHECK(body["cels"][0]["frame"] == 2);
    CHECK(body["cels"][0]["source"].get<std::string>() != body["source"].get<std::string>());
    CHECK(body["cels"][0]["x"] == 1);
    CHECK(body["cels"][1]["frame"] == 3);
    CHECK(body["cels"][1]["link"] == 0);  // frame 0's cel again, after another one: a link, not a copy
    CHECK(body["cels"][2]["frame"] == 4);
    CHECK(body["cels"][2]["empty"] == true);
    CHECK(doc["layers"][2]["name"] == "glow");
    CHECK(doc["layers"][2]["blend"] == "multiply");
    CHECK(doc["layers"][2]["opacity"] == doctest::Approx(128.0 / 255.0).epsilon(0.001));
    CHECK_FALSE(doc["layers"][2].contains("cels"));  // linked in every frame: one picture
    CHECK(doc["layers"][3]["name"] == "odd");
    CHECK_FALSE(doc["layers"][3].contains("blend"));

    // The baked sheet: the cels in a grid, the tags as clips; the hidden layer is hidden, not left out.
    // (the hidden layer is not in the file list of visible layers, so it is the one at index 1 after "body": checked below)
    CHECK(has_text(r["warnings"], "'odd' (divide)"));
    CHECK(has_text(r["warnings"], "'nothing'"));
    CHECK(has_text(r["warnings"], "'gone'"));
    CHECK(has_text(r["warnings"], "covers frames 1-9"));
    CHECK(has_text(r["warnings"], "more than once"));
    REQUIRE(r.contains("sheet"));
    const Json& sheet = r["sheet"];
    CHECK(sheet["frameWidth"] == 2);
    CHECK(sheet["frameHeight"] == 2);
    const Json* idle = find_clip(sheet, "idle");
    const Json* run = find_clip(sheet, "run");
    REQUIRE((idle && run));
    CHECK((*idle)["firstFrame"] == 0);
    CHECK((*idle)["lastFrame"] == 1);
    CHECK((*idle)["fps"] == 10);
    CHECK((*run)["loop"] == false);               // repeat 2
    CHECK((*run)["firstFrame"].get<int>() >= 4);  // ping-pong twice and a duration of 250/50 need extra cells
    CHECK(has_text(r["nextSteps"], "SpriteAnimator"));
    CHECK(p.manifest()["assets"]["assets/hero.png"]["sheet"] == sheet);

    const Image img = read_png(p.file("assets/hero.png"));
    const int cols = sheet["columns"].get<int>();
    REQUIRE(img.width == cols * 2);
    CHECK(get(img, 0, 0) == red);  // frame 0: the red body; the hidden blue layer is not drawn
    CHECK(get(img, 0, 1).a == 255);
    CHECK(get(img, 2 % (cols * 2), 0).a == 255);  // cell 1 is frame 1: the linked body

    // Provenance: every file the import wrote says where it came from; the document is the source of the sheet.
    const Json entry = p.manifest()["assets"]["assets/hero.png"];
    CHECK(entry["provenance"]["origin"] == "imported");
    CHECK(entry["provenance"]["license"] == "CC0");
    CHECK(entry["provenance"]["author"] == "Ana");
    CHECK(entry["provenance"]["source"].get<std::string>().find("hero.aseprite") != std::string::npos);
    CHECK(entry["provenance"]["recipe"]["command"] == "image.bake");
    CHECK(p.manifest()["assets"][body["source"].get<std::string>()]["provenance"]["origin"] == "imported");
    CHECK(p.ok("image.info", {{"path", "assets/hero.image.json"}})["bake"]["state"] == "fresh");
    // And the document plays on: the tag is a clip by name, and a frame can be edited.
    p.ok("image.frame.set", {{"path", "assets/hero.image.json"}, {"frame", 0}, {"duration", 400}});
    CHECK(p.manifest()["assets"]["assets/hero.png"]["sheet"]["clips"].size() == 3);

    // `columns` lays the cells out in one row.
    const Json row = p.ok("assets.import", {{"source", source}, {"path", "assets/row.png"}, {"columns", 2}});
    CHECK(row["sheet"]["columns"] == 2);
}

TEST_CASE("assets.import: an indexed Aseprite file stays an indexed document with its palette") {
    AssetsProject p;
    // Index 0 is the transparent one; 1 red, 2 green, 3 a duplicate of red, 4 half transparent (never used here).
    const Bytes pal = palette({{0, 0, 0, 0}, {255, 0, 0, 255}, {0, 255, 0, 255}, {255, 0, 0, 255}, {9, 9, 9, 100}});
    const std::string indexed = art(p, "dot.aseprite",
                                    aseprite(2, 2, 8,
                                             {frame(80, {pal, layer("dot"), cel_raw(0, 0, 0, 2, 2, {0, 1, 2, 3})}),
                                              frame(120, {cel_raw(0, 0, 0, 2, 2, {1, 0, 0, 2})})},
                                             0));
    const Json r = p.ok("assets.import", {{"source", indexed}});
    CHECK(r["details"]["indexedDocument"] == true);
    const Json doc = parse_json(read_all(p.file("assets/dot.image.json")), "dot.image.json").value();
    REQUIRE(doc["palette"].size() == 2);  // the colours the pictures use, each once: the duplicate red is index 0 again
    CHECK(doc["palette"][0] == "#ff0000");
    CHECK(doc["palette"][1] == "#00ff00");
    const Json& layer0 = doc["layers"][0];
    CHECK(layer0["kind"] == "indexed");
    CHECK(layer0["rows"] == Json::array({".0", "10"}));  // the transparent index is '.'
    REQUIRE(layer0["cels"].size() == 1);
    CHECK(layer0["cels"][0]["rows"] == Json::array({"0.", ".1"}));
    CHECK(doc["frames"][0]["duration"] == 80);
    CHECK(doc["frames"][1]["duration"] == 120);
    // The sheet has the same pixels as the palette colours.
    const Image img = read_png(p.file("assets/dot.png"));
    CHECK(get(img, 1, 0) == Rgba{255, 0, 0, 255});
    CHECK(get(img, 0, 1) == Rgba{0, 255, 0, 255});
    CHECK(get(img, 0, 0).a == 0);
    // image.palette lists it: it is a real indexed document.
    CHECK(p.ok("image.palette", {{"path", "assets/dot.image.json"}}).contains("palette"));

    // A palette colour with its own alpha cannot be a document palette colour: the layers are pixels layers.
    const Bytes alphaPal = palette({{0, 0, 0, 0}, {255, 0, 0, 255}, {0, 255, 0, 128}});
    const std::string soft =
        art(p, "soft.aseprite",
            aseprite(2, 2, 8, {frame(100, {alphaPal, layer("l"), cel_raw(0, 0, 0, 2, 2, {0, 1, 2, 1})})}));
    const Json s = p.ok("assets.import", {{"source", soft}});
    CHECK(s["details"]["indexedDocument"] == false);
    CHECK(has_text(s["warnings"], "alpha"));
    const Json softDoc = parse_json(read_all(p.file("assets/soft.image.json")), "soft.image.json").value();
    CHECK(softDoc["layers"][0]["kind"] == "pixels");
    CHECK_FALSE(softDoc.contains("frames"));  // one frame, no tags: a plain PNG
    CHECK_FALSE(s.contains("sheet"));
    CHECK(read_png(p.file("assets/soft.png")).width == 2);
}

TEST_CASE(
    "assets.import: Aseprite indexed color uses the palette and the transparent index; grayscale uses its alpha") {
    AssetsProject p;
    const Bytes pal = palette({{0, 0, 0, 255}, {255, 0, 0, 255}, {0, 255, 0, 128}});
    const std::vector<std::uint8_t> indices = {0, 1, 2, 1};
    const std::string indexed =
        art(p, "indexed.aseprite", aseprite(2, 2, 8, {frame(100, {pal, layer("l"), cel_raw(0, 0, 0, 2, 2, indices)})}));
    p.ok("assets.import", {{"source", indexed}});
    const Image a = read_png(p.file("assets/indexed.png"));
    CHECK(get(a, 0, 0).a == 0);  // the transparent index
    CHECK(get(a, 1, 0) == Rgba{255, 0, 0, 255});
    CHECK(get(a, 0, 1) == Rgba{0, 255, 0, 128});  // the palette entry has its own alpha
    CHECK(get(a, 1, 1) == Rgba{255, 0, 0, 255});

    // On a Background layer the transparent index is an ordinary color.
    const std::string background =
        art(p, "bg.aseprite",
            aseprite(2, 2, 8, {frame(100, {pal, layer("Background", 1 | 8), cel_raw(0, 0, 0, 2, 2, indices)})}));
    p.ok("assets.import", {{"source", background}});
    CHECK(get(read_png(p.file("assets/bg.png")), 0, 0) == Rgba{0, 0, 0, 255});

    // The old palette chunk (0x0004).
    const Bytes oldPalette = chunk(0x0004, Bytes().u16(1).u8(0).u8(2).u8(255).u8(0).u8(0).u8(0).u8(255).u8(0));
    const std::string old =
        art(p, "old.aseprite",
            aseprite(2, 1, 8, {frame(100, {oldPalette, layer("l"), cel_raw(0, 0, 0, 2, 1, {0, 1})})}, 5));
    p.ok("assets.import", {{"source", old}});
    const Image o = read_png(p.file("assets/old.png"));
    CHECK(get(o, 0, 0) == Rgba{255, 0, 0, 255});
    CHECK(get(o, 1, 0) == Rgba{0, 255, 0, 255});

    const std::string gray =
        art(p, "gray.aseprite",
            aseprite(2, 1, 16, {frame(100, {layer("l"), cel_raw(0, 0, 0, 2, 1, {100, 255, 200, 128})})}));
    p.ok("assets.import", {{"source", gray}});
    const Image g = read_png(p.file("assets/gray.png"));
    CHECK(get(g, 0, 0) == Rgba{100, 100, 100, 255});
    CHECK(get(g, 1, 0) == Rgba{200, 200, 200, 128});
}

TEST_CASE("assets.import: a damaged Aseprite file is an error that says what is wrong") {
    AssetsProject p;
    const std::string good =
        aseprite(2, 1, 32, {frame(100, {layer("l"), cel_zlib(0, 0, 0, 2, 1, rgba_block(2, {1, 2, 3, 255}))})});
    CommandResult cut = p.call("assets.import", {{"source", art(p, "cut.aseprite", good.substr(0, good.size() - 6))}});
    REQUIRE_FALSE(cut.ok);
    CHECK(cut.error["message"].get<std::string>().find("cut.aseprite") != std::string::npos);
    CHECK(cut.error["message"].get<std::string>().find("cut short") != std::string::npos);
    CHECK_FALSE(cut.error["hint"].get<std::string>().empty());
    CommandResult notAse = p.call("assets.import", {{"source", art(p, "text.aseprite", std::string(200, 'x'))}});
    REQUIRE_FALSE(notAse.ok);
    CHECK(notAse.error["message"].get<std::string>().find("signature") != std::string::npos);
    CHECK_FALSE(p.exists("assets/cut.png"));
    CHECK_FALSE(p.exists("assets.json"));
}

TEST_CASE("assets.import: destination rules and the errors that teach") {
    AssetsProject p;
    const std::string png = art(p, "hero.png", png_string(make_image(4, 4, {9, 9, 9, 255})));

    const Json r =
        p.ok("assets.import",
             {{"source", png}, {"path", "assets/chars/"}, {"sourceUrl", "https://example.com/hero"}, {"ai", true}});
    CHECK(r["path"] == "assets/chars/hero.png");
    CHECK(r["details"]["width"] == 4);
    CHECK(p.manifest()["assets"]["assets/chars/hero.png"]["provenance"]["source"] == "https://example.com/hero");
    CHECK(p.manifest()["assets"]["assets/chars/hero.png"]["provenance"]["ai"] == true);
    CHECK(has_text(r["nextSteps"], "license"));  // no license given: the result asks for one

    CommandResult outside = p.call("assets.import", {{"source", png}, {"path", "sprites/hero.png"}});
    REQUIRE_FALSE(outside.ok);
    CHECK(outside.error["message"].get<std::string>().find("under assets/") != std::string::npos);
    CommandResult wrongExt = p.call("assets.import", {{"source", png}, {"path", "assets/hero.jpg"}});
    REQUIRE_FALSE(wrongExt.ok);
    CHECK(wrongExt.error["message"].get<std::string>().find("'.png'") != std::string::npos);
    CommandResult escape = p.call("assets.import", {{"source", png}, {"path", "assets/../../x.png"}});
    CHECK_FALSE(escape.ok);

    CommandResult again = p.call("assets.import", {{"source", png}, {"path", "assets/chars/hero.png"}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");
    CHECK(again.error["hint"].get<std::string>().find("overwrite") != std::string::npos);
    CHECK(p.call("assets.import", {{"source", png}, {"path", "assets/chars/hero.png"}, {"overwrite", true}}).ok);

    CommandResult missing = p.call("assets.import", {{"source", (p.tmp.path / "nope.png").string()}});
    CHECK(missing.error["code"] == "not_found");
    CommandResult url = p.call("assets.import", {{"source", "https://example.com/x.png"}});
    REQUIRE_FALSE(url.ok);
    CHECK(url.error["hint"].get<std::string>().find("sourceUrl") != std::string::npos);
    CommandResult blend = p.call("assets.import", {{"source", art(p, "ship.blend", "x")}});
    REQUIRE_FALSE(blend.ok);
    CHECK(blend.error["hint"].get<std::string>().find("glTF") != std::string::npos);
    CommandResult notImage = p.call("assets.import", {{"source", art(p, "bad.png", "not a png")}});
    CHECK_FALSE(notImage.ok);
    CHECK_FALSE(p.exists("assets/bad.png"));

    // A broken assets.json is reported before any file is written.
    write_all(p.file("assets.json"), "{ nope");
    CommandResult broken = p.call("assets.import", {{"source", png}, {"path", "assets/other.png"}});
    REQUIRE_FALSE(broken.ok);
    CHECK(broken.error["message"].get<std::string>().find("assets.json") != std::string::npos);
    CHECK_FALSE(p.exists("assets/other.png"));
}

TEST_CASE("assets.import: sounds and fonts are copied into their folders; names are made safe") {
    AssetsProject p;
    const Json wav = p.ok("assets.import", {{"source", art(p, "Jump (2).wav", "RIFFdata")}, {"license", "CC-BY 4.0"}});
    CHECK(wav["path"] == "assets/audio/Jump__2_.wav");
    CHECK(read_all(p.file("assets/audio/Jump__2_.wav")) == "RIFFdata");
    CHECK(wav["written"][0]["kind"] == "audio");
    CHECK(has_text(wav["nextSteps"], "audio.play"));
    const Json font = p.ok("assets.import", {{"source", art(p, "Some Font.TTF", "ttfdata")}});
    CHECK(font["path"] == "assets/fonts/Some_Font.ttf");
}

TEST_CASE("assets.import: a .gltf brings its buffer and images along") {
    AssetsProject p;
    write_all(p.tmp.path / "art/model.bin", "abcd");
    write_png(p.tmp.path / "art/tex/wood floor.png", make_image(2, 2, {1, 2, 3, 255}));
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"buffers":[{"uri":"model.bin","byteLength":4},{"uri":"data:application/octet-stream;base64,AAAA","byteLength":3}],
        "images":[{"uri":"tex/wood%20floor.png"},{"uri":"missing.png"}]})";
    const Json r = p.ok("assets.import", {{"source", art(p, "model.gltf", gltf)}});
    CHECK(r["path"] == "assets/models/model.gltf");
    CHECK(r["details"]["buffers"] == 1);
    CHECK(r["details"]["images"] == 1);
    CHECK(read_all(p.file("assets/models/model.bin")) == "abcd");
    CHECK(p.exists("assets/models/tex/wood floor.png"));
    CHECK(has_text(r["warnings"], "missing.png"));
    CHECK(p.manifest()["assets"].contains("assets/models/model.bin"));

    CommandResult noBuffer =
        p.call("assets.import",
               {{"source", art(p, "broken.gltf",
                               R"({"asset":{"version":"2.0"},"buffers":[{"uri":"gone.bin","byteLength":4}]})")}});
    REQUIRE_FALSE(noBuffer.ok);
    CHECK(noBuffer.error["message"].get<std::string>().find("gone.bin") != std::string::npos);
    CommandResult remote =
        p.call("assets.import",
               {{"source",
                 art(p, "remote.gltf", R"({"asset":{"version":"2.0"},"images":[{"uri":"https://x.test/a.png"}]})")}});
    CHECK_FALSE(remote.ok);
}

TEST_CASE("assets.import: a PSD without layers becomes a PNG of its merged image") {
    AssetsProject p;
    auto be16 = [](Bytes& b, unsigned v) { b.u8(v >> 8).u8(v & 255); };
    auto be32 = [&](Bytes& b, unsigned v) {
        be16(b, v >> 16);
        be16(b, v & 0xffff);
    };
    Bytes psd;
    psd.v.insert(psd.v.end(), {'8', 'B', 'P', 'S'});
    be16(psd, 1);
    psd.zeros(6);
    be16(psd, 3);  // channels
    be32(psd, 2);  // height
    be32(psd, 2);  // width
    be16(psd, 8);  // bits per channel
    be16(psd, 3);  // RGB
    be32(psd, 0);  // color mode data
    be32(psd, 0);  // image resources
    be32(psd, 0);  // layers and masks
    be16(psd, 0);  // raw image data, one plane per channel
    psd.v.insert(psd.v.end(), {255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255});
    const Json r = p.ok("assets.import", {{"source", art(p, "layers.psd", std::string(psd.v.begin(), psd.v.end()))}});
    CHECK(r["importer"] == "psd");
    CHECK(r["path"] == "assets/layers.png");
    CHECK(has_text(r["warnings"], "no layers"));
    const Image img = read_png(p.file("assets/layers.png"));
    CHECK(get(img, 0, 0) == Rgba{255, 0, 0, 255});
    CHECK(get(img, 1, 0) == Rgba{0, 255, 0, 255});
    CHECK(get(img, 0, 1) == Rgba{0, 0, 255, 255});
    CHECK(get(img, 1, 1) == Rgba{255, 255, 255, 255});

    CommandResult bad = p.call("assets.import", {{"source", art(p, "fake.psd", "not photoshop")}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("Photoshop") != std::string::npos);
}

namespace {

// A binary glTF whose JSON chunk is `json` (no BIN chunk).
std::string glb_with(std::string json) {
    while (json.size() % 4) json += ' ';
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char(v >> (8 * i)));
    };
    b += "glTF";
    u32(2);
    u32(std::uint32_t(20 + json.size()));
    u32(std::uint32_t(json.size()));
    b += "JSON";
    b += json;
    return b;
}

}  // namespace

TEST_CASE("assets.import: a .glb brings its external texture, validate passes, and a collision warns") {
    AssetsProject p;
    write_png(p.tmp.path / "kitA/Textures/colormap.png", make_image(2, 2, {1, 2, 3, 255}));
    write_png(p.tmp.path / "kitB/Textures/colormap.png", make_image(2, 2, {200, 2, 3, 255}));
    const std::string json = R"({"asset":{"version":"2.0"},"images":[{"uri":"Textures/colormap.png"}]})";
    write_all(p.tmp.path / "kitA/tree.glb", glb_with(json));
    write_all(p.tmp.path / "kitB/rock.glb", glb_with(json));

    const Json a = p.ok("assets.import", {{"source", (p.tmp.path / "kitA/tree.glb").string()}});
    CHECK(a["details"]["images"] == 1);
    CHECK(p.exists("assets/models/Textures/colormap.png"));
    CHECK(p.manifest()["assets"].contains("assets/models/Textures/colormap.png"));
    CHECK_FALSE(a.contains("warnings"));
    {
        ValidationReport r = validate_project(p.dir);
        for (const ValidationIssue& e : r.errors) CHECK_MESSAGE(e.file != "assets/models/tree.glb", e.message);
    }

    // the same texture again is shared silently; a different one is kept and warned about
    const Json same = p.ok("assets.import",
                           {{"source", (p.tmp.path / "kitA/tree.glb").string()}, {"path", "assets/models/tree2.glb"}});
    CHECK_FALSE(same.contains("warnings"));
    const Json clash = p.ok("assets.import", {{"source", (p.tmp.path / "kitB/rock.glb").string()}});
    CHECK(has_warning(clash, "Textures/colormap.png"));
    CHECK(has_warning(clash, "DIFFERENT"));
    CHECK(read_png(p.file("assets/models/Textures/colormap.png")).rgba[0] ==
          1);  // the first kit's texture is still there
    // its own folder avoids it
    const Json own =
        p.ok("assets.import", {{"source", (p.tmp.path / "kitB/rock.glb").string()}, {"path", "assets/models/kitB/"}});
    CHECK_FALSE(own.contains("warnings"));
    CHECK(read_png(p.file("assets/models/kitB/Textures/colormap.png")).rgba[0] == 200);

    // validate reports a model whose texture is gone
    stdfs::remove(p.file("assets/models/kitB/Textures/colormap.png"));
    ValidationReport r = validate_project(p.dir);
    bool found = false;
    for (const ValidationIssue& e : r.errors)
        if (e.file == "assets/models/kitB/rock.glb" && e.message.find("colormap.png") != std::string::npos)
            found = true;
    CHECK(found);
}

TEST_CASE("assets.import: a different buffer with the same name is a clash, an identical one is shared") {
    AssetsProject p;
    const std::string gltf = R"({"asset":{"version":"2.0"},"buffers":[{"uri":"scene.bin","byteLength":4}]})";
    write_all(p.tmp.path / "a/car.gltf", gltf);
    write_all(p.tmp.path / "a/scene.bin", "AAAA");
    write_all(p.tmp.path / "b/boat.gltf", gltf);
    write_all(p.tmp.path / "b/scene.bin", "BBBB");
    p.ok("assets.import", {{"source", (p.tmp.path / "a/car.gltf").string()}});
    const Json same =
        p.ok("assets.import", {{"source", (p.tmp.path / "a/car.gltf").string()}, {"path", "assets/models/car2.gltf"}});
    CHECK_FALSE(same.contains("warnings"));
    CommandResult clash = p.call("assets.import", {{"source", (p.tmp.path / "b/boat.gltf").string()}});
    REQUIRE_FALSE(clash.ok);
    CHECK(clash.error["message"].get<std::string>().find("scene.bin") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/boat.gltf"));
    CHECK(read_all(p.file("assets/models/scene.bin")) == "AAAA");
    p.ok("assets.import", {{"source", (p.tmp.path / "b/boat.gltf").string()}, {"path", "assets/models/b/"}});
    CHECK(read_all(p.file("assets/models/b/scene.bin")) == "BBBB");
}

TEST_CASE("assets.synth_sound: the same seed gives the same bytes, another seed another take, provenance recorded") {
    AssetsProject p;
    const Json a = p.ok("assets.synth_sound", {{"path", "assets/audio/bark.wav"}, {"preset", "bark"}, {"seed", 3}});
    CHECK(a["path"] == "assets/audio/bark.wav");
    const std::string first = without_source(read_all(p.file("assets/audio/bark.wav")), ".wav");
    REQUIRE(first.size() > 44);
    CHECK(first.substr(0, 4) == "RIFF");
    p.ok("assets.synth_sound", {{"path", "assets/audio/bark2.wav"}, {"preset", "bark"}, {"seed", 3}});
    CHECK(without_source(read_all(p.file("assets/audio/bark2.wav")), ".wav") == first);
    p.ok("assets.synth_sound", {{"path", "assets/audio/bark3.wav"}, {"preset", "bark"}, {"seed", 4}});
    CHECK(read_all(p.file("assets/audio/bark3.wav")) != first);
    const Json prov = p.manifest()["assets"]["assets/audio/bark.wav"]["provenance"];
    CHECK(prov["origin"] == "original");
    CHECK(prov["ai"] == false);
    CHECK(prov["seed"] == 3);

    // every preset makes a sound that is not silent
    for (const char* preset : {"growl", "meow", "screech", "whoosh", "explosion", "hit", "coin", "pickup", "jump",
                               "powerup", "laser", "blip", "click", "error", "splash", "footstep"}) {
        p.ok("assets.synth_sound", {{"path", std::string("assets/audio/p_") + preset + ".wav"}, {"preset", preset}});
        const std::string wav = read_all(p.file(std::string("assets/audio/p_") + preset + ".wav"));
        bool loud = false;
        for (std::size_t i = 44; i + 1 < wav.size(); i += 2) loud = loud || wav[i + 1] != 0 || wav[i] != 0;
        CHECK_MESSAGE(loud, preset);
    }

    CommandResult bad = p.call("assets.synth_sound", {{"path", "assets/audio/x.wav"}, {"preset", "barkk"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["hint"].get<std::string>().find("bark") != std::string::npos);
    CHECK_FALSE(p.call("assets.synth_sound", {{"path", "assets/audio/bark.wav"}, {"preset", "bark"}}).ok);  // exists
    CHECK_FALSE(p.call("assets.synth_sound", {{"path", "sounds/x.wav"}, {"preset", "bark"}}).ok);
    CHECK_FALSE(p.call("assets.synth_sound", {{"path", "assets/x.ogg"}, {"preset", "bark"}}).ok);
}

TEST_CASE("assets.synth_sound: every preset lands near -18 LUFS and passes validate's loudness check") {
    AssetsProject p;
    for (const char* preset : {"bark", "growl", "meow", "screech", "whoosh", "explosion", "hit", "coin", "pickup",
                               "jump", "powerup", "laser", "blip", "click", "error", "splash", "footstep"}) {
        for (int seed : {1, 7}) {
            const std::string path = std::string("assets/audio/l_") + preset + std::to_string(seed) + ".wav";
            p.ok("assets.synth_sound", {{"path", path}, {"preset", preset}, {"seed", seed}});
            const std::string wav = read_all(p.file(path));
            auto loudness = measure_loudness({reinterpret_cast<const std::uint8_t*>(wav.data()), wav.size()}, ".wav");
            REQUIRE_MESSAGE(loudness.ok(), preset);
            INFO(std::string(preset) << " seed " << seed << ": " << loudness->integratedLufs << " LUFS, peak "
                                     << loudness->peakDb << " dBFS");
            CHECK(loudness->integratedLufs == doctest::Approx(-18.0).epsilon(0.1));  // within about 1.8 LU
            CHECK(loudness->peakDb <= -0.99);  // the gain stops at the -1 dBFS peak (16-bit rounding)
        }
    }
    for (const ValidationIssue& issue : check_audio_loudness(p.dir)) {
        CHECK_MESSAGE(issue.message.find("Very loud") == std::string::npos, issue.file, ": ", issue.message);
        CHECK_MESSAGE(issue.message.find("Very quiet") == std::string::npos, issue.file, ": ", issue.message);
        CHECK_MESSAGE(issue.message.find("clipped") == std::string::npos, issue.file, ": ", issue.message);
    }
}

TEST_CASE("assets.import: an .ies lamp profile is checked and copied to assets/lights/, a broken one names its line") {
    AssetsProject p;
    const std::string good =
        "IESNA:LM-63-2002\n[LUMINAIRE] Test downlight\nTILT=NONE\n1 1000 1 5 1 1 2 0.1 0.1 0\n1 1 10\n"
        "0 22.5 45 67.5 90\n0\n1000 800 400 100 0\n";
    const std::string source = art(p, "downlight.ies", good);
    const Json r = p.ok("assets.import", {{"source", source}, {"license", "CC0"}, {"author", "Ana"}});
    CHECK(r["importer"] == "ies");
    CHECK(r["path"] == "assets/lights/downlight.ies");
    CHECK(p.exists("assets/lights/downlight.ies"));
    CHECK(r["details"]["verticalAngles"] == 5);
    CHECK(r["details"]["peakCandela"] == 1000);

    std::string bad = good;
    bad.replace(bad.find("1 1000 1 5 1"), 12, "1 lots 1 5 1");
    const std::string badSource = art(p, "broken.ies", bad);
    const CommandResult failed =
        p.call("assets.import", {{"source", badSource}, {"license", "CC0"}, {"author", "Ana"}});
    CHECK_FALSE(failed.ok);
    CHECK(failed.error.dump().find("broken.ies:") != std::string::npos);
    CHECK_FALSE(p.exists("assets/lights/broken.ies"));
}

// ---- import limits (fa/core/import_limits.h): the project's "importLimits" reach every importer ----------------------

namespace {

std::string error_text(const CommandResult& r) {
    return r.error["message"].get<std::string>() + " | " + r.error.value("hint", std::string());
}

bool names(const std::string& text, std::initializer_list<const char*> parts) {
    for (const char* part : parts)
        if (text.find(part) == std::string::npos) return false;
    return true;
}

void set_limits(AssetsProject& p, const std::string& json) {
    write_all(p.file("factoria.json"), "{\"name\": \"Limits\", \"importLimits\": " + json + "}");
}

}  // namespace

TEST_CASE("assets.import: a PNG over importLimits names the file, the limit and the setting; raising it imports") {
    AssetsProject p;
    Image img;
    img.width = 20;
    img.height = 20;
    img.rgba.assign(20 * 20 * 4, 200);
    const auto png = encode_png(img);
    const std::string source = art(p, "tiles.png", std::string(png.begin(), png.end()));
    set_limits(p, R"({"maxImagePixels": 100})");
    const CommandResult over = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(over.ok);
    CHECK_MESSAGE(
        names(error_text(over), {"tiles.png", "20 x 20 pixels", "maxImagePixels = 100", "importLimits.maxImagePixels"}),
        error_text(over));
    CHECK_FALSE(p.exists("assets/tiles.png"));
    set_limits(p, R"({"maxImagePixels": 400})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}})["importer"] == "copy");
}

TEST_CASE("importLimits of factoria.json reach the readers of the project's pictures, not only assets.import") {
    AssetsProject p;
    Image img;
    img.width = img.height = 20;
    img.rgba.assign(20 * 20 * 4, 255);
    std::filesystem::create_directories(p.file("assets"));
    write_png(p.file("assets/tiles.png"), img);
    set_limits(p, R"({"maxImagePixels": 100})");
    // The table is read from the project of the command: a 20 x 20 picture (400 pixels) is over it.
    for (const char* command : {"assets.check_art", "assets.preview_sheet"}) {
        const CommandResult over = p.call(command, {{"path", "assets/tiles.png"}});
        REQUIRE_FALSE(over.ok);
        CHECK_MESSAGE(names(error_text(over),
                            {"tiles.png", "20 x 20 pixels", "maxImagePixels = 100", "importLimits.maxImagePixels"}),
                      command, ": ", error_text(over));
    }
    const CommandResult sheet = p.call("assets.contact_sheet", {{"paths", Json::array({"assets/tiles.png"})}});
    REQUIRE_FALSE(sheet.ok);
    CHECK_MESSAGE(names(error_text(sheet), {"maxImagePixels = 100"}), error_text(sheet));
    // Raised, the same picture is read; the default table never refused it.
    set_limits(p, R"({"maxImagePixels": 400})");
    CHECK(p.call("assets.check_art", {{"path", "assets/tiles.png"}}).ok);
    std::filesystem::remove(p.file("factoria.json"));
    CHECK(p.call("assets.check_art", {{"path", "assets/tiles.png"}}).ok);
}

TEST_CASE("assets.import: a source file over maxFileBytes is refused before it is read") {
    AssetsProject p;
    const std::string source = art(p, "huge.ttf", std::string(2048, 'x'));
    set_limits(p, R"({"maxFileBytes": 1000})");
    const CommandResult over = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(over.ok);
    CHECK_MESSAGE(names(error_text(over), {"huge.ttf", "maxFileBytes = 1000", "importLimits.maxFileBytes"}),
                  error_text(over));
}

TEST_CASE(
    "assets.import: an invalid importLimits in factoria.json is an error with the pointer, not a silent default") {
    AssetsProject p;
    const std::string source = art(p, "a.ttf", "x");
    set_limits(p, R"({"maxLayer": 5})");
    const CommandResult bad = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(bad.ok);
    CHECK_MESSAGE(names(error_text(bad), {"#/importLimits/maxLayer", "maxLayers"}), error_text(bad));
}

TEST_CASE("assets.import: a glTF with more nodes or vertices than the limit is refused from its JSON") {
    AssetsProject p;
    const std::string text =
        R"({"asset":{"version":"2.0"},"nodes":[{},{},{}],"meshes":[{"primitives":[{"attributes":{"POSITION":0}}]}],)"
        R"("accessors":[{"count":5000,"componentType":5126,"type":"VEC3"}]})";
    const std::string source = art(p, "scene.gltf", text);
    set_limits(p, R"({"maxNodes": 2})");
    const CommandResult nodes = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(nodes.ok);
    CHECK_MESSAGE(names(error_text(nodes), {"scene.gltf", "3 nodes", "maxNodes = 2", "importLimits.maxNodes"}),
                  error_text(nodes));
    set_limits(p, R"({"maxVertices": 4000})");
    const CommandResult vertices = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(vertices.ok);
    CHECK_MESSAGE(names(error_text(vertices), {"scene.gltf", "5000 vertices", "maxVertices = 4000"}),
                  error_text(vertices));
    set_limits(p, R"({"maxVertices": 5000, "maxNodes": 3})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}})["importer"] == "gltf");
}

TEST_CASE("assets.import: an OBJ with more vertices than the limit is refused at the line that goes over") {
    AssetsProject p;
    const std::string source = art(p, "quad.obj", "v 0 0 0\nv 2 0 0\nv 2 2 0\nv 0 2 0\nf 1 2 3 4\n");
    set_limits(p, R"({"maxVertices": 3})");
    const CommandResult over = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(over.ok);
    CHECK_MESSAGE(names(error_text(over), {"quad.obj", "maxVertices = 3", "importLimits.maxVertices"}),
                  error_text(over));
    set_limits(p, R"({"maxVertices": 6})");  // 4 positions, 6 vertices once the two triangles have flat normals
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}})["importer"] == "obj");
}

TEST_CASE("assets.import: an Aseprite file over the layer, frame, cel and decompressed-size limits is refused before "
          "it allocates") {
    AssetsProject p;
    std::vector<Bytes> first = {layer("a"), layer("b"), cel_zlib(0, 0, 0, 8, 8, rgba_block(64, {1, 2, 3, 255}))};
    std::vector<Bytes> frames = {frame(100, first), frame(100, {cel_linked(0, 0)})};
    const std::string source = art(p, "hero.aseprite", aseprite(8, 8, 32, frames));
    set_limits(p, R"({"maxLayers": 1})");
    const CommandResult frameCount = p.call("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(frameCount.ok);
    CHECK_MESSAGE(
        names(error_text(frameCount), {"hero.aseprite", "2 frames", "maxLayers = 1", "importLimits.maxLayers"}),
        error_text(frameCount));
    const std::string oneFrame = art(p, "one.aseprite", aseprite(8, 8, 32, {frame(100, first)}));
    const CommandResult layers = p.call("assets.import", {{"source", oneFrame}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(layers.ok);
    CHECK_MESSAGE(names(error_text(layers), {"one.aseprite", "2 layers", "maxLayers = 1", "importLimits.maxLayers"}),
                  error_text(layers));
    set_limits(p, R"({"maxDecompressedBytes": 100})");  // the 8 x 8 cel inflates to 256 bytes
    const CommandResult cel = p.call("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(cel.ok);
    CHECK_MESSAGE(
        names(error_text(cel), {"hero.aseprite", "maxDecompressedBytes = 100", "importLimits.maxDecompressedBytes"}),
        error_text(cel));
    set_limits(p, R"({"maxImagePixels": 100})");  // the sheet of 2 frames of 8 x 8 is 128 pixels
    const CommandResult sheet = p.call("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(sheet.ok);
    CHECK_MESSAGE(names(error_text(sheet), {"2 frames of 8 x 8 pixels", "maxImagePixels = 100"}), error_text(sheet));
    set_limits(p, R"({"maxLayers": 2, "maxDecompressedBytes": 256, "maxImagePixels": 128})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}})["importer"] == "aseprite");
}

TEST_CASE("assets.import: the cels of one Aseprite file are bounded together by maxDecompressedBytes") {
    AssetsProject p;
    // Two frames, each with its own 8 x 8 cel: 256 bytes of RGBA8 each, 512 together.
    const std::string source =
        art(p, "pair.aseprite",
            aseprite(8, 8, 32,
                     {frame(100, {layer("a"), cel_zlib(0, 0, 0, 8, 8, rgba_block(64, {1, 2, 3, 255}))}),
                      frame(100, {cel_zlib(0, 0, 0, 8, 8, rgba_block(64, {4, 5, 6, 255}))})}));
    set_limits(p, R"({"maxDecompressedBytes": 400})");  // one cel (256) fits, the second one makes 512
    const CommandResult over = p.call("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(over.ok);
    CHECK_MESSAGE(
        names(error_text(over), {"pair.aseprite", "maxDecompressedBytes = 400", "importLimits.maxDecompressedBytes"}),
        error_text(over));
    set_limits(p, R"({"maxDecompressedBytes": 512})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}, {"flat", true}})["importer"] == "aseprite");
}

TEST_CASE(
    "assets.import: Aseprite cels count the bytes they are stored in, so an indexed file is not counted as RGBA") {
    AssetsProject p;
    // Two frames, each with its own 8 x 8 indexed cel: 64 bytes each, 128 together (512 if they were counted as RGBA).
    const std::vector<Rgba> pal = {{0, 0, 0, 255}, {200, 10, 10, 255}};
    const std::string source =
        art(p, "indexed-pair.aseprite",
            aseprite(8, 8, 8,
                     {frame(100, {palette(pal), layer("a"), cel_zlib(0, 0, 0, 8, 8, std::vector<std::uint8_t>(64, 1))}),
                      frame(100, {cel_zlib(0, 0, 0, 8, 8, std::vector<std::uint8_t>(64, 0))})}));
    set_limits(p, R"({"maxDecompressedBytes": 150})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}})["importer"] == "aseprite");
    set_limits(p, R"({"maxDecompressedBytes": 100})");  // 128 stored bytes together: over
    const CommandResult over = p.call("assets.import", {{"source", source}, {"license", "CC0"}, {"overwrite", true}});
    REQUIRE_FALSE(over.ok);
    CHECK_MESSAGE(names(error_text(over), {"maxDecompressedBytes = 100", "importLimits.maxDecompressedBytes"}),
                  error_text(over));
}

TEST_CASE("assets.import: an Aseprite cel with no pixels, or one that holds more than it says, is not a crash") {
    AssetsProject p;
    // A zlib cel of 0 x 0 pixels used to hand a null buffer to the inflater (found by the fuzz target `aseprite`).
    const std::string empty = art(p, "empty-cel.aseprite",
                                  aseprite(4, 4, 32,
                                           {frame(100, {layer("a"), cel_zlib(0, 0, 0, 0, 0, {}),
                                                        cel_zlib(0, 0, 0, 2, 2, rgba_block(4, {1, 2, 3, 255}))})}));
    CHECK(p.ok("assets.import", {{"source", empty}, {"license", "CC0"}, {"flat", true}})["importer"] == "aseprite");
    // A 2 x 2 cel (16 bytes) whose stream holds 256: refused as damaged, after at most 16 bytes of output.
    const std::string liar =
        art(p, "liar-cel.aseprite",
            aseprite(4, 4, 32, {frame(100, {layer("a"), cel_zlib(0, 0, 0, 2, 2, rgba_block(64, {1, 2, 3, 255}))})}));
    const CommandResult refused = p.call("assets.import", {{"source", liar}, {"license", "CC0"}, {"flat", true}});
    REQUIRE_FALSE(refused.ok);
    CHECK_MESSAGE(names(error_text(refused), {"liar-cel.aseprite", "compressed pixel data is damaged"}),
                  error_text(refused));
}

TEST_CASE(
    "assets.import: an OBJ's .mtl and textures are source files too (maxFileBytes), its face corners count against "
    "maxVertices") {
    AssetsProject p;
    const std::string obj = "mtllib quad.mtl\nv 0 0 0\nv 2 0 0\nv 2 2 0\nv 0 2 0\nvt 0 0\nvt 1 0\nvt 1 1\nvt 0 1\n"
                            "usemtl Red\nf 1/1 2/2 3/3 4/4\n";
    const std::string source = art(p, "quad.obj", obj);
    art(p, "quad.mtl", "newmtl Red\nKd 1 0 0\n# " + std::string(2000, 'x') + "\n");
    set_limits(p, R"({"maxFileBytes": 1000})");  // the OBJ (about 150 bytes) is under it, the .mtl (2 KB) is not
    const CommandResult mtl = p.call("assets.import", {{"source", source}, {"license", "CC0"}});
    REQUIRE_FALSE(mtl.ok);
    CHECK_MESSAGE(names(error_text(mtl), {"quad.mtl", "maxFileBytes = 1000", "importLimits.maxFileBytes"}),
                  error_text(mtl));
    set_limits(p, R"({"maxFileBytes": 100000})");
    CHECK(p.ok("assets.import", {{"source", source}, {"license", "CC0"}})["importer"] == "obj");

    // The same triangle three times, with a normal: 3 positions, 1 normal and 3 vertices, but 9 face corners. Each count
    // is on its own against maxVertices, so only the corners are over 5.
    const std::string repeated = art(
        p, "tri.obj", "v 0 0 0\nv 1 0 0\nv 0 1 0\nvn 0 0 1\nf 1//1 2//1 3//1\nf 1//1 2//1 3//1\nf 1//1 2//1 3//1\n");
    set_limits(p, R"({"maxVertices": 5})");
    const CommandResult corners = p.call("assets.import", {{"source", repeated}, {"license", "CC0"}});
    REQUIRE_FALSE(corners.ok);
    CHECK_MESSAGE(names(error_text(corners),
                        {"tri.obj", "line 6", "face corners", "maxVertices = 5", "importLimits.maxVertices"}),
                  error_text(corners));
    set_limits(p, R"({"maxVertices": 9})");
    CHECK(p.ok("assets.import", {{"source", repeated}, {"license", "CC0"}})["importer"] == "obj");
}

TEST_CASE("assets.import: a PNG that carries its source fills the provenance, the explicit arguments win") {
    AssetsProject p;
    std::vector<std::uint8_t> png = encode_png(make_image(4, 4, {10, 200, 30, 255}));
    const Json made = *parse_json(R"({"origin":"generated","ai":true,"author":"File Author","licenseId":"CC-BY-4.0",
                                       "prompt":"a green tile","caption":"a tile",
                                       "recipe":{"command":"assets.generate_texture","args":{"path":"assets/t.png"}}})",
                                  "test");
    REQUIRE(write_png_source(png, embedded_source_of(made)).ok());
    const std::string source = art(p, "tile.png", std::string(png.begin(), png.end()));

    // The caller says who and under which licence: the file's licence id and attribution do not mix with it.
    const Json r = p.ok("assets.import", {{"source", source}, {"author", "Ana"}, {"license", "CC0-1.0"}});
    const Json prov = p.manifest()["assets"]["assets/tile.png"]["provenance"];
    CHECK(prov["author"] == "Ana");  // the argument wins over the file's
    CHECK(prov["license"] == "CC0-1.0");
    CHECK_FALSE(prov.contains("licenseId"));  // the caller's licence replaces the file's as a whole
    CHECK_FALSE(prov.contains("attribution"));
    CHECK_FALSE(prov.contains("prompt"));  // not generated here: the file's generation fields are not copied
    CHECK(prov["caption"] == "a tile");
    CHECK(prov["origin"] == "imported");  // the file's claim of "generated" is shown, not believed
    CHECK(prov["ai"] == true);            // the content is AI made, which the file says
    CHECK(prov["date"] == assets::today());
    CHECK_FALSE(prov.contains("recipe"));  // assets.regenerate would run a recipe that is not this project's
    CHECK(r["provenance"] == prov);
    REQUIRE(r.contains("embeddedSource"));
    REQUIRE(r["embeddedSource"].size() == 1);
    CHECK(r["embeddedSource"][0]["path"] == "assets/tile.png");
    CHECK(has_text(r["embeddedSource"][0]["fields"], "caption"));
    CHECK_FALSE(has_text(r["embeddedSource"][0]["fields"], "author"));
    CHECK(r["embeddedSource"][0]["claimed"]["origin"] == "generated");
    CHECK(has_text(r["embeddedSource"][0]["claimed"]["notCopied"], "licenseId"));
    CHECK(has_text(r["embeddedSource"][0]["claimed"]["notCopied"], "prompt"));
    CHECK(r["embeddedSource"][0]["recipe"].get<std::string>().find("not recorded") != std::string::npos);
    CHECK(read_all(p.file("assets/tile.png")) == std::string(png.begin(), png.end()));  // the file keeps its source

    // No licence argument: the file's own claim is what is recorded (and is not verified)
    const Json r3 = p.ok("assets.import", {{"source", source}, {"path", "assets/tile2.png"}});
    const Json prov3 = p.manifest()["assets"]["assets/tile2.png"]["provenance"];
    CHECK(prov3["licenseId"] == "CC-BY-4.0");
    CHECK_FALSE(prov3.contains("attribution"));
    CHECK(prov3["origin"] == "imported");
    CHECK(has_text(r3["embeddedSource"][0]["fields"], "licenseId"));

    // a file with no source: the old defaults, and no `embeddedSource`
    const std::string plain = art(p, "plain.png", png_string(make_image(4, 4, {1, 2, 3, 255})));
    const Json r2 = p.ok("assets.import", {{"source", plain}, {"license", "CC0"}});
    CHECK_FALSE(r2.contains("embeddedSource"));
    CHECK(r2["provenance"]["origin"] == "imported");
}

TEST_CASE("assets.import: a file that claims to be original does not skip the missing-licence check") {
    AssetsProject p;
    std::vector<std::uint8_t> png = encode_png(make_image(4, 4, {10, 200, 30, 255}));
    REQUIRE(write_png_source(png, embedded_source_of(*parse_json(R"({"origin":"original","ai":false})", "test"))).ok());
    const std::string source = art(p, "mine.png", std::string(png.begin(), png.end()));
    const Json r = p.ok("assets.import", {{"source", source}});
    const Json prov = p.manifest()["assets"]["assets/mine.png"]["provenance"];
    CHECK(prov["origin"] == "imported");  // so credits.cpp still asks for a licence
    CHECK_FALSE(prov.contains("license"));
    CHECK(r["embeddedSource"][0]["claimed"]["origin"] == "original");
}

TEST_CASE("assets.import: a source that cannot be read gives a warning and the file still imports") {
    AssetsProject p;
    std::vector<std::uint8_t> png = encode_png(make_image(4, 4, {10, 200, 30, 255}));
    REQUIRE(png_text_set(png, kPngSourceKey, "{nope").ok());
    const std::string source = art(p, "broken.png", std::string(png.begin(), png.end()));

    const Json r = p.ok("assets.import", {{"source", source}, {"license", "CC0"}});
    CHECK(p.exists("assets/broken.png"));
    CHECK(has_warning(r, "embedded source that cannot be read"));
    CHECK(has_warning(r, "assets.set_provenance"));
    CHECK_FALSE(r.contains("embeddedSource"));
    const Json prov = p.manifest()["assets"]["assets/broken.png"]["provenance"];
    CHECK(prov["origin"] == "imported");
    CHECK(prov["license"] == "CC0");
}

// ---- MagicaVoxel (.vox) -----------------------------------------------------------------------------------

namespace {

using VDict = std::vector<std::pair<std::string, std::string>>;

Bytes vchunk(const char* id, const Bytes& content = {}, const Bytes& children = {}) {
    Bytes b;
    b.v.insert(b.v.end(), id, id + 4);
    b.u32(unsigned(content.v.size())).u32(unsigned(children.v.size())).add(content).add(children);
    return b;
}

Bytes vstr(const std::string& s) {
    Bytes b;
    b.u32(unsigned(s.size()));
    b.v.insert(b.v.end(), s.begin(), s.end());
    return b;
}

Bytes vdict(const VDict& d) {
    Bytes b;
    b.u32(unsigned(d.size()));
    for (const auto& [k, v] : d) b.add(vstr(k)).add(vstr(v));
    return b;
}

// A model of the given size with voxels {x, y, z, colour index}.
Bytes vmodel(int sx, int sy, int sz, const std::vector<std::array<int, 4>>& voxels) {
    Bytes xyzi;
    xyzi.u32(unsigned(voxels.size()));
    for (const auto& v : voxels) xyzi.u8(unsigned(v[0])).u8(unsigned(v[1])).u8(unsigned(v[2])).u8(unsigned(v[3]));
    return vchunk("SIZE", Bytes().u32(unsigned(sx)).u32(unsigned(sy)).u32(unsigned(sz))).add(vchunk("XYZI", xyzi));
}

Bytes vtrn(unsigned id, unsigned child, int layer, const std::vector<VDict>& frames) {
    Bytes b;
    b.u32(id).add(vdict({})).u32(child).u32(0xffffffffu).u32(unsigned(layer)).u32(unsigned(frames.size()));
    for (const VDict& f : frames) b.add(vdict(f));
    return vchunk("nTRN", b);
}

Bytes vgrp(unsigned id, const std::vector<unsigned>& kids) {
    Bytes b;
    b.u32(id).add(vdict({})).u32(unsigned(kids.size()));
    for (unsigned k : kids) b.u32(k);
    return vchunk("nGRP", b);
}

Bytes vshp(unsigned id, const std::vector<unsigned>& models) {
    Bytes b;
    b.u32(id).add(vdict({})).u32(unsigned(models.size()));
    for (unsigned m : models) b.u32(m).add(vdict({}));
    return vchunk("nSHP", b);
}

std::vector<std::uint8_t> vox_file(unsigned version, const Bytes& body) {
    Bytes b;
    b.v.insert(b.v.end(), {'V', 'O', 'X', ' '});
    b.u32(version).add(vchunk("MAIN", {}, body));
    return b.v;
}

assets_detail::ImportRequest vox_request(ImportLimits limits = {}) {
    assets_detail::ImportRequest r;
    r.source = "hero.vox";
    r.dest = "assets/hero.voxel.json";
    r.limits = limits;
    return r;
}

// Imports the bytes and reads the document back (the importer's output must parse).
VoxelDoc vox_doc(const std::vector<std::uint8_t>& bytes, Json* details = nullptr,
                 std::vector<std::string>* warnings = nullptr) {
    auto out = assets_detail::import_vox_bytes(bytes, vox_request());
    INFO((out.ok() ? std::string() : out.error().message));
    REQUIRE(out.ok());
    REQUIRE(out->files.size() == 1);
    CHECK(out->files[0].path == "assets/hero.voxel.json");
    if (details) *details = out->details;
    if (warnings) *warnings = out->warnings;
    auto json = parse_json(std::string(out->files[0].bytes.begin(), out->files[0].bytes.end()), "hero.voxel.json");
    REQUIRE(json.ok());
    auto doc = parse_voxel_doc(*json, "hero.voxel.json");
    INFO((doc.ok() ? std::string() : doc.error().message));
    REQUIRE(doc.ok());
    return *doc;
}

std::string vox_error(const std::vector<std::uint8_t>& bytes, ImportLimits limits = {}) {
    auto out = assets_detail::import_vox_bytes(bytes, vox_request(limits));
    REQUIRE_FALSE(out.ok());
    CHECK_FALSE(out.error().hint.empty());
    return out.error().message;
}

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

// A 3 x 2 x 3 model (x, y, z in MagicaVoxel's Z-up axes), an L with a different colour in each cell.
const std::vector<std::array<int, 4>> kLShape = {{0, 0, 0, 1}, {1, 0, 0, 2}, {2, 0, 0, 3}, {0, 1, 0, 4}, {0, 0, 2, 5}};

}  // namespace

TEST_CASE("vox: one model, the axes become Y up without a mirror, and the default palette is MagicaVoxel's") {
    Json details;
    const VoxelDoc doc = vox_doc(vox_file(150, vmodel(3, 2, 3, kLShape)), &details);
    // MagicaVoxel (x, y, z) -> engine cell (x, z, maxY - y): a 3 x 3 x 2 grid.
    CHECK(doc.size == VoxelCoord{3, 3, 2});
    REQUIRE(doc.grids.size() == 1);
    const VoxelGrid& g = doc.grid(0, 0);
    CHECK(g.filled() == 5);
    CHECK(g.get(0, 0, 1) == 1);
    CHECK(g.get(1, 0, 1) == 2);
    CHECK(g.get(2, 0, 1) == 3);
    CHECK(g.get(0, 0, 0) == 4);  // MagicaVoxel +Y (away from the viewer) is the engine's -Z
    CHECK(g.get(0, 2, 1) == 5);  // MagicaVoxel +Z (up) is the engine's +Y
    CHECK(doc.pivot.x == 0.0f);
    CHECK(doc.pivot.y == 0.0f);
    CHECK(doc.pivot.z == 2.0f);
    // The default palette: colour index 1 is white, 2 is ffffcc, the last one (255) is 111111.
    CHECK(doc.palette[1] == VoxelColor{255, 255, 255, 255});
    CHECK(doc.palette[2] == VoxelColor{255, 255, 204, 255});
    CHECK(doc.palette[255] == VoxelColor{0x11, 0x11, 0x11, 255});
    CHECK(details["palette"] == "default");
    CHECK(doc.layers.size() == 1);
    CHECK(doc.frames.size() == 1);
}

TEST_CASE("vox: the RGBA chunk is the palette, entry i for colour index i + 1") {
    Bytes rgba;
    for (int i = 0; i < 256; ++i) rgba.u8(unsigned(i)).u8(unsigned(255 - i)).u8(7).u8(i == 1 ? 128u : 255u);
    Json details;
    const VoxelDoc doc =
        vox_doc(vox_file(150, vmodel(2, 2, 2, {{0, 0, 0, 1}, {1, 0, 0, 2}}).add(vchunk("RGBA", rgba))), &details);
    CHECK(doc.palette[1] == VoxelColor{0, 255, 7, 255});
    CHECK(doc.palette[2] == VoxelColor{1, 254, 7, 128});
    CHECK(doc.palette[255] == VoxelColor{254, 1, 7, 255});
    CHECK(details["palette"] == "file");
}

TEST_CASE("vox: MATL becomes the metal, rough and emit of the palette entry") {
    Bytes body = vmodel(1, 1, 1, {{0, 0, 0, 2}});
    body.add(vchunk("MATL", Bytes().u32(2).add(vdict({{"_type", "_metal"}, {"_metal", "0.75"}, {"_rough", "0.25"}}))));
    body.add(vchunk("MATL", Bytes().u32(3).add(vdict({{"_type", "_emit"}, {"_emit", "0.5"}, {"_flux", "2"}}))));
    const VoxelDoc doc = vox_doc(vox_file(200, body));
    CHECK(doc.materials[2].metalness == doctest::Approx(0.75));
    CHECK(doc.materials[2].roughness == doctest::Approx(0.25));
    CHECK(doc.materials[3].emissive == doctest::Approx(0.5));
    CHECK(doc.materials[1] == VoxelMaterial{});
}

TEST_CASE("vox: models are placed by their transforms, on their own layers, hidden layers stay hidden") {
    Bytes body = vmodel(2, 2, 2, {{0, 0, 0, 1}}).add(vmodel(2, 2, 2, {{1, 1, 1, 2}}));
    body.add(vtrn(0, 1, -1, {{}}));
    body.add(vgrp(1, {2, 4}));
    body.add(vtrn(2, 3, 0, {{{"_t", "0 0 0"}}}));
    body.add(vshp(3, {0}));
    body.add(vtrn(4, 5, 1, {{{"_t", "4 0 0"}}}));
    body.add(vshp(5, {1}));
    body.add(vchunk("LAYR", Bytes().u32(0).add(vdict({{"_name", "base"}})).u32(0xffffffffu)));
    body.add(vchunk("LAYR", Bytes().u32(1).add(vdict({{"_name", "top"}, {"_hidden", "1"}})).u32(0xffffffffu)));
    std::vector<std::string> warnings;
    const VoxelDoc doc = vox_doc(vox_file(200, body), nullptr, &warnings);
    // Model 0's voxel (0,0,0) sits at (-1,-1,-1), model 1's (1,1,1) at (0,0,0) + (4,0,0); the bounds are x -1..4, y and z -1..0.
    CHECK(doc.size == VoxelCoord{6, 2, 2});
    REQUIRE(doc.layers.size() == 2);
    CHECK(doc.layers[0].name == "base");
    CHECK(doc.layers[0].visible);
    CHECK(doc.layers[1].name == "top");
    CHECK_FALSE(doc.layers[1].visible);
    CHECK(doc.grid(0, 0).filled() == 1);
    CHECK(doc.grid(0, 0).get(0, 0, 1) == 1);
    CHECK(doc.grid(0, 1).filled() == 1);
    CHECK(doc.grid(0, 1).get(5, 1, 0) == 2);
    CHECK(doc.pivot.x == 1.0f);
    CHECK_FALSE(warnings.empty());  // the hidden layer is named
}

TEST_CASE("vox: a rotation of the node turns the model and a keyframe makes a frame") {
    // _r = 33: row 0 takes the y column, row 1 the x column negated, row 2 the z column: (x, y, z) -> (y, -x, z).
    Bytes body = vmodel(3, 1, 1, {{0, 0, 0, 1}, {2, 0, 0, 2}});
    body.add(vtrn(0, 1, 0, {{{"_r", "33"}}}));
    body.add(vshp(1, {0}));
    const VoxelDoc turned = vox_doc(vox_file(200, body));
    CHECK(turned.size == VoxelCoord{1, 1, 3});
    CHECK(turned.grid(0, 0).get(0, 0, 0) == 1);
    CHECK(turned.grid(0, 0).get(0, 0, 2) == 2);

    Bytes anim = vmodel(2, 2, 2, {{0, 0, 0, 1}});
    anim.add(vtrn(0, 1, 0, {{{"_t", "0 0 0"}}, {{"_t", "2 0 0"}, {"_f", "5"}}}));
    anim.add(vshp(1, {0}));
    std::vector<std::string> warnings;
    const VoxelDoc moving = vox_doc(vox_file(200, anim), nullptr, &warnings);
    REQUIRE(moving.frames.size() == 2);
    CHECK(moving.size == VoxelCoord{4, 2, 2});
    CHECK(moving.grid(0, 0).get(0, 0, 1) == 1);
    CHECK(moving.grid(1, 0).get(2, 0, 1) == 1);
    CHECK_FALSE(warnings.empty());
}

// A model of the given size with some voxels, as a node 0 (turned by `r`) over a shape; the cells come out of the document.
VoxelDoc turned_vox(int sx, int sy, int sz, const std::vector<std::array<int, 4>>& voxels, const char* r) {
    Bytes body = vmodel(sx, sy, sz, voxels);
    body.add(vtrn(0, 1, 0, {{{"_r", r}}}));
    body.add(vshp(1, {0}));
    return vox_doc(vox_file(200, body));
}

TEST_CASE("vox: the _r byte is the matrix's rows; a model turns about its centre (cells worked out by hand)") {
    // The format text's own example, R = [0 1 0; 0 0 -1; -1 0 0], is the byte (1 << 0) | (2 << 2) | (1 << 5) | (1 << 6) = 105.
    // A vector is the column R * v: (x, y, z) -> (y, -z, -x). The model is 3 x 2 x 4, so the turned one is 2 wide in x (it took
    // y), 4 in y (z) and 3 in z (x). With v = 2p - (size - 1) and the turned size n, a cell is (w + n - 1) / 2 - floor(n / 2):
    //   A (0,0,0): v (-2,-1,-3), w (-1, 3, 2)  -> (-1, 1, 1)    B (2,0,0): v (2,-1,-3), w (-1, 3, -2) -> (-1, 1, -1)
    //   C (0,1,0): v (-2,1,-3),  w (1, 3, 2)   -> (0, 1, 1)     D (0,0,3): v (-2,-1,3), w (-1, -3, 2) -> (-1, -2, 1)
    // The bounds are x -1..0, y -2..1, z -1..1, and an engine cell is (x - minX, z - minZ, maxY - y).
    // With the transpose, (x, y, z) -> (-z, x, -y), the cells would be elsewhere.
    const VoxelDoc doc = turned_vox(3, 2, 4, {{0, 0, 0, 1}, {2, 0, 0, 2}, {0, 1, 0, 3}, {0, 0, 3, 4}}, "105");
    CHECK(doc.size == VoxelCoord{2, 3, 4});
    const VoxelGrid& g = doc.grid(0, 0);
    CHECK(g.filled() == 4);
    CHECK(g.get(0, 2, 0) == 1);
    CHECK(g.get(0, 0, 0) == 2);
    CHECK(g.get(1, 2, 0) == 3);
    CHECK(g.get(0, 2, 3) == 4);
    CHECK(doc.pivot.x == 1.0f);
    CHECK(doc.pivot.y == 1.0f);
    CHECK(doc.pivot.z == 2.0f);
}

TEST_CASE("vox: an odd model turned in place stays on its centre cell, for a mirror and for a quarter turn") {
    // Mirror of x (the byte 4 * 1 | 16 = 20) of a model 3 wide: its cells -1, 0, 1 about `_t` swap their places and stay at
    // -1..1 (the cell floor(3 / 2) = 1 of the model is its centre): v = -2, 0, 2 -> w = 2, 0, -2 -> cells 1, 0, -1.
    const VoxelDoc mirrored = turned_vox(3, 1, 1, {{0, 0, 0, 1}, {1, 0, 0, 3}, {2, 0, 0, 2}}, "20");
    CHECK(mirrored.size == VoxelCoord{3, 1, 1});
    CHECK(mirrored.grid(0, 0).filled() == 3);
    CHECK(mirrored.grid(0, 0).get(2, 0, 0) == 1);
    CHECK(mirrored.grid(0, 0).get(1, 0, 0) == 3);
    CHECK(mirrored.grid(0, 0).get(0, 0, 0) == 2);
    CHECK(mirrored.pivot.x == 1.0f);  // the origin of the file is the middle cell
    // A model 3 x 3 x 3 turned by 105 (v = 2p - 2 = 2 (p - 1), w = R v): M * (p - 1), cells -1..1 on every axis; its centre voxel
    // (1,1,1) stays at the origin, the others: A (0,0,0): m (-1,-1,-1) -> (-1, 1, 1);  B (2,1,1): m (1,0,0) -> (0, 0, -1);
    // C (0,2,1): m (-1,1,0) -> (1, 0, 1). An engine cell is (x + 1, z + 1, 1 - y).
    const VoxelDoc quarter = turned_vox(3, 3, 3, {{1, 1, 1, 9}, {0, 0, 0, 1}, {2, 1, 1, 2}, {0, 2, 1, 3}}, "105");
    CHECK(quarter.size == VoxelCoord{3, 3, 3});
    const VoxelGrid& g = quarter.grid(0, 0);
    CHECK(g.filled() == 4);
    CHECK(g.get(1, 1, 1) == 9);
    CHECK(g.get(0, 2, 0) == 1);
    CHECK(g.get(1, 0, 1) == 2);
    CHECK(g.get(2, 2, 1) == 3);
    CHECK(quarter.pivot.x == 1.0f);
    CHECK(quarter.pivot.y == 1.0f);
    CHECK(quarter.pivot.z == 2.0f);
}

TEST_CASE("vox: an even model turned about its centre is a bijection onto the cells it covers") {
    // A half turn about z (the byte 4 | 16 | 32 = 52) of a model 2 wide: v = -1, 1 -> w = 1, -1 -> cells (w - 1) / 2 = 0, -1,
    // so the two columns swap places inside the same two cells, x -1..0.
    const VoxelDoc half = turned_vox(2, 1, 1, {{0, 0, 0, 1}, {1, 0, 0, 2}}, "52");
    CHECK(half.size == VoxelCoord{2, 1, 1});
    CHECK(half.grid(0, 0).filled() == 2);
    CHECK(half.grid(0, 0).get(1, 0, 0) == 1);
    CHECK(half.grid(0, 0).get(0, 0, 0) == 2);
    // A block that is full keeps every voxel under every kind of turn: the 105 above, a mirror, a half turn, for even, odd and
    // mixed sizes (the turned block is as big as the block, its sides permuted).
    struct Block {
        int sx, sy, sz;
        const char* r;
        VoxelCoord size;  // engine: (width, height, depth) = (x span, z span, y span) of the turned block
    };
    for (const Block& b :
         {Block{4, 2, 6, "105", {2, 4, 6}}, Block{2, 2, 2, "20", {2, 2, 2}}, Block{3, 2, 4, "105", {2, 3, 4}},
          Block{4, 3, 2, "52", {4, 2, 3}}, Block{3, 3, 3, "105", {3, 3, 3}}}) {
        std::vector<std::array<int, 4>> all;
        for (int z = 0; z < b.sz; ++z)
            for (int y = 0; y < b.sy; ++y)
                for (int x = 0; x < b.sx; ++x) all.push_back({x, y, z, 1 + (x + 3 * y + 7 * z) % 200});
        const VoxelDoc doc = turned_vox(b.sx, b.sy, b.sz, all, b.r);
        CHECK(doc.size == b.size);
        CHECK(doc.grid(0, 0).filled() == b.sx * b.sy * b.sz);
    }
}

TEST_CASE("vox: the IMAP chunk keeps every colour and warns about the voxel it has no slot for") {
    Bytes rgba;
    for (int i = 0; i < 256; ++i) rgba.u8(unsigned(10 + i % 200)).u8(unsigned(i)).u8(0).u8(255);
    Bytes swap;  // the identity (display slot i shows colour i + 1) with the first two slots swapped
    for (int i = 0; i < 256; ++i) swap.u8(i == 0 ? 2u : i == 1 ? 1u : unsigned((i + 1) & 255));
    Bytes body = vmodel(2, 1, 1, {{0, 0, 0, 1}, {1, 0, 0, 2}}).add(vchunk("RGBA", rgba)).add(vchunk("IMAP", swap));
    const VoxelDoc doc = vox_doc(vox_file(150, body));
    // File colour 1 is shown as slot 2 and colour 2 as slot 1, and each keeps its RGBA entry.
    CHECK(doc.grid(0, 0).get(0, 0, 0) == 2);
    CHECK(doc.grid(0, 0).get(1, 0, 0) == 1);
    CHECK(doc.palette[2] == VoxelColor{10, 0, 0, 255});
    CHECK(doc.palette[1] == VoxelColor{11, 1, 0, 255});
    CHECK(doc.palette[3] == VoxelColor{12, 2, 0, 255});
    // Colour 5 shown in the 256th slot has no place in a palette of 255: its voxel is left out, and the result says so.
    Bytes last;
    for (int i = 0; i < 256; ++i) last.u8(i == 4 ? 0u : i == 255 ? 5u : unsigned((i + 1) & 255));
    std::vector<std::string> warnings;
    const VoxelDoc dropped = vox_doc(
        vox_file(150, vmodel(2, 1, 1, {{0, 0, 0, 1}, {1, 0, 0, 5}}).add(vchunk("IMAP", last))), nullptr, &warnings);
    CHECK(dropped.grid(0, 0).filled() == 1);
    REQUIRE(warnings.size() == 1);
    CHECK(contains(warnings[0], "IMAP"));
    CHECK(contains(warnings[0], "1 voxel "));
}

TEST_CASE("vox: a node count and a voxel count are budgets of the whole file, over all the frames") {
    // One group of 3000 children that all are the same shape, under a node with 256 keyframes: 3002 nodes a frame, which the
    // limit of 200000 allows, but 768000 in the 256 frames, which it does not (and which would be 768000 placements in memory).
    Bytes body = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    std::vector<VDict> keys;
    for (int i = 0; i < 256; ++i) keys.push_back({{"_f", std::to_string(i)}});
    body.add(vtrn(0, 1, 0, keys));
    body.add(vgrp(1, std::vector<unsigned>(3000, 2)));
    body.add(vshp(2, {0}));
    const std::string many = vox_error(vox_file(200, body));
    CHECK(contains(many, "maxNodes"));
    // 1100 copies of a model of 262144 voxels (64 x 64 x 64): more than the 2^28 voxels of work the importer takes.
    std::vector<std::array<int, 4>> all;
    for (int z = 0; z < 64; ++z)
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x) all.push_back({x, y, z, 1});
    Bytes big = vmodel(64, 64, 64, all);
    big.add(vtrn(0, 1, 0, {{}}));
    big.add(vgrp(1, std::vector<unsigned>(1100, 2)));
    big.add(vshp(2, {0}));
    const std::string voxels = vox_error(vox_file(200, big));
    CHECK(contains(voxels, "voxels in all"));
}

TEST_CASE(
    "vox: a rotation with text after the number, a layer id at the end of the range and names that are not UTF-8") {
    Bytes bad = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    bad.add(vtrn(0, 1, 0, {{{"_r", "4abc"}}})).add(vshp(1, {0}));
    CHECK(contains(vox_error(vox_file(200, bad)), "rotation"));
    // A keyframe number that is not a whole number up to 2^32 - 1 is refused the same way on every platform.
    for (const char* frame : {"4294967296", "-1", "3x", ""}) {
        Bytes keys = vmodel(1, 1, 1, {{0, 0, 0, 1}});
        keys.add(vtrn(0, 1, 0, {{{"_f", frame}}})).add(vshp(1, {0}));
        CHECK(contains(vox_error(vox_file(200, keys)), "keyframe"));
    }

    Bytes high = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    high.add(vtrn(0, 1, 0x7fffffff, {{}})).add(vshp(1, {0}));
    const VoxelDoc big = vox_doc(vox_file(200, high));
    REQUIRE(big.layers.size() == 1);
    CHECK(big.layers[0].name == "Layer 2147483648");

    // Two names that differ only in bytes that are not UTF-8 are the same text once they are valid: the second gets a suffix.
    Bytes names = vmodel(1, 1, 1, {{0, 0, 0, 1}}).add(vmodel(1, 1, 1, {{0, 0, 0, 2}}));
    names.add(vtrn(0, 1, -1, {{}})).add(vgrp(1, {2, 4}));
    names.add(vtrn(2, 3, 0, {{}})).add(vshp(3, {0}));
    names.add(vtrn(4, 5, 1, {{{"_t", "2 0 0"}}})).add(vshp(5, {1}));
    names.add(vchunk("LAYR", Bytes().u32(0).add(vdict({{"_name", "a\xff"}})).u32(0xffffffffu)));
    names.add(vchunk("LAYR", Bytes().u32(1).add(vdict({{"_name", "a\xfe"}})).u32(0xffffffffu)));
    const VoxelDoc doc = vox_doc(vox_file(200, names));  // parse_voxel_doc refuses two layers of the same name
    REQUIRE(doc.layers.size() == 2);
    CHECK(doc.layers[0].name == "a\xEF\xBF\xBD");
    CHECK(doc.layers[1].name == "a\xEF\xBF\xBD (2)");
}

TEST_CASE("vox: the importer is registered, writes <name>.voxel.json with provenance, and reads back") {
    AssetsProject p;
    const std::vector<std::uint8_t> bytes = vox_file(150, vmodel(3, 2, 3, kLShape));
    const Json r = p.ok("assets.import", {{"source", art(p, "hero.vox", std::string(bytes.begin(), bytes.end()))}});
    CHECK(r["importer"] == "vox");
    CHECK(r["path"] == "assets/hero.voxel.json");
    REQUIRE(p.exists("assets/hero.voxel.json"));
    auto doc = load_voxel_doc((p.file("assets/hero.voxel.json")).string());
    REQUIRE(doc.ok());
    CHECK((*doc)->grid(0, 0).filled() == 5);
    CHECK(p.manifest()["assets"]["assets/hero.voxel.json"]["provenance"]["origin"] == "imported");
    CommandResult wrong = p.call("assets.import", {{"source", art(p, "b.vox", std::string(bytes.begin(), bytes.end()))},
                                                   {"path", "assets/b.png"}});
    REQUIRE_FALSE(wrong.ok);
    CHECK(contains(wrong.error["message"].get<std::string>(), ".voxel.json"));
}

TEST_CASE("vox: damaged files are refused with the chunk and the byte, never imported wrong") {
    const std::vector<std::uint8_t> good = vox_file(150, vmodel(3, 2, 3, kLShape));
    // Not a .vox file, an unknown version, a header with nothing after it.
    CHECK(contains(vox_error({'P', 'N', 'G', ' ', 0, 0, 0, 0}), "not a MagicaVoxel"));
    CHECK(contains(vox_error(vox_file(99, vmodel(1, 1, 1, {{0, 0, 0, 1}}))), "version is 99"));
    CHECK(contains(vox_error({'V', 'O', 'X', ' ', 150, 0, 0, 0}), "ends"));
    // Cut short: the MAIN chunk says more bytes follow than the file has.
    const std::string cut = vox_error(std::vector<std::uint8_t>(good.begin(), good.end() - 9));
    CHECK(contains(cut, "MAIN"));
    CHECK(contains(cut, "cut short"));
    // A chunk whose size runs past the end of its parent: the XYZI of the model (its size field is 4 bytes at +4).
    std::vector<std::uint8_t> big = good;
    for (std::size_t i = 20; i + 8 < big.size(); ++i)
        if (big[i] == 'X' && big[i + 1] == 'Y' && big[i + 2] == 'Z' && big[i + 3] == 'I') {
            big[i + 4] = 0xff;
            big[i + 5] = 0xff;
            big[i + 6] = 0xff;
            big[i + 7] = 0x7f;
        }
    const std::string past = vox_error(big);
    CHECK(contains(past, "XYZI chunk at byte"));
    CHECK(contains(past, "claims"));
    // More voxels than the model has cells, and more voxels than the import limit allows.
    Bytes tooMany = vchunk("SIZE", Bytes().u32(1).u32(1).u32(1));
    tooMany.add(vchunk("XYZI", Bytes().u32(2).u8(0).u8(0).u8(0).u8(1).u8(0).u8(0).u8(0).u8(1)));
    CHECK(contains(vox_error(vox_file(150, tooMany)), "more than the 1 cells"));
    ImportLimits tight;
    tight.maxDecompressedBytes = 16;
    const std::string limit = vox_error(good, tight);
    CHECK(contains(limit, "maxDecompressedBytes"));
    CHECK(contains(limit, "5 voxels"));
    ImportLimits fewNodes;
    fewNodes.maxNodes = 2;
    Bytes graph = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    graph.add(vtrn(0, 1, 0, {{}})).add(vgrp(1, {2})).add(vtrn(2, 3, 0, {{}})).add(vshp(3, {0}));
    CHECK(contains(vox_error(vox_file(200, graph), fewNodes), "maxNodes"));
    // A node that is its own ancestor, a missing node, a missing model, a rotation that is not one of the 48.
    Bytes loop = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    loop.add(vtrn(0, 1, 0, {{}})).add(vgrp(1, {0}));
    const std::string looped = vox_error(vox_file(200, loop));
    CHECK(contains(looped, "loops"));
    CHECK(contains(looped, "node 0"));
    Bytes missing = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    missing.add(vtrn(0, 7, 0, {{}}));
    CHECK(contains(vox_error(vox_file(200, missing)), "node 7"));
    Bytes noModel = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    noModel.add(vtrn(0, 1, 0, {{}})).add(vshp(1, {4}));
    CHECK(contains(vox_error(vox_file(200, noModel)), "uses model 4"));
    Bytes badRotation = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    badRotation.add(vtrn(0, 1, 0, {{{"_r", "5"}}})).add(vshp(1, {0}));
    const std::string rot = vox_error(vox_file(200, badRotation));
    CHECK(contains(rot, "node 0"));
    CHECK(contains(rot, "rotation"));
    // Models too far apart for one document, a palette chunk of the wrong size.
    Bytes far = vmodel(1, 1, 1, {{0, 0, 0, 1}});
    far.add(vtrn(0, 1, 0, {{}})).add(vgrp(1, {2, 4})).add(vtrn(2, 3, 0, {{}})).add(vshp(3, {0}));
    far.add(vtrn(4, 5, 0, {{{"_t", "5000 0 0"}}})).add(vshp(5, {0}));
    CHECK(contains(vox_error(vox_file(200, far)), "span"));
    CHECK(contains(vox_error(vox_file(150, vmodel(1, 1, 1, {{0, 0, 0, 1}}).add(vchunk("RGBA", Bytes().zeros(8))))),
                   "RGBA chunk"));
}
