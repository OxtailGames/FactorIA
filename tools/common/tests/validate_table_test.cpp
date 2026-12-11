// project.validate and data tables (*.table.json, docs/DATA_TABLES.md, "Checks"): errors with the JSON pointer, row and column, rows and
// assets that do not exist, two files with one name; and the export, which refuses a game whose tables have errors.
#include <doctest.h>

#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/secret_scan.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;

namespace {

struct Project {
    testing::TempDir tmp;
    std::string dir;
    Project() {
        REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
        dir = tmp.sub("game");
    }
    void file(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text(dir + "/" + rel, text).ok());
    }
};

const ValidationIssue* find(const std::vector<ValidationIssue>& list, const std::string& file,
                            const std::string& text) {
    for (const auto& i : list)
        if (i.file == file && i.message.find(text) != std::string::npos) return &i;
    return nullptr;
}

const char* kLoot = R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"glass"}]})";

}  // namespace

TEST_CASE(
    "validate: a good table adds no error; a bad cell, a missing row and a missing asset are errors with pointers") {
    Project p;
    p.file("assets/data/loot.table.json", kLoot);
    p.file("assets/icons/sword.png", "x");
    p.file("assets/data/good.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"drop","type":"row","table":"loot","default":""},{"name":"icon","type":"asset","assetType":"texture"}],
        "rows":[{"id":"a","drop":"glass","icon":"assets/icons/sword.png"}]})");
    p.file("assets/data/bad.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"},
        {"name":"drop","type":"row","table":"loot","default":""},{"name":"icon","type":"asset","assetType":"texture"},
        {"name":"prefab","type":"asset","assetType":"prefab"}],
        "rows":[{"id":"orc","hp":4},{"id":"elf","hp":3,"drop":"glas","icon":"assets/none.png","prefab":"prefabs/none.prefab.json"}]})");
    p.file("assets/data/cell.table.json",
           R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"}],
        "rows":[{"id":"orc","hp":"many"}]})");
    const ValidationReport r = validate_project(p.dir);
    for (const auto& e : r.errors) {
        CHECK_MESSAGE(e.file != "assets/data/good.table.json", e.to_string());
        CHECK_MESSAGE(e.file != "assets/data/loot.table.json", e.to_string());
    }
    const ValidationIssue* hp = find(r.errors, "assets/data/cell.table.json", "hp");
    REQUIRE(hp);
    CHECK(hp->pointer == "/rows/0/hp");
    const ValidationIssue* row = find(r.errors, "assets/data/bad.table.json", "'glas'");
    REQUIRE(row);
    CHECK(row->pointer == "/rows/1/drop");
    CHECK(row->message.find("row 'elf'") != std::string::npos);
    CHECK(row->hint.find("glass") != std::string::npos);  // did you mean
    CHECK(find(r.errors, "assets/data/bad.table.json", "asset not found: 'assets/none.png'"));
    CHECK(find(r.errors, "assets/data/bad.table.json", "prefabs/none.prefab.json"));
}

TEST_CASE("validate: a table whose asset is of another kind, a table that is not JSON, two tables with one name") {
    Project p;
    p.file("assets/sound.wav", "x");
    p.file("assets/data/a.table.json",
           R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"icon","type":"asset","assetType":"texture"}],
        "rows":[{"id":"a","icon":"assets/sound.wav"}]})");
    p.file("assets/data/broken.table.json", "{ nope");
    p.file("assets/x/Dup.table.json", kLoot);
    p.file("assets/y/dup.table.json", kLoot);
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.errors, "assets/data/a.table.json", "audio file"));
    CHECK(find(r.errors, "assets/data/broken.table.json", ""));
    const bool collision = find(r.errors, "assets/y/dup.table.json", "same file name") ||
                           find(r.errors, "assets/x/Dup.table.json", "same file name");
    CHECK(collision);
}

TEST_CASE("export refuses a game whose tables have errors") {
    Project p;
    p.file("assets/data/bad.table.json",
           R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"}],
        "rows":[{"id":"orc","hp":"many"}]})");
    ExportOptions o;
    o.projectDir = p.dir;
    o.platform = "linux";
    o.outDir = p.tmp.sub("out");
    auto r = export_project(o);  // a plan does not run the table check (the editor repeats it); the export does
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("data tables") != std::string::npos);
    CHECK(r.error().message.find("/rows/0/hp") != std::string::npos);
}

TEST_CASE("project.export dryRun checks the data tables like the export does") {
    Project p;
    p.file("assets/data/bad.table.json",
           R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"}],
        "rows":[{"id":"orc","hp":"many"}]})");
    ExportOptions o;
    o.projectDir = p.dir;
    o.platform = "linux";
    o.outDir = p.tmp.sub("out");
    SecretScanResult scan;
    auto r = plan_export_with_scan(o, scan);  // what the dryRun of project.export calls
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("data tables") != std::string::npos);
    CHECK(r.error().message.find("/rows/0/hp") != std::string::npos);
    auto plan = plan_export(o);  // the plan of the editor does not run the check
    CHECK((plan.ok() || plan.error().message.find("data tables") == std::string::npos));
}

TEST_CASE("validate: a localized cell with no translation key in a language other than the default is a warning, never "
          "an error") {
    Project p;
    auto project = parse_json(fs::read_text(p.dir + "/factoria.json").value());
    REQUIRE(project.ok());
    (*project)["localization"] = Json{{"defaultLanguage", "en"}, {"languages", Json::array({"en", "es"})}};
    p.file("factoria.json", project->dump(2));
    p.file("locales/en.json", R"({"$name":"English"})");
    p.file("locales/es.json", R"({"$name":"Espanol","data":{"items":{"sword":{"name":"Espada"}}}})");
    p.file("assets/data/items.table.json",
           R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"name","type":"text","localized":true},
        {"name":"tips","type":"list","of":{"type":"text"},"localized":true}],
        "rows":[{"id":"sword","name":"Sword","tips":[]},{"id":"potion","name":"Potion","tips":["Drink"]}]})");
    const ValidationReport r = validate_project(p.dir);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file != "assets/data/items.table.json", e.to_string());
    const ValidationIssue* name = find(r.warnings, "assets/data/items.table.json", "data.items.potion.name");
    REQUIRE(name);
    CHECK(name->message.find("'es'") != std::string::npos);
    CHECK(find(r.warnings, "assets/data/items.table.json", "data.items.potion.tips.1"));
    CHECK_FALSE(find(r.warnings, "assets/data/items.table.json", "data.items.sword.name"));  // translated
}
