// project.credits, assets.check_licenses and the export's licence check (fa/tooling/credits.h, export.licenseCheck).
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <string>
#include <tuple>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/credits.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kManifest = R"J({
  "format": "factoria.assets/1",
  "assets": {
    "assets/forest.png": {"provenance": {"origin": "imported", "author": "A. Artist", "licenseId": "CC-BY-4.0",
                                          "source": "https://example.com/forest", "date": "2026-10-16"}},
    "assets/trees.png": {"provenance": {"origin": "imported", "author": "A. Artist", "licenseId": "CC-BY-4.0",
                                         "attribution": "Trees by A. Artist (CC-BY-4.0)", "date": "2026-10-16"}},
    "assets/coin.png": {"provenance": {"origin": "generated", "ai": true, "provider": "openai", "model": "gpt-image-1",
                                        "license": "OpenAI terms", "date": "2026-10-16"}},
    "assets/gem.png": {"provenance": {"origin": "generated", "ai": true, "provider": "openai", "model": "gpt-image-1",
                                       "license": "OpenAI terms", "date": "2026-10-16"}},
    "assets/boss.png": {"provenance": {"origin": "imported", "author": "B. Painter", "licenseId": "CC-BY-NC-4.0",
                                        "date": "2026-10-16"}},
    "assets/rock.png": {"provenance": {"origin": "imported", "license": "cc by 4.0", "date": "2026-10-16"}},
    "assets/sky.png": {"provenance": {"origin": "imported", "license": "Bought on a market", "date": "2026-10-16"}},
    "assets/bad.png": {"provenance": {"origin": "imported", "licenseId": "CC-BY-4", "date": "2026-10-16"}},
    "assets/nolic.png": {"provenance": {"origin": "imported", "author": "C", "date": "2026-10-16"}},
    "assets/sa.png": {"provenance": {"origin": "imported", "author": "D", "licenseId": "CC-BY-SA-4.0", "date": "2026-10-16"}},
    "assets/nd.png": {"provenance": {"origin": "imported", "author": "E", "licenseId": "CC-BY-ND-4.0", "date": "2026-10-16"}},
    "assets/anon.png": {"provenance": {"origin": "imported", "licenseId": "CC-BY-4.0", "date": "2026-10-16"}},
    "assets/free.png": {"provenance": {"origin": "imported", "licenseId": "CC0-1.0", "date": "2026-10-16"}},
    "assets/mine.png": {"provenance": {"origin": "original", "license": "Original work of the project", "date": "2026-10-16"}}
  }
})J";

std::vector<std::string> all_files() {
    std::vector<std::string> files;
    for (const char* n : {"forest", "trees", "coin", "gem", "boss", "rock", "sky", "bad", "nolic", "sa", "nd", "anon",
                          "free", "mine", "unrecorded"})
        files.push_back(std::string("assets/") + n + ".png");
    return files;
}

const LicenseFinding* find(const std::vector<LicenseFinding>& list, const std::string& path, const std::string& kind) {
    for (const LicenseFinding& f : list)
        if (f.path == path && f.kind == kind) return &f;
    return nullptr;
}

bool mentions(const std::vector<std::string>& lines, const std::string& text) {
    return std::any_of(lines.begin(), lines.end(),
                       [&](const std::string& l) { return l.find(text) != std::string::npos; });
}

}  // namespace

TEST_CASE("credits: guess_license_id reads free text") {
    CHECK(guess_license_id("CC0") == "CC0-1.0");
    CHECK(guess_license_id("cc by 4.0") == "CC-BY-4.0");
    CHECK(guess_license_id("CC BY-SA 4.0") == "CC-BY-SA-4.0");
    CHECK(guess_license_id("MIT (the FactorIA 2d-platformer template)") == "MIT");
    CHECK(guess_license_id("OFL-1.1") == "OFL-1.1");
    CHECK_FALSE(guess_license_id("Bought on a market").has_value());
    CHECK_FALSE(guess_license_id("").has_value());
}

TEST_CASE("credits: groups by author, AI-made assets apart, engine software included") {
    const Json credits = build_credits(Json::parse(kManifest), all_files());
    CHECK(credits["format"] == "factoria.credits/1");
    const Json& groups = credits["groups"];
    const Json* artist = nullptr;
    const Json* ai = nullptr;
    for (const Json& g : groups) {
        if (g["title"] == "A. Artist") artist = &g;
        if (g["kind"] == "ai") ai = &g;
    }
    REQUIRE(artist);
    CHECK((*artist)["assets"].size() == 2);
    CHECK((*artist)["lines"].size() == 2);
    // The attribution text is used as written; without one a line is built from author, licence and source.
    std::vector<std::string> lines;
    for (const Json& l : (*artist)["lines"]) lines.push_back(l.get<std::string>());
    CHECK(mentions(lines, "Trees by A. Artist (CC-BY-4.0)"));
    CHECK(mentions(lines, "forest.png by A. Artist (CC-BY-4.0), https://example.com/forest"));
    REQUIRE(ai);
    CHECK((*ai)["lines"][0] == "openai (gpt-image-1): 2 assets");
    CHECK(ai->at("assets").size() == 2);
    CHECK(groups.back()["kind"] == "ai");
    // Free CC0 art and the project's own work have nobody to credit.
    CHECK(credits["uncredited"].get<int>() >= 3);
    // The software of the runtime.
    REQUIRE(credits["software"].size() > 3);
    CHECK(credits["software"][0]["name"] == "FactorIA");
    CHECK(credits["noticesFile"] == "FACTORIA_NOTICES.txt");
}

TEST_CASE("licence check: every kind of finding, with pointer and fix") {
    const auto findings = check_asset_licenses(Json::parse(kManifest), all_files(), true);

    const LicenseFinding* nc = find(findings, "assets/boss.png", "forbidsUse");
    REQUIRE(nc);
    CHECK(nc->severity == "error");
    CHECK(nc->pointer == "/assets/assets~1boss.png/provenance/licenseId");
    CHECK(nc->fix["command"] == "assets.set_provenance");
    CHECK(nc->fix["args"]["path"] == "assets/boss.png");
    CHECK(nc->fix["args"]["author"] == "B. Painter");
    CHECK(findings.front().severity == "error");  // errors first

    const LicenseFinding* none = find(findings, "assets/unrecorded.png", "noLicense");
    REQUIRE(none);
    CHECK(none->severity == "warning");
    CHECK(find(findings, "assets/nolic.png", "noLicense"));

    const LicenseFinding* guess = find(findings, "assets/rock.png", "unknownLicense");
    REQUIRE(guess);
    CHECK(guess->message.find("CC-BY-4.0") != std::string::npos);
    CHECK(guess->fix["args"]["licenseId"] == "CC-BY-4.0");
    CHECK(find(findings, "assets/rock.png", "attributionMissing"));  // a guessed licence still counts

    // The id itself written as the text (what the engine's generators record) is not a guess.
    const Json byText = Json::parse(R"({"version": 1, "assets": {
        "assets/beep.wav": {"provenance": {"origin": "generated", "license": "CC0-1.0"}},
        "assets/leaf.png": {"provenance": {"origin": "imported", "license": "CC-BY-4.0", "author": "L."}}}})");
    const auto exact = check_asset_licenses(byText, {"assets/beep.wav", "assets/leaf.png"}, true);
    CHECK_FALSE(find(exact, "assets/beep.wav", "unknownLicense"));
    CHECK_FALSE(find(exact, "assets/leaf.png", "unknownLicense"));

    CHECK(find(findings, "assets/sky.png", "unknownLicense"));
    const LicenseFinding* bad = find(findings, "assets/bad.png", "unknownLicense");
    REQUIRE(bad);
    CHECK(bad->message.find("CC-BY-4.0") != std::string::npos);  // did you mean

    CHECK(find(findings, "assets/anon.png", "attributionMissing"));
    CHECK_FALSE(find(findings, "assets/forest.png", "attributionMissing"));
    CHECK(find(findings, "assets/sa.png", "shareAlike"));
    CHECK(find(findings, "assets/nd.png", "noDerivatives"));

    // Terms of an AI provider or the project's own work are not "unknown".
    for (const char* ok : {"assets/coin.png", "assets/mine.png", "assets/free.png"})
        CHECK_FALSE(find(findings, ok, "unknownLicense"));

    // A free game may ship a non-commercial asset.
    CHECK_FALSE(
        find(check_asset_licenses(Json::parse(kManifest), all_files(), false), "assets/boss.png", "forbidsUse"));
    // A record of a file that does not ship is left out.
    CHECK(check_asset_licenses(Json::parse(kManifest), {"scenes/a.scene.json"}, true).empty());
}

TEST_CASE("credits: commands write data/credits.json and check licences") {
    testing::TempDir tmp;
    const std::string proj = tmp.sub("proj");
    REQUIRE(create_project(proj, "2d-platformer").ok());
    testing::write_all(stdfs::path(proj) / "assets/forest.png", "x");
    testing::write_all(stdfs::path(proj) / "assets/boss.png", "x");
    testing::write_all(stdfs::path(proj) / "assets.json", R"J({"format": "factoria.assets/1", "assets": {
      "assets/forest.png": {"provenance": {"origin": "imported", "author": "A. Artist", "licenseId": "CC-BY-4.0", "date": "2026-10-16"}},
      "assets/boss.png": {"provenance": {"origin": "imported", "author": "B", "licenseId": "CC-BY-NC-4.0", "date": "2026-10-16"}}}})J");
    CommandRegistry registry;
    register_tooling_commands(registry, proj);

    CommandResult read = registry.call("project.credits", Json::object({{"format", "text"}}));
    REQUIRE_MESSAGE(read.ok, read.error.dump());
    CHECK(read.result["text"].get<std::string>().find("A. Artist") != std::string::npos);
    CHECK_FALSE(stdfs::exists(stdfs::path(proj) / "data/credits.json"));

    CommandResult written = registry.call("project.credits", Json::object({{"write", true}}));
    REQUIRE_MESSAGE(written.ok, written.error.dump());
    CHECK(written.result["written"] == "data/credits.json");
    auto file = parse_json(testing::read_all(stdfs::path(proj) / "data/credits.json"), "credits.json");
    REQUIRE(file.ok());
    CHECK((*file)["format"] == "factoria.credits/1");
    CHECK((*file)["groups"].size() == 2);
    CHECK((*file)["software"].size() > 3);

    CommandResult checked = registry.call("assets.check_licenses", Json::object());
    REQUIRE_MESSAGE(checked.ok, checked.error.dump());
    CHECK(checked.result["errors"] == 1);
    CHECK(checked.result["ok"] == false);
    CommandResult free = registry.call("assets.check_licenses", Json::object({{"for", "noncommercial"}}));
    REQUIRE(free.ok);
    CHECK(free.result["errors"] == 0);
    CHECK_FALSE(registry.call("assets.check_licenses", Json::object({{"for", "never"}})).ok);
    CHECK_FALSE(registry.call("project.credits", Json::object({{"format", "xml"}})).ok);
}

namespace {

struct LicenseExport {
    testing::TempDir tmp;
    std::string proj = tmp.sub("proj");
    LicenseExport() {
        REQUIRE(create_project(proj, "2d-platformer").ok());
        testing::write_all(tmp.sub("fake_player/factoria_player"), testing::fake_player_script());
        Image img;
        img.width = img.height = 2;
        img.rgba.assign(16, 255);
        REQUIRE(save_png(img, (stdfs::path(proj) / "assets/potion.png").string()).ok());
    }
    void manifest(const std::string& provenance) {
        testing::write_all(stdfs::path(proj) / "assets.json",
                           R"J({"format": "factoria.assets/1", "assets": {"assets/potion.png": {"provenance": )J" +
                               provenance + "}}}");
    }
    void mode(const std::string& m) {
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["export"]["licenseCheck"] = m;
        testing::write_all(file, j->dump(2));
    }
    Result<ExportReport> run() {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = "linux";
        o.outDir = tmp.sub("out");
        o.playerBinary = tmp.sub("fake_player/factoria_player");
        return export_project(o);
    }
};

const char* kNc = R"J({"origin": "imported", "author": "B", "licenseId": "CC-BY-NC-4.0", "date": "2026-10-16"})J";

}  // namespace

TEST_CASE("export: a non-commercial licence stops the export by default, with the list and the way out") {
    LicenseExport f;
    f.manifest(kNc);
    auto r = f.run();
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("assets/potion.png") != std::string::npos);
    CHECK(r.error().message.find("/assets/assets~1potion.png/provenance/licenseId") != std::string::npos);
    CHECK(r.error().hint.find("licenseCheck") != std::string::npos);
    CHECK(r.error().hint.find("\"warn\"") != std::string::npos);
    CHECK_FALSE(stdfs::exists(f.tmp.sub("out/proj-linux")));
}

TEST_CASE("export: licenseCheck warn reports the error and goes on; off does not check") {
    LicenseExport f;
    f.manifest(kNc);
    f.mode("warn");
    auto warned = f.run();
    REQUIRE_MESSAGE(warned.ok(), (warned.ok() ? "" : warned.error().to_string()));
    CHECK(mentions(warned->warnings, "licence check: assets/potion.png"));

    LicenseExport g;
    g.manifest(kNc);
    g.mode("off");
    auto off = g.run();
    REQUIRE_MESSAGE(off.ok(), (off.ok() ? "" : off.error().to_string()));
    CHECK_FALSE(mentions(off->warnings, "licence check"));
}

TEST_CASE("export: missing or unclear licences are warnings, so an old project still exports") {
    LicenseExport f;  // no assets.json at all: not checked, and no warning
    auto none = f.run();
    REQUIRE_MESSAGE(none.ok(), (none.ok() ? "" : none.error().to_string()));
    CHECK_FALSE(mentions(none->warnings, "licence check"));

    LicenseExport h;  // a record without a licence
    h.manifest(R"J({"origin": "imported", "author": "A", "date": "2026-10-16"})J");
    auto bare = h.run();
    REQUIRE_MESSAGE(bare.ok(), (bare.ok() ? "" : bare.error().to_string()));
    CHECK(mentions(bare->warnings, "licence check (noLicense)"));

    LicenseExport g;
    g.manifest(R"J({"origin": "imported", "license": "CC0", "date": "2026-10-16"})J");
    auto text = g.run();
    REQUIRE_MESSAGE(text.ok(), (text.ok() ? "" : text.error().to_string()));
    CHECK(mentions(text->warnings, "licence check (unknownLicense)"));
}

TEST_CASE(
    "licence check: a non-commercial licence in a form the table does not know is still forbidden for a sold game") {
    auto manifest = [](const std::string& provenance) {
        return parse_json(R"J({"format":"factoria.assets/1","assets":{"assets/a.png":{"provenance":)J" + provenance +
                              "}}}",
                          "assets.json")
            .value();
    };
    const std::vector<std::string> files = {"assets/a.png"};
    for (const char* p : {R"J({"origin":"imported","author":"A","license":"CC BY-NC 3.0"})J",
                          R"J({"origin":"imported","author":"A","license":"Creative Commons Non-Commercial"})J",
                          R"J({"origin":"imported","author":"A","license":"CC-BY-NC-ND 4.0"})J",
                          R"J({"origin":"imported","author":"A","licenseId":"CC-BY-NC-3.0"})J",
                          R"J({"origin":"generated","license":"Terms: noncommercial use only"})J"}) {
        CAPTURE(p);
        auto findings = check_asset_licenses(manifest(p), files, true);
        const LicenseFinding* f = find(findings, "assets/a.png", "forbidsUse");
        REQUIRE(f != nullptr);
        CHECK(f->severity == "error");
        // the guessed id, when the text is Creative Commons (a plain "noncommercial use only" has no id to guess)
        if (std::string(p).find("Terms:") == std::string::npos) CHECK(f->message.find("CC-BY-NC") != std::string::npos);
        // A free game may ship it.
        CHECK(find(check_asset_licenses(manifest(p), files, false), "assets/a.png", "forbidsUse") == nullptr);
    }
    auto nd = check_asset_licenses(manifest(R"J({"origin":"imported","author":"A","license":"CC BY-NC-ND 4.0"})J"),
                                   files, true);
    CHECK(find(nd, "assets/a.png", "noDerivatives") != nullptr);
    // Words only: "Financial" and "Sand" hold the letters but not the word.
    auto plain = check_asset_licenses(manifest(R"J({"origin":"imported","author":"A","license":"Financial Sand"})J"),
                                      files, true);
    CHECK(find(plain, "assets/a.png", "forbidsUse") == nullptr);
}

TEST_CASE("credits: an assets.json that does not parse is an error, not an empty manifest") {
    testing::TempDir tmp;
    const std::string proj = tmp.sub("proj");
    REQUIRE(create_project(proj, "2d-platformer").ok());
    testing::write_all(stdfs::path(proj) / "assets/forest.png", "x");
    testing::write_all(stdfs::path(proj) / "assets.json",
                       "{\n  \"format\": \"factoria.assets/1\",\n  \"assets\": {,}\n}");
    CommandRegistry registry;
    register_tooling_commands(registry, proj);
    for (const char* cmd : {"project.credits", "assets.check_licenses"}) {
        CAPTURE(cmd);
        CommandResult r = registry.call(cmd, Json::object());
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("assets.json") != std::string::npos);
        CHECK(r.error.dump().find("Fix the JSON") != std::string::npos);
    }
}

TEST_CASE(
    "credits: the commands read the files the export ships (export.exclude and old-export folders are left out)") {
    testing::TempDir tmp;
    const std::string proj = tmp.sub("proj");
    REQUIRE(create_project(proj, "2d-platformer").ok());
    testing::write_all(stdfs::path(proj) / "assets/boss.png", "x");
    testing::write_all(stdfs::path(proj) / "assets/skipped/boss2.png", "x");
    testing::write_all(stdfs::path(proj) / "assets.json", R"J({"format": "factoria.assets/1", "assets": {
      "assets/boss.png": {"provenance": {"origin": "imported", "author": "B", "licenseId": "CC-BY-NC-4.0"}},
      "assets/skipped/boss2.png": {"provenance": {"origin": "imported", "author": "B", "licenseId": "CC-BY-NC-4.0"}}}})J");
    const stdfs::path json = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(json), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["exclude"] = Json::array({"assets/skipped/**"});
    testing::write_all(json, j->dump(2));
    CommandRegistry registry;
    register_tooling_commands(registry, proj);
    CommandResult checked = registry.call("assets.check_licenses", Json::object());
    REQUIRE_MESSAGE(checked.ok, checked.error.dump());
    CHECK(checked.result["errors"] == 1);  // boss.png only: the excluded one never ships
    for (const Json& f : checked.result["findings"]) CHECK(f["path"] != "assets/skipped/boss2.png");
}

TEST_CASE("export: an assets.json that does not parse is reported, not read as empty") {
    LicenseExport f;
    f.manifest(kNc);
    testing::write_all(stdfs::path(f.proj) / "assets.json", "{ \"assets\": {,} }");
    auto r = f.run();
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("assets.json") != std::string::npos);
}

TEST_CASE("export: checkLicenses false (a Play on phone build) skips the licence check; the default stays strict") {
    LicenseExport f;
    f.manifest(kNc);
    ExportOptions o;
    o.projectDir = f.proj;
    o.platform = "linux";
    o.outDir = f.tmp.sub("out");
    o.playerBinary = f.tmp.sub("fake_player/factoria_player");
    o.checkLicenses = false;
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(mentions(r->warnings, "licence check"));
    CHECK_FALSE(f.run().ok());
}

TEST_CASE(
    "licence check: trailing periods, share-alike and no-derivatives guesses, and words that only look like codes") {
    auto manifest = [](const std::string& provenance) {
        return parse_json(R"J({"format":"factoria.assets/1","assets":{"assets/a.png":{"provenance":)J" + provenance +
                              "}}}",
                          "assets.json")
            .value();
    };
    const std::vector<std::string> files = {"assets/a.png"};
    auto check = [&](const std::string& license, bool sold = true) {
        return check_asset_licenses(
            manifest(R"J({"origin":"imported","author":"A","license":")J" + license + R"J("})J"), files, sold);
    };
    // A full stop after the words does not hide them.
    for (const char* text :
         {"CC BY-NC.", "non-commercial.", "noncommercial. See terms", "Creative Commons BY-NC 4.0."}) {
        CAPTURE(text);
        const auto findings = check(text);
        const LicenseFinding* f = find(findings, "assets/a.png", "forbidsUse");
        REQUIRE(f != nullptr);
        CHECK(f->severity == "error");
    }
    // A text that is not Creative Commons is forbidden too, with no invented id and no fix to apply.
    {
        const auto findings = check("Terms: noncommercial use only");
        const LicenseFinding* f = find(findings, "assets/a.png", "forbidsUse");
        REQUIRE(f != nullptr);
        CHECK(f->message.find("CC-BY") == std::string::npos);
        CHECK(f->fix.dump().find("CC-BY") == std::string::npos);
    }
    // A known id with a restriction in the text beside it.
    const auto mit = check("MIT (non-commercial use only)");
    CHECK(find(mit, "assets/a.png", "forbidsUse") != nullptr);
    // Share-alike and no-derivatives: the guessed id is the one of the text.
    for (const auto& [text, kind, id] :
         {std::tuple<const char*, const char*, const char*>{"CC BY-SA 2.0 Generic", "shareAlike", "CC-BY-SA-2.0"},
          {"Creative Commons BY-ND 3.0.", "noDerivatives", "CC-BY-ND-3.0"}}) {
        CAPTURE(text);
        const auto findings = check(text);
        const LicenseFinding* f = find(findings, "assets/a.png", kind);
        REQUIRE(f != nullptr);
        CHECK(f->message.find(id) != std::string::npos);
    }
    // "SA" and "ND" alone are words of other languages and names.
    for (const char* text : {"Painted by Acme SA", "Foo ND by Bar", "Made by Acme NC Studio"}) {
        CAPTURE(text);
        const auto named = check(text);
        CHECK(find(named, "assets/a.png", "shareAlike") == nullptr);
        CHECK(find(named, "assets/a.png", "noDerivatives") == nullptr);
        CHECK(find(named, "assets/a.png", "forbidsUse") == nullptr);
    }
    // A year is not a version; a hyphenated token needs no "cc".
    const auto year = check("CC BY-NC 2020 Foo");
    const LicenseFinding* y = find(year, "assets/a.png", "forbidsUse");
    REQUIRE(y != nullptr);
    CHECK(y->message.find("CC-BY-NC") != std::string::npos);
    CHECK(y->message.find("CC-BY-NC-2020") == std::string::npos);
    const auto hyphen = check("licensed by-sa 4.0");
    CHECK(find(hyphen, "assets/a.png", "shareAlike") != nullptr);
    const auto plain = check("Foo SA, Bar ND");
    CHECK(find(plain, "assets/a.png", "shareAlike") == nullptr);
    CHECK(find(plain, "assets/a.png", "noDerivatives") == nullptr);
    CHECK(find(plain, "assets/a.png", "forbidsUse") == nullptr);
}

TEST_CASE("credits: a non-ASCII asset name matches its assets.json record") {
    testing::TempDir tmp;
    const std::string proj = tmp.sub("proj");
    REQUIRE(create_project(proj, "2d-platformer").ok());
    const std::string name = "assets/m\xC3\xBA"
                             "sica.png";  // assets/música.png
    testing::write_all(fs::path_from_utf8(proj + "/" + name), "x");
    testing::write_all(
        stdfs::path(proj) / "assets.json",
        R"J({"format":"factoria.assets/1","assets":{")J" + name +
            R"J(":{"provenance":{"origin":"imported","author":"A","licenseId":"CC-BY-4.0","date":"2026-10-16"}}}})J");
    CommandRegistry registry;
    register_tooling_commands(registry, proj);
    CommandResult checked = registry.call("assets.check_licenses", Json::object());
    REQUIRE_MESSAGE(checked.ok, checked.error.dump());
    for (const Json& f : checked.result["findings"]) CHECK(f.value("path", std::string()) != name);
    CommandResult credits = registry.call("project.credits", Json::object({{"format", "text"}}));
    REQUIRE(credits.ok);
    CHECK(credits.result["text"].get<std::string>().find("A") != std::string::npos);
}

TEST_CASE("licence check: a licence that forbids redistribution is named") {
    auto check = [](const std::string& license) {
        const Json manifest = parse_json(R"J({"format":"factoria.assets/1","assets":{"assets/a.png":{"provenance":
            {"origin":"imported","author":"A","licenseId":"LicenseRef-Own","license":")J" +
                                             license + R"J("}}}})J",
                                         "assets.json")
                                  .value();
        const auto findings = check_asset_licenses(manifest, {"assets/a.png"}, true);
        return std::any_of(findings.begin(), findings.end(),
                           [](const LicenseFinding& f) { return f.kind == "noRedistribution"; });
    };
    CHECK(check("redistribution prohibited"));
    CHECK(check("Redistribution not allowed, credit required"));
    CHECK(check("personal use; no redistribution"));
    CHECK_FALSE(check("redistribution allowed"));
    CHECK_FALSE(check("no redistribution restrictions"));
}
