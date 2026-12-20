// M107-P0: the voxel grid, the voxel document (parse, write, RLE chunks, flatten, cache, schema) and the two components that
// use it (SpriteStack, VoxelVolume), which are only declared and reflected here.
#include <doctest.h>

#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/json_schema.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_grid.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

// A document of `size` with some cells in every chunk, from a fixed generator (no rand()).
VoxelDoc sample_doc(VoxelCoord size, int layers = 1, int frames = 1) {
    VoxelDoc doc = *make_voxel_doc(size);
    doc.layers.clear();
    for (int l = 0; l < layers; ++l) doc.layers.push_back(VoxelLayer{"layer" + std::to_string(l), l != 1});
    doc.frames.assign(std::size_t(frames), VoxelFrame{});
    doc.frames.back().duration = 0.25f;
    doc.grids.assign(std::size_t(frames) * std::size_t(layers), VoxelGrid(size.x, size.y, size.z));
    std::uint32_t s = 12345;
    for (VoxelGrid& g : doc.grids)
        for (std::size_t i = 0; i < g.cells.size(); ++i) {
            s = s * 1664525u + 1013904223u;
            const std::uint32_t r = (s >> 16) & 0xffu;
            g.cells[i] = r < 200 ? 0 : std::uint8_t(1 + r % 5);  // mostly empty, short runs
        }
    doc.voxelSize = 0.125f;
    doc.pivot = Vec3{1.5f, 0, 2};
    doc.palette[1] = VoxelColor{255, 0, 0, 255};
    doc.palette[2] = VoxelColor{0, 128, 255, 128};
    doc.palette[5] = VoxelColor{1, 2, 3, 255};
    doc.materials[2].emissive = 0.5f;
    doc.materials[5].roughness = 0.25f;
    doc.materials[5].metalness = 1.0f;
    return doc;
}

std::string parse_error(const Json& json) {
    auto r = parse_voxel_doc(json, "t.voxel.json");
    REQUIRE_FALSE(r.ok());
    return r.error().message + " | " + r.error().hint;
}

Json minimal() { return Json::parse(R"({"format": "factoria.voxel/1", "size": [4, 4, 4]})"); }

struct TempDir {
    std::filesystem::path dir;
    explicit TempDir(const char* prefix) : dir(fs::make_temp_dir(prefix).value()) {}
    ~TempDir() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
        clear_voxel_doc_cache();
    }
    TempDir(const TempDir&) = delete;
    TempDir& operator=(const TempDir&) = delete;
    std::string file(const char* name) const { return (dir / name).generic_string(); }
};

const FieldInfo* field_of(const char* type, const std::string& name) {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find(type);
    if (!t) return nullptr;
    for (const FieldInfo& f : t->fields)
        if (f.name == name) return &f;
    return nullptr;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------- grid --
TEST_CASE("voxel grid: cells are in ORDER x + sx * (z + sz * y), outside reads 0 and set says whether it changed") {
    VoxelGrid g(3, 2, 4);
    REQUIRE(g.cells.size() == 24);
    CHECK(g.index(0, 0, 0) == 0);
    CHECK(g.index(2, 0, 0) == 2);
    CHECK(g.index(0, 0, 1) == 3);   // z steps over a row of sx cells
    CHECK(g.index(0, 1, 0) == 12);  // y steps over a slice of sx * sz cells
    CHECK(g.index(2, 1, 3) == 23);
    CHECK(g.set(2, 1, 3, 7));
    CHECK(g.cells[23] == 7);
    CHECK_FALSE(g.set(2, 1, 3, 7));  // the same value changes nothing
    CHECK_FALSE(g.set(3, 0, 0, 1));  // outside is ignored
    CHECK_FALSE(g.set(-1, 0, 0, 1));
    CHECK(g.get(2, 1, 3) == 7);
    CHECK(g.get(-1, 0, 0) == 0);
    CHECK(g.get(0, 2, 0) == 0);
    CHECK(g.get(0, 0, 4) == 0);
    CHECK(g.filled() == 1);
    CHECK(voxel_grid_size_ok(1024, 1024, 16));
    CHECK_FALSE(voxel_grid_size_ok(1024, 1024, 17));
    CHECK_FALSE(voxel_grid_size_ok(1025, 1, 1));
    CHECK_FALSE(voxel_grid_size_ok(0, 1, 1));
}

// ------------------------------------------------------------------------------------------------------------- round trip --
TEST_CASE("voxel doc: a parse of what the writer wrote is the same document, and the text is deterministic") {
    for (VoxelCoord size : {VoxelCoord{5, 3, 7}, VoxelCoord{40, 5, 33}, VoxelCoord{32, 32, 32}, VoxelCoord{65, 2, 1}}) {
        CAPTURE(size.x);
        const VoxelDoc doc = sample_doc(size, 3, 2);
        const Json json = voxel_doc_to_json(doc);
        auto parsed = parse_voxel_doc(json, "t.voxel.json");
        REQUIRE_MESSAGE(parsed.ok(), (parsed.ok() ? "" : parsed.error().message));
        CHECK(*parsed == doc);
        CHECK(voxel_doc_to_json(*parsed).dump() == json.dump());
        // and through text
        auto again = parse_voxel_doc(*parse_json(json.dump(2), "t"), "t.voxel.json");
        REQUIRE(again.ok());
        CHECK(*again == doc);
    }
}

TEST_CASE("voxel doc: defaults, the palette and materials are written only as far as they differ") {
    auto doc = parse_voxel_doc(minimal(), "t.voxel.json");
    REQUIRE(doc.ok());
    CHECK(doc->voxelSize == 0.1f);
    REQUIRE(doc->layers.size() == 1);
    CHECK(doc->layers[0].name == "Layer 1");
    CHECK(doc->layers[0].visible);
    REQUIRE(doc->frames.size() == 1);
    CHECK(doc->frames[0].duration == 0.1f);
    REQUIRE(doc->grids.size() == 1);
    CHECK(doc->grids[0].filled() == 0);
    const Json out = voxel_doc_to_json(*doc);
    CHECK(out["palette"].empty());
    CHECK_FALSE(out.contains("materials"));
    CHECK(out["frames"][0]["chunks"][0].empty());  // no chunk for empty cells

    VoxelDoc d = *doc;
    d.palette[3] = VoxelColor{16, 32, 48, 64};
    d.materials[3].transparency = 0.5f;
    const Json j = voxel_doc_to_json(d);
    REQUIRE(j["palette"].size() == 3);
    CHECK(j["palette"][2] == "#10203040");
    CHECK(j["palette"][0] == "#000000");
    CHECK(j["materials"].size() == 1);
    CHECK(j["materials"]["3"].size() == 1);
    CHECK(j["materials"]["3"]["transparency"] == 0.5);
    CHECK(*parse_voxel_doc(j, "t") == d);
}

TEST_CASE("voxel doc: every float comes back bit for bit, through the Json and through the text of the file") {
    const float values[] = {1.0f / 30.0f, 0.12345f, 0.00015f, 1.23456f};
    for (float v : values) {
        CAPTURE(v);
        VoxelDoc doc = *make_voxel_doc(VoxelCoord{2, 2, 2});
        doc.voxelSize = v;
        doc.pivot = Vec3{v, 2.0f * v, 1000.0f * v};
        const float unit = v <= 1.0f ? v : v - 1.0f;  // material values are in 0..1
        doc.materials[1].emissive = unit;
        doc.materials[1].roughness = v * 0.5f;
        doc.materials[1].metalness = v * 0.25f;
        doc.materials[1].transparency = v * 0.125f;
        doc.palette[1] = VoxelColor{1, 2, 3, 255};
        doc.frames[0].duration = v;
        const Json json = voxel_doc_to_json(doc);
        auto direct = parse_voxel_doc(json, "t.voxel.json");
        REQUIRE(direct.ok());
        CHECK(*direct == doc);
        for (int indent : {-1, 2}) {
            auto reread = parse_json(json.dump(indent), "t");
            REQUIRE(reread.ok());
            auto back = parse_voxel_doc(*reread, "t.voxel.json");
            REQUIRE(back.ok());
            CHECK(*back == doc);
            CHECK(back->voxelSize == v);
            CHECK(back->frames[0].duration == v);
            CHECK(back->pivot.y == 2.0f * v);
            CHECK(back->materials[1].emissive == unit);
        }
    }
}

TEST_CASE("voxel doc: voxel_doc_clamp_frame gives the last frame past the end and 0 below") {
    VoxelDoc doc = *make_voxel_doc(VoxelCoord{2, 2, 2});
    CHECK(voxel_doc_clamp_frame(doc, 0) == 0);
    CHECK(voxel_doc_clamp_frame(doc, 5) == 0);
    CHECK(voxel_doc_clamp_frame(doc, -3) == 0);
    doc.frames.assign(4, VoxelFrame{});
    CHECK(voxel_doc_clamp_frame(doc, 2) == 2);
    CHECK(voxel_doc_clamp_frame(doc, 3) == 3);
    CHECK(voxel_doc_clamp_frame(doc, 4) == 3);
    CHECK(voxel_doc_clamp_frame(doc, 2147483647) == 3);
    CHECK(voxel_doc_clamp_frame(doc, -1) == 0);
    doc.frames.clear();
    CHECK(voxel_doc_clamp_frame(doc, 7) == 0);
}

// ------------------------------------------------------------------------------------------------------------- RLE --
TEST_CASE("voxel doc: RLE of a full chunk, one cell, a run past 256 and a chunk on the ragged edge") {
    {  // a full chunk of one colour: 32768 cells = 128 runs of 256
        VoxelGrid g(32, 32, 32);
        std::fill(g.cells.begin(), g.cells.end(), std::uint8_t(9));
        const std::string text = voxel_encode_chunk(g, 0, 0, 0);
        const auto bytes = base64_decode(text);
        REQUIRE(bytes.size() == 256);
        CHECK(bytes[0] == 255);
        CHECK(bytes[1] == 9);
        CHECK(text.size() == 344);
        VoxelGrid back(32, 32, 32);
        REQUIRE(voxel_decode_chunk(text, back, 0, 0, 0).ok());
        CHECK(back == g);
    }
    {  // one cell: the pairs (n - 1, 0) before, (0, v), (n - 1, 0) after
        VoxelGrid g(32, 32, 32);
        g.set(1, 0, 0, 4);
        const auto bytes = base64_decode(voxel_encode_chunk(g, 0, 0, 0));
        REQUIRE(bytes.size() >= 6);
        CHECK(bytes[0] == 0);  // one empty cell at x = 0
        CHECK(bytes[1] == 0);
        CHECK(bytes[2] == 0);  // then the cell
        CHECK(bytes[3] == 4);
        CHECK(voxel_encode_chunk(VoxelGrid(32, 32, 32), 0, 0, 0).empty());  // nothing to write
    }
    {  // a chunk cut by the grid's edge covers only its own extent: x 8 of 32, y 5, z 1 of 32
        VoxelGrid g(40, 5, 33);
        g.set(39, 4, 32, 3);  // the last cell of the grid, in chunk (1, 0, 1)
        const std::string text = voxel_encode_chunk(g, 1, 0, 1);
        const auto bytes = base64_decode(text);
        std::size_t covered = 0;
        for (std::size_t i = 0; i < bytes.size(); i += 2) covered += std::size_t(bytes[i]) + 1;
        CHECK(covered == 8u * 5u * 1u);
        CHECK(bytes[bytes.size() - 1] == 3);  // the last run is the cell itself
        VoxelGrid back(40, 5, 33);
        REQUIRE(voxel_decode_chunk(text, back, 1, 0, 1).ok());
        CHECK(back == g);
        // the other chunks of that grid are empty, and the chunk (2, 0, 0) lies outside it
        CHECK(voxel_encode_chunk(g, 0, 0, 0).empty());
        CHECK(voxel_encode_chunk(g, 2, 0, 0).empty());
        auto outside = voxel_decode_chunk(text, back, 2, 0, 0);
        REQUIRE_FALSE(outside.ok());
        CHECK(outside.error().message.find("outside the grid") != std::string::npos);
    }
    {  // equal neighbours join, and a run splits at 256
        VoxelGrid g(32, 32, 32);
        for (int x = 0; x < 32; ++x)
            for (int z = 0; z < 9; ++z) g.set(x, 0, z, 2);  // 288 cells in a row of the walk
        const auto bytes = base64_decode(voxel_encode_chunk(g, 0, 0, 0));
        REQUIRE(bytes.size() >= 6);
        CHECK(bytes[0] == 255);
        CHECK(bytes[1] == 2);
        CHECK(bytes[2] == 31);  // 32 more
        CHECK(bytes[3] == 2);
    }
}

TEST_CASE("voxel doc: a chunk text that is wrong is an error that says what, with its pointer") {
    auto doc_with = [](const std::string& text, const char* size = "[4, 4, 4]") {
        Json j = minimal();
        j["size"] = Json::parse(size);
        j["frames"] = Json::parse(R"([{"chunks": [[{"at": [0, 0, 0], "cells": ""}]]}])");
        j["frames"][0]["chunks"][0][0]["cells"] = text;
        return j;
    };
    auto with_cells = [&](const std::string& text, const char* size = "[4, 4, 4]") {
        return parse_error(doc_with(text, size));
    };
    auto b64 = [](std::vector<unsigned char> b) { return base64_encode(b.data(), b.size()); };
    // 4 x 4 x 4 = 64 cells: one pair of 64 is fine, 65 overruns, 63 is short
    CHECK(parse_voxel_doc(doc_with(b64({63, 7})), "t").ok());
    const std::string over = with_cells(b64({63, 7, 0, 7}));
    CHECK(over.find("/frames/0/chunks/0/0/cells") != std::string::npos);
    CHECK(over.find("more than its 64 cells") != std::string::npos);
    const std::string shortRuns = with_cells(b64({62, 7}));
    CHECK(shortRuns.find("cover 63 cells") != std::string::npos);
    CHECK(with_cells(b64({63})).find("odd") != std::string::npos);
    CHECK(with_cells("not base64!").find("not standard base64") != std::string::npos);
    CHECK(with_cells("QQ==QQ==").find("not standard base64") != std::string::npos);  // padding in the middle
    CHECK(with_cells(std::string(100000, 'A')).find("more than the") != std::string::npos);
    // a ragged chunk: size [4, 4, 4] has a chunk of 4 x 4 x 4 cells, not 32^3
    CHECK(with_cells(b64({255, 7}), "[40, 4, 4]").find("but it has 512") != std::string::npos);
}

// ------------------------------------------------------------------------------------------------------------- errors --
TEST_CASE("voxel doc: every error names the file, the JSON pointer and a fix") {
    struct Case {
        const char* what;
        std::string edit;  // JSON merged into the minimal document
        const char* pointer;
    };
    const std::vector<Case> cases = {
        {"no format", R"({"format": "x"})", "/format"},
        {"size missing", R"({"size": null})", "/size"},
        {"size not three", R"({"size": [4, 4]})", "/size"},
        {"size zero", R"({"size": [4, 0, 4]})", "/size/1"},
        {"size fraction", R"({"size": [4, 2.5, 4]})", "/size/1"},
        {"size too wide", R"({"size": [1025, 4, 4]})", "/size/0"},
        {"size too many cells", R"({"size": [1024, 1024, 17]})", "/size"},
        {"voxelSize zero", R"({"voxelSize": 0})", "/voxelSize"},
        {"voxelSize text", R"({"voxelSize": "big"})", "/voxelSize"},
        {"pivot short", R"({"pivot": [1, 2]})", "/pivot"},
        {"pivot text", R"({"pivot": [1, "a", 3]})", "/pivot/1"},
        {"palette not array", R"({"palette": "red"})", "/palette"},
        {"palette bad colour", R"({"palette": ["#ff0000", "red"]})", "/palette/1"},
        {"palette short hex", R"({"palette": ["#f00"]})", "/palette/0"},
        {"material index 0", R"({"materials": {"0": {}}})", "/materials/0"},
        {"material index 256", R"({"materials": {"256": {}}})", "/materials/256"},
        {"material index text", R"({"materials": {"red": {}}})", "/materials/red"},
        {"material key", R"({"materials": {"1": {"glow": 1}}})", "/materials/1/glow"},
        {"material range", R"({"materials": {"1": {"emissive": 2}}})", "/materials/1/emissive"},
        {"layers empty", R"({"layers": []})", "/layers"},
        {"layer no name", R"({"layers": [{"visible": true}]})", "/layers/0/name"},
        {"layer same name", R"({"layers": [{"name": "a"}, {"name": "a"}]})", "/layers/1/name"},
        {"layer visible", R"({"layers": [{"name": "a", "visible": 1}]})", "/layers/0/visible"},
        {"layer key", R"({"layers": [{"name": "a", "hidden": true}]})", "/layers/0/hidden"},
        {"frames empty", R"({"frames": []})", "/frames"},
        {"frame duration zero", R"({"frames": [{"duration": 0}]})", "/frames/0/duration"},
        {"frame duration long", R"({"frames": [{"duration": 3601}]})", "/frames/0/duration"},
        {"frame key", R"({"frames": [{"time": 1}]})", "/frames/0/time"},
        {"chunks too many layers", R"({"frames": [{"chunks": [[], []]}]})", "/frames/0/chunks"},
        {"chunk list", R"({"frames": [{"chunks": [{}]}]})", "/frames/0/chunks/0"},
        {"chunk key", R"({"frames": [{"chunks": [[{"at": [0, 0, 0], "cells": "", "x": 1}]]}]})",
         "/frames/0/chunks/0/0/x"},
        {"chunk at missing", R"({"frames": [{"chunks": [[{"cells": ""}]]}]})", "/frames/0/chunks/0/0/at"},
        {"chunk at outside", R"({"frames": [{"chunks": [[{"at": [1, 0, 0], "cells": ""}]]}]})",
         "/frames/0/chunks/0/0/at/0"},
        {"chunk at negative", R"({"frames": [{"chunks": [[{"at": [0, -1, 0], "cells": ""}]]}]})",
         "/frames/0/chunks/0/0/at/1"},
        {"chunk twice",
         R"({"frames": [{"chunks": [[{"at": [0, 0, 0], "cells": "Pwc="}, {"at": [0, 0, 0], "cells": "Pwc="}]]}]})",
         "/frames/0/chunks/0/1/at"},
        {"chunk cells missing", R"({"frames": [{"chunks": [[{"at": [0, 0, 0]}]]}]})", "/frames/0/chunks/0/0/cells"},
    };
    for (const Case& c : cases) {
        CAPTURE(c.what);
        Json j = minimal();
        j.update(Json::parse(c.edit), true);
        for (auto it = j.begin(); it != j.end();) it = it.value().is_null() ? j.erase(it) : std::next(it);
        const std::string text = parse_error(j);
        CHECK_MESSAGE(text.find("t.voxel.json: " + std::string(c.pointer)) != std::string::npos, text);
        CHECK_MESSAGE(text.find(" | ") + 3 < text.size(), text);  // a hint follows
    }
    // an unknown key suggests the closest one
    Json j = minimal();
    j["sise"] = 1;
    const std::string typo = parse_error(j);
    CHECK(typo.find("/sise") != std::string::npos);
    CHECK(typo.find("size") != std::string::npos);
    CHECK(parse_error(Json::array()).find("JSON object") != std::string::npos);
}

TEST_CASE("voxel doc: the limits are checked before any grid is allocated") {
    {  // 5 frames of a 1024 x 1024 x 16 grid = 80 Mi cells (> 64 Mi): refused at /frames
        Json j = minimal();
        j["size"] = Json::parse("[1024, 1024, 16]");
        j["frames"] = Json::array();
        for (int i = 0; i < 5; ++i) j["frames"].push_back(Json::object());
        const std::string t = parse_error(j);
        CHECK(t.find("t.voxel.json: /frames") != std::string::npos);
        CHECK(t.find("more than") != std::string::npos);
    }
    {  // layers x frames count against the same total
        Json j = minimal();
        j["size"] = Json::parse("[512, 512, 64]");  // 16 Mi
        j["layers"] = Json::parse(R"([{"name": "a"}, {"name": "b"}, {"name": "c"}])");
        j["frames"] = Json::parse("[{}, {}]");  // 6 grids = 96 Mi
        CHECK(parse_error(j).find("/frames") != std::string::npos);
    }
    {  // 257 frames and 65 layers
        Json j = minimal();
        j["frames"] = Json::array();
        for (int i = 0; i < 257; ++i) j["frames"].push_back(Json::object());
        CHECK(parse_error(j).find("1 to 256 frames") != std::string::npos);
        Json k = minimal();
        k["layers"] = Json::array();
        for (int i = 0; i < 65; ++i) k["layers"].push_back(Json{{"name", "l" + std::to_string(i)}});
        CHECK(parse_error(k).find("1 to 64 layers") != std::string::npos);
    }
    {  // the biggest allowed document still parses (one 16 Mi grid)
        Json j = minimal();
        j["size"] = Json::parse("[1024, 1024, 16]");
        auto r = parse_voxel_doc(j, "t");
        REQUIRE(r.ok());
        CHECK(r->grids[0].cells.size() == kVoxelMaxCells);
    }
    CHECK_FALSE(make_voxel_doc(VoxelCoord{1024, 1024, 17}).ok());
    CHECK(make_voxel_doc(VoxelCoord{2, 3, 4}).ok());
}

// ------------------------------------------------------------------------------------------------------------- flatten --
TEST_CASE("voxel doc: flatten draws the visible layers in order and a later layer wins where it is not empty") {
    VoxelDoc doc = *make_voxel_doc(VoxelCoord{3, 2, 2});
    doc.layers = {VoxelLayer{"a", true}, VoxelLayer{"b", true}, VoxelLayer{"hidden", false}};
    doc.frames = {VoxelFrame{}, VoxelFrame{}};
    doc.grids.assign(6, VoxelGrid(3, 2, 2));
    doc.grid(0, 0).set(0, 0, 0, 1);
    doc.grid(0, 0).set(1, 0, 0, 1);
    doc.grid(0, 1).set(1, 0, 0, 2);  // wins over layer a
    doc.grid(0, 1).set(2, 1, 1, 2);
    doc.grid(0, 2).set(0, 0, 0, 9);  // hidden: ignored
    doc.grid(0, 2).set(0, 1, 0, 9);
    doc.grid(1, 0).set(2, 0, 0, 5);  // another frame
    const VoxelGrid f0 = voxel_doc_flatten(doc, 0);
    REQUIRE(f0.sx == 3);
    CHECK(f0.get(0, 0, 0) == 1);
    CHECK(f0.get(1, 0, 0) == 2);
    CHECK(f0.get(2, 1, 1) == 2);
    CHECK(f0.get(0, 1, 0) == 0);
    CHECK(f0.filled() == 3);
    const VoxelGrid f1 = voxel_doc_flatten(doc, 1);
    CHECK(f1.filled() == 1);
    CHECK(f1.get(2, 0, 0) == 5);
    CHECK(voxel_doc_flatten(doc, 2).filled() == 0);  // outside the document: empty, same size
    CHECK(voxel_doc_flatten(doc, -1).sx == 3);
    // a layer that is empty where the lower one is not does not erase it
    doc.grid(0, 1).set(1, 0, 0, 0);
    CHECK(voxel_doc_flatten(doc, 0).get(1, 0, 0) == 1);
}

// ------------------------------------------------------------------------------------------------------------- cache --
TEST_CASE("voxel doc: load_voxel_doc reads a file once, again when it changes, and says why it cannot") {
    TempDir tmp("fa_voxel_doc");
    const std::string path = tmp.file("a.voxel.json");
    const VoxelDoc doc = sample_doc(VoxelCoord{6, 3, 5});
    REQUIRE(fs::write_text(path, voxel_doc_to_json(doc).dump(2)).ok());
    auto a = load_voxel_doc(path);
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? "" : a.error().message));
    CHECK(**a == doc);
    CHECK((*load_voxel_doc(path)).get() == (*a).get());  // the same document, from the cache

    VoxelDoc changed = doc;
    changed.voxelSize = 2.0f;
    REQUIRE(fs::write_text(path, voxel_doc_to_json(changed).dump(2)).ok());
    auto b = load_voxel_doc(path);
    REQUIRE(b.ok());
    CHECK((*b)->voxelSize == 2.0f);

    // a text of the same size and time: only the content tells; the clock is given so the test does not depend on its speed
    {
        std::string one = voxel_doc_to_json(doc).dump();
        std::string two = one;
        const std::size_t at = two.find("layer0");
        REQUIRE(at != std::string::npos);
        two.replace(at, 6, "layerX");
        REQUIRE(fs::write_text(path, one).ok());
        REQUIRE(load_voxel_doc(path).ok());
        const auto stamp = std::filesystem::last_write_time(fs::path_from_utf8(path));
        REQUIRE(fs::write_text(path, two).ok());
        std::filesystem::last_write_time(fs::path_from_utf8(path), stamp);
        const std::int64_t mtimeNs = fs::modified_time(path);
        auto second = load_voxel_doc_at(path, mtimeNs + 1'000'000'000);
        REQUIRE(second.ok());
        CHECK((*second)->layers[0].name == "layerX");
        REQUIRE(fs::write_text(path, one).ok());
        std::filesystem::last_write_time(fs::path_from_utf8(path), stamp);
        auto trusted = load_voxel_doc_at(path, mtimeNs + 86'400'000'000'000);
        REQUIRE(trusted.ok());
        CHECK((*trusted)->layers[0].name == "layerX");  // settled: not even read
    }

    REQUIRE(fs::write_text(path, "{ not json").ok());
    CHECK_FALSE(load_voxel_doc(path).ok());
    REQUIRE(fs::write_text(path, R"({"format": "factoria.voxel/1"})").ok());
    auto noSize = load_voxel_doc(path);
    REQUIRE_FALSE(noSize.ok());
    CHECK(noSize.error().message.find(path) != std::string::npos);
    CHECK(noSize.error().message.find("/size") != std::string::npos);
    auto missing = load_voxel_doc(tmp.file("nope.voxel.json"));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("cannot read the voxel document") != std::string::npos);
    CHECK(missing.error().hint.find("voxel.json") != std::string::npos);
}

// ------------------------------------------------------------------------------------------------------------- schema --
TEST_CASE("voxel schema: schemas/voxel.schema.json is the schema the code builds, and documents pass it") {
    namespace stdfs = std::filesystem;
    const stdfs::path file = stdfs::path(FA_REPO_ROOT) / "schemas" / "voxel.schema.json";
    const Json built = voxel_schema();
    if (const char* regenerate = std::getenv("FA_REGENERATE_VOXEL_SCHEMA");
        regenerate && std::string(regenerate) == "1") {
        std::ofstream out(file, std::ios::binary);
        out << built.dump(2) << "\n";
    }
    auto text = fs::read_text(file.generic_string());
    REQUIRE(text.ok());
    auto schema = parse_json(*text, "voxel.schema.json");
    REQUIRE(schema.ok());
    CHECK_MESSAGE(
        *schema == built,
        "schemas/voxel.schema.json is out of date: run the tests with FA_REGENERATE_VOXEL_SCHEMA=1 to write it again");
    CHECK(check_schema_patterns(*schema).empty());
    for (const char* k : {"format", "size", "voxelSize", "pivot", "palette", "materials", "layers", "frames"})
        CHECK_MESSAGE((*schema)["properties"].contains(k), k);
    CHECK(validate_json(*schema, minimal()).empty());
    const Json full = voxel_doc_to_json(sample_doc(VoxelCoord{40, 5, 33}, 2, 2));
    const auto errors = validate_json(*schema, full);
    CHECK_MESSAGE(errors.empty(), (errors.empty() ? "" : errors[0].to_string()));
    Json bad = full;
    bad["size"] = Json::parse("[0, 4, 4]");
    CHECK_FALSE(validate_json(*schema, bad).empty());
    Json bad2 = full;
    bad2["palette"][0] = "red";
    CHECK_FALSE(validate_json(*schema, bad2).empty());
    Json bad3 = full;
    bad3["bogus"] = 1;
    CHECK_FALSE(validate_json(*schema, bad3).empty());
}

// ------------------------------------------------------------------------------------------------------------- components --
TEST_CASE("voxel components: SpriteStack and VoxelVolume are reflected, every field with a doc string") {
    ensure_builtin_components();
    const std::vector<std::pair<const char*, std::vector<std::string>>> expected = {
        {"SpriteStack",
         {"texture", "normalMap", "slices", "columns", "spacing", "size", "pivot", "color", "flipX", "flipY", "layer",
          "pixelArt", "lit", "lightLayers"}},
        {"VoxelVolume",
         {"document", "frame", "voxelSize", "smooth", "collision", "castShadows", "lodDistances", "sizeX", "sizeY",
          "sizeZ", "voxels"}}};
    for (const auto& [type, names] : expected) {
        const TypeInfo* t = TypeRegistry::global().find(type);
        REQUIRE_MESSAGE(t != nullptr, type);
        CHECK(t->doc.size() > 100);
        CHECK(t->fields.size() == names.size());
        for (const std::string& n : names) {
            CAPTURE(type);
            CAPTURE(n);
            const FieldInfo* f = field_of(type, n);
            REQUIRE(f != nullptr);
            CHECK(f->doc.size() > 30);
            CHECK(f->serialized);
        }
    }
    const FieldInfo* voxels = field_of("VoxelVolume", "voxels");
    REQUIRE(voxels != nullptr);
    CHECK(voxels->kind == FieldKind::ArrayU8);
    CHECK(field_of("VoxelVolume", "lodDistances")->kind == FieldKind::ArrayF32);
}

TEST_CASE("voxel components: the defaults are stored as nothing, and a scene keeps the values it was given") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"crate","components":{"SpriteStack":{"texture":"assets/crate.png","slices":12,"columns":4,"spacing":0.5,
          "size":[16,16],"pivot":[0.5,0.25],"layer":3,"pixelArt":false,"lit":true,"lightLayers":3,"flipX":true}}},
      {"id":"wall","components":{"VoxelVolume":{"document":"assets/wall.voxel.json"}}},
      {"id":"hole","components":{"VoxelVolume":{"document":"assets/wall.voxel.json","frame":2,"voxelSize":0.25,
          "smooth":true,"collision":true,"castShadows":false,"lodDistances":[40,120],"sizeX":2,"sizeY":2,"sizeZ":1,
          "voxels":[0,3,255,1]}}}]})");
    const LoadReport report = load_scene(w, scene, "voxel.scene.json");
    INFO(report.summary());
    REQUIRE(report.ok());
    CHECK(report.messages.empty());
    const Json saved = save_scene(w);
    // a volume that shows its document stores its path and nothing else
    for (const Json& e : saved["entities"])
        if (e["id"] == "wall") {
            const Json& v = e["components"]["VoxelVolume"];
            CHECK(v.size() == 1);
            CHECK(v["document"] == "assets/wall.voxel.json");
        }
    World again;
    REQUIRE(load_scene(again, saved, "again.scene.json").ok());
    CHECK(save_scene(again) == saved);
    const SpriteStack* s = again.get<SpriteStack>(again.find("crate"));
    REQUIRE(s != nullptr);
    CHECK(s->slices == 12);
    CHECK(s->columns == 4);
    CHECK(s->spacing == 0.5f);
    CHECK(s->size.x == 16.0f);
    CHECK(s->pivot.y == 0.25f);
    CHECK(s->layer == 3);
    CHECK_FALSE(s->pixelArt);
    CHECK(s->lit);
    CHECK(s->lightLayers == 3);
    CHECK(s->flipX);
    const VoxelVolume* wall = again.get<VoxelVolume>(again.find("wall"));
    REQUIRE(wall != nullptr);
    CHECK(wall->voxels.size() == 0);
    CHECK(wall->sizeX == 0);
    CHECK(wall->castShadows);
    CHECK_FALSE(wall->smooth);
    CHECK_FALSE(wall->collision);
    CHECK(wall->voxelSize == 0.0f);
    const VoxelVolume* hole = again.get<VoxelVolume>(again.find("hole"));
    REQUIRE(hole != nullptr);
    CHECK(hole->frame == 2);
    CHECK(hole->voxelSize == 0.25f);
    CHECK(hole->smooth);
    CHECK(hole->collision);
    CHECK_FALSE(hole->castShadows);
    REQUIRE(hole->lodDistances.size() == 2);
    CHECK(hole->lodDistances[1] == 120.0f);
    REQUIRE(hole->voxels.size() == 4);
    CHECK(hole->voxels[2] == 255);
    CHECK(hole->sizeX == 2);
    // a value outside a byte is refused, naming the field
    World bad;
    const LoadReport badReport = load_scene(bad, Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"v","components":{"VoxelVolume":{"voxels":[0,256]}}}]})"),
                                            "bad.scene.json");
    CHECK_FALSE(badReport.ok());
    // the defaults of the structs match the documented ones
    const SpriteStack d;
    CHECK(d.slices == 8);
    CHECK(d.columns == 0);
    CHECK(d.spacing == 0.0f);
    CHECK(d.pixelArt);
    CHECK_FALSE(d.lit);
    CHECK(d.lightLayers == 1);
}
