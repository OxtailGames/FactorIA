// assets.bake_directions: a 3D model drawn from compass directions into sprite sheets. The bake draws with the GPU of the machine,
// so the tests that draw skip (with a message) where the engine finds no graphics device; the argument checks need none.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <set>
#include <vector>
#include <string>

#include "asset_test_helpers.h"
#include "fa/core/asset_manifest.h"
#include "fa/tooling/palette.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

struct DirProject {
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    DirProject() {
        dir = tmp.str();
        auto made = create_project(dir, "2d-empty");
        REQUIRE_MESSAGE(made.ok(), "create_project failed");
        register_tooling_commands(reg, dir);
        put("assets/models/man.model.json", kMan);
        put("assets/models/rig.gltf", read_all(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf"));
    }
    stdfs::path file(const std::string& rel) const { return stdfs::path(dir) / rel; }
    void put(const std::string& rel, const std::string& text) {
        stdfs::create_directories(file(rel).parent_path());
        write_all(file(rel), text);
    }
    Json manifest() const { return parse_json(read_all(file("assets.json")), "assets.json").value(); }

    static constexpr const char* kMan = R"({"format":"factoria.model/1",
      "knobs":{"height":{"doc":"How tall the body is","default":1.0,"min":0.5,"max":3}},
      "materials":{"red":{"color":[0.8,0.2,0.2,1]},"blue":{"color":[0.1,0.2,1,1]}},
      "nodes":[{"op":"box","id":"body","size":[0.6,{"$knob":"height"},0.3],"position":[0,0.5,0],"material":"red"},
               {"op":"box","id":"nose","size":[0.15,0.15,0.4],"position":[0,0.9,0.3],"material":"blue"}]})";
};

bool no_gpu(const CommandResult& r) {
    if (r.ok || r.error.value("code", std::string()) != "no_gpu") return false;
    MESSAGE("skipped: no graphics device on this machine (" << r.error.value("message", std::string()) << ")");
    return true;
}

std::string message(const CommandResult& r) {
    return r.error.value("message", std::string()) + " " + r.error.value("hint", std::string());
}

Json man_args(const std::string& out, int directions, int size) {
    return Json{{"model", "assets/models/man.model.json"}, {"out", out}, {"directions", directions}, {"size", size}, {"overwrite", true}};
}

// The mean x of the strongly blue pixels (the nose of the model) of a cell, or -1 when there are none.
double blue_centre(const Image& img, int x0, int y0, int size) {
    double sum = 0;
    int n = 0;
    for (int y = y0; y < y0 + size; ++y)
        for (int x = x0; x < x0 + size; ++x) {
            const Rgba c = get(img, x, y);
            if (c.a > 200 && c.b > c.r + 60) {
                sum += x - x0;
                ++n;
            }
        }
    return n == 0 ? -1.0 : sum / n;
}

int ink_width(const Image& img, int x0, int y0, int size) {
    int left = -1, right = -1;
    for (int x = x0; x < x0 + size; ++x)
        for (int y = y0; y < y0 + size; ++y)
            if (get(img, x, y).a > 8) {
                if (left < 0) left = x;
                right = x;
                break;
            }
    return left < 0 ? 0 : right - left + 1;
}

int ink_height(const Image& img, int x0, int y0, int size) {
    int top = -1, bottom = -1;
    for (int y = y0; y < y0 + size; ++y)
        for (int x = x0; x < x0 + size; ++x)
            if (get(img, x, y).a > 8) {
                if (top < 0) top = y;
                bottom = y;
            }
    return top < 0 ? 0 : bottom - top + 1;
}

}  // namespace

TEST_CASE("assets.bake_directions: arguments are checked with errors that teach (no GPU needed)") {
    DirProject p;
    auto call = [&](Json args) { return p.reg.call("assets.bake_directions", args); };
    const Json ok = Json{{"model", "assets/models/man.model.json"}, {"out", "assets/sprites/man.png"}, {"size", 32}};
    auto with = [&](const char* key, Json v) {
        Json a = ok;
        a[key] = v;
        return a;
    };

    CommandResult typo = call(with("direction", 8));
    REQUIRE_FALSE(typo.ok);
    CHECK(message(typo).find("directions") != std::string::npos);  // did you mean

    CommandResult three = call(with("directions", 3));
    REQUIRE_FALSE(three.ok);
    CHECK(message(three).find("/directions") != std::string::npos);
    CHECK(message(three).find("16") != std::string::npos);

    CommandResult angle = call(with("angle", 120));
    REQUIRE_FALSE(angle.ok);
    CHECK(message(angle).find("/angle") != std::string::npos);

    CommandResult projection = call(with("projection", "perspectiv"));
    REQUIRE_FALSE(projection.ok);
    CHECK(message(projection).find("perspective") != std::string::npos);

    CommandResult noSize = call(Json{{"model", "assets/models/man.model.json"}, {"out", "assets/sprites/man.png"}});
    REQUIRE_FALSE(noSize.ok);
    CHECK(message(noSize).find("size") != std::string::npos);

    Json tooBig = ok;
    tooBig["size"] = 512;
    tooBig["pixelSize"] = 8;
    CommandResult big = call(tooBig);
    REQUIRE_FALSE(big.ok);
    CHECK(message(big).find("/pixelSize") != std::string::npos);

    Json notPng = ok;
    notPng["out"] = "assets/sprites/man.jpg";
    CommandResult jpg = call(notPng);
    REQUIRE_FALSE(jpg.ok);
    CHECK(message(jpg).find(".png") != std::string::npos);

    Json notModel = ok;
    notModel["model"] = "assets/models/man.json";
    CommandResult wrong = call(notModel);
    REQUIRE_FALSE(wrong.ok);
    CHECK(message(wrong).find("/model") != std::string::npos);

    Json missing = ok;
    missing["model"] = "assets/models/nope.model.json";
    CommandResult none = call(missing);
    REQUIRE_FALSE(none.ok);
    CHECK(message(none).find("nope.model.json") != std::string::npos);

    Json glbKnobs = Json{{"model", "assets/models/rig.gltf"}, {"out", "assets/sprites/rig.png"}, {"size", 32}, {"knobs", Json{{"height", 2}}}};
    CommandResult knobs = call(glbKnobs);
    REQUIRE_FALSE(knobs.ok);
    CHECK(message(knobs).find("glTF") != std::string::npos);

    Json badClip = Json{{"model", "assets/models/rig.gltf"}, {"out", "assets/sprites/rig.png"}, {"size", 32}, {"clips", Json::array({"Bent"})}};
    CommandResult clip = call(badClip);
    REQUIRE_FALSE(clip.ok);
    CHECK(message(clip).find("Did you mean 'Bend'") != std::string::npos);

    Json twins = ok;
    twins["variants"] = Json::array({Json{{"name", "Tall"}}, Json{{"name", "tall"}}});
    CommandResult dup = call(twins);
    REQUIRE_FALSE(dup.ok);
    CHECK(message(dup).find("/variants/1/name") != std::string::npos);

    Json unsafe = ok;
    unsafe["variants"] = Json::array({Json{{"name", "../x"}}});
    CHECK_FALSE(call(unsafe).ok);

    // 240 fps over a clip of one second, from 16 directions, is far over the cells of one sheet: judged before the GPU is asked.
    Json many = Json{{"model", "assets/models/rig.gltf"}, {"out", "assets/sprites/rig.png"}, {"size", 32}, {"directions", 16}, {"fps", 240},
                     {"clips", Json::array({"Bend"})}};
    CommandResult cells = call(many);
    REQUIRE_FALSE(cells.ok);
    CHECK(message(cells).find("cells") != std::string::npos);

    p.put("assets/sprites/there.png", "x");
    Json exists = ok;
    exists["out"] = "assets/sprites/there.png";
    CommandResult e = call(exists);
    REQUIRE_FALSE(e.ok);
    CHECK(message(e).find("overwrite") != std::string::npos);

    Json outside = ok;
    outside["out"] = "../escape.png";
    CHECK_FALSE(call(outside).ok);
    CHECK_FALSE(stdfs::exists(p.file("../escape.png")));
}

TEST_CASE("assets.bake_directions: eight directions of a model document, the same pixels twice, and the sheet entry") {
    DirProject p;
    CommandResult a = p.reg.call("assets.bake_directions", man_args("assets/sprites/man.png", 8, 48));
    if (no_gpu(a)) return;
    REQUIRE_MESSAGE(a.ok, a.error.dump());
    const std::string first = read_all(p.file("assets/sprites/man.png"));

    REQUIRE(a.result["sheets"].size() == 1);
    const Json& sheet = a.result["sheets"][0];
    CHECK(sheet["path"] == "assets/sprites/man.png");
    CHECK(sheet["cell"]["w"] == 48);
    CHECK(sheet["cell"]["h"] == 48);
    REQUIRE(sheet["clips"].size() == 8);
    CHECK(sheet["clips"][0] == "idle_s");
    CHECK(sheet["clips"][2] == "idle_e");
    CHECK(sheet["clips"][6] == "idle_w");
    CHECK(sheet["directions"][1] == "se");
    CHECK(a.result["$image"]["mimeType"] == "image/png");
    CHECK_FALSE(has_warning(a.result, "edge"));
    CHECK_FALSE(has_warning(a.result, "nothing"));

    CommandResult b = p.reg.call("assets.bake_directions", man_args("assets/sprites/man.png", 8, 48));
    REQUIRE_MESSAGE(b.ok, b.error.dump());
    CHECK(read_all(p.file("assets/sprites/man.png")) == first);  // fixed step, no randomness: the same bytes

    const Image img = read_png(p.file("assets/sprites/man.png"));
    const int pitch = 48 + 2;
    CHECK(img.width == 8 * pitch);
    CHECK(img.height == pitch);
    // The model turns and the camera stays: its nose (+Z, blue) points to the right from the east and to the left from the west,
    // and it is behind the body from the north, so it is hardly seen there.
    const double east = blue_centre(img, 1 + 2 * pitch, 1, 48), west = blue_centre(img, 1 + 6 * pitch, 1, 48);
    const double south = blue_centre(img, 1, 1, 48);
    REQUIRE(east >= 0);
    REQUIRE(west >= 0);
    REQUIRE(south >= 0);
    CHECK(east > 24);
    CHECK(west < 24);
    CHECK(south > 12);
    CHECK(south < 36);
    // One zoom for every direction: the sprite keeps its height while it turns.
    const int hs = ink_height(img, 1, 1, 48), he = ink_height(img, 1 + 2 * pitch, 1, 48);
    CHECK(std::abs(hs - he) <= 14);
    CHECK(hs > 24);

    const Json e = p.manifest()["assets"]["assets/sprites/man.png"];
    CHECK(e["sheet"]["frames"] == 8);
    CHECK(e["sheet"]["padding"] == 1);
    CHECK(e["sheet"]["frameWidth"] == 48);
    REQUIRE(e["sheet"]["directions"].is_array());
    CHECK(e["sheet"]["directions"].size() == 8);
    CHECK(e["sheet"]["baked"]["from"] == "assets/models/man.model.json");
    CHECK(e["sheet"]["baked"]["angle"] == 30);
    CHECK(e["sheet"]["baked"]["projection"] == "orthographic");
    CHECK(e["sheet"]["baked"]["knobs"]["height"] == 1.0);
    CHECK(e["sheet"]["clips"][2]["name"] == "idle_e");
    CHECK(e["sheet"]["clips"][2]["firstFrame"] == 2);
    CHECK(e["provenance"]["recipe"]["command"] == "assets.bake_directions");
    CHECK(e["provenance"]["recipe"]["args"]["model"] == "assets/models/man.model.json");
    CHECK(e["provenance"]["origin"] == "generated");
    CHECK_FALSE(a.result.contains("prefab"));

    // The temporary files of the bake are gone.
    for (const auto& entry : stdfs::directory_iterator(p.file(".factoria/tmp"))) {
        CAPTURE(entry.path().string());
        CHECK(entry.path().filename().string().find("bake_directions") == std::string::npos);
    }

    // Regenerates from the recipe, byte for byte.
    write_all(p.file("assets/sprites/man.png"), "spoiled");
    CommandResult r = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/man.png"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(read_all(p.file("assets/sprites/man.png")) == first);
}

TEST_CASE("assets.bake_directions: variants write one sheet each, from the knobs of the variant") {
    DirProject p;
    Json args = Json{{"model", "assets/models/man.model.json"},
                     {"out", "assets/sprites/kit.png"},
                     {"directions", 2},
                     {"size", 48},
                     {"variants", Json::array({Json{{"name", "short"}, {"knobs", Json{{"height", 0.6}}}},
                                               Json{{"name", "tall"}, {"knobs", Json{{"height", 2.4}}}}})}};
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result["sheets"].size() == 2);
    CHECK(r.result["sheets"][0]["path"] == "assets/sprites/kit_short.png");
    CHECK(r.result["sheets"][1]["path"] == "assets/sprites/kit_tall.png");
    CHECK(r.result["sheets"][1]["variant"] == "tall");
    CHECK_FALSE(stdfs::exists(p.file("assets/sprites/kit.png")));
    CHECK(r.result["sheets"][1]["clips"][0] == "idle_e");

    const Json m = p.manifest();
    CHECK(m["assets"]["assets/sprites/kit_short.png"]["sheet"]["baked"]["knobs"]["height"] == 0.6);
    CHECK(m["assets"]["assets/sprites/kit_tall.png"]["sheet"]["baked"]["knobs"]["height"] == 2.4);
    // Each sheet is fitted to its own model: the two sprites fill the cell alike, so the taller model is not drawn taller.
    const Image shortImg = read_png(p.file("assets/sprites/kit_short.png"));
    const Image tallImg = read_png(p.file("assets/sprites/kit_tall.png"));
    CHECK(ink_height(shortImg, 1, 1, 48) > 24);
    CHECK(ink_height(tallImg, 1, 1, 48) > 24);
    CHECK(read_all(p.file("assets/sprites/kit_short.png")) != read_all(p.file("assets/sprites/kit_tall.png")));
    // The recipe of a variant's sheet makes that sheet alone.
    const Json recipe = m["assets"]["assets/sprites/kit_tall.png"]["provenance"]["recipe"];
    CHECK(recipe["args"]["out"] == "assets/sprites/kit_tall.png");
    CHECK(recipe["args"]["knobs"]["height"] == 2.4);
    CHECK_FALSE(recipe["args"].contains("variants"));
}

TEST_CASE("assets.bake_directions: the clips of a glTF, a frame every 1/fps, named <clip>_<direction>") {
    DirProject p;
    Json args = Json{{"model", "assets/models/rig.gltf"}, {"out", "assets/sprites/rig.png"}, {"directions", 2}, {"size", 32},
                     {"fps", 4}, {"clips", Json::array({"Bend"})}};
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json e = p.manifest()["assets"]["assets/sprites/rig.png"]["sheet"];
    REQUIRE(e["clips"].size() == 2);
    CHECK(e["clips"][0]["name"] == "Bend_e");
    CHECK(e["clips"][1]["name"] == "Bend_w");
    CHECK(e["clips"][0]["fps"] == 4);
    CHECK(e["clips"][0]["firstFrame"] == 0);
    CHECK(e["clips"][0]["lastFrame"] == 3);  // Bend lasts 1 s: 4 frames at 4 fps
    CHECK(e["clips"][1]["firstFrame"] == 4);
    CHECK(e["clips"][1]["lastFrame"] == 7);
    CHECK(e["frames"] == 8);
    CHECK(e["columns"] == 4);
    CHECK(e["rows"] == 2);
    CHECK(e["baked"]["knobs"].is_object());
    CHECK(e["baked"]["knobs"].empty());

    // The tip bends: the frames of one clip differ.
    const Image img = read_png(p.file("assets/sprites/rig.png"));
    const int pitch = 32 + 2;
    int differing = 0;
    for (int y = 0; y < 32; ++y)
        for (int x = 0; x < 32; ++x)
            if (!(get(img, 1 + x, 1 + y) == get(img, 1 + 3 * pitch + x, 1 + y))) ++differing;
    CHECK(differing > 0);

    // With no `clips` it bakes every clip of the model.
    Json all = args;
    all.erase("clips");
    all["fps"] = 2;
    all["out"] = "assets/sprites/rig_all.png";
    CommandResult every = p.reg.call("assets.bake_directions", all);
    REQUIRE_MESSAGE(every.ok, every.error.dump());
    CHECK(every.result["sheets"][0]["clips"].size() == 6);  // three clips x two directions
}

TEST_CASE("assets.bake_directions: pixelSize gives hard edges and the palette limits the colours; perspective differs") {
    DirProject p;
    Json args = man_args("assets/sprites/px.png", 4, 24);
    args["pixelSize"] = 4;
    args["palette"] = "pc16";
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Image img = read_png(p.file("assets/sprites/px.png"));
    CHECK(img.width == 4 * 24);  // no gutter in pixel-art mode
    std::set<std::uint32_t> colours;
    int visible = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Rgba c = get(img, x, y);
            CHECK((c.a == 0 || c.a == 255));
            if (c.a == 255) {
                ++visible;
                colours.insert(std::uint32_t(c.r) << 16 | std::uint32_t(c.g) << 8 | c.b);
            }
        }
    CHECK(visible > 100);
    CHECK(colours.size() <= 16);
    auto palette = read_palette("pc16");
    REQUIRE(palette.ok());
    const RgbPalette rgb = to_rgb_palette(*palette);
    for (std::uint32_t c : colours) {
        bool found = false;
        for (const auto& q : rgb) found = found || c == (std::uint32_t(q[0]) << 16 | std::uint32_t(q[1]) << 8 | q[2]);
        CHECK(found);
    }
    CHECK(p.manifest()["assets"]["assets/sprites/px.png"]["sheet"].value("padding", 0) == 0);

    Json ortho = man_args("assets/sprites/o.png", 1, 48);
    Json persp = man_args("assets/sprites/p.png", 1, 48);
    persp["projection"] = "perspective";
    CommandResult a = p.reg.call("assets.bake_directions", ortho);
    CommandResult b = p.reg.call("assets.bake_directions", persp);
    REQUIRE_MESSAGE(a.ok, a.error.dump());
    REQUIRE_MESSAGE(b.ok, b.error.dump());
    CHECK(read_all(p.file("assets/sprites/o.png")) != read_all(p.file("assets/sprites/p.png")));
    CHECK(p.manifest()["assets"]["assets/sprites/p.png"]["sheet"]["baked"]["projection"] == "perspective");
    CHECK(a.result["sheets"][0]["clips"][0] == "idle_s");  // one direction: s
}

TEST_CASE("assets.bake_directions: the camera angle changes the picture: a side view is a tall rectangle, a top-down one nearly square") {
    DirProject p;
    Json side = man_args("assets/sprites/side.png", 1, 48);
    side["angle"] = 0;
    Json top = man_args("assets/sprites/top.png", 1, 48);
    top["angle"] = 90;
    CommandResult a = p.reg.call("assets.bake_directions", side);
    if (no_gpu(a)) return;
    REQUIRE_MESSAGE(a.ok, a.error.dump());
    CommandResult b = p.reg.call("assets.bake_directions", top);
    REQUIRE_MESSAGE(b.ok, b.error.dump());
    const Image sideImg = read_png(p.file("assets/sprites/side.png"));
    const Image topImg = read_png(p.file("assets/sprites/top.png"));
    // The sprite is fitted to the cell either way, so compare shapes: from the side the body (0.6 x 1) is a tall rectangle; from above it
    // is its roof and the nose (0.6 x 0.65), nearly square.
    const double sideAspect = double(ink_width(sideImg, 1, 1, 48)) / ink_height(sideImg, 1, 1, 48);
    const double topAspect = double(ink_width(topImg, 1, 1, 48)) / ink_height(topImg, 1, 1, 48);
    CHECK(topAspect > sideAspect + 0.2);
}
