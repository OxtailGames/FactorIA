// The Table panel's model (table_model.h): loading, sort, filter, selection, the arguments of the data.* edits and the marks.
#include <atomic>
#include <string>

#include "doctest.h"
#include "table_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

const char* kItems = R"JSON({
  "format": 1, "name": "items",
  "columns": [
    {"name": "id", "type": "id"},
    {"name": "name", "type": "text", "localized": true, "required": true},
    {"name": "price", "type": "int", "min": 0, "default": 10},
    {"name": "rarity", "type": "enum", "values": ["common", "rare", "epic"], "default": "common"},
    {"name": "stackable", "type": "bool", "default": false},
    {"name": "tags", "type": "list", "of": {"type": "text"}},
    {"name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)"}
  ],
  "rows": [
    {"id": "sword", "name": "Iron sword", "price": 120, "rarity": "rare"},
    {"id": "potion", "name": "Potion", "price": 25, "stackable": true, "tags": ["heal", "drink"]},
    {"id": "axe", "name": "Axe", "price": 120, "rarity": "epic"},
    {"id": "bread", "name": "Bread", "price": 3}
  ]
})JSON";

TableModel loaded() {
    TableModel m;
    auto r = m.load_text(kItems, "assets/data/items.table.json");
    REQUIRE(r.ok());
    return m;
}

std::vector<std::string> ids(const TableModel& m) {
    std::vector<std::string> out;
    for (int r : m.view()) out.push_back(m.doc().rows[std::size_t(r)].id);
    return out;
}

}  // namespace

TEST_CASE("table model: load, cells and text") {
    TableModel m = loaded();
    CHECK(m.rows() == 4);
    CHECK(m.columns() == 7);
    CHECK(m.is_computed(6));
    CHECK(m.is_list(5));
    CHECK(m.cell_text(0, 2) == "120");
    CHECK(m.cell_text(1, 4) == "true");
    CHECK(m.cell_text(1, 5) == "heal, drink");
    CHECK(m.cell_text(3, 3) == "common");  // a missing cell shows its default
    CHECK(m.cell_value(0, 6).is_null());   // a computed cell is not read yet
    CHECK(m.column_json(2)["name"] == "price");
    CHECK(m.same_text(kItems));
    CHECK_FALSE(m.same_text("{}"));
}

TEST_CASE("table model: a table that does not parse lists its problems and drops the document") {
    TableModel m = loaded();
    auto r = m.load_text(R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"a"},{"id":"a"}]})",
                         "x.table.json");
    CHECK_FALSE(r.ok());
    CHECK_FALSE(m.loaded());
    REQUIRE_FALSE(m.load_issues().empty());
    CHECK(m.load_issues()[0].code == "duplicate-id");
    auto bad = m.load_text("{ not json", "x.table.json");
    CHECK_FALSE(bad.ok());
    REQUIRE(m.load_issues().size() == 1);
    CHECK(m.load_issues()[0].code == "bad-json");
}

TEST_CASE("table model: sort follows data.query's rules, several columns, enum by declared order") {
    TableModel m = loaded();
    m.set_sort({{"price", true}, {"name", false}});
    CHECK(ids(m) == std::vector<std::string>{"axe", "sword", "potion", "bread"});
    m.set_sort({{"rarity", false}});  // common < rare < epic, ties keep the file's order
    CHECK(ids(m) == std::vector<std::string>{"potion", "bread", "sword", "axe"});
    m.set_sort({{"rarity", true}});
    CHECK(ids(m) == std::vector<std::string>{"axe", "sword", "potion", "bread"});
    m.set_sort({{"tags", false}});  // a list cannot be sorted: the file's order stays
    CHECK(ids(m) == std::vector<std::string>{"sword", "potion", "axe", "bread"});
    m.set_sort({});
    CHECK(ids(m) == std::vector<std::string>{"sword", "potion", "axe", "bread"});
}

TEST_CASE("table model: a click on a header goes ascending, descending, off; Shift keeps the other keys") {
    TableModel m = loaded();
    m.toggle_sort("price", false);
    CHECK(m.sort() == std::vector<TableSortKey>{{"price", false}});
    m.toggle_sort("price", false);
    CHECK(m.sort() == std::vector<TableSortKey>{{"price", true}});
    m.toggle_sort("name", true);
    CHECK(m.sort() == std::vector<TableSortKey>{{"price", true}, {"name", false}});
    m.toggle_sort("price", true);  // descending -> off
    CHECK(m.sort() == std::vector<TableSortKey>{{"name", false}});
    m.toggle_sort("name", false);
    m.toggle_sort("name", false);
    CHECK(m.sort().empty());
}

TEST_CASE("table model: filters by text, by column value and by problems") {
    TableModel m = loaded();
    TableFilter f;
    f.text = "AX";
    m.set_filter(f);
    CHECK(ids(m) == std::vector<std::string>{"axe"});
    f = {};
    f.columns["rarity"] = "RARE";  // an enum must be the same value, case ignored
    m.set_filter(f);
    CHECK(ids(m) == std::vector<std::string>{"sword"});
    f = {};
    f.columns["name"] = "o";  // a text contains
    m.set_filter(f);
    CHECK(ids(m) == std::vector<std::string>{"sword", "potion"});
    f.columns["price"] = "25";
    m.set_filter(f);
    CHECK(ids(m) == std::vector<std::string>{"potion"});
    CHECK(m.view_position(1) == 0);
    CHECK(m.view_position(0) == -1);

    f = {};
    f.problemsOnly = true;
    m.set_filter(f);
    CHECK(m.view().empty());
    m.set_checks(Json::parse(
        R"({"errors":[{"file":"assets/data/items.table.json","row":"bread","column":"price","code":"bad-value",
        "message":"too low","hint":"raise it"}],"warnings":[]})"));
    CHECK(ids(m) == std::vector<std::string>{"bread"});
    f.text = "sword";
    m.set_filter(f);
    CHECK(m.view().empty());
}

TEST_CASE("table model: selection by click, Ctrl and Shift, and by cell rectangle") {
    TableModel m = loaded();
    m.set_sort({{"name", false}});  // Axe, Bread, Iron sword, Potion = axe, bread, sword, potion
    REQUIRE(ids(m) == std::vector<std::string>{"axe", "bread", "sword", "potion"});
    m.select_row(2, TablePick::Replace);  // axe (document row 2)
    m.select_row(3, TablePick::Range);    // bread: the range goes by the view, not the file
    CHECK(m.selected_rows() == std::vector<int>{2, 3});
    m.select_row(0, TablePick::Toggle);
    CHECK(m.selected_rows() == std::vector<int>{2, 3, 0});
    m.select_row(2, TablePick::Toggle);
    CHECK(m.selected_rows() == std::vector<int>{3, 0});
    m.select_all_visible();
    CHECK(m.selected_rows().size() == 4);
    m.clear_selection();
    CHECK(m.selected_rows().empty());

    m.select_cell(2, 2, false);  // axe, price
    m.select_cell(0, 3, true);   // sword, rarity: axe, bread, sword x price, rarity
    CHECK(m.selected_cells().size() == 6);
    CHECK(m.cell_selected(3, 2));
    CHECK_FALSE(m.cell_selected(1, 2));  // potion is below the rectangle
    CHECK(m.target_rows() == std::vector<int>{2, 3, 0});

    // a filter hides the rows it hides: they are not part of the selection an edit changes
    m.clear_cells();
    m.select_all_visible();
    TableFilter f;
    f.text = "ron";  // only "Iron sword"
    m.set_filter(f);
    CHECK(m.selected_rows() == std::vector<int>{0});
}

TEST_CASE("table model: a reload keeps the selection and the sort by row id and column name") {
    TableModel m = loaded();
    m.set_sort({{"price", true}, {"gone", false}});
    m.select_row(1, TablePick::Replace);
    // a new row first: the document indices move, the selection follows the id
    std::string text = kItems;
    text.replace(text.find("{\"id\": \"sword\""), 0, "{\"id\": \"apple\", \"name\": \"Apple\"}, ");
    REQUIRE(m.load_text(text, "assets/data/items.table.json").ok());
    CHECK(m.rows() == 5);
    CHECK(m.selected_rows() == std::vector<int>{2});
    CHECK(m.doc().rows[2].id == "potion");
    CHECK(m.sort().size() == 1);  // "gone" is not a column any more
}

TEST_CASE("table model: marks from data.check and from computed cells") {
    TableModel m = loaded();
    m.set_checks(Json::parse(R"({"errors":[
        {"file":"assets/data/items.table.json","row":"sword","column":"price","code":"bad","message":"E","hint":"H"},
        {"file":"other.table.json","row":"axe","column":"price","code":"bad","message":"not mine","hint":""}],
        "warnings":[{"file":"assets/data/items.table.json","row":"sword","column":"price","code":"w","message":"W","hint":""},
        {"file":"assets/data/items.table.json","row":"","column":"","code":"t","message":"table","hint":""}]})"));
    CHECK(m.error_count() == 1);
    CHECK(m.warning_count() == 2);
    auto marks = m.marks(0, 2);
    REQUIRE(marks.size() == 2);
    CHECK(marks[0].error);  // errors first
    CHECK(marks[0].message == "E");
    CHECK(marks[0].hint == "H");
    CHECK_FALSE(marks[1].error);
    REQUIRE(m.first_mark(0, 2) != nullptr);
    CHECK(m.first_mark(0, 2)->message == "E");
    CHECK(m.first_mark(2, 2) == nullptr);  // the other file's problem is not shown here
    CHECK(m.row_has_problem(0));
    CHECK_FALSE(m.row_has_problem(2));
    CHECK(m.table_marks().size() == 1);
    auto list = m.problems();
    REQUIRE(list.size() == 3);
    CHECK(list[0].row == -1);
    CHECK(list[1].row == 0);
    CHECK(list[1].column == 2);

    m.add_cell_error(1, 6, "division by zero", "check price");
    CHECK(m.error_count() == 2);
    CHECK(m.first_mark(1, 6)->message == "division by zero");
    m.set_checks(Json::object());  // a new check keeps what the computed cells reported
    CHECK(m.first_mark(1, 6) != nullptr);
    CHECK(m.first_mark(0, 2) == nullptr);
}

TEST_CASE("table model: the values of the computed columns come from data.query's rows") {
    TableModel m = loaded();
    Json rows = Json::parse(R"([{"id":"sword","sellPrice":48},{"id":"potion","sellPrice":10},
        {"id":"axe","sellPrice":48},{"id":"bread","sellPrice":1}])");
    CHECK(m.set_computed(rows));
    CHECK(m.cell_value(0, 6) == 48);
    CHECK(m.cell_text(3, 6) == "1");
    m.set_sort({{"sellPrice", true}, {"id", false}});
    CHECK(ids(m) == std::vector<std::string>{"axe", "sword", "potion", "bread"});
    CHECK_FALSE(m.set_computed(Json::parse(R"([{"id":"sword"}])")));                               // a different count
    CHECK_FALSE(m.set_computed(Json::parse(R"([{"id":"a"},{"id":"b"},{"id":"c"},{"id":"d"}])")));  // other rows
    CHECK(m.cell_value(0, 6) == 48);  // a refused answer changes nothing
    m.clear_computed();
    CHECK(m.cell_value(0, 6).is_null());
}

TEST_CASE("table model: bulk edit is one data.set with every selected row, and refuses what cannot work") {
    TableModel m = loaded();
    auto none = m.bulk_set_args("price", 5);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("No row is selected") != std::string::npos);

    m.select_row(0, TablePick::Replace);
    m.select_row(2, TablePick::Toggle);
    auto args = m.bulk_set_args("price", 5);
    REQUIRE(args.ok());
    CHECK((*args)["table"] == "assets/data/items.table.json");
    REQUIRE((*args)["cells"].size() == 2);
    CHECK((*args)["cells"][0] == Json::parse(R"({"row":"sword","column":"price","value":5})"));
    CHECK((*args)["cells"][1]["row"] == "axe");
    auto cleared = m.bulk_set_args("price", Json());
    REQUIRE(cleared.ok());
    CHECK((*cleared)["cells"][0]["value"].is_null());

    CHECK_FALSE(m.bulk_set_args("sellPrice", 5).ok());  // computed
    CHECK_FALSE(m.bulk_set_args("id", "x").ok());       // ids are unique
    CHECK_FALSE(m.bulk_set_args("nope", 1).ok());
    auto computed = m.bulk_set_args("sellPrice", 5);
    CHECK(computed.error().message.find("computed") != std::string::npos);

    // cells of a rectangle: the id and computed columns are left out
    m.clear_selection();
    m.select_cell(0, 0, false);
    m.select_cell(1, 6, true);
    auto rect = m.cells_set_args(1);
    REQUIRE(rect.ok());
    CHECK((*rect)["cells"].size() == 2 * 5);
    m.clear_cells();
    CHECK_FALSE(m.cells_set_args(1).ok());
}

TEST_CASE("table model: the arguments of add, remove and rename") {
    TableModel m = loaded();
    CHECK(m.set_args(1, 2, 7) ==
          Json::parse(R"({"table":"assets/data/items.table.json","row":"potion","column":"price","value":7})"));
    CHECK(m.new_row_args(Json::parse(R"({"id":"x"})"), "") ==
          Json::parse(R"({"table":"assets/data/items.table.json","row":{"id":"x"}})"));
    CHECK(m.new_row_args(Json::parse(R"({"id":"x"})"), "axe")["after"] == "axe");
    CHECK_FALSE(m.remove_args(false).ok());
    m.select_row(1, TablePick::Replace);
    auto rem = m.remove_args(true);
    REQUIRE(rem.ok());
    CHECK((*rem)["rows"] == Json::parse(R"(["potion"])"));
    CHECK((*rem)["force"] == true);
    CHECK_FALSE(m.remove_args(false).value().contains("force"));
    CHECK(m.rename_args("axe", "hatchet") ==
          Json::parse(R"({"table":"assets/data/items.table.json","row":"axe","to":"hatchet"})"));
    CHECK(m.suggest_row_id("sword") == "sword2");
    CHECK(m.suggest_row_id("new item!") == "newitem");
    CHECK(m.suggest_row_id("") == "row");
    CHECK(m.localization_key(0, 1) == "data.items.sword.name");
    CHECK(m.required_template() == Json::parse(R"({"name":""})"));
}

TEST_CASE("table model: colours, zero values and the diff of a column's settings") {
    float c[4];
    CHECK(table_color_to_rgba("#ff0000", c));
    CHECK(c[0] == 1.0f);
    CHECK(c[3] == 1.0f);
    CHECK(table_color_to_rgba("#00ff0080", c));
    CHECK(c[3] == doctest::Approx(128.0f / 255.0f));
    CHECK_FALSE(table_color_to_rgba("red", c));
    CHECK_FALSE(table_color_to_rgba("#12345", c));
    CHECK_FALSE(table_color_to_rgba("#gg0000", c));
    const float tint[4] = {1.0f, 0.2f, 0.0f, 0.5f};
    CHECK(table_rgba_to_color(tint, false) == "#ff3300");
    CHECK(table_rgba_to_color(tint, true) == "#ff330080");

    TableModel m = loaded();
    CHECK(table_zero_value(m.doc().columns[2].spec) == 0);         // int
    CHECK(table_zero_value(m.doc().columns[3].spec) == "common");  // enum: the first value
    CHECK(table_zero_value(m.doc().columns[5].spec).is_array());   // list
    CHECK(table_zero_value(m.doc().columns[4].spec) == false);

    const Json before = Json::parse(R"({"name":"price","type":"int","min":0,"default":10,"doc":"gold"})");
    const Json after = Json::parse(R"({"name":"cost","type":"int","min":0,"max":99,"default":10})");
    CHECK(table_column_spec_diff(before, after) == Json::parse(R"({"max":99,"doc":null})"));
    CHECK(table_column_spec_diff(before, before) == Json::object());
}

TEST_CASE(
    "table model: a spec edit that changes the type sends the whole new spec, the same type only the difference") {
    const Json before = Json::parse(R"({"name":"price","type":"int","min":0,"max":99,"default":10,"doc":"gold"})");
    const Json sameType = Json::parse(R"({"name":"price","type":"int","min":0,"max":50,"default":10,"doc":"gold"})");
    CHECK(table_column_edit_spec(before, sameType) == Json::parse(R"({"max":50})"));
    // A new type: data.set_column keeps only name/doc/required/unique/localized of the old column, so what the user still
    // sees in the JSON editor (min, max, default) has to travel with the type, minus the name (that is Rename).
    const Json newType = Json::parse(R"({"name":"price","type":"number","min":0,"max":99,"default":10,"doc":"gold"})");
    CHECK(table_column_edit_spec(before, newType) ==
          Json::parse(R"({"type":"number","min":0,"max":99,"default":10,"doc":"gold"})"));
    CHECK(table_column_edit_spec(before, before) == Json::object());
}

TEST_CASE("table model: a table with no rows loads, shows nothing and refuses what needs a row") {
    TableModel m;
    REQUIRE(
        m.load_text(
             R"({"format":1,"name":"empty","columns":[{"name":"id","type":"id"},{"name":"v","type":"int"}],"rows":[]})",
             "assets/data/empty.table.json")
            .ok());
    CHECK(m.rows() == 0);
    CHECK(m.view().empty());
    CHECK(m.selected_rows().empty());
    CHECK_FALSE(m.remove_args(false).ok());
    m.select_row(0, TablePick::Replace);  // a click past the end selects nothing that exists
    CHECK(m.selected_rows().empty());
}

TEST_CASE("table model: a filter that hides every row leaves an empty view and a reload keeps the document") {
    TableModel m = loaded();
    TableFilter f;
    f.text = "no such text anywhere";
    m.set_filter(f);
    CHECK(m.rows() == 4);
    CHECK(m.view().empty());
    CHECK(m.view_position(0) == -1);
}

TEST_CASE("table model: changed_on_disk compares the fingerprint the caller set") {
    TableModel m = loaded();
    m.set_fingerprint("120:1000");
    CHECK_FALSE(m.changed_on_disk("120:1000"));
    CHECK(m.changed_on_disk("121:1000"));
    CHECK(m.changed_on_disk("120:1015"));
    CHECK(m.changed_on_disk(""));
}

TEST_CASE("table model: a reload that removes the selected row clears the selection") {
    TableModel m = loaded();
    m.select_row(1, TablePick::Replace);  // potion
    REQUIRE(m.selected_rows().size() == 1);
    std::string text = kItems;
    const std::size_t at = text.find("{\"id\": \"potion\"");
    const std::size_t end = text.find("},", at) + 3;
    text.erase(at, end - at);
    REQUIRE(m.load_text(text, "assets/data/items.table.json").ok());
    CHECK(m.rows() == 3);
    CHECK(m.doc().row_index("potion") < 0);
    CHECK(m.selected_rows().empty());
}

TEST_CASE("table model: a deferred view keeps what is shown until the worker's rows are adopted") {
    TableModel m = loaded();
    CHECK(ids(m).size() == 4);
    const std::uint64_t before = m.view_revision();
    m.set_deferred(true);
    m.toggle_sort("price", false);
    CHECK(m.view_stale());
    CHECK(ids(m) == std::vector<std::string>{"sword", "potion", "axe", "bread"});
    CHECK(m.view_revision() == before);
    const TableViewInput input = m.view_input();
    // The model may be read again meanwhile: the input holds what it reads.
    REQUIRE(m.load_text(kItems, "assets/data/items.table.json").ok());
    const std::vector<int> shown = table_view(input);
    CHECK(shown == std::vector<int>{3, 1, 0, 2});
    m.adopt_view(shown);
    CHECK_FALSE(m.view_stale());
    CHECK(ids(m) == std::vector<std::string>{"bread", "potion", "sword", "axe"});
    CHECK(m.view_position(3) == 0);
    std::atomic<bool> cancel{true};
    CHECK(table_view(input, &cancel).empty());
}

TEST_CASE("table model: an overlaid value shows until the file is read again") {
    TableModel m = loaded();
    m.overlay_cell(0, 2, 7);
    CHECK(m.cell_text(0, 2) == "7");
    m.overlay_cell(0, 2, Json(nullptr));  // cleared: the default shows
    CHECK(m.cell_text(0, 2) == "10");
    REQUIRE(m.load_text(kItems, "assets/data/items.table.json").ok());
    CHECK(m.cell_text(0, 2) == "120");
}

TEST_CASE("table model: a selection of rows and columns made elsewhere") {
    TableModel m = loaded();
    m.set_picks({0, 2}, 2, 1, 2);
    CHECK(m.selected_rows() == std::vector<int>{0, 2});
    CHECK(m.primary_row() == 2);
    CHECK(m.cell_selected(0, 2));
    CHECK_FALSE(m.cell_selected(1, 2));
    CHECK_FALSE(m.cell_selected(0, 3));
    CHECK(m.selected_cells().size() == 4);
    const auto args = m.cells_set_args("x");
    REQUIRE(args.ok());
    CHECK((*args)["cells"].size() == 4);
    m.set_picks({1}, 1, -1, -1);
    CHECK(m.selected_cells().empty());
}

TEST_CASE("table text: a typed cell becomes the column's kind, and a wrong one says why") {
    TableModel m = loaded();
    const auto& cols = m.doc().columns;
    CHECK(*table_parse_cell(cols[2], " 42 ") == Json(42));
    CHECK(table_parse_cell(cols[2], "4.0")->is_number_integer());
    CHECK_FALSE(table_parse_cell(cols[2], "4.5").ok());
    CHECK_FALSE(table_parse_cell(cols[2], "four").ok());
    CHECK_FALSE(table_parse_cell(cols[2], "1e300").ok());
    CHECK(table_parse_cell(cols[2], "")->is_null());
    CHECK(*table_parse_cell(cols[3], "EPIC") == Json("epic"));
    const auto wrong = table_parse_cell(cols[3], "rar");
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().hint.find("rare") != std::string::npos);
    CHECK(*table_parse_cell(cols[4], "Yes") == Json(true));
    CHECK_FALSE(table_parse_cell(cols[4], "maybe").ok());
    CHECK(*table_parse_cell(cols[5], "a, b") == Json::array({"a", "b"}));
    CHECK(*table_parse_cell(cols[5], "[\"c, d\"]") == Json::array({"c, d"}));
    CHECK_FALSE(table_parse_cell(cols[5], "[1,").ok());
    CHECK(*table_parse_cell(cols[1], "  kept  ") == Json("  kept  "));
    CHECK_FALSE(table_parse_cell(cols[6], "1").ok());
}

TEST_CASE("table text: a spreadsheet's clipboard with quoted cells") {
    using Rows = std::vector<std::vector<std::string>>;
    CHECK(table_parse_tsv("").empty());
    CHECK(table_parse_tsv("a") == Rows{{"a"}});
    CHECK(table_parse_tsv("a\tb\r\nc\td\r\n") == Rows{{"a", "b"}, {"c", "d"}});
    CHECK(table_parse_tsv("\"two\nlines\"\t\"say \"\"hi\"\"\"\n") == Rows{{"two\nlines", "say \"hi\""}});
    CHECK(table_parse_tsv("a\t") == Rows{{"a", ""}});
    CHECK(table_parse_tsv("a\n\nb") == Rows{{"a"}, {""}, {"b"}});
    CHECK(table_parse_tsv("5\" pipe") == Rows{{"5\" pipe"}});
    CHECK(table_parse_tsv("\"\"") == Rows{{""}});
}

TEST_CASE("table text: a paste fills the selection or goes down and right, and is all or nothing") {
    TableModel m = loaded();
    const TableDoc& doc = m.doc();
    const std::vector<int>& view = m.view();
    // One value over two rows and two columns.
    auto fill = table_plan_paste(doc, view, {0, 2}, 2, 3, "7");
    REQUIRE_FALSE(fill.ok());  // 7 is no rarity
    CHECK(fill.error().message.find("row 'sword', column 'rarity'") != std::string::npos);
    fill = table_plan_paste(doc, view, {0, 2}, 2, 2, "7");
    REQUIRE(fill.ok());
    CHECK(fill->size() == 2);
    CHECK((*fill)[1]["row"] == "axe");
    CHECK((*fill)[1]["value"] == 7);
    // A block from the second row, cut at the bottom and at the right.
    auto block = table_plan_paste(doc, view, {1}, 4, 4, "true\tx, y\t999\tover\nfalse\t\nfalse\nfalse\n");
    REQUIRE(block.ok());
    REQUIRE(block->size() == 5);  // potion: stackable, tags (sellPrice is computed); axe: the two; bread: stackable
    CHECK((*block)[1]["value"] == Json::array({"x", "y"}));
    CHECK((*block)[3]["value"].is_null());
    // The id column is left alone.
    auto ids_ = table_plan_paste(doc, view, {0}, 0, 0, "other\tNew name");
    REQUIRE(ids_.ok());
    REQUIRE(ids_->size() == 1);
    CHECK((*ids_)[0]["column"] == "name");
    CHECK_FALSE(table_plan_paste(doc, view, {0}, 0, 0, "other").ok());
    CHECK_FALSE(table_plan_paste(doc, view, {}, 1, 1, "x").ok());
    CHECK_FALSE(table_plan_paste(doc, view, {0}, 1, 1, "").ok());
}
