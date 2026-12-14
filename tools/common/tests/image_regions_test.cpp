// find_diff_regions (fa/tooling/image_regions.h) and game.screenshot_diff.
#include <doctest.h>

#include <filesystem>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/screenshot_files.h"
#include "fa/tooling/image_regions.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;

namespace {

Image grey(int w, int h, std::uint8_t v = 100) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * h * 4, v);
    for (std::size_t i = 3; i < img.rgba.size(); i += 4) img.rgba[i] = 255;
    return img;
}

void paint(Image& img, int x, int y, int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b) {
    for (int j = y; j < y + h; ++j)
        for (int i = x; i < x + w; ++i) {
            std::uint8_t* p = &img.rgba[(std::size_t(j) * img.width + i) * 4];
            p[0] = r;
            p[1] = g;
            p[2] = b;
        }
}

}  // namespace

TEST_CASE("image regions: two changed rectangles are two regions with their boxes, largest first") {
    Image a = grey(200, 120), b = a;
    paint(b, 10, 20, 30, 20, 255, 0, 0);   // 600 px
    paint(b, 150, 80, 10, 10, 0, 255, 0);  // 100 px
    auto r = find_diff_regions(a, b);
    REQUIRE(r.ok());
    CHECK_FALSE(r->identical());
    CHECK(r->diffPixels == 700);
    REQUIRE(r->regions.size() == 2);
    CHECK(r->regions[0].x == 10);
    CHECK(r->regions[0].y == 20);
    CHECK(r->regions[0].w == 30);
    CHECK(r->regions[0].h == 20);
    CHECK(r->regions[0].area == 600);
    CHECK(r->regions[0].before[0] == 100);
    CHECK(r->regions[0].after[0] == 255);
    CHECK(r->regions[0].after[1] == 0);
    CHECK(r->regions[0].maxDiff == doctest::Approx(155.0 / 255.0).epsilon(0.001));
    CHECK(r->regions[1].x == 150);
    CHECK(r->regions[1].w == 10);
    CHECK(r->regions[1].area == 100);
}

TEST_CASE("image regions: noise under minArea is dropped, and a faint change under the threshold is ignored") {
    Image a = grey(100, 100), b = a;
    paint(b, 50, 50, 20, 20, 255, 255, 255);
    paint(b, 5, 5, 2, 2, 255, 255, 255);   // 4 px of noise
    paint(b, 80, 5, 3, 3, 110, 110, 110);  // 10 of 255 is under the default threshold of 24
    auto r = find_diff_regions(a, b);
    REQUIRE(r.ok());
    REQUIRE(r->regions.size() == 1);
    CHECK(r->regions[0].area == 400);
    CHECK(r->noiseRegions == 1);
    CHECK(r->diffPixels == 404);
    ImageRegionOptions all;
    all.minArea = 1;
    auto loose = find_diff_regions(a, b, all);
    REQUIRE(loose.ok());
    CHECK(loose->regions.size() == 2);
}

TEST_CASE("image regions: boxes that are close merge, boxes far apart do not") {
    Image a = grey(300, 100), b = a;
    paint(b, 10, 10, 20, 20, 255, 0, 0);
    paint(b, 34, 10, 20, 20, 255, 0, 0);   // 4 px from the first: merged
    paint(b, 250, 10, 20, 20, 255, 0, 0);  // far away
    auto r = find_diff_regions(a, b);
    REQUIRE(r.ok());
    REQUIRE(r->regions.size() == 2);
    CHECK(r->regions[0].x == 10);
    CHECK(r->regions[0].w == 44);
    CHECK(r->regions[0].area == 800);
    CHECK(r->regions[1].x == 250);
}

TEST_CASE("image regions: identical pictures have no regions; a size mismatch teaches; options are checked") {
    Image a = grey(40, 40);
    auto same = find_diff_regions(a, a);
    REQUIRE(same.ok());
    CHECK(same->identical());
    CHECK(same->regions.empty());
    CHECK(same->percent == 0);
    auto bad = find_diff_regions(a, grey(40, 50));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("40x40") != std::string::npos);
    CHECK(bad.error().message.find("40x50") != std::string::npos);
    CHECK(bad.error().hint.find("same size") != std::string::npos);
    ImageRegionOptions o;
    o.maxRegions = 0;
    CHECK_FALSE(find_diff_regions(a, a, o).ok());
}

TEST_CASE("image regions: the same pictures give the same regions, and maxRegions caps the list") {
    Image a = grey(400, 100), b = a;
    for (int i = 0; i < 8; ++i) paint(b, 10 + i * 45, 40, 5 + i, 5 + i, 255, 255, 0);
    auto first = find_diff_regions(a, b);
    auto second = find_diff_regions(a, b);
    REQUIRE(first.ok());
    REQUIRE(second.ok());
    REQUIRE(first->regions.size() == second->regions.size());
    for (std::size_t i = 0; i < first->regions.size(); ++i) {
        CHECK(first->regions[i].x == second->regions[i].x);
        CHECK(first->regions[i].area == second->regions[i].area);
    }
    CHECK(first->regionCount == 8);
    CHECK(first->regions[0].area == 144);  // the biggest first
    ImageRegionOptions o;
    o.maxRegions = 3;
    auto capped = find_diff_regions(a, b, o);
    REQUIRE(capped.ok());
    CHECK(capped->regions.size() == 3);
    CHECK(capped->regionCount == 8);
}

TEST_CASE("game.screenshot_diff: regions in the result and a picture written") {
    TempDir dir;
    REQUIRE(
        fs::write_text(
            (dir.path / "factoria.json").generic_string(),
            R"({"format":"factoria.project/1","name":"R","id":"com.example.r","mainScene":"scenes/main.scene.json"})")
            .ok());
    Image a = grey(160, 90), b = a;
    paint(b, 20, 30, 40, 20, 255, 0, 0);
    REQUIRE(save_png(a, (dir.path / ".factoria/screenshots/before.png").generic_string()).ok());
    REQUIRE(save_png(b, (dir.path / ".factoria/screenshots/after.png").generic_string()).ok());
    CommandRegistry reg;
    register_tooling_commands(reg, dir.str());

    const CommandResult r = reg.call("game.screenshot_diff", Json::object({{"a", ".factoria/screenshots/before.png"},
                                                                           {"b", ".factoria/screenshots/after.png"},
                                                                           {"path", "shots/diff.png"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK_FALSE(r.result["identical"].get<bool>());
    REQUIRE(r.result["regions"].size() == 1);
    CHECK(r.result["regions"][0]["box"] == Json::array({20, 30, 40, 20}));
    CHECK(r.result["regions"][0]["area"] == 800);
    CHECK(r.result["diffPixels"] == 800);
    CHECK(std::filesystem::exists(dir.path / "shots/diff.png"));
    auto sheet = load_image((dir.path / "shots/diff.png").generic_string());
    REQUIRE(sheet.ok());
    CHECK(sheet->width >= 160);
    CHECK(r.result["$image"]["mimeType"] == "image/png");

    // Without a path: a temporary picture under .factoria/screenshots/; absolute paths inside the project work.
    const CommandResult t = reg.call(
        "game.screenshot_diff", Json::object({{"a", (dir.path / ".factoria/screenshots/before.png").generic_string()},
                                              {"b", ".factoria/screenshots/after.png"}}));
    REQUIRE_MESSAGE(t.ok, t.error.dump());
    CHECK(t.result["$image"]["temporary"] == true);
    CHECK(std::filesystem::exists(fs::path_from_utf8(t.result["$image"]["path"].get<std::string>())));

    const CommandResult same =
        reg.call("game.screenshot_diff",
                 Json::object({{"a", ".factoria/screenshots/before.png"}, {"b", ".factoria/screenshots/before.png"}}));
    REQUIRE(same.ok);
    CHECK(same.result["identical"].get<bool>());
    CHECK_FALSE(same.result.contains("$image"));

    REQUIRE(save_png(grey(10, 10), (dir.path / "small.png").generic_string()).ok());
    const CommandResult bad =
        reg.call("game.screenshot_diff", Json::object({{"a", "small.png"}, {"b", ".factoria/screenshots/after.png"}}));
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.dump().find("10x10") != std::string::npos);
    CHECK_FALSE(reg.call("game.screenshot_diff", Json::object({{"a", "missing.png"}, {"b", "small.png"}})).ok);
}

TEST_CASE("image regions: a chain of close boxes merges into one, and only the 512 largest groups are kept") {
    Image a = grey(400, 60), b = a;
    for (int i = 0; i < 6; ++i) paint(b, 10 + i * 25, 20, 20, 20, 255, 0, 0);  // each 5 px from the next: a chain
    auto chain = find_diff_regions(a, b);
    REQUIRE(chain.ok());
    REQUIRE(chain->regions.size() == 1);
    CHECK(chain->regions[0].x == 10);
    CHECK(chain->regions[0].w == 145);
    CHECK(chain->regions[0].area == 2400);

    // 30 x 30 specks of 4x4 pixels, 40 px apart: more than 512 groups, none merged (gap 4, merge distance 24)
    Image c = grey(1200, 1200), d = c;
    for (int j = 0; j < 30; ++j)
        for (int i = 0; i < 30; ++i) paint(d, 10 + i * 40, 10 + j * 40, 4, 4, 255, 255, 255);
    ImageRegionOptions o;
    o.minArea = 1;
    auto many = find_diff_regions(c, d, o);
    REQUIRE(many.ok());
    CHECK(many->regionCount == 512);
    CHECK(many->droppedRegions == 900 - 512);
    CHECK(many->noiseRegions == 0);
}

TEST_CASE("image regions: threshold and minArea are checked") {
    Image a = grey(20, 20);
    ImageRegionOptions o;
    o.threshold = 255;
    CHECK_FALSE(find_diff_regions(a, a, o).ok());
    o = {};
    o.minArea = 0;
    CHECK_FALSE(find_diff_regions(a, a, o).ok());
}

namespace {
struct DiffProject {
    TempDir dir;
    CommandRegistry reg;
    DiffProject() {
        REQUIRE(
            fs::write_text(
                (dir.path / "factoria.json").generic_string(),
                R"({"format":"factoria.project/1","name":"R","id":"com.example.r","mainScene":"scenes/main.scene.json"})")
                .ok());
        Image a = grey(80, 60), b = a;
        paint(b, 10, 10, 20, 20, 255, 0, 0);
        REQUIRE(save_png(a, (dir.path / ".factoria/screenshots/before.png").generic_string()).ok());
        REQUIRE(save_png(b, (dir.path / ".factoria/screenshots/after.png").generic_string()).ok());
        REQUIRE(fs::write_text((dir.path / "scripts/main.js").generic_string(), "// keep me").ok());
        register_tooling_commands(reg, dir.str());
    }
    CommandResult diff(Json extra) {
        Json args = Json::object({{"a", ".factoria/screenshots/before.png"}, {"b", ".factoria/screenshots/after.png"}});
        for (auto it = extra.begin(); it != extra.end(); ++it) args[it.key()] = it.value();
        return reg.call("game.screenshot_diff", args);
    }
};
}  // namespace

TEST_CASE("game.screenshot_diff: the arguments are checked and the pictures must be inside the project") {
    DiffProject p;
    auto code = [](const CommandResult& r) { return r.ok ? std::string() : r.error.value("code", std::string()); };
    CHECK(code(p.diff(Json::object({{"threshold", 300}}))) == "invalid_arguments");
    CHECK(code(p.diff(Json::object({{"minArea", 0}}))) == "invalid_arguments");
    CHECK(code(p.diff(Json::object({{"maxRegions", 99}}))) == "invalid_arguments");
    CHECK(code(p.reg.call("game.screenshot_diff", Json::object({{"a", "../outside.png"}, {"b", "x.png"}}))) ==
          "invalid_argument");
    const std::string outside = (std::filesystem::temp_directory_path() / "fa_outside_shot.png").generic_string();
    const CommandResult abs = p.reg.call("game.screenshot_diff", Json::object({{"a", outside}, {"b", "x.png"}}));
    REQUIRE_FALSE(abs.ok);
    CHECK(abs.error.dump().find("outside the project") != std::string::npos);
    // `a` is not a PNG
    const CommandResult notPng = p.reg.call(
        "game.screenshot_diff", Json::object({{"a", "scripts/main.js"}, {"b", ".factoria/screenshots/after.png"}}));
    CHECK_FALSE(notPng.ok);
    CHECK(code(p.reg.call("game.screenshot_diff", Json::object({{"a", "keep:Bad Name"}, {"b", "keep:x"}}))) ==
          "invalid_argument");
    CHECK(code(p.reg.call("game.screenshot_diff", Json::object({{"a", "keep:nothere"}, {"b", "keep:x"}}))) ==
          "not_found");
}

TEST_CASE("game.screenshot_diff: `path` must be a new .png, never an input, unless overwrite") {
    DiffProject p;
    auto code = [](const CommandResult& r) { return r.ok ? std::string() : r.error.value("code", std::string()); };
    CHECK(code(p.diff(Json::object({{"path", "scripts/main.js"}}))) == "invalid_argument");
    CHECK(code(p.diff(Json::object({{"path", "scripts/main.js"}, {"overwrite", true}}))) == "invalid_argument");
    CHECK(fs::read_text((p.dir.path / "scripts/main.js").generic_string()).value() == "// keep me");
    CHECK(code(p.diff(Json::object({{"path", ".factoria/screenshots/before.png"}, {"overwrite", true}}))) ==
          "managed_path_denied");  // the tools' folder
    REQUIRE(save_png(grey(80, 60), (p.dir.path / "docs/in.png").generic_string()).ok());
    CHECK(code(p.reg.call("game.screenshot_diff", Json::object({{"a", "docs/in.png"},
                                                                {"b", ".factoria/screenshots/after.png"},
                                                                {"path", "docs/in.png"},
                                                                {"overwrite", true}}))) ==
          "invalid_argument");  // an input
    REQUIRE(p.diff(Json::object({{"path", "docs/diff.png"}})).ok);
    CHECK(code(p.diff(Json::object({{"path", "docs/diff.png"}}))) == "exists");
    CHECK(p.diff(Json::object({{"path", "docs/diff.png"}, {"overwrite", true}})).ok);
}

TEST_CASE(
    "game.screenshot_diff: kept pictures by name, and a caller without writeProject may diff but not pass `path`") {
    DiffProject p;
    // what game.screenshot {keep} leaves
    REQUIRE(save_png(grey(80, 60), (p.dir.path / kept_screenshot_path("one")).generic_string()).ok());
    Image changed = grey(80, 60);
    paint(changed, 0, 0, 30, 30, 0, 0, 255);
    REQUIRE(save_png(changed, (p.dir.path / kept_screenshot_path("two")).generic_string()).ok());
    CommandCallerScope caller(CommandCaller::Agent);
    CommandCapabilityScope caps(CapabilitySet{Capability::Read, Capability::State});
    const CommandResult ok = p.reg.call("game.screenshot_diff", Json::object({{"a", "keep:one"}, {"b", "keep:two"}}));
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    CHECK(ok.result["regions"].size() == 1);
    CHECK(ok.result["$image"]["temporary"] == true);
    const CommandResult denied = p.reg.call(
        "game.screenshot_diff", Json::object({{"a", "keep:one"}, {"b", "keep:two"}, {"path", "docs/d.png"}}));
    REQUIRE_FALSE(denied.ok);
    CHECK(denied.error["code"] == "capability_denied");
    CHECK_FALSE(std::filesystem::exists(p.dir.path / "docs/d.png"));
}
