// style.reference_brief: the contact sheet, palette and cut rhythm of a style reference (a video or a picture), the reuse rule
// and the errors.
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/tooling/style_guide.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

void write_manifest(const AssetsProject& p, const Json& references) {
    Json m = Json::object({{"format", "factoria.assets/1"}, {"style", Json::object({{"references", references}})}});
    write_all(p.file("assets.json"), m.dump());
}

// engine/core/tests/data/colors.mpg: 1.2 s, red then green then blue: two hard cuts.
void put_video(const AssetsProject& p) { write_all(p.file("assets/style/colors.mpg"), read_all(FA_VIDEO_FIXTURE)); }

}  // namespace

TEST_CASE("style.reference_brief: a video gets a sheet, a palette and two cuts") {
    AssetsProject p;
    put_video(p);
    write_manifest(p, Json::array({Json::object({{"path", "assets/style/colors.mpg"},
                                                 {"authority", Json::array({"motion", "palette"})},
                                                 {"note", "fast cuts"}})}));
    const Json r = p.ok("style.reference_brief", {{"path", "assets/style/colors.mpg"}, {"frames", 6}});
    REQUIRE(r["briefs"].size() == 1);
    const Json& b = r["briefs"][0];
    CHECK(r["complete"] == true);
    CHECK(b["reused"] == false);
    const std::string dir = reference_brief_dir("assets/style/colors.mpg");
    CHECK(b["dir"] == dir);
    CHECK(dir.rfind(".factoria/references/colors-", 0) == 0);
    CHECK(dir.size() == std::string(".factoria/references/colors-").size() + 8);
    CHECK(p.exists(dir + "/sheet.png"));
    CHECK(p.exists(dir + "/brief.json"));
    CHECK(b["frames"].size() == 6);
    CHECK(b["cuts"]["count"] == 2);
    CHECK(b["cuts"]["measured"] == true);
    CHECK(b["cuts"]["medianShotSeconds"].get<double>() == doctest::Approx(0.4).epsilon(0.2));
    CHECK(b["cuts"]["perMinute"].get<double>() == doctest::Approx(100.0).epsilon(0.1));
    CHECK(b["palette"].size() >= 3);  // red, green and blue are each far from the others
    const std::string summary = b["summary"].get<std::string>();
    CHECK(summary.find("motion, palette") != std::string::npos);
    CHECK(summary.find("fast cuts") != std::string::npos);
    CHECK(summary.find("2 cuts") != std::string::npos);
    CHECK(summary.find('#') != std::string::npos);
    const Json onDisk = parse_json(read_all(p.file(dir + "/brief.json")), "brief.json").value();
    CHECK(onDisk["summary"] == b["summary"]);
    CHECK(onDisk["path"] == "assets/style/colors.mpg");
}

TEST_CASE("style.reference_brief: a still picture is one frame with no cuts, and an up to date brief is reused") {
    AssetsProject p;
    write_png(p.file("assets/style/mood.png"), make_image(16, 16, {200, 60, 40, 255}));
    write_manifest(p, Json::array({"assets/style/mood.png"}));
    Json r = p.ok("style.reference_brief", {});
    REQUIRE(r["briefs"].size() == 1);
    const Json first = r["briefs"][0];
    CHECK(first["frames"].size() == 1);
    CHECK(first["cuts"]["count"] == 0);
    CHECK(first["cuts"]["measured"] == false);
    CHECK(first["summary"].get<std::string>().find("still picture") != std::string::npos);
    CHECK(first["reused"] == false);

    r = p.ok("style.reference_brief", {{"path", "assets/style/mood.png"}});
    CHECK(r["briefs"][0]["reused"] == true);
    CHECK(r["briefs"][0]["summary"] == first["summary"]);
    // overwrite measures again; a changed file or a changed authority makes a new brief too
    CHECK(p.ok("style.reference_brief", {{"overwrite", true}})["briefs"][0]["reused"] == false);
    write_png(p.file("assets/style/mood.png"), make_image(20, 16, {20, 60, 200, 255}));
    CHECK(p.ok("style.reference_brief", {})["briefs"][0]["reused"] == false);
    CHECK(p.ok("style.reference_brief", {})["briefs"][0]["reused"] == true);
    p.ok("style.add_reference", {{"path", "assets/style/mood.png"}, {"authority", Json::array({"palette"})}});
    r = p.ok("style.reference_brief", {});
    CHECK(r["briefs"][0]["reused"] == false);
    CHECK(r["briefs"][0]["summary"].get<std::string>().find("Authority: palette.") != std::string::npos);
}

TEST_CASE("style.reference_brief: errors say what is wrong and how to fix it") {
    AssetsProject p;
    write_manifest(p, Json::array());
    CommandResult bad = p.call("style.reference_brief", {});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("style.add_reference") != std::string::npos);

    put_video(p);
    write_manifest(p, Json::array({"assets/style/colors.mpg", "assets/style/gone.png"}));
    bad = p.call("style.reference_brief", {{"path", "assets/style/colours.mpg"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/path") != std::string::npos);
    CHECK(bad.error["message"].get<std::string>().find("assets/style/colors.mpg") != std::string::npos);
    bad = p.call("style.reference_brief", {{"path", "assets/style/gone.png"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("does not exist") != std::string::npos);
    bad = p.call("style.reference_brief", {{"frames", 0}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/frames") != std::string::npos);

    // every reference: the one that is missing is skipped and named, the run is not complete
    const Json r = p.ok("style.reference_brief", {{"frames", 3}});
    CHECK(r["briefs"].size() == 1);
    REQUIRE(r["skipped"].size() == 1);
    CHECK(r["skipped"][0]["path"] == "assets/style/gone.png");
    CHECK(r["complete"] == false);
}
