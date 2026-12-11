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

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_datacmd_test").value();
        put("factoria.json", kProject);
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
    Fixture() {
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
