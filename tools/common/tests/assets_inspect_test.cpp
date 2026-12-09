// assets.inspect and the recipe a baked PNG carries (png_with_recipe): the makers write it into the picture, assets.inspect reads
// it, and assets.regenerate uses it when assets.json has no recipe for the file.
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/core/image.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kCoin =
    "export default function frame({progress, params}) {\n"
    "  const w = Math.abs(Math.cos(progress * Math.PI * 2)) * 30 + 6;\n"
    "  return `<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'>`\n"
    "    + `<ellipse cx='50' cy='50' rx='${w}' ry='30' fill='#e8c66a'/></svg>`;\n"
    "}\n";

const char* kSvg =
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64' width='64' height='64'>"
    "<rect x='0' y='0' width='32' height='32' fill='#ff0000'/><circle cx='44' cy='44' r='12' fill='#0000ff'/></svg>";

Json coin_args(const std::string& path = "assets/art/coin.png") {
    return Json{{"path", path}, {"source", "art/coin.anim.js"}, {"frames", 4}, {"fps", 10},
                {"frameWidth", 32},              {"frameHeight", 32}};
}

std::optional<std::string> chunk_of(const std::string& bytes) {
    return png_text_get(std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()),
                        "factoria.recipe");
}

Json recipe_in_manifest(const AssetsProject& p, const std::string& rel) {
    const Json m = p.manifest();
    REQUIRE_MESSAGE(m["assets"].contains(rel), rel);
    return m["assets"][rel]["provenance"]["recipe"];
}

// The picture of `rel` carries the recipe assets.json records for it.
void carries_its_recipe(const AssetsProject& p, const std::string& rel) {
    const std::string bytes = read_all(p.file(rel));
    const std::optional<std::string> chunk = chunk_of(bytes);
    REQUIRE_MESSAGE(chunk.has_value(), rel);
    CHECK_MESSAGE(parse_json(*chunk, "chunk").value() == recipe_in_manifest(p, rel), rel);
    const Json r = p.ok("assets.inspect", {{"path", rel}});
    CHECK_MESSAGE(r["hasRecipeChunk"] == true, rel);
    CHECK_MESSAGE(r["recipeSource"] == "png", rel);
    CHECK_MESSAGE(r["matchesAssetsJson"] == true, rel);
    CHECK_MESSAGE(r["command"] == recipe_in_manifest(p, rel)["command"], rel);
    // still a picture for every reader
    CHECK_MESSAGE(decode_image(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()).ok(), rel);
}

}  // namespace

TEST_CASE("assets.inspect: a baked sheet is read from the picture alone, and matches assets.json") {
    AssetsProject p;
    write_all(p.file("art/coin.anim.js"), kCoin);
    p.ok("assets.animate_svg", coin_args());
    const Json r = p.ok("assets.inspect", {{"path", "assets/art/coin.png"}});
    CHECK(r["hasRecipeChunk"] == true);
    CHECK(r["recipeSource"] == "png");
    CHECK(r["command"] == "assets.animate_svg");
    CHECK(r["args"]["source"] == "art/coin.anim.js");
    CHECK(r["recipe"]["inputs"][0]["path"] == "art/coin.anim.js");
    CHECK(r["matchesAssetsJson"] == true);
    CHECK(r["frames"] == 4);
    CHECK(r["size"]["width"].get<int>() >= 32);
    CHECK(r["bytes"].get<long long>() > 0);

    // assets.json edited by hand: the two recipes differ
    Json m = p.manifest();
    m["assets"]["assets/art/coin.png"]["provenance"]["recipe"]["args"]["fps"] = 99;
    write_all(p.file("assets.json"), m.dump(2));
    const Json differs = p.ok("assets.inspect", {{"path", "assets/art/coin.png"}});
    CHECK(differs["matchesAssetsJson"] == false);
    CHECK(differs["recipe"]["args"]["fps"] == 10);  // the picture's
    CHECK(has_warning(differs, "differs"));
}

TEST_CASE("assets.inspect: every maker writes the recipe of its picture into the file") {
    AssetsProject p;
    write_all(p.file("assets/art/coin.svg"), kSvg);
    p.ok("assets.rasterize_svg", {{"path", "assets/art/coin.png"}, {"source", "assets/art/coin.svg"}, {"width", 64}});
    carries_its_recipe(p, "assets/art/coin.png");
    p.ok("assets.generate_texture",
         {{"path", "assets/tex/paper.png"}, {"preset", "paper"}, {"width", 64}, {"height", 64}, {"normalMap", true}});
    carries_its_recipe(p, "assets/tex/paper.png");
    carries_its_recipe(p, "assets/tex/paper_n.png");
    p.ok("assets.draw_icon",
         Json::parse(
             R"({"background":{"shape":"rounded","color":"#223355"},"layers":[{"type":"circle","x":50,"y":50,"radius":30,"fill":"#ffcc44"}]})"));
    carries_its_recipe(p, "assets/icon.png");
    carries_its_recipe(p, "assets/icon_fg.png");
    p.ok("assets.slice_sheet",
         {{"path", "assets/art/coin.png"}, {"columns", 2}, {"rows", 2}, {"out", "assets/art/coin_sheet.png"}});
    carries_its_recipe(p, "assets/art/coin_sheet.png");
    write_all(p.file("art/coin.anim.js"), kCoin);
    p.ok("assets.animate_svg", coin_args("assets/art/coin_anim.png"));
    carries_its_recipe(p, "assets/art/coin_anim.png");
    write_png(p.file("atlas_src/a.png"), make_image(8, 8, {255, 0, 0, 255}));
    write_png(p.file("atlas_src/b.png"), make_image(8, 8, {0, 255, 0, 255}));
    p.ok("assets.pack_atlas", {{"folder", "atlas_src"}, {"out", "assets/atlas.png"}, {"table", "data/atlas.json"}});
    carries_its_recipe(p, "assets/atlas.png");

    // the same call again leaves the file as it is (the recipe in it is the same)
    const std::string before = read_all(p.file("assets/atlas.png"));
    const Json again = p.ok("assets.pack_atlas", {{"folder", "atlas_src"}, {"out", "assets/atlas.png"}, {"table", "data/atlas.json"}});
    CHECK(again["written"] == false);
    CHECK(read_all(p.file("assets/atlas.png")) == before);
}

TEST_CASE("assets.regenerate: a picture whose assets.json entry is gone is made again from the recipe inside it") {
    AssetsProject p;
    write_all(p.file("art/coin.anim.js"), kCoin);
    p.ok("assets.animate_svg", coin_args());
    const std::string original = read_all(p.file("assets/art/coin.png"));

    // assets.json forgets the picture
    write_all(p.file("assets.json"), Json{{"format", "factoria.assets/1"}, {"assets", Json::object()}}.dump(2));
    const Json r = p.ok("assets.regenerate", {{"path", "assets/art/coin.png"}});
    CHECK(r["count"] == 1);
    CHECK(r["regenerated"][0]["changes"]["assets/art/coin.png"]["result"] == "unchanged");
    CHECK(has_warning(r, "text chunk"));
    CHECK(read_all(p.file("assets/art/coin.png")) == original);
    CHECK(recipe_in_manifest(p, "assets/art/coin.png")["command"] == "assets.animate_svg");  // the maker wrote the entry again

    // a copy in another project: the picture and the source it names, no assets.json
    AssetsProject other;
    write_all(other.file("art/coin.anim.js"), kCoin);
    write_all(other.file("assets/art/coin.png"), original);
    const Json seen = other.ok("assets.inspect", {{"path", "assets/art/coin.png"}});
    CHECK(seen["recipeSource"] == "png");
    CHECK(seen["matchesAssetsJson"].is_null());
    const Json made = other.ok("assets.regenerate", {{"path", "assets/art/coin.png"}});
    CHECK(made["count"] == 1);
    CHECK(read_all(other.file("assets/art/coin.png")) == original);

    // the copy without the source: it says which input is missing
    AssetsProject lonely;
    write_all(lonely.file("assets/art/coin.png"), original);
    const CommandResult missing = lonely.call("assets.regenerate", {{"path", "assets/art/coin.png"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error["code"] == "missing_input");
    CHECK(missing.error["message"].get<std::string>().find("art/coin.anim.js") != std::string::npos);
}

TEST_CASE("assets.inspect and assets.regenerate: a PNG with no recipe chunk says so") {
    AssetsProject p;
    write_png(p.file("assets/plain.png"), make_image(8, 8, {9, 9, 9, 255}));
    const Json r = p.ok("assets.inspect", {{"path", "assets/plain.png"}});
    CHECK(r["hasRecipeChunk"] == false);
    CHECK(r["recipeSource"].is_null());
    CHECK(r["recipe"].is_null());
    CHECK(r["matchesAssetsJson"].is_null());
    CHECK(r["size"]["width"] == 8);
    CHECK_FALSE(r.contains("warnings"));
    CHECK(r["nextSteps"][0].get<std::string>().find("no recipe") != std::string::npos);

    const CommandResult regen = p.call("assets.regenerate", {{"path", "assets/plain.png"}});
    REQUIRE_FALSE(regen.ok);
    CHECK(regen.error["code"] == "not_found");

    // an old picture: assets.json has the recipe, the file has no chunk
    p.ok("assets.rasterize_svg", {{"path", "assets/old.png"}, {"svg", kSvg}, {"width", 32}});
    write_png(p.file("assets/old.png"), make_image(32, 32, {1, 2, 3, 255}));
    const Json old = p.ok("assets.inspect", {{"path", "assets/old.png"}});
    CHECK(old["hasRecipeChunk"] == false);
    CHECK(old["recipeSource"] == "assets.json");
    CHECK(old["command"] == "assets.rasterize_svg");
    CHECK(old["matchesAssetsJson"] == false);

    // a chunk that is not a recipe is ignored with a warning; a missing file is an error that says where to look
    std::vector<std::uint8_t> bytes = encode_png(make_image(8, 8, {1, 1, 1, 255}));
    REQUIRE(png_text_set(bytes, "factoria.recipe", "not json").ok());
    write_all(p.file("assets/junk.png"), std::string(bytes.begin(), bytes.end()));
    const Json junk = p.ok("assets.inspect", {{"path", "assets/junk.png"}});
    CHECK(junk["hasRecipeChunk"] == false);
    CHECK(has_warning(junk, "not a recipe"));
    const CommandResult none = p.call("assets.inspect", {{"path", "assets/none.png"}});
    REQUIRE_FALSE(none.ok);
    CHECK(none.error["code"] == "not_found");
}
