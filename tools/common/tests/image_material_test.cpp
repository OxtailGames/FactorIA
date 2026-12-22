// The maps of a material from one picture (fa/tooling/image_material.h) and image.to_material.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/command.h"
#include "fa/core/math.h"
#include "fa/tooling/image_material.h"
#include "fa/tooling/image_tile.h"
#include "fa/tooling/material_graph.h"
#include "fa/tooling/shaders.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

// Dark stones with light joints between them and grain on both, none of it repeating over the picture, under a light that
// falls from `left` to `right`.
Image wall(int w, int h, double left = 1.0, double right = 1.0) {
    Rng rng(21);
    Image img = make_image(w, h);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const int course = y / 24, shifted = x + (course % 2) * 23 + 5;
            const bool joint = (y + 3) % 24 < 4 || shifted % 46 < 4;
            const double grain = 0.92 + 0.16 * double(rng.next_u32() % 1000) / 1000.0;
            const double light = left + (right - left) * x / double(std::max(1, w - 1));
            const int base = joint ? 185 : 100;
            std::uint8_t* p = &img.rgba[(std::size_t(y) * w + x) * 4];
            for (int c = 0; c < 3; ++c) p[c] = std::uint8_t(std::clamp((base - c * 8) * grain * light, 0.0, 255.0));
            p[3] = 255;
        }
    return img;
}

double mean_red(const Image& img, int x0, int x1) {
    double sum = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = x0; x < x1; ++x) sum += img.rgba[(std::size_t(y) * img.width + x) * 4];
    return sum / (double(x1 - x0) * img.height);
}

ImageMaterialMaps maps_of(const Image& img, const ImageMaterialOptions& options = {}) {
    auto made = make_material_maps(img, options);
    REQUIRE_MESSAGE(made.ok(), made.error().to_string());
    return *made;
}

const MaterialMap& map_of(const ImageMaterialMaps& m, MaterialMapKind k) { return m.maps[static_cast<std::size_t>(k)]; }

bool says(const MaterialMap& map, const std::string& needle) {
    return std::any_of(map.reasons.begin(), map.reasons.end(),
                       [&](const std::string& r) { return r.find(needle) != std::string::npos; });
}

constexpr MaterialMapKind kKinds[] = {MaterialMapKind::Albedo, MaterialMapKind::Height, MaterialMapKind::Normal,
                                      MaterialMapKind::Roughness, MaterialMapKind::Occlusion};

std::vector<std::string> files_of(const std::string& base) {
    std::vector<std::string> out{base + ".material.json", base + ".surface.glsl", base + "_sheet.png"};
    for (const char* map : {"albedo", "height", "normal", "roughness", "occlusion"}) {
        const std::string stem = base + "_" + map;
        out.insert(out.end(), {stem + ".image.json", stem + ".png", stem + ".layers/" + map + ".png"});
    }
    return out;
}

// The asset commands plus the material ones: image.to_material generates its shader with material.graph.generate.
struct MaterialProject : AssetsProject {
    MaterialProject() {
        register_shader_commands(registry, dir);
        register_material_graph_commands(registry, dir);
    }
};

}  // namespace

TEST_CASE("material maps: the light across the picture is taken out of the albedo") {
    const Image lit = wall(192, 192, 1.35, 0.45);
    ImageMaterialOptions options;
    options.tile = false;
    const ImageMaterialMaps m = maps_of(lit, options);
    const Image& albedo = m.image(MaterialMapKind::Albedo);
    REQUIRE(albedo.width == 192);
    CHECK(mean_red(lit, 0, 48) > 2.0 * mean_red(lit, 144, 192));
    const double ratio = mean_red(albedo, 0, 48) / mean_red(albedo, 144, 192);
    CHECK(ratio > 0.85);
    CHECK(ratio < 1.18);
    CHECK(says(map_of(m, MaterialMapKind::Albedo), "Already lit from one side"));
    CHECK(map_of(m, MaterialMapKind::Albedo).confidence < 0.9f);
}

TEST_CASE("material maps: darker is deeper unless invertHeight, and roughness stays in its range") {
    Image img = make_image(128, 128, {170, 170, 170, 255});
    fill_rect(img, 48, 48, 32, 32, {60, 60, 60, 255});
    ImageMaterialOptions options;
    options.tile = false;
    options.roughnessMin = 0.7f;
    options.roughnessMax = 0.95f;
    const ImageMaterialMaps m = maps_of(img, options);
    const Image& height = m.image(MaterialMapKind::Height);
    CHECK(get(height, 50, 64).r + 20 < get(height, 44, 64).r);
    // the side of the hole that faces right (the wall on the left of it) leans towards +x
    CHECK(get(m.image(MaterialMapKind::Normal), 48, 64).r > 140);
    CHECK(get(m.image(MaterialMapKind::Occlusion), 49, 64).r < get(m.image(MaterialMapKind::Occlusion), 20, 20).r);
    for (std::size_t i = 0; i < m.image(MaterialMapKind::Roughness).rgba.size(); i += 4) {
        const float v = m.image(MaterialMapKind::Roughness).rgba[i] / 255.0f;
        REQUIRE(v >= 0.7f);
        REQUIRE(v <= 0.95f);
    }
    options.invertHeight = true;
    const Image inverted = maps_of(img, options).image(MaterialMapKind::Height);
    CHECK(get(inverted, 50, 64).r > get(inverted, 44, 64).r + 20);
}

TEST_CASE("material maps: with tile every map passes the seam check, and the same picture gives the same bytes") {
    const Image img = wall(160, 128, 1.2, 0.7);
    REQUIRE_FALSE(check_tile_opposites(img, img.width, img.height, -1, false).seamless());
    const ImageMaterialMaps a = maps_of(img), b = maps_of(img);
    CHECK(a.cut);
    for (MaterialMapKind kind : kKinds) {
        const Image& map = a.image(kind);
        CAPTURE(material_map_name(kind));
        CHECK(map.width == 160);
        CHECK(map.height == 128);
        CHECK(check_tile_opposites(map, map.width, map.height, -1, false).seamless());
        CHECK(map.rgba == b.image(kind).rgba);
    }
    const Image sheet = material_light_sheet(a, a.cut, 256);
    CHECK(sheet.width > sheet.height * 2);
    CHECK(sheet.rgba == material_light_sheet(b, b.cut, 256).rgba);
}

TEST_CASE("material maps: one pixel, one colour, transparent and very large pictures") {
    const ImageMaterialMaps one = maps_of(make_image(1, 1, {90, 90, 90, 255}));
    CHECK_FALSE(one.cut);
    CHECK_FALSE(one.warnings.empty());
    CHECK(one.image(MaterialMapKind::Albedo).width == 1);
    CHECK(says(map_of(one, MaterialMapKind::Height), "Too small"));
    CHECK_FALSE(material_light_sheet(one, false).empty());

    const ImageMaterialMaps plain = maps_of(make_image(64, 64, {90, 120, 60, 255}));
    CHECK(get(plain.image(MaterialMapKind::Albedo), 5, 5) == Rgba{90, 120, 60, 255});
    CHECK(std::abs(int(get(plain.image(MaterialMapKind::Height), 5, 5).r) - 128) <= 1);
    CHECK(std::abs(int(get(plain.image(MaterialMapKind::Normal), 5, 5).r) - 128) <= 1);
    CHECK(get(plain.image(MaterialMapKind::Normal), 5, 5).b == 255);
    CHECK(get(plain.image(MaterialMapKind::Occlusion), 5, 5).r == 255);
    CHECK(says(map_of(plain, MaterialMapKind::Height), "Flat picture"));
    CHECK(map_of(plain, MaterialMapKind::Height).confidence < 0.25f);

    const auto nothing = make_material_maps(make_image(16, 16, {10, 20, 30, 0}));
    REQUIRE_FALSE(nothing.ok());
    CHECK(nothing.error().message.find("transparent") != std::string::npos);
    Image holed = make_image(64, 64, {90, 120, 60, 255});
    fill_rect(holed, 10, 10, 12, 12, {255, 0, 255, 0});
    const ImageMaterialMaps filled = maps_of(holed);
    CHECK(get(filled.image(MaterialMapKind::Albedo), 15, 15) == Rgba{90, 120, 60, 255});
    CHECK(says(map_of(filled, MaterialMapKind::Albedo), "transparent"));

    const ImageMaterialMaps wide = maps_of(make_image(4000, 9, {90, 90, 90, 255}));
    CHECK(wide.image(MaterialMapKind::Normal).width == kImageMaterialMaxSize);
    CHECK(wide.image(MaterialMapKind::Normal).height == 5);
    CHECK_FALSE(wide.warnings.empty());
}

TEST_CASE("material maps: a large shadow with a sharp outline is reported") {
    Image img = wall(128, 128);
    for (int y = 0; y < 128; ++y)
        for (int x = 0; x < 50; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * 128 + x) * 4];
            for (int c = 0; c < 3; ++c) p[c] = std::uint8_t(p[c] * 2 / 5);
        }
    ImageMaterialOptions options;
    options.tile = false;
    const ImageMaterialMaps m = maps_of(img, options);
    CHECK(says(map_of(m, MaterialMapKind::Albedo), "Hard shadow"));
    CHECK_FALSE(says(map_of(maps_of(wall(128, 128), options), MaterialMapKind::Albedo), "Hard shadow"));
}

TEST_CASE("image.to_material: the maps, their documents and a material that passes material.check") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(128, 128, 1.3, 0.6));

    const Json made =
        p.ok("image.to_material", {{"path", "assets/art/wall.png"}, {"surface", "red_brick"}, {"invertHeight", true}});
    CHECK(made["out"] == "assets/art/wall.material.json");
    CHECK(made["width"] == 128);
    CHECK(made["tile"] == true);
    CHECK(made["metallic"] == 0.0);
    CHECK(made["sheet"] == "assets/art/wall_sheet.png");
    CHECK(made.contains("$image"));
    for (const char* map : {"albedo", "height", "normal", "roughness", "occlusion"}) {
        CAPTURE(map);
        CHECK(made["seamCheck"][map]["seamless"] == true);
        CHECK(made["maps"][map]["confidence"].get<double>() > 0.0);
    }
    for (const std::string& rel : files_of("assets/art/wall")) CHECK_MESSAGE(p.exists(rel.c_str()), rel);

    const Json checked = p.ok("material.check", {{"material", "assets/art/wall.material.json"}});
    CHECK(checked["count"] == 0);
    CHECK_FALSE(checked.contains("skipped"));
    CHECK(p.ok("material.info", {{"material", "assets/art/wall.material.json"}})["textures"].size() == 4);
    p.ok("material.graph.validate", {{"material", "assets/art/wall.material.json"}});
    CHECK(p.ok("image.info", {{"path", "assets/art/wall_normal.image.json"}})["width"] == 128);
    CHECK(p.manifest()["assets"]["assets/art/wall_albedo.layers/albedo.png"]["provenance"]["source"] ==
          "assets/art/wall.png");

    // the record in assets.json is one the project check accepts, and the recipe runs again
    for (const ValidationIssue& issue : validate_project(p.dir).errors)
        CHECK_MESSAGE(issue.file != "assets.json", issue.message);
    CHECK(p.ok("assets.regenerate", {{"path", "assets/art/wall_sheet.png"}})["count"] == 1);

    // the same picture and arguments: the same bytes, over its own unchanged files without asking
    std::vector<std::string> first;
    for (const std::string& rel : files_of("assets/art/wall")) first.push_back(read_all(p.file(rel.c_str())));
    p.ok("image.to_material", {{"path", "assets/art/wall.png"}, {"surface", "red_brick"}, {"invertHeight", true}});
    std::size_t i = 0;
    for (const std::string& rel : files_of("assets/art/wall"))
        CHECK_MESSAGE(read_all(p.file(rel.c_str())) == first[i++], rel);

    // a metal, small and not tiled, from a picture outside assets/
    std::filesystem::create_directories(p.file("photos"));
    write_png(p.file("photos/plate.png"), wall(64, 64));
    const Json metal =
        p.ok("image.to_material", {{"path", "photos/plate.png"}, {"surface", "iron"}, {"tile", false}, {"size", 32}});
    CHECK(metal["out"] == "assets/materials/plate.material.json");
    CHECK(metal["metallic"] == 1.0);
    CHECK(metal["width"] == 32);
    CHECK_FALSE(metal.contains("seamCheck"));
    const Json material = Json::parse(read_all(p.file("assets/materials/plate.material.json")));
    CHECK(material["textures"]["albedoTex"]["sampler"] == "linear");
    // the maps that are not colour are data textures, so one material serves gamma and linear scenes
    CHECK_FALSE(material["textures"]["albedoTex"].contains("data"));
    for (const char* name : {"normalTex", "roughnessTex", "occlusionTex"}) {
        CAPTURE(name);
        CHECK(material["textures"][name]["data"] == true);
    }
    CHECK_FALSE(material["params"].contains("linearScene"));
    CHECK(p.ok("material.check", {{"material", "assets/materials/plate.material.json"}})["count"] == 0);
}

TEST_CASE("image.to_material: the shader it generates compiles for every dialect") {
    SetupContext context;
    FA_SKIP_WITHOUT_SHDC(context,
                         "sokol-shdc is not installed (SOKOL_SHDC, or `factoria setup shaders`): the material of "
                         "image.to_material is generated but not compiled here; CI compiles it");
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64));
    p.ok("image.to_material", {{"path", "assets/art/wall.png"}});
    ShaderCompileOptions options;
    options.setup = context;
    options.useCache = false;
    auto compiled = compile_material(p.dir, "assets/art/wall.material.json", options);
    REQUIRE(compiled.ok());
    std::string why;
    for (const ShaderIssue& e : compiled->errors) why += e.to_string() + "\n";
    INFO(why);
    CHECK(compiled->ok);
    CHECK(compiled->twins.size() == 6);
}

TEST_CASE("image.to_material: assets.regenerate keeps what was changed by hand, and keeps the account of its files") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64));
    const Json wallArgs = {{"path", "assets/art/wall.png"}};
    p.ok("image.to_material", wallArgs);

    // another picture: regenerate replaces its own unchanged files, and the next run still knows them as its own
    const std::string before = read_all(p.file("assets/art/wall_albedo.png"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64, 1.3, 0.6));
    CHECK(p.ok("assets.regenerate", {{"path", "assets/art/wall_sheet.png"}})["count"] == 1);
    CHECK(read_all(p.file("assets/art/wall_albedo.png")) != before);
    p.ok("image.to_material", wallArgs);

    // a painted map and a tuned material are the person's: nothing is written, and the error says what and how
    const auto refused = [&](const char* file) {
        const std::string changed = read_all(p.file(file));
        const CommandResult r = p.call("assets.regenerate", {{"path", "assets/art/wall_sheet.png"}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "exists");
        CHECK_MESSAGE(r.error["message"].get<std::string>().find(file) != std::string::npos, r.error.dump());
        const std::string hint = r.error["hint"].get<std::string>();
        CHECK_MESSAGE(hint.find("image.to_material") != std::string::npos, hint);
        CHECK_MESSAGE(hint.find("\"overwrite\":true") != std::string::npos, hint);
        CHECK(read_all(p.file(file)) == changed);
    };
    const std::string painted = "assets/art/wall_roughness.png";
    const std::string own = read_all(p.file(painted.c_str()));
    write_png(p.file(painted.c_str()), make_image(64, 64, {10, 10, 10, 255}));
    refused(painted.c_str());
    write_all(p.file(painted.c_str()), own);
    Json material = Json::parse(read_all(p.file("assets/art/wall.material.json")));
    material["params"]["metallic"]["default"] = 0.25;
    write_all(p.file("assets/art/wall.material.json"), material.dump(2));
    refused("assets/art/wall.material.json");
}

TEST_CASE("image.to_material: assets.regenerate keeps a map painted by hand, whichever recipe would write over it") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64));
    p.ok("image.to_material", {{"path", "assets/art/wall.png"}});
    CHECK_FALSE(p.ok("assets.regenerate", {{"all", true}}).contains("failed"));

    // the PNG has a recipe of its own (image.bake of its document), which would write over what was painted on it
    const std::string painted = "assets/art/wall_roughness.png";
    write_png(p.file(painted.c_str()), make_image(64, 64, {10, 10, 10, 255}));
    const std::string changed = read_all(p.file(painted.c_str()));
    const Json all = p.ok("assets.regenerate", {{"all", true}});
    CHECK(read_all(p.file(painted.c_str())) == changed);
    REQUIRE(all.contains("failed"));
    CHECK(all["failed"].size() == 2);  // the set and the bake of that map
    for (const Json& f : all["failed"]) {
        CHECK(f["error"]["code"] == "exists");
        CHECK_MESSAGE(f["error"]["message"].get<std::string>().find(painted) != std::string::npos, f.dump());
    }
    const CommandResult one = p.call("assets.regenerate", {{"path", painted}});
    REQUIRE_FALSE(one.ok);
    CHECK(one.error["code"] == "exists");
    CHECK_MESSAGE(one.error["hint"].get<std::string>().find("image.bake") != std::string::npos, one.error.dump());
    CHECK(read_all(p.file(painted.c_str())) == changed);

    // baked again from its document it is the bake's own file, also when the document changed since image.to_material
    const std::string document = "assets/art/wall_roughness.image.json";
    Json doc = Json::parse(read_all(p.file(document.c_str())));
    doc["layers"][0]["opacity"] = 0.5;
    write_all(p.file(document.c_str()), doc.dump(2));
    p.ok("image.bake", {{"path", document}});
    CHECK(p.ok("assets.regenerate", {{"path", painted}})["count"] == 1);
}

TEST_CASE("image.to_material: the maps carry what their picture says about its license and author, and no more") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/free.png"), wall(64, 64));
    write_png(p.file("assets/art/unknown.png"), wall(64, 64));
    write_all(p.file("assets.json"), R"({"assets":{"assets/art/free.png":{"provenance":
        {"origin":"original","ai":false,"license":"CC-BY-4.0","author":"Ada"}}}})");
    const auto provenance = [&](const std::string& rel) { return p.manifest()["assets"][rel]["provenance"]; };

    for (const std::string name : {"free", "unknown"}) {
        CAPTURE(name);
        const std::string base = "assets/art/" + name;
        p.ok("image.to_material", {{"path", base + ".png"}});
        std::vector<std::string> first;
        for (const std::string& rel : files_of(base)) first.push_back(read_all(p.file(rel)));
        p.ok("image.to_material", {{"path", base + ".png"}});
        std::size_t i = 0;
        for (const std::string& rel : files_of(base)) CHECK_MESSAGE(read_all(p.file(rel)) == first[i++], rel);
    }
    for (const char* file : {"_normal.png", "_albedo.layers/albedo.png", "_sheet.png"}) {
        CAPTURE(file);
        CHECK(provenance(std::string("assets/art/free") + file)["license"] == "CC-BY-4.0");
        CHECK(provenance(std::string("assets/art/free") + file)["author"] == "Ada");
        CHECK_FALSE(provenance(std::string("assets/art/unknown") + file).contains("license"));
        CHECK_FALSE(provenance(std::string("assets/art/unknown") + file).contains("author"));
    }
    // baking a map's document again claims nothing either
    p.ok("image.bake", {{"path", "assets/art/unknown_normal.image.json"}});
    CHECK_FALSE(provenance("assets/art/unknown_normal.png").contains("license"));
}

TEST_CASE("image.to_material: a material that would write over its picture in another letter case is refused") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    // the picture is PIEDR\u00c1_albedo.png, the albedo map would be piedr\u00e1_albedo.png: one file on Windows and macOS
    const std::filesystem::path picture =
        p.file("assets/art") / std::filesystem::path(std::u8string(u8"PIEDR\u00c1_albedo.png"));
    write_png(picture, wall(64, 64));
    const std::string bytes = read_all(picture);
    const CommandResult r = p.call("image.to_material", {{"path", "assets/art/PIEDR\xC3\x81_albedo.png"},
                                                         {"out", "assets/art/piedr\xC3\xA1.material.json"},
                                                         {"overwrite", true}});
    REQUIRE_FALSE(r.ok);
    CHECK_MESSAGE(r.error.dump().find("picture being read") != std::string::npos, r.error.dump());
    CHECK(read_all(picture) == bytes);
}

TEST_CASE("image.to_material: it replaces only its own unchanged files, and refuses before it writes") {
    MaterialProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64));
    write_png(p.file("assets/art/mine_height.png"), make_image(4, 4, {1, 2, 3, 255}));
    const std::string mine = read_all(p.file("assets/art/mine_height.png"));

    auto refused = [&](const Json& args, const std::string& code, const std::string& needle) {
        const CommandResult r = p.call("image.to_material", args);
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == code);
        CHECK_MESSAGE(r.error.dump().find(needle) != std::string::npos, r.error.dump());
    };
    const Json wallArgs = {{"path", "assets/art/wall.png"}};
    refused({{"path", "assets/art/wall.png"}, {"out", "assets/art/mine.material.json"}}, "exists", "mine_height.png");
    refused({{"path", "assets/art/wall.png"}, {"surface", "red_brik"}}, "invalid_argument", "red_brick");
    refused({{"path", "assets/art/wall.png"}, {"out", "assets/art/wall.json"}}, "invalid_argument", "/out");
    refused({{"path", "assets/art/wall.png"}, {"out", "art/x.material.json"}}, "invalid_argument", "/out");
    refused({{"path", "assets/art/none.png"}}, "invalid_argument", "/path");
    refused({{"path", "assets/art/wall.png"}, {"size", 4000}}, "invalid_arguments", "size");
    write_png(p.file("assets/art/a_sheet.png"), wall(64, 64));
    refused({{"path", "assets/art/a_sheet.png"}, {"out", "assets/art/a.material.json"}, {"overwrite", true}},
            "invalid_argument", "picture being read");
    CHECK(read_all(p.file("assets/art/mine_height.png")) == mine);
    CHECK_FALSE(p.exists("assets/art/mine.material.json"));
    CHECK_FALSE(p.exists("assets/art/mine_albedo.png"));
    CHECK_FALSE(p.exists("assets/art/wall_albedo.png"));

    p.ok("image.to_material", wallArgs);
    // a map somebody changed is theirs
    write_png(p.file("assets/art/wall_height.png"), make_image(4, 4, {9, 9, 9, 255}));
    const std::string changed = read_all(p.file("assets/art/wall_height.png"));
    refused(wallArgs, "exists", "wall_height.png");
    CHECK(read_all(p.file("assets/art/wall_height.png")) == changed);
    p.ok("image.to_material", {{"path", "assets/art/wall.png"}, {"overwrite", true}});
    CHECK(read_all(p.file("assets/art/wall_height.png")) != changed);
}

TEST_CASE("image.to_material: a write that fails half way leaves the files as they were") {
    namespace sfs = std::filesystem;
    MaterialProject p;
    sfs::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/wall.png"), wall(64, 64));
    // the last map's folder refuses new files, after four maps were written
    const sfs::path locked = p.file("assets/art/wall_occlusion.layers");
    sfs::create_directories(locked);
    sfs::permissions(locked, sfs::perms::owner_read | sfs::perms::owner_exec);
    bool refuses = false;
    {
        std::ofstream probe(locked / "probe");
        refuses = !probe.is_open();
    }
    if (refuses) {  // Windows and a root user write there anyway
        const CommandResult r = p.call("image.to_material", {{"path", "assets/art/wall.png"}});
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find("Nothing was changed") != std::string::npos, r.error.dump());
        for (const std::string& rel : files_of("assets/art/wall")) CHECK_MESSAGE(!p.exists(rel.c_str()), rel);
        CHECK_FALSE(p.exists("assets/art/wall_albedo.layers"));
        if (p.exists("assets.json")) CHECK(p.manifest()["assets"].dump().find("wall_albedo") == std::string::npos);
        CHECK(p.exists("assets/art/wall.png"));
    }
    sfs::permissions(locked, sfs::perms::owner_all);
}
