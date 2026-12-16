// M111.4a: foliage.cut_cards (tools/authoring/src/foliage_cut_commands.cpp): the quads of the cards of a .glb become the polygon of
// the picture's alpha, the report counts the texels saved, and what is not a card is left alone.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <map>
#include <string>

#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/gltf_mesh.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    Engine e;
    Project() {
        authoring::install();
        dir = fs::make_temp_dir("fa_cut_cards").value();
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Cut","id":"com.example.cut","mainScene":"scenes/main.scene.json","display":{"width":320,"height":180}})";
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
            << R"({"format": "factoria.scene/1", "entities": []})";
        // a 64 x 64 disc of alpha in the middle of a transparent card
        Image img;
        img.width = img.height = 64;
        img.rgba.assign(64 * 64 * 4, 0);
        for (int y = 0; y < 64; ++y)
            for (int x = 0; x < 64; ++x) {
                const double dx = x + 0.5 - 32, dy = y + 0.5 - 32;
                std::uint8_t* p = &img.rgba[(std::size_t(y) * 64 + std::size_t(x)) * 4];
                p[0] = 30, p[1] = 150, p[2] = 40;
                p[3] = dx * dx + dy * dy <= 28 * 28 ? 255 : 0;
            }
        const auto png = encode_png(img);
        std::ofstream f(dir / "assets/leaf.png", std::ios::binary);
        f.write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
        f.close();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    // A picture of this size whose alpha is alpha(x, y) (colour green), written to assets/<name>.
    void png(const std::string& name, int w, int h, const std::function<int(int, int)>& alpha) {
        Image img;
        img.width = w;
        img.height = h;
        img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 0);
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                std::uint8_t* q = &img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
                q[0] = 30, q[1] = 150, q[2] = 40, q[3] = std::uint8_t(alpha(x, y));
            }
        const auto bytes = encode_png(img);
        std::ofstream f(dir / ("assets/" + name), std::ios::binary);
        f.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
    }
    Json ok(const char* name, const std::string& args) {
        auto r = e.commands().call(name, Json::parse(args));
        REQUIRE_MESSAGE(r.ok, name << " " << args << " -> " << r.error.dump());
        return r.result;
    }
    // A card (quad of 1 x 1 m, uvs over the whole picture) per material, side by side.
    void save_cards(const std::string& path, const std::string& materials) {
        const Json made = ok("mesh.create",
                             R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0,  2,0,0, 3,0,0, 3,1,0, 2,1,0],
                                 "uvs":[0,1, 1,1, 1,0, 0,0,  0,1, 1,1, 1,0, 0,0],
                                 "indices":[0,1,2, 0,2,3, 4,5,6, 4,6,7],
                                 "submeshes":)" +
                                 materials + "}");
        ok("mesh.save", R"({"id":")" + made["id"].get<std::string>() + R"(","path":")" + path + R"("})");
    }
};

const char* kTwoMaterials =
    R"([{"material":{"name":"leaf","texture":"assets/leaf.png","alphaMode":"clip"},"start":0,"count":6},
        {"material":{"name":"solid","texture":"assets/leaf.png"},"start":6,"count":6}])";

}  // namespace

TEST_CASE("foliage.cut_cards: a clip card becomes a polygon, an opaque material is left alone, the report counts the "
          "texels") {
    Project p;
    p.save_cards("assets/two.glb", kTwoMaterials);
    const Json dry = p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":12,"dryRun":true})");
    CHECK(dry["written"].get<bool>() == false);
    CHECK(dry["cardsCut"].get<int>() == 1);
    CHECK(dry["skipped"].size() >= 1);
    CHECK(dry["savedTexels"].get<double>() > 0.2 * 64 * 64);
    CHECK(dry["quadTexels"].get<double>() == doctest::Approx(64.0 * 64));
    CHECK(read_gltf_mesh("assets/two.glb")->data.triangle_count() == 4);  // nothing written

    const Json done = p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":12})");
    CHECK(done["written"].get<bool>() == true);
    CHECK(done["cards"][0]["vertices"].get<int>() <= 12);
    CHECK(done["savedTexels"] == dry["savedTexels"]);
    auto back = read_gltf_mesh("assets/two.glb");
    REQUIRE(back.ok());
    const std::size_t cutTris = done["cards"][0]["triangles"].get<std::size_t>();
    CHECK(back->data.triangle_count() == cutTris + 2);
    CHECK(back->data.submeshes.size() == 2);
    CHECK(done["trianglesBefore"].get<int>() == 4);
    CHECK(done["trianglesAfter"].get<std::size_t>() == cutTris + 2);
    // every vertex of the cut card lies on the card's quad (z = 0, x and y inside 0..1) and the uv is the position
    for (std::size_t i = 0; i < back->data.vertex_count(); ++i) {
        const float x = back->data.positions[i * 3], y = back->data.positions[i * 3 + 1];
        if (x > 1.5f) continue;
        CHECK(back->data.positions[i * 3 + 2] == doctest::Approx(0.0f).epsilon(1e-4));
        CHECK(back->data.uvs[i * 2] == doctest::Approx(x).epsilon(1e-3));
        CHECK(back->data.uvs[i * 2 + 1] == doctest::Approx(1.0f - y).epsilon(1e-3));
    }
    // a second run finds a cut card (not a quad) and has nothing left to do
    CHECK(p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":12})")["cardsCut"].get<int>() == 0);
}

TEST_CASE("foliage.cut_cards: cards that only share a pivot vertex are still cards") {
    Project p;
    // three cards of one tuft meet at the position (0, 0, 0) and share no edge
    const Json made = p.ok(
        "mesh.create",
        R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0,   0,0,0, 0,0,-1, 0,2,-1, 0,2,0,   0,0,0, -1,0,0, -1,0,1, 0,0,1],
                               "uvs":[0,1, 1,1, 1,0, 0,0,  0,1, 1,1, 1,0, 0,0,  0,1, 1,1, 1,0, 0,0],
                               "indices":[0,1,2, 0,2,3, 4,5,6, 4,6,7, 8,9,10, 8,10,11],
                               "submeshes":[{"material":{"name":"leaf","texture":"assets/leaf.png","alphaMode":"clip"},"start":0,"count":18}]})");
    p.ok("mesh.save", R"({"id":")" + made["id"].get<std::string>() + R"(","path":"assets/tuft.glb"})");
    const Json dry = p.ok("foliage.cut_cards", R"({"path":"assets/tuft.glb","budget":12,"dryRun":true})");
    CHECK(dry["cardsCut"].get<int>() == 3);
}

TEST_CASE("foliage.cut_cards: a model document answers with the cut field, nothing else changes, bad input teaches") {
    Project p;
    std::ofstream(p.dir / "assets/tree.model.json", std::ios::binary) << R"({"format":"factoria.model/1","ops":[]})";
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/tree.model.json","budget":20,"alpha":0.4})");
    CHECK(r["kind"].get<std::string>() == "model");
    CHECK(r["written"].get<bool>() == false);
    CHECK(r["cut"]["budget"].get<int>() == 20);

    for (const char* bad : {R"({})", R"({"path":"assets/a.png"})", R"({"path":"assets/two.glb","budget":2})",
                            R"({"path":"assets/two.glb","alpha":2})", R"({"path":"assets/missing.glb"})"}) {
        auto e = p.e.commands().call("foliage.cut_cards", Json::parse(bad));
        CHECK_MESSAGE(!e.ok, bad);
    }
}

TEST_CASE("foliage.cut_cards: strips:true cuts a card in bands, each with its own polygon") {
    Project p;
    p.save_cards("assets/two.glb", kTwoMaterials);
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":16,"strips":true,"dryRun":true})");
    REQUIRE(r["cardsCut"].get<int>() == 1);
    // a square card gets the two bands the minimum asks for (the doc: never fewer than 2), the disc is cut in each
    CHECK(r["cards"][0]["strips"].get<int>() == 2);
    CHECK(r["cards"][0]["polygons"].get<int>() == 2);
    CHECK(r["cards"][0]["vertices"].get<int>() <= 16);
    const Json one = p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":16,"dryRun":true})");
    CHECK(one["cards"][0]["strips"].get<int>() == 1);
    CHECK(one["cards"][0]["polygons"].get<int>() == 1);
    // a budget with no room for two bands keeps one
    const Json tight = p.ok("foliage.cut_cards", R"({"path":"assets/two.glb","budget":4,"strips":true,"dryRun":true})");
    CHECK(tight["cards"][0]["strips"].get<int>() == 1);
}

TEST_CASE(
    "foliage.cut_cards: the default alpha is the material's cutoff for clip and 0.05 for blend, `alpha` overrides") {
    Project p;
    // 16 x 16: columns 0..7 opaque, column 8 faint (alpha 20 = 0.078), the rest transparent
    p.png("soft.png", 16, 16, [](int x, int) { return x < 8 ? 255 : (x == 8 ? 20 : 0); });
    p.save_cards(
        "assets/soft.glb",
        R"([{"material":{"name":"blendcard","texture":"assets/soft.png","alphaMode":"blend"},"start":0,"count":6},
                     {"material":{"name":"clipcard","texture":"assets/soft.png","alphaMode":"clip","alphaCutoff":0.9},"start":6,"count":6}])");
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/soft.glb","budget":8,"dryRun":true})");
    REQUIRE(r["cardsCut"].get<int>() == 2);
    const Json& blend = r["cards"][0];
    const Json& clip = r["cards"][1];
    CHECK(blend["material"].get<std::string>() == "blendcard");
    CHECK(blend["alphaMin"].get<int>() == 13);  // ceil(0.05 * 255): the faint column stays inside
    CHECK(blend["polygonTexels"].get<double>() == doctest::Approx(9.0 * 16));
    CHECK(clip["alphaMin"].get<int>() == 230);  // ceil(0.9 * 255)
    CHECK(clip["polygonTexels"].get<double>() == doctest::Approx(8.0 * 16));
    const Json given = p.ok("foliage.cut_cards", R"({"path":"assets/soft.glb","budget":8,"alpha":0.5,"dryRun":true})");
    CHECK(given["cards"][0]["alphaMin"].get<int>() == 128);
    CHECK(given["cards"][1]["alphaMin"].get<int>() == 128);
    CHECK(given["cards"][0]["polygonTexels"].get<double>() == doctest::Approx(8.0 * 16));
}

TEST_CASE("foliage.cut_cards: a card that uses a part of an atlas is cut in that part, with the atlas uvs") {
    Project p;
    // the card shows the top-right quarter of leaf.png (u 0.5..1, v 0..0.5): texels 32..64 x 0..32
    const Json made = p.ok("mesh.create",
                           R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0],
                               "uvs":[0.5,0.5, 1,0.5, 1,0, 0.5,0],
                               "indices":[0,1,2, 0,2,3],
                               "submeshes":[{"material":{"name":"leaf","texture":"assets/leaf.png","alphaMode":"clip"}}]})");
    p.ok("mesh.save", R"({"id":")" + made["id"].get<std::string>() + R"(","path":"assets/part.glb"})");
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/part.glb","budget":12})");
    REQUIRE(r["cardsCut"].get<int>() == 1);
    CHECK(r["cards"][0]["texels"] == Json::array({32, 0, 64, 32}));
    CHECK(r["cards"][0]["quadTexels"].get<double>() == doctest::Approx(32.0 * 32));
    auto back = read_gltf_mesh("assets/part.glb");
    REQUIRE(back.ok());
    for (std::size_t i = 0; i < back->data.vertex_count(); ++i) {
        const float u = back->data.uvs[i * 2], v = back->data.uvs[i * 2 + 1];
        CHECK(u >= 0.5f - 1e-4f);
        CHECK(u <= 1.0f + 1e-4f);
        CHECK(v >= -1e-4f);
        CHECK(v <= 0.5f + 1e-4f);
        // the quad's own map: u 0.5..1 over x 0..1, v 0.5..0 over y 0..1
        CHECK(back->data.positions[i * 3] == doctest::Approx((u - 0.5f) * 2.0f).epsilon(1e-3));
        CHECK(back->data.positions[i * 3 + 1] == doctest::Approx((0.5f - v) * 2.0f).epsilon(1e-3));
    }
}

TEST_CASE("foliage.cut_cards: the polygon follows the picture's orientation (row 0 is the top, v = 0)") {
    Project p;
    // 32 x 32 with only the top-left 8 x 16 texels visible
    p.png("corner.png", 32, 32, [](int x, int y) { return x < 8 && y < 16 ? 255 : 0; });
    const Json made = p.ok("mesh.create",
                           R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0],
                               "uvs":[0,1, 1,1, 1,0, 0,0],
                               "indices":[0,1,2, 0,2,3],
                               "submeshes":[{"material":{"name":"leaf","texture":"assets/corner.png","alphaMode":"clip"}}]})");
    p.ok("mesh.save", R"({"id":")" + made["id"].get<std::string>() + R"(","path":"assets/corner.glb"})");
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/corner.glb","budget":8})");
    REQUIRE(r["cardsCut"].get<int>() == 1);
    CHECK(r["cards"][0]["polygonTexels"].get<double>() == doctest::Approx(8.0 * 16));
    auto back = read_gltf_mesh("assets/corner.glb");
    REQUIRE(back.ok());
    // v = 0 is the top of the picture and of the card (y = 1): the visible block is the left quarter of the width, the top half
    for (std::size_t i = 0; i < back->data.vertex_count(); ++i) {
        CHECK(back->data.positions[i * 3] <= 0.25f + 1e-4f);
        CHECK(back->data.positions[i * 3 + 1] >= 0.5f - 1e-4f);
    }
    // and a card with the picture upside down (v = 1 at the top) puts the block at the bottom
    const Json flipped = p.ok("mesh.create",
                              R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0],
                                  "uvs":[0,0, 1,0, 1,1, 0,1],
                                  "indices":[0,1,2, 0,2,3],
                                  "submeshes":[{"material":{"name":"leaf","texture":"assets/corner.png","alphaMode":"clip"}}]})");
    p.ok("mesh.save", R"({"id":")" + flipped["id"].get<std::string>() + R"(","path":"assets/flipped.glb"})");
    REQUIRE(p.ok("foliage.cut_cards", R"({"path":"assets/flipped.glb","budget":8})")["cardsCut"].get<int>() == 1);
    auto fb = read_gltf_mesh("assets/flipped.glb");
    REQUIRE(fb.ok());
    for (std::size_t i = 0; i < fb->data.vertex_count(); ++i) CHECK(fb->data.positions[i * 3 + 1] <= 0.5f + 1e-4f);
}

TEST_CASE("foliage.cut_cards: what is left alone is listed with its reason") {
    Project p;
    p.png("empty.png", 16, 16, [](int, int) { return 0; });
    const Json made = p.ok(
        "mesh.create",
        R"({"positions":[0,0,0, 1,0,0, 1,1,0, 0,1,0,  2,0,0, 3,0,0, 3,1,0, 2,1,0,  4,0,0, 5,0,0, 5,1,0, 4,1,0,  6,0,0, 7,0,0, 7,1,0, 6,1,0,
                         8,0,0, 9,0,0, 9,1,0, 8,1,0,  10,0,0, 11,0,0, 11,1,0, 10,1,0],
            "uvs":[0,1, 1,1, 1,0, 0,0,  0,1, 1,1, 1,0, 0,0,  0,1, 1,1, 1,0, 0,0,  0,2, 2,2, 2,0, 0,0,  0,1, 1,1, 1,0, 0,0,
                   0,1, 1,1, 1,0, 0,0],
            "indices":[0,1,2, 0,2,3, 4,5,6, 4,6,7, 8,9,10, 8,10,11, 12,13,14, 12,14,15, 16,17,18, 16,18,19, 20,21,22, 20,22,23],
            "submeshes":[{"material":{"name":"plain"},"start":0,"count":6},
                         {"material":{"name":"opaque","texture":"assets/leaf.png"},"start":6,"count":6},
                         {"material":{"name":"missing","texture":"assets/nope.png","alphaMode":"clip"},"start":12,"count":6},
                         {"material":{"name":"tiled","texture":"assets/leaf.png","alphaMode":"clip"},"start":18,"count":6},
                         {"material":{"name":"blank","texture":"assets/empty.png","alphaMode":"clip"},"start":24,"count":6},
                         {"material":{"name":"good","texture":"assets/leaf.png","alphaMode":"clip"},"start":30,"count":6}]})");
    p.ok("mesh.save", R"({"id":")" + made["id"].get<std::string>() + R"(","path":"assets/mixed.glb"})");
    const Json r = p.ok("foliage.cut_cards", R"({"path":"assets/mixed.glb","budget":12,"dryRun":true})");
    CHECK(r["cardsCut"].get<int>() == 1);
    CHECK(r["cards"][0]["material"].get<std::string>() == "good");
    std::map<std::string, std::string> why;
    for (const Json& s : r["skipped"]) why[s["material"].get<std::string>()] = s["reason"].get<std::string>();
    CHECK(why["plain"].find("no base color texture") != std::string::npos);
    CHECK(why["opaque"].find("opaque") != std::string::npos);
    CHECK(why["missing"].find("cannot be read") != std::string::npos);
    CHECK(why["tiled"].find("leave 0..1") != std::string::npos);
    CHECK(why["blank"].find("no texel of alpha") != std::string::npos);
    CHECK(why.count("good") == 0);
}
