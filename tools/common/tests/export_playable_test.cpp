// `factoria export --platform playable` (docs/exporting/EXPORTING_PLAYABLE.md): the page with the ad wrapper around the game, the
// options and their errors, the package of each ad network (one html, or a zip for google and tiktok) and the report's block.
// The wrapper's own logic is tested in Node (platforms/web/playable.test.mjs). The player is a fake, as in export_web_test.cpp.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <filesystem>
#include <optional>
#include <string>
#include <thread>

#include "export_internal.h"
#include "export_zip.h"
#include "fa/core/build_info.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/tooling/ad_networks.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string fake_wasm() {
    std::string bytes = std::string("\0asm\1\0\0\0", 8) + "FA-BUILD-FINGERPRINT:" + build_fingerprint() + ";";
    return bytes + std::string(1008 - bytes.size(), 'w');
}

std::string make_project(const testing::TempDir& tmp, const std::string& orientation = "") {
    const std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = "Ad Test";
    so.id = "com.example.adtest";
    auto r = create_project(dir, "2d-platformer", so);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    if (!orientation.empty()) {
        const stdfs::path file = stdfs::path(dir) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["display"]["orientation"] = orientation;
        testing::write_all(file, j->dump(2));
    }
    return dir;
}

ExportOptions playable_options(const testing::TempDir& tmp, const std::string& proj) {
    ExportOptions o;
    o.projectDir = proj;
    o.platform = "playable";
    o.outDir = tmp.sub("out");
    const stdfs::path player = tmp.sub("web-player");
    testing::write_all(player / "factoria_player.js", "// fake emscripten glue\n");
    testing::write_all(player / "factoria_player.wasm", fake_wasm());
    o.playerBinary = player.string();
    o.storeUrl = "https://play.google.com/store/apps/details?id=com.example.adtest";
    return o;
}

// The page without its data blocks (player, wasm, pack, notices): what the wrapper and the template are made of.
std::string page_text(std::string html) {
    for (const char* id : {"fa-wasm", "fa-pak", "fa-js", "fa-notices"}) {
        const std::size_t at = html.find(std::string("id=\"") + id + "\">");
        if (at == std::string::npos) continue;
        const std::size_t start = at + std::string(id).size() + 6, end = html.find("</script>", start);
        if (end != std::string::npos) html.erase(start, end - start);
    }
    return html;
}

Json config_of(const std::string& html) {
    const std::string open = "<script type=\"application/json\" id=\"fa-playable-config\">";
    const std::size_t at = html.find(open);
    REQUIRE(at != std::string::npos);
    const std::size_t start = at + open.size(), end = html.find("</script>", start);
    REQUIRE(end != std::string::npos);
    auto j = parse_json(html.substr(start, end - start), "playable config");
    REQUIRE_MESSAGE(j.ok(), (j.ok() ? "" : j.error().to_string()));
    return *j;
}

std::size_t count_of(const std::string& text, const std::string& what) {
    std::size_t n = 0;
    for (std::size_t at = text.find(what); at != std::string::npos; at = text.find(what, at + what.size())) ++n;
    return n;
}

bool mentions(const std::vector<std::string>& v, const std::string& text) {
    return std::any_of(v.begin(), v.end(), [&](const std::string& s) { return s.find(text) != std::string::npos; });
}

}  // namespace

TEST_CASE("export playable: the page holds the ad wrapper, the options and no address") {
    testing::TempDir tmp;
    ExportOptions o = playable_options(tmp, make_project(tmp));
    o.iosUrl = "https://apps.apple.com/app/id1";
    o.endCardTitle = "Play <b>now</b>";
    o.endCardText = "Free to play";
    o.endCardButton = "Get it";
    o.maxSeconds = 25;
    o.hintX = 0.25;
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path page = stdfs::path(r->outputDir) / "ad-test.html";
    REQUIRE(stdfs::is_regular_file(page));
    CHECK(r->artifact == page.generic_string());
    CHECK(r->format == "html");

    const std::string html = testing::read_all(page);
    CHECK(html.find("{{") == std::string::npos);
    CHECK(html.find("<title>Ad Test</title>") != std::string::npos);
    CHECK(html.find("Two scripts follow the data") == std::string::npos);  // the template's own comment is not shipped
    for (const char* wrapper :
         {"id=\"fa-playable-core\"", "viewableChange", "isViewable", "getMaxSize", "mraid.open", "FbPlayableAd",
          "openAppStore", "ExitApi.exit", "window.faPlayable", "fa-end", "fa-install", "fa-hint"})
        CHECK_MESSAGE(html.find(wrapper) != std::string::npos, wrapper);
    // The player is inline and read by the page itself: no fetch of anything.
    for (const char* id : {"fa-wasm", "fa-pak", "fa-js", "fa-notices"})
        CHECK_MESSAGE(html.find(std::string("id=\"") + id + "\">") != std::string::npos, id);

    const std::string text = page_text(html);
    CHECK(text.find("fetch(") == std::string::npos);
    CHECK(text.find("XMLHttpRequest") == std::string::npos);
    // The config JSON is the one place the developer's own URLs go; everything else has no address.
    std::string withoutConfig = text;
    const std::size_t cfgAt = withoutConfig.find("id=\"fa-playable-config\">");
    REQUIRE(cfgAt != std::string::npos);
    withoutConfig.erase(cfgAt, withoutConfig.find("</script>", cfgAt) - cfgAt);
    CHECK(withoutConfig.find("http://") == std::string::npos);
    CHECK(withoutConfig.find("https://") == std::string::npos);
    CHECK(withoutConfig.find("src=\"http") == std::string::npos);

    const Json cfg = config_of(html);
    CHECK(cfg.value("network", "x") == "");
    CHECK(cfg.value("storeUrl", "") == o.storeUrl);
    CHECK(cfg.value("iosUrl", "") == o.iosUrl);
    CHECK(cfg["maxSeconds"] == 25);
    CHECK(cfg["installButton"] == true);
    CHECK(cfg["hint"]["enabled"] == true);
    CHECK(cfg["hint"]["x"] == 0.25);
    CHECK(cfg["endCard"].value("title", "") == "Play <b>now</b>");  // the page sets it as text, never as markup
    CHECK(cfg["endCard"].value("buttonText", "") == "Get it");
    CHECK(html.find("Play <b>now</b>") == std::string::npos);  // "<" is escaped inside the script block

    // The report says what was written, and the checks stay empty (they come with the network table's own package).
    REQUIRE(r->playable.is_object());
    CHECK(r->playable.value("package", "") == "html");
    CHECK(r->playable.value("page", "") == "ad-test.html");
    REQUIRE(r->playable.contains("checks"));
    CHECK(r->playable["checks"].is_array());
    CHECK(r->playable["networkTable"].size() == ad_networks()["networks"].size());  // no network named: all of them
    CHECK(r->playable["rules"].size() >= 4);
    CHECK(r->to_json()["playable"]["files"][0] == "ad-test.html");
    CHECK_FALSE(mentions(r->warnings, "for now"));
    CHECK_FALSE(mentions(r->warnings, "playable template"));
}

TEST_CASE("export playable: the network picks the install call, the meta tags and the package") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp, "portrait");
    struct Row {
        const char* id;
        const char* call;
        bool zip;
    };
    const Row rows[] = {{"google", "ExitApi.exit()", true},
                        {"meta", "FbPlayableAd.onCTAClick()", false},
                        {"applovin", "mraid.open(url)", false},
                        {"unity_ads", "mraid.open(url)", false},
                        {"ironsource", "mraid.open(url)", false},
                        {"mintegral", "install()", false},
                        {"vungle", "parent.postMessage('download', '*')", false},
                        {"tiktok", "window.openAppStore()", true},
                        {"moloco", "none known", false}};
    // Every network of the table has a row here, and no row names a network the table does not have.
    const Json& table = ad_networks()["networks"];
    REQUIRE(table.is_array());
    CHECK(table.size() == sizeof(rows) / sizeof(rows[0]));
    for (const Row& row : rows) {
        CAPTURE(row.id);
        CHECK(ad_network(row.id).is_object());
        ExportOptions o = playable_options(tmp, proj);
        o.network = row.id;
        std::error_code ec;
        stdfs::remove(stdfs::path(o.outDir) / "ad-test-playable.zip", ec);  // the zip of the row before
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const stdfs::path root = r->outputDir;
        CHECK(root.filename() == "ad-test-playable");
        CHECK(r->playable.value("network", "") == row.id);
        CHECK(r->playable.value("installCall", "").find(row.call) == 0);
        CHECK(r->playable.value("package", "") == (row.zip ? "zip" : "html"));
        CHECK(r->playable["checks"].is_array());
        CHECK(r->playable["networkTable"].size() == 1);  // the network that was named
        const std::string page = testing::read_all(root / (row.zip ? "index.html" : "ad-test.html"));
        CHECK(config_of(page).value("network", "") == row.id);
        CHECK(config_of(page).value("orientation", "") == "portrait");
        const std::string text = page_text(page);
        CHECK(count_of(text, "exitapi.js") == (std::string(row.id) == "google" ? 1u : 0u));
        CHECK((text.find("name=\"ad.orientation\" content=\"portrait\"") != std::string::npos) ==
              (std::string(row.id) == "google"));
        if (row.zip) {
            const stdfs::path zip = root.parent_path() / "ad-test-playable.zip";
            CHECK(r->format == "zip");
            CHECK(r->artifact == zip.generic_string());
            auto names = export_detail::zip_entry_names(zip);
            REQUIRE_MESSAGE(names.ok(), (names.ok() ? "" : names.error().to_string()));
            if (std::string(row.id) == "tiktok") {
                CHECK(*names == std::vector<std::string>{"index.html", "config.json"});
                auto cfg = export_detail::zip_read_entry(zip, "config.json");
                REQUIRE(cfg.ok());
                auto j = parse_json(*cfg, "config.json");
                REQUIRE(j.ok());
                CHECK((*j)["playable_orientation"] == 1);  // the table: 1 is portrait only
            } else {
                CHECK(*names == std::vector<std::string>{"index.html"});
            }
            auto inZip = export_detail::zip_read_entry(zip, "index.html");
            REQUIRE(inZip.ok());
            CHECK(*inZip == page);  // the zip holds the page as it is in the folder
        } else {
            CHECK(r->format == "html");
            CHECK_FALSE(stdfs::exists(root.parent_path() / "ad-test-playable.zip"));
            CHECK_FALSE(stdfs::exists(root / "config.json"));
        }
        CHECK_FALSE(stdfs::exists(root / "game.pak"));
    }
}

TEST_CASE("export playable: the orientation of factoria.json reaches Google's meta tag and TikTok's config.json as "
          "each network spells it") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);  // no display.orientation: the project is landscape
    struct Row {
        const char* orientation;  // "" removes the field
        const char* google;
        int tiktok;  // playable_orientation: 0 either, 1 portrait only, 2 landscape only
    };
    const Row rows[] = {{"", "landscape", 2},
                        {"landscape", "landscape", 2},
                        {"portrait", "portrait", 1},
                        {"any", "portrait,landscape", 0}};
    for (const Row& row : rows) {
        CAPTURE(row.orientation);
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        if (std::string(row.orientation).empty()) {
            if (j->contains("display")) (*j)["display"].erase("orientation");
        } else {
            (*j)["display"]["orientation"] = row.orientation;
        }
        testing::write_all(file, j->dump(2));
        ExportOptions g = playable_options(tmp, proj);
        g.network = "google";
        auto rg = export_project(g);
        REQUIRE_MESSAGE(rg.ok(), (rg.ok() ? "" : rg.error().to_string()));
        const std::string text = page_text(testing::read_all(stdfs::path(rg->outputDir) / "index.html"));
        CHECK(text.find(std::string("name=\"ad.orientation\" content=\"") + row.google + "\"") != std::string::npos);
        CHECK(text.find("content=\"auto\"") == std::string::npos);
        ExportOptions t = playable_options(tmp, proj);
        t.network = "tiktok";
        auto rt = export_project(t);
        REQUIRE_MESSAGE(rt.ok(), (rt.ok() ? "" : rt.error().to_string()));
        auto cfg = parse_json(testing::read_all(stdfs::path(rt->outputDir) / "config.json"), "config.json");
        REQUIRE(cfg.ok());
        CHECK((*cfg)["playable_orientation"] == row.tiktok);
    }
}

TEST_CASE("export playable: what the page does not do for Mintegral is a warning, and only loads from outside are "
          "listed") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    for (const char* id : {"tiktok", "mintegral", "applovin"}) {
        CAPTURE(id);
        ExportOptions o = playable_options(tmp, proj);
        o.network = id;
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK_FALSE(mentions(r->warnings, "js-sdk"));  // the page includes TikTok's sdk itself
        CHECK(mentions(r->warnings, "zip it by hand") == (std::string(id) == "mintegral"));
        CHECK(r->playable["externalScripts"].size() == (std::string(id) == "tiktok" ? 1u : 0u));
        std::string rules;
        for (const Json& rule : r->playable["rules"]) rules += rule.get<std::string>() + "\n";
        CHECK((rules.find("js-sdk") != std::string::npos) == (std::string(id) == "tiktok"));
        CHECK((rules.find("name.zip > name > name.html") != std::string::npos) == (std::string(id) == "mintegral"));
    }
}

TEST_CASE("export playable: google's page names the one script it loads, and nothing else") {
    testing::TempDir tmp;
    ExportOptions o = playable_options(tmp, make_project(tmp));
    o.network = "google";
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    REQUIRE(r->playable["externalScripts"].size() == 1);
    const std::string url = r->playable["externalScripts"][0].get<std::string>();
    const std::string text = page_text(testing::read_all(stdfs::path(r->outputDir) / "index.html"));
    CHECK(text.find("<script src=\"" + url + "\"></script>") != std::string::npos);
    std::string rest = text;
    const std::size_t at = rest.find(url);
    REQUIRE(at != std::string::npos);
    rest.erase(at, url.size());
    const std::size_t cfg = rest.find("id=\"fa-playable-config\">");
    rest.erase(cfg, rest.find("</script>", cfg) - cfg);
    CHECK(rest.find("https://") == std::string::npos);
    CHECK(rest.find("http://") == std::string::npos);
}

TEST_CASE("export playable: the plan says what the export will write") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    ExportOptions o = playable_options(tmp, proj);
    auto plain = plan_export(o);
    REQUIRE(plain.ok());
    CHECK(plain->platform == "playable");
    CHECK(plain->format == "html");
    CHECK(stdfs::path(plain->artifact).filename() == "ad-test.html");
    o.network = "TikTok";  // upper case is accepted
    auto zipped = plan_export(o);
    REQUIRE(zipped.ok());
    CHECK(zipped->format == "zip");
    CHECK(stdfs::path(zipped->artifact).filename() == "ad-test-playable.zip");
}

TEST_CASE("export playable: options that cannot work are refused with their pointer, before anything is written") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    auto refused = [&](ExportOptions o, const std::string& pointer) -> Error {
        auto plan = plan_export(o);
        REQUIRE_FALSE(plan.ok());
        CHECK_MESSAGE(plan.error().message.find(pointer) != std::string::npos, plan.error().to_string());
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK_FALSE(stdfs::exists(tmp.sub("out")));
        return plan.error();
    };
    SUBCASE("an unknown network names the ids of the table, with the closest first") {
        ExportOptions o = playable_options(tmp, proj);
        o.network = "unity";
        const Error e = refused(o, "/network");
        CHECK(e.hint.find("unity_ads") != std::string::npos);
        CHECK(e.hint.find("tiktok") != std::string::npos);
    }
    SUBCASE("a network with another platform says it applies to playable only") {
        ExportOptions o = playable_options(tmp, proj);
        o.platform = "web";
        o.network = "google";
        const Error e = refused(o, "/network");
        CHECK(e.message.find("only to platform \"playable\"") != std::string::npos);
    }
    SUBCASE("every playable option is refused on another platform") {
        ExportOptions o = playable_options(tmp, proj);
        o.platform = "web";
        o.storeUrl = "";
        o.hintHand = false;
        o.maxSeconds = 5;
        const Error e = refused(o, "/maxSeconds");
        CHECK(e.message.find("/hintHand") != std::string::npos);
    }
    SUBCASE("a store URL that is not a store link") {
        for (const char* bad :
             {"javascript:alert(1)", "data:text/html,x", "play.google.com/store", "https://a b", "ftp://x"}) {
            ExportOptions o = playable_options(tmp, proj);
            o.iosUrl = bad;
            refused(o, "/iosUrl");
        }
    }
    SUBCASE("numbers out of range") {
        ExportOptions o = playable_options(tmp, proj);
        o.maxSeconds = 601;
        refused(o, "/maxSeconds");
        o.maxSeconds = 0;
        o.hintY = 1.5;
        refused(o, "/hintPosition");
        o.hintY = 0.5;
        o.endCardTitle = std::string(200, 'x');
        refused(o, "/endCard/title");
    }
}

TEST_CASE("export playable: a developer's text cannot end the page's script block") {
    testing::TempDir tmp;
    ExportOptions o = playable_options(tmp, make_project(tmp));
    o.storeUrl = "https://example.com/</script><script>alert(1)</script>";
    o.endCardText = "</script><!-- \xe2\x80\xa8";
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string html = testing::read_all(stdfs::path(r->outputDir) / "ad-test.html");
    CHECK(html.find("<script>alert(1)") == std::string::npos);
    const Json cfg = config_of(html);
    CHECK(cfg.value("storeUrl", "") == o.storeUrl);
    CHECK(cfg["endCard"].value("text", "") == o.endCardText);
}

TEST_CASE(
    "export playable: no store URL is a warning on the networks that need one, and on those that do not it is not") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    {
        ExportOptions o = playable_options(tmp, proj);
        o.storeUrl = "";
        o.network = "unity_ads";
        auto r = export_project(o);
        REQUIRE(r.ok());
        CHECK(mentions(r->warnings, "no store URL"));
    }
    {
        ExportOptions o = playable_options(tmp, proj);
        o.storeUrl = "";
        o.network = "meta";
        auto r = export_project(o);
        REQUIRE(r.ok());
        CHECK_FALSE(mentions(r->warnings, "no store URL"));
    }
}

TEST_CASE("export playable: the icon of the game is the end card's, unless the option says no") {
    testing::TempDir tmp;
    ExportOptions o = playable_options(tmp, make_project(tmp));
    o.endCardIcon = false;
    auto r = export_project(o);
    REQUIRE(r.ok());
    const Json plain = config_of(testing::read_all(stdfs::path(r->outputDir) / "ad-test.html"));
    CHECK_FALSE(plain["endCard"].contains("icon"));
    CHECK(r->playable["endCard"]["icon"] == false);
}

TEST_CASE("export playable: the command takes the options, and refuses them on another platform") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    CommandRegistry reg;
    register_export_commands(reg, proj);
    const CommandInfo* info = reg.info("project.export");
    REQUIRE(info != nullptr);
    for (const char* key : {"network", "storeUrl", "iosUrl", "androidUrl", "endCard", "maxSeconds", "hintHand",
                            "hintPosition", "installButton"}) {
        CAPTURE(key);
        REQUIRE(info->inputSchema["properties"].contains(key));
        CHECK_FALSE(info->inputSchema["properties"][key].value("description", "").empty());
    }
    CHECK(info->inputSchema["properties"]["network"].value("description", "").find("unity_ads") != std::string::npos);

    auto web = reg.call("project.export", Json::object({{"platform", "web"}, {"network", "google"}, {"dryRun", true}}));
    REQUIRE_FALSE(web.ok);
    CHECK(web.error.dump().find("playable") != std::string::npos);

    auto unknown =
        reg.call("project.export", Json::object({{"platform", "playable"}, {"network", "unity"}, {"dryRun", true}}));
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("unity_ads") != std::string::npos);

    auto card = reg.call(
        "project.export",
        Json::object({{"platform", "playable"}, {"endCard", Json::object({{"titel", "x"}})}, {"dryRun", true}}));
    REQUIRE_FALSE(card.ok);
    CHECK(card.error.dump().find("title") != std::string::npos);
}

TEST_CASE("export playable: the report holds the findings and the table of networks") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp, "portrait");
    // One network named: its row, and the size line of the report.
    ExportOptions o = playable_options(tmp, proj);
    o.network = "applovin";
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    INFO(r->playable["checks"].dump(2));
    REQUIRE(r->playable["networkTable"].size() == 1);
    CHECK(r->playable["networkTable"][0]["network"] == "applovin");
    CHECK(r->playable["networkTable"][0]["verdict"] == "fits");
    CHECK(r->playable.value("checkedOn", "") == ad_networks().value("checkedOn", ""));
    std::string lines;
    for (const std::string& l : r->size_lines()) lines += l + "\n";
    CHECK(lines.find("Playable ad against each network") != std::string::npos);
    CHECK(lines.find("applovin") != std::string::npos);
    CHECK(r->to_json()["playable"].contains("networkTable"));

    // No network: every network of the table has a row.
    o = playable_options(tmp, proj);
    r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->playable["networkTable"].size() == ad_networks()["networks"].size());
    bool googleIssue = false;
    for (const Json& f : r->playable["checks"])
        googleIssue = googleIssue || (f.value("network", "") == "google" && f.value("severity", "") == "error");
    CHECK(googleIssue);  // the page for no network has no exitapi.js tag
}

TEST_CASE("export playable: strict turns an error of the named network into an error after the files are written") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp, "portrait");
    // A script of the game that uses the storage Google forbids.
    testing::write_all(stdfs::path(proj) / "scripts" / "zz_save.js", "localStorage.setItem('a', '1');\n");
    ExportOptions o = playable_options(tmp, proj);
    o.network = "google";
    auto r = export_project(o);  // not strict: a finding in the report
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    bool found = false;
    for (const Json& f : r->playable["checks"])
        found = found || (f.value("kind", "") == "forbidden_api" &&
                          f.value("message", "").find("zz_save.js") != std::string::npos);
    CHECK(found);

    o.strict = true;
    auto s = export_project(o);
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("zz_save.js") != std::string::npos);
    CHECK(s.error().message.find("strict is on") != std::string::npos);
    CHECK(s.error().message.find("Playable ad against each network") != std::string::npos);
    CHECK(stdfs::exists(stdfs::path(o.outDir) / "ad-test-playable" / "index.html"));  // the files are there
    CHECK(stdfs::exists(stdfs::path(o.outDir) / "ad-test-playable.zip"));

    // Another network does not forbid it; no network named blames none.
    o.network = "applovin";
    CHECK(export_project(o).ok());
    o.network.clear();
    CHECK(export_project(o).ok());
    // strict belongs to playable only.
    ExportOptions web = playable_options(tmp, proj);
    web.platform = "web";
    web.strict = true;
    auto w = export_project(web);
    REQUIRE_FALSE(w.ok());
    CHECK(w.error().message.find("/strict") != std::string::npos);
}

TEST_CASE("export playable: the zip of an earlier export is removed when the next one is a single html page") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    ExportOptions o = playable_options(tmp, proj);
    o.network = "google";
    REQUIRE(export_project(o).ok());
    const stdfs::path zip = stdfs::path(o.outDir) / "ad-test-playable.zip";
    REQUIRE(stdfs::exists(zip));
    o.network = "applovin";
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(stdfs::exists(zip));
    CHECK(stdfs::exists(stdfs::path(r->outputDir) / "ad-test.html"));
    // And back: the folder of the zip export has only the zip's files.
    o.network = "tiktok";
    r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(stdfs::exists(zip));
    CHECK_FALSE(stdfs::exists(stdfs::path(r->outputDir) / "ad-test.html"));
    CHECK(stdfs::exists(stdfs::path(r->outputDir) / "index.html"));
}

// ---- the game against the small player (export_playable_features.cpp) ----------------------------------------------------

namespace {

void add_file(const std::string& proj, const std::string& rel, const std::string& text) {
    testing::write_all(stdfs::path(proj) / rel, text);
}

bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("export playable: a 3D component in a scene, a prefab or an override stops the export, with the pointer") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scenes/extra.scene.json",
             R"({"format":"factoria.scene/1","entities":[
                {"id":"a","components":{"Transform":{},"Sprite":{}}},
                {"id":"b","components":{"Transform":{},"MeshRenderer":{}},"children":[{"components":{"Light":{}}}]},
                {"prefab":"prefabs/p.prefab.json","overrides":{"a/b":{"components":{"Video":{}}}}},
                {"id":"d","components":{"meshrenderer":{}}}]})");
    add_file(proj, "prefabs/p.prefab.json",
             R"({"format":"factoria.prefab/1","entity":{"components":{"Transform":{}},
                "children":[{"components":{"Decal":{}}}]}})");
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    const std::string& m = r.error().message;
    CHECK(has(m, "scenes/extra.scene.json#/entities/1/components/MeshRenderer: MeshRenderer is not in this player"));
    CHECK(has(m, "scenes/extra.scene.json#/entities/1/children/0/components/Light: Light is not in this player"));
    CHECK(has(m, "scenes/extra.scene.json#/entities/2/overrides/a~1b/components/Video: Video is not in this player"));
    CHECK(has(
        m,
        "scenes/extra.scene.json#/entities/3/components/meshrenderer: MeshRenderer is not in this player"));  // another case
    CHECK(has(m, "prefabs/p.prefab.json#/entity/children/0/components/Decal: Decal is not in this player"));
    CHECK(has(m, "the 'playable' profile has no 3D meshes"));
    CHECK_FALSE(has(m, "Sprite"));
    CHECK(has(r.error().hint, "platform web"));
    CHECK(has(
        m, "-> Export with the full web player (platform web) or remove it from scenes/extra.scene.json#/entities/1"));

    // The full web player takes the same game.
    ExportOptions web = playable_options(tmp, proj);
    web.platform = "web";
    web.storeUrl.clear();
    web.outDir = tmp.sub("out-web");
    auto w = export_project(web);
    CHECK_MESSAGE(w.ok(), (w.ok() ? "" : w.error().to_string()));
}

TEST_CASE("export playable: an Animator with 2D clips passes, one with a glTF model stops the export at its model") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scenes/extra.scene.json",
             R"({"format":"factoria.scene/1","entities":[
                {"id":"a","components":{"Transform":{},"Sprite":{},"Animator":{"clips":{"walk":"anim/walk.anim.json"},"clip":"walk"}}},
                {"id":"b","components":{"Transform":{},"Animator":{"model":"assets/models/hero.glb","clip":"Run"}}},
                {"id":"c","components":{"Transform":{},"Animator":{"model":""}}}]})");
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    const std::string& m = r.error().message;
    CHECK(has(m, "scenes/extra.scene.json#/entities/1/components/Animator/model: An Animator with the glTF model "
                 "'assets/models/hero.glb' is not in this player: the 'playable' profile has no 3D meshes"));
    CHECK_FALSE(has(m, "entities/0/"));
    CHECK_FALSE(has(m, "entities/2/"));
    CHECK(has(m, "1 place in the game uses a part the playable player does not have"));
}

TEST_CASE("export playable: a command of a cut feature, or a 3D native, in a shipped script stops the export") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scripts/streamer.js",
             "import { Behaviour } from 'factoria';\n"
             "export default class S extends Behaviour {\n"
             "  onStart() { fa.call('world.origin', {}); }\n"
             "}\n");
    add_file(proj, "scripts/rays.js",
             "// physics.raycast3d(a) in a comment is no call\n"
             "const s = 'nav.bake()';\n"
             "export function f() {\n"
             "  const hit = physics.raycast3d(0, 0, 0, 1, 0, 0, 10);\n"
             "  physics.raycast({x: 0, y: 0}, {x: 1, y: 0}, 5);\n"
             "  return mynav.bake() || a.nav.bake() || nav.bake();\n"
             "}\n");
    // Not shipped: tools/ and tests/ stay out of the pack, and so out of the check.
    add_file(proj, "tools/rays.js", "export const t = physics.overlapSphere(0, 0, 0, 1);\nfa.call('world.rebase');\n");
    add_file(proj, "tests/rays.js", "export const t = mesh.create({});\n");
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    const std::string& m = r.error().message;
    CHECK(has(m, "scripts/streamer.js:3:"));
    CHECK(has(m, "world.origin is not in this player: the 'playable' profile has no terrain"));
    CHECK(has(m, "scripts/rays.js:4:"));
    CHECK(has(m, "physics.raycast3d() is not in this player: the 'playable' profile has no 3D physics"));
    CHECK(has(m, "scripts/rays.js:6:"));
    CHECK(has(m, "nav.bake() is not in this player"));
    CHECK_FALSE(has(m, "mesh.create"));
    CHECK_FALSE(has(m, "overlapSphere"));
    CHECK_FALSE(has(m, "world.rebase"));
    CHECK_FALSE(has(m, "scripts/rays.js:2:"));
    CHECK_FALSE(has(m, "scripts/rays.js:1:"));
    CHECK_FALSE(has(m, "scripts/rays.js:5:"));
    CHECK(has(m, "3 places in the game use a part the playable player does not have"));
}

TEST_CASE("export playable: a 2D game passes, and floating origin is a warning") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scenes/extra.scene.json",
             R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{},"Sprite":{}}}]})");
    ExportOptions o = playable_options(tmp, proj);
    auto clean = export_project(o);
    REQUIRE_MESSAGE(clean.ok(), (clean.ok() ? "" : clean.error().to_string()));
    CHECK_FALSE(mentions(clean->warnings, "floatingOrigin"));

    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["world"]["floatingOrigin"]["enabled"] = true;
    testing::write_all(file, j->dump(2));
    o.outDir = tmp.sub("out2");
    auto warned = export_project(o);
    REQUIRE_MESSAGE(warned.ok(), (warned.ok() ? "" : warned.error().to_string()));
    CHECK(mentions(warned->warnings,
                   "factoria.json#/world/floatingOrigin/enabled: floating origin is not in the playable player"));
}

TEST_CASE("export playable: .exr and .hdr pictures that ship are warned about, excluded ones are not") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "assets/sky.hdr", "x");
    add_file(proj, "assets/page.EXR", "x");
    ExportOptions o = playable_options(tmp, proj);
    auto warned = export_project(o);
    REQUIRE_MESSAGE(warned.ok(), (warned.ok() ? "" : warned.error().to_string()));
    CHECK(mentions(warned->warnings, "assets/page.EXR and 1 more: the playable player reads no .hdr or .exr picture"));

    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["exclude"] = Json::array({"assets/sky.hdr", "assets/page.EXR"});
    testing::write_all(file, j->dump(2));
    o.outDir = tmp.sub("out2");
    auto clean = export_project(o);
    REQUIRE_MESSAGE(clean.ok(), (clean.ok() ? "" : clean.error().to_string()));
    CHECK_FALSE(mentions(clean->warnings, "reads no .hdr or .exr"));
}

TEST_CASE("export playable: the script scan reads CRLF files, ${} templates and // inside strings") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scripts/crlf.js",
             "const url = \"http://example//x\"; // a comment with physics.raycast3d(1)\r\n"
             "const t = `a // b ${physics.overlapSphere(0, 0, 0, 1)} c`;\r\n"
             "const u = '//'; export const h = physics.raycast3d(0, 0, 0, 1, 0, 0, 10);\r\n");
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_FALSE(r.ok());
    const std::string& m = r.error().message;
    CHECK_FALSE(has(m, "scripts/crlf.js:1:"));  // the comment, and the // inside the string
    CHECK(has(m, "scripts/crlf.js:2:"));        // code inside ${}
    CHECK(has(m, "overlapSphere"));
    CHECK(has(m, "scripts/crlf.js:3:"));  // a call after a '//' string on a CRLF file
    CHECK(has(m, "physics.raycast3d() is not in this player"));
}

TEST_CASE("export playable: a file the check cannot read, or does not read, is said in a warning") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(proj, "scenes/broken.scene.json", "{ \"entities\": [ ");
    // Over 1 MiB: generated code is not scanned, and the export says so instead of passing it silently.
    std::string big = "export const x = 1;\n";
    big += std::string((1u << 20) + 16, ' ');
    big += "\nexport const h = physics.raycast3d(0, 0, 0, 1, 0, 0, 10);\n";
    add_file(proj, "scripts/big.js", big);
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(mentions(r->warnings, "scenes/broken.scene.json: not checked against the playable player"));
    CHECK(
        mentions(r->warnings, "scripts/big.js: not checked against the playable player (the script is over 1024 KB)"));
}

TEST_CASE("export playable: the error hint names export.exclude, and the editor's repeated plans show the check") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    add_file(
        proj, "scenes/test3d.scene.json",
        R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{},"MeshRenderer":{}}}]})");
    forget_script_check();
    ExportOptions o = playable_options(tmp, proj);
    o.scriptCheckMaxAgeMs =
        600000;  // the editor asks for a reuse; only a change of the files or forget_script_check drops it
    const auto base = export_detail::playable_check_runs();
    auto first = plan_export(o);
    REQUIRE_FALSE(first.ok());  // the Export window shows this before Export
    CHECK(has(first.error().message, "scenes/test3d.scene.json#/entities/0/components/MeshRenderer"));
    CHECK(has(first.error().hint, "export.exclude"));
    CHECK(export_detail::playable_check_runs() == base + 1);
    for (int i = 0; i < 3; ++i) {
        auto again = plan_export(o);
        REQUIRE_FALSE(again.ok());
        CHECK(again.error().message == first.error().message);
    }
    CHECK(export_detail::playable_check_runs() == base + 1);
    // A result that is too old is checked against the files' sizes and times: nothing changed, nothing is read.
    std::this_thread::sleep_for(std::chrono::milliseconds(30));
    ExportOptions young = o;
    young.scriptCheckMaxAgeMs = 1;
    REQUIRE_FALSE(plan_export(young).ok());
    CHECK(export_detail::playable_check_runs() == base + 1);
    // An export, and a plan that does not ask for the reuse, always read the files.
    ExportOptions fresh = o;
    fresh.scriptCheckMaxAgeMs = 0;
    REQUIRE_FALSE(plan_export(fresh).ok());
    CHECK(export_detail::playable_check_runs() == base + 2);
    REQUIRE_FALSE(export_project(o).ok());
    CHECK(export_detail::playable_check_runs() == base + 3);
    // The scene is fixed (another size): the next old-enough plan reads it again and passes.
    add_file(proj, "scenes/test3d.scene.json",
             R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Transform":{},"Sprite":{}}}]})");
    std::this_thread::sleep_for(std::chrono::milliseconds(30));
    auto fixed = plan_export(young);
    REQUIRE_MESSAGE(fixed.ok(), (fixed.ok() ? "" : fixed.error().to_string()));
    CHECK(export_detail::playable_check_runs() == base + 4);
}

TEST_CASE("export playable: the network check reads the scripts that ship, sorted, and says which it skipped") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp, "portrait");
    // Not shipped, so not read: the bot, export.exclude, a dot name and tools/. localStorage is an error on Google.
    add_file(proj, "scripts/autoplay.js", "localStorage.setItem('a', '1');\n");
    add_file(proj, "scripts/dev/scratch.js", "localStorage.setItem('b', '1');\n");
    add_file(proj, "scripts/.hidden.js", "localStorage.setItem('c', '1');\n");
    add_file(proj, "tools/t.js", "localStorage.setItem('d', '1');\n");
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["exclude"] = Json::array({"scripts/dev"});
    testing::write_all(file, j->dump(2));
    ExportOptions o = playable_options(tmp, proj);
    o.network = "google";
    o.strict = true;
    auto r = export_project(o);  // a false error would fail --strict
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const Json& f : r->playable["checks"]) CHECK(f.value("kind", "") != "forbidden_api");
    CHECK_FALSE(mentions(r->warnings, "were not checked against the ad network"));

    // A script that ships and does use it is found; over 200 scripts, and one over 1 MB, are said, not dropped silently.
    add_file(proj, "scripts/a_save.js", "localStorage.setItem('e', '1');\n");
    for (int i = 0; i < 210; ++i)
        add_file(proj, "scripts/many/s" + std::to_string(1000 + i) + ".js", "export const n = 1;\n");
    add_file(proj, "scripts/a_big.js", std::string((1u << 20) + 16, ' ') + "localStorage.x = 1;\n");
    o.strict = false;
    o.outDir = tmp.sub("out2");
    r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    bool found = false;
    for (const Json& f : r->playable["checks"])
        found = found || (f.value("kind", "") == "forbidden_api" &&
                          f.value("message", "").find("a_save.js") != std::string::npos);
    CHECK(found);
    CHECK(mentions(r->warnings, "script(s) were not checked against the ad network"));
    CHECK(mentions(r->warnings, "scripts/a_big.js"));
}

TEST_CASE("export playable: the export for each network of the table has no error finding for that network") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp, "portrait");
    for (const Json& net : ad_networks()["networks"]) {
        const std::string id = net.value("id", "");
        INFO(id);
        ExportOptions o = playable_options(tmp, proj);
        o.network = id;
        o.outDir = tmp.sub("out-" + id);
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        for (const Json& f : r->playable["checks"]) {
            INFO(f.dump(2));
            CHECK((f.value("network", "") != id || f.value("severity", "") != "error"));
        }
    }
}

TEST_CASE("export playable: the list of files that were not checked, and the list of findings, are capped") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    for (int i = 0; i < 20; ++i)  // not JSON: the check says it did not look
        add_file(proj, "scenes/broken" + std::to_string(100 + i) + ".scene.json", "{ not json");
    ExportOptions o = playable_options(tmp, proj);
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    int listed = 0;
    for (const std::string& w : r->warnings)
        if (has(w, "scenes/broken") && has(w, "not checked against the playable player")) ++listed;
    CHECK(listed == 16);
    CHECK(mentions(r->warnings, "... and 4 more files were not checked against the playable player"));

    std::string entities;
    for (int i = 0; i < 20; ++i) entities += (i ? "," : "") + std::string(R"({"components":{"MeshRenderer":{}}})");
    add_file(proj, "scenes/many.scene.json", R"({"format":"factoria.scene/1","entities":[)" + entities + "]}");
    o.outDir = tmp.sub("out-many");
    auto bad = export_project(o);
    REQUIRE_FALSE(bad.ok());
    const std::string& m = bad.error().message;
    CHECK(has(m, "20 places in the game use a part the playable player does not have"));
    CHECK(has(m, "... and 12 more"));
    std::size_t shown = 0;
    for (std::size_t at = m.find("MeshRenderer is not in this player"); at != std::string::npos;
         at = m.find("MeshRenderer is not in this player", at + 1))
        ++shown;
    CHECK(shown == 8);
}
