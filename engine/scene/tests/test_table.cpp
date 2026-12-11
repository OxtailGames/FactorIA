// Data tables (fa/scene/table.h, docs/DATA_TABLES.md): every column type valid and invalid, the messages with their pointers and
// hints, computed columns, references through the other tables, the printer, CSV, the schema file and the load cache.
#include <doctest.h>

#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/json_schema.h"
#include "fa/scene/table.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

Json items_json() {
    return Json::parse(R"J({
      "format": 1,
      "name": "items",
      "doc": "Everything the player can carry or sell.",
      "columns": [
        { "name": "id", "type": "id" },
        { "name": "name", "type": "text", "localized": true, "required": true, "doc": "Shown in the inventory." },
        { "name": "price", "type": "int", "min": 0, "max": 9999, "default": 10 },
        { "name": "weight", "type": "number", "min": 0, "default": 1 },
        { "name": "rarity", "type": "enum", "values": ["common", "rare", "epic"], "default": "common" },
        { "name": "stackable", "type": "bool", "default": false },
        { "name": "icon", "type": "asset", "assetType": "texture" },
        { "name": "tint", "type": "color", "default": "#ffffff" },
        { "name": "drops", "type": "list", "of": { "type": "row", "table": "loot" } },
        { "name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)" },
        { "name": "label", "type": "computed", "result": "text", "expr": "name + \" (\" + str(price) + \")\"" }
      ],
      "rows": [
        { "id": "sword", "name": "Iron sword", "price": 120, "weight": 3.5, "icon": "assets/icons/sword.png" },
        { "id": "potion", "name": "Potion", "price": 25, "stackable": true, "tint": "#FF3344", "drops": ["glass"] }
      ]
    })J");
}

Json loot_json() {
    return Json::parse(R"J({
      "format": 1, "name": "loot",
      "columns": [ { "name": "id", "type": "id" }, { "name": "value", "type": "int", "default": 3 },
                   { "name": "double", "type": "computed", "result": "number", "expr": "value * 2" },
                   { "name": "parent", "type": "row", "table": "loot", "default": "" },
                   { "name": "ratio", "type": "computed", "result": "number", "expr": "10 / value" } ],
      "rows": [ { "id": "glass" }, { "id": "gold", "value": 50, "parent": "glass" }, { "id": "zero", "value": 0 } ]
    })J");
}

std::shared_ptr<const TableDoc> must_parse(const Json& j, const char* file = "assets/data/items.table.json") {
    std::vector<TableIssue> issues;
    auto r = parse_table(j, file, &issues);
    std::string all;
    for (const TableIssue& i : issues) all += table_issue_text(i) + "\n";
    REQUIRE_MESSAGE(r.ok(), all);
    return *r;
}

std::vector<TableIssue> issues_of(const Json& j, const char* file = "assets/data/items.table.json") {
    std::vector<TableIssue> issues;
    auto r = parse_table(j, file, &issues);
    CHECK(r.ok() == issues.empty());
    return issues;
}

// The document must fail at `pointer` with `message` and `hint` inside the text.
void fails_at(const Json& j, const std::string& pointer, const std::string& message, const std::string& hint = {}) {
    const auto issues = issues_of(j);
    std::string all;
    for (const TableIssue& i : issues) {
        all += table_issue_text(i) + "\n";
        if (i.pointer == pointer && i.message.find(message) != std::string::npos &&
            (hint.empty() || i.hint.find(hint) != std::string::npos))
            return;
    }
    FAIL_CHECK("no issue at " << pointer << " with '" << message << "' / '" << hint << "'; got:\n" << all);
}

Json with_column(const Json& column) {
    Json j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"}], "rows": []})J");
    j["columns"].push_back(column);
    return j;
}
Json with_row(const Json& column, const Json& row) {
    Json j = with_column(column);
    j["rows"].push_back(row);
    return j;
}

TableSet set_of(std::initializer_list<std::shared_ptr<const TableDoc>> docs) {
    TableSet s;
    for (auto& d : docs) s.tables.push_back(d);
    return s;
}

}  // namespace

TEST_CASE("table: the document of the spec parses, defaults fill the cells and the lookups work") {
    auto doc = must_parse(items_json());
    CHECK(doc->name == "items");
    CHECK(doc->doc == "Everything the player can carry or sell.");
    REQUIRE(doc->columns.size() == 11);
    REQUIRE(doc->rows.size() == 2);
    CHECK(doc->column_index("price") == 2);
    CHECK(doc->column_index("nope") == -1);
    CHECK(doc->row_index("potion") == 1);
    CHECK(doc->row_index("nope") == -1);
    CHECK(doc->find_row("sword")->index == 0);
    CHECK(doc->find_column("rarity")->spec.values.size() == 3);
    // missing cells take the default or the zero; a color is stored in lower case
    CHECK((*table_cell(*doc, doc->rows[1], "rarity")) == "common");
    CHECK((*table_cell(*doc, doc->rows[1], "weight")) == 1);
    CHECK((*table_cell(*doc, doc->rows[1], "tint")) == "#ff3344");
    CHECK((*table_cell(*doc, doc->rows[0], "icon")) == "assets/icons/sword.png");
    CHECK((*table_cell(*doc, doc->rows[0], "drops")) == Json::array());
    // computed columns, in order, through table_row_json
    auto row = table_row_json(*doc, doc->rows[0]);
    REQUIRE(row.ok());
    CHECK((*row)["sellPrice"] == 48);
    CHECK((*row)["label"] == "Iron sword (120)");
    CHECK((*row)["id"] == "sword");
    CHECK(row->begin().key() == "id");
    // the name comes from the file when absent, and an error names the cell
    Json noName = items_json();
    noName.erase("name");
    CHECK(must_parse(noName, "assets/data/items.table.json")->name == "items");
    auto bad = table_cell(*doc, doc->rows[0], "pirce");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("price") != std::string::npos);
    CHECK(table_text_key("items", "sword", "name") == "data.items.sword.name");
    CHECK(table_text_key("items", "sword", "tags", 2) == "data.items.sword.tags.2");
}

TEST_CASE("table: the document and the format") {
    fails_at(Json::array(), "", "must be a JSON object");
    Json j = items_json();
    j["colums"] = Json::array();
    fails_at(j, "/colums", "unknown key", "columns");
    j = items_json();
    j.erase("format");
    fails_at(j, "/format", "missing `format`", "\"format\": 1");
    j = items_json();
    j["format"] = 2;
    fails_at(j, "/format", "newer engine", "Update FactorIA");
    j["format"] = "1";
    fails_at(j, "/format", "expected 1");
    j = items_json();
    j["name"] = "my items";
    fails_at(j, "/name", "is not a name");
    j = items_json();
    j.erase("name");
    auto issues = issues_of(j, "assets/data/my-items.table.json");
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/name");
    j = items_json();
    j.erase("columns");
    fails_at(j, "", "missing `columns`");
    j["columns"] = Json::array();
    fails_at(j, "/columns", "1 to 64 columns", "id column");
    // the error result names the file, the pointer and the count
    j = items_json();
    j["columns"][2]["min"] = 5;
    j["columns"][2]["max"] = 1;
    j["columns"][3]["bogus"] = 1;
    auto r = parse_table(j, "assets/data/items.table.json");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("assets/data/items.table.json /columns/2/min") != std::string::npos);
    CHECK(r.error().message.find("(and 1 more problem)") != std::string::npos);
}

TEST_CASE("table: the columns") {
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "integer"})J")), "/columns/1/type",
             "unknown column type", "int");
    fails_at(with_column(Json::parse(R"J({"name": "1x", "type": "int"})J")), "/columns/1/name", "not a name");
    fails_at(with_column(Json::parse(R"J({"type": "int"})J")), "/columns/1", "needs a `name`");
    fails_at(with_column(Json::parse(R"J({"name": "x"})J")), "/columns/1", "needs a `type`");
    fails_at(with_column(Json::parse(R"J(5)J")), "/columns/1", "must be an object");
    fails_at(with_column(Json::parse(R"J({"name": "id", "type": "int"})J")), "/columns/1/name", "already column 0");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "id"})J")), "/columns/1/type", "one id column");
    fails_at(with_column(Json::parse(R"J({"name": "and", "type": "int"})J")), "/columns/1/name",
             "word of the expression language");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "min": 5, "max": 1})J")), "/columns/1/min",
             "above max");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "min": 0.5})J")), "/columns/1/min",
             "whole number");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "requierd": true})J")), "/columns/1/requierd",
             "unknown key", "required");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "text", "min": 1})J")), "/columns/1/min",
             "belongs to int and number");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "localized": true})J")), "/columns/1/localized",
             "belongs to text");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "required": 1})J")), "/columns/1/required",
             "true or false");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "required": true, "default": 1})J")),
             "/columns/1/default", "never applies");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "default": "a"})J")), "/columns/1/default",
             "whole number");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "int", "min": 5})J")), "/columns/1",
             "a missing cell would be", "default");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "enum"})J")), "/columns/1", "needs `values`");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "enum", "values": ["a", "a"]})J")),
             "/columns/1/values/1", "listed twice");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "enum", "values": []})J")), "/columns/1/values",
             "1 to 64 values");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "enum", "values": ["a"], "default": "b"})J")),
             "/columns/1/default", "not one of", "a");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "asset", "assetType": "textrue"})J")),
             "/columns/1/assetType", "not an asset kind", "texture");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "row"})J")), "/columns/1", "needs `table`");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "row", "table": "loot"})J")), "/columns/1", "no zero",
             "\"default\": \"\"");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list"})J")), "/columns/1", "needs `of`");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "list"}})J")),
             "/columns/1/of/type", "cannot hold lists");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "computed"}})J")),
             "/columns/1/of/type", "computed");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "tex"}})J")),
             "/columns/1/of/type", "unknown entry type", "text");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "text"}, "unique": true})J")),
             "/columns/1/unique", "cannot be unique");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "int"}, "localized": true})J")),
             "/columns/1/localized", "only a text column");
    fails_at(with_column(Json::parse(R"J({"name": "x", "type": "list", "of": {"type": "text", "required": true}})J")),
             "/columns/1/of/required", "not a setting of a list's `of`");
    Json j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "text"}]})J");
    fails_at(j, "/columns/0/type", "must be the id column");
    j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id", "default": "a"}]})J");
    fails_at(j, "/columns/0/default", "id column takes no `default`");
    // 64 columns are fine, 65 are not
    j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"}]})J");
    for (int i = 1; i < 64; ++i) j["columns"].push_back(Json{{"name", "c" + std::to_string(i)}, {"type", "bool"}});
    must_parse(j);
    j["columns"].push_back(Json{{"name", "extra"}, {"type", "bool"}});
    fails_at(j, "/columns", "1 to 64 columns, this one has 65");
}

TEST_CASE("table: every cell type, valid and invalid") {
    // int
    const Json intCol = Json::parse(R"J({"name": "n", "type": "int", "min": 0, "max": 10})J");
    auto doc = must_parse(with_row(intCol, Json::parse(R"J({"id": "a", "n": 7})J")));
    CHECK((*table_cell(*doc, doc->rows[0], "n")) == 7);
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a", "n": "10"})J")), "/rows/0/n", "expected a whole number",
             "not \"10\"");
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a", "n": 1.5})J")), "/rows/0/n", "expected a whole number");
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a", "n": 11})J")), "/rows/0/n", "above the maximum 10",
             "up to 10");
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a", "n": -1})J")), "/rows/0/n", "below the minimum 0");
    {
        const auto issues = issues_of(with_row(intCol, Json::parse(R"J({"id": "a", "n": "x"})J")));
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].row == "a");
        CHECK(issues[0].column == "n");
        CHECK(issues[0].message.find("row 'a', column 'n'") != std::string::npos);
        CHECK(issues[0].file == "assets/data/items.table.json");
    }
    // number
    const Json numCol = Json::parse(R"J({"name": "w", "type": "number", "min": 0.5, "default": 1})J");
    must_parse(with_row(numCol, Json::parse(R"J({"id": "a", "w": 2.5})J")));
    must_parse(with_row(numCol, Json::parse(R"J({"id": "a", "w": 3})J")));
    fails_at(with_row(numCol, Json::parse(R"J({"id": "a", "w": "2.5"})J")), "/rows/0/w", "expected a number");
    fails_at(with_row(numCol, Json::parse(R"J({"id": "a", "w": 0.25})J")), "/rows/0/w", "below the minimum 0.5");
    // bool, text
    const Json boolCol = Json::parse(R"J({"name": "b", "type": "bool"})J");
    fails_at(with_row(boolCol, Json::parse(R"J({"id": "a", "b": "true"})J")), "/rows/0/b", "expected true or false");
    const Json textCol = Json::parse(R"J({"name": "t", "type": "text"})J");
    fails_at(with_row(textCol, Json::parse(R"J({"id": "a", "t": 5})J")), "/rows/0/t", "expected text");
    fails_at(with_row(textCol, Json{{"id", "a"}, {"t", std::string(4001, 'x')}}), "/rows/0/t",
             "4001 bytes, at most 4000");
    must_parse(with_row(textCol, Json{{"id", "a"}, {"t", std::string(4000, 'x')}}));
    // enum
    const Json enumCol = Json::parse(R"J({"name": "r", "type": "enum", "values": ["common", "rare"]})J");
    doc = must_parse(with_row(enumCol, Json::parse(R"J({"id": "a"})J")));
    CHECK((*table_cell(*doc, doc->rows[0], "r")) == "common");
    fails_at(with_row(enumCol, Json::parse(R"J({"id": "a", "r": "rar"})J")), "/rows/0/r",
             "not one of the enum's values", "rare");
    fails_at(with_row(enumCol, Json::parse(R"J({"id": "a", "r": 1})J")), "/rows/0/r",
             "expected one of the enum's values");
    // color
    const Json colorCol = Json::parse(R"J({"name": "c", "type": "color"})J");
    doc = must_parse(with_row(colorCol, Json::parse(R"J({"id": "a", "c": "#AABBCCDD"})J")));
    CHECK((*table_cell(*doc, doc->rows[0], "c")) == "#aabbccdd");
    fails_at(with_row(colorCol, Json::parse(R"J({"id": "a", "c": "red"})J")), "/rows/0/c", "expected a color",
             "#ff3344");
    fails_at(with_row(colorCol, Json::parse(R"J({"id": "a", "c": "#abcd"})J")), "/rows/0/c", "expected a color");
    // asset
    const Json assetCol = Json::parse(R"J({"name": "i", "type": "asset", "assetType": "audio"})J");
    for (const char* bad : {"/abs.png", "a\\b.png", "../x.png", "a//b.png", "C:/x.png"})
        fails_at(with_row(assetCol, Json{{"id", "a"}, {"i", bad}}), "/rows/0/i", "is not a project path");
    must_parse(with_row(assetCol, Json::parse(R"J({"id": "a", "i": ""})J")));
    // id
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a b"})J")), "/rows/0/id", "is not an id");
    fails_at(with_row(intCol, Json::parse(R"J({"id": "a.b"})J")), "/rows/0/id", "is not an id", "no `.`");
    fails_at(with_row(intCol, Json::parse(R"J({"id": 3})J")), "/rows/0/id", "expected the row's id");
    // lists
    const Json listCol = Json::parse(R"J({"name": "l", "type": "list", "of": {"type": "int", "max": 5}})J");
    doc = must_parse(with_row(listCol, Json::parse(R"J({"id": "a", "l": [1, 2]})J")));
    CHECK((*table_cell(*doc, doc->rows[0], "l")) == Json::parse("[1, 2]"));
    fails_at(with_row(listCol, Json::parse(R"J({"id": "a", "l": [1, 9]})J")), "/rows/0/l/1",
             "entry 2: 9 is above the maximum 5");
    fails_at(with_row(listCol, Json::parse(R"J({"id": "a", "l": 3})J")), "/rows/0/l", "expected a list");
    {
        Json big = Json::array();
        for (int i = 0; i < 257; ++i) big.push_back(1);
        fails_at(with_row(listCol, Json{{"id", "a"}, {"l", big}}), "/rows/0/l",
                 "at most 256 entries, this one has 257");
        big.erase(big.size() - 1);
        must_parse(with_row(listCol, Json{{"id", "a"}, {"l", big}}));
    }
}

TEST_CASE("table: rows, required, unique and ids") {
    Json j = items_json();
    j["rows"][0]["nmae"] = "x";
    fails_at(j, "/rows/0/nmae", "is not a column", "name");
    j = items_json();
    j["rows"][0]["sellPrice"] = 1;
    fails_at(j, "/rows/0/sellPrice", "computed column and cannot be written");
    j = items_json();
    j["rows"][1].erase("name");
    fails_at(j, "/rows/1", "a value is required", "\"name\"");
    j = items_json();
    j["rows"][1].erase("id");
    fails_at(j, "/rows/1", "needs its id");
    j = items_json();
    j["rows"][1]["id"] = "sword";
    fails_at(j, "/rows/1/id", "id 'sword' of row 1 is also the id of row 0 (/rows/0)", "unique");
    j = items_json();
    j["rows"].push_back(5);
    fails_at(j, "/rows/2", "must be an object");
    j = items_json();
    j["rows"] = 5;
    fails_at(j, "/rows", "must be an array");
    // unique column, defaults count
    Json u = with_column(Json::parse(R"J({"name": "k", "type": "int", "unique": true, "default": 1})J"));
    u["rows"] = Json::parse(R"J([{"id": "a", "k": 2}, {"id": "b", "k": 2}])J");
    fails_at(u, "/rows/1/k", "is also the value of row 'a' (/rows/0)", "unique");
    u["rows"] = Json::parse(R"J([{"id": "a"}, {"id": "b"}])J");
    fails_at(u, "/rows/1/k", "also the value of row 'a'");
    // required row / asset cells are not empty
    fails_at(with_row(Json::parse(R"J({"name": "r", "type": "row", "table": "t", "required": true})J"),
                      Json::parse(R"J({"id": "a", "r": ""})J")),
             "/rows/0/r", "cell is empty");
    // the row limit
    j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"}], "rows": []})J");
    for (int i = 0; i < 20000; ++i) j["rows"].push_back(Json{{"id", "r" + std::to_string(i)}});
    auto big = must_parse(j);
    CHECK(big->row_index("r19999") == 19999);
    j["rows"].push_back(Json{{"id", "more"}});
    fails_at(j, "/rows", "at most 20000 rows, this one has 20001");
    // a table full of mistakes lists a thousand and says so
    j = Json::parse(
        R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"}, {"name": "n", "type": "int"}], "rows": []})J");
    for (int i = 0; i < 1500; ++i) j["rows"].push_back(Json{{"id", "r" + std::to_string(i)}, {"n", "x"}});
    const auto issues = issues_of(j);
    CHECK(issues.size() == 1001);
    CHECK(issues.back().code == "too-many");
}

TEST_CASE("table: computed columns") {
    auto with_price = [&](const Json& c, const Json& row = Json::parse(R"J({"id": "a"})J")) {
        Json j = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"},
           {"name": "price", "type": "int", "default": 10}, {"name": "tags", "type": "list", "of": {"type": "text"}},
           {"name": "ref", "type": "row", "table": "t", "default": ""}], "rows": []})J");
        j["columns"].push_back(c);
        j["rows"].push_back(row);
        return j;
    };
    // values, in the order of the columns
    Json j = with_price(Json{{"name", "a"}, {"type", "computed"}, {"result", "number"}, {"expr", "price * 2"}});
    j["columns"].push_back(
        Json{{"name", "b"}, {"type", "computed"}, {"result", "bool"}, {"expr", "a > 15 and price == 10"}});
    j["columns"].push_back(
        Json{{"name", "s"}, {"type", "computed"}, {"result", "text"}, {"expr", "upper(id) + str(a)"}});
    auto doc = must_parse(j);
    auto row = table_row_json(*doc, doc->rows[0]);
    REQUIRE(row.ok());
    CHECK((*row)["a"] == 20);
    CHECK((*row)["b"] == true);
    CHECK((*row)["s"] == "A20");
    // errors in the expression carry the column of the text inside it
    {
        const auto issues = issues_of(
            with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "price * * 2"}}));
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/columns/4/expr");
        CHECK(issues[0].message.find("(column 9 of the expression)") != std::string::npos);
        CHECK(issues[0].column == "c");
    }
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "pirce * 2"}}),
             "/columns/4/expr", "'pirce', which is not a column", "price");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "len(tags)"}}),
             "/columns/4/expr", "list column 'tags'");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "price.x"}}),
             "/columns/4/expr", "not a row column");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "text"}, {"expr", "price * 2"}}),
             "/columns/4/result", "says result text, but its expression gives a number", "\"number\"");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "bool"}, {"expr", "price"}}),
             "/columns/4/result", "gives a number");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "num"}, {"expr", "price"}}),
             "/columns/4/result", "not number, text or bool", "number");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}}), "/columns/4",
             "needs an `expr`");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"expr", "1"}}), "/columns/4", "needs a `result`");
    fails_at(with_price(Json{{"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "1"}, {"default", 1}}),
             "/columns/4/default", "unknown key");
    // a depth of 8 row columns is fine, 9 is not
    must_parse(with_price(Json{
        {"name", "c"}, {"type", "computed"}, {"result", "number"}, {"expr", "ref.ref.ref.ref.ref.ref.ref.ref.price"}}));
    fails_at(with_price(Json{{"name", "c"},
                             {"type", "computed"},
                             {"result", "number"},
                             {"expr", "ref.ref.ref.ref.ref.ref.ref.ref.ref.price"}}),
             "/columns/4/expr", "follows 9 row columns, at most 8");
    // cycles and order
    j = with_price(Json{{"name", "a"}, {"type", "computed"}, {"result", "number"}, {"expr", "a + 1"}});
    fails_at(j, "/columns/4/expr", "cycle: 'a' reads itself");
    j = with_price(Json{{"name", "a"}, {"type", "computed"}, {"result", "number"}, {"expr", "b + 1"}});
    j["columns"].push_back(Json{{"name", "b"}, {"type", "computed"}, {"result", "number"}, {"expr", "a + 1"}});
    fails_at(j, "/columns/4/expr", "cycle between computed columns: a -> b -> a");
    j = with_price(Json{{"name", "a"}, {"type", "computed"}, {"result", "number"}, {"expr", "b + 1"}});
    j["columns"].push_back(Json{{"name", "b"}, {"type", "computed"}, {"result", "number"}, {"expr", "price"}});
    fails_at(j, "/columns/4/expr", "declared after it", "Move 'b' before 'a'");
    // a chain that doubles at every step is evaluated once per column
    j = with_price(Json{{"name", "c0"}, {"type", "computed"}, {"result", "number"}, {"expr", "price"}});
    for (int i = 1; i < 40; ++i)
        j["columns"].push_back(Json{{"name", "c" + std::to_string(i)},
                                    {"type", "computed"},
                                    {"result", "number"},
                                    {"expr", "c" + std::to_string(i - 1) + " + c" + std::to_string(i - 1)}});
    doc = must_parse(j);
    CHECK((*table_cell(*doc, doc->rows[0], "c39")) == Json(10.0 * 549755813888.0));
    // a failure at read time names the table, the row and the column
    auto loot = must_parse(loot_json(), "assets/data/loot.table.json");
    auto bad = table_cell(*loot, loot->rows[2], "ratio");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("table 'loot', row 'zero', column 'ratio'") != std::string::npos);
    CHECK(bad.error().message.find("ivision") != std::string::npos);
    CHECK((*table_cell(*loot, loot->rows[1], "ratio")) == Json(0.2));
}

TEST_CASE("table: other tables through the resolver") {
    auto items = must_parse(items_json());
    auto loot = must_parse(loot_json(), "assets/data/loot.table.json");
    const TableSet all = set_of({items, loot});
    // row cells and row columns
    CHECK(validate_table(*items, all).empty());
    CHECK(validate_table(*loot, all).empty());
    Json j = items_json();
    j["rows"][1]["drops"] = Json::parse(R"J(["glas"])J");
    {
        auto bad = must_parse(j);
        const auto issues = validate_table(*bad, all);
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/rows/1/drops/0");
        CHECK(issues[0].code == "unknown-row");
        CHECK(issues[0].row == "potion");
        CHECK(issues[0].column == "drops");
        CHECK(issues[0].message.find("'glas' is not a row of table 'loot'") != std::string::npos);
        CHECK(issues[0].hint.find("glass") != std::string::npos);
        CHECK(issues[0].file == "assets/data/items.table.json");
    }
    {
        const auto issues = validate_table(*items, set_of({items}));  // no loot table
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/columns/8/of/table");
        CHECK(issues[0].code == "unknown-table");
    }
    {
        Json k = items_json();
        k["columns"][8]["of"]["table"] = "lot";
        const auto issues = validate_table(*must_parse(k), all);
        bool hinted = false;
        for (const auto& i : issues)
            hinted = hinted || (i.code == "unknown-table" && i.hint.find("loot") != std::string::npos);
        CHECK(hinted);
    }
    // a row column of the same table
    CHECK((*table_cell(*loot, loot->rows[1], "parent")) == "glass");
    // assets are asked through the callback
    {
        std::vector<std::string> asked;
        const auto issues = validate_table(*items, all, [&](const std::string& p) {
            asked.push_back(p);
            return false;
        });
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].code == "asset-not-found");
        CHECK(issues[0].pointer == "/rows/0/icon");
        CHECK(asked == std::vector<std::string>{"assets/icons/sword.png"});  // "" is no asset
        CHECK(validate_table(*items, all, [](const std::string&) { return true; }).empty());
    }
    // dotted names follow row columns, also in the same table
    Json w = Json::parse(R"J({"format": 1, "name": "weapons", "columns": [{"name": "id", "type": "id"},
       {"name": "loot", "type": "row", "table": "loot", "default": ""},
       {"name": "v", "type": "computed", "result": "number", "expr": "loot.double + loot.parent.value"},
       {"name": "t", "type": "computed", "result": "text", "expr": "loot.parent"}],
       "rows": [{"id": "a", "loot": "gold"}, {"id": "b"}, {"id": "c", "loot": "nope"}]})J");
    auto weapons = must_parse(w, "assets/data/weapons.table.json");
    const TableSet withWeapons = set_of({items, loot, weapons});
    CHECK(validate_table(*weapons, withWeapons).size() == 1);                   // "nope"
    CHECK((*table_cell(*weapons, weapons->rows[0], "v", withWeapons)) == 103);  // 50 * 2 + glass.value 3
    CHECK((*table_cell(*weapons, weapons->rows[0], "t", withWeapons)) == "glass");
    auto empty = table_cell(*weapons, weapons->rows[1], "v", withWeapons);
    REQUIRE_FALSE(empty.ok());
    CHECK(empty.error().message.find("table 'weapons', row 'b', column 'v'") != std::string::npos);
    CHECK(empty.error().message.find("points nowhere") != std::string::npos);
    auto nowhere = table_cell(*weapons, weapons->rows[2], "v", withWeapons);
    REQUIRE_FALSE(nowhere.ok());
    CHECK(nowhere.error().message.find("'nope', which is not a row of table 'loot'") != std::string::npos);
    auto unloaded = table_cell(*weapons, weapons->rows[0], "v");
    REQUIRE_FALSE(unloaded.ok());
    CHECK(unloaded.error().message.find("is not loaded") != std::string::npos);
    // a dotted name that is not a column of the other table, and a kind that does not fit
    w["columns"][2]["expr"] = "loot.doubel";
    {
        const auto issues = validate_table(*must_parse(w, "assets/data/weapons.table.json"), withWeapons);
        bool found = false;
        for (const auto& i : issues)
            found = found || (i.pointer == "/columns/2/expr" && i.hint.find("double") != std::string::npos);
        CHECK(found);
    }
    w["columns"][2]["expr"] = "loot.double";
    w["columns"][2]["result"] = "text";
    {
        const auto issues = validate_table(*must_parse(w, "assets/data/weapons.table.json"), withWeapons);
        bool found = false;
        for (const auto& i : issues) found = found || (i.pointer == "/columns/2/result" && i.code == "bad-result");
        CHECK(found);
    }
    // two tables whose computed columns read each other end with an error, not a stack overflow
    Json a = Json::parse(
        R"J({"format": 1, "name": "ta", "columns": [{"name": "id", "type": "id"}, {"name": "o", "type": "row", "table": "tb", "default": ""},
       {"name": "x", "type": "computed", "result": "number", "expr": "o.y"}], "rows": [{"id": "r", "o": "r"}]})J");
    Json b = Json::parse(
        R"J({"format": 1, "name": "tb", "columns": [{"name": "id", "type": "id"}, {"name": "o", "type": "row", "table": "ta", "default": ""},
       {"name": "y", "type": "computed", "result": "number", "expr": "o.x"}], "rows": [{"id": "r", "o": "r"}]})J");
    auto ta = must_parse(a, "ta.table.json");
    auto tb = must_parse(b, "tb.table.json");
    auto loop = table_cell(*ta, ta->rows[0], "x", set_of({ta, tb}));
    REQUIRE_FALSE(loop.ok());
    CHECK(loop.error().message.find("too many rows") != std::string::npos);
}

TEST_CASE("table: print_table reads back as the same document, keys in the order of the spec") {
    auto doc = must_parse(items_json());
    const std::string text = print_table(*doc);
    CHECK(text.find("\"format\": 1,\n  \"name\": \"items\",\n  \"doc\"") != std::string::npos);
    CHECK(text.rfind("{\n  \"format\"", 0) == 0);
    auto json = parse_json(text, "again.json");
    REQUIRE(json.ok());
    auto again = must_parse(*json);
    CHECK(print_table(*again) == text);
    CHECK(again->rows.size() == doc->rows.size());
    for (std::size_t r = 0; r < doc->rows.size(); ++r) CHECK(again->rows[r].cells == doc->rows[r].cells);
    CHECK(again->columns[8].item.table == "loot");
    CHECK(again->columns[1].localized);
    CHECK(text.find("\"default\": false") != std::string::npos);  // the column's default is written
    CHECK((*json)["rows"][0].contains("price"));                  // 120 is not the default
    CHECK_FALSE((*json)["rows"][1].contains("weight"));           // a cell equal to its default is left out
    CHECK(text.find("sellPrice") != std::string::npos);
}

TEST_CASE("table: CSV export, import and the errors of a cell") {
    auto doc = must_parse(items_json());
    std::string csv = table_to_csv(*doc);
    CHECK(csv.rfind("\xEF\xBB\xBF"
                    "id,name,price",
                    0) == 0);
    CHECK(csv.find("sellPrice") == std::string::npos);
    CHECK(table_to_csv(*doc, true).find("sellPrice") != std::string::npos);
    CHECK(table_to_csv(*doc, true).find("Iron sword (120)") != std::string::npos);
    auto rows = table_from_csv(*doc, csv, "items.csv");
    REQUIRE_MESSAGE(rows.ok(), (rows.ok() ? "" : rows.error().message));
    REQUIRE(rows->size() == 2);
    for (std::size_t r = 0; r < 2; ++r) {
        CHECK((*rows)[r].id == doc->rows[r].id);
        for (std::size_t c = 0; c < doc->columns.size(); ++c)
            if (doc->columns[c].spec.type != TableColumnType::Computed)
                CHECK_MESSAGE((*rows)[r].cells[c] == doc->rows[r].cells[c], c);
    }
    // lists: the separator and the backslash are escaped, both ways
    Json j = with_row(Json::parse(R"J({"name": "l", "type": "list", "of": {"type": "text"}})J"),
                      Json::parse(R"J({"id": "a", "l": ["a|b", "c\\", "", "x"]})J"));
    auto listDoc = must_parse(j);
    const std::string listCsv = table_to_csv(*listDoc, false, ';');
    CHECK(listCsv.find("a\\|b|c\\\\||x") != std::string::npos);
    auto back = table_from_csv(*listDoc, listCsv);
    REQUIRE(back.ok());
    CHECK((*back)[0].cells[1] == listDoc->rows[0].cells[1]);
    // an empty cell: empty text for text, the default for the rest, [] for a list
    auto empties = table_from_csv(*doc, "id,name,price,drops\nx,,,\n");
    REQUIRE(empties.ok());
    CHECK((*empties)[0].cells[1] == "");
    CHECK((*empties)[0].cells[2] == 10);
    CHECK((*empties)[0].cells[8] == Json::array());
    // errors name the line and the column; a column the CSV lacks takes its default
    auto bad = table_from_csv(*doc, "id,name,price\nx,A,5\ny,B,abc\n", "items.csv");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("items.csv: line 3, field 3 ('price'): expected a whole number, got \"abc\"") !=
          std::string::npos);
    auto range = table_from_csv(*doc, "id,name,price\nx,A,99999\n");
    REQUIRE_FALSE(range.ok());
    CHECK(range.error().message.find("above the maximum 9999") != std::string::npos);
    auto unknown = table_from_csv(*doc, "id,name,pirce\nx,A,5\n");
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().message.find("'pirce' is not a column") != std::string::npos);
    CHECK(unknown.error().hint.find("price") != std::string::npos);
    auto comp = table_from_csv(*doc, "id,name,sellPrice\nx,A,5\n");
    REQUIRE_FALSE(comp.ok());
    CHECK(comp.error().message.find("computed column and cannot be imported") != std::string::npos);
    CHECK_FALSE(table_from_csv(*doc, "name,price\nA,5\n").ok());     // no id column
    CHECK_FALSE(table_from_csv(*doc, "id,price\nx,5\n").ok());       // `name` is required and missing
    CHECK_FALSE(table_from_csv(*doc, "id,name\nx,A\nx,B\n").ok());   // the same id twice
    CHECK_FALSE(table_from_csv(*doc, "id,name,price\nx,A\n").ok());  // a short row
    CHECK_FALSE(table_from_csv(*doc, "id,name,id\nx,A,x\n").ok());   // a column twice
    CHECK_FALSE(table_from_csv(*doc, "").ok());
    auto flags = table_from_csv(*doc, "id,name,stackable,tint\nx,A,TRUE,#ABCDEF\n");
    REQUIRE(flags.ok());
    CHECK((*flags)[0].cells[5] == true);
    CHECK((*flags)[0].cells[7] == "#abcdef");
    CHECK_FALSE(table_from_csv(*doc, "id,name,stackable\nx,A,yes\n").ok());
    // numbers survive the text: the shortest form that reads back the same
    Json n = with_row(Json::parse(R"J({"name": "w", "type": "number"})J"), Json::parse(R"J({"id": "a", "w": 0.1})J"));
    auto numDoc = must_parse(n);
    auto numBack = table_from_csv(*numDoc, table_to_csv(*numDoc));
    REQUIRE(numBack.ok());
    CHECK((*numBack)[0].cells[1] == 0.1);
}

TEST_CASE("table: the schema file accepts what the parser accepts and rejects what it cannot") {
    auto text = fs::read_text(std::string(FA_REPO_ROOT) + "/schemas/table.schema.json");
    REQUIRE(text.ok());
    auto schema = parse_json(*text, "table.schema.json");
    REQUIRE(schema.ok());
    CHECK(validate_json(*schema, items_json()).empty());
    CHECK(validate_json(*schema, loot_json()).empty());
    Json j = items_json();
    j["requierd"] = true;
    CHECK_FALSE(validate_json(*schema, j).empty());
    j = items_json();
    j["columns"][2]["type"] = "integer";
    CHECK_FALSE(validate_json(*schema, j).empty());
    j = items_json();
    j["format"] = 2;
    CHECK_FALSE(validate_json(*schema, j).empty());
    // every key the parser knows is a property of the schema
    for (const char* key : {"format", "name", "doc", "columns", "rows"}) CHECK((*schema)["properties"].contains(key));
    for (const char* key : {"name", "type", "doc", "required", "default", "unique", "localized", "min", "max", "values",
                            "assetType", "table", "of", "expr", "result"})
        CHECK((*schema)["$defs"]["column"]["properties"].contains(key));
}

namespace {
struct TempDir {
    std::filesystem::path dir;
    explicit TempDir(const char* prefix) : dir(fs::make_temp_dir(prefix).value()) {}
    ~TempDir() {
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
        clear_table_cache();
    }
    TempDir(const TempDir&) = delete;
    TempDir& operator=(const TempDir&) = delete;
    std::string file(const char* name) const { return (dir / name).generic_string(); }
};
}  // namespace

TEST_CASE("table: load_table reads a file once and again after it changes") {
    TempDir tmp("fa_table");
    const std::string path = tmp.file("items.table.json");
    REQUIRE(fs::write_text(path, items_json().dump(2)).ok());
    auto a = load_table(path);
    REQUIRE_MESSAGE(a.ok(), (a.ok() ? "" : a.error().message));
    CHECK((*a)->rows.size() == 2);
    CHECK((*a)->file == path);
    CHECK((*a)->mtime > 0);
    CHECK((*load_table(path)).get() == (*a).get());  // the same document, from the cache

    Json changed = items_json();
    changed["rows"].push_back(Json::parse(R"J({"id": "axe", "name": "Axe"})J"));
    REQUIRE(fs::write_text(path, changed.dump(2)).ok());
    auto b = load_table(path);
    REQUIRE(b.ok());
    CHECK((*b)->rows.size() == 3);

    // the issues are asked for: the file is parsed again and the problems listed
    std::vector<TableIssue> issues;
    REQUIRE(load_table(path, &issues).ok());
    CHECK(issues.empty());

    // a text of the same size is read again
    Json one = with_row(Json::parse(R"J({"name": "n", "type": "int"})J"), Json::parse(R"J({"id": "a", "n": 111})J"));
    Json two = one;
    two["rows"][0]["n"] = 222;
    REQUIRE(fs::write_text(path, one.dump()).ok());
    CHECK((*load_table(path))->rows[0].cells[1] == 111);
    REQUIRE(fs::write_text(path, two.dump()).ok());
    CHECK((*load_table(path))->rows[0].cells[1] == 222);

    REQUIRE(fs::write_text(path, "{ not json").ok());
    CHECK_FALSE(load_table(path).ok());
    REQUIRE(fs::write_text(
                path, "{\"format\": 1, \"columns\": [{\"name\": \"id\", \"type\": \"id\"}], \"rows\": [{\"id\": 1}]}")
                .ok());
    issues.clear();
    auto invalid = load_table(path, &issues);
    REQUIRE_FALSE(invalid.ok());
    CHECK(issues.size() == 1);
    auto missing = load_table(tmp.file("nope.table.json"));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("cannot read the table") != std::string::npos);
    CHECK(missing.error().hint.find("table.json") != std::string::npos);
}

TEST_CASE("table: row_index and find_row stay right when rows change after parsing") {
    TableDoc d = *must_parse(items_json());
    REQUIRE(d.rows.size() == 2);
    CHECK(d.find_row("sword") == &d.rows[0]);
    CHECK(d.find_row("potion") == &d.rows[1]);
    d.rows[0].id = "blade";  // a rename keeps the row count: the map still says "sword"
    CHECK(d.find_row("sword") == nullptr);
    CHECK(d.row_index("blade") == 0);
    std::swap(d.rows[0], d.rows[1]);  // a reorder keeps it too
    CHECK(d.row_index("potion") == 0);
    CHECK(d.row_index("blade") == 1);
    CHECK(d.find_row("blade") == &d.rows[1]);
    d.rows.erase(d.rows.begin());  // remove one, add another: the same count again
    TableRow added = d.rows[0];
    added.id = "sword";
    d.rows.push_back(added);
    CHECK(d.row_index("sword") == 1);
    CHECK(d.row_index("potion") == -1);
    CHECK(d.row_index("blade") == 0);
    d.rows.pop_back();  // an entry that points past the end
    CHECK(d.row_index("sword") == -1);
}

TEST_CASE("table: an int beyond 2^53 is refused with a message that says the limit") {
    const Json col = Json::parse(R"J({"name": "n", "type": "int"})J");
    CHECK(with_row(col, Json::parse(R"J({"id": "a", "n": 9007199254740992})J")).is_object());
    must_parse(with_row(col, Json::parse(R"J({"id": "a", "n": 9007199254740992})J")));
    must_parse(with_row(col, Json::parse(R"J({"id": "a", "n": -9007199254740992})J")));
    for (const char* big : {"9007199254740993", "-9007199254740993", "18446744073709551615", "9223372036854775807"}) {
        const Json row = Json::parse(std::string(R"J({"id": "a", "n": )J") + big + "}");
        fails_at(with_row(col, row), "/rows/0/n", "beyond what an int holds exactly", "2^53");
    }
    // min, max and default
    fails_at(with_column(Json::parse(R"J({"name": "n", "type": "int", "min": 18446744073709551615})J")),
             "/columns/1/min", "beyond what an int holds exactly");
    fails_at(with_column(Json::parse(R"J({"name": "n", "type": "int", "max": -9223372036854775807})J")),
             "/columns/1/max", "beyond what an int holds exactly");
    fails_at(with_column(Json::parse(R"J({"name": "n", "type": "int", "default": 9007199254740993})J")),
             "/columns/1/default", "beyond what an int holds exactly");
    must_parse(with_column(
        Json::parse(R"J({"name": "n", "type": "int", "min": -9007199254740992, "max": 9007199254740992})J")));
    // a number column holds it as a double, and the CSV prints the digits (no wrap to a negative number)
    auto numDoc = must_parse(with_row(Json::parse(R"J({"name": "w", "type": "number"})J"),
                                      Json::parse(R"J({"id": "a", "w": 18446744073709551615})J")));
    CHECK(table_to_csv(*numDoc).find("18446744073709551615") != std::string::npos);
    // CSV text of an int
    auto intDoc = must_parse(with_column(col));
    for (const char* big : {"9007199254740993", "-9007199254740993", "1234567890123456789012"}) {
        auto r = table_from_csv(*intDoc, std::string("id,n\na,") + big + "\n");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("beyond what an int holds exactly") != std::string::npos);
    }
    auto edge = table_from_csv(*intDoc, "id,n\na,9007199254740992\nb,-9007199254740992\n");
    REQUIRE(edge.ok());
    CHECK((*edge)[0].cells[1] == 9007199254740992LL);
    CHECK(table_to_csv(*must_parse(with_row(col, Json::parse(R"J({"id": "a", "n": -9007199254740992})J"))))
              .find("-9007199254740992") != std::string::npos);
}

namespace {
// Tables c0..c<hops>: c<i> has a `next` row column to c<i+1> and a computed `v` that reads `next.v` through `parens` pairs of
// parentheses; the last one stores v = 1. Reading c0.v follows `hops` rows.
TableSet chain_of(int hops, int parens, std::vector<std::shared_ptr<const TableDoc>>& keep) {
    for (int i = 0; i <= hops; ++i) {
        Json t = Json::object();
        t["format"] = 1;
        t["name"] = "c" + std::to_string(i);
        Json cols = Json::array();
        cols.push_back(Json::parse(R"J({"name": "id", "type": "id"})J"));
        if (i < hops) {
            cols.push_back(Json::parse("{\"name\": \"next\", \"type\": \"row\", \"table\": \"c" +
                                       std::to_string(i + 1) + "\", \"default\": \"r\"}"));
            Json v = Json::object();
            v["name"] = "v";
            v["type"] = "computed";
            v["result"] = "number";
            v["expr"] =
                std::string(std::size_t(parens), '(') + "next.v" + std::string(std::size_t(parens), ')') + " + 1";
            cols.push_back(v);
        } else {
            cols.push_back(Json::parse(R"J({"name": "v", "type": "int", "default": 1})J"));
        }
        t["columns"] = cols;
        t["rows"] = Json::parse(R"J([{"id": "r"}])J");
        keep.push_back(must_parse(t, ("assets/data/c" + std::to_string(i) + ".table.json").c_str()));
    }
    TableSet set;
    for (auto& d : keep) set.tables.push_back(d);
    return set;
}
}  // namespace

TEST_CASE("table: a read follows at most 16 tables, also with a long expression at every hop") {
    {
        std::vector<std::shared_ptr<const TableDoc>> keep;
        const TableSet set =
            chain_of(16, 30, keep);  // 16 hops, the most that is allowed, each with 30 nested parentheses
        auto v = table_cell(*keep[0], keep[0]->rows[0], "v", set);
        REQUIRE_MESSAGE(v.ok(), (v.ok() ? "" : v.error().message));
        CHECK(*v == 17);
    }
    {
        std::vector<std::shared_ptr<const TableDoc>> keep;
        const TableSet set = chain_of(17, 30, keep);  // one hop more
        auto v = table_cell(*keep[0], keep[0]->rows[0], "v", set);
        REQUIRE_FALSE(v.ok());
        CHECK(v.error().message.find("follows too many rows") != std::string::npos);
    }
    {  // a loop between two tables ends in the same error, not in a stack overflow
        Json a = Json::parse(R"J({"format": 1, "name": "ping", "columns": [{"name": "id", "type": "id"},
            {"name": "o", "type": "row", "table": "pong", "default": "r"},
            {"name": "v", "type": "computed", "result": "number", "expr": "o.v + 1"}], "rows": [{"id": "r"}]})J");
        Json b = Json::parse(R"J({"format": 1, "name": "pong", "columns": [{"name": "id", "type": "id"},
            {"name": "o", "type": "row", "table": "ping", "default": "r"},
            {"name": "v", "type": "computed", "result": "number", "expr": "o.v + 1"}], "rows": [{"id": "r"}]})J");
        auto ping = must_parse(a, "assets/data/ping.table.json");
        auto pong = must_parse(b, "assets/data/pong.table.json");
        auto v = table_cell(*ping, ping->rows[0], "v", set_of({ping, pong}));
        REQUIRE_FALSE(v.ok());
        CHECK(v.error().message.find("follows too many rows") != std::string::npos);
    }
}

TEST_CASE("table: one read visits at most 2000 rows") {
    auto build = [](int columns) {
        Json t = Json::object();
        t["format"] = 1;
        t["name"] = "sum";
        Json cols = Json::array();
        cols.push_back(Json::parse(R"J({"name": "id", "type": "id"})J"));
        cols.push_back(Json::parse(R"J({"name": "a", "type": "row", "table": "one", "default": "r"})J"));
        std::string total;
        for (int c = 0; c < columns; ++c) {  // every column reads `a.v` 50 times: columns * 50 visits
            std::string expr;
            for (int k = 0; k < 50; ++k) expr += (k ? " + a.v" : "a.v");
            Json col = Json::object();
            col["name"] = "c" + std::to_string(c);
            col["type"] = "computed";
            col["result"] = "number";
            col["expr"] = expr;
            cols.push_back(col);
            total += (c ? " + c" : "c") + std::to_string(c);
        }
        Json sum = Json::object();
        sum["name"] = "total";
        sum["type"] = "computed";
        sum["result"] = "number";
        sum["expr"] = total;
        cols.push_back(sum);
        t["columns"] = cols;
        t["rows"] = Json::parse(R"J([{"id": "r"}])J");
        return t;
    };
    auto one = must_parse(Json::parse(R"J({"format": 1, "name": "one", "columns": [{"name": "id", "type": "id"},
        {"name": "v", "type": "int", "default": 1}], "rows": [{"id": "r"}]})J"),
                          "assets/data/one.table.json");
    auto under = must_parse(build(30), "assets/data/sum.table.json");  // 1500 visits
    auto ok = table_cell(*under, under->rows[0], "total", set_of({one}));
    REQUIRE_MESSAGE(ok.ok(), (ok.ok() ? "" : ok.error().message));
    CHECK(*ok == 1500);
    auto over = must_parse(build(50), "assets/data/sum.table.json");  // 2500 visits
    auto bad = table_cell(*over, over->rows[0], "total", set_of({one}));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("follows too many rows") != std::string::npos);
}

TEST_CASE("table: CSV round trips of empty and whole values") {
    // [""] and [] are two different lists
    Json j = with_column(Json::parse(R"J({"name": "l", "type": "list", "of": {"type": "text"}, "default": ["x"]})J"));
    j["rows"] = Json::parse(R"J([{"id": "one", "l": [""]}, {"id": "none", "l": []}, {"id": "dflt"},
                                 {"id": "mix", "l": ["", "a", ""]}, {"id": "bs", "l": ["\\e"]}])J");
    auto doc = must_parse(j);
    const std::string csv = table_to_csv(*doc);
    auto back = table_from_csv(*doc, csv);
    REQUIRE_MESSAGE(back.ok(), (back.ok() ? "" : back.error().message));
    for (std::size_t r = 0; r < doc->rows.size(); ++r) CHECK_MESSAGE((*back)[r].cells[1] == doc->rows[r].cells[1], r);
    CHECK((*back)[0].cells[1] == Json::parse(R"J([""])J"));
    CHECK((*back)[1].cells[1] == Json::array());
    // an explicit "" in a row or asset cell survives a column whose default is not empty
    Json k = Json::parse(R"J({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"},
        {"name": "icon", "type": "asset", "default": "assets/a.png"}, {"name": "w", "type": "number"}],
        "rows": [{"id": "a", "icon": ""}, {"id": "b"}, {"id": "c", "icon": "assets/b.png", "w": 3}]})J");
    auto kd = must_parse(k);
    auto kb = table_from_csv(*kd, table_to_csv(*kd));
    REQUIRE(kb.ok());
    CHECK((*kb)[0].cells[1] == "");
    CHECK((*kb)[1].cells[1] == "assets/a.png");
    CHECK((*kb)[2].cells[1] == "assets/b.png");
    // a whole number of a number column comes back as an integer, so printing it does not write 3.0
    auto whole = table_from_csv(*kd, "id,w\na,3\nb,2.5\n");
    REQUIRE(whole.ok());
    CHECK((*whole)[0].cells[2].is_number_integer());
    CHECK((*whole)[1].cells[2] == 2.5);
    TableDoc imported = *kd;
    imported.rows = *whole;
    const std::string printed = print_table(imported);
    CHECK(printed.find("\"w\": 3\n") != std::string::npos);
    CHECK(printed.find("3.0") == std::string::npos);
}

TEST_CASE("table: print, unique numbers, format range and the issue cap") {
    // a table with no name prints without one and reads back
    auto doc = must_parse(items_json());
    TableDoc nameless = *doc;
    nameless.name.clear();
    auto json = parse_json(print_table(nameless), "x.json");
    REQUIRE(json.ok());
    CHECK_FALSE(json->contains("name"));
    CHECK(must_parse(*json, "assets/data/stuff.table.json")->name == "stuff");
    // 1 and 1.0 are the same number for `unique`
    Json u = with_column(Json::parse(R"J({"name": "n", "type": "number", "unique": true})J"));
    u["rows"] = Json::parse(R"J([{"id": "a", "n": 1}, {"id": "b", "n": 1.0}])J");
    fails_at(u, "/rows/1/n", "is also the value of row 'a'");
    // a format that only looks like 1 once truncated is not 1
    Json f = items_json();
    f["format"] = -4294967295LL;
    fails_at(f, "/format", "expected 1");
    f["format"] = 4294967297LL;
    CHECK_FALSE(issues_of(f).empty());
    // validate_table stops at 1000 problems and says so, like parse_table
    Json many = Json::parse(R"J({"format": 1, "name": "m", "columns": [{"name": "id", "type": "id"},
        {"name": "p", "type": "row", "table": "m", "default": ""}], "rows": []})J");
    for (int i = 0; i < 1200; ++i) many["rows"].push_back(Json{{"id", "r" + std::to_string(i)}, {"p", "nope"}});
    auto md = must_parse(many);
    const auto issues = validate_table(*md, set_of({md}));
    REQUIRE(issues.size() == 1001);
    CHECK(issues.back().code == "too-many");
    CHECK(issues[999].code == "unknown-row");
}

TEST_CASE("table: a list of text can be localized, a list of anything else cannot") {
    const Json col = Json::parse(R"J({"name": "tags", "type": "list", "of": {"type": "text"}, "localized": true})J");
    auto doc = must_parse(with_row(col, Json::parse(R"J({"id": "a", "tags": ["x", "y"]})J")));
    CHECK(doc->columns[1].localized);
    // printed and read back with the key
    auto json = parse_json(print_table(*doc), "x.json");
    REQUIRE(json.ok());
    CHECK((*json)["columns"][1]["localized"] == true);
    CHECK(must_parse(*json)->columns[1].localized);
    // an `of` of another kind says why
    fails_at(with_column(Json::parse(R"J({"name": "n", "type": "list", "of": {"type": "int"}, "localized": true})J")),
             "/columns/1/localized", "only a text column (or a list of text)");
    // the item itself takes none
    fails_at(with_column(Json::parse(R"J({"name": "n", "type": "list", "of": {"type": "text", "localized": true}})J")),
             "/columns/1/of/localized", "not a setting of a list's `of`");
}

TEST_CASE("table: a big table parses and validates") {
    // 20000 rows x 20 columns: the parser and validate_table must not build texts or scan columns per cell
    Json j = Json::parse(R"J({"format": 1, "name": "big", "columns": [{"name": "id", "type": "id"}], "rows": []})J");
    for (int c = 0; c < 19; ++c)
        j["columns"].push_back(Json{{"name", "c" + std::to_string(c)},
                                    {"type", c % 3 == 0   ? "int"
                                             : c % 3 == 1 ? "text"
                                                          : "row"},
                                    {"table", "big"},
                                    {"default", c % 3 == 0   ? Json(0)
                                                : c % 3 == 1 ? Json("")
                                                             : Json("")}});
    // `table` is only a row column's key: drop it elsewhere
    for (int c = 0; c < 19; ++c)
        if (c % 3 != 2) j["columns"][std::size_t(c + 1)].erase("table");
    for (int r = 0; r < 20000; ++r) {
        Json row = Json{{"id", "r" + std::to_string(r)}};
        for (int c = 0; c < 19; ++c) {
            if (c % 3 == 0)
                row["c" + std::to_string(c)] = r % 100;
            else if (c % 3 == 1)
                row["c" + std::to_string(c)] = "t";
            else
                row["c" + std::to_string(c)] = "r0";
        }
        j["rows"].push_back(std::move(row));
    }
    auto doc = must_parse(j, "assets/data/big.table.json");
    CHECK(doc->rows.size() == 20000);
    CHECK(validate_table(*doc, set_of({doc})).empty());
    // an error is still reported with its pointer and the row
    j["rows"][19999]["c2"] = "nope";
    auto bad = must_parse(j, "assets/data/big.table.json");
    const auto issues = validate_table(*bad, set_of({bad}));
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/rows/19999/c2");
    CHECK(issues[0].message.find("row 'r19999', column 'c2': 'nope' is not a row") == 0);
}
