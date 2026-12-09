// assets.bake_directions: a 3D model drawn from compass directions into sprite sheets. The bake draws with the GPU of the machine,
// so the tests that draw skip (with a message) where the engine finds no graphics device; the argument checks need none.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <set>
#include <vector>
#include <string>

#include "asset_test_helpers.h"
#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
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
        put("assets/models/rig.gltf",
            read_all(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf"));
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
    return Json{{"model", "assets/models/man.model.json"},
                {"out", out},
                {"directions", directions},
                {"size", size},
                {"overwrite", true}};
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

    Json glbKnobs = Json{{"model", "assets/models/rig.gltf"},
                         {"out", "assets/sprites/rig.png"},
                         {"size", 32},
                         {"knobs", Json{{"height", 2}}}};
    CommandResult knobs = call(glbKnobs);
    REQUIRE_FALSE(knobs.ok);
    CHECK(message(knobs).find("glTF") != std::string::npos);

    Json badClip = Json{{"model", "assets/models/rig.gltf"},
                        {"out", "assets/sprites/rig.png"},
                        {"size", 32},
                        {"clips", Json::array({"Bent"})}};
    CommandResult clip = call(badClip);
    REQUIRE_FALSE(clip.ok);
    CHECK(message(clip).find("Did you mean 'Bend'") != std::string::npos);

    // A model document has no animation clips.
    Json docClips = ok;
    docClips["clips"] = Json::array({"walk"});
    CommandResult docClip = call(docClips);
    REQUIRE_FALSE(docClip.ok);
    CHECK(message(docClip).find("/clips") != std::string::npos);
    CHECK(message(docClip).find("model document") != std::string::npos);

    // The work of a call is capped by the pixels it draws (cells x canvas x canvas), not by time: 9 variants of 16 directions at 2048 x 2048.
    Json heavy = Json{{"model", "assets/models/man.model.json"},
                      {"out", "assets/sprites/heavy.png"},
                      {"size", 1024},
                      {"pixelSize", 2},
                      {"directions", 16}};
    Json kit = Json::array();
    for (int i = 0; i < 9; ++i) kit.push_back(Json{{"name", "v" + std::to_string(i)}});
    heavy["variants"] = kit;
    CommandResult heavyCall = call(heavy);
    REQUIRE_FALSE(heavyCall.ok);
    CAPTURE(message(heavyCall));
    CHECK(message(heavyCall).find("/size") != std::string::npos);
    CHECK(message(heavyCall).find("million pixels") != std::string::npos);
    CHECK_FALSE(stdfs::exists(p.file("assets/sprites/heavy_v0.png")));

    Json twins = ok;
    twins["variants"] = Json::array({Json{{"name", "Tall"}}, Json{{"name", "tall"}}});
    CommandResult dup = call(twins);
    REQUIRE_FALSE(dup.ok);
    CHECK(message(dup).find("/variants/1/name") != std::string::npos);

    Json unsafe = ok;
    unsafe["variants"] = Json::array({Json{{"name", "../x"}}});
    CHECK_FALSE(call(unsafe).ok);

    // 240 fps over a clip of one second, from 16 directions, is far over the cells of one sheet: judged before the GPU is asked.
    Json many = Json{{"model", "assets/models/rig.gltf"},
                     {"out", "assets/sprites/rig.png"},
                     {"size", 32},
                     {"directions", 16},
                     {"fps", 240},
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
    // "reaches the edge of the picture the bake draws" is decided by the fit (one pixel of margin is kept), whatever the antialiasing of
    // the GPU in use; "touches the edge of the cell" reads the soft pixels of the border and is not asserted.
    CHECK_FALSE(has_warning(a.result, "reaches the edge"));
    CHECK_FALSE(has_warning(a.result, "Nothing is drawn"));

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
    Json args = Json{{"model", "assets/models/rig.gltf"},
                     {"out", "assets/sprites/rig.png"},
                     {"directions", 2},
                     {"size", 32},
                     {"fps", 4},
                     {"clips", Json::array({"Bend"})}};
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

TEST_CASE(
    "assets.bake_directions: pixelSize gives hard edges and the palette limits the colours; perspective differs") {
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

TEST_CASE("assets.bake_directions: the camera angle changes the picture: a side view is a tall rectangle, a top-down "
          "one nearly square") {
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

// ---- the prefab (`prefab`) ----------------------------------------------------------------------------------------------------------

namespace {

constexpr const char* kSlab = R"({"format":"factoria.model/1","materials":{"red":{"color":[0.8,0.2,0.2,1]}},
  "nodes":[{"op":"box","id":"slab","size":[2,1,1],"position":[0,0.5,0],"material":"red"}]})";
constexpr const char* kDrum = R"({"format":"factoria.model/1","materials":{"red":{"color":[0.8,0.2,0.2,1]}},
  "nodes":[{"op":"cylinder","id":"drum","radius":0.5,"height":1,"segments":12,"position":[0,0.5,0],"material":"red"}]})";

struct LoadedPrefab {
    World world;
    Entity root = kNullEntity;
};

// Instantiates a prefab file of the project into a world, as a game would.
void load_prefab(LoadedPrefab& out, const DirProject& p, const std::string& rel) {
    const stdfs::path saved = fs::project_root();
    fs::set_project_root(stdfs::path(p.dir));
    LoadReport report;
    out.root = instantiate_prefab(out.world, rel, kNullEntity, report);
    fs::set_project_root(saved);
    REQUIRE_MESSAGE(report.ok(), report.summary());
    REQUIRE(bool(out.root));
}

}  // namespace

TEST_CASE("assets.bake_directions: `prefab` is checked with errors that teach (no GPU needed)") {
    DirProject p;
    p.put("assets/models/flat.model.json", R"({"format":"factoria.model/1","materials":{"red":{"color":[1,0,0,1]}},
      "nodes":[{"op":"box","id":"s","size":[1,1,0.001],"position":[0,0.5,0],"material":"red"}]})");
    auto call = [&](Json prefab, const char* model = "assets/models/man.model.json", Json extra = Json::object()) {
        Json a = Json{{"model", model}, {"out", "assets/sprites/m.png"}, {"size", 32}, {"prefab", prefab}};
        for (auto it = extra.begin(); it != extra.end(); ++it) a[it.key()] = it.value();
        return p.reg.call("assets.bake_directions", a);
    };

    CommandResult polygon = call(Json{{"collider", "polygon"}});
    REQUIRE_FALSE(polygon.ok);
    CHECK(message(polygon).find("/prefab/collider") != std::string::npos);
    CAPTURE(message(polygon));
    CHECK(message(polygon).find("no polygon") != std::string::npos);
    CHECK(message(polygon).find("box") != std::string::npos);

    CommandResult kind = call(Json{{"kind", "isometrc"}});
    REQUIRE_FALSE(kind.ok);
    CHECK(message(kind).find("Did you mean 'isometric'") != std::string::npos);

    CommandResult shape = call(Json{{"colider", "box"}});
    REQUIRE_FALSE(shape.ok);
    CHECK(message(shape).find("collider") != std::string::npos);  // did you mean

    CommandResult out = call(Json{{"out", "prefabs/tower.json"}});
    REQUIRE_FALSE(out.ok);
    CHECK(message(out).find(".prefab.json") != std::string::npos);

    CommandResult number = call(Json(5));
    REQUIRE_FALSE(number.ok);
    CHECK(message(number).find("/prefab") != std::string::npos);

    // A flat model has no depth for a top-down collider: judged before the GPU is asked, naming what to do.
    CommandResult flat = call(Json(true), "assets/models/flat.model.json", Json{{"angle", 90}});
    REQUIRE_FALSE(flat.ok);
    CAPTURE(message(flat));
    CHECK(message(flat).find("footprint") != std::string::npos);
    CHECK(message(flat).find("none") != std::string::npos);
    CHECK_FALSE(stdfs::exists(p.file("assets/sprites/m.png")));

    // An isometric collider is foreshortened by sin(angle): from a camera at 0 degrees it has no depth left.
    CommandResult flatIso = call(Json{{"kind", "isometric"}}, "assets/models/man.model.json", Json{{"angle", 0}});
    REQUIRE_FALSE(flatIso.ok);
    CAPTURE(message(flatIso));
    CHECK(message(flatIso).find("/prefab") != std::string::npos);
    CHECK(message(flatIso).find("foreshortened") != std::string::npos);
    CHECK(message(flatIso).find("none") != std::string::npos);

    p.put("assets/sprites/m.prefab.json", "{}");
    CommandResult exists = call(Json(true));
    REQUIRE_FALSE(exists.ok);
    CHECK(message(exists).find("m.prefab.json") != std::string::npos);
    CHECK(message(exists).find("overwrite") != std::string::npos);
}

TEST_CASE(
    "assets.bake_directions: top-down prefab: a 2 x 1 slab gets a box collider of its footprint, a drum a circle") {
    DirProject p;
    p.put("assets/models/slab.model.json", kSlab);
    p.put("assets/models/drum.model.json", kDrum);
    Json args = Json{{"model", "assets/models/slab.model.json"},
                     {"out", "assets/sprites/slab.png"},
                     {"directions", 4},
                     {"size", 64},
                     {"angle", 90},
                     {"prefab", true}};
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["sheets"][0]["prefab"] == "assets/sprites/slab.prefab.json");

    const Image img = read_png(p.file("assets/sprites/slab.png"));
    LoadedPrefab lp;
    load_prefab(lp, p, "assets/sprites/slab.prefab.json");
    World& w = lp.world;
    const Sprite* sprite = w.get<Sprite>(lp.root);
    const SpriteAnimator* anim = w.get<SpriteAnimator>(lp.root);
    const Collider2D* collider = w.get<Collider2D>(lp.root);
    const ShadowCaster2D* shadow = w.get<ShadowCaster2D>(lp.root);
    REQUIRE(sprite);
    REQUIRE(anim);
    REQUIRE(collider);
    REQUIRE(shadow);
    CHECK(sprite->texture == "assets/sprites/slab.png");
    CHECK(anim->clip == "idle_s");
    CHECK(sprite->size.x == doctest::Approx(64));
    CHECK(collider->shape == ColliderShape::Box);
    // From above, the slab is a rectangle 2 x 1: the collider is the size of its ink (the sprite is 1 unit per pixel).
    CHECK(collider->size.x == doctest::Approx(ink_width(img, 1, 1, 64)).epsilon(0.08));
    CHECK(collider->size.y == doctest::Approx(ink_height(img, 1, 1, 64)).epsilon(0.12));
    CHECK(collider->size.x / collider->size.y == doctest::Approx(2.0).epsilon(0.02));
    CHECK(collider->offset.x == 0.0f);
    CHECK(collider->offset.y == 0.0f);
    // The pivot is the middle of the footprint: the middle of the cell from above.
    CHECK(sprite->pivot.x == doctest::Approx(0.5).epsilon(0.1));
    CHECK(sprite->pivot.y == doctest::Approx(0.5).epsilon(0.1));
    CHECK(shadow->shape == ShadowCaster2DShape::Polygon);
    CHECK(shadow->points.size() >= 6);
    CHECK(shadow->points.size() % 2 == 0);
    CHECK(shadow->points.size() <= 40);  // up to 20 points
    for (std::size_t i = 0; i < shadow->points.size(); ++i) CHECK(std::abs(shadow->points[i]) <= 33.0f);

    // The prefab is part of the recipe: regenerating the sheet writes it again.
    const Json recipe = p.manifest()["assets"]["assets/sprites/slab.png"]["provenance"]["recipe"];
    CHECK(recipe["args"]["prefab"]["kind"] == "topdown");
    CHECK(recipe["args"]["prefab"]["out"] == "assets/sprites/slab.prefab.json");
    stdfs::remove(p.file("assets/sprites/slab.prefab.json"));
    CommandResult again = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/slab.png"}});
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(stdfs::exists(p.file("assets/sprites/slab.prefab.json")));

    // A round footprint: a circle with `auto`, as wide as the drum from above.
    Json round = args;
    round["model"] = "assets/models/drum.model.json";
    round["out"] = "assets/sprites/drum.png";
    CommandResult d = p.reg.call("assets.bake_directions", round);
    REQUIRE_MESSAGE(d.ok, d.error.dump());
    LoadedPrefab drum;
    load_prefab(drum, p, "assets/sprites/drum.prefab.json");
    const Collider2D* circle = drum.world.get<Collider2D>(drum.root);
    REQUIRE(circle);
    CHECK(circle->shape == ColliderShape::Circle);
    const Image drumImg = read_png(p.file("assets/sprites/drum.png"));
    CHECK(circle->radius * 2 == doctest::Approx(ink_width(drumImg, 1, 1, 64)).epsilon(0.1));

    // `collider` picks the shape, "none" leaves it out.
    Json forced = args;
    forced["out"] = "assets/sprites/slab_none.png";
    forced["prefab"] = Json{{"collider", "none"}, {"out", "prefabs/slab.prefab.json"}};
    CommandResult n = p.reg.call("assets.bake_directions", forced);
    REQUIRE_MESSAGE(n.ok, n.error.dump());
    LoadedPrefab none;
    load_prefab(none, p, "prefabs/slab.prefab.json");
    CHECK(none.world.get<Collider2D>(none.root) == nullptr);
    CHECK(none.world.get<ShadowCaster2D>(none.root) != nullptr);
}

TEST_CASE("assets.bake_directions: isometric prefab: the depth is foreshortened by sin(angle); a side prefab stands on "
          "the pivot") {
    DirProject p;
    p.put("assets/models/slab.model.json", kSlab);
    Json iso = Json{{"model", "assets/models/slab.model.json"},
                    {"out", "assets/sprites/iso.png"},
                    {"directions", 1},
                    {"size", 64},
                    {"angle", 30},
                    {"prefab", true}};
    CommandResult r = p.reg.call("assets.bake_directions", iso);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    LoadedPrefab lp;
    load_prefab(lp, p, "assets/sprites/iso.prefab.json");
    const Collider2D* box = lp.world.get<Collider2D>(lp.root);
    REQUIRE(box);
    CHECK(box->shape == ColliderShape::Box);
    // The slab is 2 wide and 1 deep: the ground rectangle is seen 2 : 1 * sin(30) = 4 : 1.
    CHECK(box->size.x / box->size.y == doctest::Approx(4.0).epsilon(0.02));
    CHECK(box->size.x > 30);

    // The same slab from the side: the collider is its body, standing on the pivot, which is the bottom of the ink.
    Json side = iso;
    side["out"] = "assets/sprites/side.png";
    side["angle"] = 0;
    CommandResult s = p.reg.call("assets.bake_directions", side);
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    LoadedPrefab sp;
    load_prefab(sp, p, "assets/sprites/side.prefab.json");
    const Collider2D* body = sp.world.get<Collider2D>(sp.root);
    const Sprite* sprite = sp.world.get<Sprite>(sp.root);
    REQUIRE(body);
    REQUIRE(sprite);
    CHECK(body->size.x / body->size.y == doctest::Approx(2.0).epsilon(0.02));
    CHECK(body->offset.y == doctest::Approx(body->size.y / 2).epsilon(0.01));
    const Image img = read_png(p.file("assets/sprites/side.png"));
    int bottom = -1;
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            if (get(img, 1 + x, 1 + y).a > 8) bottom = y;
    REQUIRE(bottom >= 0);
    CHECK(std::abs((1.0 - sprite->pivot.y) * 64 - (bottom + 1)) <= 2.0);
}

TEST_CASE("assets.bake_directions: a kit of variants writes a prefab each, regenerate writes it again, overwrite "
          "replaces both") {
    DirProject p;
    Json args = Json{{"model", "assets/models/man.model.json"},
                     {"out", "assets/sprites/kit.png"},
                     {"directions", 2},
                     {"size", 32},
                     {"prefab", true},
                     {"variants", Json::array({Json{{"name", "short"}, {"knobs", Json{{"height", 0.6}}}},
                                               Json{{"name", "tall"}, {"knobs", Json{{"height", 2.4}}}}})}};
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["sheets"][0]["prefab"] == "assets/sprites/kit_short.prefab.json");
    CHECK(r.result["sheets"][1]["prefab"] == "assets/sprites/kit_tall.prefab.json");
    LoadedPrefab tall;
    load_prefab(tall, p, "assets/sprites/kit_tall.prefab.json");
    const Sprite* sprite = tall.world.get<Sprite>(tall.root);
    REQUIRE(sprite);
    CHECK(sprite->texture == "assets/sprites/kit_tall.png");  // each prefab points at its own sheet
    const std::string shortFirst = read_all(p.file("assets/sprites/kit_short.prefab.json"));

    // The prefab is part of the recipe of the sheet it belongs to: regenerate writes that one alone.
    stdfs::remove(p.file("assets/sprites/kit_short.prefab.json"));
    stdfs::remove(p.file("assets/sprites/kit_tall.prefab.json"));
    CommandResult again = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/kit_tall.png"}});
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(stdfs::exists(p.file("assets/sprites/kit_tall.prefab.json")));
    CHECK_FALSE(stdfs::exists(p.file("assets/sprites/kit_short.prefab.json")));

    // overwrite: true replaces the sheet and the prefab, and what was changed in the prefab by hand with it.
    p.put("assets/sprites/kit_short.prefab.json", "{}");
    p.put("assets/sprites/kit_tall.prefab.json", "{}");
    CommandResult refused = p.reg.call("assets.bake_directions", args);
    REQUIRE_FALSE(refused.ok);
    CHECK(message(refused).find("overwrite") != std::string::npos);
    CHECK(read_all(p.file("assets/sprites/kit_tall.prefab.json")) == "{}");
    args["overwrite"] = true;
    CommandResult over = p.reg.call("assets.bake_directions", args);
    REQUIRE_MESSAGE(over.ok, over.error.dump());
    CHECK(read_all(p.file("assets/sprites/kit_short.prefab.json")) == shortFirst);
    CHECK(read_all(p.file("assets/sprites/kit_tall.prefab.json")) != "{}");
}

TEST_CASE("assets.bake_directions: a capsule wider than deep and a circle in an isometric picture are warned about") {
    DirProject p;
    p.put("assets/models/slab.model.json", kSlab);
    p.put("assets/models/drum.model.json", kDrum);
    Json slab = Json{{"model", "assets/models/slab.model.json"},
                     {"out", "assets/sprites/slab.png"},
                     {"directions", 1},
                     {"size", 64},
                     {"angle", 90},
                     {"prefab", Json{{"collider", "capsule"}}}};
    CommandResult r = p.reg.call("assets.bake_directions", slab);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(has_warning(r.result, "capsule stands upright"));

    // A drum from an isometric camera: `auto` does not pick a circle (the ground is an ellipse on screen), an explicit circle warns.
    Json drum = Json{{"model", "assets/models/drum.model.json"},
                     {"out", "assets/sprites/drum.png"},
                     {"directions", 1},
                     {"size", 64},
                     {"angle", 30},
                     {"prefab", true}};
    CommandResult a = p.reg.call("assets.bake_directions", drum);
    REQUIRE_MESSAGE(a.ok, a.error.dump());
    CHECK_FALSE(has_warning(a.result, "circle collider"));
    LoadedPrefab autoPrefab;
    load_prefab(autoPrefab, p, "assets/sprites/drum.prefab.json");
    const Collider2D* box = autoPrefab.world.get<Collider2D>(autoPrefab.root);
    REQUIRE(box);
    CHECK(box->shape == ColliderShape::Box);
    drum["overwrite"] = true;
    drum["prefab"] = Json{{"collider", "circle"}};
    CommandResult c = p.reg.call("assets.bake_directions", drum);
    REQUIRE_MESSAGE(c.ok, c.error.dump());
    CHECK(has_warning(c.result, "circle collider"));
}

// ---- the sheets carry their recipe (assets.inspect reads it, assets.regenerate runs it when assets.json has none) ----

static std::string chunk_text(const std::string& bytes) {
    return png_text_get(
               std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()),
               "factoria.recipe")
        .value_or("<none>");
}

TEST_CASE("assets.bake_directions: the files a recipe of it would write are the sheets and the prefabs, with the "
          "maker's defaults") {
    using assets_detail::directions_files_written;
    auto paths = [](const Json& args) {
        std::vector<std::string> out;
        for (const auto& [pointer, path] : directions_files_written(args)) out.push_back(pointer + "=" + path);
        return out;
    };
    const Json one = Json{{"model", "assets/models/man.model.json"}, {"out", "assets/sprites/man.png"}, {"size", 32}};
    CHECK(paths(one) == std::vector<std::string>{"/out=assets/sprites/man.png"});
    Json withPrefab = one;
    withPrefab["prefab"] = true;
    CHECK(paths(withPrefab) ==
          std::vector<std::string>{"/out=assets/sprites/man.png", "/prefab=assets/sprites/man.prefab.json"});
    withPrefab["prefab"] = Json{{"out", "assets/prefabs/hero.prefab.json"}};
    CHECK(paths(withPrefab) ==
          std::vector<std::string>{"/out=assets/sprites/man.png", "/prefab=assets/prefabs/hero.prefab.json"});
    Json variants = one;
    variants["variants"] = Json::array({Json{{"name", "short"}}, Json{{"name", "tall"}}});
    variants["prefab"] = true;
    CHECK(paths(variants) == std::vector<std::string>{"/variants/0=assets/sprites/man_short.png",
                                                      "/prefab=assets/sprites/man_short.prefab.json",
                                                      "/variants/1=assets/sprites/man_tall.png",
                                                      "/prefab=assets/sprites/man_tall.prefab.json"});
    // an argument that is not valid is the same teaching error the command gives
    CHECK_THROWS_AS(directions_files_written(Json::array()), CommandError);
    CHECK_THROWS_AS(directions_files_written(Json{{"model", "assets/models/man.model.json"}, {"size", 32}}),
                    CommandError);
}

TEST_CASE("assets.regenerate: a recipe of assets.bake_directions taken from a picture may not write a prefab that "
          "exists (no GPU needed)") {
    DirProject p;
    p.put("assets/victim.prefab.json", "{\"mine\":true}");
    const Json recipe = Json{
        {"command", "assets.bake_directions"},
        {"args", Json{{"model", "assets/models/man.model.json"},
                      {"out", "assets/sprites/m.png"},
                      {"size", 32},
                      {"prefab", Json{{"kind", "side"}, {"collider", "box"}, {"out", "assets/victim.prefab.json"}}}}},
        {"inputs", Json::array()}};
    std::vector<std::uint8_t> bytes = encode_png(make_image(8, 8, {7, 7, 7, 255}));
    REQUIRE(png_text_set(bytes, "factoria.recipe", recipe.dump()).ok());
    write_all(p.file("assets/sprites/m.png"), std::string(bytes.begin(), bytes.end()));
    const CommandResult r = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/m.png"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "unsafe_recipe");
    CHECK(message(r).find("/args/prefab") != std::string::npos);
    CHECK(read_all(p.file("assets/victim.prefab.json")) == "{\"mine\":true}");
}

TEST_CASE("assets.bake_directions: every sheet carries the recipe assets.json records, and one is made again from the "
          "picture alone") {
    DirProject p;
    Json args = Json{{"model", "assets/models/man.model.json"},
                     {"out", "assets/sprites/kit.png"},
                     {"directions", 2},
                     {"size", 32},
                     {"variants", Json::array({Json{{"name", "short"}, {"knobs", Json{{"height", 0.6}}}},
                                               Json{{"name", "tall"}, {"knobs", Json{{"height", 2.4}}}}})}};
    CommandResult r = p.reg.call("assets.bake_directions", args);
    if (no_gpu(r)) return;
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json manifest = p.manifest();
    for (const char* sheet : {"assets/sprites/kit_short.png", "assets/sprites/kit_tall.png"}) {
        const std::string bytes = read_all(p.file(sheet));
        const auto chunk = png_text_get(
            std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()),
            "factoria.recipe");
        REQUIRE_MESSAGE(chunk.has_value(), sheet);
        CHECK_MESSAGE(parse_json(*chunk, "chunk").value() == manifest["assets"][sheet]["provenance"]["recipe"], sheet);
        CHECK(decode_image(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size()).ok());
        CommandResult seen = p.reg.call("assets.inspect", Json{{"path", sheet}});
        REQUIRE_MESSAGE(seen.ok, seen.error.dump());
        CHECK(seen.result["recipeSource"] == "png");
        CHECK(seen.result["matchesAssetsJson"] == true);
    }
    // assets.json forgets the sheet: the recipe inside the picture makes it again (the bytes are the ones it had)
    const std::string tall = read_all(p.file("assets/sprites/kit_tall.png"));
    write_all(p.file("assets.json"), Json{{"format", "factoria.assets/1"}, {"assets", Json::object()}}.dump(2));
    write_all(p.file("assets/sprites/kit_tall.png"), "spoiled");
    CommandResult again = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/kit_tall.png"}});
    // `spoiled` is not a PNG, so there is no recipe to run: say so rather than guess
    REQUIRE_FALSE(again.ok);
    write_all(p.file("assets/sprites/kit_tall.png"), tall);
    again = p.reg.call("assets.regenerate", Json{{"path", "assets/sprites/kit_tall.png"}});
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    const std::string remade = read_all(p.file("assets/sprites/kit_tall.png"));
    // the same recipe and the same pixels (the maker writes the license of its recipe at another place of the arguments)
    CHECK(nlohmann::json::parse(chunk_text(remade)) == nlohmann::json::parse(chunk_text(tall)));
    const auto pixels = [](const std::string& bytes) {
        return decode_image(reinterpret_cast<const std::uint8_t*>(bytes.data()), bytes.size());
    };
    REQUIRE(pixels(remade).ok());
    REQUIRE(pixels(tall).ok());
    CHECK(pixels(remade)->rgba == pixels(tall)->rgba);
}
