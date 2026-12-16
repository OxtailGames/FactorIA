// M111.4a: foliage.cut_cards (tools/authoring/src/foliage_cut_commands.cpp): the quads of the cards of a .glb become the polygon of
// the picture's alpha, the report counts the texels saved, and what is not a card is left alone.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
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
