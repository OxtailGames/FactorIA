// data.* authoring commands (tools/authoring/src/data_commands.cpp): create, set, add, remove, rename_row, import_csv, export_csv,
// check and restore, with their atomic writes, refusals and undo payloads (docs/DATA_TABLES.md, section 9).
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/table.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Data Commands Test",
  "id": "com.example.datacommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kLocProject = R"({
  "format": "factoria.project/1",
  "name": "Data Commands Loc Test",
  "id": "com.example.datacommandsloc",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 },
  "localization": { "defaultLanguage": "en", "languages": ["en", "es"] }
})";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const char* project = kProject) {
        dir = fs::make_temp_dir("fa_datacmd_test").value();
        put("factoria.json", project);
        put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::string get(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
    bool has(const std::string& rel) const { return stdfs::exists(dir / rel); }
};

struct Fixture {
    TempProject p;
    Engine e;
    explicit Fixture(const char* project = kProject) : p(project) {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    CommandResult call(const char* cmd, Json args) { return e.commands().call(cmd, args); }
    // loot (a plain table) and items (price, a `row` list into loot).
    void tables() {
        p.put("assets/data/loot.table.json",
              R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"glass"},{"id":"gold"}]})");
        p.put("assets/data/items.table.json", R"({
  "format": 1,
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "price", "type": "int", "min": 0, "default": 10 },
    { "name": "drops", "type": "list", "of": { "type": "row", "table": "loot" } },
    { "name": "sell", "type": "computed", "result": "number", "expr": "price * 2" },
    { "name": "tag", "type": "text", "unique": true }
  ],
  "rows": [
    { "id": "sword", "price": 120, "drops": ["glass"], "tag": "a" },
    { "id": "potion", "price": 25, "drops": ["glass", "gold"], "tag": "b" }
  ]
})");
    }
};

Json items_cell(const Fixture& f, const std::string& row, const std::string& column) {
    auto doc = parse_table(*parse_json(f.p.get("assets/data/items.table.json")), "items");
    REQUIRE(doc.ok());
    auto cell = table_cell(**doc, *(*doc)->find_row(row), column);
    REQUIRE(cell.ok());
    return *cell;
}

}  // namespace

TEST_CASE("data.create writes a canonical table, refuses a second one and its undo deletes it") {
    Fixture f;
    Json args =
        Json::object({{"path", "assets/data/items.table.json"},
                      {"columns", Json::parse(R"([{"name":"id","type":"id"},{"name":"price","type":"int","min":0}])")},
                      {"rows", Json::parse(R"([{"id":"sword","price":120}])")}});
    auto r = f.call("data.create", args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["name"] == "items");
    CHECK(r.result["rows"] == 1);
    const std::string text = f.p.get("assets/data/items.table.json");
    CHECK(text.find("\"price\": 120") != std::string::npos);

    auto again = f.call("data.create", args);
    CHECK_FALSE(again.ok);
    CHECK(f.p.get("assets/data/items.table.json") == text);

    auto bad = Json::object({{"path", "assets/data/bad.table.json"},
                             {"columns", Json::parse(R"([{"name":"id","type":"id"},{"name":"price","type":"int"}])")},
                             {"rows", Json::parse(R"([{"id":"a","price":"10"}])")}});
    auto refused = f.call("data.create", bad);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error["message"].get<std::string>().find("/rows/0/price") != std::string::npos);
    CHECK_FALSE(f.p.has("assets/data/bad.table.json"));

    auto elsewhere = f.call("data.create", Json{{"path", "data/x.table.json"}, {"columns", bad["columns"]}});
    CHECK_FALSE(elsewhere.ok);  // not under assets/

    auto undo = f.call("data.restore", r.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK_FALSE(f.p.has("assets/data/items.table.json"));
    auto redo = f.call("data.restore", undo.result["undo"]["args"]);
    REQUIRE(redo.ok);
    CHECK(f.p.get("assets/data/items.table.json") == text);
}

TEST_CASE("data.create refuses a second file with the same name in another folder") {
    Fixture f;
    f.tables();
    auto r = f.call("data.create", Json{{"path", "assets/other/items.table.json"},
                                        {"columns", Json::parse(R"([{"name":"id","type":"id"}])")}});
    CHECK_FALSE(r.ok);
    CHECK_FALSE(f.p.has("assets/other/items.table.json"));
}

TEST_CASE("data.set changes one cell or a batch, clears with null, refuses a bad value and writes nothing") {
    Fixture f;
    f.tables();
    auto r = f.call("data.set", Json{{"table", "items"}, {"row", "sword"}, {"column", "price"}, {"value", 150}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(items_cell(f, "sword", "price") == 150);
    CHECK(items_cell(f, "sword", "sell") == 300);

    const std::string before = f.p.get("assets/data/items.table.json");
    auto bad = f.call("data.set", Json{{"table", "items"}, {"row", "sword"}, {"column", "price"}, {"value", "cheap"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("/rows/0/price") != std::string::npos);
    CHECK(f.p.get("assets/data/items.table.json") == before);

    auto computed = f.call("data.set", Json{{"table", "items"}, {"row", "sword"}, {"column", "sell"}, {"value", 1}});
    CHECK_FALSE(computed.ok);
    auto noRow = f.call("data.set", Json{{"table", "items"}, {"row", "swrod"}, {"column", "price"}, {"value", 1}});
    CHECK_FALSE(noRow.ok);
    CHECK(noRow.error["message"].get<std::string>().find("sword") != std::string::npos);  // did you mean
    auto dangling =
        f.call("data.set",
               Json{{"table", "items"}, {"row", "sword"}, {"column", "drops"}, {"value", Json::parse(R"(["glas"])")}});
    CHECK_FALSE(dangling.ok);
    CHECK(f.p.get("assets/data/items.table.json") == before);

    auto both = f.call("data.set", Json{{"table", "items"}, {"row", "sword"}, {"cells", Json::array()}});
    CHECK_FALSE(both.ok);

    auto batch = f.call("data.set", Json{{"table", "assets/data/items.table.json"},
                                         {"cells", Json::parse(R"([{"row":"sword","column":"price","value":null},
                                                                   {"row":"potion","column":"price","value":30}])")}});
    REQUIRE_MESSAGE(batch.ok, batch.error.dump());
    CHECK(batch.result["changed"] == 2);
    CHECK(items_cell(f, "sword", "price") == 10);  // cleared: the default
    CHECK(items_cell(f, "potion", "price") == 30);

    auto undo = f.call("data.restore", batch.result["undo"]["args"]);
    REQUIRE(undo.ok);
    CHECK(items_cell(f, "sword", "price") == 150);
}

TEST_CASE("data.add inserts after a row and refuses duplicates and unknown references") {
    Fixture f;
    f.tables();
    auto r = f.call("data.add",
                    Json{{"table", "items"},
                         {"after", "sword"},
                         {"rows", Json::parse(R"([{"id":"axe","price":80,"tag":"c"},{"id":"bow","tag":"d"}])")}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    auto doc = parse_table(*parse_json(f.p.get("assets/data/items.table.json")), "items");
    REQUIRE(doc.ok());
    CHECK((*doc)->rows[0].id == "sword");
    CHECK((*doc)->rows[1].id == "axe");
    CHECK((*doc)->rows[2].id == "bow");
    CHECK((*doc)->rows[3].id == "potion");

    const std::string before = f.p.get("assets/data/items.table.json");
    CHECK_FALSE(f.call("data.add", Json{{"table", "items"}, {"row", Json{{"id", "axe"}}}}).ok);  // duplicate id
    CHECK_FALSE(f.call("data.add", Json{{"table", "items"},
                                        {"row", Json{{"id", "mace"}, {"drops", Json::parse(R"(["nothing"])")}}}})
                    .ok);
    CHECK_FALSE(f.call("data.add", Json{{"table", "items"}, {"row", Json{{"price", 1}}}}).ok);  // no id
    CHECK(f.p.get("assets/data/items.table.json") == before);
}

TEST_CASE("data.remove refuses rows other tables refer to, lists them, and force removes them") {
    Fixture f;
    f.tables();
    auto r = f.call("data.remove", Json{{"table", "loot"}, {"row", "glass"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("items") != std::string::npos);
    REQUIRE(r.error.contains("data"));
    CHECK(r.error["data"]["count"] == 2);
    CHECK(f.p.get("assets/data/loot.table.json").find("glass") != std::string::npos);

    auto ok = f.call("data.remove", Json{{"table", "items"}, {"rows", Json::parse(R"(["potion"])")}});
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    auto still = f.call("data.remove", Json{{"table", "loot"}, {"row", "gold"}});
    REQUIRE_MESSAGE(still.ok, still.error.dump());  // only potion pointed at it
    auto forced = f.call("data.remove", Json{{"table", "loot"}, {"row", "glass"}, {"force", true}});
    REQUIRE_MESSAGE(forced.ok, forced.error.dump());
    CHECK(forced.result["dangling"].size() == 1);
    auto check = f.call("data.check", Json::object());
    REQUIRE(check.ok);
    CHECK(check.result["ok"] == false);
    auto undo = f.call("data.restore", forced.result["undo"]["args"]);
    REQUIRE(undo.ok);
    CHECK(f.p.get("assets/data/loot.table.json").find("glass") != std::string::npos);
}

TEST_CASE("data.rename_row updates the references of other tables and of its own") {
    Fixture f;
    f.tables();
    auto r = f.call("data.rename_row", Json{{"table", "loot"}, {"row", "glass"}, {"to", "crystal"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["references"] == 2);
    CHECK(f.p.get("assets/data/loot.table.json").find("crystal") != std::string::npos);
    CHECK(f.p.get("assets/data/items.table.json").find("crystal") != std::string::npos);
    CHECK(f.p.get("assets/data/items.table.json").find("glass") == std::string::npos);
    CHECK(f.call("data.check", Json::object()).result["ok"] == true);

    CHECK_FALSE(f.call("data.rename_row", Json{{"table", "loot"}, {"row", "gold"}, {"to", "crystal"}}).ok);  // taken
    CHECK_FALSE(f.call("data.rename_row", Json{{"table", "loot"}, {"row", "gold"}, {"to", "a.b"}}).ok);      // bad id

    auto undo = f.call("data.restore", r.result["undo"]["args"]);
    REQUIRE(undo.ok);
    CHECK(f.p.get("assets/data/items.table.json").find("glass") != std::string::npos);
    CHECK(f.p.get("assets/data/loot.table.json").find("crystal") == std::string::npos);
}

TEST_CASE("data.export_csv and data.import_csv round trip, merge by id, and refuse duplicates of unique columns") {
    Fixture f;
    f.tables();
    auto ex = f.call("data.export_csv", Json{{"table", "items"}, {"file", "design/items.csv"}});
    REQUIRE_MESSAGE(ex.ok, ex.error.dump());
    CHECK(ex.result["columns"].size() == 4);  // computed left out
    CHECK(f.p.get("design/items.csv").find("sword") != std::string::npos);
    CHECK_FALSE(f.call("data.export_csv", Json{{"table", "items"}, {"file", "design/items.txt"}}).ok);

    const std::string before = f.p.get("assets/data/items.table.json");
    f.p.put("design/all.csv", "id,price,tag\nsword,500,x\naxe,70,y\n");
    auto replaced =
        f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/all.csv"}, {"mode", "replace"}});
    REQUIRE_MESSAGE(replaced.ok, replaced.error.dump());
    CHECK(replaced.result["rows"] == 2);
    CHECK(f.p.get("assets/data/items.table.json").find("potion") == std::string::npos);
    f.p.put("assets/data/items.table.json", before);

    f.p.put("design/new.csv", "id,price\nsword,500\naxe,70\n");
    auto merge = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/new.csv"}, {"mode", "merge"}});
    REQUIRE_MESSAGE(merge.ok, merge.error.dump());
    CHECK(merge.result["updated"] == 1);
    CHECK(merge.result["added"] == 1);
    CHECK(items_cell(f, "sword", "price") == 500);
    CHECK(items_cell(f, "sword", "tag") == "a");    // not in the CSV: kept
    CHECK(items_cell(f, "potion", "price") == 25);  // not in the CSV: kept
    CHECK(items_cell(f, "axe", "price") == 70);
}

TEST_CASE("data.import_csv refuses duplicates in a unique column and bad cells; nothing is written") {
    Fixture f;
    f.tables();
    const std::string before = f.p.get("assets/data/items.table.json");
    f.p.put("design/dup.csv", "id,tag\na1,same\na2,same\n");
    auto dup = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/dup.csv"}, {"mode", "replace"}});
    CHECK_FALSE(dup.ok);
    // names both lines, before anything is written
    const std::string dupMessage = dup.error["message"].get<std::string>();
    CHECK_MESSAGE(dupMessage.find("line 3") != std::string::npos, dupMessage);
    CHECK_MESSAGE(dupMessage.find("line 2") != std::string::npos, dupMessage);
    CHECK_MESSAGE(dupMessage.find("tag") != std::string::npos, dupMessage);
    f.p.put("design/bad.csv", "id,price\na1,abc\n");
    auto bad = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/bad.csv"}, {"mode", "merge"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("line 2") != std::string::npos);
    f.p.put("design/col.csv", "id,pric\na1,3\n");
    auto col = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/col.csv"}, {"mode", "merge"}});
    CHECK_FALSE(col.ok);
    CHECK_MESSAGE(col.error.dump().find("price") != std::string::npos, col.error.dump());
    CHECK(f.p.get("assets/data/items.table.json") == before);
}

TEST_CASE("data.check lists problems with file, pointer, row and column; two files with one name are an error") {
    Fixture f;
    f.tables();
    f.p.put("assets/data/bad.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"},
        {"name":"loot","type":"row","table":"loot","default":""},{"name":"icon","type":"asset","assetType":"texture"}],
        "rows":[{"id":"orc","hp":5,"loot":"gold"},{"id":"elf","hp":3,"loot":"mud","icon":"assets/none.png"}]})");
    f.p.put("assets/data/cell.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"hp","type":"int"}],
        "rows":[{"id":"orc","hp":"many"}]})");
    auto r = f.call("data.check", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["ok"] == false);
    bool badValue = false, unknownRow = false, missingAsset = false;
    for (const Json& e : r.result["errors"]) {
        if (e["pointer"] == "/rows/0/hp") badValue = e["row"] == "orc" && e["column"] == "hp";
        if (e["code"] == "unknown-row") unknownRow = e["row"] == "elf";
        if (e["code"] == "asset-not-found") missingAsset = e["pointer"] == "/rows/1/icon";
    }
    CHECK(badValue);
    CHECK(unknownRow);
    CHECK(missingAsset);

    f.p.put("assets/data2/loot.table.json",
            R"({"format":1,"name":"loot2","columns":[{"name":"id","type":"id"}],"rows":[]})");
    auto all = f.call("data.check", Json::object());
    REQUIRE(all.ok);
    bool collision = false;
    for (const Json& e : all.result["errors"]) collision = collision || e["code"] == "stem-collision";
    CHECK(collision);
    auto byStem = f.call("data.check", Json{{"table", "loot"}});
    CHECK_FALSE(byStem.ok);  // ambiguous: names both files
    CHECK(byStem.error["message"].get<std::string>().find("assets/data2/loot.table.json") != std::string::npos);
    CHECK(byStem.error["message"].get<std::string>().find("assets/data/loot.table.json") != std::string::npos);
    CHECK_FALSE(f.call("data.check", Json{{"table", "itemz"}}).ok);
}

TEST_CASE("data.check finds a texture column that holds a sound; data.restore only writes tables and csv files") {
    Fixture f;
    f.p.put("assets/a.wav", "x");
    f.p.put("assets/data/t.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"icon","type":"asset","assetType":"texture"}],
        "rows":[{"id":"a","icon":"assets/a.wav"}]})");
    auto r = f.call("data.check", Json{{"table", "t"}});
    REQUIRE(r.ok);
    REQUIRE(r.result["errors"].size() == 1);
    CHECK(r.result["errors"][0]["code"] == "asset-kind");
    auto bad = f.call("data.restore", Json{{"files", Json::parse(R"([{"path":"factoria.json","text":"{}"}])")}});
    CHECK_FALSE(bad.ok);
}

TEST_CASE("the data.* commands declare their capabilities: only data.check is read-only") {
    Fixture f;
    for (const char* name : {"data.create", "data.set", "data.add", "data.remove", "data.rename_row", "data.import_csv",
                             "data.export_csv", "data.restore", "data.check"}) {
        const CommandInfo* info = f.e.commands().info(name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK_MESSAGE(info->capabilitiesDeclared, name);
        CHECK_MESSAGE(info->readOnly == (std::string(name) == "data.check"), name);
    }
}

TEST_CASE("data.remove force: a row of the same table that points at a removed row is left pointing at nothing") {
    Fixture f;
    f.p.put("assets/data/tree.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"parent","type":"row","table":"tree","default":""}],
        "rows":[{"id":"root"},{"id":"leaf","parent":"root"}]})");
    CHECK_FALSE(f.call("data.remove", Json{{"table", "tree"}, {"row", "root"}}).ok);
    auto r = f.call("data.remove", Json{{"table", "tree"}, {"row", "root"}, {"force", true}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["dangling"].size() == 1);
    CHECK(f.p.get("assets/data/tree.table.json").find("\"root\"") != std::string::npos);  // leaf's parent
}

TEST_CASE("data.remove and data.rename_row warn about tables that do not parse; replace counts by id") {
    Fixture f;
    f.tables();
    f.p.put("assets/data/broken.table.json", "{ nope");
    auto r = f.call("data.rename_row", Json{{"table", "loot"}, {"row", "glass"}, {"to", "crystal"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result.contains("warnings"));
    CHECK(r.result["warnings"][0].get<std::string>().find("broken.table.json") != std::string::npos);
    f.p.put("design/rep.csv", "id,price,tag\nsword,500,x\naxe,70,y\n");
    auto rep = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/rep.csv"}, {"mode", "replace"}});
    REQUIRE_MESSAGE(rep.ok, rep.error.dump());
    CHECK(rep.result["added"] == 1);
    CHECK(rep.result["updated"] == 1);
    CHECK(rep.result["removed"] == 1);
}

TEST_CASE(
    "data.import_csv reads a BOM and CRLF; merge keeps columns the CSV lacks and an empty cell takes the default") {
    Fixture f;
    f.tables();
    f.p.put("design/m.csv", "\xEF\xBB\xBFid,price\r\nsword,\r\npotion,77\r\n");
    auto r = f.call("data.import_csv", Json{{"table", "items"}, {"file", "design/m.csv"}, {"mode", "merge"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["updated"] == 2);
    CHECK(items_cell(f, "sword", "price") == 10);  // empty cell: the default
    CHECK(items_cell(f, "potion", "price") == 77);
    CHECK(items_cell(f, "sword", "tag") == "a");  // column not in the CSV
    // the export's undo puts a BOM file back with its BOM
    f.p.put("design/out.csv", "\xEF\xBB\xBFold\r\n");
    auto ex = f.call("data.export_csv", Json{{"table", "items"}, {"file", "design/out.csv"}});
    REQUIRE_MESSAGE(ex.ok, ex.error.dump());
    auto undo = f.call("data.restore", ex.result["undo"]["args"]);
    REQUIRE_MESSAGE(undo.ok, undo.error.dump());
    CHECK(f.p.get("design/out.csv") == "\xEF\xBB\xBFold\r\n");
}

// ---------------------------------------------------------------------------------------------------- schema commands --

namespace {

// weapons (id, damage) and enemies (id, weapon -> weapons, power = weapon.damage * 2, hp, double = hp * 2).
void schema_tables(Fixture& f) {
    f.p.put("assets/data/weapons.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"damage","type":"int","default":1}],"rows":[{"id":"axe","damage":7},{"id":"bow"}]})");
    f.p.put("assets/data/enemies.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"weapon","type":"row","table":"weapons","default":""},{"name":"hp","type":"int","default":10},
        {"name":"power","type":"computed","result":"number","expr":"weapon.damage * 2"},
        {"name":"double","type":"computed","result":"number","expr":"hp * 2"}],
        "rows":[{"id":"orc","weapon":"axe","hp":30},{"id":"imp"}]})");
}

}  // namespace

TEST_CASE("data.add_column gives existing rows the default, checks computed expressions, refuses a required one; undo "
          "is exact") {
    Fixture f;
    f.tables();
    const std::string before = f.p.get("assets/data/items.table.json");
    auto r = f.call("data.add_column", Json{{"table", "items"},
                                            {"column", Json{{"name", "weight"}, {"type", "number"}, {"default", 2.5}}},
                                            {"after", "price"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["index"] == 2);
    CHECK(items_cell(f, "sword", "weight") == 2.5);
    // invalidate: the engine's own data.get sees it with no step
    auto got = f.call("data.get", Json{{"table", "items"}, {"row", "sword"}, {"column", "weight"}});
    REQUIRE_MESSAGE(got.ok, got.error.dump());
    CHECK(got.result["value"] == 2.5);
    auto comp = f.call(
        "data.add_column",
        Json{{"table", "items"},
             {"column", Json{{"name", "w2"}, {"type", "computed"}, {"result", "number"}, {"expr", "weight * 2"}}}});
    REQUIRE_MESSAGE(comp.ok, comp.error.dump());
    CHECK_FALSE(f.call("data.add_column",
                       Json{{"table", "items"},
                            {"column",
                             Json{{"name", "w3"}, {"type", "computed"}, {"result", "number"}, {"expr", "wieght * 2"}}}})
                    .ok);
    CHECK_FALSE(
        f.call("data.add_column", Json{{"table", "items"}, {"column", Json{{"name", "weight"}, {"type", "int"}}}}).ok);
    const std::string mid = f.p.get("assets/data/items.table.json");
    auto req = f.call("data.add_column", Json{{"table", "items"},
                                              {"column", Json{{"name", "must"}, {"type", "int"}, {"required", true}}}});
    REQUIRE_FALSE(req.ok);
    CHECK(req.error["data"]["issues"].size() == 2);  // one per row
    CHECK(f.p.get("assets/data/items.table.json") == mid);
    REQUIRE(f.call("data.restore", comp.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/items.table.json").find("w2") == std::string::npos);
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/items.table.json") == before);
}

TEST_CASE("data.set_column lists the cells that do not fit; convert converts what converts; undo is exact") {
    Fixture f;
    f.tables();
    const std::string before = f.p.get("assets/data/items.table.json");
    auto bad = f.call("data.set_column", Json{{"table", "items"}, {"column", "price"}, {"spec", Json{{"max", 100}}}});
    REQUIRE_FALSE(bad.ok);
    REQUIRE(bad.error["data"]["cells"].size() == 1);
    CHECK(bad.error["data"]["cells"][0]["row"] == "sword");
    CHECK(bad.error["data"]["cells"][0]["pointer"] == "/rows/0/price");
    CHECK(bad.error["data"]["cells"][0]["why"].is_string());
    CHECK(f.p.get("assets/data/items.table.json") == before);
    // a range that fits, then int -> number
    auto ok = f.call("data.set_column", Json{{"table", "items"}, {"column", "price"}, {"spec", Json{{"max", 500}}}});
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    // int -> number keeps everything
    auto num =
        f.call("data.set_column",
               Json{{"table", "items"}, {"column", "price"}, {"spec", Json{{"type", "number"}}}, {"convert", true}});
    REQUIRE_MESSAGE(num.ok, num.error.dump());
    CHECK(f.call("data.check", Json::object()).result["ok"] == true);
    REQUIRE(f.call("data.restore", num.result["undo"]["args"]).ok);
    const std::string afterRange = f.p.get("assets/data/items.table.json");
    REQUIRE(f.call("data.restore", ok.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/items.table.json") == before);
    CHECK(afterRange != before);
    // the id column keeps its type
    CHECK_FALSE(
        f.call("data.set_column", Json{{"table", "items"}, {"column", "id"}, {"spec", Json{{"type", "text"}}}}).ok);
}

TEST_CASE("data.set_column converts a whole number to text and a whole float to an int; the rest still refuses") {
    Fixture f;
    f.p.put("assets/data/t.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"a","type":"number"},
        {"name":"b","type":"int"}],"rows":[{"id":"x","a":3,"b":4},{"id":"y","a":2.5,"b":5}]})");
    auto toInt = f.call("data.set_column", Json{{"table", "t"}, {"column", "a"}, {"spec", Json{{"type", "int"}}}});
    REQUIRE_FALSE(toInt.ok);  // 2.5 does not convert
    REQUIRE(toInt.error["data"]["cells"].size() == 1);
    CHECK(toInt.error["data"]["cells"][0]["row"] == "y");
    auto toText = f.call("data.set_column",
                         Json{{"table", "t"}, {"column", "b"}, {"spec", Json{{"type", "text"}}}, {"convert", true}});
    REQUIRE_MESSAGE(toText.ok, toText.error.dump());
    CHECK(toText.result["converted"] == 2);
    CHECK(f.p.get("assets/data/t.table.json").find("\"b\": \"4\"") != std::string::npos);
}

TEST_CASE("data.rename_column rewrites rows, own and other tables' expressions in one write; undo is exact") {
    Fixture f;
    schema_tables(f);
    auto r = f.call("data.rename_column", Json{{"table", "weapons"}, {"column", "damage"}, {"to", "dmg"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["expressions"] == 1);
    CHECK(r.result["updated"].size() == 2);
    CHECK(f.p.get("assets/data/weapons.table.json").find("\"dmg\": 7") != std::string::npos);
    CHECK(f.p.get("assets/data/enemies.table.json").find("weapon.dmg * 2") != std::string::npos);
    CHECK(f.call("data.check", Json::object()).result["ok"] == true);
    auto power = f.call("data.get", Json{{"table", "enemies"}, {"row", "orc"}, {"column", "power"}});
    REQUIRE_MESSAGE(power.ok, power.error.dump());
    CHECK(power.result["value"] == 14);
    // own expression: hp -> health
    auto own = f.call("data.rename_column", Json{{"table", "enemies"}, {"column", "hp"}, {"to", "health"}});
    REQUIRE_MESSAGE(own.ok, own.error.dump());
    CHECK(f.p.get("assets/data/enemies.table.json").find("health * 2") != std::string::npos);
    CHECK_FALSE(f.call("data.rename_column", Json{{"table", "enemies"}, {"column", "health"}, {"to", "weapon"}}).ok);
    // the id column can be renamed and stays the id
    REQUIRE(f.call("data.rename_column", Json{{"table", "weapons"}, {"column", "id"}, {"to", "name"}}).ok);
    CHECK(f.call("data.check", Json::object()).result["ok"] == true);
}

TEST_CASE("data.rename_column undo restores both tables byte for byte") {
    Fixture f;
    schema_tables(f);
    const std::string weaponsBefore = f.p.get("assets/data/weapons.table.json");
    const std::string enemiesBefore = f.p.get("assets/data/enemies.table.json");
    auto r = f.call("data.rename_column", Json{{"table", "weapons"}, {"column", "damage"}, {"to", "dmg"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/weapons.table.json") == weaponsBefore);
    CHECK(f.p.get("assets/data/enemies.table.json") == enemiesBefore);
}

TEST_CASE("data.remove_column refuses while a computed column reads it, force breaks other tables only, the id stays") {
    Fixture f;
    schema_tables(f);
    const std::string weaponsBefore = f.p.get("assets/data/weapons.table.json");
    auto same = f.call("data.remove_column", Json{{"table", "enemies"}, {"column", "hp"}});
    REQUIRE_FALSE(same.ok);
    CHECK(same.error["data"]["count"] == 1);
    CHECK(same.error["data"]["uses"][0]["column"] == "double");
    CHECK_FALSE(f.call("data.remove_column", Json{{"table", "enemies"}, {"column", "hp"}, {"force", true}}).ok);
    auto other = f.call("data.remove_column", Json{{"table", "weapons"}, {"column", "damage"}});
    REQUIRE_FALSE(other.ok);
    CHECK(other.error["data"]["uses"][0]["table"] == "enemies");
    CHECK(f.p.get("assets/data/weapons.table.json") == weaponsBefore);
    auto forced = f.call("data.remove_column", Json{{"table", "weapons"}, {"column", "damage"}, {"force", true}});
    REQUIRE_MESSAGE(forced.ok, forced.error.dump());
    CHECK(forced.result["broken"].size() == 1);
    CHECK(f.p.get("assets/data/weapons.table.json").find("damage") == std::string::npos);
    CHECK_FALSE(f.call("data.check", Json::object()).result["ok"].get<bool>());
    REQUIRE(f.call("data.restore", forced.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/weapons.table.json") == weaponsBefore);
    CHECK(f.call("data.check", Json::object()).result["ok"] == true);
    CHECK_FALSE(f.call("data.remove_column", Json{{"table", "weapons"}, {"column", "id"}}).ok);
    auto plain = f.call("data.remove_column", Json{{"table", "enemies"}, {"column", "double"}});
    REQUIRE_MESSAGE(plain.ok, plain.error.dump());
    auto hp = f.call("data.remove_column", Json{{"table", "enemies"}, {"column", "hp"}});
    REQUIRE_MESSAGE(hp.ok, hp.error.dump());
    CHECK(f.p.get("assets/data/enemies.table.json").find("\"hp\"") == std::string::npos);
}

TEST_CASE("data.move_column reorders the schema only, keeps the id first, refuses a computed column before its input") {
    Fixture f;
    f.tables();
    const std::string before = f.p.get("assets/data/items.table.json");
    auto r = f.call("data.move_column", Json{{"table", "items"}, {"column", "tag"}, {"after", "id"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["index"] == 1);
    auto doc = parse_table(*parse_json(f.p.get("assets/data/items.table.json")), "items");
    REQUIRE(doc.ok());
    CHECK((*doc)->columns[1].name == "tag");
    CHECK(items_cell(f, "sword", "price") == 120);
    CHECK_FALSE(f.call("data.move_column", Json{{"table", "items"}, {"column", "id"}, {"to", 2}}).ok);
    CHECK_FALSE(f.call("data.move_column", Json{{"table", "items"}, {"column", "tag"}, {"to", 0}}).ok);
    CHECK_FALSE(f.call("data.move_column", Json{{"table", "items"}, {"column", "tag"}}).ok);
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("assets/data/items.table.json") == before);
}

TEST_CASE("data writes tell the engine at once: data.get sees a data.set and a data.restore with no step") {
    Fixture f;
    f.tables();
    auto get = [&] { return f.call("data.get", Json{{"table", "items"}, {"row", "sword"}, {"column", "price"}}); };
    REQUIRE(get().ok);
    CHECK(get().result["value"] == 120);
    auto set = f.call("data.set", Json{{"table", "items"}, {"row", "sword"}, {"column", "price"}, {"value", 7}});
    REQUIRE(set.ok);
    CHECK(get().result["value"] == 7);
    REQUIRE(f.call("data.restore", set.result["undo"]["args"]).ok);
    CHECK(get().result["value"] == 120);
}

namespace {

const char* kLocItems =
    R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"name","type":"text","localized":true}],
    "rows":[{"id":"sword","name":"Sword"},{"id":"potion","name":"Potion"}]})";

}  // namespace

TEST_CASE("localization keys move with rename_row and rename_column, in every language file, and undo restores them") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    const std::string es = R"({"data":{"items":{"sword":{"name":"Espada"},"potion":{"name":"Pocion"}}}})";
    f.p.put("locales/es.json", es);
    f.p.put("locales/en.json", R"({"$name":"English"})");
    auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["localizationKeys"] == 1);
    auto moved = parse_json(f.p.get("locales/es.json"));
    REQUIRE(moved.ok());
    CHECK((*moved)["data"]["items"]["blade"]["name"] == "Espada");
    CHECK_FALSE((*moved)["data"]["items"].contains("sword"));
    CHECK(f.p.get("locales/en.json") == R"({"$name":"English"})");  // not touched
    auto col = f.call("data.rename_column", Json{{"table", "items"}, {"column", "name"}, {"to", "title"}});
    REQUIRE_MESSAGE(col.ok, col.error.dump());
    CHECK(col.result["localizationKeys"] == 2);  // blade and potion
    moved = parse_json(f.p.get("locales/es.json"));
    CHECK((*moved)["data"]["items"]["blade"]["title"] == "Espada");
    CHECK((*moved)["data"]["items"]["potion"]["title"] == "Pocion");
    REQUIRE(f.call("data.restore", col.result["undo"]["args"]).ok);
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("locales/es.json") == es);
    CHECK(f.p.get("assets/data/items.table.json").find("sword") != std::string::npos);
    // a stale key at the destination refuses and writes nothing
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Espada"},"blade":{"name":"Vieja"}}}})");
    const std::string tableBefore = f.p.get("assets/data/items.table.json");
    auto clash = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    CHECK_FALSE(clash.ok);
    CHECK(f.p.get("assets/data/items.table.json") == tableBefore);
}

TEST_CASE("data.remove and data.remove_column list the translation keys they leave as orphanKeys") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Espada"}}}})");
    auto rm = f.call("data.remove", Json{{"table", "items"}, {"row", "sword"}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    REQUIRE(rm.result.contains("orphanKeys"));
    CHECK(rm.result["orphanKeys"][0]["key"] == "data.items.sword.name");
    CHECK(rm.result["orphanKeys"][0]["languages"][0] == "es");
    CHECK(f.p.get("locales/es.json").find("Espada") != std::string::npos);  // left in place
    auto rc = f.call("data.remove_column", Json{{"table", "items"}, {"column", "name"}});
    REQUIRE_MESSAGE(rc.ok, rc.error.dump());
    CHECK_FALSE(rc.result.contains("orphanKeys"));  // no row has a key any more
}

TEST_CASE(
    "data.check warns missing-localization per cell and language, capped; data.restore takes language files only") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Espada"}}}})");
    f.p.put("locales/en.json", "{}");
    auto c = f.call("data.check", Json::object());
    REQUIRE_MESSAGE(c.ok, c.error.dump());
    CHECK(c.result["ok"] == true);
    int missing = 0;
    for (const Json& w : c.result["warnings"])
        if (w["code"] == "missing-localization") {
            ++missing;
            CHECK(w["message"].get<std::string>().find("'es'") != std::string::npos);  // never the default language
        }
    CHECK(missing == 1);  // potion.name
    CHECK(c.result["missingLocalization"] == 1);
    // a table with many rows is capped, with the count
    Json rows = Json::array();
    for (int i = 0; i < 130; ++i) rows.push_back(Json{{"id", "r" + std::to_string(i)}, {"name", "n"}});
    f.p.put("assets/data/many.table.json",
            Json{{"format", 1},
                 {"columns", Json::array({Json{{"name", "id"}, {"type", "id"}},
                                          Json{{"name", "name"}, {"type", "text"}, {"localized", true}}})},
                 {"rows", rows}}
                .dump());
    auto m = f.call("data.check", Json{{"table", "many"}});
    REQUIRE(m.ok);
    CHECK(m.result["missingLocalization"] == 130);
    CHECK(m.result["warnings"].size() == 101);
    // restore: a language of the project yes, others no
    CHECK(f.call("data.restore", Json{{"files", Json::parse(R"([{"path":"locales/es.json","text":"{}"}])")}}).ok);
    CHECK_FALSE(f.call("data.restore", Json{{"files", Json::parse(R"([{"path":"locales/fr.json","text":"{}"}])")}}).ok);
    CHECK_FALSE(
        f.call("data.restore", Json{{"files", Json::parse(R"([{"path":"locales/es.json","text":"nope"}])")}}).ok);
    CHECK_FALSE(
        f.call("data.restore", Json{{"files", Json::parse(R"([{"path":"locales/x/es.json","text":"{}"}])")}}).ok);
}

TEST_CASE("the schema commands declare their capabilities") {
    Fixture f;
    for (const char* name :
         {"data.add_column", "data.set_column", "data.rename_column", "data.remove_column", "data.move_column"}) {
        const CommandInfo* info = f.e.commands().info(name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK_MESSAGE(info->capabilitiesDeclared, name);
        CHECK_MESSAGE(!info->readOnly, name);
    }
}

// ------------------------------------------------------------------------------------ language files in any key form --

namespace {

Json locale_json(const Fixture& f, const char* tag) {
    auto j = parse_json(f.p.get(std::string("locales/") + tag + ".json"));
    REQUIRE(j.ok());
    return *j;
}

}  // namespace

TEST_CASE("a flat language file moves its keys flat; a mixed one keeps each key's own form; undo is byte-exact") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    const std::string es =
        R"({"$name":"Español","data.items.sword.name":"Espada","data":{"items.potion.name":"Pocion"}})";
    f.p.put("locales/es.json", es);
    auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["localizationKeys"] == 1);
    Json now = locale_json(f, "es");
    CHECK(now["data.items.blade.name"] == "Espada");  // flat stays flat
    CHECK_FALSE(now.contains("data.items.sword.name"));
    CHECK_FALSE(now.contains("data.items.blade"));
    auto col = f.call("data.rename_column", Json{{"table", "items"}, {"column", "name"}, {"to", "title"}});
    REQUIRE_MESSAGE(col.ok, col.error.dump());
    CHECK(col.result["localizationKeys"] == 2);
    now = locale_json(f, "es");
    CHECK(now["data.items.blade.title"] == "Espada");
    CHECK(now["data"]["items.potion.title"] == "Pocion");  // the half-nested key stays where it was written
    CHECK(now["data"].size() == 1);
    REQUIRE(f.call("data.restore", col.result["undo"]["args"]).ok);
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("locales/es.json") == es);
}

TEST_CASE("a row id in the middle of a half-nested key moves the key to the new place") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Espada"}},"items.potion.name":"Pocion"}})");
    auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    Json now = locale_json(f, "es");
    CHECK(now["data"]["items"]["blade"]["name"] == "Espada");
    CHECK_FALSE(now["data"]["items"].contains("sword"));
    CHECK(now["data"]["items.potion.name"] == "Pocion");
}

TEST_CASE(
    "flat and mixed language files: a taken destination refuses, orphanKeys and missing-localization see the keys") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/en.json", "{}");
    f.p.put("locales/es.json", R"({"data.items.sword.name":"Espada","data":{"items.blade":{"name":"Vieja"}}})");
    const std::string tableBefore = f.p.get("assets/data/items.table.json");
    auto clash = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    CHECK_FALSE(clash.ok);
    CHECK(f.p.get("assets/data/items.table.json") == tableBefore);
    // the flat key is a translation: only potion misses one
    auto c = f.call("data.check", Json::object());
    REQUIRE(c.ok);
    CHECK(c.result["missingLocalization"] == 1);
    auto rm = f.call("data.remove", Json{{"table", "items"}, {"row", "sword"}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    REQUIRE(rm.result.contains("orphanKeys"));
    CHECK(rm.result["orphanKeys"][0]["key"] == "data.items.sword.name");
    CHECK(rm.result["orphanKeys"][0]["languages"][0] == "es");
}

TEST_CASE("a language file keeps its byte-order mark and its CRLF line ends through a rename, and undo is byte-exact") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    const std::string es = "\xEF\xBB\xBF{\r\n  \"data\": {\r\n    \"items\": {\r\n      \"sword\": {\"name\": "
                           "\"Espada\"}\r\n    }\r\n  }\r\n}\r\n";
    f.p.put("locales/es.json", es);
    auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["localizationKeys"] == 1);
    const std::string now = f.p.get("locales/es.json");
    CHECK(now.rfind("\xEF\xBB\xBF{", 0) == 0);
    CHECK(now.find("\r\n") != std::string::npos);
    std::size_t lone = 0;
    for (std::size_t i = 0; i < now.size(); ++i)
        if (now[i] == '\n' && (i == 0 || now[i - 1] != '\r')) ++lone;
    CHECK(lone == 0);
    CHECK(now.find("blade") != std::string::npos);
    REQUIRE(f.call("data.restore", r.result["undo"]["args"]).ok);
    CHECK(f.p.get("locales/es.json") == es);
}

TEST_CASE("data.set_column that stops a column being localized lists its translations as orphanKeys") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Espada"}}}})");
    auto r =
        f.call("data.set_column", Json{{"table", "items"}, {"column", "name"}, {"spec", Json{{"localized", nullptr}}}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result.contains("orphanKeys"));
    CHECK(r.result["orphanKeys"][0]["key"] == "data.items.sword.name");
    CHECK(r.result["orphanKeyCount"] == 1);
}

TEST_CASE("data.set_column that turns a localized column into another type lists its translations as orphanKeys") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json",
            R"({"format":1,"columns":[{"name":"id","type":"id"},{"name":"name","type":"text","localized":true}],
    "rows":[{"id":"sword"},{"id":"potion"}]})");
    f.p.put("locales/es.json", R"({"data":{"items":{"sword":{"name":"Siete"}}}})");
    auto t = f.call("data.set_column", Json{{"table", "items"}, {"column", "name"}, {"spec", Json{{"type", "int"}}}});
    REQUIRE_MESSAGE(t.ok, t.error.dump());
    REQUIRE(t.result.contains("orphanKeys"));  // an int is no longer read through the locale
    CHECK(t.result["orphanKeys"][0]["key"] == "data.items.sword.name");
    CHECK(t.result["orphanKeyCount"] == 1);
}

TEST_CASE("a table with no localized column never reads the language files, so a broken one is no warning there") {
    Fixture f(kLocProject);
    f.tables();
    f.p.put("locales/es.json", "{ not json");
    auto sc = f.call("data.set_column", Json{{"table", "items"}, {"column", "price"}, {"spec", Json{{"min", 1}}}});
    REQUIRE_MESSAGE(sc.ok, sc.error.dump());
    CHECK_FALSE(sc.result.contains("warnings"));
    auto rc = f.call("data.remove_column", Json{{"table", "items"}, {"column", "tag"}});
    REQUIRE_MESSAGE(rc.ok, rc.error.dump());
    CHECK_FALSE(rc.result.contains("warnings"));
    auto rm = f.call("data.remove", Json{{"table", "items"}, {"row", "sword"}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK_FALSE(rm.result.contains("warnings"));
}

TEST_CASE("data.check {table} reports two tables with one name whichever of the two files is asked") {
    Fixture f;
    f.tables();
    f.p.put("assets/data/other.table.json",
            R"({"format":1,"name":"loot","columns":[{"name":"id","type":"id"}],"rows":[]})");
    for (const char* asked : {"loot", "other"}) {
        auto r = f.call("data.check", Json{{"table", asked}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        bool found = false;
        for (const Json& e : r.result["errors"]) found = found || e["code"] == "duplicate-name";
        CHECK_MESSAGE(found, asked);
        CHECK_MESSAGE(r.result["ok"] == false, asked);
    }
    auto none = f.call("data.check", Json{{"table", "items"}});  // a table with no part in it
    REQUIRE(none.ok);
    CHECK(none.result["ok"] == true);
}

TEST_CASE(
    "data.export_csv refuses a file that exists and is not UTF-8 (its undo could not be kept) and writes nothing") {
    Fixture f;
    f.tables();
    const std::string legacy = "id;name\n"
                               "caf\xE9;1\n";  // Windows-1252: not valid UTF-8
    f.p.put("design/items.csv", legacy);
    auto r = f.call("data.export_csv", Json{{"table", "items"}, {"file", "design/items.csv"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("not UTF-8") != std::string::npos);
    CHECK(f.p.get("design/items.csv") == legacy);
    // data.restore of such a file is refused for the same reason
    auto rs =
        f.call("data.restore", Json{{"files", Json::array({Json{{"path", "design/items.csv"}, {"text", "id\n"}}})}});
    CHECK_FALSE(rs.ok);
    CHECK(f.p.get("design/items.csv") == legacy);
}

TEST_CASE("data.restore takes the extension .json exactly: locales/es.JSON is not a language file") {
    Fixture f(kLocProject);  // no locales/es.json yet: a file system that folds case must not map the path onto one
    auto r = f.call("data.restore", Json{{"files", Json::array({Json{{"path", "locales/es.JSON"}, {"text", "{}"}}})}});
    CHECK_FALSE(r.ok);
    CHECK_FALSE(f.p.has("locales/es.json"));
    CHECK(f.call("data.restore", Json{{"files", Json::array({Json{{"path", "locales/es.json"}, {"text", "{}"}}})}}).ok);
}

TEST_CASE("a language file that cannot be used is a warning in data.check and never fails a remove that was written") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    f.p.put("locales/es.json", "{ not json");
    auto c = f.call("data.check", Json::object());
    REQUIRE_MESSAGE(c.ok, c.error.dump());
    bool warned = false;
    for (const Json& w : c.result["warnings"]) warned = warned || w["code"] == "locale-unreadable";
    CHECK(warned);
    auto rm = f.call("data.remove", Json{{"table", "items"}, {"row", "sword"}});
    REQUIRE_MESSAGE(rm.ok, rm.error.dump());
    CHECK(rm.result.contains("undo"));
    CHECK(rm.result.contains("warnings"));
    // a rename needs the file: it refuses and writes nothing
    const std::string table = f.p.get("assets/data/items.table.json");
    auto rn = f.call("data.rename_row", Json{{"table", "items"}, {"row", "potion"}, {"to", "elixir"}});
    CHECK_FALSE(rn.ok);
    CHECK(f.p.get("assets/data/items.table.json") == table);
}

TEST_CASE("a change whose undo data.restore could not take is refused before anything is written") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    const std::string big =
        R"({"data":{"items":{"sword":{"name":"Espada"}}},"pad":")" + std::string(9u * 1024 * 1024, 'x') + "\"}";
    f.p.put("locales/es.json", big);
    const std::string table = f.p.get("assets/data/items.table.json");
    auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("8 MiB") != std::string::npos);
    CHECK(f.p.get("assets/data/items.table.json") == table);
    CHECK(f.p.get("locales/es.json") == big);
}

TEST_CASE("data.restore refuses a language file by a path that leaves locales/ and by a tag in another case") {
    Fixture f(kLocProject);
    f.p.put("locales/es.json", "{}");
    for (const char* path : {"locales/../x.json", "locales/es.JSON.bak", "locales/../locales/fr.json"}) {
        Json files = Json::array({Json{{"path", path}, {"text", "{}"}}});
        auto r = f.call("data.restore", Json{{"files", files}});
        CHECK_MESSAGE(!r.ok, std::string(path));
    }
    CHECK_FALSE(f.p.has("x.json"));
    // another case of the tag: refused where paths are case-sensitive; where the file system folds case it is the same file, and
    // never a second one
    f.call("data.restore", Json{{"files", Json::array({Json{{"path", "locales/ES.json"}, {"text", "{}"}}})}});
    int files = 0;
    for (const auto& e : stdfs::directory_iterator(f.p.dir / "locales")) files += e.is_regular_file() ? 1 : 0;
    CHECK(files == 1);
}

#ifndef _WIN32
TEST_CASE("a language file that cannot be written puts the table back (nothing is half applied)") {
    Fixture f(kLocProject);
    f.p.put("assets/data/items.table.json", kLocItems);
    const std::string es = R"({"data":{"items":{"sword":{"name":"Espada"}}}})";
    f.p.put("locales/es.json", es);
    const std::string table = f.p.get("assets/data/items.table.json");
    stdfs::permissions(f.p.dir / "locales", stdfs::perms::owner_read | stdfs::perms::owner_exec);
    // running as root ignores the mode: then there is nothing to test here
    bool writable = false;
    {
        std::ofstream probe(f.p.dir / "locales" / "probe", std::ios::binary);
        writable = probe.good();
    }
    if (!writable) {
        auto r = f.call("data.rename_row", Json{{"table", "items"}, {"row", "sword"}, {"to", "blade"}});
        CHECK_FALSE(r.ok);
        CHECK(f.p.get("assets/data/items.table.json") == table);
        CHECK(f.p.get("locales/es.json") == es);
    }
    stdfs::permissions(f.p.dir / "locales", stdfs::perms::owner_all);
}
#endif

TEST_CASE("a few thousand localized rows in three languages rename and check without a linear search per key") {
    const char* project = R"({
      "format": "factoria.project/1", "name": "Perf", "id": "com.example.perf",
      "mainScene": "scenes/main.scene.json",
      "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
      "physics": { "fixedHz": 60, "pixelsPerMeter": 100 },
      "localization": { "defaultLanguage": "en", "languages": ["en", "es", "fr"] }
    })";
    Fixture f(project);
    const int n = 3000;
    Json rows = Json::array();
    Json items = Json::object();
    Json flat = Json::object();
    for (int i = 0; i < n; ++i) {
        const std::string id = "r" + std::to_string(i);
        rows.push_back(Json{{"id", id}, {"name", "n" + id}});
        items[id] = Json{{"name", "t" + id}};
        flat["data.things." + id + ".name"] = "t" + id;
    }
    f.p.put("assets/data/things.table.json",
            Json{{"format", 1},
                 {"columns", Json::array({Json{{"name", "id"}, {"type", "id"}},
                                          Json{{"name", "name"}, {"type", "text"}, {"localized", true}}})},
                 {"rows", rows}}
                .dump());
    f.p.put("locales/en.json", "{}");
    f.p.put("locales/es.json", Json{{"data", Json{{"things", items}}}}.dump());
    f.p.put("locales/fr.json", flat.dump());
    auto c = f.call("data.check", Json{{"table", "things"}});
    REQUIRE_MESSAGE(c.ok, c.error.dump());
    CHECK_FALSE(c.result.contains("missingLocalization"));
    auto r = f.call("data.rename_column", Json{{"table", "things"}, {"column", "name"}, {"to", "title"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["localizationKeys"] == 2 * n);
    CHECK(locale_json(f, "es")["data"]["things"]["r2999"]["title"] == "tr2999");
    CHECK(locale_json(f, "fr")["data.things.r5.title"] == "tr5");
    c = f.call("data.check", Json{{"table", "things"}});
    REQUIRE(c.ok);
    CHECK_FALSE(c.result.contains("missingLocalization"));
}
