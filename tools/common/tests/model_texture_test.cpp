// model.texture, model.decal, model.palette and model.bake_maps: the texturing of model documents as project files (docs/MODELING.md,
// "Texturing"). The bake itself (maps, wear, decals, triplanar) is tested in fa_scene (engine/scene/tests/test_model_texture.cpp); here: the
// layer pictures, the image document, what a re-bake keeps, staleness, the LODs and the commands' errors.
#include <doctest.h>

#include <fstream>

#include "asset_test_helpers.h"
#include "fa/core/json_schema.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kCrate = "assets/models/crate.model.json";
const char* kCrateDoc = R"({"format": "factoria.model/1",
    "materials": {"wood": {"color": [0.55, 0.35, 0.2, 1]}},
    "nodes": [{"op": "rounded_box", "id": "body", "size": [1, 1, 1], "radius": 0.08, "part": "body", "material": "wood"}]})";

std::string glb_uris(const std::string& glb) {
    const std::size_t at = glb.find("\"images\":");
    return at == std::string::npos ? std::string() : glb.substr(at, glb.find(']', at) - at + 1);
}

Image solid_image(int size, Rgba c) { return make_image(size, size, c); }

struct Textured {
    AssetsProject p;
    Json first;
    explicit Textured(const Json& set = {{"size", 256},
                                         {"ao", true},
                                         {"wear", Json::array({{{"mask", "edges"}, {"color", "#e0d8c8"}}})}}) {
        write_all(p.file(kCrate), kCrateDoc);
        first = p.ok("model.texture", {{"path", kCrate}, {"set", set}, {"picture", false}});
    }
    Json doc() const { return parse_json(read_all(p.file(kCrate)), "doc").value(); }
    ModelBakeState state() const { return model_bake_status(p.dir, kCrate).state; }
};

}  // namespace

TEST_CASE("model.texture: adds the atlas, writes the layer pictures and the image document, and the .glb draws the "
          "composed picture") {
    Textured t;
    const Json& r = t.first;
    CHECK(r["changed"] == true);
    CHECK(r["uvAdded"]["method"] == "unwrap");
    CHECK(r["texturing"]["size"] == 256);
    CHECK(r["texturing"]["ao"]["strength"].get<double>() == doctest::Approx(0.7));
    CHECK(t.doc()["uv"]["method"] == "unwrap");
    CHECK(r["bake"]["state"] == "baked");
    CHECK(r["texture"]["document"] == "assets/models/crate.texture.image.json");
    CHECK(r["texture"]["image"] == "assets/models/crate.texture.png");
    CHECK(r["texture"]["created"] == true);
    for (const char* f : {"base", "uv", "wear", "occlusion"})
        CHECK(t.p.exists(std::string("assets/models/crate.") + f + ".png"));
    CHECK_FALSE(t.p.exists("assets/models/crate.decals.png"));  // no decals: no layer
    CHECK_FALSE(t.p.exists("assets/models/crate.ao.png"));      // not in maps.write
    CHECK(t.p.exists("assets/models/crate.paint.png"));         // the blank layer to paint on
    CHECK(t.p.exists("assets/models/crate.texture.png"));
    CHECK(r["texture"]["report"]["size"] == 256);
    CHECK(r["texture"]["report"]["texels"].get<int>() > 10000);
    CHECK(r["texture"]["report"]["wear"][0]["coverage"].get<double>() > 0);

    // the document lists the model's layers bottom first, then the paint layer, and is a valid image document
    const Json image = parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "doc").value();
    std::vector<std::string> names;
    for (const Json& l : image["layers"]) names.push_back(l["name"].get<std::string>());
    CHECK(names == std::vector<std::string>{"model: base", "model: wear", "model: occlusion", "model: uv", "paint"});
    CHECK(image["layers"][2]["blend"] == "multiply");
    CHECK(image["layers"][3]["visible"] == false);
    CHECK(image_bake_status(t.p.dir, "assets/models/crate.texture.image.json").state == ImageBakeState::Fresh);

    // the .glb references the composed picture, not the material colour; the layer pictures are extras of the model with their own manifest entries
    CHECK(glb_uris(read_all(t.p.file("assets/models/crate.glb"))).find("crate.texture.png") != std::string::npos);
    const Json manifest = t.p.manifest();
    CHECK(manifest["assets"].contains("assets/models/crate.base.png"));
    CHECK(manifest["assets"]["assets/models/crate.base.png"]["provenance"]["kind"] == "image");
    CHECK(manifest["assets"]["assets/models/crate.glb"]["provenance"]["texture"]["document"] ==
          "assets/models/crate.texture.image.json");
    CHECK(t.state() == ModelBakeState::Fresh);

    // a picture the size of the atlas, not blank: the wood colour is in it
    const Image out = read_png(t.p.file("assets/models/crate.texture.png"));
    CHECK(out.width == 256);
    bool any = false;
    for (int y = 0; y < out.height && !any; y += 7)
        for (int x = 0; x < out.width; x += 7) {
            const Rgba c = get(out, x, y);
            if (c.r > c.b + 30 && c.a == 255) any = true;  // brownish, not the grey background
        }
    CHECK(any);
}

TEST_CASE("model.texture: the maps made for the old uvs do not reach the .glb, and the bake says so") {
    Textured t;
    write_png(t.p.file("assets/textures/n.png"), solid_image(4, Rgba{128, 128, 255, 255}));
    write_png(t.p.file("assets/textures/orm.png"), solid_image(4, Rgba{255, 128, 0, 255}));
    Json doc = t.doc();
    doc["materials"]["wood"]["normalTexture"] = "assets/textures/n.png";
    doc["materials"]["wood"]["metalRoughTexture"] = "assets/textures/orm.png";
    write_all(t.p.file(kCrate), doc.dump());
    const Json r = t.p.ok("model.bake", {{"path", kCrate}});
    const std::string glb = read_all(t.p.file("assets/models/crate.glb"));
    // the pictures it draws (its provenance still lists the files the document names)
    CHECK(glb_uris(glb).find("crate.texture.png") != std::string::npos);
    CHECK(glb_uris(glb).find("n.png") == std::string::npos);
    CHECK(glb_uris(glb).find("orm.png") == std::string::npos);
    CHECK(glb.find("\"normalTexture\"") == std::string::npos);
    CHECK(glb.find("\"metallicRoughnessTexture\"") == std::string::npos);
    const std::string all = r.dump();
    CHECK(all.find("material 'wood': its metalRoughTexture, normalTexture") != std::string::npos);
    CHECK(all.find("`roughness` hold for the whole material") != std::string::npos);
}

TEST_CASE("model.texture: the same document gives the same bytes, and a second call with no change writes nothing") {
    Textured t;
    const std::string png = read_all(t.p.file("assets/models/crate.texture.png"));
    const std::string base = read_all(t.p.file("assets/models/crate.base.png"));
    const std::string glb = read_all(t.p.file("assets/models/crate.glb"));
    const Json again = t.p.ok("model.texture", {{"path", kCrate}, {"picture", false}});
    CHECK(again["changed"] == false);
    CHECK(again["bake"]["reason"].get<std::string>().find("nothing changed") != std::string::npos);
    CHECK(read_all(t.p.file("assets/models/crate.texture.png")) == png);
    t.p.ok("model.bake", {{"path", kCrate}, {"force", true}});
    CHECK(read_all(t.p.file("assets/models/crate.base.png")) == base);
    CHECK(read_all(t.p.file("assets/models/crate.texture.png")) == png);
    CHECK(read_all(t.p.file("assets/models/crate.glb")) == glb);
}

TEST_CASE("model.texture: a re-bake keeps the layers that were painted and rewrites only the model's own") {
    Textured t;
    // paint on the layer the bake added (a red square), as image.paint would
    Image paint = read_png(t.p.file("assets/models/crate.paint.png"));
    fill_rect(paint, 40, 40, 30, 30, {255, 0, 0, 255});
    write_png(t.p.file("assets/models/crate.paint.png"), paint);
    // the painted picture makes the model stale: the image document composes it
    CHECK(t.state() == ModelBakeState::Stale);
    t.p.ok("model.bake", {{"path", kCrate}});
    CHECK(t.state() == ModelBakeState::Fresh);
    CHECK(get(read_png(t.p.file("assets/models/crate.texture.png")), 50, 50) == Rgba{255, 0, 0, 255});

    // a new wear entry changes the model's layers; the paint layer, its picture and the red square stay
    const std::string paintBytes = read_all(t.p.file("assets/models/crate.paint.png"));
    const Json r =
        t.p.ok("model.texture",
               {{"path", kCrate},
                {"set", {{"wear", Json::array({{{"mask", "edges"}, {"color", "#e0d8c8"}}, {{"mask", "cavity"}}})}}},
                {"picture", false}});
    CHECK(r["texture"]["created"] == false);
    CHECK(read_all(t.p.file("assets/models/crate.paint.png")) == paintBytes);
    CHECK(get(read_png(t.p.file("assets/models/crate.texture.png")), 50, 50) == Rgba{255, 0, 0, 255});
    const Json image = parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "doc").value();
    CHECK(image["layers"].back()["name"] == "paint");

    // a layer the user put in the document, in the middle of the stack, stays where it is; the model's layers keep their order around it
    Json edited = image;
    Json mine = {{"kind", "pixels"}, {"name", "dirt"}, {"source", "assets/models/crate.paint.png"}, {"opacity", 0.5}};
    edited["layers"].insert(edited["layers"].begin() + 1, mine);
    edited["layers"][0]["opacity"] = 0.9;  // a setting on a model layer is the user's too
    write_all(t.p.file("assets/models/crate.texture.image.json"), dump_json(edited));
    t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"decals", Json::array()}}}, {"picture", false}});
    const Json after = parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "doc").value();
    CHECK(after["layers"][1]["name"] == "dirt");
    CHECK(after["layers"][1]["opacity"] == 0.5);
    CHECK(after["layers"][0]["opacity"] == 0.9);
}

TEST_CASE("model.texture: a uv change under painted layers is warned about, an unpainted texture is not") {
    Textured t;
    // nothing painted yet: changing the uv size is silent
    const Json quiet = t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"size", 128}}}, {"picture", false}});
    CHECK_FALSE(quiet.contains("warnings"));
    Image paint = read_png(t.p.file("assets/models/crate.paint.png"));
    fill_rect(paint, 10, 10, 20, 20, {0, 255, 0, 255});
    write_png(t.p.file("assets/models/crate.paint.png"), paint);
    const Json loud = t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"size", 256}}}, {"picture", false}});
    REQUIRE(loud.contains("warnings"));
    CHECK(loud["warnings"].dump().find("you painted") != std::string::npos);
    // the painted layer is still there and the document is the new size
    CHECK(parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "doc").value()["width"] == 256);
    CHECK(get(read_png(t.p.file("assets/models/crate.paint.png")), 15, 15) == Rgba{0, 255, 0, 255});
}

TEST_CASE("model.texture: the .glb is stale when a decal picture, a material texture or the texture document changes") {
    Textured t;
    write_png(t.p.file("assets/textures/mark.png"), solid_image(16, {200, 30, 30, 255}));
    const Json d = t.p.ok("model.decal", {{"path", kCrate},
                                          {"add",
                                           {{"name", "mark"},
                                            {"image", "assets/textures/mark.png"},
                                            {"position", {0, 0, 0.5}},
                                            {"normal", "front"},
                                            {"size", {0.5, 0.5}}}},
                                          {"picture", false}});
    CHECK(d["texture"]["report"]["decals"][0]["texels"].get<int>() > 100);
    CHECK(t.p.exists("assets/models/crate.decals.png"));
    CHECK(t.state() == ModelBakeState::Fresh);
    const Json recipe = t.p.manifest()["assets"]["assets/models/crate.glb"]["provenance"]["recipe"];
    bool listed = false;
    for (const Json& in : recipe["inputs"]) listed = listed || in["path"] == "assets/textures/mark.png";
    CHECK(listed);

    write_png(t.p.file("assets/textures/mark.png"), solid_image(16, {30, 30, 200, 255}));
    CHECK(t.state() == ModelBakeState::Stale);
    t.p.ok("model.bake", {{"path", kCrate}});
    CHECK(t.state() == ModelBakeState::Fresh);

    // the texture's image document: a hand edit makes it stale, and the layer picture too
    Json image = parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "doc").value();
    image["layers"][0]["opacity"] = 0.5;
    write_all(t.p.file("assets/models/crate.texture.image.json"), dump_json(image));
    CHECK(t.state() == ModelBakeState::Stale);
    t.p.ok("model.bake", {{"path", kCrate}});
    CHECK(t.state() == ModelBakeState::Fresh);

    // a layer picture that is gone makes the model missing
    std::filesystem::remove(t.p.file("assets/models/crate.wear.png"));
    CHECK(t.state() == ModelBakeState::Missing);
    t.p.ok("model.bake", {{"path", kCrate}});
    CHECK(t.p.exists("assets/models/crate.wear.png"));
}

TEST_CASE("model.texture: the LODs of gameReady draw the same texture as the .glb") {
    Textured t;
    t.p.ok("model.game_ready", {{"path", kCrate}, {"lods", Json::array({{{"ratio", 0.5}}})}});
    const std::string main = glb_uris(read_all(t.p.file("assets/models/crate.glb")));
    const std::string lod = glb_uris(read_all(t.p.file("assets/models/crate.lod1.glb")));
    CHECK(main.find("crate.texture.png") != std::string::npos);
    CHECK(lod == main);
    const Json prefab = parse_json(read_all(t.p.file("assets/models/crate.prefab.json")), "prefab").value();
    CHECK(prefab["format"] == "factoria.prefab/1");
    CHECK(t.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.texture: clear removes the layer pictures and keeps the image document and what was painted") {
    Textured t({{"size", 128},
                {"maps", {{"write", Json::array({"curvature"})}}},
                {"wear", Json::array({{{"mask", "edges"}}})}});
    CHECK(t.p.exists("assets/models/crate.curvature.png"));
    const Json r = t.p.ok("model.texture", {{"path", kCrate}, {"clear", true}});
    CHECK(r["texturing"].is_null());
    CHECK(r["nextSteps"].dump().find("image document") != std::string::npos);
    for (const char* f : {"base", "uv", "wear", "curvature"})
        CHECK_FALSE(t.p.exists(std::string("assets/models/crate.") + f + ".png"));
    CHECK_FALSE(t.p.manifest()["assets"].contains("assets/models/crate.base.png"));
    CHECK(t.p.exists("assets/models/crate.texture.image.json"));
    CHECK(t.p.exists("assets/models/crate.paint.png"));
    CHECK_FALSE(t.doc().contains("texturing"));
    CHECK(glb_uris(read_all(t.p.file("assets/models/crate.glb"))).empty());  // back to the material colour
    CHECK(t.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.texture: set merges (maps field by field), replace replaces, and a mistake writes nothing and lists "
          "every issue") {
    Textured t({{"size", 128}, {"maps", {{"samples", 8}, {"edgeAngle", 30}}}});
    t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"maps", {{"samples", 12}}}}}, {"bake", false}});
    CHECK(t.doc()["texturing"]["maps"]["samples"] == 12);
    CHECK(t.doc()["texturing"]["maps"]["edgeAngle"] == 30);
    CHECK(t.doc()["texturing"]["size"] == 128);
    t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"size", nullptr}}}, {"bake", false}});
    CHECK_FALSE(t.doc()["texturing"].contains("size"));
    t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"ao", true}}}, {"replace", true}, {"bake", false}});
    CHECK(t.doc()["texturing"] == Json({{"ao", true}}));

    const std::string before = read_all(t.p.file(kCrate));
    auto bad = t.p.call(
        "model.texture",
        {{"path", kCrate}, {"set", {{"size", 7}, {"wear", Json::array({{{"mask", "edgess"}}})}, {"decalz", 1}}}});
    REQUIRE_FALSE(bad.ok);
    const std::string text = bad.error.dump();
    CHECK(text.find("/texturing/size") != std::string::npos);
    CHECK(text.find("/texturing/wear/0/mask") != std::string::npos);
    CHECK(text.find("edges") != std::string::npos);  // did you mean
    CHECK(text.find("decals") != std::string::npos);
    CHECK(text.find("Nothing was written") != std::string::npos);
    CHECK(read_all(t.p.file(kCrate)) == before);
    // arguments
    CHECK_FALSE(t.p.call("model.texture", {{"path", kCrate}, {"set", {{"ao", true}}}, {"clear", true}}).ok);
    CHECK_FALSE(t.p.call("model.texture", {{"path", kCrate}, {"replace", true}}).ok);
    CHECK_FALSE(t.p.call("model.texture", {{"path", "assets/models/nope.model.json"}}).ok);
    CHECK_FALSE(t.p.call("model.texture", {{"path", kCrate}, {"sett", {}}}).ok);
}

TEST_CASE(
    "model.texture: a tile uv layout cannot be textured; a material texture is projected triplanar and reported") {
    AssetsProject p;
    write_png(p.file("assets/textures/stripes.png"), [] {
        Image img = make_image(16, 16, {200, 160, 60, 255});
        fill_rect(img, 0, 0, 8, 16, {40, 40, 200, 255});
        return img;
    }());
    write_all(p.file(kCrate), R"({"format": "factoria.model/1",
        "materials": {"stripes": {"color": [1, 1, 1, 1], "texture": "assets/textures/stripes.png", "textureScale": 0.5}},
        "uv": {"layout": "tile"},
        "nodes": [{"op": "box", "size": [1, 1, 1], "part": "body", "material": "stripes"}]})");
    auto tile = p.call("model.texture", {{"path", kCrate}, {"set", {{"size", 128}}}});
    REQUIRE_FALSE(tile.ok);
    CHECK(tile.error.dump().find("tile") != std::string::npos);
    CHECK(read_all(p.file(kCrate)).find("texturing") == std::string::npos);

    const Json r = p.ok(
        "model.uv",
        {{"path", kCrate}, {"set", {{"layout", "atlas"}, {"method", "unwrap"}}}, {"picture", false}, {"bake", false}});
    const Json t = p.ok("model.texture", {{"path", kCrate}, {"set", {{"size", 128}}}, {"picture", false}});
    CHECK(t["texture"]["report"]["parts"][0]["mapping"] == "triplanar");
    CHECK(t["texture"]["report"]["parts"][0]["texture"] == "assets/textures/stripes.png");
    // both colours of the texture are in the baked picture
    const Image out = read_png(p.file("assets/models/crate.texture.png"));
    bool blue = false, yellow = false;
    for (int y = 0; y < out.height; y += 3)
        for (int x = 0; x < out.width; x += 3) {
            const Rgba c = get(out, x, y);
            blue = blue || (c.b > 150 && c.r < 80);
            yellow = yellow || (c.r > 150 && c.b < 100);
        }
    CHECK(blue);
    CHECK(yellow);
    // the texture is an input of the bake
    const Json recipe = p.manifest()["assets"]["assets/models/crate.glb"]["provenance"]["recipe"];
    bool listed = false;
    for (const Json& in : recipe["inputs"]) listed = listed || in["path"] == "assets/textures/stripes.png";
    CHECK(listed);
    (void)r;
}

TEST_CASE("model.decal: add, replace by name, remove and clear; a missing picture writes nothing and teaches") {
    Textured t({{"size", 256}});
    write_png(t.p.file("assets/textures/mark.png"), solid_image(16, {250, 250, 20, 255}));
    const Json a = t.p.ok(
        "model.decal",
        {{"path", kCrate},
         {"add",
          {{"image", "assets/textures/mark.png"}, {"position", {0, 0, 0.5}}, {"normal", "front"}, {"size", 0.4}}},
         {"picture", false}});
    CHECK(a["changes"][0] == "added 'decal1'");
    CHECK(a["decals"].size() == 1);
    CHECK(a["decals"][0]["name"] == "decal1");
    CHECK(a["texture"]["report"]["decals"][0]["texels"].get<int>() > 100);
    CHECK(t.p.exists("assets/models/crate.decals.png"));
    // the decal's colour is in the baked texture
    const Image tex = read_png(t.p.file("assets/models/crate.texture.png"));
    bool yellow = false;
    for (std::size_t i = 0; i + 3 < tex.rgba.size(); i += 4)
        yellow = yellow || (tex.rgba[i] > 240 && tex.rgba[i + 1] > 240 && tex.rgba[i + 2] < 60);
    CHECK(yellow);

    const Json b = t.p.ok("model.decal", {{"path", kCrate},
                                          {"add", Json::array({{{"name", "decal1"},
                                                                {"image", "assets/textures/mark.png"},
                                                                {"position", {0, 0, -0.5}},
                                                                {"normal", "back"},
                                                                {"size", 0.2}},
                                                               {{"name", "side"},
                                                                {"image", "assets/textures/mark.png"},
                                                                {"position", {0.5, 0, 0}},
                                                                {"normal", "right"},
                                                                {"size", 0.2}}})},
                                          {"picture", false}});
    CHECK(b["decals"].size() == 2);
    CHECK(b["changes"][0] == "replaced 'decal1'");
    CHECK(b["decals"][0]["normal"] == Json::array({0.0, 0.0, -1.0}));
    // a name that does not exist teaches
    auto none = t.p.call("model.decal", {{"path", kCrate}, {"remove", "sid"}});
    REQUIRE_FALSE(none.ok);
    CHECK(none.error.dump().find("side") != std::string::npos);
    const Json c = t.p.ok("model.decal", {{"path", kCrate}, {"remove", "decal1"}, {"picture", false}});
    CHECK(c["decals"].size() == 1);
    const Json d = t.p.ok("model.decal", {{"path", kCrate}, {"clear", true}, {"picture", false}});
    CHECK(d["decals"].empty());
    CHECK_FALSE(t.doc()["texturing"].contains("decals"));
    CHECK_FALSE(t.p.exists("assets/models/crate.decals.png"));
    // listing changes nothing
    CHECK(t.p.ok("model.decal", {{"path", kCrate}, {"picture", false}})["changed"] == false);

    const std::string before = read_all(t.p.file(kCrate));
    auto missing = t.p.call(
        "model.decal",
        {{"path", kCrate}, {"add", {{"image", "assets/textures/nope.png"}, {"position", {0, 0, 0.5}}, {"size", 0.4}}}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error.dump().find("assets/textures/nope.png") != std::string::npos);
    CHECK(read_all(t.p.file(kCrate)) == before);
    auto incomplete = t.p.call("model.decal", {{"path", kCrate}, {"add", {{"image", "assets/textures/mark.png"}}}});
    REQUIRE_FALSE(incomplete.ok);
    CHECK(incomplete.error.dump().find("/texturing/decals/0") != std::string::npos);
    CHECK(read_all(t.p.file(kCrate)) == before);
    CHECK_FALSE(t.p.call("model.decal", {{"path", kCrate}, {"add", {}}, {"clear", true}}).ok);
}

TEST_CASE("model.decal: a decal that misses the surface is reported and a model with no texturing section gets one") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    write_png(p.file("assets/textures/mark.png"), solid_image(16, {250, 250, 20, 255}));
    const Json r = p.ok("model.decal", {{"path", kCrate},
                                        {"add",
                                         {{"name", "far"},
                                          {"image", "assets/textures/mark.png"},
                                          {"position", {0, 0, 5}},
                                          {"normal", "front"},
                                          {"size", 0.4},
                                          {"depth", 0.1}}},
                                        {"picture", false}});
    CHECK(r["uvAdded"]["method"] == "unwrap");
    CHECK(r["texture"]["report"]["decals"][0]["texels"] == 0);
    CHECK(r["nextSteps"].dump().find("painted no texel") != std::string::npos);
    CHECK(r["warnings"].dump().find("far") != std::string::npos);
}

TEST_CASE("model.palette: sets the vertexColors section, reports the colours and returns the swatches; the style "
          "palette makes the bake depend on the style guide") {
    AssetsProject p;
    write_all(p.file("assets/models/house.model.json"), R"({"format": "factoria.model/1", "nodes": [
        {"op": "box", "size": [2, 1, 2], "part": "wall"}, {"op": "box", "size": [2.2, 0.2, 2.2], "position": [0, 0.6, 0], "part": "roof"}]})");
    const char* house = "assets/models/house.model.json";
    const Json r =
        p.ok("model.palette",
             {{"path", house},
              {"set",
               {{"palette", Json::array({"#8a3b2b", "#d8c8a0", "#445566"})},
                {"flat", true},
                {"variation", 0.04},
                {"parts", {{"wall", {{"color", 1}}}, {"roof", {{"color", 0}}}, {"ghost", {{"color", 2}}}}}}}});
    CHECK(r["changed"] == true);
    CHECK(r["vertexColors"]["flat"] == true);
    CHECK(r["palette"].size() == 3);
    CHECK(r["report"]["coloredTriangles"] == 24);
    CHECK(r["report"]["verticesAfter"].get<int>() > r["report"]["verticesBefore"].get<int>());
    CHECK(r["warnings"].dump().find("ghost") != std::string::npos);
    CHECK(r["$image"]["temporary"] == true);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(p.exists("assets/models/house.glb"));
    // merging: another part's colour, the rest stays
    p.ok("model.palette", {{"path", house},
                           {"set", {{"parts", {{"ghost", nullptr}, {"wall", {{"variation", 0.1}}}}}}},
                           {"picture", false}});
    const Json doc = parse_json(read_all(p.file(house)), "doc").value();
    CHECK_FALSE(doc["vertexColors"]["parts"].contains("ghost"));
    CHECK(doc["vertexColors"]["parts"]["wall"]["color"] == 1);
    CHECK(doc["vertexColors"]["parts"]["wall"]["variation"].get<double>() == doctest::Approx(0.1));
    // errors write nothing
    const std::string before = read_all(p.file(house));
    auto bad = p.call("model.palette", {{"path", house}, {"set", {{"flatt", true}, {"variation", 3}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/vertexColors/variation") != std::string::npos);
    CHECK(read_all(p.file(house)) == before);

    // the style palette
    Json manifest = p.manifest();
    manifest["style"] = {{"palette", Json::array({"#ff0000", "#00ff00", "#0000ff"})}};
    write_all(p.file("assets.json"), manifest.dump(2) + "\n");
    p.ok("model.palette", {{"path", house}, {"set", {{"palette", "style"}}}, {"picture", false}});
    CHECK(model_bake_status(p.dir, house).state == ModelBakeState::Fresh);
    manifest = p.manifest();
    manifest["style"]["palette"] = Json::array({"#ff00ff", "#00ffff", "#ffff00"});
    write_all(p.file("assets.json"), manifest.dump(2) + "\n");
    const Json stale = p.ok("assets.regenerate", {{"path", "assets/models/house.glb"}, {"dryRun", true}});
    REQUIRE_FALSE(stale["wouldRun"].empty());
    CHECK(stale["wouldRun"][0]["stale"] == true);
    // clear
    p.ok("model.palette", {{"path", house}, {"clear", true}, {"picture", false}});
    CHECK_FALSE(parse_json(read_all(p.file(house)), "doc").value().contains("vertexColors"));
}

TEST_CASE("model.texture: a generator paints roughness, metal and height in the channel documents, and takes them "
          "back") {
    Textured t({{"size", 256}, {"wear", Json::array({{{"preset", "dust"}, {"metal", 0.5}}})}});
    const Json image = [&] {
        return parse_json(read_all(t.p.file("assets/models/crate.texture.image.json")), "d").value();
    }();
    CHECK(image["layers"][1]["name"] == "model: wear");
    for (const char* channel : {"roughness", "metal", "height"}) {
        const std::string rel = std::string("assets/models/crate.") + channel + ".image.json";
        REQUIRE_MESSAGE(t.p.exists(rel), rel);
        const Json doc = parse_json(read_all(t.p.file(rel)), rel).value();
        CHECK(doc["paintChannel"] == channel);
        REQUIRE(doc["layers"].size() == 1);
        CHECK(doc["layers"][0]["name"] == "model: wear");
        CHECK(doc["layers"][0]["source"] == std::string("assets/models/crate.wear_") + channel + ".png");
    }
    CHECK_FALSE(t.p.exists("assets/models/crate.emission.image.json"));
    const std::string glbFile = "assets/models/crate.glb";
    std::string glb = read_all(t.p.file(glbFile));
    CHECK(glb.find("\"metallicRoughnessTexture\"") != std::string::npos);
    CHECK(glb.find("\"normalTexture\"") != std::string::npos);
    CHECK(t.state() == ModelBakeState::Fresh);
    const std::string rough = read_all(t.p.file("assets/models/crate.wear_roughness.png"));

    // the mesh changes: the generators are measured again, and with nothing painted by hand nothing is warned about
    Json doc = t.doc();
    doc["nodes"][0]["size"] = Json::array({1.6, 0.5, 1});
    write_all(t.p.file(kCrate), doc.dump());
    CHECK(t.state() == ModelBakeState::Stale);
    const Json again = t.p.ok("model.bake", {{"path", kCrate}});
    CHECK(again.dump().find("you painted") == std::string::npos);
    CHECK(again.dump().find("no longer line up") == std::string::npos);
    CHECK(read_all(t.p.file("assets/models/crate.wear_roughness.png")) != rough);
    CHECK(t.state() == ModelBakeState::Fresh);

    // paint by hand goes over the generator, in the same document
    t.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "fill"}, {"layer", "paint"}, {"paint", {{"roughness", 0.1}}}});
    const Json both = parse_json(read_all(t.p.file("assets/models/crate.roughness.image.json")), "r").value();
    REQUIRE(both["layers"].size() == 2);
    CHECK(both["layers"][0]["name"] == "model: wear");
    CHECK(both["layers"][1]["name"] == "paint");

    // the entry goes: its layers go with it, what was painted stays
    t.p.ok("model.texture",
           {{"path", kCrate}, {"set", {{"wear", Json::array({{{"mask", "edges"}}})}}}, {"picture", false}});
    const Json left = parse_json(read_all(t.p.file("assets/models/crate.roughness.image.json")), "r").value();
    REQUIRE(left["layers"].size() == 1);
    CHECK(left["layers"][0]["name"] == "paint");
    const Json metal = parse_json(read_all(t.p.file("assets/models/crate.metal.image.json")), "m").value();
    CHECK(metal["layers"].empty());
    CHECK_FALSE(t.p.exists("assets/models/crate.wear_metal.png"));
    glb = read_all(t.p.file(glbFile));
    CHECK(glb.find("\"metallicRoughnessTexture\"") != std::string::npos);  // the hand paint
    CHECK(glb.find("\"normalTexture\"") == std::string::npos);
    CHECK(t.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.texture: a layer mask hides and shows a painted layer without touching its pixels") {
    Textured t({{"size", 256}});
    const auto reddened = [&t] {
        const Image out = read_png(t.p.file("assets/models/crate.texture.png"));
        int n = 0;
        for (int y = 0; y < out.height; ++y)
            for (int x = 0; x < out.width; ++x) n += get(out, x, y) == Rgba{255, 0, 0, 255};
        return n;
    };
    const auto masks = [&t](const std::string& rel, const std::string& layer) {
        const Json doc = parse_json(read_all(t.p.file(rel)), rel).value();
        for (const Json& l : doc["layers"])
            if (l["name"] == layer) return l.value("masks", Json::array());
        return Json("no such layer");
    };
    const std::string base = "assets/models/crate.texture.image.json";
    t.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "fill"}, {"layer", "paint"}, {"paint", {{"base", "#ff0000"}}}});
    const int all = reddened();
    REQUIRE(all > 10000);
    const std::string paint = read_all(t.p.file("assets/models/crate.paint.png"));

    // a mask of the user's own stays beside the bake's
    write_png(t.p.file("assets/textures/white.png"), solid_image(256, Rgba{255, 255, 255, 255}));
    Json doc = parse_json(read_all(t.p.file(base)), "d").value();
    for (Json& l : doc["layers"])
        if (l["name"] == "paint")
            l["masks"] = Json::array({{{"type", "pixels"}, {"source", "assets/textures/white.png"}}});
    write_all(t.p.file(base), dump_json(doc));
    const Json r =
        t.p.ok("model.texture",
               {{"path", kCrate},
                {"set",
                 {{"layerMasks", Json::array({{{"layer", "paint"}, {"mask", "up"}, {"threshold", 0.5}, {"noise", 0}},
                                              {{"layer", "rust"}, {"mask", "edges"}}})}}},
                {"picture", false}});
    CHECK(r["warnings"].dump().find("has no layer \\\"rust\\\" yet") != std::string::npos);
    CHECK(r["texture"]["report"]["layerMasks"].size() == 2);
    REQUIRE(masks(base, "paint").size() == 2);
    CHECK(masks(base, "paint")[1]["source"] == "assets/models/crate.mask_1.png");
    const int top = reddened();
    CHECK(top > 500);
    CHECK(top < all / 3);
    CHECK(read_all(t.p.file("assets/models/crate.paint.png")) == paint);
    CHECK(t.state() == ModelBakeState::Fresh);

    // the layer appears: its mask is on it at once
    t.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "add"}, {"layer", "rust"}});
    REQUIRE(masks(base, "rust").size() == 1);
    CHECK(masks(base, "rust")[0]["source"] == "assets/models/crate.mask_2.png");
    CHECK(t.state() == ModelBakeState::Fresh);

    // a channel painted on the masked layer is masked as well
    t.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "fill"}, {"layer", "paint"}, {"paint", {{"roughness", 0.1}}}});
    CHECK(masks("assets/models/crate.roughness.image.json", "paint").size() == 1);

    // the masks go when the section no longer asks for them
    t.p.ok("model.texture", {{"path", kCrate}, {"set", {{"layerMasks", nullptr}}}, {"picture", false}});
    CHECK(masks(base, "paint").size() == 1);
    CHECK(masks(base, "rust").empty());
    CHECK(masks("assets/models/crate.roughness.image.json", "paint").empty());
    CHECK(reddened() == all);
    CHECK_FALSE(t.p.exists("assets/models/crate.mask_1.png"));
    CHECK(t.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.texture: a generator does not take over a channel document that is not the model's") {
    Textured t({{"size", 128}});
    const std::string rel = "assets/models/crate.roughness.image.json";
    const std::string mine = R"({"format": "factoria.image/1", "width": 4, "height": 4, "layers": []})";
    write_all(t.p.file(rel), mine);
    auto r = t.p.call("model.texture",
                      {{"path", kCrate}, {"set", {{"wear", Json::array({{{"preset", "dust"}}})}}}, {"picture", false}});
    const std::string said = r.ok ? r.result.dump() : r.error.dump();
    CHECK(said.find("crate.roughness.image.json") != std::string::npos);
    CHECK(said.find("`roughness`") != std::string::npos);
    CHECK(read_all(t.p.file(rel)) == mine);
}

TEST_CASE("model.texture: removing the section takes the bake's layers and masks off the documents it keeps") {
    Textured t({{"size", 128},
                {"wear", Json::array({{{"preset", "drips"}, {"name", "rust"}}})},
                {"layerMasks", Json::array({{{"layer", "paint"}, {"mask", "up"}}})}});
    const std::string base = "assets/models/crate.texture.image.json";
    const std::string rough = "assets/models/crate.roughness.image.json";
    // a layer of the user's in the channel document, with a mask of their own
    write_png(t.p.file("assets/textures/white.png"), solid_image(128, Rgba{255, 255, 255, 255}));
    Json doc = parse_json(read_all(t.p.file(rough)), "d").value();
    doc["layers"].push_back({{"kind", "pixels"},
                             {"name", "mine"},
                             {"source", "assets/textures/white.png"},
                             {"masks", Json::array({{{"type", "pixels"}, {"source", "assets/textures/white.png"}}})}});
    write_all(t.p.file(rough), dump_json(doc));

    const Json r = t.p.ok("model.texture", {{"path", kCrate}, {"clear", true}});
    CHECK(r["bake"]["state"] == "baked");
    for (const char* f : {"base", "wear", "wear_roughness", "mask_1"})
        CHECK_FALSE(t.p.exists(std::string("assets/models/crate.") + f + ".png"));
    for (const std::string& rel : {base, rough}) {
        CAPTURE(rel);
        const std::string text = read_all(t.p.file(rel));
        const Json layers = parse_json(text, "d").value()["layers"];
        for (const Json& l : layers) CHECK_FALSE(l["name"].get<std::string>().starts_with("model: "));
        CHECK(text.find("crate.mask_") == std::string::npos);
        CHECK(image_bake_status(t.p.dir, rel).state == ImageBakeState::Fresh);
    }
    const Json left = parse_json(read_all(t.p.file(rough)), "d").value();
    REQUIRE(left["layers"].size() == 1);
    CHECK(left["layers"][0]["name"] == "mine");
    CHECK(left["layers"][0]["masks"].size() == 1);
}

TEST_CASE("model.texture: a picture that a layer of the user's still uses is kept when the section goes") {
    Textured t({{"size", 128}, {"maps", {{"write", Json::array({"curvature"})}}}});
    const std::string base = "assets/models/crate.texture.image.json";
    Json doc = parse_json(read_all(t.p.file(base)), "d").value();
    for (Json& l : doc["layers"])
        if (l["name"] == "paint")
            l["masks"] = Json::array({{{"type", "pixels"}, {"source", "assets/models/crate.curvature.png"}}});
    write_all(t.p.file(base), dump_json(doc));
    const Json r = t.p.ok("model.texture", {{"path", kCrate}, {"clear", true}});
    CHECK(r.dump().find("crate.curvature.png' was kept") != std::string::npos);
    CHECK(t.p.exists("assets/models/crate.curvature.png"));
    CHECK_FALSE(t.p.exists("assets/models/crate.base.png"));
    CHECK(image_bake_status(t.p.dir, base).state == ImageBakeState::Fresh);
}

TEST_CASE("model.texture: a file of the user's with the name of a picture of the bake is never replaced") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    const std::string mine = "not the model's";
    const Json set = {
        {"size", 64}, {"maps", {{"write", Json::array({"normal"})}}}, {"wear", Json::array({{{"preset", "dust"}}})}};
    for (const char* name : {"crate.normal.png", "crate.base.png", "crate.wear_roughness.png", "crate.texture.png",
                             "crate.baked_metalrough.png"}) {
        CAPTURE(name);
        const std::string rel = std::string("assets/models/") + name;
        write_all(p.file(rel), mine);
        auto r = p.call("model.texture", {{"path", kCrate}, {"set", set}, {"picture", false}});
        const std::string said = r.ok ? r.result.dump() : r.error.dump();
        CHECK(said.find(rel) != std::string::npos);
        CHECK(said.find("Nothing was written") != std::string::npos);
        CHECK(read_all(p.file(rel)) == mine);
        for (const char* made : {"crate.glb", "crate.uv.png", "crate.texture.image.json"})
            CHECK_FALSE(p.exists(std::string("assets/models/") + made));
        std::filesystem::remove(p.file(rel));
    }
    // overwrite replaces it, and a painted picture at the paint layer's name stays
    write_all(p.file("assets/models/crate.normal.png"), mine);
    write_png(p.file("assets/models/crate.paint.png"), solid_image(64, Rgba{255, 0, 0, 255}));
    const std::string painted = read_all(p.file("assets/models/crate.paint.png"));
    const Json r = p.ok("model.texture", {{"path", kCrate}, {"set", set}, {"picture", false}, {"overwrite", true}});
    CHECK(r["bake"]["state"] == "baked");
    CHECK(read_all(p.file("assets/models/crate.normal.png")) != mine);
    CHECK(read_all(p.file("assets/models/crate.paint.png")) == painted);
    CHECK(p.exists("assets/models/crate.paint_2.png"));
    CHECK(r["warnings"].dump().find("crate.paint_2.png") != std::string::npos);
    // and from then on the files are the model's
    CHECK(p.ok("model.texture", {{"path", kCrate}, {"set", {{"ao", true}}}, {"picture", false}})["bake"]["state"] ==
          "baked");
}

TEST_CASE(
    "model.texture: a user's file with the name of a lodChain or collider file stops the bake before any picture") {
    for (const char* ready :
         {R"({"lodChain": {"enabled": true, "levels": 2}})", R"({"collider": {"shape": "decomposed"}})"}) {
        CAPTURE(ready);
        for (const char* name : {"crate.prefab.json", "crate.lod1.glb", "crate.collider1.glb"}) {
            CAPTURE(name);
            const bool chain = std::string(ready).find("lodChain") != std::string::npos;
            const bool clash =
                std::string(name) == "crate.prefab.json" || (std::string(name) == "crate.lod1.glb") == chain;
            AssetsProject p;
            Json doc = parse_json(kCrateDoc, "crate").value();
            doc["gameReady"] = parse_json(ready, "gameReady").value();
            write_all(p.file(kCrate), dump_json(doc));
            const std::string rel = std::string("assets/models/") + name;
            write_all(p.file(rel), "not the model's");
            auto r = p.call("model.texture", {{"path", kCrate}, {"set", {{"size", 64}}}, {"picture", false}});
            const std::string said = r.ok ? r.result.dump() : r.error.dump();
            INFO(said);
            CHECK(read_all(p.file(rel)) == "not the model's");
            CHECK((said.find("Nothing was written") != std::string::npos) == clash);
            for (const char* made : {"crate.glb", "crate.uv.png", "crate.base.png", "crate.texture.image.json"})
                CHECK(p.exists(std::string("assets/models/") + made) == !clash);
        }
    }
}

TEST_CASE("model.texture: a channel document that cannot be written stops the bake before anything is written") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    // height is the last channel: the others come before it
    write_all(p.file("assets/models/crate.height.image.json"),
              R"({"format": "factoria.image/1", "width": 4, "height": 4, "layers": []})");
    auto r = p.call("model.texture", {{"path", kCrate},
                                      {"set", {{"size", 64}, {"wear", Json::array({{{"preset", "drips"}}})}}},
                                      {"picture", false}});
    const std::string said = r.ok ? r.result.dump() : r.error.dump();
    CHECK(said.find("crate.height.image.json") != std::string::npos);
    for (const char* made : {"glb", "base.png", "wear.png", "texture.image.json", "roughness.image.json", "paint.png"})
        CHECK_FALSE(p.exists(std::string("assets/models/crate.") + made));
}

TEST_CASE("model.bake_maps: position and normal are written on request, with the bounds they are read against") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    const Json r =
        p.ok("model.bake_maps", {{"path", kCrate}, {"size", 64}, {"maps", Json::array({"position", "normal"})}});
    CHECK(r["report"]["maps"].empty());
    CHECK(r["$image"]["temporary"] == true);
    CHECK(r["bounds"]["min"][1].get<double>() == doctest::Approx(-0.5));
    CHECK(r["bounds"]["max"][1].get<double>() == doctest::Approx(0.5));
    p.ok("model.texture",
         {{"path", kCrate}, {"set", {{"size", 64}, {"maps", {{"write", Json::array({"position", "normal"})}}}}}});
    CHECK(p.exists("assets/models/crate.position.png"));
    CHECK(p.exists("assets/models/crate.normal.png"));
}

TEST_CASE("model.bake_maps: measures ao, curvature and thickness in the atlas without writing anything") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    const std::string before = read_all(p.file(kCrate));
    const Json r = p.ok("model.bake_maps", {{"path", kCrate}, {"size", 128}, {"samples", 8}});
    CHECK(r["size"] == 128);
    CHECK(r["uvAdded"]["method"] == "unwrap");
    REQUIRE(r["report"]["maps"].size() == 3);
    for (const Json& m : r["report"]["maps"]) {
        CHECK(m["min"].get<double>() <= m["mean"].get<double>());
        CHECK(m["mean"].get<double>() <= m["max"].get<double>());
        CHECK(m["max"].get<double>() <= 1.0);
    }
    CHECK(r["report"]["texels"].get<int>() > 3000);
    CHECK(r["$image"]["temporary"] == true);
    CHECK(read_all(p.file(kCrate)) == before);
    CHECK_FALSE(p.exists("assets/models/crate.glb"));
    // the same call gives the same numbers
    CHECK(p.ok("model.bake_maps", {{"path", kCrate}, {"size", 128}, {"samples", 8}, {"picture", false}})["report"] ==
          r["report"]);
    // one map; the document's own texturing.maps are the defaults
    const Json one = p.ok("model.bake_maps",
                          {{"path", kCrate}, {"size", 64}, {"maps", Json::array({"curvature"})}, {"picture", false}});
    CHECK(one["report"]["maps"].size() == 1);
    CHECK(one["report"]["maps"][0]["name"] == "curvature");
    CHECK_FALSE(one.contains("$image"));
    auto bad = p.call("model.bake_maps", {{"path", kCrate}, {"maps", Json::array({"curvatur"})}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("curvature") != std::string::npos);
    CHECK_FALSE(p.call("model.bake_maps", {{"path", kCrate}, {"size", 5}}).ok);
}

TEST_CASE("model.create and model.edit: the texturing and vertexColors sections can be given with the document and "
          "replaced through the document operation") {
    AssetsProject p;
    const Json r = p.ok("model.create", {{"path", kCrate},
                                         {"nodes", Json::array({{{"op", "box"}, {"part", "body"}}})},
                                         {"uv", {{"method", "unwrap"}}},
                                         {"texturing", {{"size", 64}, {"ao", true}}},
                                         {"vertexColors", {{"color", "#80a0c0"}}}});
    CHECK(r["texture"]["document"] == "assets/models/crate.texture.image.json");
    CHECK(r["measurements"]["vertexColors"]["coloredTriangles"] == 12);
    CHECK(p.exists("assets/models/crate.occlusion.png"));
    const Json info = p.ok("model.info", {{"path", kCrate}, {"evaluate", false}});
    CHECK(info["texturing"]["size"] == 64);
    CHECK(info["vertexColors"]["color"] == "#80a0c0");
    CHECK(info["bake"]["state"] == "fresh");
    p.ok("model.edit", {{"path", kCrate}, {"op", "document"}, {"texturing", nullptr}, {"vertexColors", nullptr}});
    CHECK_FALSE(p.exists("assets/models/crate.occlusion.png"));
    CHECK_FALSE(p.ok("model.info", {{"path", kCrate}, {"evaluate", false}}).contains("texturing"));
    // texturing without a uv section is refused by the document check, with the fix
    auto bad = p.call("model.create", {{"path", "assets/models/other.model.json"}, {"texturing", {{"size", 64}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("uv") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/other.model.json"));
}

TEST_CASE("docs/modeling/MODELING_EDITING.md: the examples of Texturing are valid documents") {
    namespace stdfs = std::filesystem;
    const std::string text = read_text(stdfs::path(FA_REPO_ROOT) / "docs" / "modeling" / "MODELING_EDITING.md");
    const std::size_t from = text.find("\n## Texturing\n"), to = text.size();
    REQUIRE(from != std::string::npos);
    REQUIRE(to != std::string::npos);
    int found = 0;
    for (std::size_t at = text.find("```json\n", from); at != std::string::npos && at < to;
         at = text.find("```json\n", at + 1)) {
        const std::size_t begin = at + 8, end = text.find("```", begin);
        REQUIRE(end != std::string::npos);
        std::string block = text.substr(begin, end - begin);
        const std::size_t dots = block.find("[ ... ]");
        REQUIRE(dots != std::string::npos);  // the examples leave the nodes out; a box stands in for them
        block.replace(dots, 7, R"([{"op": "box", "part": "body", "size": [1, 1, 1]}])");
        ++found;
        auto json = parse_json(block, "MODELING_EDITING.md");
        REQUIRE_MESSAGE(json.ok(), (json.ok() ? std::string() : json.error().to_string()));
        auto doc = parse_model_doc(*json, "MODELING_EDITING.md");
        CHECK_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    }
    CHECK(found == 2);
}

// ---- texturing.fills: node graph materials painted over the surface -------------------------------------------------

namespace {

const char* kMoss = "assets/materials/moss.material.json";

// A material of one node graph: `albedo` over the whole surface, rough 1, metal 1, lit green where `emission`.
std::string graph_material(const Json& albedo, double roughness = 0.2) {
    return Json({{"format", "factoria.material/1"},
                 {"shader", "shaders/moss.surface.glsl"},
                 {"params", {{"tone", {{"type", "vec3"}, {"default", albedo}, {"doc", "The colour."}}}}},
                 {"graph",
                  {{"nodes", Json::array({{{"id", "c"}, {"type", "param"}, {"param", "tone"}},
                                          {{"id", "out"},
                                           {"type", "output"},
                                           {"inputs", {{"roughness", roughness}, {"metallic", 1}}}}})},
                   {"links", Json::array({{{"from", "c.value"}, {"to", "out.albedo"}}})}}}})
        .dump(1);
}

Json fill_set(Json fill = {{"material", kMoss}}) { return {{"size", 128}, {"fills", Json::array({std::move(fill)})}}; }

std::vector<std::string> layer_names(const AssetsProject& p, const std::string& rel) {
    std::vector<std::string> out;
    const Json doc = parse_json(read_all(p.file(rel)), rel).value();
    for (const Json& l : doc["layers"]) out.push_back(l["name"].get<std::string>());
    return out;
}

// The texels of a picture that are the given colour.
int count_of(const Image& img, Rgba c) {
    int n = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Rgba at = get(img, x, y);
            if (at.r == c.r && at.g == c.g && at.b == c.b && at.a == c.a) ++n;
        }
    return n;
}

}  // namespace

TEST_CASE("model.texture fills: a colour over 1 is cut to 1, and the bake says so") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    write_all(p.file(kMoss), graph_material({0, 3, 0}));
    const std::string bright =
        p.ok("model.texture", {{"path", kCrate}, {"set", fill_set()}, {"picture", false}}).dump();
    CHECK(bright.find("values over 1") != std::string::npos);
    CHECK(count_of(read_png(p.file("assets/models/crate.fill_1_base.png")), {0, 255, 0, 255}) > 4000);
    write_all(p.file(kMoss), graph_material({0, 1, 0}));
    const std::string plain =
        p.ok("model.texture", {{"path", kCrate}, {"set", {{"ao", true}}}, {"picture", false}}).dump();
    CHECK(plain.find("values over 1") == std::string::npos);
}

TEST_CASE("model.texture fills: a graph material is painted into its channels, under what was painted") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    write_all(p.file(kMoss), graph_material({0, 1, 0}));
    const Json plain = p.ok("model.texture", {{"path", kCrate}, {"set", {{"size", 128}}}, {"picture", false}});
    const std::string before = read_all(p.file("assets/models/crate.texture.png"));
    const std::string glbBefore = read_all(p.file("assets/models/crate.glb"));
    const Json r = p.ok(
        "model.texture",
        {{"path", kCrate},
         {"set",
          {{"fills",
            Json::array({{{"name", "moss"}, {"material", kMoss}, {"channels", {"metal", "base", "roughness"}}}})}}},
         {"picture", false}});
    INFO(r.dump());
    REQUIRE(r.value("texture", Json::object()).value("report", Json::object()).contains("fills"));
    CHECK(r["texture"]["report"]["fills"][0]["coverage"].get<double>() > 0.3);
    CHECK(layer_names(p, "assets/models/crate.texture.image.json") ==
          std::vector<std::string>{"model: base", "model: fill moss", "model: uv", "paint"});
    CHECK(layer_names(p, "assets/models/crate.roughness.image.json") == std::vector<std::string>{"model: fill moss"});
    const Image base = read_png(p.file("assets/models/crate.fill_1_base.png"));
    CHECK(base.width == 128);
    CHECK(count_of(base, {0, 255, 0, 255}) > 4000);
    const Image rough = read_png(p.file("assets/models/crate.fill_1_roughness.png"));
    CHECK(count_of(rough, {51, 51, 51, 255}) > 4000);
    CHECK(count_of(read_png(p.file("assets/models/crate.fill_1_metal.png")), {255, 255, 255, 255}) > 4000);
    CHECK(count_of(read_png(p.file("assets/models/crate.texture.png")), {0, 255, 0, 255}) > 4000);
    CHECK(read_all(p.file("assets/models/crate.glb")).find("metallicRoughnessTexture") != std::string::npos);
    CHECK(model_bake_status(p.dir, kCrate).state == ModelBakeState::Fresh);

    // the same bytes again
    const std::string pixels = read_all(p.file("assets/models/crate.fill_1_base.png"));
    const std::string composed = read_all(p.file("assets/models/crate.texture.png"));
    p.ok("model.bake", {{"path", kCrate}, {"force", true}});
    CHECK(read_all(p.file("assets/models/crate.fill_1_base.png")) == pixels);
    CHECK(read_all(p.file("assets/models/crate.texture.png")) == composed);

    // the material changes: stale, and the next bake paints what it says now
    write_all(p.file(kMoss), graph_material({0, 0, 1}));
    CHECK(model_bake_status(p.dir, kCrate).state == ModelBakeState::Stale);
    // what was painted by hand stays on top
    Image paint = read_png(p.file("assets/models/crate.paint.png"));
    fill_rect(paint, 20, 20, 10, 10, {255, 0, 0, 255});
    write_png(p.file("assets/models/crate.paint.png"), paint);
    p.ok("model.bake", {{"path", kCrate}});
    const Image out = read_png(p.file("assets/models/crate.texture.png"));
    CHECK(count_of(out, {0, 0, 255, 255}) > 4000);
    CHECK(count_of(out, {0, 255, 0, 255}) == 0);
    CHECK(get(out, 25, 25).r == 255);
    CHECK(get(out, 25, 25).b == 0);
    CHECK(model_bake_status(p.dir, kCrate).state == ModelBakeState::Fresh);

    // the fill goes: its layers and pictures go, and the model is as before it (but for the paint)
    write_png(p.file("assets/models/crate.paint.png"), make_image(128, 128, {0, 0, 0, 0}));
    p.ok("model.texture", {{"path", kCrate}, {"set", {{"fills", nullptr}}}, {"picture", false}});
    for (const char* f : {"base", "roughness", "metal"})
        CHECK_FALSE(p.exists(std::string("assets/models/crate.fill_1_") + f + ".png"));
    CHECK(layer_names(p, "assets/models/crate.texture.image.json") ==
          std::vector<std::string>{"model: base", "model: uv", "paint"});
    CHECK(layer_names(p, "assets/models/crate.roughness.image.json").empty());
    CHECK(read_all(p.file("assets/models/crate.texture.png")) == before);
    CHECK(read_all(p.file("assets/models/crate.glb")).find("metallicRoughnessTexture") == std::string::npos);
    CHECK_FALSE(plain.empty());
}

TEST_CASE("model.texture fills: params, mask, parts and the textures the graph reads") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    write_png(p.file("assets/textures/bark.png"), solid_image(4, Rgba{200, 100, 50, 255}));
    write_all(p.file(kMoss),
              Json({{"format", "factoria.material/1"},
                    {"shader", "shaders/moss.surface.glsl"},
                    {"textures", {{"bark", {{"default", "assets/textures/bark.png"}, {"doc", "Bark."}}}}},
                    {"graph",
                     {{"nodes", Json::array({{{"id", "t"}, {"type", "texture"}, {"texture", "bark"}},
                                             {{"id", "out"}, {"type", "output"}}})},
                      {"links", Json::array({{{"from", "t.rgb"}, {"to", "out.albedo"}}})}}}})
                  .dump());
    const Json r =
        p.ok("model.texture",
             {{"path", kCrate}, {"set", fill_set({{"material", kMoss}, {"opacity", 0.5}})}, {"picture", false}});
    const Image half = read_png(p.file("assets/models/crate.fill_1_base.png"));
    CHECK(count_of(half, {200, 100, 50, 128}) > 4000);
    CHECK(layer_names(p, "assets/models/crate.texture.image.json")[1] == "model: fill fill1");

    // a texture the graph reads makes the model stale too
    write_png(p.file("assets/textures/bark.png"), solid_image(4, Rgba{10, 20, 30, 255}));
    CHECK(model_bake_status(p.dir, kCrate).state == ModelBakeState::Stale);
    p.ok("model.bake", {{"path", kCrate}});
    CHECK(count_of(read_png(p.file("assets/models/crate.fill_1_base.png")), {10, 20, 30, 128}) > 4000);

    // a mask limits where it goes; a part that is not there leaves it empty and the bake says so
    const Json edges = p.ok("model.texture", {{"path", kCrate},
                                              {"set", fill_set({{"material", kMoss}, {"mask", {{"mask", "edges"}}}})},
                                              {"picture", false}});
    const double some = edges["texture"]["report"]["fills"][0]["coverage"].get<double>();
    CHECK(some > 0);
    CHECK(some < 0.6);
    const Json rest = p.ok("model.texture",
                           {{"path", kCrate},
                            {"set", fill_set({{"material", kMoss}, {"mask", {{"mask", "edges"}, {"invert", true}}}})},
                            {"picture", false}});
    CHECK(rest["texture"]["report"]["fills"][0]["coverage"].get<double>() > some);
    // what the commands report can be given back as it is
    const Json reported = p.ok("model.info", {{"path", kCrate}})["texturing"]["fills"];
    CHECK(reported[0]["mask"]["mask"] == "edges");
    CHECK(reported[0]["mask"]["invert"] == true);
    const Json back = p.ok("model.texture", {{"path", kCrate}, {"set", {{"fills", reported}}}, {"picture", false}});
    CHECK(back["bake"]["state"] != "failed");
    const Json none =
        p.ok("model.texture",
             {{"path", kCrate}, {"set", fill_set({{"material", kMoss}, {"parts", {"lid"}}})}, {"picture", false}});
    CHECK(none.dump().find("fill \\\"fill1\\\" covers nothing") != std::string::npos);
    CHECK_FALSE(r.empty());
}

TEST_CASE("model.texture fills: what cannot be painted is refused before anything is written, saying why") {
    AssetsProject p;
    write_all(p.file(kCrate), kCrateDoc);
    const auto refused = [&p](const Json& set) {
        // the command fails (a document that says something wrong) or reports the bake as failed
        auto r = p.call("model.texture", {{"path", kCrate}, {"set", set}, {"picture", false}});
        const std::string said = r.ok ? r.result.value("bake", Json::object()).dump() : r.error.dump();
        CHECK((!r.ok || said.find("\"failed\"") != std::string::npos));
        for (const char* made : {"glb", "base.png", "texture.image.json", "fill_1_base.png"})
            CHECK_FALSE(p.exists(std::string("assets/models/crate.") + made));
        return said;
    };
    CHECK(refused(fill_set()).find("moss.material.json") != std::string::npos);  // no such file
    write_all(p.file(kMoss), "{ not json");
    CHECK(refused(fill_set()).find("moss.material.json") != std::string::npos);
    write_all(p.file(kMoss), R"({"format": "factoria.material/1", "shader": "shaders/m.surface.glsl",
        "graph": {"nodes": [{"id": "t", "type": "time"}, {"id": "out", "type": "output"}],
                  "links": [{"from": "t.value", "to": "out.roughness"}]}})");
    CHECK(refused(fill_set()).find("(time)") != std::string::npos);
    write_all(p.file(kMoss), graph_material({0, 1, 0}));
    CHECK(refused(fill_set({{"material", "../outside.material.json"}})).find("outside") != std::string::npos);
    CHECK(refused(fill_set({{"material", kMoss}, {"params", {{"tine", {1, 0, 0}}}}})).find("tone") !=
          std::string::npos);  // did you mean
    CHECK(refused(fill_set({{"material", kMoss}, {"channels", {"height"}}})).find("height") != std::string::npos);
    CHECK(refused(fill_set({{"material", kMoss}, {"channels", Json::array()}})).find("channels") != std::string::npos);
    Json nine = fill_set();
    for (int i = 0; i < 8; ++i) nine["fills"].push_back({{"material", kMoss}});
    CHECK(refused(nine).find("/texturing/fills") != std::string::npos);
    CHECK(refused(fill_set({{"name", "a"}})).find("material") != std::string::npos);
}
