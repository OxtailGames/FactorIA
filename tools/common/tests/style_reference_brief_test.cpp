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
    CHECK(summary.find("Authority") == std::string::npos);  // the authority is in brief.json, the prompt prints it
    CHECK(b["authority"] == Json::array({"motion", "palette"}));
    CHECK(summary.find("fast cuts") == std::string::npos);  // the note is not repeated in the summary
    CHECK(summary.find("very fast cutting") != std::string::npos);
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
    CHECK(r["briefs"][0]["authority"] == Json::array({"palette"}));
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

    // a reference that cannot be read is skipped with the reason AND how to fix it
    write_all(p.file("assets/style/broken.mpg"), "not a video");
    write_manifest(p, Json::array({"assets/style/colors.mpg", "assets/style/broken.mpg"}));
    const Json skip = p.ok("style.reference_brief", {{"frames", 3}});
    REQUIRE(skip["skipped"].size() == 1);
    CHECK(skip["skipped"][0]["path"] == "assets/style/broken.mpg");
    CHECK_FALSE(skip["skipped"][0]["reason"].get<std::string>().empty());
    CHECK(skip["skipped"][0]["hint"].is_string());
}

TEST_CASE(
    "style.reference_brief: the summary keeps the numbers, not the note, and the same file gives the same brief") {
    AssetsProject p;
    put_video(p);
    const std::string longNote(2000, 'n');
    write_manifest(
        p, Json::array({Json::object(
               {{"path", "assets/style/colors.mpg"}, {"authority", Json::array({"motion"})}, {"note", longNote}})}));
    const Json first = p.ok("style.reference_brief", {{"overwrite", true}})["briefs"][0];
    const std::string summary = first["summary"].get<std::string>();
    CHECK(summary.size() < 700);
    CHECK(summary.find("Motion rhythm") != std::string::npos);
    CHECK(summary.find("nnnn") == std::string::npos);
    CHECK(first["authority"] == Json::array({"motion"}));
    // measured again, with another frame count in between: the numbers do not depend on the run
    p.ok("style.reference_brief", {{"overwrite", true}, {"frames", 5}});
    const Json second = p.ok("style.reference_brief", {{"overwrite", true}})["briefs"][0];
    CHECK(second["reused"] == false);
    CHECK(second["summary"] == first["summary"]);
    CHECK(second["palette"] == first["palette"]);
    CHECK(second["cuts"] == first["cuts"]);
}

TEST_CASE("reference_brief_dir: a long name is clipped, the hash keeps two of them apart") {
    const std::string longName = "assets/style/" + std::string(200, 'a') + ".png";
    const std::string other = "assets/style/" + std::string(200, 'a') + "b.png";
    const std::string dir = reference_brief_dir(longName);
    // ".factoria/references/" + at most 40 characters + "-" + 8 hex digits
    CHECK(dir.size() <= std::string(".factoria/references/").size() + 40 + 1 + 8);
    CHECK(dir != reference_brief_dir(other));
    CHECK(reference_brief_dir("assets/style/mood.png").find("/mood-") != std::string::npos);
}

TEST_CASE(
    "style references: paths are compared without regard to case only where the file system is not case-sensitive") {
    CHECK(style_reference_key("assets/a.png") == "assets/a.png");
#if defined(_WIN32) || defined(__APPLE__)
    CHECK(style_reference_key("Assets/A.png") == "assets/a.png");
    const StyleParse twice = parse_style(Json::parse(R"({"references":["assets/a.png","Assets/A.png"]})"));
    REQUIRE(twice.problems.size() == 1);
    CHECK(twice.problems[0].pointer == "/style/references/1");
    CHECK(twice.problems[0].message.find("listed twice") != std::string::npos);
#else
    CHECK(style_reference_key("Assets/A.png") == "Assets/A.png");
    const StyleParse two = parse_style(Json::parse(R"({"references":["assets/a.png","Assets/A.png"]})"));
    CHECK(two.problems.empty());  // two files on a case-sensitive file system
    CHECK(two.guide.references.size() == 2);
#endif
    const StyleParse same = parse_style(Json::parse(R"({"references":["assets/a.png","assets/a.png"]})"));
    CHECK(same.problems.size() == 1);
}

TEST_CASE("style.reference_brief: a brief made by an earlier version of the brief format is made again") {
    AssetsProject p;
    write_png(p.file("assets/style/mood.png"), make_image(16, 16, {200, 60, 40, 255}));
    write_manifest(p, Json::array({"assets/style/mood.png"}));
    const Json first = p.ok("style.reference_brief", {})["briefs"][0];
    const std::string briefFile = first["dir"].get<std::string>() + "/brief.json";
    CHECK(p.ok("style.reference_brief", {})["briefs"][0]["reused"] == true);
    // The stamp starts with the format version: an old one ("v1:") is not up to date.
    Json saved = Json::parse(read_all(p.file(briefFile)));
    const std::string stamp = saved["stamp"].get<std::string>();
    REQUIRE(stamp.rfind("v", 0) == 0);
    saved["stamp"] = "v1" + stamp.substr(stamp.find(':'));
    write_all(p.file(briefFile), saved.dump());
    CHECK(p.ok("style.reference_brief", {})["briefs"][0]["reused"] == false);
    CHECK(p.ok("style.reference_brief", {})["briefs"][0]["reused"] == true);
}
