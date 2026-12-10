// assets.compare_models (M88.2b): a model and its LOD side by side from one camera, the numbers that tell them apart, and the errors
// that teach (docs/modeling/MODELING_GAME.md, "Comparing a model before and after").
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_before_after.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kBall =
    R"({"format": "factoria.model/1", "nodes": [{"op": "sphere", "id": "s", "radius": 1, "part": "ball"}]})";

Image load_picture(const Json& result) {
    REQUIRE(result.contains("$image"));
    auto img = load_image(result["$image"]["path"].get<std::string>());
    REQUIRE_MESSAGE(img.ok(), (img.ok() ? std::string() : img.error().message));
    return std::move(*img);
}

// One textured triangle as a .gltf: positions and indices in a data URI, the base colour picture is `imageUri`.
std::string textured_triangle(const std::string& imageUri) {
    // Three float positions (0,0,0) (1,0,0) (0,1,0), then the indices 0 1 2 as 16-bit, padded to 44 bytes.
    const float pos[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    const std::uint16_t idx[4] = {0, 1, 2, 0};
    std::vector<std::uint8_t> bin(44);
    std::memcpy(bin.data(), pos, 36);
    std::memcpy(bin.data() + 36, idx, 8);
    return R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1,"material":0}]}],
      "materials":[{"pbrMetallicRoughness":{"baseColorTexture":{"index":0}}}],
      "textures":[{"source":0}],"images":[{"uri":")" +
           imageUri + R"("}],
      "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":6}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                   {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
      "buffers":[{"byteLength":44,"uri":"data:application/octet-stream;base64,)" +
           base64_encode(bin.data(), bin.size()) + R"("}]})";
}

bool has_size(const std::map<std::string, std::pair<int, int>>& sizes, int w, int h) {
    for (const auto& [name, size] : sizes)
        if (size.first == w && size.second == h) return true;
    return false;
}

std::string error_text(const CommandResult& r) {
    REQUIRE_FALSE(r.ok);
    return r.error.dump();
}

}  // namespace

TEST_CASE("assets.compare_models: a model against its LOD gives consistent numbers, one sheet, the same bytes twice") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.generate_lods", {{"model", "assets/models/ball.model.json"}, {"levels", 2}});
    REQUIRE(p.exists("assets/models/ball.glb"));
    REQUIRE(p.exists("assets/models/ball.lod1.glb"));
    const Json args = {{"before", "assets/models/ball.glb"}, {"after", "assets/models/ball.lod1.glb"}, {"size", 128}};
    const Json r = p.ok("assets.compare_models", args);
    const Json &b = r["before"], &a = r["after"], &d = r["differences"];
    CHECK(b["kind"] == "glb");
    CHECK(b["triangles"].get<long>() > a["triangles"].get<long>());
    CHECK(a["triangles"].get<long>() > 0);
    CHECK(b["vertices"].get<long>() > 0);
    CHECK(b["materials"].get<long>() >= 1);
    CHECK(b["fileBytes"].get<long>() > a["fileBytes"].get<long>());
    CHECK(d["bytesSaved"].get<long>() == b["fileBytes"].get<long>() - a["fileBytes"].get<long>());
    CHECK(d["trianglesRemoved"].get<long>() == b["triangles"].get<long>() - a["triangles"].get<long>());
    CHECK(d["triangleRatio"].get<double>() ==
          doctest::Approx(a["triangles"].get<double>() / b["triangles"].get<double>()).epsilon(0.001));
    CHECK(d["triangleRatio"].get<double>() < 1);
    CHECK(d["bytesSavedPercent"].get<double>() > 0);
    CHECK(d["boundsDelta"]["size"].size() == 3);
    CHECK(b["bounds"]["size"].size() == 3);
    CHECK(r["views"].size() == 1);
    const Image one = load_picture(r);
    CHECK(one.width == 2 * 128 + 3 * 8);
    CHECK(load_picture(p.ok("assets.compare_models", args)).rgba == one.rgba);

    // Rows: views x modes, every mode drawn, and the legends named.
    const Json rows = p.ok("assets.compare_models", {{"before", "assets/models/ball.model.json"},
                                                     {"after", "assets/models/ball.lod1.glb"},
                                                     {"views", {"front", "top"}},
                                                     {"modes", {"shaded", "normals", "uvDensity", "overdraw"}},
                                                     {"size", 96}});
    CHECK(rows["views"].size() == 8);
    CHECK(rows["before"]["kind"] == "document");
    CHECK(rows["legends"].size() == 3);
    CHECK(load_picture(rows).height > one.height);
}

TEST_CASE("assets.compare_models: the errors teach") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.generate_lods", {{"model", "assets/models/ball.model.json"}, {"levels", 1}});
    const Json good = {{"before", "assets/models/ball.glb"}, {"after", "assets/models/ball.lod1.glb"}};
    auto with = [&](const char* key, const Json& value) {
        Json args = good;
        args[key] = value;
        return p.call("assets.compare_models", args);
    };
    CHECK(error_text(with("after", "assets/models/ball.lod2.glb")).find("ball.lod1.glb") !=
          std::string::npos);  // did you mean
    CHECK(error_text(with("after", "assets/models/ball.png")).find("not a model") != std::string::npos);
    CHECK(error_text(p.call("assets.compare_models", {{"before", "assets/models/ball.glb"}})).find("after") !=
          std::string::npos);
    const std::string mode = error_text(with("modes", {"overdrawn"}));
    CHECK(mode.find("/modes/0") != std::string::npos);
    CHECK(mode.find("overdraw") != std::string::npos);
    CHECK(error_text(with("views", {"fronte"})).find("front") != std::string::npos);
    CHECK(error_text(with("size", 10)).find("/size") != std::string::npos);
    CHECK(error_text(with("size", 128.5)).find("/size") != std::string::npos);
    CHECK(error_text(with("sizes", 128)).find("size") != std::string::npos);
}

TEST_CASE("load_compare_sides and model_compare_numbers: what the command and the editor's compare window share") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.generate_lods", {{"model", "assets/models/ball.model.json"}, {"levels", 1}});
    const std::string before = "assets/models/ball.glb", after = "assets/models/ball.lod1.glb";
    auto sides = load_compare_sides(p.dir, before, after);
    REQUIRE_MESSAGE(sides.ok(), (sides.ok() ? std::string() : sides.error().message));
    CHECK(sides->before.mesh.triangle_count() > sides->after.mesh.triangle_count());
    CHECK(sides->before.hi.x > sides->before.lo.x);
    // The same numbers the command returns.
    const Json command = p.ok("assets.compare_models", {{"before", before}, {"after", after}, {"size", 96}});
    const Json numbers = model_compare_numbers(*sides);
    for (const char* key : {"before", "after", "differences"}) CHECK(numbers[key] == command[key]);

    // A missing file is an error with the pointer and the nearest file, never an exception.
    auto missing = load_compare_sides(p.dir, before, "assets/models/ball.lod2.glb");
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("/after") != std::string::npos);
    CHECK(missing.error().hint.find("ball.lod1.glb") != std::string::npos);
    CHECK_FALSE(load_compare_sides(p.dir, "assets/models/ball.png", after).ok());

    // The legend swatches are the palette the view paints, in the order of the legend.
    CHECK(model_view_legend_swatches(ModelViewMode::Shaded).empty());
    CHECK(model_view_legend_swatches(ModelViewMode::Normals).empty());
    const auto uv = model_view_legend_swatches(ModelViewMode::UvDensity);
    REQUIRE(uv.size() == 5);
    CHECK(uv[2].label == "1");
    CHECK(uv[2].color.g == model_view_density_color(0.5).g);
    const auto ov = model_view_legend_swatches(ModelViewMode::Overdraw);
    REQUIRE(ov.size() == 4);
    CHECK(ov[3].label == "8+");
    CHECK(std::string(model_view_mode_name(ModelViewMode::UvDensity)) == "uvDensity");
    CHECK(model_view_legend_text(ModelViewMode::Overdraw).find("dark blue 1") != std::string::npos);
}

TEST_CASE("compare models: a picture the .gltf names, or holds inside itself, gives the density view its size") {
    AssetsProject p;
    write_png(p.file("assets/models/tex.png"), make_image(64, 32, {200, 100, 50, 255}));
    write_all(p.file("assets/models/outside.gltf"), textured_triangle("tex.png"));
    const Image pic = make_image(16, 8, {10, 200, 30, 255});
    const std::vector<std::uint8_t> png = encode_png(pic);
    write_all(p.file("assets/models/inside.gltf"),
              textured_triangle("data:image/png;base64," + base64_encode(png.data(), png.size())));
    auto sides = load_compare_sides(p.dir, "assets/models/outside.gltf", "assets/models/inside.gltf");
    REQUIRE_MESSAGE(sides.ok(), (sides.ok() ? std::string() : sides.error().message));
    CHECK(sides->before.kind == ModelSideKind::Gltf);
    CHECK(has_size(sides->before.textureSizes, 64, 32));  // the file next to the .gltf
    REQUIRE(sides->after.textureSizes.size() == 1);       // the picture inside it
    CHECK(sides->after.textureSizes.begin()->first.rfind("embedded:", 0) == 0);
    CHECK(has_size(sides->after.textureSizes, 16, 8));
    // And the command draws the density mode with them.
    const Json r = p.ok("assets.compare_models", {{"before", "assets/models/outside.gltf"},
                                                  {"after", "assets/models/inside.gltf"},
                                                  {"modes", {"uvDensity"}},
                                                  {"size", 128}});
    CHECK(r["legends"].size() == 1);
    CHECK(load_picture(r).width == 2 * 128 + 3 * 8);
}

TEST_CASE(
    "compare models: a picture over the project's size limits is left unsized, and the header is enough to size one") {
    AssetsProject p;
    write_png(p.file("assets/models/tex.png"), make_image(64, 32, {200, 100, 50, 255}));
    write_all(p.file("assets/models/outside.gltf"), textured_triangle("tex.png"));
    auto sides = load_compare_sides(p.dir, "assets/models/outside.gltf", "assets/models/outside.gltf");
    REQUIRE(sides.ok());
    CHECK(has_size(sides->before.textureSizes, 64, 32));
    write_all(p.file("factoria.json"), R"({"name":"t","importLimits":{"maxImageSide":40}})");
    auto limited = load_compare_sides(p.dir, "assets/models/outside.gltf", "assets/models/outside.gltf");
    REQUIRE(limited.ok());
    CHECK(limited->before.textureSizes.empty());
}

TEST_CASE("assets.compare_models: more pictures than the cap are refused before any model is read") {
    AssetsProject p;
    const CommandResult r =
        p.call("assets.compare_models", {{"before", "assets/models/none.glb"},
                                         {"after", "assets/models/none.glb"},
                                         {"views", {"front", "top", "right", "three_quarter"}},
                                         {"modes", {"shaded", "normals", "uvDensity", "overdraw"}}});
    const std::string text = error_text(r);
    CHECK(text.find("/views") != std::string::npos);
    CHECK(text.find("16 pictures") != std::string::npos);
    CHECK(text.find("the most is 12") != std::string::npos);
}

TEST_CASE(
    "assets.compare_models: a model document against a file says no saving, and a key line never covers the label") {
    AssetsProject p;
    write_all(p.file("assets/models/ball.model.json"), kBall);
    p.ok("model.generate_lods", {{"model", "assets/models/ball.model.json"}, {"levels", 1}});
    // A document is a recipe: its bytes are not a mesh file's, so no "saves" and no percentage (never "13000% larger").
    const Json doc =
        p.ok("assets.compare_models",
             {{"before", "assets/models/ball.model.json"}, {"after", "assets/models/ball.lod1.glb"}, {"size", 96}});
    CHECK(doc["differences"]["bytesSaved"].is_null());
    CHECK(doc["differences"]["bytesSavedPercent"].is_null());
    CHECK(doc["differences"]["triangleRatio"].is_number());
    CHECK(doc["before"]["fileBytes"].get<long>() > 0);  // the size itself is still given
    auto sides = load_compare_sides(p.dir, "assets/models/ball.model.json", "assets/models/ball.lod1.glb");
    REQUIRE(sides.ok());
    CHECK(sides->before.kind == ModelSideKind::Document);
    CHECK(model_compare_numbers(*sides)["differences"]["bytesSavedPercent"].is_null());
    // Two files compare as before.
    const Json files =
        p.ok("assets.compare_models",
             {{"before", "assets/models/ball.glb"}, {"after", "assets/models/ball.lod1.glb"}, {"size", 96}});
    CHECK(files["differences"]["bytesSavedPercent"].is_number());

    // A cell with a key line (uvDensity, 256 px) is taller than one without by the key's line, per row; a 96 px cell has none.
    const Json plain =
        p.ok("assets.compare_models",
             {{"before", "assets/models/ball.glb"}, {"after", "assets/models/ball.lod1.glb"}, {"modes", {"shaded"}}});
    const Json keyed =
        p.ok("assets.compare_models",
             {{"before", "assets/models/ball.glb"}, {"after", "assets/models/ball.lod1.glb"}, {"modes", {"overdraw"}}});
    CHECK(load_picture(keyed).height == load_picture(plain).height + 18);
    const Json narrow = p.ok("assets.compare_models", {{"before", "assets/models/ball.glb"},
                                                       {"after", "assets/models/ball.lod1.glb"},
                                                       {"modes", {"overdraw"}},
                                                       {"size", 96}});
    const Json narrowPlain = p.ok("assets.compare_models", {{"before", "assets/models/ball.glb"},
                                                            {"after", "assets/models/ball.lod1.glb"},
                                                            {"modes", {"shaded"}},
                                                            {"size", 96}});
    CHECK(load_picture(narrow).height == load_picture(narrowPlain).height);
}
