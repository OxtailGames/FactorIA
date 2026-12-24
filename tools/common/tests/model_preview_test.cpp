// model.preview and model.check (docs/MODELING.md, "Looking at a model"), and the software rasterizer they share with the editor's Model panel
// (fa/tooling/model_view.h). The mesh checks themselves are tested in fa_scene (engine/scene/tests/test_model_check.cpp).
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <map>
#include <utility>

#include "asset_test_helpers.h"
#include "fa/core/image.h"
#include "fa/core/json_schema.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_view.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kCratePath = "assets/models/crate.model.json";
const char* kCrate = R"({"format":"factoria.model/1","nodes":[
    {"op":"rounded_box","size":[1,1,1],"radius":0.05,"position":[0,0.5,0],"part":"body"},
    {"op":"cylinder","radius":0.1,"height":0.4,"position":[0,1.2,0],"part":"post"}]})";

void write_doc(const AssetsProject& p, const char* rel, const char* text) {
    std::filesystem::create_directories(p.file(rel).parent_path());
    std::ofstream(p.file(rel), std::ios::binary) << text;
}

// A tiny .glb: one triangle with `targets` morph targets (position deltas only), the mesh named "face".
void write_morph_glb(const AssetsProject& p, const char* rel, int targets) {
    std::vector<std::uint8_t> bin;
    Json accessors = Json::array(), views = Json::array();
    auto add = [&](const std::vector<float>& v) {
        views.push_back({{"buffer", 0}, {"byteOffset", bin.size()}, {"byteLength", v.size() * 4}});
        const auto* b = reinterpret_cast<const std::uint8_t*>(v.data());
        bin.insert(bin.end(), b, b + v.size() * 4);
        accessors.push_back(
            {{"bufferView", views.size() - 1}, {"componentType", 5126}, {"count", v.size() / 3}, {"type", "VEC3"}});
        return int(accessors.size()) - 1;
    };
    const int pos = add({1, 0, 0, 0, 1, 0, 0, 0, 0});
    Json tgts = Json::array();
    for (int t = 0; t < targets; ++t) tgts.push_back({{"POSITION", add({0, 0.1f, 0, 0, 0.1f, 0, 0, 0.1f, 0})}});
    Json doc = {{"asset", {{"version", "2.0"}}},
                {"scene", 0},
                {"scenes", Json::array({Json{{"nodes", Json::array({0})}}})},
                {"nodes", Json::array({Json{{"mesh", 0}}})},
                {"meshes", Json::array({Json{{"name", "face"},
                                             {"primitives", Json::array({Json{{"attributes", {{"POSITION", pos}}},
                                                                              {"targets", tgts}}})}}})},
                {"accessors", accessors},
                {"bufferViews", views},
                {"buffers", Json::array({Json{{"byteLength", bin.size()}}})}};
    std::string js = doc.dump();
    while (js.size() % 4) js += ' ';
    std::vector<std::uint8_t> out;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
    };
    u32(0x46546C67);
    u32(2);
    u32(std::uint32_t(12 + 8 + js.size() + 8 + bin.size()));
    u32(std::uint32_t(js.size()));
    u32(0x4E4F534A);
    out.insert(out.end(), js.begin(), js.end());
    u32(std::uint32_t(bin.size()));
    u32(0x004E4942);
    out.insert(out.end(), bin.begin(), bin.end());
    std::filesystem::create_directories(p.file(rel).parent_path());
    std::ofstream(p.file(rel), std::ios::binary)
        .write(reinterpret_cast<const char*>(out.data()), std::streamsize(out.size()));
}

Image load_picture(const Json& result) {
    REQUIRE(result.contains("$image"));
    auto img = load_image(result["$image"]["path"].get<std::string>());
    REQUIRE_MESSAGE(img.ok(), (img.ok() ? std::string() : img.error().message));
    return std::move(*img);
}

std::size_t differing_pixels(const Image& a, const Image& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    std::size_t n = 0;
    for (std::size_t i = 0; i + 3 < a.rgba.size(); i += 4)
        if (a.rgba[i] != b.rgba[i] || a.rgba[i + 1] != b.rgba[i + 1] || a.rgba[i + 2] != b.rgba[i + 2]) ++n;
    return n;
}

MeshData built_mesh(const char* text) {
    auto doc = parse_model_doc(parse_json(text, "t").value(), "t.model.json");
    REQUIRE(doc.ok());
    auto b = evaluate_model(*doc);
    REQUIRE(b.ok());
    return std::move(b->data);
}

}  // namespace

// ---- the rasterizer ---------------------------------------------------------------------------------------------------------

TEST_CASE("model view: a box seen from the front fills the middle, the corners stay background, and the same view is "
          "the same pixels") {
    const MeshData box = built_mesh(R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,1,1]}]})");
    ModelViewItem item;
    item.mesh = &box;
    ModelViewOptions o;
    o.width = o.height = 128;
    o.ground = false;
    o.yawDeg = 0;
    o.pitchDeg = 0;
    o.orthographic = true;
    const Image a = render_model_view({item}, o), b = render_model_view({item}, o);
    REQUIRE(a.width == 128);
    REQUIRE(a.height == 128);
    CHECK(differing_pixels(a, b) == 0);
    const auto px = [&](int x, int y) { return a.rgba.data() + (std::size_t(y) * 128 + std::size_t(x)) * 4; };
    CHECK(px(64, 64)[0] > 60);              // lit surface
    CHECK(px(2, 2)[0] == 33);               // background 0.13 * 255
    CHECK(px(2, 125)[2] == px(125, 2)[2]);  // corners are the same background
}

TEST_CASE("model view: the inside of a surface is dark red") {
    MeshData box = built_mesh(R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,1,1]}]})");
    for (std::size_t i = 0; i + 2 < box.indices.size(); i += 3) std::swap(box.indices[i + 1], box.indices[i + 2]);
    ModelViewItem item;
    item.mesh = &box;
    ModelViewOptions o;
    o.width = o.height = 96;
    o.ground = false;
    o.yawDeg = 20;
    o.pitchDeg = 15;
    const Image img = render_model_view({item}, o);
    const std::uint8_t* c = img.rgba.data() + (std::size_t(48) * 96 + 48) * 4;
    CHECK(c[0] > c[1] + 40);
    CHECK(c[0] > c[2] + 40);
}

TEST_CASE("model view: wireframe and highlighted parts change the picture, hidden-line wireframe draws no surface") {
    const MeshData m = built_mesh(kCrate);
    ModelViewItem item;
    item.mesh = &m;
    ModelViewOptions o;
    o.width = o.height = 160;
    o.ground = false;
    const Image shaded = render_model_view({item}, o);
    o.wireframe = true;
    const Image both = render_model_view({item}, o);
    CHECK(differing_pixels(shaded, both) > 200);
    o.wireframe = false;
    item.highlightPart = "post";
    const Image lit = render_model_view({item}, o);
    CHECK(differing_pixels(shaded, lit) > 50);
    o.shaded = false;
    o.wireframe = true;
    item.highlightPart.clear();
    const Image wire = render_model_view({item}, o);
    // a hidden-line view is mostly background
    std::size_t background = 0;
    for (std::size_t i = 0; i + 3 < wire.rgba.size(); i += 4)
        background += wire.rgba[i] == 33 && wire.rgba[i + 1] == 36 && wire.rgba[i + 2] == 43;
    CHECK(background > wire.rgba.size() / 4 * 7 / 10);
}

TEST_CASE("model view: the reference figure is 1.8 m tall and stands on the ground") {
    const MeshData& f = model_reference_figure();
    REQUIRE_FALSE(f.positions.empty());
    float lo = 1e9f, hi = -1e9f;
    for (std::size_t i = 1; i < f.positions.size(); i += 3) {
        lo = std::min(lo, f.positions[i]);
        hi = std::max(hi, f.positions[i]);
    }
    CHECK(lo == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(hi == doctest::Approx(1.8f).epsilon(0.001));
    const Vec3 off = reference_figure_offset({-1, 0, -1}, {1, 2, 1});
    CHECK(off.x > 1.0f);
    CHECK(off.y == 0.0f);
}

// ---- model.preview ----------------------------------------------------------------------------------------------------------

TEST_CASE("model.preview: a turntable sheet next to the 1.8 m figure, as a PNG") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    const Json r = p.ok("model.preview", {{"path", kCratePath}});
    CHECK(r["$image"]["temporary"] == true);
    const Image img = load_picture(r);
    CHECK(img.width == r["picture"]["width"].get<int>());
    CHECK(img.height == r["picture"]["height"].get<int>());
    CHECK(r["views"].size() == 6);
    CHECK(r["views"][0]["yaw"] == 30.0);
    CHECK(r["views"][1]["yaw"] == 90.0);
    CHECK(r["stats"]["triangles"].get<int>() > 100);
    CHECK(r["stats"]["bounds"]["size"][1].get<double>() == doctest::Approx(1.4).epsilon(0.01));
    CHECK(r["stats"]["heightVersusFigure"].get<double>() == doctest::Approx(1.4 / 1.8).epsilon(0.01));
    CHECK(r["stats"]["parts"].size() == 2);
    // the sheet is not blank: many pixels differ from the header colour
    std::size_t plain = 0;
    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4)
        plain += img.rgba[i] == img.rgba[0] && img.rgba[i + 1] == img.rgba[1] && img.rgba[i + 2] == img.rgba[2];
    CHECK(plain < img.rgba.size() / 4 * 8 / 10);
    // nothing was written to the project besides the temporary picture
    CHECK_FALSE(p.exists("assets/models/crate.glb"));
    CHECK(r["nextSteps"].size() >= 2);
}

TEST_CASE("model.preview: the same call draws the same pixels; the options change them") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    const Image a = load_picture(p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}}));
    const Image b = load_picture(p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}}));
    CHECK(differing_pixels(a, b) == 0);
    const Image noFigure =
        load_picture(p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}, {"figure", false}}));
    CHECK(differing_pixels(a, noFigure) > 500);
    const Image wire =
        load_picture(p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}, {"mode", "shaded_wireframe"}}));
    CHECK(differing_pixels(a, wire) > 500);
    // An analysis mode is a measurement: the ground grid is not drawn into it (nor the wireframe, which it ignores).
    const Image density = load_picture(
        p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}, {"mode", "overdraw"}, {"ground", true}}));
    CHECK(differing_pixels(
              density,
              load_picture(p.ok("model.preview",
                                {{"path", kCratePath}, {"cell", 160}, {"mode", "overdraw"}, {"ground", false}}))) == 0);
    const Image part = load_picture(p.ok("model.preview", {{"path", kCratePath}, {"cell", 160}, {"part", "post"}}));
    CHECK(differing_pixels(a, part) > 100);
}

TEST_CASE("model.preview: 4 to 8 views, laid out in a grid") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    const Json four = p.ok("model.preview", {{"path", kCratePath}, {"views", 4}, {"yaw", 0}, {"cell", 128}});
    CHECK(four["picture"]["columns"] == 2);
    CHECK(four["picture"]["rows"] == 2);
    CHECK(four["views"][2]["yaw"] == 180.0);
    const Json eight = p.ok("model.preview", {{"path", kCratePath}, {"views", 8}, {"cell", 128}, {"pitch", 35}});
    CHECK(eight["picture"]["columns"] == 4);
    CHECK(eight["picture"]["rows"] == 2);
    CHECK(eight["views"][7]["pitch"] == 35.0);
    CHECK(eight["picture"]["width"].get<int>() > four["picture"]["width"].get<int>());
}

TEST_CASE("model.preview: mistakes say what is allowed and what was meant") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    auto few = p.call("model.preview", {{"path", kCratePath}, {"views", 3}});
    REQUIRE_FALSE(few.ok);
    CHECK(few.error.dump().find("4") != std::string::npos);
    auto mode = p.call("model.preview", {{"path", kCratePath}, {"mode", "wirefram"}});
    REQUIRE_FALSE(mode.ok);
    CHECK(mode.error.dump().find("wireframe") != std::string::npos);
    auto part = p.call("model.preview", {{"path", kCratePath}, {"part", "pots"}});
    REQUIRE_FALSE(part.ok);
    CHECK(part.error.dump().find("post") != std::string::npos);
    auto missing = p.call("model.preview", {{"path", "assets/models/crat.model.json"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error.dump().find("crate.model.json") != std::string::npos);
    auto none = p.call("model.preview", Json::object());
    REQUIRE_FALSE(none.ok);
    CHECK(none.error.dump().find("path") != std::string::npos);
    auto typo = p.call("model.preview", {{"path", kCratePath}, {"view", 4}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find("views") != std::string::npos);
    auto bad = p.call("model.preview", {{"document", {{"nodes", Json::array({{{"op", "bxo"}}})}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("box") != std::string::npos);
}

TEST_CASE("model.preview: out keeps the PNG in the project and does not overwrite by accident") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    const Json r = p.ok("model.preview", {{"path", kCratePath}, {"out", "docs/review/crate.png"}, {"cell", 128}});
    CHECK(r["written"] == "docs/review/crate.png");
    CHECK(p.exists("docs/review/crate.png"));
    CHECK_FALSE(r["$image"].contains("temporary"));
    auto again = p.call("model.preview", {{"path", kCratePath}, {"out", "docs/review/crate.png"}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error.dump().find("overwrite") != std::string::npos);
    p.ok("model.preview", {{"path", kCratePath}, {"out", "docs/review/crate.png"}, {"overwrite", true}, {"cell", 128}});
    auto notPng = p.call("model.preview", {{"path", kCratePath}, {"out", "docs/crate.jpg"}});
    REQUIRE_FALSE(notPng.ok);
}

TEST_CASE("model.preview: it draws the mesh the game gets, with the gameReady origin applied") {
    AssetsProject p;
    write_doc(
        p, "assets/models/lamp.model.json",
        R"({"format":"factoria.model/1","gameReady":{"origin":"bottom_center"},"nodes":[{"op":"cylinder","radius":0.2,"height":1,"position":[3,5,2]}]})");
    const Json r = p.ok("model.preview", {{"path", "assets/models/lamp.model.json"}, {"cell", 128}, {"views", 4}});
    CHECK(r["stats"]["mesh"] == "gameReady");
    CHECK(r["stats"]["bounds"]["min"][1].get<double>() == doctest::Approx(0.0).epsilon(0.001));
    CHECK(r["stats"]["bounds"]["min"][0].get<double>() == doctest::Approx(-0.2).epsilon(0.01));
}

// ---- model.check ------------------------------------------------------------------------------------------------------------

TEST_CASE("model.check: with no document it lists the checks and the platform budgets of model.game_ready") {
    AssetsProject p;
    const Json r = p.ok("model.check", Json::object());
    REQUIRE(r.contains("checks"));
    std::vector<std::string> codes;
    for (const Json& c : r["checks"]) codes.push_back(c["code"].get<std::string>());
    for (const char* code : {"inside_out", "open_edges", "scale", "triangle_budget"})
        CHECK(std::find(codes.begin(), codes.end(), code) != codes.end());
    CHECK(r["platformBudgets"].size() == 3);
    CHECK(r["platformBudgets"][0].contains("morphTargets"));
    CHECK(r["platformBudgets"][0].contains("morphVertices"));
    // The morph budgets printed per platform (docs/modeling/MODELING_GAME.md, "Game-ready models").
    std::map<std::string, std::pair<long long, long long>> morph;
    for (const Json& b : r["platformBudgets"])
        morph[b["platform"].get<std::string>()] = {b["morphTargets"].get<long long>(),
                                                   b["morphVertices"].get<long long>()};
    REQUIRE(morph.size() == 3);
    CHECK(morph["desktop"] == std::make_pair(64LL, 4000000LL));
    CHECK(morph["mobile"] == std::make_pair(16LL, 500000LL));
    CHECK(morph["web"] == std::make_pair(32LL, 1000000LL));
    CHECK(r["referenceFigure"]["height"] == 1.8);
}

TEST_CASE(
    "model.check: a document whose `mesh` node reads a .glb with morph targets says the editable mesh drops them") {
    AssetsProject p;
    write_morph_glb(p, "assets/face.glb", 260);
    // Two `mesh` nodes read the same file: its mesh is summarised once, so the finding lists it once.
    write_doc(p, "assets/models/face.model.json",
              R"({"format":"factoria.model/1","nodes":[{"op":"mesh","source":"assets/face.glb"},
                  {"op":"mesh","source":"assets/face.glb","position":[2,0,0]}]})");
    const Json r = p.ok("model.check", {{"path", "assets/models/face.model.json"}});
    const Json* dropped = nullptr;
    const Json* many = nullptr;
    for (const Json& f : r["findings"]) {
        if (f["code"] == "morph_editable_dropped") dropped = &f;
        if (f["code"] == "morph_too_many") many = &f;
    }
    REQUIRE(dropped != nullptr);
    const std::string msg = (*dropped)["message"].get<std::string>();
    CHECK(msg.find("'face' in assets/face.glb") != std::string::npos);
    CHECK(msg.find("'face' in assets/face.glb, 'face'") == std::string::npos);  // once, not once per `mesh` node
    REQUIRE(many != nullptr);
    CHECK((*many)["message"].get<std::string>().find("has 260") != std::string::npos);
    CHECK((*many)["message"].get<std::string>().find("if you use this .glb directly as a model") != std::string::npos);
    bool noNormals = false;
    for (const Json& f : r["findings"]) noNormals = noNormals || f["code"] == "morph_no_normals";
    CHECK(noNormals);
}

TEST_CASE(
    "model.check: a clean solid, then scale, open surfaces and budgets, each finding teaching where and how to fix") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    const Json clean = p.ok("model.check", {{"path", kCratePath}});
    CHECK(clean["ok"] == true);
    CHECK(clean["errors"] == 0);
    CHECK(clean["findings"].empty());
    CHECK(clean["mesh"]["openEdges"] == 0);
    CHECK(clean["mesh"]["pieces"] == 2);
    CHECK(clean["mesh"]["height"].get<double>() == doctest::Approx(1.4).epsilon(0.01));
    CHECK(clean["checked"]["platforms"].size() == 3);

    const Json scale = p.ok("model.check", {{"path", kCratePath}, {"expectedHeight", 14}});
    REQUIRE(scale["findings"].size() == 1);
    CHECK(scale["findings"][0]["code"] == "scale");
    CHECK(scale["findings"][0]["severity"] == "warning");
    CHECK(scale["findings"][0]["hint"].get<std::string>().find("scale") != std::string::npos);
    CHECK(scale["ok"] == true);  // a warning
    CHECK(p.ok("model.check", {{"path", kCratePath}, {"expectedHeight", 1.5}})["findings"].empty());

    write_doc(p, "assets/models/sheet.model.json",
              R"({"format":"factoria.model/1","nodes":[{"op":"grid","width":2,"depth":2}]})");
    const Json open = p.ok("model.check", {{"path", "assets/models/sheet.model.json"}});
    REQUIRE_FALSE(open["findings"].empty());
    CHECK(open["findings"][0]["code"] == "open_edges");
    CHECK(open["findings"][0]["count"].get<int>() > 0);
    CHECK_FALSE(open["findings"][0]["samples"].empty());
    CHECK(open["findings"][0]["bounds"]["min"].size() == 3);
    CHECK(open["findings"][0]["hint"].get<std::string>().find("ignore") != std::string::npos);
    const Json ignored =
        p.ok("model.check", {{"path", "assets/models/sheet.model.json"}, {"ignore", Json::array({"open_edges"})}});
    CHECK(ignored["findings"].empty());

    write_doc(
        p, "assets/models/ball.model.json",
        R"({"format":"factoria.model/1","nodes":[{"op":"sphere","radius":0.5,"segments":256,"rings":128,"position":[0,0.5,0]}]})");
    const Json budget = p.ok("model.check", {{"path", "assets/models/ball.model.json"}});
    std::vector<std::string> platforms;
    for (const Json& f : budget["findings"])
        if (f["code"] == "triangle_budget") platforms.push_back(f["platform"].get<std::string>());
    CHECK(platforms == std::vector<std::string>{"mobile", "web"});
    const Json mobile =
        p.ok("model.check", {{"path", "assets/models/ball.model.json"}, {"platforms", Json::array({"mobile"})}});
    CHECK(mobile["findings"].size() == 1);
    CHECK(mobile["checked"]["platforms"] == Json::array({"mobile"}));
}

TEST_CASE("model.check: the LODs of the document's gameReady make a budget finding information") {
    AssetsProject p;
    write_doc(
        p, "assets/models/ball.model.json",
        R"({"format":"factoria.model/1","gameReady":{"lods":[{"ratio":0.3}]},"nodes":[{"op":"sphere","radius":0.5,"segments":160,"rings":80,"position":[0,0.5,0]}]})");
    const Json r =
        p.ok("model.check", {{"path", "assets/models/ball.model.json"}, {"platforms", Json::array({"mobile"})}});
    REQUIRE(r["findings"].size() == 1);
    CHECK(r["findings"][0]["severity"] == "info");
    CHECK(r["findings"][0]["message"].get<std::string>().find("LOD1") != std::string::npos);
    CHECK(r["infos"] == 1);
    CHECK(r["warnings"] == 0);
}

TEST_CASE("model.check: mistakes teach") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    auto code = p.call("model.check", {{"path", kCratePath}, {"ignore", Json::array({"open_edge"})}});
    REQUIRE_FALSE(code.ok);
    CHECK(code.error.dump().find("open_edges") != std::string::npos);
    auto platform = p.call("model.check", {{"path", kCratePath}, {"platforms", Json::array({"mobil"})}});
    REQUIRE_FALSE(platform.ok);
    CHECK(platform.error.dump().find("mobile") != std::string::npos);
    auto height = p.call("model.check", {{"path", kCratePath}, {"expectedHeight", -1}});
    REQUIRE_FALSE(height.ok);
    auto typo = p.call("model.check", {{"path", kCratePath}, {"expectedHight", 1.8}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find("expectedHeight") != std::string::npos);
    auto both = p.call("model.check", {{"path", kCratePath}, {"document", Json::object()}});
    REQUIRE_FALSE(both.ok);
    auto bad = p.call("model.check", {{"document", {{"nodes", Json::array({{{"op", "box"}, {"sise", {1, 1, 1}}}})}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("size") != std::string::npos);
}

TEST_CASE("model.check: an inline document is checked without being written") {
    AssetsProject p;
    const Json r =
        p.ok("model.check", {{"document", {{"nodes", Json::array({{{"op", "box"}, {"size", {0.01, 0.01, 0.01}}}})}}}});
    REQUIRE_FALSE(r["findings"].empty());
    CHECK(r["path"] == "document");
    bool scale = false;
    for (const Json& f : r["findings"]) scale = scale || f["code"] == "scale";
    CHECK(scale);
}

// ---- the view modes (M88) -----------------------------------------------------------------------------------------------------

namespace {

// `layers` quads of 2 x 2 m in the plane z = 0 facing +Z (or, with `up`, in the plane y = 0 facing +Y), uvs 0..1, one material with `texture`.
MeshData quads(int layers, bool up, const char* texture, bool uvs = true) {
    MeshInput in;
    for (int l = 0; l < layers; ++l) {
        const std::uint32_t base = std::uint32_t(in.positions.size() / 3);
        const float d = 0.001f * float(l);
        const float p[4][3] = {{-1, -1, d}, {1, -1, d}, {1, 1, d}, {-1, 1, d}};
        const float q[4][3] = {{-1, d, 1}, {1, d, 1}, {1, d, -1}, {-1, d, -1}};  // counter-clockwise seen from +Y
        for (int i = 0; i < 4; ++i)
            for (int c = 0; c < 3; ++c) in.positions.push_back(up ? q[i][c] : p[i][c]);
        const float uv[4][2] = {{0, 1}, {1, 1}, {1, 0}, {0, 0}};
        if (uvs)
            for (int i = 0; i < 4; ++i) in.uvs.insert(in.uvs.end(), {uv[i][0], uv[i][1]});
        for (std::uint32_t k : {0u, 1u, 2u, 0u, 2u, 3u}) in.indices.push_back(base + k);
    }
    in.hasIndices = true;
    MeshSubmesh sm;
    sm.material.texture = texture;
    sm.count = kSubmeshToEnd;
    in.submeshes.push_back(sm);
    auto built = build_mesh_data(in);
    REQUIRE(built.ok());
    return std::move(*built);
}

ModelViewOptions flat_options(ModelViewMode mode) {
    ModelViewOptions o;
    o.width = o.height = 96;
    o.yawDeg = 0;
    o.pitchDeg = 0;
    o.orthographic = true;
    o.supersample = 1;
    o.mode = mode;
    return o;
}

struct Px {
    int r, g, b;
};
Px pixel(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    return {p[0], p[1], p[2]};
}

}  // namespace

TEST_CASE("model view modes: overdraw counts the triangles at each pixel and paints the GPU view's heat scale") {
    const MeshData one = quads(1, false, ""), two = quads(2, false, "");
    ModelViewItem a, b;
    a.mesh = &one;
    b.mesh = &two;
    const ModelViewOptions o = flat_options(ModelViewMode::Overdraw);
    const Image single = render_model_view({a}, o), stacked = render_model_view({b}, o);
    const Px corner = pixel(stacked, 0, 0), blue = pixel(single, 48, 48), green = pixel(stacked, 48, 48);
    CHECK(corner.r + corner.g + corner.b == 0);  // nothing drawn is black
    CHECK(blue.b > 180);                         // 1: dark blue
    CHECK(blue.g < 80);
    CHECK(green.g > 180);  // 2: green
    CHECK(green.b < 80);
    CHECK(green.r < 80);
    // Deterministic: the same input is the same bytes.
    CHECK(render_model_view({b}, o).rgba == stacked.rgba);
}

TEST_CASE("model view modes: uvDensity is green at one texel per pixel, red when stretched, grey with no texture, a "
          "checker with no uvs") {
    const MeshData plane = quads(1, false, "t.png");
    ModelViewItem item;
    item.mesh = &plane;
    ModelViewOptions o = flat_options(ModelViewMode::UvDensity);
    // The plane's width in pixels from the camera itself, so the texture can be that wide.
    const ModelViewFrame frame = frame_model_items({item});
    o.center = frame.center;
    o.radius = frame.radius;
    const ModelViewCamera cam = model_view_camera(o, frame.center, frame.radius);
    double x0 = 0, x1 = 0, y = 0, d = 0;
    REQUIRE(cam.project({-1, 0, 0}, x0, y, d));
    REQUIRE(cam.project({1, 0, 0}, x1, y, d));
    const int side = int(std::lround(x1 - x0));
    o.textureSizes["t.png"] = {side, side};
    const Px ok = pixel(render_model_view({item}, o), 48, 48);
    CHECK(ok.g > 180);
    CHECK(ok.r < 80);
    CHECK(ok.b < 80);
    o.textureSizes["t.png"] = {side * 8, side * 8};  // 8 texels a pixel: red
    const Px high = pixel(render_model_view({item}, o), 48, 48);
    CHECK(high.r > 200);
    CHECK(high.g < 60);
    o.textureSizes["t.png"] = {std::max(1, side / 8), std::max(1, side / 8)};  // 1/8 texel a pixel: blue
    const Px low = pixel(render_model_view({item}, o), 48, 48);
    CHECK(low.b > 200);
    CHECK(low.r < 60);
    o.textureSizes.clear();  // a texture of unknown size: plain grey
    const Px grey = pixel(render_model_view({item}, o), 48, 48);
    CHECK(grey.r == grey.g);
    CHECK(grey.g == grey.b);
    const MeshData bare = quads(1, false, "t.png", false);
    item.mesh = &bare;
    o.textureSizes["t.png"] = {side, side};
    const Image checker = render_model_view({item}, o);
    CHECK(differing_pixels(checker, render_model_view({item}, flat_options(ModelViewMode::Overdraw))) > 0);
    bool magenta = false;
    for (int yy = 30; yy < 66 && !magenta; ++yy)
        for (int xx = 30; xx < 66; ++xx) {
            const Px p = pixel(checker, xx, yy);
            if (p.r > 180 && p.b > 180 && p.g < 60) magenta = true;
        }
    CHECK(magenta);
}

TEST_CASE("model view modes: the normals of a +Y plane are green, and the same view is the same pixels") {
    const MeshData floor = quads(1, true, "");
    ModelViewItem item;
    item.mesh = &floor;
    ModelViewOptions o = flat_options(ModelViewMode::Normals);
    o.pitchDeg = 45;
    o.orthographic = false;
    const Image img = render_model_view({item}, o);
    const Px p = pixel(img, 48, 48);
    CHECK(p.g > 240);
    CHECK(p.r > 100);
    CHECK(p.r < 150);
    CHECK(p.b > 100);
    CHECK(p.b < 150);
    CHECK(render_model_view({item}, o).rgba == img.rgba);
}

TEST_CASE("model.preview: the analysis modes draw the picture, name their scale and refuse an unknown mode") {
    AssetsProject p;
    write_doc(p, kCratePath, kCrate);
    for (const char* mode : {"normals", "uvDensity", "overdraw"}) {
        const Json r = p.ok("model.preview", {{"path", kCratePath}, {"mode", mode}, {"views", 4}, {"cell", 128}});
        CHECK(r["mode"] == mode);
        const Image a = load_picture(r);
        CHECK(a.width > 0);
        const Image b =
            load_picture(p.ok("model.preview", {{"path", kCratePath}, {"mode", mode}, {"views", 4}, {"cell", 128}}));
        CHECK(a.rgba == b.rgba);
    }
    const CommandResult bad = p.call("model.preview", {{"path", kCratePath}, {"mode", "overdrawn"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.dump().find("overdraw") != std::string::npos);
}

namespace {

// How many pixels of an overdraw picture hold each layer count, from the heat colours (1 dark blue, 2 green, 4 yellow).
struct Layers {
    int one = 0, two = 0, other = 0, empty = 0;
};
Layers count_layers(const Image& img) {
    Layers l;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Px p = pixel(img, x, y);
            if (p.r + p.g + p.b == 0)
                ++l.empty;
            else if (p.b > 180 && p.g < 80)
                ++l.one;
            else if (p.g > 180 && p.r < 80 && p.b < 80)
                ++l.two;
            else
                ++l.other;
        }
    return l;
}

}  // namespace

TEST_CASE("model view modes: overdraw has no double count on the diagonal of a quad or the edges of a cube") {
    const MeshData quad = quads(1, false, "");
    ModelViewItem q;
    q.mesh = &quad;
    for (int size : {64, 96, 100, 128}) {
        ModelViewOptions o = flat_options(ModelViewMode::Overdraw);
        o.width = o.height = size;
        const Layers l = count_layers(render_model_view({q}, o));
        CHECK(l.two == 0);
        CHECK(l.other == 0);
        CHECK(l.one > 0);
    }
    const MeshData cube = built_mesh(R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,1,1]}]})");
    ModelViewItem c;
    c.mesh = &cube;
    for (double yaw : {0.0, 30.0}) {
        ModelViewOptions o = flat_options(ModelViewMode::Overdraw);
        o.yawDeg = yaw;
        o.pitchDeg = yaw > 0 ? 20 : 0;
        o.orthographic = false;
        o.width = o.height = 128;
        const Layers l = count_layers(render_model_view({c}, o));
        CHECK(l.one == 0);  // front and back faces both cover every pixel of the silhouette
        CHECK(l.other == 0);
        CHECK(l.two > 100);
    }
}
