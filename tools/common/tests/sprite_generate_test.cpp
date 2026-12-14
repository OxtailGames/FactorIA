// sprite.generate, sprite.generators and sprite.restore (docs/assets/ASSETS_SPRITES.md): the families, the seeds, the variants,
// the recipe and the undo.
#include <doctest.h>

#include <set>

#include "asset_test_helpers.h"
#include "fa/core/strings.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* const kKinds[] = {"creature", "fish", "ship", "plant", "face"};

Json sprite_args(const std::string& kind, int seed, const std::string& out, Json params = Json::object()) {
    return Json::object({{"kind", kind}, {"seed", seed}, {"out", out}, {"params", params}, {"overwrite", true}});
}

Image picture_of(const AssetsProject& p, const std::string& rel) { return read_png(p.file(rel)); }

int opaque_pixels(const Image& img) {
    int n = 0;
    for (std::size_t i = 3; i < img.rgba.size(); i += 4) n += img.rgba[i] != 0;
    return n;
}

bool opaque_at(const Image& img, int x, int y) {
    return x >= 0 && y >= 0 && x < img.width && y < img.height && get(img, x, y).a != 0;
}

std::string error_text(const CommandResult& r) { return r.error.dump(); }

}  // namespace

TEST_CASE("sprite.generators lists every kind with its params, ranges and defaults") {
    AssetsProject p;
    const Json out = p.ok("sprite.generators", Json::object());
    std::set<std::string> ids;
    for (const Json& k : out["kinds"]) {
        ids.insert(k["kind"].get<std::string>());
        CHECK_FALSE(k["doc"].get<std::string>().empty());
        for (const Json& param : k["params"]) {
            CHECK_FALSE(param["doc"].get<std::string>().empty());
            CHECK(param.contains("default"));
            if (param["type"] == "integer") CHECK(param["min"].get<int>() <= param["max"].get<int>());
        }
    }
    for (const char* kind : kKinds) CHECK(ids.count(kind) == 1);
    CHECK(out["limits"]["variants"]["max"] == 16);
}

TEST_CASE("sprite.generate: the same kind, params and seed give the same bytes, another seed another picture") {
    AssetsProject p;
    for (const char* kind : kKinds) {
        CAPTURE(kind);
        p.ok("sprite.generate", sprite_args(kind, 5, "assets/s/a.png"));
        p.ok("sprite.generate", sprite_args(kind, 5, "assets/s/b.png"));
        p.ok("sprite.generate", sprite_args(kind, 6, "assets/s/c.png"));
        // the files differ by the path in their recipe; the pixels are what the seed decides
        CHECK(pixels_of(read_all(p.file("assets/s/a.png"))) == pixels_of(read_all(p.file("assets/s/b.png"))));
        CHECK(pixels_of(read_all(p.file("assets/s/a.png"))) != pixels_of(read_all(p.file("assets/s/c.png"))));
        // the same call again at the same path writes the same bytes
        const std::string first = read_all(p.file("assets/s/a.png"));
        Json again = sprite_args(kind, 5, "assets/s/a.png");
        again["overwrite"] = true;
        p.ok("sprite.generate", again);
        CHECK(read_all(p.file("assets/s/a.png")) == first);
        const Image img = picture_of(p, "assets/s/a.png");
        CHECK(opaque_pixels(img) > img.width * img.height / 10);  // a picture, not a speck
        CHECK(opaque_pixels(img) < img.width * img.height);       // with a transparent margin
    }
}

TEST_CASE("sprite.generate creature: mirrored, the size asked, its colours from the palette, an outline") {
    AssetsProject p;
    for (int size : {16, 17, 24}) {
        CAPTURE(size);
        const Json r = p.ok("sprite.generate", sprite_args("creature", 11, "assets/s/c.png", {{"size", size}}));
        CHECK(r["width"] == size);
        CHECK(r["height"] == size);
        const Image img = picture_of(p, "assets/s/c.png");
        REQUIRE(img.width == size);
        REQUIRE(img.height == size);
        for (int y = 0; y < size; ++y)
            for (int x = 0; x < size; ++x)
                CHECK(opaque_at(img, x, y) == opaque_at(img, size - 1 - x, y));  // the shape is mirrored
        std::set<std::string> palette;
        for (const Json& c : r["palette"]) palette.insert(c.get<std::string>());
        const char* hex = "0123456789abcdef";
        long edge = 0, edgeLum = 0, inner = 0, innerLum = 0;
        for (int y = 0; y < size; ++y)
            for (int x = 0; x < size; ++x) {
                if (!opaque_at(img, x, y)) continue;
                const Rgba c = get(img, x, y);
                const std::string h = std::string("#") + hex[c.r >> 4] + hex[c.r & 15] + hex[c.g >> 4] + hex[c.g & 15] +
                                      hex[c.b >> 4] + hex[c.b & 15];
                CHECK_MESSAGE(palette.count(h) == 1, h);
                const long lum = c.r + c.g + c.b;
                const bool border = !opaque_at(img, x - 1, y) || !opaque_at(img, x + 1, y) || !opaque_at(img, x, y - 1) ||
                                    !opaque_at(img, x, y + 1);
                (border ? edge : inner)++;
                (border ? edgeLum : innerLum) += lum;
            }
        REQUIRE(edge > 0);
        REQUIRE(inner > 0);
        CHECK(edgeLum / edge < innerLum / inner);  // the outline is darker than the body
    }
    // the scale enlarges by whole pixels
    const Json big = p.ok("sprite.generate", [] {
        Json a = sprite_args("creature", 11, "assets/s/big.png", {{"size", 16}});
        a["scale"] = 4;
        return a;
    }());
    CHECK(big["width"] == 64);
    CHECK(picture_of(p, "assets/s/big.png").width == 64);
}

TEST_CASE("sprite.generate: the recipe in assets.json (seed written out) is what assets.regenerate runs") {
    AssetsProject p;
    p.ok("sprite.generate", sprite_args("fish", 3, "assets/s/fish.png"));
    const Json manifest = p.manifest();
    const Json prov = manifest["assets"]["assets/s/fish.png"]["provenance"];
    CHECK(prov["kind"] == "sprite");
    CHECK(prov["ai"] == false);
    CHECK(prov["recipe"]["command"] == "sprite.generate");
    CHECK(prov["recipe"]["args"]["seed"] == 3);
    CHECK(prov["recipe"]["args"]["out"] == "assets/s/fish.png");
    const std::string first = read_all(p.file("assets/s/fish.png"));
    std::filesystem::remove(p.file("assets/s/fish.png"));
    p.ok("assets.regenerate", Json::object({{"path", "assets/s/fish.png"}}));
    CHECK(read_all(p.file("assets/s/fish.png")) == first);
}

TEST_CASE("sprite.generate: errors name the JSON pointer, the range and the closest name") {
    AssetsProject p;
    {
        const CommandResult r = p.call("sprite.generate", sprite_args("creatur", 1, "assets/s/x.png"));
        REQUIRE_FALSE(r.ok);
        CHECK(error_text(r).find("/kind") != std::string::npos);
        CHECK(error_text(r).find("creature") != std::string::npos);
    }
    {
        const CommandResult r = p.call("sprite.generate", sprite_args("creature", 1, "assets/s/x.png", {{"size", 500}}));
        REQUIRE_FALSE(r.ok);
        CHECK(error_text(r).find("/params/size") != std::string::npos);
        CHECK(error_text(r).find("8 to 64") != std::string::npos);
    }
    {
        const CommandResult r = p.call("sprite.generate", sprite_args("creature", 1, "assets/s/x.png", {{"sise", 16}}));
        REQUIRE_FALSE(r.ok);
        CHECK(error_text(r).find("/params/sise") != std::string::npos);
        CHECK(error_text(r).find("size") != std::string::npos);
    }
    {
        const CommandResult r = p.call("sprite.generate", sprite_args("creature", 1, "assets/s/x.png", {{"symmetry", "diagonal"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(error_text(r).find("/params/symmetry") != std::string::npos);
    }
    {
        Json a = sprite_args("creature", 1, "assets/s/x.png");
        a["seeds"] = Json::array({1, 2, 3});
        a["count"] = 5;
        a.erase("seed");
        const CommandResult r = p.call("sprite.generate", a);
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(error_text(r).find("/count") != std::string::npos, error_text(r));
    }
    {
        Json a = sprite_args("creature", 1, "assets/s/x.png");
        a["count"] = 40;
        const CommandResult r = p.call("sprite.generate", a);
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(error_text(r).find("count") != std::string::npos, error_text(r));
    }
    {
        Json a = sprite_args("creature", 1, "assets/s/x.png");
        a["scale"] = 9;
        const CommandResult r = p.call("sprite.generate", a);
        REQUIRE_FALSE(r.ok);
        CHECK(error_text(r).find("/scale") != std::string::npos);
    }
    CHECK_FALSE(p.call("sprite.generate", sprite_args("creature", 1, "textures/x.png")).ok);  // not under assets/
    CHECK_FALSE(p.exists("assets/s/x.png"));
    p.ok("sprite.generate", sprite_args("creature", 1, "assets/s/x.png"));
    Json noOverwrite = sprite_args("creature", 2, "assets/s/x.png");
    noOverwrite.erase("overwrite");
    CHECK_FALSE(p.call("sprite.generate", noOverwrite).ok);  // exists, no overwrite
}

TEST_CASE("sprite.generate count: variants next to the slot, a review sheet of candidates, assets.pick keeps one") {
    AssetsProject p;
    Json a = sprite_args("ship", 10, "assets/s/ship.png");
    a["count"] = 3;
    const Json r = p.ok("sprite.generate", a);
    REQUIRE(r["candidates"].size() == 3);
    CHECK_FALSE(r["sheet"].get<std::string>().empty());
    for (int n = 1; n <= 3; ++n) CHECK(p.exists("assets/s/ship.candidate-" + std::to_string(n) + ".png"));
    CHECK_FALSE(p.exists("assets/s/ship.png"));
    CHECK(r["candidates"][1]["seed"] == 11);
    const Json manifest = p.manifest();
    CHECK(manifest["assets"]["assets/s/ship.candidate-2.png"]["provenance"]["candidate"]["slot"] == "assets/s/ship.png");

    // what assets.pick copies to the slot is the candidate's provenance: its recipe draws the SLOT with that candidate's seed
    const Json recipe = manifest["assets"]["assets/s/ship.candidate-2.png"]["provenance"]["recipe"];
    CHECK(recipe["args"]["out"] == "assets/s/ship.png");
    CHECK(recipe["args"]["seed"] == 11);
    CHECK_FALSE(recipe["args"].contains("count"));
    p.ok("sprite.generate", sprite_args("ship", 11, "assets/s/ship.png"));
    CHECK(pixels_of(read_all(p.file("assets/s/ship.png"))) == pixels_of(read_all(p.file("assets/s/ship.candidate-2.png"))));

    // a list of seeds
    Json b = Json::object({{"kind", "plant"}, {"out", "assets/s/plant.png"}, {"seeds", Json::array({4, 9})}});
    const Json rb = p.ok("sprite.generate", b);
    CHECK(rb["candidates"].size() == 2);
    CHECK(rb["candidates"][1]["seed"] == 9);
}

TEST_CASE("sprite.generate undo: sprite.restore puts back the previous picture, or removes a new one") {
    AssetsProject p;
    const Json first = p.ok("sprite.generate", sprite_args("face", 1, "assets/s/f.png"));
    const std::string before = read_all(p.file("assets/s/f.png"));
    Json again = sprite_args("face", 2, "assets/s/f.png");
    again["overwrite"] = true;
    const Json second = p.ok("sprite.generate", again);
    CHECK(read_all(p.file("assets/s/f.png")) != before);
    const Json undone = p.ok(second["undo"]["command"].get<std::string>(), second["undo"]["args"]);
    CHECK(undone["restored"] == true);
    CHECK(read_all(p.file("assets/s/f.png")) == before);
    CHECK(p.manifest()["assets"]["assets/s/f.png"]["provenance"]["seed"] == 1);
    // and the undo of the undo makes the second picture again
    p.ok(undone["undo"]["command"].get<std::string>(), undone["undo"]["args"]);
    CHECK(pixels_of(read_all(p.file("assets/s/f.png"))).size() > 0);
    // the first call made a new file: its undo deletes it and its record
    const Json gone = p.ok(first["undo"]["command"].get<std::string>(), first["undo"]["args"]);
    CHECK(gone["deleted"] == true);
    CHECK_FALSE(p.exists("assets/s/f.png"));
    CHECK_FALSE(p.manifest()["assets"].contains("assets/s/f.png"));
    CHECK_FALSE(p.call("sprite.restore", Json::object({{"path", "assets/s/f.png"}, {"png", "AAAA"}})).ok);  // not a PNG
}
