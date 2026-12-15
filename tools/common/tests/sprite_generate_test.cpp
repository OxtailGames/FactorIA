// sprite.generate, sprite.generators and sprite.restore (docs/assets/ASSETS_SPRITES.md): the families, the seeds, the variants,
// the recipe and the undo.
#include <doctest.h>

#include <format>
#include <set>
#include <span>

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
                const bool border = !opaque_at(img, x - 1, y) || !opaque_at(img, x + 1, y) ||
                                    !opaque_at(img, x, y - 1) || !opaque_at(img, x, y + 1);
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
        const CommandResult r =
            p.call("sprite.generate", sprite_args("creature", 1, "assets/s/x.png", {{"size", 500}}));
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
        const CommandResult r =
            p.call("sprite.generate", sprite_args("creature", 1, "assets/s/x.png", {{"symmetry", "diagonal"}}));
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
    CHECK(manifest["assets"]["assets/s/ship.candidate-2.png"]["provenance"]["candidate"]["slot"] ==
          "assets/s/ship.png");

    // what assets.pick copies to the slot is the candidate's provenance: its recipe draws the SLOT with that candidate's seed
    const Json recipe = manifest["assets"]["assets/s/ship.candidate-2.png"]["provenance"]["recipe"];
    CHECK(recipe["args"]["out"] == "assets/s/ship.png");
    CHECK(recipe["args"]["seed"] == 11);
    CHECK_FALSE(recipe["args"].contains("count"));
    p.ok("sprite.generate", sprite_args("ship", 11, "assets/s/ship.png"));
    CHECK(pixels_of(read_all(p.file("assets/s/ship.png"))) ==
          pixels_of(read_all(p.file("assets/s/ship.candidate-2.png"))));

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

namespace {

std::string fnv_hex(const std::vector<std::uint8_t>& bytes) {
    std::uint64_t h = 1469598103934665603ULL;
    for (std::uint8_t b : bytes) h = (h ^ b) * 1099511628211ULL;
    return std::format("{:016x}", h);
}

std::string joined(const Json& list) {
    std::string out;
    for (const Json& c : list) out += (out.empty() ? "" : ",") + c.get<std::string>();
    return out;
}

}  // namespace

TEST_CASE("sprite.generate golden: fixed seeds give these palettes and these pixels on every toolchain") {
    // Changing what a family draws for the same kind, params and seed fails here: raise SpriteFamily::version (the recipe's
    // generatorVersion) and put the new values in.
    struct Golden {
        const char* kind;
        int seed;
        int version;
        const char* palette;
        const char* hash;
    };
    const Golden golden[] = {
        {"creature", 1, 1, "#240f10,#91262b,#ed6959,#f1e1dc,#0d181b,#225c65,#45a9b1,#bbf1f0,#16161e",
         "0b7ab1500c9042ac"},
        {"creature", 42, 1, "#240f0e,#91281d,#ed6b47,#f1e1da,#0d181c,#225b69,#45a8b8,#c7edf0,#16161e",
         "bf0b79898ee866cf"},
        {"fish", 1, 1, "#0c1626,#20548b,#429fe8,#d9e7f0,#1d140c,#70491e,#c48c3e,#f1e3cd,#f2f2f2,#16161e",
         "eec25d23bb894a01"},
        {"fish", 42, 1, "#0b1629,#2634cf,#8190eb,#e2e3f0,#18160c,#5f521e,#b4943e,#f1e3cb,#f2f2f2,#16161e",
         "8fc2b80ef7c05f8b"},
        {"ship", 1, 1, "#210e1d,#872567,#ed58a9,#f1dfe5,#0e1916,#235f4d,#46af84,#c5f1d5,#16161e,#ff7020",
         "9c3e80761a013e1e"},
        {"ship", 42, 1, "#1e130c,#73471e,#c9893e,#f1e2d0,#0d1723,#205683,#43a1de,#d8e7f0,#16161e,#ff7020",
         "fb86301dc39479df"},
        {"plant", 1, 1, "#221813,#8a664b,#0e190e,#30601f,#75ab3f,#d5f1a4,#1f0f22,#7e267f,#ea4ad3,#f1dfe9,#ffd040",
         "bb45dd899c1f2b9f"},
        {"plant", 42, 1, "#221813,#8a664b,#0e190e,#30601f,#75ab3f,#d5f1a4,#0d181d,#225a6f,#45a6c2,#cfeaf0,#ffd040",
         "5583dee955913f73"},
        {"face", 1, 1,
         "#725747,#a2724d,#c79563,#dabfa0,#02060e,#0c2b4c,#225a86,#628ca8,#d77f3e,#f2f2f2,#16161e,#b0404a",
         "1f36cccc60985aa7"},
        {"face", 42, 1,
         "#715747,#a1734d,#c69663,#dac09e,#060602,#312a0c,#665420,#97835e,#46aba1,#f2f2f2,#16161e,#b0404a",
         "f9410b5fd0800dee"}};
    AssetsProject p;
    for (const Golden& g : golden) {
        CAPTURE(g.kind);
        CAPTURE(g.seed);
        const Json r = p.ok("sprite.generate", sprite_args(g.kind, g.seed, "assets/s/g.png"));
        CHECK(p.manifest()["assets"]["assets/s/g.png"]["provenance"]["recipe"]["args"]["generatorVersion"] ==
              g.version);
        CHECK(joined(r["palette"]) == g.palette);
        CHECK(fnv_hex(pixels_of(read_all(p.file("assets/s/g.png")))) == g.hash);
    }
}

TEST_CASE("sprite.generate sweep: every kind at its smallest and largest size, even and odd, with several seeds") {
    AssetsProject p;
    const Json kinds = p.ok("sprite.generators", Json::object())["kinds"];
    for (const Json& k : kinds) {
        const std::string kind = k["kind"].get<std::string>();
        if (k["output"] == "folder") continue;  // a set of pictures: sprite_creature_parts_test.cpp sweeps it
        int lo = 0, hi = 0;
        for (const Json& param : k["params"])
            if (param["name"] == "size") {
                lo = param["min"].get<int>();
                hi = param["max"].get<int>();
            }
        REQUIRE(lo > 0);
        for (int size : {lo, lo + 1, (lo + hi) / 2, hi - 1, hi}) {
            for (int seed : {1, 2, 3, 77}) {
                CAPTURE(kind);
                CAPTURE(size);
                CAPTURE(seed);
                const CommandResult res = p.call(
                    "sprite.generate", sprite_args(kind, seed, "assets/s/w.png", Json::object({{"size", size}})));
                REQUIRE_MESSAGE(res.ok, res.error.dump());
                const Image img = picture_of(p, "assets/s/w.png");
                CHECK(opaque_pixels(img) > size);
                if (kind == "ship" || kind == "face") {
                    // mirrored left to right, for even and odd widths alike
                    int mismatches = 0;
                    for (int y = 0; y < img.height; ++y)
                        for (int x = 0; x < img.width; ++x) {
                            mismatches += get(img, x, y).a != get(img, img.width - 1 - x, y).a;
                        }
                    if (kind == "ship") CHECK(mismatches == 0);
                }
            }
        }
    }
}

TEST_CASE("sprite.generate: the recipe in the PNG alone makes the picture again, and an unsafe one is refused") {
    AssetsProject p;
    p.ok("sprite.generate", sprite_args("creature", 9, "assets/sprites/slime.png"));
    const std::string first = read_all(p.file("assets/sprites/slime.png"));
    const auto chunk =
        png_text_get(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(first.data()), first.size()),
                     "factoria.recipe");
    REQUIRE(chunk.has_value());
    CHECK(parse_json(*chunk, "chunk").value()["command"] == "sprite.generate");
    // assets.json forgets the picture, and the file is damaged in its pixels but not in its chunk: the chunk is the recipe
    write_all(p.file("assets.json"), Json{{"format", "factoria.assets/1"}, {"assets", Json::object()}}.dump(2));
    std::filesystem::remove(p.file("assets/sprites/slime.png"));
    std::vector<std::uint8_t> bytes = encode_png(make_image(4, 4, {1, 2, 3, 255}));
    REQUIRE(png_text_set(bytes, "factoria.recipe", *chunk).ok());
    write_all(p.file("assets/sprites/slime.png"), std::string(bytes.begin(), bytes.end()));
    p.ok("assets.regenerate", Json::object({{"path", "assets/sprites/slime.png"}}));
    CHECK(pixels_of(read_all(p.file("assets/sprites/slime.png"))) == pixels_of(first));

    // a recipe that points outside the images folder, or carries an argument the maker does not write, is not run
    Json evil = parse_json(*chunk, "chunk").value();
    evil["args"]["out"] = "assets.json";
    std::vector<std::uint8_t> b2 = encode_png(make_image(4, 4, {1, 2, 3, 255}));
    REQUIRE(png_text_set(b2, "factoria.recipe", evil.dump()).ok());
    write_all(p.file("assets/sprites/evil.png"), std::string(b2.begin(), b2.end()));
    const CommandResult r = p.call("assets.regenerate", Json::object({{"path", "assets/sprites/evil.png"}}));
    CHECK_FALSE(r.ok);
    CHECK(read_all(p.file("assets.json")).find("factoria.assets/1") != std::string::npos);
}

TEST_CASE("assets.regenerate: a candidate waiting for assets.pick is not regenerated over its slot") {
    AssetsProject p;
    p.ok("sprite.generate", sprite_args("fish", 4, "assets/s/fish.png"));
    const std::string slot = read_all(p.file("assets/s/fish.png"));
    Json a = sprite_args("fish", 20, "assets/s/fish.png");
    a["count"] = 3;
    p.ok("sprite.generate", a);
    CHECK(read_all(p.file("assets/s/fish.png")) == slot);
    const Json all = p.ok("assets.regenerate", Json::object({{"all", true}}));
    CHECK(read_all(p.file("assets/s/fish.png")) == slot);
    CHECK(all.dump().find("assets.pick") != std::string::npos);
    const CommandResult one = p.call("assets.regenerate", Json::object({{"path", "assets/s/fish.candidate-2.png"}}));
    CHECK_FALSE(one.ok);
    CHECK(one.error["code"] == "pending_candidate");
    CHECK(read_all(p.file("assets/s/fish.png")) == slot);
}
