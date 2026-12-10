// project.upgrade_check (fa/tooling/upgrade_check.h): the version compare and the first report (from, to, installed).
#include <doctest.h>

#include "fa/core/deprecation.h"
#include "fa/core/engine_version.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/menu_kit.h"
#include "fa/tooling/upgrade_check.h"
#include "test_helpers.h"

using namespace fa;

namespace {

std::string project_with_engine(const testing::TempDir& tmp, const std::string& engineLine) {
    const std::string dir = tmp.sub("game");
    testing::write_all(std::filesystem::path(dir) / "factoria.json",
                       "{\"format\":\"factoria.project/1\",\"name\":\"Up\"" + engineLine + "}");
    return dir;
}

struct RestoreDeprecations {
    RestoreDeprecations() { install_deprecations(); }
    ~RestoreDeprecations() { install_deprecations(true); }
};

void write_game_files(const std::string& dir) {
    namespace stdfs = std::filesystem;
    testing::write_all(stdfs::path(dir) / "scenes" / "main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [
    {"id": "a", "components": {"Sprite": {"flipX": true, "colour": [1, 0, 0, 1]}}},
    {"id": "b", "components": {"Camera": {"bloom": true}, "Sprite": {"flipY": true}}}
  ]})");
    testing::write_all(stdfs::path(dir) / "prefabs" / "p.prefab.json", R"({
  "format": "factoria.prefab/1",
  "entity": {"id": "p", "components": {"Sprite": {}}, "children": [{"id": "c", "components": {"Sprite": {"flipX": true}}}]}})");
    testing::write_all(
        stdfs::path(dir) / "scripts" / "a.js",
        "// fa.call(\"game.step\") in a comment\nconst x = 1;\nfa.call(\"game.step\", {});\nOldApi.run();\n"
        "const s = \"OldApi.run\";\nNavAPI.oldMember(1);\n");
    testing::write_all(
        stdfs::path(dir) / ".factoria" / "extensions.json",
        R"({"extensions": {"hooks": {"g": {"hooks": {"beforeCommand": [{"matcher": "game.step|scene.save", "hooks": []}]}}}}})");
}

const char* kFixtureDeprecations = R"({
    "components": {"Sprite.flipX": {"since": "0.53.0", "use": "Sprite.flipY", "note": "Mirror with scale instead."}},
    "commands": {"game.step": {"since": "0.53.0", "use": "game.pause", "note": ""}},
    "script": {"NavAPI.oldMember": {"since": "0.30.0", "use": "", "note": "Nothing replaces it."},
               "OldApi.run": {"since": "0.54.0", "use": "NavAPI.findPath", "note": ""}}})";

std::string edit_places(const Json& edits) {
    std::string out;
    for (const Json& e : edits)
        out += e.value("kind", "") + " " + e.value("file", "") + " " + e.value("pointer", "") + " " +
               std::to_string(e.value("line", 0)) + " " + e.value("what", "").substr(0, 14) + "\n";
    return out;
}

}  // namespace

TEST_CASE("upgrade check: versions of one to three numbers compare by number, not by text") {
    std::array<int, 3> v{};
    CHECK(parse_engine_version("0.52", v));
    CHECK(v == std::array<int, 3>{0, 52, 0});
    CHECK(parse_engine_version("0.52.1", v));
    CHECK(v == std::array<int, 3>{0, 52, 1});
    for (const char* bad : {"", "unreleased", "0.5.x", "0..1", "0.1.2.3", ".5", "1.", "99999.0", "-1.0"})
        CHECK_MESSAGE(!parse_engine_version(bad, v), bad);
    CHECK(compare_engine_versions("0.52", "0.52.0") == 0);
    CHECK(compare_engine_versions("0.9", "0.10") < 0);
    CHECK(compare_engine_versions("0.52.1", "0.52") > 0);
    CHECK(compare_engine_versions("1.0", "0.99.9") > 0);
}

TEST_CASE("upgrade check: the report shape of a game with nothing to change") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.52\"");
    auto r = upgrade_check(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->value("from", "") == "0.52");
    CHECK(r->value("to", "") == FA_ENGINE_VERSION);
    CHECK(r->value("installed", "") == FA_ENGINE_VERSION);
    CHECK((*r)["summary"].value("breaking", -1) == 0);
    CHECK((*r)["summary"].value("deprecated", -1) == 0);
    CHECK((*r)["summary"].value("kit", -1) == 0);
    for (const char* key : {"components", "commands", "script", "edits", "nextSteps"}) {
        INFO(key);
        CHECK((*r)[key].is_array());
    }
    CHECK((*r)["edits"].empty());
    CHECK((*r)["menuKit"]["files"].is_array());
    CHECK_FALSE(r->contains("truncated"));

    // `to` the same as `from`: nothing is new.
    o.to = "0.52.0";
    auto same = upgrade_check(o);
    REQUIRE(same.ok());
    CHECK(same->value("to", "") == "0.52.0");
    CHECK((*same)["summary"].value("new", -1) == 0);
    CHECK((*same)["commands"].empty());
}

TEST_CASE(
    "upgrade check: new items are the ones with since in (from, to], and a field of a new component is not listed") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.30\"");
    o.to = "0.33";
    auto r = upgrade_check(o);
    REQUIRE(r.ok());
    int listed = 0;
    for (const char* section : {"components", "commands", "script"})
        for (const Json& it : (*r)[section]) {
            ++listed;
            const std::string since = it.value("since", "");
            CHECK_MESSAGE(compare_engine_versions(since, "0.30") > 0, it.value("name", ""));
            CHECK_MESSAGE(compare_engine_versions(since, "0.33") <= 0, it.value("name", ""));
            CHECK((it.value("kind", "") == "added" || it.value("kind", "") == "field_added"));
        }
    CHECK(listed > 0);
    CHECK((*r)["summary"].value("new", -1) == listed);
    // Sorted by name, and the same twice.
    auto again = upgrade_check(o);
    REQUIRE(again.ok());
    CHECK(*r == *again);
    std::string last;
    for (const Json& it : (*r)["commands"]) {
        CHECK(last <= it.value("name", ""));
        last = it.value("name", "");
    }
}

TEST_CASE("upgrade check: what the game uses that is deprecated, removed or unknown is listed with file and place") {
    RestoreDeprecations restore;
    Deprecations::global().set(Json::parse(kFixtureDeprecations));
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.30\"");
    write_game_files(o.projectDir);
    o.to = "0.54";  // fixed: the fixture's removedIn (0.55.0 for the 0.53.0 entries) stays ahead of it
    auto r = upgrade_check(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const Json& edits = (*r)["edits"];
    const std::string places = edit_places(edits);
    INFO(places);
    auto has = [&](const std::string& line) { return places.find(line) != std::string::npos; };
    CHECK(
        has("deprecated .factoria/extensions.json /extensions/hooks/g/hooks/beforeCommand/0/matcher 0 game.step is d"));
    CHECK(has("deprecated prefabs/p.prefab.json /entity/children/0/components/Sprite/flipX 0 Sprite.flipX i"));
    CHECK(has("deprecated scenes/main.scene.json /entities/0/components/Sprite/flipX 0 Sprite.flipX i"));
    CHECK(has("unknown_field scenes/main.scene.json /entities/0/components/Sprite/colour 0 Unknown field"));
    CHECK(has("removed scenes/main.scene.json /entities/1/components/Camera/bloom 0 Unknown field"));
    CHECK(has("deprecated scripts/a.js  3 game.step is d"));
    CHECK(has("deprecated scripts/a.js  4 OldApi.run is"));
    CHECK(has("removed scripts/a.js  6 NavAPI.oldMemb"));
    // The comment (line 1) and the string (line 5) are not uses; flipY is not deprecated.
    CHECK_FALSE(has("scripts/a.js  1 "));
    CHECK_FALSE(has("scripts/a.js  5 "));
    CHECK_FALSE(has("flipY"));
    CHECK(edits.size() == 8);
    // Files in order.
    std::string lastFile;
    for (const Json& e : edits) {
        CHECK(lastFile <= e.value("file", ""));
        lastFile = e.value("file", "");
    }
    // The unknown field teaches: a did-you-mean.
    for (const Json& e : edits)
        if (e.value("kind", "") == "unknown_field") CHECK(e.value("how", "").find("color") != std::string::npos);
    // Counts: 3 breaking (unknown field, Camera.bloom, the removed NavAPI.oldMember), 5 deprecated.
    CHECK((*r)["summary"].value("breaking", -1) == 3);
    CHECK((*r)["summary"].value("deprecated", -1) == 5);
    // The item of a deprecated component field carries the replacement and the edits.
    bool foundItem = false;
    for (const Json& it : (*r)["components"])
        if (it.value("name", "") == "Sprite.flipX") {
            foundItem = true;
            CHECK(it.value("kind", "") == "deprecated");
            CHECK(it.value("use", "") == "Sprite.flipY");
            CHECK(it.value("removedIn", "") == "0.55.0");
            CHECK(it["edits"].size() == 2);
        }
    CHECK(foundItem);
    // Checked against a version before the deprecations, the game has nothing to change for them.
    o.to = "0.53";
    auto early = upgrade_check(o);
    REQUIRE(early.ok());
    CHECK((*early)["summary"].value("deprecated", -1) == 4);  // OldApi.run is deprecated since 0.54.0: not yet
    // Never writes: the files are as they were.
    CHECK(testing::read_all(std::filesystem::path(o.projectDir) / "scenes" / "main.scene.json").find("colour") !=
          std::string::npos);
}

TEST_CASE("upgrade check: prefab overrides, every call of a command, and files it cannot read") {
    RestoreDeprecations restore;
    Deprecations::global().set(Json::parse(kFixtureDeprecations));
    namespace stdfs = std::filesystem;
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.30\"");
    o.to = "0.54";
    testing::write_all(stdfs::path(o.projectDir) / "scenes" / "main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [{"id": "i", "prefab": "prefabs/p.prefab.json",
    "overrides": {"Panel/Title": {"components": {"Camera": {"bloom": true}, "Sprite": {"flipX": true}}}},
    "children": [{"id": "k", "prefab": "prefabs/p.prefab.json", "overrides": {"c": {"components": {"Sprite": {"flipX": true}}}}}]}]})");
    testing::write_all(stdfs::path(o.projectDir) / "scenes" / "broken.scene.json", "{ not json");
    testing::write_all(stdfs::path(o.projectDir) / "scripts" / "b.js",
                       "fa.call('game.step');\nfa.call('game.step');\n");
    auto r = upgrade_check(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string places = edit_places((*r)["edits"]);
    INFO(places);
    CHECK(places.find("scenes/main.scene.json /entities/0/overrides/Panel~1Title/components/Camera/bloom") !=
          std::string::npos);
    CHECK(places.find("scenes/main.scene.json /entities/0/overrides/Panel~1Title/components/Sprite/flipX") !=
          std::string::npos);
    CHECK(places.find("/entities/0/children/0/overrides/c/components/Sprite/flipX") != std::string::npos);
    CHECK(places.find("scripts/b.js  1 ") != std::string::npos);
    CHECK(places.find("scripts/b.js  2 ") != std::string::npos);
    REQUIRE((*r)["skipped"].size() == 1);
    CHECK((*r)["skipped"][0].value("file", "") == "scenes/broken.scene.json");
    CHECK((*r)["nextSteps"].dump().find("could not be read") != std::string::npos);
}

TEST_CASE("upgrade check: a game from a newer engine, a bad version and a missing project are errors that teach") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"99.0\"");
    auto newer = upgrade_check(o);
    REQUIRE_FALSE(newer.ok());
    CHECK(newer.error().message.find("#/engine 99.0 is newer") != std::string::npos);
    CHECK_FALSE(newer.error().hint.empty());

    o.projectDir = project_with_engine(tmp, ",\"engine\":\"soon\"");
    auto bad = upgrade_check(o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("#/engine") != std::string::npos);

    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.1\"");
    o.to = "99.0";
    auto future = upgrade_check(o);
    REQUIRE_FALSE(future.ok());
    CHECK(future.error().message.find("newer than this engine") != std::string::npos);
    o.to = "x";
    CHECK_FALSE(upgrade_check(o).ok());

    o.to.clear();
    o.projectDir = tmp.sub("nothing");
    auto missing = upgrade_check(o);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("factoria.json") != std::string::npos);

    // No "engine" key: checked from the first version, and the next steps say to set it.
    o.projectDir = project_with_engine(tmp, "");
    auto none = upgrade_check(o);
    REQUIRE(none.ok());
    CHECK(none->value("from", "") == "0.1");
    CHECK((*none)["nextSteps"][0].get<std::string>().find("no \"engine\" key") != std::string::npos);
}

TEST_CASE("upgrade check: the menuKit section says which copied kit files need a look, and what to do") {
    testing::TempDir tmp;
    UpgradeCheckOptions o;
    o.projectDir = project_with_engine(tmp, ",\"engine\":\"0.52\"");
    {
        auto r = upgrade_check(o);
        REQUIRE(r.ok());
        CHECK((*r)["menuKit"]["files"].empty());  // a game without the kit has nothing to report
    }
    MenuKitOptions kit;
    kit.projectDir = o.projectDir;
    kit.parts = {"credits"};
    auto added = add_menu_kit(kit);
    REQUIRE_MESSAGE(added.ok(), (added.ok() ? "" : added.error().to_string()));
    auto clean = upgrade_check(o);
    REQUIRE(clean.ok());
    CHECK((*clean)["menuKit"]["manifest"] == true);
    CHECK_FALSE((*clean)["menuKit"]["files"].empty());
    for (const Json& f : (*clean)["menuKit"]["files"]) CHECK(f.value("status", "") == "unchanged");
    CHECK((*clean)["summary"].value("kit", -1) == 0);

    // Without the lock the copy is identical until the game edits it; an edit then counts as to look at.
    const auto lock = std::filesystem::path(o.projectDir) / "menu-kit.lock.json";
    std::filesystem::remove(lock);
    const auto script = std::filesystem::path(o.projectDir) / "scripts" / "ui" / "credits.js";
    testing::write_all(script, "// the game's own credits\n");
    auto r = upgrade_check(o);
    REQUIRE(r.ok());
    CHECK((*r)["menuKit"]["manifest"] == false);
    CHECK((*r)["summary"].value("kit", -1) == 1);
    bool differs = false;
    for (const Json& f : (*r)["menuKit"]["files"])
        if (f.value("file", "") == "scripts/ui/credits.js") differs = f.value("status", "") == "differs";
    CHECK(differs);
    bool said = false;
    for (const Json& n : (*r)["nextSteps"]) said = said || n.get<std::string>().find("Menu kit:") == 0;
    CHECK(said);
    CHECK_FALSE((*r)["menuKit"].contains("attention"));
}
