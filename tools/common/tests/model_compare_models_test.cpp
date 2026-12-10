// assets.compare_models (M88.2b): a model and its LOD side by side from one camera, the numbers that tell them apart, and the errors
// that teach (docs/modeling/MODELING_GAME.md, "Comparing a model before and after").
#include <doctest.h>

#include "asset_test_helpers.h"
#include "fa/core/image.h"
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
