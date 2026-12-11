// The typed rows of the data tables in types/factoria.d.ts (`factoria api --dts --project`, table_typings in
// fa/authoring/table_check.h): one entry per table, sorted, a table that does not parse skipped with a comment.
#include <doctest.h>

#include <filesystem>

#include "fa/authoring/table_check.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct RootGuard {
    stdfs::path saved = fs::project_root();
    ~RootGuard() { fs::set_project_root(saved); }
};

TableFile table_file(const std::string& path, const std::string& json) {
    TableFile f;
    f.path = path;
    auto parsed = parse_json(json, path);
    REQUIRE(parsed.ok());
    auto doc = parse_table(*parsed, path);
    if (doc.ok()) f.doc = *doc;
    return f;
}

const char* kItems = R"({"format":1,"name":"items","doc":"Things the player owns.","columns":[
  {"name":"id","type":"id"},
  {"name":"label","type":"text","localized":true,"doc":"Shown */ in the shop"},
  {"name":"price","type":"int","min":0},
  {"name":"rarity","type":"enum","values":["common","rare"]},
  {"name":"stackable","type":"bool"},
  {"name":"drops","type":"list","of":{"type":"row","table":"loot"}},
  {"name":"levels","type":"list","of":{"type":"enum","values":["a","b"]}},
  {"name":"sell","type":"computed","result":"number","expr":"price * 2"},
  {"name":"tag","type":"computed","result":"text","expr":"label"}],
  "rows":[{"id":"sword","label":"Sword","price":3,"rarity":"rare","drops":[],"levels":[]}]})";
const char* kLoot = R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"glass"}]})";

}  // namespace

TEST_CASE("table typings: a typed row per table, sorted by name, columns in file order") {
    const std::string text = table_typings_text({table_file("assets/b/loot.table.json", kLoot),
                                                 table_file("assets/a/items.table.json", kItems)});
    CHECK(text.find("declare module \"factoria\" {\n  export interface DataTableRows {\n") != std::string::npos);
    const std::size_t items = text.find("    items: {\n");
    const std::size_t loot = text.find("    loot: {\n");
    REQUIRE(items != std::string::npos);
    REQUIRE(loot != std::string::npos);
    CHECK(items < loot);
    CHECK(text.find("/** Things the player owns. */") != std::string::npos);
    CHECK(text.find("      id: string;\n") != std::string::npos);
    CHECK(text.find("      label: string;\n") != std::string::npos);
    CHECK(text.find("      price: number;\n") != std::string::npos);
    CHECK(text.find("      rarity: \"common\" | \"rare\";\n") != std::string::npos);
    CHECK(text.find("      stackable: boolean;\n") != std::string::npos);
    CHECK(text.find("      drops: string[];\n") != std::string::npos);
    CHECK(text.find("      levels: (\"a\" | \"b\")[];\n") != std::string::npos);
    CHECK(text.find("      sell: number;\n") != std::string::npos);
    CHECK(text.find("      tag: string;\n") != std::string::npos);
    CHECK(text.find("Shown * / in the shop") != std::string::npos);  // a doc cannot end its comment
    // the order of the files does not matter
    CHECK(text == table_typings_text({table_file("assets/a/items.table.json", kItems),
                                      table_file("assets/b/loot.table.json", kLoot)}));
}

TEST_CASE("table typings: a table that does not parse and a second table with a taken name are skipped with a comment") {
    const std::string text = table_typings_text({table_file("assets/bad.table.json", R"({"format":1,"columns":[]})"),
                                                 table_file("assets/a/loot.table.json", kLoot),
                                                 table_file("assets/z/other.table.json",
                                                            R"({"format":1,"name":"loot","columns":[{"name":"id","type":"id"}],"rows":[]})")});
    CHECK(text.find("// skipped: assets/bad.table.json does not parse") != std::string::npos);
    CHECK(text.find("// skipped: assets/z/other.table.json has the table name 'loot' that assets/a/loot.table.json already has.") !=
          std::string::npos);
    CHECK(text.find("    loot: {\n") != std::string::npos);
    CHECK(text.find("bad: {") == std::string::npos);
    CHECK(table_typings_text({}).empty());
    // only skipped files: no empty module declaration
    CHECK(table_typings_text({table_file("assets/bad.table.json", R"({"format":1,"columns":[]})")}).find("declare module") ==
          std::string::npos);
}

TEST_CASE("table typings: export_typescript of a project appends them; a project with no table gets the plain text") {
    testing::TempDir tmp;
    RootGuard guard;
    REQUIRE(create_project(tmp.str(), "2d-empty", {}).ok());
    fs::set_project_root(tmp.str());
    EngineConfig cfg;
    cfg.projectDir = tmp.str();
    cfg.graphics = false;
    cfg.headless = true;
    cfg.audioDevice = false;
    cfg.hotReload = false;
    cfg.memoryStorage = true;
    cfg.platformBackend = "fake";
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    const std::string plain = export_typescript(engine.scripts());
    CHECK(export_typescript(engine.scripts(), tmp.str()) == plain);
    REQUIRE(fs::write_text(tmp.str() + "/assets/data/loot.table.json", kLoot).ok());
    const std::string typed = export_typescript(engine.scripts(), tmp.str());
    CHECK(typed.rfind(plain, 0) == 0);
    CHECK(typed.find("    loot: {\n      id: string;\n    };\n") != std::string::npos);
    CHECK(typed.find(tmp.str()) == std::string::npos);  // no path of this machine
    CHECK(typed == export_typescript(engine.scripts(), tmp.str()));
    engine.shutdown();
}
