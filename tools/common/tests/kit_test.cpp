// kit.random, kit.check and kit.compose (frames mode) and the *.kit.json check of project.validate
// (docs/animation/ANIMATION_KITS.md, "Commands").
#include <doctest.h>

#include <filesystem>
#include <functional>

#include "asset_test_helpers.h"
#include "fa/scene/character_kit.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

// 16x4 pictures: four frames of 4x4 in a row, clips idle (frames 0-1) and walk (2-3).
const Json kSheet = Json::parse(R"({"columns":4,"rows":1,"frameWidth":4,"frameHeight":4,"frames":4,"clips":[
  {"name":"idle","firstFrame":0,"lastFrame":1,"fps":6,"loop":true},
  {"name":"walk","firstFrame":2,"lastFrame":3,"fps":10,"loop":true}]})");

const char* kKit = R"({"format":"factoria.kit/1","mode":"frames","sheet":"assets/body.png",
  "slots":[{"id":"body","order":0,"required":true},{"id":"top","order":2},{"id":"hair","order":3},{"id":"hat","order":4}],
  "items":[
    {"id":"body_a","slot":"body","sheet":"assets/body.png"},
    {"id":"shirt","slot":"top","sheet":"assets/shirt.png",
     "ramps":{"red":["#200000","#a02020","#ff8080"],"blue":["#000020","#2020a0","#8080ff"]}},
    {"id":"hair_short","slot":"hair","sheet":"assets/hair.png",
     "ramps":{"brown":["#2b1a10","#a8743a"],"black":["#050505","#3a3a3a"]}},
    {"id":"helmet","slot":"hat","sheet":"assets/helmet.png","hides":["hair"]}]})";

// The art: the body fills the sheet; the shirt has a white pixel, a black one and a half transparent white one; the hair covers the
// shirt's white pixel with a dark grey one; the helmet has one pixel.
void write_art(const AssetsProject& p) {
    Image body = make_image(16, 4, {200, 150, 100, 255});
    Image shirt = make_image(16, 4);
    fill_rect(shirt, 1, 1, 1, 1, {255, 255, 255, 255});
    fill_rect(shirt, 2, 1, 1, 1, {0, 0, 0, 255});
    fill_rect(shirt, 0, 2, 1, 1, {255, 255, 255, 128});
    Image hair = make_image(16, 4);
    fill_rect(hair, 1, 1, 1, 1, {50, 50, 50, 255});
    Image helmet = make_image(16, 4);
    fill_rect(helmet, 3, 3, 1, 1, {10, 200, 10, 255});
    write_png(p.file("assets/body.png"), body);
    write_png(p.file("assets/shirt.png"), shirt);
    write_png(p.file("assets/hair.png"), hair);
    write_png(p.file("assets/helmet.png"), helmet);
    write_all(p.file("assets/kits/hero.kit.json"), kKit);
}

// assets.json with the sheet entry of every picture (the same grid and clips); `edit` may change it before it is written.
void write_manifest(const AssetsProject& p, const std::function<void(Json&)>& edit = {}) {
    Json assets = Json::object();
    for (const char* name : {"body", "shirt", "hair", "helmet"})
        assets[std::string("assets/") + name + ".png"] = Json::object({{"sheet", kSheet}});
    Json m = Json::object({{"format", "factoria.assets/1"}, {"assets", assets}});
    if (edit) edit(m);
    write_all(p.file("assets.json"), m.dump(2));
}

struct KitProject : AssetsProject {
    KitProject() {
        write_art(*this);
        write_manifest(*this);
    }
};

const Json* find_problem(const Json& list, const std::string& pointer, const std::string& text = {}) {
    for (const Json& i : list)
        if (i["pointer"] == pointer && i["message"].get<std::string>().find(text) != std::string::npos) return &i;
    return nullptr;
}

}  // namespace

TEST_CASE(
    "kit.random: the same seed gives the same character, a count gives consecutive seeds, errors name the pointer") {
    KitProject p;
    const Json a = p.ok("kit.random", {{"kit", "assets/kits/hero.kit.json"}, {"seed", 7}});
    const Json b = p.ok("kit.random", {{"kit", "assets/kits/hero.kit.json"}, {"seed", 7}});
    CHECK(a["appearance"] == b["appearance"]);
    CHECK(a["layers"] == b["layers"]);
    CHECK(a["appearance"]["seed"] == 7);
    CHECK(a["layers"].size() >= 1);
    CHECK(a["layers"][0]["slot"] == "body");
    const Json many = p.ok("kit.random", {{"kit", "assets/kits/hero.kit.json"}, {"seed", 7}, {"count", 3}});
    REQUIRE(many["appearances"].size() == 3);
    CHECK(many["appearances"][0]["appearance"] == a["appearance"]);
    CHECK(many["appearances"][2]["seed"] == 9);

    CommandResult bad = p.call("kit.random", {{"kit", "assets/kits/none.kit.json"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["code"] == "not_found");
    bad = p.call("kit.random", {{"kit", "assets/kits/hero.json"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/kit") != std::string::npos);
    bad = p.call("kit.random", {{"kit", "assets/kits/hero.kit.json"}, {"count", 99}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/count") != std::string::npos);
}

TEST_CASE("kit.check: a clean kit has no problems and no warnings") {
    KitProject p;
    const Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
    CHECK(r["ok"] == true);
    CHECK(r["mode"] == "frames");
    CHECK(r["problems"].empty());
    CHECK(r["warnings"].empty());
    CHECK(r["items"] == 4);
    CHECK(r["slots"] == 4);
}

TEST_CASE("kit.check: a missing picture, a different grid, missing clips and frames, and art outside a ramp") {
    KitProject p;
    // item 1 (shirt): no walk clip; item 2 (hair): a grid of 2 columns; item 3 (helmet): the picture is gone
    write_manifest(p, [](Json& m) {
        Json shirt = kSheet;
        shirt["clips"] = Json::array({shirt["clips"][0]});
        m["assets"]["assets/shirt.png"]["sheet"] = shirt;
        Json hair = kSheet;
        hair["columns"] = 2;
        hair["rows"] = 2;
        hair["frameWidth"] = 8;
        hair["frameHeight"] = 2;
        hair["clips"] = Json::array();
        m["assets"]["assets/hair.png"]["sheet"] = hair;
    });
    stdfs::remove(p.file("assets/helmet.png"));
    const Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
    CHECK(r["ok"] == false);
    const Json* clip = find_problem(r["problems"], "/items/1/sheet", "no clip 'walk'");
    REQUIRE(clip);
    CHECK(clip->at("message").get<std::string>().find("shirt") != std::string::npos);
    CHECK(clip->at("message").get<std::string>().find("frames 2-3") != std::string::npos);
    CHECK_FALSE(clip->at("hint").get<std::string>().empty());
    const Json* grid = find_problem(r["problems"], "/items/2/sheet", "grid");
    REQUIRE(grid);
    CHECK(grid->at("message").get<std::string>().find("hair_short") != std::string::npos);
    const Json* gone = find_problem(r["problems"], "/items/3/sheet", "does not exist");
    REQUIRE(gone);
    CHECK(gone->at("message").get<std::string>().find("helmet") != std::string::npos);
    CHECK(r["problems"].size() == 3);
}

TEST_CASE(
    "kit.check: fewer frames than the base sheet, a clip with other frames, and colour art with ramps is a warning") {
    KitProject p;
    write_manifest(p, [](Json& m) {
        Json shirt = kSheet;
        shirt["frames"] = 2;
        shirt["clips"][1]["firstFrame"] = 1;
        m["assets"]["assets/shirt.png"]["sheet"] = shirt;
    });
    Image hair = make_image(16, 4);
    fill_rect(hair, 1, 1, 1, 1, {250, 20, 20, 255});  // red: not grey, and not a colour of the brown or the black ramp
    write_png(p.file("assets/hair.png"), hair);
    const Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
    CHECK_FALSE(r["ok"].get<bool>());
    const Json* frames = find_problem(r["problems"], "/items/1/sheet", "2 frames");
    REQUIRE(frames);
    CHECK(frames->at("message").get<std::string>().find("frames 2-3 are missing") != std::string::npos);
    CHECK(find_problem(r["problems"], "/items/1/sheet", "clip 'walk'"));
    REQUIRE(r["warnings"].size() == 1);
    CHECK(r["warnings"][0]["pointer"] == "/items/2/sheet");
    CHECK(r["warnings"][0]["message"].get<std::string>().find("odd colours") != std::string::npos);
    // art in the colours of one ramp is fine, and so is grey art
    Image tinted = make_image(16, 4);
    fill_rect(tinted, 1, 1, 1, 1, {0x2b, 0x1a, 0x10, 255});
    fill_rect(tinted, 2, 1, 1, 1, {0xa8, 0x74, 0x3a, 255});
    write_png(p.file("assets/hair.png"), tinted);
    CHECK(p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}})["warnings"].empty());
}

TEST_CASE("kit.check: a rig kit names the parts that are not bones, with a did you mean") {
    KitProject p;
    write_all(p.file("prefabs/doll.prefab.json"),
              R"({"format":"factoria.prefab/1","entity":{"name":"doll","children":[
    {"name":"torso","components":{"Bone2D":{"length":1}},"children":[{"name":"head","components":{"Bone2D":{"length":1}}}]}]}})");
    write_all(p.file("assets/kits/doll.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
      "slots":[{"id":"body","required":true}],
      "items":[{"id":"b","slot":"body","parts":{"torso":"assets/body.png","hed":"assets/body.png","head":"assets/nothing.png"}}]})");
    const Json r = p.ok("kit.check", {{"path", "assets/kits/doll.kit.json"}});
    CHECK(r["mode"] == "rig");
    const Json* bone = find_problem(r["problems"], "/items/0/parts/hed", "not a bone");
    REQUIRE(bone);
    CHECK(bone->at("hint").get<std::string>().find("head") != std::string::npos);
    CHECK(find_problem(r["problems"], "/items/0/parts/head", "does not exist"));
    CHECK(r["problems"].size() == 2);
}

TEST_CASE("kit.check: a kit that does not parse lists the parser's problems with their pointers") {
    KitProject p;
    write_all(p.file("assets/kits/bad.kit.json"),
              R"({"format":"factoria.kit/1","mode":"frames","sheet":"assets/body.png",
      "slots":[{"id":"body"}],"items":[{"id":"a","slot":"bdy","sheet":"assets/body.png"}]})");
    const Json r = p.ok("kit.check", {{"path", "assets/kits/bad.kit.json"}});
    CHECK_FALSE(r["ok"].get<bool>());
    CHECK(find_problem(r["problems"], "/items/0/slot"));
    CHECK(r["mode"].is_null());
}

TEST_CASE("kit.compose: layers stack in slot order, the ramp gives exact colours, hides drops the hair") {
    KitProject p;
    const Json r = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                        {"items", {{"top", "shirt"}, {"hair", "hair_short"}}},
                                        {"ramps", {{"top", "red"}, {"hair", "brown"}}},
                                        {"out", "assets/hero_red.png"}});
    CHECK(r["layers"].size() == 3);
    CHECK(r["layers"][0]["slot"] == "body");
    CHECK(r["layers"][1]["slot"] == "top");
    CHECK(r["layers"][2]["slot"] == "hair");
    const Image img = read_png(p.file("assets/hero_red.png"));
    CHECK(img.width == 16);
    CHECK(img.height == 4);
    CHECK(get(img, 0, 0) == Rgba{200, 150, 100, 255});  // the body alone
    // the shirt's black pixel is the first colour of the red ramp, exactly (the white one is under the hair)
    CHECK(get(img, 2, 1) == Rgba{0x20, 0x00, 0x00, 255});
    // the hair is in front of the shirt: dark grey (L about 0.32) is the first colour of the brown ramp
    CHECK(get(img, 1, 1) == Rgba{0x2b, 0x1a, 0x10, 255});
    // the half transparent white pixel: the last colour of the ramp keeps its alpha and goes over the body, in integers
    CHECK(get(img, 0, 2) == Rgba{228, 139, 114, 255});
    CHECK(r["sheet"]["clips"].size() == 2);

    // the same pixels with the other ramp, and without hair: the white pixel of the shirt shows
    p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                         {"items", {{"top", "shirt"}}},
                         {"ramps", {{"top", "blue"}}},
                         {"out", "assets/hero_blue.png"}});
    const Image blue = read_png(p.file("assets/hero_blue.png"));
    CHECK(get(blue, 1, 1) == Rgba{0x80, 0x80, 0xff, 255});
    CHECK(get(blue, 2, 1) == Rgba{0x00, 0x00, 0x20, 255});

    // the helmet hides the hair: the shirt's white pixel is not covered, and the helmet pixel is in front
    const Json hidden = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                             {"items", {{"top", "shirt"}, {"hair", "hair_short"}, {"hat", "helmet"}}},
                                             {"ramps", {{"top", "red"}}},
                                             {"out", "assets/hero_helmet.png"}});
    CHECK(hidden["hidden"] == Json::array({"hair"}));
    CHECK(hidden["layers"].size() == 3);
    const Image helmet = read_png(p.file("assets/hero_helmet.png"));
    CHECK(get(helmet, 1, 1) == Rgba{0xff, 0x80, 0x80, 255});
    CHECK(get(helmet, 3, 3) == Rgba{10, 200, 10, 255});
}

TEST_CASE("kit.compose: the sheet entry has the clips of the base sheet, the provenance is kind kit, the seed makes a "
          "character") {
    KitProject p;
    const Json r =
        p.ok("kit.compose",
             {{"kit", "assets/kits/hero.kit.json"}, {"random", true}, {"seed", 5}, {"out", "assets/rnd.png"}});
    const Json m = p.manifest();
    const Json& e = m["assets"]["assets/rnd.png"];
    CHECK(e["sheet"] == kSheet);
    CHECK(e["provenance"]["kind"] == "kit");
    CHECK(e["provenance"]["origin"] == "original");
    CHECK(e["provenance"]["ai"] == false);
    CHECK(e["provenance"]["recipe"]["command"] == "kit.compose");
    // the appearance is the one kit.random gives for the seed
    const Json random = p.ok("kit.random", {{"kit", "assets/kits/hero.kit.json"}, {"seed", 5}});
    CHECK(r["appearance"] == random["appearance"]);
    CHECK(r["layers"] == random["layers"]);
    // an override of the random choice
    const Json over = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                           {"random", true},
                                           {"seed", 5},
                                           {"items", {{"hat", "helmet"}}},
                                           {"out", "assets/rnd2.png"}});
    CHECK(over["appearance"]["items"]["hat"] == "helmet");
}

TEST_CASE("kit.compose: the recipe has the resolved appearance and assets.regenerate gives the same bytes") {
    KitProject p;
    p.ok("kit.compose",
         {{"kit", "assets/kits/hero.kit.json"}, {"random", true}, {"seed", 11}, {"out", "assets/rnd.png"}});
    const Json recipe = p.manifest()["assets"]["assets/rnd.png"]["provenance"]["recipe"];
    const Json& args = recipe["args"];
    CHECK(args["kit"] == "assets/kits/hero.kit.json");
    CHECK(args["out"] == "assets/rnd.png");
    CHECK(args["seed"] == 11);
    CHECK(args.contains("items"));
    CHECK(args.contains("ramps"));
    CHECK_FALSE(args.contains("random"));
    CHECK_FALSE(args.contains("overwrite"));
    CHECK(recipe["inputs"].size() >= 2);
    const std::string original = read_all(p.file("assets/rnd.png"));
    write_all(p.file("assets/rnd.png"), "spoiled");
    const Json r = p.ok("assets.regenerate", {{"path", "assets/rnd.png"}});
    CHECK(r["count"] == 1);
    CHECK(read_all(p.file("assets/rnd.png")) == original);
}

TEST_CASE("kit.compose: undo restores the old picture and entry, or deletes the new ones") {
    KitProject p;
    const Json first = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                            {"items", {{"top", "shirt"}}},
                                            {"ramps", {{"top", "red"}}},
                                            {"out", "assets/hero.png"}});
    const std::string bytes = read_all(p.file("assets/hero.png"));
    const Json entry = p.manifest()["assets"]["assets/hero.png"];
    const Json second = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                             {"items", {{"top", "shirt"}}},
                                             {"ramps", {{"top", "blue"}}},
                                             {"out", "assets/hero.png"},
                                             {"overwrite", true}});
    CHECK(read_all(p.file("assets/hero.png")) != bytes);
    const Json undone = p.ok(second["undo"]["command"].get<std::string>(), second["undo"]["args"]);
    CHECK(undone["restored"] == true);
    CHECK(read_all(p.file("assets/hero.png")) == bytes);
    CHECK(p.manifest()["assets"]["assets/hero.png"] == entry);
    // the undo of the undo redoes it
    p.ok(undone["undo"]["command"].get<std::string>(), undone["undo"]["args"]);
    CHECK(read_all(p.file("assets/hero.png")) != bytes);
    // undoing the first call deletes the picture and its entry
    const Json gone = p.ok(first["undo"]["command"].get<std::string>(), first["undo"]["args"]);
    CHECK(gone["deleted"] == true);
    CHECK_FALSE(p.exists("assets/hero.png"));
    CHECK_FALSE(p.manifest()["assets"].contains("assets/hero.png"));
}

TEST_CASE("kit.compose: errors name the pointer and say how to fix; a rig kit has no sheet") {
    KitProject p;
    const Json base = {{"kit", "assets/kits/hero.kit.json"}, {"out", "assets/x.png"}};
    auto with = [&](const char* key, const Json& v) {
        Json a = base;
        a[key] = v;
        return p.call("kit.compose", a);
    };
    CommandResult r = with("items", {{"tops", "shirt"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/items/tops") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("top") != std::string::npos);  // did you mean
    r = with("items", {{"top", "helmet"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/items/top") != std::string::npos);
    r = with("ramps", {{"top", "red"}});  // the slot is empty
    CHECK_FALSE(r.ok);
    r = with("items", {{"top", "shirt"}});
    REQUIRE(r.ok);
    r = with("ramps", {{"hair", "brown"}});
    CHECK_FALSE(r.ok);
    r = with("as", "gif");
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/as") != std::string::npos);
    r = p.call("kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"out", "assets/x.png"}});
    CHECK_FALSE(r.ok);  // exists
    CHECK(r.error["code"] == "exists");
    r = p.call("kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"out", "assets/x.gif"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/out") != std::string::npos);
    write_all(p.file("assets/kits/doll.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
      "slots":[{"id":"body","required":true}],"items":[{"id":"b","slot":"body","parts":{"torso":"assets/body.png"}}]})");
    r = p.call("kit.compose", {{"kit", "assets/kits/doll.kit.json"}, {"out", "assets/y.png"}});
    CHECK_FALSE(r.ok);  // a rig kit has no sheet
    CHECK(r.error["message"].get<std::string>().find("/as") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("use as: \"prefab\"") != std::string::npos);
    // an item of another size
    write_png(p.file("assets/shirt.png"), make_image(8, 4));
    r = p.call("kit.compose",
               {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", "assets/z.png"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("shirt") != std::string::npos);
    CHECK_FALSE(p.exists("assets/z.png"));
}

TEST_CASE("project.validate: a kit with a missing picture is an error with the pointer, art outside a ramp a warning") {
    TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    Image body = make_image(16, 4, {200, 150, 100, 255});
    write_png(dir / "assets/body.png", body);
    Image hair = make_image(16, 4);
    fill_rect(hair, 1, 1, 1, 1, {250, 20, 20, 255});
    write_png(dir / "assets/hair.png", hair);
    write_all(dir / "assets/kits/hero.kit.json", kKit);
    Json m = Json::object({{"format", "factoria.assets/1"}, {"assets", Json::object()}});
    for (const char* name : {"body", "hair"}) m["assets"][std::string("assets/") + name + ".png"]["sheet"] = kSheet;
    write_all(dir / "assets.json", m.dump(2));
    const ValidationReport r = validate_project(dir.string());
    bool gone = false, warned = false;
    for (const ValidationIssue& i : r.errors)
        if (i.file == "assets/kits/hero.kit.json" && i.pointer == "/items/1/sheet" &&
            i.message.find("shirt") != std::string::npos)
            gone = true;
    for (const ValidationIssue& i : r.warnings)
        if (i.file == "assets/kits/hero.kit.json" && i.pointer == "/items/2/sheet") warned = true;
    CHECK(gone);
    CHECK(warned);
    CHECK_FALSE(r.ok);
}

namespace {
std::string replace_text(std::string s, const std::string& from, const std::string& to) {
    const std::size_t at = s.find(from);
    REQUIRE(at != std::string::npos);
    return s.replace(at, from.size(), to);
}
}  // namespace

TEST_CASE("kit: an absolute path or one that leaves the project is a problem with its pointer, never a crash") {
    KitProject p;
    for (const char* bad : {"/assets/body.png", "../outside.png"}) {
        write_all(p.file("assets/kits/hero.kit.json"),
                  replace_text(kKit, "\"assets/shirt.png\"", std::string("\"") + bad + "\""));
        const Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
        const Json* item = find_problem(r["problems"], "/items/1/sheet", "not inside the project");
        REQUIRE(item);
        CHECK(item->at("hint").get<std::string>().find("relative to the project") != std::string::npos);
        const ValidationReport v = validate_project(p.dir);
        bool found = false;
        for (const ValidationIssue& i : v.errors)
            if (i.pointer == "/items/1/sheet" && i.message.find("not inside the project") != std::string::npos)
                found = true;
        CHECK(found);
        const CommandResult c =
            p.call("kit.compose",
                   {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", "assets/x.png"}});
        CHECK_FALSE(c.ok);
        CHECK(c.error["message"].get<std::string>().find("not inside the project") != std::string::npos);
    }
    // the base sheet
    write_all(p.file("assets/kits/hero.kit.json"),
              replace_text(kKit, "\"sheet\":\"assets/body.png\",\n", "\"sheet\":\"/assets/body.png\",\n"));
    Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
    CHECK(find_problem(r["problems"], "/sheet", "not inside the project"));
    CHECK(validate_project(p.dir).errors.size() >= 1);
    // rig mode: the prefab and a part
    write_all(p.file("assets/kits/doll.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"/prefabs/doll.prefab.json",
      "slots":[{"id":"body","required":true}],"items":[{"id":"b","slot":"body","parts":{"torso":"assets/body.png"}}]})");
    r = p.ok("kit.check", {{"path", "assets/kits/doll.kit.json"}});
    CHECK(find_problem(r["problems"], "/rig", "not inside the project"));
    write_all(p.file("assets/kits/doll.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
      "slots":[{"id":"body","required":true}],"items":[{"id":"b","slot":"body","parts":{"torso":"../x.png"}}]})");
    write_all(
        p.file("prefabs/doll.prefab.json"),
        R"({"format":"factoria.prefab/1","entity":{"name":"doll","children":[{"name":"torso","components":{"Bone2D":{"length":1}}}]}})");
    r = p.ok("kit.check", {{"path", "assets/kits/doll.kit.json"}});
    CHECK(find_problem(r["problems"], "/items/0/parts/torso", "not inside the project"));
    CHECK(validate_project(p.dir).errors.size() >= 1);
}

TEST_CASE("kit.compose: `out` that is a picture of the kit is refused, overwrite keeps license, notes and author") {
    KitProject p;
    for (const char* in : {"assets/body.png", "assets/BODY.png", "assets/shirt.png"}) {
        const CommandResult r = p.call(
            "kit.compose",
            {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", in}, {"overwrite", true}});
        CHECK_FALSE(r.ok);
        CHECK(r.error["message"].get<std::string>().find("pictures the kit is made of") != std::string::npos);
    }
    p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"out", "assets/hero2.png"}});
    Json m = p.manifest();
    m["assets"]["assets/hero2.png"]["provenance"]["license"] = "CC0";
    m["assets"]["assets/hero2.png"]["provenance"]["author"] = "me";
    m["assets"]["assets/hero2.png"]["provenance"]["notes"] = "my notes";
    write_all(p.file("assets.json"), m.dump(2));
    p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                         {"items", {{"top", "shirt"}}},
                         {"out", "assets/hero2.png"},
                         {"overwrite", true}});
    const Json prov = p.manifest()["assets"]["assets/hero2.png"]["provenance"];
    CHECK(prov["license"] == "CC0");
    CHECK(prov["author"] == "me");
    CHECK(prov["notes"] == "my notes");
    CHECK(prov["kind"] == "kit");
}

TEST_CASE("kit.restore: a picture that is not a PNG, bad base64 and a path that is not .png are refused with a "
          "teaching error") {
    KitProject p;
    CommandResult r =
        p.call("kit.restore", {{"path", "assets/x.png"}, {"png", "!!!not base64!!!"}, {"entry", nullptr}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/png") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("undo") != std::string::npos);
    r = p.call("kit.restore",
               {{"path", "assets/x.png"}, {"png", "aGVsbG8gd29ybGQ="}, {"entry", nullptr}});  // "hello world"
    CHECK_FALSE(r.ok);
    CHECK_FALSE(p.exists("assets/x.png"));
    r = p.call("kit.restore", {{"path", "assets/x.txt"}, {"png", nullptr}, {"entry", nullptr}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find(".png") != std::string::npos);
}

TEST_CASE("kit.check: an item picture of another size than the base sheet is a problem, though the grid matches") {
    KitProject p;
    write_png(p.file("assets/shirt.png"), make_image(16, 8));
    const Json r = p.ok("kit.check", {{"path", "assets/kits/hero.kit.json"}});
    CHECK(find_problem(r["problems"], "/items/1/sheet", "16x8 px"));
    const CommandResult c = p.call(
        "kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", "assets/x.png"}});
    CHECK_FALSE(c.ok);
}

TEST_CASE("kit.compose: regenerate after the kit changes, stale after a picture changes, ai comes from an AI input") {
    KitProject p;
    write_manifest(p, [](Json& m) {
        m["assets"]["assets/shirt.png"]["provenance"] = Json::object({{"origin", "generated"}, {"ai", true}});
    });
    p.ok("kit.compose",
         {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", "assets/hero.png"}});
    CHECK(p.manifest()["assets"]["assets/hero.png"]["provenance"]["ai"] == true);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    write_png(p.file("assets/shirt.png"), make_image(16, 4, {1, 2, 3, 255}));
    CHECK(p.ok("assets.regenerate", {{"stale", true}, {"dryRun", true}})["count"] == 1);
    // the kit no longer has the shirt
    write_all(p.file("assets/kits/hero.kit.json"), replace_text(kKit, "\"id\":\"shirt\"", "\"id\":\"jersey\""));
    const CommandResult r = p.call("assets.regenerate", {{"path", "assets/hero.png"}});
    const std::string text = r.ok ? r.result.dump() : r.error.dump();
    CHECK(text.find("shirt") != std::string::npos);
    CHECK(text.find("/items/top") != std::string::npos);
}

namespace {

// A rig kit: the prefab has the bones torso and head (each with its `_art` sprite) and arm (not dressed by any item).
struct RigKitProject : KitProject {
    RigKitProject() {
        write_all(file("prefabs/doll.prefab.json"),
                  R"({"format":"factoria.prefab/1","entity":{"name":"doll","children":[
 {"name":"torso","components":{"Bone2D":{"length":1}},"children":[
   {"name":"head","components":{"Bone2D":{"length":1}},"children":[
     {"name":"head_art","components":{"Sprite":{"texture":"assets/head_orig.png","size":[1,1],"pivot":[0.5,0.25]}}}]},
   {"name":"arm","components":{"Bone2D":{"length":1}},"children":[
     {"name":"arm_art","components":{"Sprite":{"texture":"assets/arm_orig.png"}}}]},
   {"name":"torso_art","components":{"Sprite":{"texture":"assets/torso_orig.png"}}}]}]}})");
        write_png(file("assets/torso.png"), make_image(4, 4, {10, 20, 30, 255}));
        write_png(file("assets/head.png"), make_image(4, 4, {200, 150, 100, 255}));
        Image hair = make_image(4, 4);
        fill_rect(hair, 1, 1, 1, 1, {50, 50, 50, 255});
        write_png(file("assets/hair4.png"), hair);
        Image helmet = make_image(4, 4);
        fill_rect(helmet, 3, 3, 1, 1, {10, 200, 10, 255});
        write_png(file("assets/helmet4.png"), helmet);
        write_all(file("assets/kits/doll.kit.json"),
                  R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
  "slots":[{"id":"body","order":0,"required":true},{"id":"hair","order":3},{"id":"hat","order":4}],
  "items":[
   {"id":"body_a","slot":"body","parts":{"torso":"assets/torso.png","head":"assets/head.png"}},
   {"id":"hair_a","slot":"hair","parts":{"head":"assets/hair4.png"},"ramps":{"brown":["#2b1a10","#a8743a"]}},
   {"id":"helmet","slot":"hat","parts":{"head":"assets/helmet4.png"},"hides":["hair"]}]})");
    }
};

const Json* prefab_entity(const Json& node, const std::string& name) {
    if (node.value("name", std::string()) == name) return &node;
    if (node.contains("children"))
        for (const Json& c : node["children"])
            if (const Json* hit = prefab_entity(c, name)) return hit;
    return nullptr;
}

Json read_prefab(const AssetsProject& p, const std::string& rel) {
    return parse_json(read_all(p.file(rel)), rel).value();
}

}  // namespace

TEST_CASE("kit.compose as prefab, mode frames: a prefab with a Sprite on the baked sheet and the clips of the base") {
    KitProject p;
    const Json r = p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"},
                                        {"items", {{"top", "shirt"}}},
                                        {"ramps", {{"top", "red"}}},
                                        {"as", "prefab"},
                                        {"out", "prefabs/hero.prefab.json"}});
    CHECK(r["written"] == Json::array({"prefabs/hero.png", "prefabs/hero.prefab.json"}));
    const Json doc = read_prefab(p, "prefabs/hero.prefab.json");
    const Json& comps = doc["entity"]["components"];
    CHECK(comps["Sprite"]["texture"] == "prefabs/hero.png");
    CHECK(comps["SpriteAnimator"]["clip"] == "idle");
    const Json m = p.manifest();
    CHECK(m["assets"]["prefabs/hero.png"]["sheet"] == kSheet);  // idle and walk, as the base
    CHECK(m["assets"]["prefabs/hero.prefab.json"]["provenance"]["recipe"]["command"] == "kit.compose");
    const Image img = read_png(p.file("prefabs/hero.png"));
    CHECK(get(img, 2, 1) == Rgba{0x20, 0x00, 0x00, 255});
    // the same recipe on both: regenerating either remakes both with the same bytes
    const std::string sheetBytes = read_all(p.file("prefabs/hero.png")),
                      prefabBytes = read_all(p.file("prefabs/hero.prefab.json"));
    write_all(p.file("prefabs/hero.png"), "spoiled");
    write_all(p.file("prefabs/hero.prefab.json"), "spoiled");
    p.ok("assets.regenerate", {{"path", "prefabs/hero.prefab.json"}});
    CHECK(read_all(p.file("prefabs/hero.png")) == sheetBytes);
    CHECK(read_all(p.file("prefabs/hero.prefab.json")) == prefabBytes);
    // the undo of a new file deletes both
    p.ok(r["undo"]["command"], r["undo"]["args"]);
    CHECK_FALSE(p.exists("prefabs/hero.png"));
    CHECK_FALSE(p.exists("prefabs/hero.prefab.json"));
    CHECK_FALSE(p.manifest()["assets"].contains("prefabs/hero.png"));
}

TEST_CASE(
    "kit.compose as prefab, mode rig: one picture per dressed bone, recoloured, helmet over hair, other bones intact") {
    RigKitProject p;
    const Json r = p.ok("kit.compose", {{"kit", "assets/kits/doll.kit.json"},
                                        {"items", {{"hair", "hair_a"}}},
                                        {"ramps", {{"hair", "brown"}}},
                                        {"as", "prefab"},
                                        {"out", "prefabs/doll_red.prefab.json"}});
    CHECK(r["written"].size() == 3);
    const Json doc = read_prefab(p, "prefabs/doll_red.prefab.json");
    const Json* head = prefab_entity(doc["entity"], "head_art");
    REQUIRE(head);
    CHECK((*head)["components"]["Sprite"]["texture"] == "prefabs/doll_red_parts/head.png");
    CHECK((*head)["components"]["Sprite"]["pivot"] == Json::array({0.5, 0.25}));  // the rest of the sprite is kept
    CHECK(prefab_entity(doc["entity"], "torso_art")->at("components")["Sprite"]["texture"] ==
          "prefabs/doll_red_parts/torso.png");
    CHECK(prefab_entity(doc["entity"], "arm_art")->at("components")["Sprite"]["texture"] == "assets/arm_orig.png");
    const Image headImg = read_png(p.file("prefabs/doll_red_parts/head.png"));
    CHECK(get(headImg, 0, 0) == Rgba{200, 150, 100, 255});     // the body's head
    CHECK(get(headImg, 1, 1) == Rgba{0x2b, 0x1a, 0x10, 255});  // the hair over it, first colour of its ramp
    CHECK_FALSE(p.exists("prefabs/doll_red_parts/arm.png"));

    // the helmet hides the hair
    p.ok("kit.compose", {{"kit", "assets/kits/doll.kit.json"},
                         {"items", {{"hair", "hair_a"}, {"hat", "helmet"}}},
                         {"as", "prefab"},
                         {"out", "prefabs/doll_helmet.prefab.json"}});
    const Image helmet = read_png(p.file("prefabs/doll_helmet_parts/head.png"));
    CHECK(get(helmet, 1, 1) == Rgba{200, 150, 100, 255});
    CHECK(get(helmet, 3, 3) == Rgba{10, 200, 10, 255});

    // regenerate from any of the files remakes all of them with the same bytes
    const std::string prefabBytes = read_all(p.file("prefabs/doll_red.prefab.json"));
    const std::string headBytes = read_all(p.file("prefabs/doll_red_parts/head.png"));
    write_all(p.file("prefabs/doll_red.prefab.json"), "spoiled");
    write_all(p.file("prefabs/doll_red_parts/head.png"), "spoiled");
    p.ok("assets.regenerate", {{"path", "prefabs/doll_red_parts/torso.png"}});
    CHECK(read_all(p.file("prefabs/doll_red.prefab.json")) == prefabBytes);
    CHECK(read_all(p.file("prefabs/doll_red_parts/head.png")) == headBytes);

    // the undo of a second call over the first puts all three files back, the undo of the first deletes them
    const Json again = p.ok("kit.compose", {{"kit", "assets/kits/doll.kit.json"},
                                            {"items", {{"hat", "helmet"}}},
                                            {"as", "prefab"},
                                            {"out", "prefabs/doll_red.prefab.json"},
                                            {"overwrite", true}});
    CHECK(read_all(p.file("prefabs/doll_red_parts/head.png")) != headBytes);
    p.ok(again["undo"]["command"], again["undo"]["args"]);
    CHECK(read_all(p.file("prefabs/doll_red.prefab.json")) == prefabBytes);
    CHECK(read_all(p.file("prefabs/doll_red_parts/head.png")) == headBytes);
    p.ok(r["undo"]["command"], r["undo"]["args"]);
    CHECK_FALSE(p.exists("prefabs/doll_red.prefab.json"));
    CHECK_FALSE(p.exists("prefabs/doll_red_parts/head.png"));
    CHECK_FALSE(p.exists("prefabs/doll_red_parts/torso.png"));
    CHECK_FALSE(p.manifest()["assets"].contains("prefabs/doll_red_parts/head.png"));
}

TEST_CASE(
    "kit.compose as prefab: a rig kit has no sheet, `out` is never a picture of the kit, paths stay in the project") {
    RigKitProject p;
    CommandResult r =
        p.call("kit.compose", {{"kit", "assets/kits/doll.kit.json"}, {"as", "sheet"}, {"out", "assets/doll.png"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["hint"].get<std::string>().find("a rig kit has no sheet: use as: \"prefab\"") != std::string::npos);
    // `out` is the rig prefab of the kit
    r = p.call("kit.compose", {{"kit", "assets/kits/doll.kit.json"},
                               {"as", "prefab"},
                               {"out", "prefabs/doll.prefab.json"},
                               {"overwrite", true}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("pictures the kit is made of") != std::string::npos);
    // the pictures folder would hold a picture of the kit
    write_png(p.file("prefabs/x_parts/head.png"), make_image(4, 4));
    write_all(p.file("assets/kits/doll2.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
  "slots":[{"id":"body","required":true}],"items":[{"id":"b","slot":"body","parts":{"head":"prefabs//x_parts/head.png"}}]})");
    r = p.call("kit.compose", {{"kit", "assets/kits/doll2.kit.json"},
                               {"as", "prefab"},
                               {"out", "prefabs/x.prefab.json"},
                               {"overwrite", true}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("pictures the kit is made of") != std::string::npos);
    // a picture outside the project
    write_all(p.file("assets/kits/doll3.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
  "slots":[{"id":"body","required":true}],"items":[{"id":"b","slot":"body","parts":{"head":"../outside.png"}}]})");
    r = p.call("kit.compose",
               {{"kit", "assets/kits/doll3.kit.json"}, {"as", "prefab"}, {"out", "prefabs/y.prefab.json"}});
    CHECK_FALSE(r.ok);
    CHECK_FALSE(p.exists("prefabs/y.prefab.json"));
    // frames: the same picture written another way
    for (const char* in : {"./assets/body.png", "assets//body.png", "assets\\body.png"}) {
        r = p.call(
            "kit.compose",
            {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", in}, {"overwrite", true}});
        CHECK_FALSE(r.ok);
    }
    // pictures of one bone with different sizes
    write_png(p.file("assets/helmet_big.png"), make_image(8, 8, {1, 2, 3, 255}));
    write_all(p.file("assets/kits/doll4.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
  "slots":[{"id":"body","order":0,"required":true},{"id":"hat","order":2}],
  "items":[{"id":"b","slot":"body","parts":{"head":"assets/head.png"}},{"id":"h","slot":"hat","parts":{"head":"assets/helmet_big.png"}}]})");
    const Json check = p.ok("kit.check", {{"path", "assets/kits/doll4.kit.json"}});
    CHECK_FALSE(check["ok"].get<bool>());
    CHECK(find_problem(check["problems"], "/items/1/parts/head", "cannot stack"));
    r = p.call("kit.compose", {{"kit", "assets/kits/doll4.kit.json"},
                               {"items", {{"hat", "h"}}},
                               {"as", "prefab"},
                               {"out", "prefabs/z.prefab.json"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/items/1/parts/head") != std::string::npos);
    CHECK_FALSE(p.exists("prefabs/z.prefab.json"));
    CHECK_FALSE(p.exists("prefabs/z_parts/head.png"));
}

namespace {

// A rig kit over a prefab with the bones `bones` (each with its `_art` sprite); item "a" dresses every one of them with the
// picture of a 4x4 square.
struct BonesKitProject : KitProject {
    explicit BonesKitProject(const std::vector<std::string>& bones) {
        Json children = Json::array();
        Json parts = Json::object();
        for (const std::string& b : bones) {
            children.push_back(Json{
                {"name", b},
                {"components", {{"Bone2D", {{"length", 1}}}}},
                {"children",
                 Json::array({Json{{"name", b + "_art"}, {"components", {{"Sprite", {{"texture", "x.png"}}}}}}})}});
            parts[b] = "assets/torso4.png";
        }
        write_png(file("assets/torso4.png"), make_image(4, 4, {10, 20, 30, 255}));
        write_all(file("prefabs/many.prefab.json"),
                  Json{{"format", "factoria.prefab/1"}, {"entity", {{"name", "many"}, {"children", children}}}}.dump());
        write_all(file("assets/kits/many.kit.json"),
                  Json{{"format", "factoria.kit/1"},
                       {"mode", "rig"},
                       {"rig", "prefabs/many.prefab.json"},
                       {"slots", Json::array({Json{{"id", "body"}, {"order", 0}, {"required", true}}})},
                       {"items", Json::array({Json{{"id", "a"}, {"slot", "body"}, {"parts", parts}}})}}
                      .dump());
    }
};

CommandResult compose_many(const AssetsProject& p, const std::string& out) {
    return p.call("kit.compose",
                  {{"kit", "assets/kits/many.kit.json"}, {"as", "prefab"}, {"out", out}, {"overwrite", true}});
}

}  // namespace

TEST_CASE("kit.compose rig: two bones that differ only in case, and bones named like a Windows device, are refused "
          "before anything is written") {
    {
        BonesKitProject p({"Arm", "arm"});
        const CommandResult r = compose_many(p, "prefabs/baked.prefab.json");
        REQUIRE_FALSE(r.ok);
        const std::string msg = r.error["message"].get<std::string>();
        CHECK(msg.find("'Arm'") != std::string::npos);
        CHECK(msg.find("'arm'") != std::string::npos);
        CHECK(msg.find("upper and lower case") != std::string::npos);
        CHECK(r.error["hint"].get<std::string>().find("Rename") != std::string::npos);
        CHECK_FALSE(p.exists("prefabs/baked.prefab.json"));
        CHECK_FALSE(p.exists("prefabs/baked_parts/Arm.png"));
    }
    for (const char* bone : {"con", "CON.x", "aux", "nul", "prn", "com1", "LPT9", "head."}) {
        CAPTURE(bone);
        BonesKitProject p({bone});
        const CommandResult r = compose_many(p, "prefabs/baked.prefab.json");
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["message"].get<std::string>().find("no name that can be a file name") != std::string::npos);
        CHECK(r.error["hint"].get<std::string>().find("Windows") != std::string::npos);
        CHECK_FALSE(p.exists("prefabs/baked.prefab.json"));
    }
    BonesKitProject ok({"com10", "conx", "arm"});  // names that merely look like them are fine
    CHECK(compose_many(ok, "prefabs/baked.prefab.json").ok);
}

TEST_CASE("kit.compose rig: pictures of a bone the new dressing leaves out are named in a warning") {
    RigKitProject p;
    write_all(p.file("assets/kits/doll5.kit.json"),
              R"({"format":"factoria.kit/1","mode":"rig","rig":"prefabs/doll.prefab.json",
  "slots":[{"id":"body","order":0,"required":true},{"id":"hair","order":3}],
  "items":[{"id":"b","slot":"body","parts":{"torso":"assets/torso.png"}},
           {"id":"h","slot":"hair","parts":{"head":"assets/hair4.png"}}]})");
    const Json first = p.ok("kit.compose", {{"kit", "assets/kits/doll5.kit.json"},
                                            {"items", {{"hair", "h"}}},
                                            {"as", "prefab"},
                                            {"out", "prefabs/d5.prefab.json"}});
    CHECK_FALSE(first.contains("warnings"));
    const Json second = p.ok("kit.compose", {{"kit", "assets/kits/doll5.kit.json"},
                                             {"as", "prefab"},
                                             {"out", "prefabs/d5.prefab.json"},
                                             {"overwrite", true}});
    REQUIRE(second.contains("warnings"));
    const std::string w = second["warnings"][0].get<std::string>();
    CHECK(w.find("prefabs/d5_parts/head.png") != std::string::npos);
    CHECK(w.find("prefabs/d5_parts/torso.png") == std::string::npos);
    CHECK(w.find("assets.regenerate") != std::string::npos);
}

TEST_CASE("kit.compose: `out` is refused when it is ANY picture of the kit, not only the ones this dressing reads") {
    KitProject p;
    // the default dressing reads body.png only; helmet.png is an item the call does not use
    const CommandResult r = p.call(
        "kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"out", "assets/helmet.png"}, {"overwrite", true}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("pictures the kit is made of") != std::string::npos);
    CHECK(read_png(p.file("assets/helmet.png")).width == 16);
}

TEST_CASE("kit.compose as prefab: an existing baked sheet next to the prefab says so and how to go on") {
    KitProject p;
    write_png(p.file("prefabs/hero.png"), make_image(4, 4));
    const CommandResult r = p.call(
        "kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"as", "prefab"}, {"out", "prefabs/hero.prefab.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("the baked sheet next to the prefab") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("overwrite: true") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("another `out`") != std::string::npos);
    CHECK_FALSE(p.exists("prefabs/hero.prefab.json"));
}

TEST_CASE("kit.compose: the undo of one call stays under 32 MiB in all") {
    BonesKitProject p({"a", "b", "c", "d"});
    REQUIRE(compose_many(p, "prefabs/baked.prefab.json").ok);
    // five files of 7 MiB (the limit of one is 8 MiB) are 35 MiB
    const std::string big(7u << 20, 'x');
    for (const char* f : {"prefabs/baked.prefab.json", "prefabs/baked_parts/a.png", "prefabs/baked_parts/b.png",
                          "prefabs/baked_parts/c.png", "prefabs/baked_parts/d.png"})
        write_all(p.file(f), big);
    const CommandResult r = compose_many(p, "prefabs/baked.prefab.json");
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("too big to keep for an undo") != std::string::npos);
    CHECK(read_all(p.file("prefabs/baked_parts/a.png")).size() == big.size());  // nothing was written
    // one file fewer: 28 MiB, accepted
    write_png(p.file("prefabs/baked_parts/d.png"), make_image(4, 4));
    CHECK(compose_many(p, "prefabs/baked.prefab.json").ok);
}

TEST_CASE("kit.restore files: every kind of wrong list is refused with its pointer and changes nothing") {
    KitProject p;
    write_all(p.file("assets/keep.png"), "keep");
    const std::string pngB64 = "iVBORw0KGgo=";  // the PNG signature
    auto refused = [&](const Json& files, const std::string& pointerPart, const std::string& text) {
        CAPTURE(files.dump().substr(0, 200));
        const CommandResult r = p.call("kit.restore", {{"files", files}});
        REQUIRE_FALSE(r.ok);
        const std::string msg = r.error["message"].get<std::string>();
        CHECK(msg.find(pointerPart) != std::string::npos);
        CHECK(msg.find(text) != std::string::npos);
        CHECK(read_all(p.file("assets/keep.png")) == "keep");
        CHECK_FALSE(p.exists("assets/new.png"));
    };
    auto item = [](const char* path, Json data, Json entry = nullptr) {
        return Json{{"path", path}, {"data", data}, {"entry", entry}};
    };
    // listed twice, also with another spelling or case
    refused(Json::array({item("assets/new.png", pngB64), item("assets/NEW.png", nullptr)}), "/files/1/path",
            "listed twice");
    // more than 256
    Json many = Json::array();
    for (int i = 0; i < 257; ++i) many.push_back(item(("assets/m" + std::to_string(i) + ".png").c_str(), nullptr));
    refused(many, "/files", "1 to 256");
    // data that is not base64 text, and not a PNG
    refused(Json::array({item("assets/new.png", 5)}), "/files/0/data", "");
    refused(Json::array({item("assets/new.png", "aGVsbG8gd29ybGQ=")}), "/files/0/data", "PNG");
    // a path outside the project
    CommandResult r = p.call("kit.restore", {{"files", Json::array({item("../outside.png", nullptr)})}});
    CHECK_FALSE(r.ok);
    r = p.call("kit.restore",
               {{"files", Json::array({item("assets/new.png", pngB64), item("../outside.png", nullptr)})}});
    CHECK_FALSE(r.ok);
    CHECK_FALSE(p.exists("assets/new.png"));
    CHECK_FALSE(stdfs::exists(stdfs::path(p.dir).parent_path() / "outside.png"));
}

TEST_CASE("kit.compose: the picture carries its recipe, so assets.regenerate remakes it without an assets.json entry") {
    KitProject p;
    p.ok("kit.compose",
         {{"kit", "assets/kits/hero.kit.json"}, {"items", {{"top", "shirt"}}}, {"out", "assets/hero.png"}});
    const std::string bytes = read_all(p.file("assets/hero.png"));
    Json m = p.manifest();
    m["assets"].erase("assets/hero.png");
    write_all(p.file("assets.json"), m.dump(2));
    write_all(p.file("assets/hero.png"), bytes + "");  // untouched copy
    const Json r = p.ok("assets.regenerate", {{"path", "assets/hero.png"}});
    CHECK(r["count"] == 1);
    CHECK(r.dump().find("text chunk") != std::string::npos);
    CHECK(read_all(p.file("assets/hero.png")) == bytes);
    // a prefab's pictures are not run from a picture: the recipe in assets.json does it
    p.ok("kit.compose", {{"kit", "assets/kits/hero.kit.json"}, {"as", "prefab"}, {"out", "assets/p.prefab.json"}});
    m = p.manifest();
    m["assets"].erase("assets/p.png");
    write_all(p.file("assets.json"), m.dump(2));
    const CommandResult refused = p.call("assets.regenerate", {{"path", "assets/p.png"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("assets.regenerate on the prefab") != std::string::npos);
}
