// Painting on a model: the kernel (fa/tooling/model_paint.h) on small meshes whose uv islands are known, and the
// model.paint.* commands: the channel documents, the maps of the .glb, what stays untouched and what a failure puts back.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <map>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/scene/model_texture.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_paint.h"
#include "fa/tooling/model_paint_session.h"
#include "fa_test_paths.h"
#include "model_eval_cache.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kCrate = "assets/models/crate.model.json";
const char* kCrateDoc = R"({"format": "factoria.model/1",
    "materials": {"wood": {"color": [0.55, 0.35, 0.2, 1]}},
    "nodes": [{"op": "rounded_box", "id": "body", "size": [1, 1, 1], "radius": 0.08, "part": "body", "material": "wood"}],
    "uv": {"method": "unwrap"}, "texturing": {"size": 256}})";
const char* kPlainDoc = R"({"format": "factoria.model/1",
    "nodes": [{"op": "box", "id": "body", "size": [1, 1, 1], "part": "body"}]})";

// A rectangle of the plane z = 0 facing +z, shown by the uv rectangle (u0, v0)-(u1, v1); `turned` mirrors u, so that two
// neighbours in space are far apart in the atlas.
void add_quad(MeshData& mesh, float x0, float x1, float u0, float u1, bool turned, const std::string& part) {
    const auto base = std::uint32_t(mesh.vertex_count());
    const float ua = turned ? u1 : u0, ub = turned ? u0 : u1;
    const float corners[4][4] = {{x0, 0, ua, 0.9f}, {x1, 0, ub, 0.9f}, {x1, 1, ub, 0.1f}, {x0, 1, ua, 0.1f}};
    for (const auto& c : corners) {
        mesh.positions.insert(mesh.positions.end(), {c[0], c[1], 0});
        mesh.normals.insert(mesh.normals.end(), {0, 0, 1});
        mesh.uvs.insert(mesh.uvs.end(), {c[2], c[3]});
    }
    MeshSubmesh sm;
    sm.start = std::uint32_t(mesh.indices.size());
    sm.count = 6;
    sm.part = part;
    for (const std::uint32_t i : {0u, 1u, 2u, 0u, 2u, 3u}) mesh.indices.push_back(base + i);
    mesh.submeshes.push_back(sm);
}

// Two squares side by side (x in [-1, 0] and [0, 1]) with a seam between them.
MeshData two_islands() {
    MeshData mesh;
    add_quad(mesh, -1, 0, 0.05f, 0.45f, false, "left");
    add_quad(mesh, 0, 1, 0.55f, 0.95f, true, "right");
    mesh.hasUvs = true;
    return mesh;
}

PaintCanvas canvas_of(const MeshData& mesh, int size = 128) {
    auto canvas = PaintCanvas::prepare(mesh, size, 2);
    REQUIRE(canvas.ok());
    return std::move(*canvas);
}

PaintCoverage covered(const PaintCanvas& canvas, const PaintStroke& stroke) {
    auto out = canvas.stroke(stroke);
    REQUIRE_MESSAGE(out.ok(), out.error().message);
    return std::move(*out);
}

Image layer_of(const PaintCoverage& coverage, Vec4 color = {1, 0, 0, 1}) {
    Image image = make_image(coverage.size, coverage.size, Rgba{0, 0, 0, 0});
    PaintValue value;
    value.color = color;
    REQUIRE(paint_apply(image, coverage, value).ok());
    return image;
}

PaintStroke line(Vec3 a, Vec3 b, float radius) {
    PaintStroke s;
    s.points = {a, b};
    s.radius = radius;
    s.hardness = 1;
    return s;
}

std::string channel_png(const char* channel) { return std::string("assets/models/crate.") + channel + ".png"; }

struct Crate {
    AssetsProject p;
    Crate() { write_all(p.file(kCrate), kCrateDoc); }
    std::string glb() const { return read_all(p.file("assets/models/crate.glb")); }
    ModelBakeState state() const { return model_bake_status(p.dir, kCrate).state; }
    // a stroke along the middle of the front face
    Json stroke(Json extra) const {
        Json args = {{"path", kCrate},
                     {"points", Json::array({Json::array({-0.25, 0.0, 0.5}), Json::array({0.25, 0.0, 0.5})})},
                     {"radius", 0.15},
                     {"hardness", 1}};
        for (auto it = extra.begin(); it != extra.end(); ++it) args[it.key()] = it.value();
        return p.ok("model.paint.stroke", args);
    }
    Image image(const std::string& rel) const { return read_png(p.file(rel)); }
};

int opaque(const Image& image) {
    int n = 0;
    for (std::size_t i = 3; i < image.rgba.size(); i += 4) n += image.rgba[i] != 0;
    return n;
}

// Every file of the project and its bytes, without the engine's own folder.
std::map<std::string, std::string> snapshot(const AssetsProject& p) {
    std::map<std::string, std::string> out;
    for (const auto& e : std::filesystem::recursive_directory_iterator(p.dir)) {
        const std::string rel = e.path().lexically_relative(p.dir).generic_string();
        if (e.is_regular_file() && !rel.starts_with(".factoria")) out[rel] = read_all(e.path());
    }
    return out;
}

Json json_of(const AssetsProject& p, const std::string& rel) { return parse_json(read_all(p.file(rel)), rel).value(); }

const char* kBall = "assets/models/ball.model.json";
const char* kBallDoc = R"({"format": "factoria.model/1",
    "nodes": [{"op": "sphere", "id": "body", "radius": 0.5, "segments": 16, "rings": 8, "part": "body"}],
    "uv": {"method": "unwrap"}, "texturing": {"size": 256},
    "gameReady": {"lodChain": {"enabled": true, "levels": 2}, "collider": {"shape": "decomposed", "maxHulls": 4, "resolution": 10000}}})";

bool listed(const Json& list, const std::string& value) {
    for (const Json& v : list)
        if (v == value) return true;
    return false;
}

}  // namespace

TEST_CASE("model paint kernel: a stroke across a seam paints both islands with no gap") {
    const MeshData mesh = two_islands();
    const PaintCanvas canvas = canvas_of(mesh);
    CHECK(canvas.parts() == std::vector<std::string>{"left", "right"});
    const float radius = 0.2f;
    const PaintCoverage coverage = covered(canvas, line({-0.5f, 0.5f, 0}, {0.5f, 0.5f, 0}, radius));
    const Image image = layer_of(coverage);

    // every texel whose surface point is well inside the brush is fully painted, on both sides of the seam
    const auto map = model_texel_map(mesh, 128, 2);
    REQUIRE(map.ok());
    int inside = 0, missed = 0, left = 0, right = 0;
    float nearestLeft = 1, nearestRight = 1;
    for (std::size_t i = 0; i < std::size_t(128 * 128); ++i) {
        if (!map->has(i)) continue;
        const Vec3 p = map->point(i);
        const float x = std::clamp(p.x, -0.5f, 0.5f);
        const float d = length(p - Vec3{x, 0.5f, 0});
        const int a = image.rgba[i * 4 + 3];
        if (d > radius * 0.85f) continue;
        ++inside;
        missed += a != 255;
        (p.x < 0 ? left : right) += 1;
        if (a == 255) {
            if (p.x < 0) nearestLeft = std::min(nearestLeft, -p.x);
            if (p.x > 0) nearestRight = std::min(nearestRight, p.x);
        }
    }
    CHECK(inside > 500);
    CHECK(missed == 0);
    CHECK(left > 200);
    CHECK(right > 200);
    CHECK(nearestLeft < 0.02f);  // up to the seam: one texel is 0.02 m
    CHECK(nearestRight < 0.02f);
    CHECK(coverage.surface > 500);
    CHECK(coverage.surface <= coverage.texels.size());  // the rest is the islands' bleed
    for (std::size_t k = 1; k < coverage.texels.size(); ++k) REQUIRE(coverage.texels[k] > coverage.texels[k - 1]);
    CHECK_FALSE(coverage.rect.empty());

    // a mask keeps to its part
    PaintStroke masked = line({-0.5f, 0.5f, 0}, {0.5f, 0.5f, 0}, radius);
    masked.mask.parts = {"right"};
    const PaintCoverage only = covered(canvas, masked);
    CHECK(only.texels.size() < coverage.texels.size());
    for (const std::uint32_t t : only.texels) REQUIRE(t % 128 >= 64);
    masked.mask.parts = {"rigth"};
    const auto typo = canvas.stroke(masked);
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().hint.find("right") != std::string::npos);
    const auto all = canvas.fill(PaintMask{{"left"}, Json()});
    REQUIRE(all.ok());
    CHECK(all->surface > 2000);
    for (const std::uint32_t t : all->texels) REQUIRE(t % 128 < 64);
}

TEST_CASE("model paint kernel: mirror, facing, the same bytes twice, raycast and limits") {
    const MeshData mesh = two_islands();
    const PaintCanvas canvas = canvas_of(mesh);
    PaintStroke dab;
    dab.points = {{0.5f, 0.5f, 0}};
    dab.radius = 0.2f;
    const PaintCoverage one = covered(canvas, dab);
    for (const std::uint32_t t : one.texels) REQUIRE(t % 128 >= 64);
    dab.mirrorX = true;
    const PaintCoverage two = covered(canvas, dab);
    std::size_t left = 0;
    for (const std::uint32_t t : two.texels) left += t % 128 < 64;
    CHECK(left > 100);
    CHECK(two.texels.size() - left == one.texels.size());
    CHECK(std::abs(double(left) - double(one.texels.size())) < double(one.texels.size()) * 0.1);

    const PaintCoverage again = covered(canvas, dab);
    CHECK(again.texels == two.texels);
    CHECK(again.amount == two.amount);
    CHECK(covered(canvas_of(mesh), dab).amount == two.amount);

    // a stroke on the back of the sheet leaves the front alone
    PaintStroke behind;
    behind.points = {{0.5f, 0.5f, -0.01f}};
    behind.normals = {{0, 0, -1}};
    behind.radius = 0.2f;
    CHECK(covered(canvas, behind).texels.empty());

    const auto hit = canvas.raycast({0.5f, 0.5f, 3}, {0, 0, -2});
    REQUIRE(hit);
    CHECK(hit->part == "right");
    CHECK(hit->point.z == doctest::Approx(0.0).epsilon(0.001));
    CHECK(hit->distance == doctest::Approx(3.0).epsilon(0.001));
    CHECK(hit->normal.z == doctest::Approx(1.0));
    CHECK_FALSE(canvas.raycast({5, 5, 3}, {0, 0, -1}));

    PaintStroke bad = dab;
    bad.radius = -1;
    CHECK_FALSE(canvas.stroke(bad).ok());
    bad = dab;
    bad.points.assign(std::size_t(kPaintMaxPoints) + 1, Vec3{});
    CHECK_FALSE(canvas.stroke(bad).ok());
    Image small = make_image(64, 64, Rgba{0, 0, 0, 0});
    CHECK_FALSE(paint_apply(small, one, PaintValue{}).ok());
}

TEST_CASE("model paint kernel: erase, opacity and a stencil") {
    const MeshData mesh = two_islands();
    const PaintCanvas canvas = canvas_of(mesh);
    const PaintCoverage coverage = covered(canvas, line({0.3f, 0.5f, 0}, {0.7f, 0.5f, 0}, 0.2f));
    Image image = layer_of(coverage);
    const int painted = opaque(image);
    CHECK(painted > 500);
    PaintValue half;
    half.erase = true;
    half.opacity = 0.5f;
    REQUIRE(paint_apply(image, coverage, half).ok());
    CHECK(opaque(image) == painted);
    PaintValue erase;
    erase.erase = true;
    // a wider brush takes the soft rim of the first one too
    const PaintCoverage wider = covered(canvas, line({0.3f, 0.5f, 0}, {0.7f, 0.5f, 0}, 0.3f));
    auto rect = paint_apply(image, wider, erase);
    REQUIRE(rect.ok());
    CHECK_FALSE(rect->empty());
    CHECK(opaque(image) == 0);
    for (const std::uint8_t b : image.rgba) REQUIRE(b == 0);
    CHECK(paint_apply(image, wider, erase)->empty());  // nothing left to change

    // the picture's left half is red, the right half empty: only the left half of the square gets it
    PaintStroke stamp;
    PaintStencil stencil;
    stencil.image = make_image(8, 8, Rgba{0, 0, 0, 0});
    fill_rect(stencil.image, 0, 0, 4, 8, Rgba{255, 0, 0, 255});
    stencil.position = {0.5f, 0.5f, 0};
    stencil.size = {0.6f, 0.6f};
    stamp.stencil = stencil;
    const PaintCoverage projected = covered(canvas, stamp);
    REQUIRE(projected.colors.size() == projected.texels.size());
    PaintValue white;
    Image out = make_image(128, 128, Rgba{0, 0, 0, 0});
    REQUIRE(paint_apply(out, projected, white).ok());
    const auto at = [&](float x, float y) {
        const auto hit = canvas.raycast({x, y, 1}, {0, 0, -1});
        REQUIRE(hit);
        // the right square: u runs from 0.95 at x = 0 to 0.55 at x = 1
        return get(out, int((0.95f - 0.4f * x) * 128), int((0.9f - 0.8f * y) * 128));
    };
    CHECK(at(0.35f, 0.5f).r == 255);
    CHECK(at(0.35f, 0.5f).g == 0);
    CHECK(at(0.35f, 0.5f).a == 255);
    CHECK(at(0.65f, 0.5f).a == 0);
    CHECK(at(0.35f, 0.9f).a == 0);
}

TEST_CASE("model.paint.stroke: textures the model, paints its layer, leaves the .glb fresh and lists what it wrote") {
    Crate c;
    const Json r = c.stroke({{"paint", {{"base", "#ff0000"}}}});
    CHECK(r["layer"] == "paint");
    CHECK(r["texels"].get<int>() > 100);
    CHECK(r["size"] == 256);
    CHECK(r["rect"]["width"].get<int>() > 0);
    for (const char* f : {"assets/models/crate.glb", "assets/models/crate.paint.png", "assets/models/crate.texture.png",
                          "assets/models/crate.texture.image.json", "assets.json"})
        CHECK_MESSAGE(listed(r["files"], f), f);
    CHECK(c.state() == ModelBakeState::Fresh);
    CHECK_FALSE(c.p.exists("assets/models/crate.roughness.image.json"));
    int red = 0;
    const Image texture = c.image("assets/models/crate.texture.png");
    for (std::size_t i = 0; i < texture.rgba.size(); i += 4)
        red += texture.rgba[i] == 255 && texture.rgba[i + 1] == 0 && texture.rgba[i + 2] == 0;
    CHECK(red > 100);

    // a second stroke of the base colour only rewrites the layer and the composed picture: the .glb stays byte for byte
    const std::string glb = c.glb();
    const Json second = c.stroke({{"paint", {{"base", "#00ff00"}}}});
    CHECK(listed(second["files"], "assets/models/crate.paint.png"));
    CHECK(listed(second["files"], "assets/models/crate.texture.png"));
    CHECK_FALSE(listed(second["files"], "assets/models/crate.glb"));
    CHECK_FALSE(listed(second["files"], "assets/models/crate.base.png"));
    CHECK(c.glb() == glb);
    CHECK(c.state() == ModelBakeState::Fresh);

    // the same strokes on another copy of the project give the same pictures
    Crate d;
    d.stroke({{"paint", {{"base", "#ff0000"}}}});
    d.stroke({{"paint", {{"base", "#00ff00"}}}});
    CHECK(read_all(d.p.file("assets/models/crate.paint.png")) == read_all(c.p.file("assets/models/crate.paint.png")));
    CHECK(d.glb() == glb);

    // a stroke in the air writes nothing
    const Json none =
        c.p.ok("model.paint.stroke",
               {{"path", kCrate}, {"points", Json::array({Json::array({5, 5, 5})})}, {"paint", {{"base", "#0000ff"}}}});
    CHECK(none["files"].empty());
    CHECK(none["texels"] == 0);
    CHECK(none["warnings"].size() == 1);
}

TEST_CASE("model.paint.stroke: a model with no uv and no texturing gets both") {
    AssetsProject p;
    write_all(p.file(kCrate), kPlainDoc);
    CHECK(p.ok("model.paint.info", {{"path", kCrate}})["textured"] == false);
    CHECK_FALSE(p.exists("assets/models/crate.glb"));  // info writes nothing
    const Json r = p.ok("model.paint.stroke", {{"path", kCrate},
                                               {"points", Json::array({Json::array({0, 0, 0.5})})},
                                               {"radius", 0.2},
                                               {"paint", {{"base", "#ff0000"}}}});
    CHECK(r["texels"].get<int>() > 100);
    CHECK(listed(r["files"], kCrate));
    const Json doc = parse_json(read_all(p.file(kCrate)), "doc").value();
    CHECK(doc["uv"]["method"] == "unwrap");
    CHECK(doc.contains("texturing"));
    CHECK(model_bake_status(p.dir, kCrate).state == ModelBakeState::Fresh);
}

TEST_CASE("model.paint.stroke: each channel has its image document and the .glb gets its map") {
    Crate c;
    c.p.ok("model.texture", {{"path", kCrate}, {"picture", false}});
    const std::string plain = c.glb();
    c.stroke({{"paint", {{"base", "#202020"}}}});
    CHECK(c.glb() == plain);  // nothing painted on a channel: the .glb of model.texture, byte for byte
    c.p.ok("model.bake", {{"path", kCrate}});
    CHECK(c.glb() == plain);
    CHECK(plain.find("\"metallicRoughnessTexture\"") == std::string::npos);

    const Json r = c.stroke({{"paint", {{"roughness", 0.2}, {"metal", 1}, {"height", 1}, {"emission", "#ff8000"}}}});
    for (const char* channel : {"roughness", "metal", "height", "emission"}) {
        const std::string doc = std::string("assets/models/crate.") + channel + ".image.json";
        CHECK_MESSAGE(c.p.exists(doc), doc);
        CHECK(listed(r["files"], doc));
        const Json json = parse_json(read_all(c.p.file(doc)), doc).value();
        CHECK(json["width"] == 256);
        REQUIRE(json["layers"].size() == 1);
        CHECK(json["layers"][0]["name"] == "paint");
        CHECK(json["layers"][0]["source"] == std::string("assets/models/crate.") + channel + "_paint.png");
        CHECK(opaque(c.image(channel_png(channel))) > 100);
    }
    const std::string glb = c.glb();
    CHECK(glb.find("\"metallicRoughnessTexture\"") != std::string::npos);
    CHECK(glb.find("\"normalTexture\"") != std::string::npos);
    CHECK(glb.find("\"emissiveTexture\"") != std::string::npos);
    CHECK(c.state() == ModelBakeState::Fresh);

    const Image rough = c.image(channel_png("roughness"));
    const Image packed = c.image(channel_png("baked_metalrough"));
    const Image normal = c.image(channel_png("baked_normal"));
    const Image emissive = c.image(channel_png("baked_emissive"));
    int stroked = 0, plainTexels = 0, slopes = 0;
    for (std::size_t i = 0; i < packed.rgba.size(); i += 4) {
        if (rough.rgba[i + 3] == 255) {
            ++stroked;
            REQUIRE(packed.rgba[i + 1] == 51);  // roughness 0.2
            REQUIRE(packed.rgba[i + 2] == 255);
            REQUIRE(emissive.rgba[i] == 255);
            REQUIRE(std::abs(int(emissive.rgba[i + 1]) - 128) <= 1);
        } else if (rough.rgba[i + 3] == 0) {
            ++plainTexels;
            REQUIRE(packed.rgba[i + 1] == 153);  // the material's default, 0.6
            REQUIRE(packed.rgba[i + 2] == 0);
            REQUIRE(emissive.rgba[i] == 0);
        }
        slopes += std::abs(int(normal.rgba[i]) - 128) > 8 || std::abs(int(normal.rgba[i + 1]) - 128) > 8;
    }
    CHECK(stroked > 100);
    CHECK(plainTexels > 1000);
    CHECK(slopes > 20);  // the edge of the raised stroke

    // erasing every painted channel takes the maps out of the .glb again
    const Json erased =
        c.stroke({{"erase", Json::array({"roughness", "metal", "height", "emission"})}, {"radius", 0.4}});
    CHECK(c.glb().find("\"metallicRoughnessTexture\"") == std::string::npos);
    CHECK(c.glb().find("\"normalTexture\"") == std::string::npos);
    CHECK(c.glb().find("\"emissiveTexture\"") == std::string::npos);
    CHECK_FALSE(c.p.exists(channel_png("baked_normal")));
    CHECK(listed(erased["files"], channel_png("baked_normal")));
    CHECK(c.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.paint.layer: add, fill, order, opacity, remove; and info") {
    Crate c;
    const Json added = c.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "add"}, {"layer", "rust"}});
    CHECK(added["layers"] == Json::array({"paint", "rust"}));
    CHECK(c.p.exists("assets/models/crate.layer_rust.png"));
    const Json filled = c.p.ok("model.paint.layer", {{"path", kCrate},
                                                     {"op", "fill"},
                                                     {"layer", "rust"},
                                                     {"paint", {{"base", "#804020"}, {"roughness", 0.9}}},
                                                     {"parts", Json::array({"body"})}});
    CHECK(filled["texels"].get<int>() > 5000);
    CHECK(c.state() == ModelBakeState::Fresh);
    const Json rough = parse_json(read_all(c.p.file("assets/models/crate.roughness.image.json")), "r").value();
    REQUIRE(rough["layers"].size() == 2);  // the same names as the texture's, made with it
    CHECK(rough["layers"][0]["name"] == "paint");
    CHECK(rough["layers"][1]["name"] == "rust");

    const Json ordered =
        c.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "order"}, {"layer", "rust"}, {"index", 0}});
    CHECK(ordered["layers"] == Json::array({"rust", "paint"}));
    const Json moved = parse_json(read_all(c.p.file("assets/models/crate.roughness.image.json")), "r").value();
    CHECK(moved["layers"][0]["name"] == "rust");
    c.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "opacity"}, {"layer", "rust"}, {"opacity", 0.5}, {"channel", "roughness"}});
    const Json info = c.p.ok("model.paint.info", {{"path", kCrate}});
    CHECK(info["textured"] == true);
    CHECK(info["size"] == 256);
    REQUIRE(info["layers"].size() == 2);
    CHECK(info["layers"][0]["name"] == "rust");
    CHECK(info["layers"][0]["channels"]["base"]["painted"] == true);
    CHECK(info["layers"][0]["channels"]["roughness"]["painted"] == true);
    CHECK(info["layers"][1]["channels"]["base"]["painted"] == false);
    CHECK(info["channels"][1]["channel"] == "roughness");
    CHECK(info["channels"][1]["painted"] == true);
    CHECK(info["channels"][2]["exists"] == false);
    CHECK(c.state() == ModelBakeState::Fresh);

    const Json removed = c.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "remove"}, {"layer", "rust"}});
    CHECK(removed["layers"] == Json::array({"paint"}));
    CHECK(listed(removed["kept"], "assets/models/crate.layer_rust.png"));
    CHECK(c.p.exists("assets/models/crate.layer_rust.png"));
    CHECK(c.glb().find("\"metallicRoughnessTexture\"") == std::string::npos);
    CHECK(c.state() == ModelBakeState::Fresh);
    // a layer of that name again starts blank
    c.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "add"}, {"layer", "rust"}});
    CHECK(c.p.exists("assets/models/crate.layer_rust_2.png"));
    CHECK(opaque(c.image("assets/models/crate.layer_rust_2.png")) == 0);
}

TEST_CASE("model.paint: a mistake writes nothing, a failed bake puts everything back") {
    Crate c;
    c.p.ok("model.texture", {{"path", kCrate}, {"picture", false}});
    const std::string glb = c.glb(), manifest = read_all(c.p.file("assets.json"));
    const std::string texture = read_all(c.p.file("assets/models/crate.texture.image.json"));
    const Json point = Json::array({Json::array({0, 0, 0.5})});
    const auto refused = [&](const char* command, Json args, const std::string& expected) {
        args["path"] = kCrate;
        const CommandResult r = c.p.call(command, args);
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find(expected) != std::string::npos, r.error.dump());
    };
    refused("model.paint.stroke", {{"points", point}}, "nothing to paint");
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"rough", 1}}}}, "roughness");
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"base", "red"}}}, {"layer", "pant"}}, "paint");
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"metal", 2}}}}, "/paint/metal");
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"base", "red"}}}, {"parts", {"bdy"}}}, "body");
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"base", "red"}}}, {"radius", 0}}, "/radius");
    refused("model.paint.stroke",
            {{"points", point}, {"stencil", {{"image", "assets/no.png"}, {"position", {0, 0, 0}}, {"size", 1}}}},
            "/stencil/image");
    refused("model.paint.layer", {{"op", "remove"}, {"layer", "nothing"}}, "nothing");
    refused("model.paint.layer", {{"op", "add"}, {"layer", "model: base"}}, "/layer");
    CHECK(read_all(c.p.file("assets.json")) == manifest);
    CHECK(c.glb() == glb);

    // the channel's picture already belongs to somebody else: the layer pictures made before that are taken back
    write_png(c.p.file(channel_png("metal")), make_image(4, 4, Rgba{1, 2, 3, 255}));
    refused("model.paint.stroke", {{"points", point}, {"paint", {{"base", "red"}, {"roughness", 1}, {"metal", 1}}}},
            "Nothing was changed");
    CHECK_FALSE(c.p.exists("assets/models/crate.roughness.image.json"));
    CHECK_FALSE(c.p.exists("assets/models/crate.roughness_paint.png"));
    CHECK(read_all(c.p.file("assets/models/crate.texture.image.json")) == texture);
    CHECK(opaque(c.image("assets/models/crate.paint.png")) == 0);
    CHECK(c.p.manifest() == parse_json(manifest, "before").value());
    CHECK(c.glb() == glb);
    CHECK(c.state() == ModelBakeState::Fresh);
}

TEST_CASE("model.paint.stroke: a failure puts back the LODs, the collider pieces and the prefab; success lists them") {
    AssetsProject p;
    write_all(p.file(kBall), kBallDoc);
    // the prefab cannot be written: a folder with something in it has its name
    std::filesystem::create_directories(p.file("assets/models/ball.prefab.json"));
    write_all(p.file("assets/models/ball.prefab.json/keep.txt"), "keep");
    const auto before = snapshot(p);
    const Json args = {{"path", kBall},
                       {"points", Json::array({Json::array({0, 0, 0.5})})},
                       {"radius", 0.2},
                       {"paint", {{"base", "#ff0000"}}}};
    const CommandResult r = p.call("model.paint.stroke", args);
    CHECK_FALSE(r.ok);
    CHECK_MESSAGE(r.error.dump().find("Nothing was changed") != std::string::npos, r.error.dump());
    const auto after = snapshot(p);
    for (const auto& [rel, bytes] : after) CHECK_MESSAGE(before.count(rel) == 1, rel);
    CHECK(after == before);

    std::filesystem::remove_all(p.file("assets/models/ball.prefab.json"));
    const Json done = p.ok("model.paint.stroke", args);
    for (const char* f : {"assets/models/ball.glb", "assets/models/ball.lod1.glb", "assets/models/ball.collider1.glb",
                          "assets/models/ball.prefab.json", "assets.json"})
        CHECK_MESSAGE(listed(done["files"], f), f);

    // and with gameReady the painted maps are in the model and in its LODs
    p.ok("model.paint.stroke",
         {{"path", kBall}, {"points", args["points"]}, {"radius", 0.2}, {"paint", {{"roughness", 0.1}}}});
    for (const char* f : {"assets/models/ball.glb", "assets/models/ball.lod1.glb"})
        CHECK_MESSAGE(read_all(p.file(f)).find("baked_metalrough") != std::string::npos, f);
    CHECK(model_bake_status(p.dir, kBall).state == ModelBakeState::Fresh);
}

TEST_CASE("model.paint.stroke: a smaller texturing.size keeps what was painted outside the atlas") {
    Crate c;
    c.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "fill"}, {"layer", "paint"}, {"paint", {{"base", "#ff0000"}}}});
    const Image full = c.image("assets/models/crate.paint.png");
    REQUIRE(full.width == 256);
    const auto outside = [&full](const Image& image) {
        int changed = 0, painted = 0;
        for (int y = 0; y < 256; ++y)
            for (int x = 0; x < 256; ++x) {
                if (x < 128 && y < 128) continue;
                painted += get(full, x, y).a != 0;
                changed += !(get(image, x, y) == get(full, x, y));
            }
        REQUIRE(painted > 100);
        return changed;
    };
    const auto resize = [&c](int size) {
        Json doc = json_of(c.p, kCrate);
        doc["texturing"]["size"] = size;
        write_all(c.p.file(kCrate), doc.dump());
    };
    resize(128);
    const Json small = c.stroke({{"paint", {{"base", "#00ff00"}}}});
    CHECK(small["size"] == 128);
    CHECK(has_warning(small, "top-left"));
    const Image kept = c.image("assets/models/crate.paint.png");
    REQUIRE(kept.width == 256);
    REQUIRE(kept.height == 256);
    CHECK(outside(kept) == 0);

    resize(256);
    c.p.ok("model.bake", {{"path", kCrate}});
    CHECK(outside(c.image("assets/models/crate.paint.png")) == 0);
}

TEST_CASE("model.paint.stroke: a layer whose picture is not a .png is refused and the picture left alone") {
    Crate c;
    c.p.ok("model.texture", {{"path", kCrate}, {"picture", false}});
    const std::string photo = "assets/models/photo.jpg";
    write_png(c.p.file(photo), make_image(256, 256, Rgba{9, 9, 9, 255}));  // decoded by content
    const std::string bytes = read_all(c.p.file(photo));
    Json doc = json_of(c.p, "assets/models/crate.texture.image.json");
    for (Json& layer : doc["layers"])
        if (layer["name"] == "paint") layer["source"] = photo;
    write_all(c.p.file("assets/models/crate.texture.image.json"), doc.dump());
    const CommandResult r =
        c.p.call("model.paint.stroke",
                 {{"path", kCrate}, {"points", Json::array({Json::array({0, 0, 0.5})})}, {"paint", {{"base", "red"}}}});
    CHECK_FALSE(r.ok);
    CHECK_MESSAGE(r.error.dump().find("is not a .png") != std::string::npos, r.error.dump());
    CHECK(read_all(c.p.file(photo)) == bytes);
}

TEST_CASE("model.paint: an image document of a channel's name that the user had stays theirs") {
    Crate c;
    const std::string rel = "assets/models/crate.height.image.json";
    write_all(
        c.p.file(rel),
        R"({"format": "factoria.image/1", "width": 8, "height": 8, "layers": [{"kind": "fill", "color": "#ffffff"}]})");
    const std::string bytes = read_all(c.p.file(rel));
    c.stroke({{"paint", {{"base", "#ff0000"}}}});
    c.p.ok("model.bake", {{"path", kCrate}});
    c.p.ok("model.paint.layer", {{"path", kCrate}, {"op", "add"}, {"layer", "rust"}});
    CHECK(read_all(c.p.file(rel)) == bytes);
    CHECK(c.glb().find("\"normalTexture\"") == std::string::npos);
    CHECK(c.state() == ModelBakeState::Fresh);

    const CommandResult r =
        c.p.call("model.paint.stroke",
                 {{"path", kCrate}, {"points", Json::array({Json::array({0, 0, 0.5})})}, {"paint", {{"height", 1}}}});
    CHECK_FALSE(r.ok);
    CHECK_MESSAGE(r.error.dump().find("was not made by model.paint") != std::string::npos, r.error.dump());
    CHECK(read_all(c.p.file(rel)) == bytes);
    CHECK_FALSE(c.p.exists("assets/models/crate.height.png"));

    const Json erased = c.stroke({{"erase", Json::array({"height"})}});
    CHECK(has_warning(erased, "nothing was erased"));
    const Json info = c.p.ok("model.paint.info", {{"path", kCrate}});
    int foreign = 0;
    for (const Json& channel : info["channels"])
        if (channel["channel"] == "height") {
            CHECK(channel["exists"] == false);
            foreign += channel.value("foreign", false);
        }
    CHECK(foreign == 1);
}

TEST_CASE("model.paint.layer: opacity and blend of a channel nothing was painted on say which have something") {
    Crate c;
    c.stroke({{"paint", {{"base", "#ff0000"}, {"roughness", 0.2}}}});
    for (const char* op : {"opacity", "blend"}) {
        const CommandResult r = c.p.call("model.paint.layer", {{"path", kCrate},
                                                               {"op", op},
                                                               {"layer", "paint"},
                                                               {"channel", "metal"},
                                                               {"opacity", 0.5},
                                                               {"blend", "multiply"}});
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find("base, roughness") != std::string::npos, r.error.dump());
    }
    c.p.ok("model.paint.layer",
           {{"path", kCrate}, {"op", "opacity"}, {"layer", "paint"}, {"channel", "roughness"}, {"opacity", 0.5}});
    CHECK(json_of(c.p, "assets/models/crate.roughness.image.json")["layers"][0]["opacity"] == 0.5);
}

TEST_CASE("model.paint.stroke: a stencil paints where its picture is opaque") {
    const auto stamped = [](int opaqueColumns) {
        Crate c;
        Image stencil = make_image(32, 32, Rgba{255, 255, 255, 0});
        fill_rect(stencil, 0, 0, opaqueColumns, 32, Rgba{255, 255, 255, 255});
        write_png(c.p.file("assets/stencil.png"), stencil);
        c.p.ok("model.paint.stroke",
               {{"path", kCrate},
                {"stencil", {{"image", "assets/stencil.png"}, {"position", {0, 0, 0.5}}, {"size", 0.5}}},
                {"paint", {{"base", "#0000ff"}}}});
        return opaque(c.image("assets/models/crate.paint.png"));
    };
    const int whole = stamped(32), half = stamped(16);
    CHECK(whole > 500);
    CHECK(half > whole / 4);
    CHECK(half < whole * 3 / 4);
}

TEST_CASE("model paint: the evaluation cache gives the same bytes and forgets what changed") {
    AssetsProject p;
    const std::string part = "assets/models/part.model.json", kit = "assets/models/kit.model.json";
    const std::string source = "assets/models/part.glb";
    const auto make_part = [&](double width) {
        write_all(p.file(part), Json({{"format", "factoria.model/1"},
                                      {"nodes", Json::array({{{"op", "box"}, {"size", {width, 1, 1}}}})}})
                                    .dump());
        p.ok("model.bake", {{"path", part}});
    };
    const auto set_time = [&p, &source](std::chrono::seconds from_now) {
        std::filesystem::last_write_time(p.file(source), std::filesystem::file_time_type::clock::now() + from_now);
    };
    make_part(1);
    set_time(std::chrono::seconds(-3600));
    write_all(p.file(kit), R"({"format": "factoria.model/1",
        "knobs": {"width": {"default": 1, "min": 0.5, "max": 3, "doc": "Width."}},
        "nodes": [{"op": "mesh", "source": "assets/models/part.glb"},
                  {"op": "box", "id": "top", "size": [{"$knob": "width"}, 0.2, 1], "position": [0, 1, 0]}],
        "uv": {"method": "unwrap"}})");
    double top = 0.2;  // written into the document, to change it
    const auto glb_of = [&](const ModelKnobValues& knobs, bool cached) {
        assets_detail::ProjectRootGuard root(p.dir);
        Json json = json_of(p, kit);
        json["nodes"][1]["size"][1] = top;
        auto doc = parse_model_doc(json, kit, nullptr, knobs.empty() ? nullptr : &knobs);
        REQUIRE_MESSAGE(doc.ok(), doc.error().message);
        auto built = cached ? model_eval_cache::evaluate(p.dir, kit, json, knobs, *doc)
                            : evaluate_model(*doc, model_project_eval_options(p.dir));
        REQUIRE_MESSAGE(built.ok(), built.error().message);
        auto glb = mesh_to_glb(built->data, "assets/models/kit.glb");
        REQUIRE(glb.ok());
        return std::string(glb->begin(), glb->end());
    };
    // one evaluation through the cache: was it remembered, and is it what a fresh one gives?
    const auto check = [&](const ModelKnobValues& knobs, bool hit) {
        const auto was = model_eval_cache::stats();
        const std::string glb = glb_of(knobs, true);
        const auto now = model_eval_cache::stats();
        CHECK(now.hits - was.hits == (hit ? 1u : 0u));
        CHECK(now.misses - was.misses == (hit ? 0u : 1u));
        CHECK(glb == glb_of(knobs, false));
        return glb;
    };
    model_eval_cache::clear();
    const std::string first = check({}, false);
    CHECK(check({}, true) == first);
    top = 0.4;  // the document
    CHECK(check({}, false) != first);
    top = 0.2;
    CHECK(check({{"width", 2}}, false) != first);  // a knob
    CHECK(check({{"width", 2}}, true) != first);
    make_part(2);  // a file it reads
    set_time(std::chrono::seconds(-1800));
    CHECK(check({}, false) != first);
    check({}, true);
    CHECK(model_eval_cache::stats().entries <= model_eval_cache::kEntries);

    // a file written just now is not trusted: nothing is remembered
    model_eval_cache::clear();
    set_time(std::chrono::seconds(3600));
    check({}, false);
    check({}, false);
    CHECK(model_eval_cache::stats().entries == 0);
}

TEST_CASE("model paint: a bake finds the sources of the morphs in the evaluation cache") {
    AssetsProject p;
    const std::string rel = "assets/models/face.model.json", other = "assets/models/wide.model.json";
    write_all(p.file(other), R"({"format": "factoria.model/1",
        "nodes": [{"op": "sphere", "id": "body", "radius": 0.6, "part": "body"}], "uv": {"method": "unwrap"}})");
    write_all(p.file(rel), R"({"format": "factoria.model/1",
        "knobs": {"radius": {"default": 0.5, "min": 0.1, "max": 2, "doc": "Radius."}},
        "nodes": [{"op": "sphere", "id": "body", "radius": {"$knob": "radius"}, "part": "body"}],
        "uv": {"method": "unwrap"},
        "morphs": [{"name": "big", "from": {"knobs": {"radius": 0.55}}},
                   {"name": "wide", "from": {"doc": "assets/models/wide.model.json"}},
                   {"name": "small", "from": {"knobs": {"radius": 0.45}}}]})");
    const auto glb = [&p] { return read_all(p.file("assets/models/face.glb")); };
    model_eval_cache::clear();
    p.ok("model.bake", {{"path", rel}});
    const std::string fresh = glb();
    const auto was = model_eval_cache::stats();
    CHECK(was.entries == 4);  // the model and its three sources
    p.ok("model.bake", {{"path", rel}});
    const auto now = model_eval_cache::stats();
    CHECK(now.hits - was.hits == 4u);
    CHECK(now.misses == was.misses);
    CHECK(glb() == fresh);
}

TEST_CASE("model.paint.stroke: the .glb is the same with the evaluation remembered or not") {
    const Json paint = {{"paint", {{"roughness", 0.2}}}};
    Crate a;
    a.stroke(paint);
    const auto was = model_eval_cache::stats();
    a.stroke(paint);
    CHECK(model_eval_cache::stats().hits > was.hits);
    Crate b;
    model_eval_cache::clear();
    b.stroke(paint);
    model_eval_cache::clear();
    b.stroke(paint);
    CHECK(a.glb() == b.glb());
}

TEST_CASE("model.paint: a stroke written while a brush session is open takes its canvas, and writes the same bytes") {
    const Crate alone, held;
    alone.stroke({{"paint", {{"base", "#c03020"}}}});
    held.stroke({{"paint", {{"base", "#c03020"}}}});
    const std::uint64_t before = paint_canvases_reused();
    alone.stroke({{"paint", {{"base", "#20a040"}, {"roughness", 0.2}}}});
    CHECK(paint_canvases_reused() == before);  // no session: nothing to take
    const auto session = ModelPaintSession::open(held.p.dir, kCrate, PaintChannel::Base, nullptr);
    REQUIRE(session.ok());
    held.stroke({{"paint", {{"base", "#20a040"}, {"roughness", 0.2}}}});
    CHECK(paint_canvases_reused() == before + 1);
    CHECK(snapshot(alone.p) == snapshot(held.p));
}

TEST_CASE("model paint: the model document a mesh was baked from, and what the bake moves it by") {
    const Crate crate;
    crate.p.ok("model.bake", {{"path", kCrate}});
    const Result<std::string> doc = paint_model_of_mesh(crate.p.dir, "assets/models/crate.glb");
    REQUIRE(doc.ok());
    CHECK(*doc == kCrate);
    const auto says = [&](const std::string& mesh, const char* part) {
        const Result<std::string> r = paint_model_of_mesh(crate.p.dir, mesh);
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.find(part) != std::string::npos, r.error().message);
        CHECK_FALSE(r.error().hint.empty());
    };
    says("", "no mesh");
    says("cube", "built-in shape");
    says("mesh:3", "made at run time");
    const Crate painted;  // never baked by hand: the .glb a stroke writes says where it came from too
    painted.stroke({{"paint", {{"base", "#c03020"}}}});
    CHECK(paint_model_of_mesh(painted.p.dir, "assets/models/crate.glb").ok());
    std::filesystem::copy_file(crate.p.file("assets/models/crate.glb"), crate.p.file("assets/models/other.glb"));
    says("assets/models/other.glb", "was not baked from a model document");
    std::filesystem::remove(crate.p.file(kCrate));
    says("assets/models/crate.glb", "does not exist");

    const char* moved = "assets/models/moved.model.json";
    write_all(crate.p.file(moved), R"({"format": "factoria.model/1",
    "nodes": [{"op": "box", "id": "body", "size": [1, 1, 1], "part": "body"}],
    "uv": {"method": "unwrap"}, "texturing": {"size": 64}, "gameReady": {"origin": "bottom"}})");
    const auto session = ModelPaintSession::open(crate.p.dir, moved, PaintChannel::Base, nullptr);
    REQUIRE(session.ok());
    const Vec3 offset = (*session)->origin_offset();
    CHECK(offset.x == doctest::Approx(0.0f));
    CHECK(offset.y == doctest::Approx(0.5f));
    CHECK(offset.z == doctest::Approx(0.0f));
}
