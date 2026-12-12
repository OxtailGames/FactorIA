// data.list, data.get and data.query (the read side of the data tables, docs/DATA_TABLES.md) and the `data` script API, headless.
// This executable does not link fa_authoring, so its Engine has exactly the commands of the player. Hot reload: a table edited on
// disk is read again, "data.reloaded" reaches the scripts, and a version with an error keeps the old rows.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <thread>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"  // data_file_look
#include "fa/scene/table.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"JSON({
  "format": "factoria.project/1", "name": "Data Test", "id": "com.example.data", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "localization": { "defaultLanguage": "en", "languages": ["en", "es"] }
})JSON";

const char* kScene =
    R"JSON({ "format": "factoria.scene/1", "entities": [ { "id": "cam", "components": { "Camera": {} } } ] })JSON";

const char* kLoot = R"JSON({
  "format": 1, "name": "loot", "doc": "What enemies drop.",
  "columns": [ { "name": "id", "type": "id" }, { "name": "chance", "type": "number", "default": 0.5 } ],
  "rows": [ { "id": "glass", "chance": 0.25 }, { "id": "gold" } ]
})JSON";

const char* kItems = R"JSON({
  "format": 1, "name": "items", "doc": "Everything the player can carry.",
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "name", "type": "text", "localized": true, "required": true },
    { "name": "price", "type": "int", "min": 0, "default": 10 },
    { "name": "rarity", "type": "enum", "values": ["common", "rare", "epic"], "default": "common" },
    { "name": "drop", "type": "row", "table": "loot", "default": "" },
    { "name": "tags", "type": "list", "of": { "type": "text" } },
    { "name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)" },
    { "name": "dropChance", "type": "computed", "result": "number", "expr": "drop.chance" }
  ],
  "rows": [
    { "id": "sword", "name": "Iron sword", "price": 120, "drop": "glass", "tags": ["weapon", "metal"] },
    { "id": "potion", "name": "Potion", "price": 25, "rarity": "rare", "drop": "gold" },
    { "id": "gem", "name": "Gem", "price": 500, "rarity": "epic", "drop": "gold" },
    { "id": "stick", "name": "Stick", "price": 1, "drop": "gold" }
  ]
})JSON";

struct Project {
    stdfs::path dir;
    Engine engine;

    Project() {
        dir = fs::make_temp_dir("fa_data_cmd_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", kScene);
        put("assets/data/loot.table.json", kLoot);
        put("assets/data/items.table.json", kItems);
        put("locales/en.json", R"({ "$name": "English" })");
        put("locales/es.json",
            R"({ "$name": "Espanol", "data": { "items": { "sword": { "name": "Espada de hierro" } } } })");
    }
    ~Project() {
        engine.shutdown();
        clear_table_cache();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    // Writes the file with a time of its own, so a second write is never mistaken for the first (file times step ~15 ms on Windows).
    void rewrite(const std::string& rel, const std::string& text, int secondsAhead) const {
        put(rel, text);
        stdfs::last_write_time(dir / rel, stdfs::file_time_type::clock::now() + std::chrono::seconds(secondsAhead));
    }
    void start(bool hot = false) {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = hot;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    CommandResult run(const char* name, const std::string& args) {
        return engine.commands().call(name, Json::parse(args));
    }
    Json ok(const char* name, const std::string& args) {
        auto r = run(name, args);
        REQUIRE_MESSAGE(r.ok, name << " " << args << ": " << r.error.dump());
        return r.result;
    }
    std::string error(const char* name, const std::string& args) {
        auto r = run(name, args);
        REQUIRE_MESSAGE(!r.ok, name << " " << args << " should fail");
        return r.error["message"].get<std::string>() + " | " + r.error.value("hint", std::string());
    }
    // What `code` evaluates to (script.eval answers {"value": ...}).
    Json js(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        REQUIRE_MESSAGE(r.ok, code << ": " << r.error.dump());
        return r.result.contains("value") ? r.result["value"] : Json();
    }
};

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("data commands: documented, closed and registered") {
    Project p;
    p.start();
    for (const char* name : {"data.list", "data.get", "data.query"}) {
        INFO(name);
        const CommandInfo* info = p.engine.commands().info(name);
        REQUIRE(info != nullptr);
        CHECK(has(info->description, "Example"));
        CHECK(info->readOnly);
        CHECK(info->inputSchema["additionalProperties"] == false);
        for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), it.key());
    }
}

TEST_CASE("data.list: the tables of the project, then the ids of one") {
    Project p;
    p.start();
    const Json all = p.ok("data.list", "{}");
    REQUIRE(all["count"] == 2);
    CHECK(all["tables"][0]["name"] == "items");  // the order of the files
    CHECK(all["tables"][0]["path"] == "assets/data/items.table.json");
    CHECK(all["tables"][0]["rows"] == 4);
    CHECK(all["tables"][0]["doc"] == "Everything the player can carry.");
    CHECK(all["tables"][0]["columns"][2] == Json::parse(R"({"name":"price","type":"int"})"));
    CHECK(all["tables"][1]["name"] == "loot");

    const Json ids = p.ok("data.list", R"({"table":"items"})");
    CHECK(ids["ids"] == Json::parse(R"(["sword","potion","gem","stick"])"));
    CHECK(ids["count"] == 4);

    const std::string err = p.error("data.list", R"({"table":"itms"})");
    CHECK(has(err, "no table named 'itms'"));
    CHECK(has(err, "items"));  // "did you mean" and the list of tables
    CHECK(has(err, "loot"));
}

TEST_CASE("data.get: a row with computed columns, one cell, a reference followed by name") {
    Project p;
    p.start();
    const Json row = p.ok("data.get", R"({"table":"items","row":"sword"})")["row"];
    CHECK(row["name"] == "Iron sword");
    CHECK(row["price"] == 120);
    CHECK(row["rarity"] == "common");  // the default of a missing cell
    CHECK(row["drop"] == "glass");
    CHECK(row["tags"] == Json::parse(R"(["weapon","metal"])"));
    CHECK(row["sellPrice"] == 48);     // computed
    CHECK(row["dropChance"] == 0.25);  // computed through a row column into another table
    CHECK(p.ok("data.get", R"({"table":"items","row":"potion"})")["row"]["dropChance"] ==
          0.5);  // the other table's default

    const Json cell = p.ok("data.get", R"({"table":"items","row":"sword","column":"sellPrice"})");
    CHECK(cell["value"] == 48);
    CHECK(cell["column"] == "sellPrice");
    CHECK(p.ok("data.get", R"({"table":"items","row":"nope","orNull":true})")["row"].is_null());
    // by the file's name too
    CHECK(p.ok("data.get", R"({"table":"loot","row":"glass","column":"chance"})")["value"] == 0.25);
}

TEST_CASE("data.get: a table, row or column that does not exist is an error that teaches") {
    Project p;
    p.start();
    std::string err = p.error("data.get", R"({"table":"items","row":"swrd"})");
    CHECK(has(err, "has no row 'swrd'"));
    CHECK(has(err, "sword"));
    err = p.error("data.get", R"({"table":"items","row":"sword","column":"prise"})");
    CHECK(has(err, "has no column 'prise'"));
    CHECK(has(err, "price"));
    err = p.error("data.get", R"({"table":"item","row":"sword"})");
    CHECK(has(err, "no table named 'item'"));
    CHECK(has(err, "items"));
    CHECK(has(p.error("data.get", R"({"table":"items"})"), "row"));  // `row` is required
}

TEST_CASE("data.query: where, sort and limit") {
    Project p;
    p.start();
    auto ids = [](const Json& r) {
        std::string out;
        for (const Json& row : r["rows"]) out += (out.empty() ? "" : ",") + row["id"].get<std::string>();
        return out;
    };
    CHECK(ids(p.ok("data.query", R"({"table":"items"})")) == "sword,potion,gem,stick");
    Json r = p.ok("data.query", R"({"table":"items","where":"price > 20 and rarity != 'epic'"})");
    CHECK(ids(r) == "sword,potion");
    CHECK(r["matched"] == 2);
    r = p.ok("data.query", R"({"table":"items","sort":"-price","limit":2})");
    CHECK(ids(r) == "gem,sword");
    CHECK(r["count"] == 2);
    CHECK(r["matched"] == 4);
    CHECK(ids(p.ok("data.query", R"({"table":"items","sort":["rarity","-price"]})")) ==
          "sword,stick,potion,gem");  // common, rare, epic
    CHECK(ids(p.ok("data.query", R"({"table":"items","where":"sellPrice >= 10"})")) ==
          "sword,potion,gem");  // a computed column
    CHECK(ids(p.ok("data.query", R"({"table":"items","where":"drop.chance < 0.3"})")) ==
          "sword");  // through a row column
    CHECK(ids(p.ok("data.query", R"({"table":"items","where":"price > 1000"})")).empty());
    CHECK(p.ok("data.query", R"({"table":"items","limit":0})")["rows"].empty());
}

TEST_CASE("data.query: a mistake in where or sort is found before any row is read") {
    Project p;
    p.start();
    std::string err = p.error("data.query", R"({"table":"items","where":"prise > 3"})");
    CHECK(has(err, "no column 'prise'"));
    CHECK(has(err, "price"));
    err = p.error("data.query", R"({"table":"items","where":"price >"})");
    CHECK(has(err, "not a valid expression"));
    err = p.error("data.query", R"({"table":"items","where":"tags == 'x'"})");
    CHECK(has(err, "list column"));
    err = p.error("data.query", R"({"table":"items","where":"price.x > 1"})");
    CHECK(has(err, "not a row column"));
    err = p.error("data.query", R"({"table":"items","sort":"prize"})");
    CHECK(has(err, "no column 'prize'"));
    CHECK(has(err, "price"));
}

TEST_CASE("data: localized text comes in the language in use, `raw` keeps the file's text") {
    Project p;
    p.start();
    CHECK(p.ok("data.get", R"({"table":"items","row":"sword","column":"name"})")["value"] == "Iron sword");
    p.ok("i18n.set_language", R"({"language":"es"})");
    CHECK(p.ok("data.get", R"({"table":"items","row":"sword","column":"name"})")["value"] == "Espada de hierro");
    CHECK(p.ok("data.get", R"({"table":"items","row":"sword"})")["row"]["name"] == "Espada de hierro");
    CHECK(p.ok("data.get", R"({"table":"items","row":"potion"})")["row"]["name"] ==
          "Potion");  // no translation: the file's text
    CHECK(p.ok("data.get", R"({"table":"items","row":"sword","raw":true})")["row"]["name"] == "Iron sword");
    CHECK(p.ok("data.query", R"({"table":"items","limit":1})")["rows"][0]["name"] == "Espada de hierro");
}

TEST_CASE("data: two files with the same table name are an error that names both") {
    Project p;
    p.put("assets/other/items.table.json", kLoot);  // stem "items", its `name` is "loot"
    p.start();
    const std::string err = p.error("data.get", R"({"table":"items","row":"sword"})");
    CHECK(has(err, "ambiguous"));
    CHECK(has(err, "assets/data/items.table.json"));
    CHECK(has(err, "assets/other/items.table.json"));
}

TEST_CASE("data: a table that cannot be read says where and why; the others still work") {
    Project p;
    p.put("assets/data/broken.table.json",
          R"({ "format": 1, "columns": [ { "name": "id", "type": "id" }, { "name": "n", "type": "int" } ],
                                              "rows": [ { "id": "a", "n": "ten" } ] })");
    p.start();
    const std::string err = p.error("data.get", R"({"table":"broken","row":"a"})");
    CHECK(has(err, "cannot be read"));
    CHECK(has(err, "assets/data/broken.table.json"));
    CHECK(has(err, "/rows/0/n"));  // the JSON pointer of the cell
    CHECK(has(err, "whole number"));
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
    const Json all = p.ok("data.list", "{}");
    bool saw = false;
    for (const Json& t : all["tables"])
        if (t["name"] == "broken") {
            saw = true;
            CHECK(t.contains("error"));
            CHECK_FALSE(t.contains("rows"));
        }
    CHECK(saw);
}

TEST_CASE("data: a table edited on disk is read again, sends data.reloaded, and a broken edit keeps the old rows") {
    Project p;
    p.start(true);  // hot reload on: the watcher polls every 0.25 s
    p.js("globalThis.reloaded = []; world.on('data.reloaded', (d) => reloaded.push(d.table + ':' + d.path));");
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
    p.engine.step(30);  // the watch snapshot is taken

    Json items = Json::parse(kItems);
    items["rows"][2]["price"] = 777;
    p.rewrite("assets/data/items.table.json", items.dump(), 30);
    p.engine.step(60);
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 777);
    CHECK(p.js("reloaded.join()") == "items:assets/data/items.table.json");

    // A version with an error: the old table keeps answering and no event is sent.
    items["rows"][2]["price"] = "ten";
    p.rewrite("assets/data/items.table.json", items.dump(), 60);
    p.engine.step(60);
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 777);
    CHECK(p.js("reloaded.length") == 1);
    const Json all = p.ok("data.list", "{}");
    CHECK(has(all["tables"][0].value("error", std::string()), "assets/data/items.table.json"));

    // Fixed again: read, announced.
    items["rows"][2]["price"] = 888;
    p.rewrite("assets/data/items.table.json", items.dump(), 90);
    p.engine.step(60);
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 888);
    CHECK(p.js("reloaded.length") == 2);

    // A new table file is found by its name; a removed one goes away.
    p.put("assets/data/extra.table.json",
          R"({ "format": 1, "columns": [ { "name": "id", "type": "id" } ], "rows": [ { "id": "x" } ] })");
    p.engine.step(60);
    CHECK(p.ok("data.list", R"({"table":"extra"})")["ids"] == Json::parse(R"(["x"])"));
    stdfs::remove(p.dir / "assets/data/extra.table.json");
    p.engine.step(60);
    CHECK(has(p.error("data.list", R"({"table":"extra"})"), "no table named 'extra'"));
}

TEST_CASE("data: without hot reload the commands still see an edit (the next call reads the file again)") {
    Project p;
    p.start(false);
    p.js("globalThis.reloaded = []; world.on('data.reloaded', (d) => reloaded.push(d.table));");
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
    for (int i = 0; i < 5; ++i) {  // files that did not change are not read, logged or announced again
        p.engine.step(1);
        p.ok("data.get", R"({"table":"items","row":"gem"})");
        p.ok("data.list", "{}");
    }
    CHECK(p.js("reloaded.length") == 0);
    Json items = Json::parse(kItems);
    items["rows"][2]["price"] = 42;
    p.rewrite("assets/data/items.table.json", items.dump(), 30);
    p.engine.step(1);  // a file is looked at once per frame
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 42);
    p.engine.step(1);  // the event reaches the script
    p.ok("data.get", R"({"table":"items","row":"gem"})");
    CHECK(p.js("reloaded.join()") == "items");
}

TEST_CASE("data: an engine that never ticks sees an edit after 200 ms, and invalidate_data_tables shows it at once") {
    Project p;
    p.start(false);
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
    Json items = Json::parse(kItems);
    items["rows"][2]["price"] = 42;
    p.rewrite("assets/data/items.table.json", items.dump(), 30);
    p.engine.invalidate_data_tables();  // what the write commands do: no wait for the next frame or the 200 ms
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 42);
    items["rows"][2]["price"] = 43;
    p.rewrite("assets/data/items.table.json", items.dump(), 60);
    // No step, no invalidation: real time alone brings the next look (a cache guard; 300 ms against the 200 of the guard)
    std::this_thread::sleep_for(std::chrono::milliseconds(300));
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 43);
}

TEST_CASE(
    "data: a computed column reads the other table's new rows (the tables a row column names are looked at too)") {
    Project p;
    p.start(false);
    CHECK(p.ok("data.get", R"({"table":"items","row":"potion","column":"dropChance"})")["value"] == 0.5);
    Json loot = Json::parse(kLoot);
    loot["rows"][1]["chance"] = 0.75;
    p.rewrite("assets/data/loot.table.json", loot.dump(), 30);
    p.engine.step(1);  // another frame: the files are due
    CHECK(p.ok("data.get", R"({"table":"items","row":"potion","column":"dropChance"})")["value"] == 0.75);
}

TEST_CASE("data: a file with no time that was read once is never asked about again (an APK asset)") {
    Project p;
    p.start(false);
    int calls = 0;
    Engine::Impl::DataFileProbe& probe = p.engine.runtime_impl().dataProbe;
    probe.noTimeAssets = true;  // the platform default on Android only
    probe.modified_time = [&](const std::string&) -> std::int64_t {
        ++calls;
        return -1;
    };
    probe.file_size = [&](const std::string&) -> std::int64_t {
        ++calls;
        return 10;
    };
    probe.exists = [&](const std::string&) {
        ++calls;
        return true;
    };
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);  // the first reads
    CHECK(p.ok("data.list", "{}")["tables"].size() == 2);
    const int afterFirst = calls;
    CHECK(afterFirst > 0);
    Json items = Json::parse(kItems);
    items["rows"][2]["price"] = 42;
    p.rewrite("assets/data/items.table.json", items.dump(), 30);
    for (int i = 0; i < 3; ++i) {
        p.engine.step(1);
        std::this_thread::sleep_for(std::chrono::milliseconds(250));  // every guard (frame, 200 ms) is due
        CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
        p.ok("data.query", R"({"table":"items"})");
        p.ok("data.list", R"({"table":"items"})");
    }
    CHECK(calls == afterFirst);  // no time, no size, no exists: nothing of the file system
}

TEST_CASE("data: a file name in capitals is a table too, and find compares the file's text") {
    Project p;
    p.put(
        "assets/data/Shop.TABLE.JSON",
        R"({ "format": 1, "name": "shop", "columns": [ { "name": "id", "type": "id" } ], "rows": [ { "id": "x" } ] })");
    p.start();
    CHECK(p.ok("data.list", R"({"table":"Shop"})")["ids"] == Json::parse(R"(["x"])"));
    p.ok("i18n.set_language", R"({"language":"es"})");
    CHECK(p.js("data.table('items').get('sword').name") == "Espada de hierro");
    CHECK(p.js("data.table('items').find('name', 'Iron sword').id") ==
          "sword");  // the file's text, like where and sort
}

TEST_CASE("data: what a look at a table file decides (an APK asset has no time and never changes)") {
    const std::int64_t s = 1'000'000'000LL, now = 1000 * s;
    DataFileStamp last;
    // Never read: read it. Not there: gone.
    CHECK(data_file_look(true, 5 * s, 10, now, last, true) == DataFileLook::Reread);
    CHECK(data_file_look(false, 5 * s, 10, now, last, true) == DataFileLook::Gone);
    last.read = true;
    last.mtime = 5 * s;
    last.size = 10;
    CHECK(data_file_look(true, 5 * s, 10, now, last, true) == DataFileLook::Unchanged);  // old and the same
    CHECK(data_file_look(true, 6 * s, 10, now, last, true) == DataFileLook::Reread);     // a new time
    CHECK(data_file_look(true, 5 * s, 11, now, last, true) == DataFileLook::Reread);     // a new size
    CHECK(data_file_look(false, 5 * s, 10, now, last, true) == DataFileLook::Gone);
    // Recent: compared by content until found equal once for that time.
    last.mtime = now - s / 2;
    CHECK(data_file_look(true, now - s / 2, 10, now, last, true) == DataFileLook::Reread);
    last.contentSeen = true;
    CHECK(data_file_look(true, now - s / 2, 10, now, last, true) == DataFileLook::Unchanged);
    // A time in the future (a file from another machine) is not compared forever.
    DataFileStamp future{true, now + 30 * s, 10, false};
    CHECK(data_file_look(true, now + 30 * s, 10, now, future, true) == DataFileLook::Unchanged);
    DataFileStamp nearFuture{true, now + s, 10, false};
    CHECK(data_file_look(true, now + s, 10, now, nearFuture, true) == DataFileLook::Reread);
    // No time (Android: fs::modified_time is -1 for every asset): present and read once = unchanged, however often it is asked.
    DataFileStamp apk{true, -1, 10, false};
    CHECK(data_file_look(true, -1, 10, now, apk, true) == DataFileLook::Unchanged);
    CHECK(data_file_look(true, -1, -1, now, apk, true) == DataFileLook::Unchanged);
    CHECK(data_file_look(true, -1, 10, now, DataFileStamp{}, true) == DataFileLook::Reread);  // the first read
    CHECK(data_file_look(false, -1, -1, now, apk, true) == DataFileLook::Gone);  // a real disappearance still drops it
    // Anywhere else a time of -1 on a present file is a stat that failed: every look reads it again.
    CHECK(data_file_look(true, -1, 10, now, apk, false) == DataFileLook::Reread);
    CHECK(data_file_look(true, -1, -1, now, apk, false) == DataFileLook::Reread);
    CHECK(data_file_look(false, -1, -1, now, apk, false) == DataFileLook::Gone);
}

TEST_CASE("data: on a desktop a file whose time cannot be read is looked at again") {
    Project p;
    p.start(false);
    Engine::Impl::DataFileProbe& probe = p.engine.runtime_impl().dataProbe;
    probe.noTimeAssets = false;
    // the stat fails (-1) while the file is there and has the same size as before
    probe.modified_time = [](const std::string&) -> std::int64_t { return -1; };
    probe.exists = [](const std::string&) { return true; };
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 500);
    Json items = Json::parse(kItems);
    items["rows"][2]["price"] = 501;  // the same size
    p.rewrite("assets/data/items.table.json", items.dump(), 30);
    p.engine.step(1);
    std::this_thread::sleep_for(std::chrono::milliseconds(250));
    CHECK(p.ok("data.get", R"({"table":"items","row":"gem","column":"price"})")["value"] == 501);
}

TEST_CASE("data script API: table handle, rows, query, find, column and the one-cell form") {
    Project p;
    p.start();
    CHECK(p.js("const t = data.table('items'); [t.name, t.count, t.ids().join(), t.has('gem'), "
               "t.has('nope')].join('|')") == "items|4|sword,potion,gem,stick|true|false");
    CHECK(p.js("data.table('items').get('sword').sellPrice") == 48);
    CHECK(p.js("data.table('items').get('nope')").is_null());
    CHECK(p.js("data.table('items').get('sword').tags.join()") == "weapon,metal");
    CHECK(p.js("data.table('items').rows().length") == 4);
    CHECK(p.js("data.table('items').find('rarity', 'rare').id") == "potion");
    CHECK(p.js("data.table('items').find('tags', ['weapon', 'metal']).id") == "sword");  // lists compare by content
    CHECK(p.js("data.table('items').find('rarity', 'nobody')").is_null());
    CHECK(p.js("data.table('items').where('price > 20').map((r) => r.id).join()") == "sword,potion,gem");
    CHECK(p.js("data.table('items').query({ sort: '-price', limit: 2 }).map((r) => r.id).join()") == "gem,sword");
    CHECK(p.js("data.table('items').column('price').join()") == "120,25,500,1");
    CHECK(p.js("data.get('items', 'gem', 'price')") == 500);
    CHECK(p.js("data.get('items', 'gem').rarity") == "epic");
    CHECK(p.js("data.tables().map((t) => t.name).join()") == "items,loot");
    // The reference of a row column is followed with the other table.
    CHECK(p.js("const i = data.table('items').get('sword'); data.table('loot').get(i.drop).chance") == 0.25);
}

TEST_CASE("data script API: mistakes throw with what to change") {
    Project p;
    p.start();
    auto fails = [&](const std::string& code) {
        auto r = p.engine.commands().call("script.eval", Json::object({{"code", code}}));
        REQUIRE_MESSAGE(!r.ok, code);
        return r.error.dump();
    };
    std::string e = fails("data.table('itms')");
    CHECK(has(e, "no table named 'itms'"));
    CHECK(has(e, "items"));
    e = fails("data.table(5)");
    CHECK(has(e, "name of a data table"));
    e = fails("data.table('items').find('prise', 3)");
    CHECK(has(e, "has no column"));
    CHECK(has(e, "price"));
    e = fails("data.table('items').column('nope')");
    CHECK(has(e, "has no column"));
    e = fails("data.table('items').where('prise > 1')");
    CHECK(has(e, "prise"));
    e = fails("data.get('items', 'swrd')");
    CHECK(has(e, "has no row 'swrd'"));
    e = fails("data.get('items', 'sword', 'prise')");
    CHECK(has(e, "price"));
    e = fails("data.table('items').get(3)");
    CHECK(has(e, "row's id"));
    e = fails("data.table('items').query([])");
    CHECK(has(e, "options is an object"));
}
