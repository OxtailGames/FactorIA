// assets.inspect and the recipe a baked PNG carries (png_with_recipe): the makers write it into the picture, assets.inspect reads
// it, and assets.regenerate uses it when assets.json has no recipe for the file.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <set>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/image.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kCoin = "export default function frame({progress, params}) {\n"
                    "  const w = Math.abs(Math.cos(progress * Math.PI * 2)) * 30 + 6;\n"
                    "  return `<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'>`\n"
                    "    + `<ellipse cx='50' cy='50' rx='${w}' ry='30' fill='#e8c66a'/></svg>`;\n"
                    "}\n";

const char* kSvg =
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64' width='64' height='64'>"
    "<rect x='0' y='0' width='32' height='32' fill='#ff0000'/><circle cx='44' cy='44' r='12' fill='#0000ff'/></svg>";

Json coin_args(const std::string& path = "assets/art/coin.png") {
    return Json{{"path", path},     {"source", "art/coin.anim.js"}, {"frames", 4}, {"fps", 10}, {"frameWidth", 32},
                {"frameHeight", 32}};
}

std::optional<std::string> chunk_of(const std::string& bytes) {
    return png_text_get(
        std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()),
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
    p.ok(
        "assets.draw_icon",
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
    const Json again =
        p.ok("assets.pack_atlas", {{"folder", "atlas_src"}, {"out", "assets/atlas.png"}, {"table", "data/atlas.json"}});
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
    CHECK(recipe_in_manifest(p, "assets/art/coin.png")["command"] ==
          "assets.animate_svg");  // the maker wrote the entry again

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

namespace {

// A picture that carries `recipe` as its chunk, whatever the recipe says: what a file copied from anywhere can be.
std::string hostile_png(const Json& recipe) {
    std::vector<std::uint8_t> bytes = encode_png(make_image(8, 8, {7, 7, 7, 255}));
    REQUIRE(png_text_set(bytes, "factoria.recipe", recipe.dump()).ok());
    return std::string(bytes.begin(), bytes.end());
}

Json recipe_of_command(const std::string& command, const Json& args, const Json& inputs = Json::array()) {
    return Json{{"command", command}, {"args", args}, {"inputs", inputs}};
}

// assets.regenerate refuses `path` with unsafe_recipe and leaves `victim` (and the picture) as they were.
void refused(AssetsProject& p, const std::string& path, const std::string& victim, const std::string& before,
             const std::string& pointer) {
    const std::string picture = read_all(p.file(path));
    const CommandResult r = p.call("assets.regenerate", {{"path", path}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "unsafe_recipe");
    CHECK(r.error["message"].get<std::string>().find(pointer) != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("assets.inspect") != std::string::npos);
    CHECK(read_all(p.file(victim)) == before);
    CHECK(read_all(p.file(path)) == picture);
}

}  // namespace

TEST_CASE(
    "assets.regenerate: a recipe taken from a picture file runs only when it is a maker's and writes that very file") {
    AssetsProject p;
    write_all(p.file("assets/art/victim.png"), "the bytes of another file");
    write_all(p.file("assets/art/coin.svg"), kSvg);

    // a command that is not a maker of pictures: nothing runs (assets.generate_image would spend money)
    write_all(
        p.file("assets/art/a.png"),
        hostile_png(recipe_of_command("assets.generate_image", {{"prompt", "a cat"}, {"path", "assets/art/a.png"}})));
    refused(p, "assets/art/a.png", "assets/art/victim.png", "the bytes of another file", "/command");
    write_all(p.file("assets/art/imp.png"),
              hostile_png(recipe_of_command("assets.import",
                                            {{"source", "assets/art/coin.svg"}, {"path", "assets/art/imp.png"}})));
    refused(p, "assets/art/imp.png", "assets/art/victim.png", "the bytes of another file", "/command");

    // a maker whose output is another file: it would overwrite it
    write_all(p.file("assets/art/b.png"),
              hostile_png(recipe_of_command(
                  "assets.rasterize_svg",
                  {{"path", "assets/art/victim.png"}, {"source", "assets/art/coin.svg"}, {"width", 16}, {"seed", 0}})));
    refused(p, "assets/art/b.png", "assets/art/victim.png", "the bytes of another file", "/args/path");
    // the same file named another way (a path with ../ inside) is the same file
    write_all(p.file("assets/art/c.png"),
              hostile_png(recipe_of_command("assets.animate_svg", {{"path", "assets/art/../art/victim.png"},
                                                                   {"source", "assets/art/coin.svg"}})));
    refused(p, "assets/art/c.png", "assets/art/victim.png", "the bytes of another file", "/args/path");

    // a file it names outside the project: ../ and an absolute path
    write_all(
        p.file("assets/art/d.png"),
        hostile_png(recipe_of_command("assets.rasterize_svg",
                                      {{"path", "assets/art/d.png"}, {"source", "../outside.svg"}, {"width", 16}})));
    refused(p, "assets/art/d.png", "assets/art/victim.png", "the bytes of another file", "/args/source");
    const std::string absolute = (std::filesystem::temp_directory_path() / "fa_outside.svg").generic_string();
    write_all(p.file("assets/art/e.png"),
              hostile_png(recipe_of_command("assets.rasterize_svg",
                                            {{"path", "assets/art/e.png"}, {"source", absolute}, {"width", 16}})));
    refused(p, "assets/art/e.png", "assets/art/victim.png", "the bytes of another file", "/args/source");
    write_all(p.file("assets/art/f.png"),
              hostile_png(recipe_of_command("assets.rasterize_svg", {{"path", "assets/art/f.png"}, {"svg", kSvg}},
                                            Json::array({Json{{"path", "../outside.svg"}, {"sha256", "00"}}}))));
    refused(p, "assets/art/f.png", "assets/art/victim.png", "the bytes of another file", "/inputs/0/path");

    // a maker that also writes a table: an existing file is not replaced
    write_all(p.file("data/table.json"), "{\"mine\":true}");
    write_all(p.file("assets/art/g.png"),
              hostile_png(recipe_of_command(
                  "assets.pack_atlas",
                  {{"folder", "atlas_src"}, {"out", "assets/art/g.png"}, {"table", "data/table.json"}})));
    refused(p, "assets/art/g.png", "data/table.json", "{\"mine\":true}", "/args/table");
    CHECK_FALSE(std::filesystem::exists(p.file("assets/art/imp.json")));
}

TEST_CASE("assets.regenerate: the recipe inside a picture is not used for a file assets.json says was imported or made "
          "by hand") {
    AssetsProject p;
    write_all(p.file("assets/art/coin.svg"), kSvg);
    // a perfectly good recipe, in a picture whose assets.json entry says it was imported
    const Json good = recipe_of_command(
        "assets.rasterize_svg",
        {{"path", "assets/art/in.png"}, {"source", "assets/art/coin.svg"}, {"width", 16}, {"seed", 0}});
    const std::string picture = hostile_png(good);
    write_all(p.file("assets/art/in.png"), picture);
    write_all(p.file("assets/art/hand.png"), picture);
    write_all(p.file("assets.json"),
              Json{{"format", "factoria.assets/1"},
                   {"assets",
                    {{"assets/art/in.png", {{"provenance", {{"origin", "imported"}, {"source", "elsewhere/in.png"}}}}},
                     {"assets/art/hand.png", {{"provenance", {{"origin", "original"}, {"ai", false}}}}}}}}
                  .dump(2));
    const CommandResult imported = p.call("assets.regenerate", {{"path", "assets/art/in.png"}});
    REQUIRE_FALSE(imported.ok);
    CHECK(imported.error["code"] == "not_regenerable");
    const CommandResult hand = p.call("assets.regenerate", {{"path", "assets/art/hand.png"}});
    REQUIRE_FALSE(hand.ok);
    CHECK(hand.error["code"] == "no_recipe");
    CHECK(read_all(p.file("assets/art/in.png")) == picture);
    CHECK(read_all(p.file("assets/art/hand.png")) == picture);

    // the same picture with no entry at all is made again
    write_all(p.file("assets/art/free.png"),
              hostile_png(recipe_of_command(
                  "assets.rasterize_svg",
                  {{"path", "assets/art/free.png"}, {"source", "assets/art/coin.svg"}, {"width", 16}, {"seed", 0}})));
    const Json r = p.ok("assets.regenerate", {{"path", "assets/art/free.png"}});
    CHECK(r["count"] == 1);
    CHECK(has_warning(r, "text chunk"));
}

TEST_CASE(
    "assets.regenerate from a picture: each maker is judged by every file it would write, with its own defaults") {
    AssetsProject p;
    write_all(p.file("assets/art/coin.svg"), kSvg);
    write_all(p.file("art/sky.image.json"),
              Json{{"width", 8},
                   {"height", 8},
                   {"output", "out/final.png"},
                   {"layers", Json::array({Json{{"kind", "fill"}, {"color", "#336699"}}})}}
                  .dump());
    const std::string kept = "a file of this project";
    auto victim = [&](const std::string& path) {
        write_all(p.file(path), kept);
        return path;
    };
    auto picture = [&](const std::string& path, const std::string& command, const Json& args) {
        write_all(p.file(path), hostile_png(recipe_of_command(command, args)));
    };

    // assets.draw_icon: the foreground it names, its default one, and the icon when the picture asked for is the foreground
    victim("assets/fgnamed.png");
    picture("assets/icon.png", "assets.draw_icon",
            {{"path", "assets/icon.png"}, {"foreground", "assets/fgnamed.png"}, {"layers", Json::array()}});
    refused(p, "assets/icon.png", "assets/fgnamed.png", kept, "/args/foreground");
    victim("assets/icon_fg.png");
    picture("assets/icon.png", "assets.draw_icon", {{"path", "assets/icon.png"}, {"layers", Json::array()}});
    refused(p, "assets/icon.png", "assets/icon_fg.png", kept, "/args/foreground");  // the default foreground
    victim("assets/iconhit.png");
    picture("assets/fg2.png", "assets.draw_icon",
            {{"path", "assets/iconhit.png"}, {"foreground", "assets/fg2.png"}, {"layers", Json::array()}});
    refused(p, "assets/fg2.png", "assets/iconhit.png", kept, "/args/path");

    // assets.animate_svg: a prefab (overwrite: true) and layers write more files
    victim("prefabs/mine.prefab.json");
    picture("assets/art/an.png", "assets.animate_svg",
            {{"path", "assets/art/an.png"},
             {"source", "assets/art/coin.svg"},
             {"prefab", {{"path", "prefabs/mine.prefab.json"}, {"overwrite", true}}}});
    refused(p, "assets/art/an.png", "prefabs/mine.prefab.json", kept, "/args/prefab");
    victim("assets/art/an_back.png");
    picture("assets/art/an.png", "assets.animate_svg",
            {{"path", "assets/art/an.png"}, {"source", "assets/art/coin.svg"}, {"layers", Json::array({"back"})}});
    refused(p, "assets/art/an.png", "assets/art/an_back.png", kept, "/args/layers");

    // assets.pack_atlas: the frame table by default sits beside the picture
    victim("assets/art/at.json");
    picture("assets/art/at.png", "assets.pack_atlas", {{"folder", "atlas_src"}, {"out", "assets/art/at.png"}});
    refused(p, "assets/art/at.png", "assets/art/at.json", kept, "/args/table");

    // assets.generate_texture: the normal map is a second file
    victim("assets/tex/t_n.png");
    picture("assets/tex/t.png", "assets.generate_texture",
            {{"path", "assets/tex/t.png"}, {"preset", "paper"}, {"normalMap", true}});
    refused(p, "assets/tex/t.png", "assets/tex/t_n.png", kept, "/args/normalMap");

    // assets.slice_sheet: without `out` it would replace its own source; with another `out`, that file
    victim("assets/art/slice_out.png");
    picture("assets/art/sl.png", "assets.slice_sheet",
            {{"path", "assets/art/coin.png"}, {"out", "assets/art/slice_out.png"}});
    refused(p, "assets/art/sl.png", "assets/art/slice_out.png", kept, "/args/out");
    picture("assets/art/sl2.png", "assets.slice_sheet", {{"path", "assets/art/coin.png"}, {"columns", 2}});
    refused(p, "assets/art/sl2.png", "assets/art/slice_out.png", kept, "/args");

    // image.bake: the picture is the one the document says (`output`), not the one that carries the recipe
    picture("assets/art/ib.png", "image.bake", {{"path", "art/sky.image.json"}});
    refused(p, "assets/art/ib.png", "assets/art/slice_out.png", kept, "/args/path");
    CHECK_FALSE(std::filesystem::exists(p.file("out/final.png")));

    // assets.bake_sheet and assets.rasterize_svg: an argument they do not have
    picture(
        "assets/art/bs.png", "assets.bake_sheet",
        {{"path", "assets/art/bs.png"}, {"prefab", "prefabs/x.prefab.json"}, {"atlas", "prefabs/mine.prefab.json"}});
    refused(p, "assets/art/bs.png", "prefabs/mine.prefab.json", kept, "/args/atlas");
    picture("assets/art/rs.png", "assets.rasterize_svg",
            {{"path", "assets/art/rs.png"}, {"svg", kSvg}, {"out", "prefabs/mine.prefab.json"}});
    refused(p, "assets/art/rs.png", "prefabs/mine.prefab.json", kept, "/args/out");

    // the makers that write the chunk but are never run from a picture: the error says to run them by hand, with the arguments
    victim("store/capsules/steam/x_616x353.png");
    picture("assets/art/cap.png", "assets.draw_capsules", {{"keyArt", "store/keyart.png"}, {"name", "x"}});
    refused(p, "assets/art/cap.png", "store/capsules/steam/x_616x353.png", kept, "/command");
    const CommandResult byHand = p.call("assets.regenerate", {{"path", "assets/art/cap.png"}});
    CHECK(byHand.error["hint"].get<std::string>().find("yourself") != std::string::npos);
    CHECK(byHand.error["hint"].get<std::string>().find("keyArt") != std::string::npos);
    picture("assets/art/rig.png", "vector.to_rig",
            {{"source", "assets/art/coin.svg"}, {"out", "prefabs/mine.prefab.json"}, {"atlas", "assets/art/rig.png"}});
    refused(p, "assets/art/rig.png", "prefabs/mine.prefab.json", kept, "/command");

    // a picture that writes only itself is still made again: the document's output
    write_all(p.file("out/final.png"), hostile_png(recipe_of_command("image.bake", {{"path", "art/sky.image.json"}})));
    const Json ok = p.ok("assets.regenerate", {{"path", "out/final.png"}});
    CHECK(ok["count"] == 1);
}

TEST_CASE("assets.regenerate from a picture: the arguments a recipe may carry are the ones its maker has, minus those "
          "that write more") {
    AssetsProject p;
    for (const std::string_view command : assets_detail::kPngRecipeMakers) {
        const CommandInfo* info = p.registry.info(std::string(command));
        REQUIRE_MESSAGE(info != nullptr, command);
        std::set<std::string> schema;
        for (const auto& [key, v] : info->inputSchema["properties"].items()) schema.insert(key);
        const assets_detail::PngRecipeKeys keys = assets_detail::png_recipe_keys(command);
        std::set<std::string> listed(keys.allowed.begin(), keys.allowed.end());
        listed.insert(keys.refused.begin(), keys.refused.end());
        CHECK_MESSAGE(listed == schema, command);
    }
    CHECK(assets_detail::png_recipe_keys("assets.animate_svg").refused == std::vector<std::string>{"layers", "prefab"});
}

// The pictures of the manifest whose recipe is made by `command`: every one must carry that recipe inside the file.
static std::vector<std::string> pictures_made_by(const AssetsProject& p, const std::string& command) {
    std::vector<std::string> out;
    const Json m = p.manifest();
    for (const auto& [path, entry] : m["assets"].items()) {
        if (path.size() < 4 || path.substr(path.size() - 4) != ".png") continue;
        const Json recipe = entry.contains("provenance") ? entry["provenance"].value("recipe", Json()) : Json();
        if (recipe.is_object() && recipe.value("command", std::string()) == command) out.push_back(path);
    }
    return out;
}

TEST_CASE("assets.inspect: the pictures of draw_capsules, image.bake and vector.to_rig carry their recipe too") {
    AssetsProject p;
    write_png(p.file("store/keyart.png"), make_image(1920, 1080, {120, 20, 20, 255}));
    p.ok("assets.draw_capsules", {{"keyArt", "store/keyart.png"}, {"stores", {"itch"}}, {"name", "Demo Game"}});
    const std::vector<std::string> capsules = pictures_made_by(p, "assets.draw_capsules");
    REQUIRE_FALSE(capsules.empty());
    for (const std::string& rel : capsules) carries_its_recipe(p, rel);

    write_all(p.file("assets/src/sky.image.json"),
              Json{{"width", 8},
                   {"height", 8},
                   {"output", "assets/art/sky.png"},
                   {"layers", Json::array({Json{{"kind", "fill"}, {"color", "#336699"}}})}}
                  .dump());
    p.ok("image.bake", {{"path", "assets/src/sky.image.json"}});
    carries_its_recipe(p, "assets/art/sky.png");

    write_all(p.file("assets/art/hero.svg"),
              "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 200 200\">"
              "<g id=\"leg_l\"><rect x=\"75\" y=\"150\" width=\"20\" height=\"45\" fill=\"#336\"/></g>"
              "<g id=\"leg_r\"><rect x=\"105\" y=\"150\" width=\"20\" height=\"45\" fill=\"#336\"/></g>"
              "<g id=\"torso\"><rect x=\"68\" y=\"80\" width=\"64\" height=\"75\" rx=\"10\" fill=\"#a33\"/>"
              "<g id=\"head\"><circle cx=\"100\" cy=\"50\" r=\"28\" fill=\"#fc9\"/></g></g></svg>");
    p.ok("vector.to_rig", {{"source", "assets/art/hero.svg"}, {"pixelsPerUnit", 4}});
    const std::vector<std::string> rigs = pictures_made_by(p, "vector.to_rig");
    REQUIRE_FALSE(rigs.empty());
    for (const std::string& rel : rigs) carries_its_recipe(p, rel);
}

// ---- who made a file is not taken from a picture ----

TEST_CASE("assets.regenerate: `ai`, `author` and `license` of a recipe inside a picture are dropped, and the warning "
          "names them") {
    AssetsProject p;
    write_all(p.file("assets/art/coin.svg"), kSvg);
    write_all(p.file("assets/art/claim.png"),
              hostile_png(recipe_of_command("assets.rasterize_svg", {{"path", "assets/art/claim.png"},
                                                                     {"source", "assets/art/coin.svg"},
                                                                     {"width", 16},
                                                                     {"ai", false},
                                                                     {"author", "Somebody Else"},
                                                                     {"license", "CC-BY-4.0"}})));
    const Json r = p.ok("assets.regenerate", {{"path", "assets/art/claim.png"}});
    CHECK(r["count"] == 1);
    CHECK(has_warning(r, "`ai`, `author`, `license`"));
    CHECK(has_warning(r, "ignored"));
    const Json entry = p.manifest()["assets"]["assets/art/claim.png"];
    CHECK(entry["provenance"]["ai"] == true);  // the maker's default (an unknown origin counts as AI), not the claim
    CHECK(entry["provenance"].value("author", std::string()) != "Somebody Else");
    CHECK(entry["provenance"].value("license", std::string()) != "CC-BY-4.0");
    // the recipe the maker wrote back carries none of the three either
    CHECK(entry["provenance"]["recipe"]["args"].value("author", std::string()) != "Somebody Else");
    CHECK(entry["provenance"]["recipe"]["args"].value("license", std::string()) != "CC-BY-4.0");
    CHECK(entry["provenance"]["recipe"]["args"].value("ai", true) == true);

    // a recipe with none of them says nothing about it
    write_all(p.file("assets/art/plain.png"),
              hostile_png(recipe_of_command(
                  "assets.rasterize_svg",
                  {{"path", "assets/art/plain.png"}, {"source", "assets/art/coin.svg"}, {"width", 16}})));
    CHECK_FALSE(has_warning(p.ok("assets.regenerate", {{"path", "assets/art/plain.png"}}), "ignored"));
}

TEST_CASE("assets.regenerate: an icon recipe with ./ paths is the same file as without them, not a refusal") {
    AssetsProject p;
    const Json layers =
        Json::array({Json{{"type", "circle"}, {"x", 50}, {"y", 50}, {"radius", 30}, {"fill", "#ffcc44"}}});
    // the icon asked for is the one the recipe names, written with ./ and the foreground too
    write_all(
        p.file("assets/ic.png"),
        hostile_png(recipe_of_command("assets.draw_icon", {{"path", "./assets/ic.png"},
                                                           {"foreground", "./assets/ic_fg.png"},
                                                           {"background", {{"shape", "rounded"}, {"color", "#223355"}}},
                                                           {"layers", layers}})));
    const CommandResult r = p.call("assets.regenerate", {{"path", "assets/ic.png"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(std::filesystem::exists(p.file("assets/ic_fg.png")));
    // the foreground the recipe would write, named with ./, may not replace a file that exists
    write_all(p.file("assets/other_fg.png"), "mine");
    write_all(p.file("assets/ic2.png"),
              hostile_png(recipe_of_command(
                  "assets.draw_icon",
                  {{"path", "./assets/ic2.png"}, {"foreground", "./assets/./other_fg.png"}, {"layers", layers}})));
    refused(p, "assets/ic2.png", "assets/other_fg.png", "mine", "/args/foreground");
}

TEST_CASE("assets.regenerate: a draw_icon recipe leaves factoria.json as it is when the icon is already set") {
    AssetsProject p;
    const std::string settings =
        R"({ "name": "Icon Game", "icon": "assets/icon.png", "export": { "android": { "adaptiveIcon": { "foreground": "assets/icon_fg.png" } } } })";
    write_all(p.file("factoria.json"), settings);
    const Json spec = Json::parse(
        R"({"background":{"shape":"rounded","color":"#223355"},"layers":[{"type":"circle","x":50,"y":50,"radius":30,"fill":"#ffcc44"}]})");
    const Json made = p.ok("assets.draw_icon", spec);
    CHECK(made.value("factoriaJsonUpdated", false) == false);
    CHECK(read_all(p.file("factoria.json")) == settings);
    const std::string icon = read_all(p.file("assets/icon.png"));
    std::filesystem::remove(p.file("assets/icon.png"));
    const Json again = p.ok("assets.regenerate", {{"path", "assets/icon.png"}});
    CHECK(again["count"] == 1);
    CHECK(read_all(p.file("factoria.json")) == settings);
    CHECK(read_all(p.file("assets/icon.png")) == icon);
}

// ---- image.tileset.extract: its sheet carries the recipe, and the tilemap file is judged like any other it writes ----

namespace {

// 8 x 4: a red tile and a green one, for tileSize 4.
void write_two_tile_picture(const AssetsProject& p, const std::string& rel) {
    Image img = make_image(8, 4, {255, 0, 0, 255});
    for (int y = 0; y < 4; ++y)
        for (int x = 4; x < 8; ++x) {
            std::uint8_t* px = &img.rgba[(std::size_t(y) * 8 + x) * 4];
            px[0] = 0;
            px[1] = 255;
        }
    write_png(p.file(rel), img);
}

Json extract_args() {
    return Json{{"image", "assets/art/mock.png"},
                {"tileSize", Json::array({4, 4})},
                {"tilemap", "assets/art/mock.tilemap.json"}};
}

}  // namespace

TEST_CASE("image.tileset.extract: the sheet carries the recipe, and assets.regenerate remakes it and the tilemap from "
          "the picture alone") {
    AssetsProject p;
    write_two_tile_picture(p, "assets/art/mock.png");
    const Json r = p.ok("image.tileset.extract", extract_args());
    CHECK(r["tileset"] == "assets/art/mock_tiles.png");
    carries_its_recipe(p, "assets/art/mock_tiles.png");
    CHECK(recipe_in_manifest(p, "assets/art/mock_tiles.png")["command"] == "image.tileset.extract");

    const std::string sheet = read_all(p.file("assets/art/mock_tiles.png"));
    const std::string map = read_all(p.file("assets/art/mock.tilemap.json"));
    // assets.json forgets the sheet: the recipe inside it makes both files again, to the same bytes
    write_all(p.file("assets.json"), Json{{"format", "factoria.assets/1"}, {"assets", Json::object()}}.dump(2));
    const Json again = p.ok("assets.regenerate", {{"path", "assets/art/mock_tiles.png"}});
    CHECK(again["count"] == 1);
    CHECK(has_warning(again, "text chunk"));
    CHECK(read_all(p.file("assets/art/mock_tiles.png")) == sheet);
    CHECK(read_all(p.file("assets/art/mock.tilemap.json")) == map);
}

TEST_CASE(
    "image.tileset.extract: a recipe inside a picture may not replace a tilemap file that is not this command's") {
    AssetsProject p;
    write_two_tile_picture(p, "assets/art/mock.png");
    p.ok("image.tileset.extract", extract_args());
    const std::string sheet = read_all(p.file("assets/art/mock_tiles.png"));

    // the tilemap file was written by hand since: no `extractedBy` mark, so the picture may not replace it
    const std::string mine = R"({"tiles":[[1,2]],"mine":true})";
    write_all(p.file("assets/art/mock.tilemap.json"), mine);
    write_all(p.file("assets.json"), Json{{"format", "factoria.assets/1"}, {"assets", Json::object()}}.dump(2));
    refused(p, "assets/art/mock_tiles.png", "assets/art/mock.tilemap.json", mine, "/args/tilemap");
    CHECK(read_all(p.file("assets/art/mock_tiles.png")) == sheet);

    // another file as the tilemap (a project document), named by a hostile picture
    write_all(p.file("factoria.json"), R"({"name":"mine"})");
    write_all(p.file("assets/art/x_tiles.png"),
              hostile_png(recipe_of_command("image.tileset.extract", {{"image", "assets/art/mock.png"},
                                                                      {"tileSize", Json::array({4, 4})},
                                                                      {"tilemap", "factoria.json"},
                                                                      {"out", "assets/art/x_tiles.png"}})));
    refused(p, "assets/art/x_tiles.png", "factoria.json", R"({"name":"mine"})", "/args/tilemap");
    // a sheet the recipe names another path for
    write_all(p.file("assets/art/y_tiles.png"),
              hostile_png(recipe_of_command("image.tileset.extract", {{"image", "assets/art/mock.png"},
                                                                      {"tileSize", Json::array({4, 4})},
                                                                      {"out", "assets/art/sheet_of_other.png"}})));
    refused(p, "assets/art/y_tiles.png", "factoria.json", R"({"name":"mine"})", "/args/out");
    // an argument the command does not have
    write_all(p.file("assets/art/z_tiles.png"),
              hostile_png(recipe_of_command("image.tileset.extract", {{"image", "assets/art/mock.png"},
                                                                      {"tileSize", Json::array({4, 4})},
                                                                      {"out", "assets/art/z_tiles.png"},
                                                                      {"unknown", 1}})));
    refused(p, "assets/art/z_tiles.png", "factoria.json", R"({"name":"mine"})", "/args/unknown");
    // a new file outside assets/ (settings, sources, a hidden folder): a picture's recipe only writes game assets
    for (const char* outside : {"src/new.tilemap.json", ".vscode/settings.json"}) {
        write_all(p.file("assets/art/w_tiles.png"),
                  hostile_png(recipe_of_command("image.tileset.extract", {{"image", "assets/art/mock.png"},
                                                                          {"tileSize", Json::array({4, 4})},
                                                                          {"tilemap", outside},
                                                                          {"out", "assets/art/w_tiles.png"}})));
        refused(p, "assets/art/w_tiles.png", "factoria.json", R"({"name":"mine"})", "/args/tilemap");
        CHECK_FALSE(std::filesystem::exists(p.file(outside)));
    }
}
