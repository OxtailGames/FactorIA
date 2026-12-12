// Autotest section T5: the Table panel (docs/EDITOR.md, "Table panel"). Editor::at_section_T5(AtScript&) adds its steps to the script,
// called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/table.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

const char* const kItemsTable = R"JSON({
  "format": 1,
  "name": "items",
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "name", "type": "text", "localized": true, "required": true },
    { "name": "price", "type": "int", "min": 0, "max": 9999, "default": 10 },
    { "name": "rarity", "type": "enum", "values": ["common", "rare", "epic"], "default": "common" },
    { "name": "tint", "type": "color", "default": "#ffffff" },
    { "name": "tags", "type": "list", "of": { "type": "text" } },
    { "name": "icon", "type": "asset", "assetType": "texture" },
    { "name": "sellPrice", "type": "computed", "result": "number", "expr": "round(price * 0.4)" }
  ],
  "rows": [
    { "id": "sword", "name": "Sword", "price": 120, "rarity": "rare", "tags": ["metal"], "icon": "assets/missing.png" },
    { "id": "shield", "name": "Shield", "price": 60 },
    { "id": "potion", "name": "Potion", "price": 15, "tint": "#ff3344" },
    { "id": "crown", "name": "Crown", "price": 900, "rarity": "epic" }
  ]
}
)JSON";

const char* const kGearTable = R"JSON({
  "format": 1,
  "name": "gear",
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "item", "type": "row", "table": "items", "required": true },
    { "name": "rar", "type": "computed", "result": "text", "expr": "item.rarity" }
  ],
  "rows": [
    { "id": "g1", "item": "shield" }
  ]
}
)JSON";

const char* const kLootTable = R"JSON({
  "format": 1,
  "name": "loot",
  "columns": [
    { "name": "id", "type": "id" },
    { "name": "item", "type": "row", "table": "items", "required": true },
    { "name": "chance", "type": "number", "min": 0, "max": 1, "default": 1 }
  ],
  "rows": [
    { "id": "chest1", "item": "sword", "chance": 0.5 },
    { "id": "chest2", "item": "potion" }
  ]
}
)JSON";

std::string big_table(int rows) {
    std::string out;
    out = "{\"format\":1,\"name\":\"big\",\"columns\":[{\"name\":\"id\",\"type\":\"id\"},{\"name\":\"n\",\"type\":"
          "\"int\"}],\"rows\":[";
    for (int i = 0; i < rows; ++i) {
        if (i) out += ',';
        out += "{\"id\":\"r" + std::to_string(i) + "\",\"n\":" + std::to_string(i % 97) + "}";
    }
    return out + "]}\n";
}

}  // namespace

void Editor::at_section_T5(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ T5. The Table panel
    struct Ts {
        std::size_t undo = 0;
        std::string before;
        int rows = 0;
    };
    auto s = std::make_shared<Ts>();
    const std::string items = "assets/data/items.table.json";
    const std::string loot = "assets/data/loot.table.json";
    const std::string big = "assets/data/big.table.json";
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto row_of = [this](const std::string& id) {
        return table_.model.loaded() ? table_.model.doc().row_index(id) : -1;
    };
    auto cell = [this, row_of](const std::string& id, const std::string& column) -> Json {
        const int r = row_of(id);
        const int c = table_.model.column_index(column);
        return r >= 0 && c >= 0 ? table_.model.cell_value(r, c) : Json();
    };
    auto view_ids = [this]() {
        std::string out;
        for (int r : table_.model.view()) out += (out.empty() ? "" : ",") + table_.model.doc().rows[std::size_t(r)].id;
        return out;
    };

    // ---- the fixture tables, and the panel on the first one
    step(2, [this, s, items, loot, big, project_file] {
        stop();
        write_file(project_file(items), kItemsTable);
        write_file(project_file(loot), kLootTable);
        write_file(project_file(big), big_table(4000));
        write_file(project_file("assets/data/gear.table.json"), kGearTable);
        clear_table_cache();
        project_files_changed();
        table_ = TableUi{};
        showTable_ = true;
        focus_window("Table");
        at_check(open_table_document(items), "the Table panel opens " + items + " (" + table_.loadError + ")");
        s->undo = undo_depth();
    });
    wait_until([this] { return at_visible("tbl:add") && table_.model.loaded(); });
    // On a small display (the macOS CI window is 1024x642) the docked panel is too low for the grid and the strip below it: float it.
    step(2, [] {
        if (ImGuiWindow* w = panel_window("Table")) ImGui::DockContextQueueUndockWindow(GImGui, w);
    });
    step(4, [] {
        ImGui::SetWindowPos("Table", ImVec2(20, 40));
        ImGui::SetWindowSize("Table", ImVec2(980, 560));
    });
    wait_until(
        [this] { return at_visible("tbl:add") && panel_floating("Table") && table_.valuesVersion == table_.version; });
    step(3, [this, cell, row_of] {
        const TableModel& m = table_.model;
        at_check(m.rows() == 4 && m.columns() == 8, "the table has 4 rows and 8 columns (" + std::to_string(m.rows()) +
                                                        ", " + std::to_string(m.columns()) + ")");
        at_check(at_visible("tbl:head:price") && at_visible("tbl:id:sword") && at_visible("tbl:cell:sword:price") &&
                     at_visible("tbl:cell:sword:rarity") && at_visible("tbl:cell:sword:tint"),
                 "the headers, the id cells and the typed cells of the first row are drawn");
        at_check(cell("sword", "sellPrice").is_number() && std::llround(cell("sword", "sellPrice").get<double>()) == 48,
                 "the computed column shows its value (round(120 * 0.4) = 48): " + cell("sword", "sellPrice").dump());
        const TableMark* mark = m.first_mark(row_of("sword"), m.column_index("icon"));
        at_check(mark != nullptr && mark->error && !mark->message.empty(),
                 "data.check's problem (the icon file is missing) is marked on its cell with a message");
        at_check(m.first_mark(row_of("shield"), m.column_index("price")) == nullptr,
                 "a cell with no problem has no mark");
        at_check(m.error_count() >= 1, "the error is counted");
    });
    // ---- sort by clicking the header: ascending, descending, off
    click_widget("tbl:head:price");
    step(3, [this, view_ids] {
        at_check(view_ids() == "potion,shield,sword,crown",
                 "a click on the price header sorts ascending (" + view_ids() + ")");
    });
    click_widget("tbl:head:price");
    step(3, [this, view_ids] {
        at_check(view_ids() == "crown,sword,shield,potion", "a second click sorts descending (" + view_ids() + ")");
    });
    click_widget("tbl:head:price");
    step(3, [this, view_ids] {
        at_check(view_ids() == "sword,shield,potion,crown" && table_.model.sort().empty(),
                 "a third click puts the file's order back (" + view_ids() + ")");
    });
    // ---- an id click selects the row
    click_widget("tbl:id:potion");
    step(3, [this, row_of] {
        const auto sel = table_.model.selected_rows();
        at_check(sel.size() == 1 && sel[0] == row_of("potion"), "a click on an id selects its row");
    });
    // ---- one cell: a step on the undo stack, undone and redone
    step(2, [this, s, cell] {
        s->undo = undo_depth();
        std::string err;
        const int r = table_.model.doc().row_index("potion");
        const bool ok = table_edit("at:price", "data.set",
                                   table_.model.set_args(r, table_.model.column_index("price"), Json(20)), &err);
        at_check(ok, "data.set on a cell works: " + err);
        at_check(cell("potion", "price") == Json(20),
                 "...the model shows the new value (" + cell("potion", "price").dump() + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, s, cell] {
        at_check(cell("potion", "price") == Json(15) && undo_depth() == s->undo, "Undo puts the value back");
        redo();
    });
    step(3, [this, s, cell] {
        at_check(cell("potion", "price") == Json(20) && undo_depth() == s->undo + 1, "Redo makes the edit again");
        undo();
    });
    // ---- a value outside the column's range is refused with its message, and nothing changes
    step(3, [this, s, project_file, items] {
        s->undo = undo_depth();
        s->before = read_file(project_file(items));
        std::string err;
        const int r = table_.model.doc().row_index("potion");
        const bool ok = table_edit("at:bad", "data.set",
                                   table_.model.set_args(r, table_.model.column_index("price"), Json(99999)), &err);
        at_check(!ok, "a price of 99999 (the column's max is 9999) is refused");
        at_check(table_.error.find("price") != std::string::npos && table_.error.size() > 30,
                 "...the panel keeps the command's message and hint: " + table_.error);
        at_check(read_file(project_file(items)) == s->before, "...and the file is as it was");
        at_check(undo_depth() == s->undo, "...with no undo step");
        table_.error.clear();
    });
    // ---- bulk set with real clicks: two rows, one column, one step
    step(2, [this, row_of] {
        table_.model.select_row(row_of("sword"), TablePick::Replace);
        table_.model.select_row(row_of("shield"), TablePick::Toggle);
        table_.bulkColumn = "price";
        table_.bulkSeen.clear();
    });
    click_widget("tbl:bulk");
    wait_until([this] { return at_visible("tbl:bulk:apply"); });
    step(3, [this, s] {
        s->undo = undo_depth();
        table_.bulkValue = Json(50);
    });
    click_widget("tbl:bulk:apply");
    step(4, [this, s, cell] {
        at_check(cell("sword", "price") == Json(50) && cell("shield", "price") == Json(50) &&
                     cell("potion", "price") == Json(15),
                 "Bulk set gave the two selected rows the price 50 and left the others");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, cell] {
        at_check(cell("sword", "price") == Json(120) && cell("shield", "price") == Json(60),
                 "one Undo puts both prices back");
    });
    // ---- filters
    step(2, [this, view_ids] {
        TableModel& m = table_.model;
        TableFilter f;
        f.text = "SWOR";
        m.set_filter(f);
        at_check(view_ids() == "sword", "the text filter ignores case (" + view_ids() + ")");
        f = TableFilter{};
        f.columns["rarity"] = "epic";
        m.set_filter(f);
        at_check(view_ids() == "crown", "the filter of one column's value shows its rows (" + view_ids() + ")");
        f = TableFilter{};
        f.problemsOnly = true;
        m.set_filter(f);
        at_check(view_ids() == "sword", "Problems only keeps the row with the marked cell (" + view_ids() + ")");
        m.set_filter(TableFilter{});
        at_check(m.view().size() == 4, "an empty filter shows every row");
    });
    // ---- Add row and Remove with real clicks
    step(2, [this, s] {
        table_.model.clear_selection();
        s->undo = undo_depth();
        s->rows = table_.model.rows();
    });
    click_widget("tbl:add");
    step(4, [this, s, row_of] {
        at_check(table_.model.rows() == s->rows + 1 && row_of("new_row") >= 0,
                 "Add row makes a row with a new id: " + table_.error);
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        const auto sel = table_.model.selected_rows();
        at_check(sel.size() == 1 && sel[0] == row_of("new_row"), "...and selects it");
    });
    click_widget("tbl:remove");
    step(4, [this, s, row_of] {
        at_check(table_.model.rows() == s->rows && row_of("new_row") < 0,
                 "Remove takes the selected row out again: " + table_.error);
        at_check(undo_depth() == s->undo + 2, "...as a second undo step");
        undo();
    });
    step(3, [this, s, row_of] {
        at_check(row_of("new_row") >= 0, "Undo brings the removed row back");
        undo();
    });
    step(3, [this, s] {
        at_check(table_.model.rows() == s->rows && undo_depth() == s->undo, "Undo of Add row removes it");
    });
    // ---- a row another table refers to is not removed; Do it anyway removes it
    step(2, [this, s, row_of] {
        s->undo = undo_depth();
        table_.model.select_row(row_of("sword"), TablePick::Replace);
    });
    click_widget("tbl:remove");
    wait_until([this] { return at_visible("tbl:force"); });
    step(3, [this, s, row_of] {
        at_check(row_of("sword") >= 0 && undo_depth() == s->undo,
                 "Remove of a referenced row is refused and changes nothing");
        at_check(table_.error.find("data.remove") != std::string::npos && table_.forceCommand == "data.remove",
                 "...the panel shows the refusal and offers to force it: " + table_.error);
        at_check(table_.errorData.is_object() && table_.errorData.contains("references"),
                 "...with the list of references");
    });
    click_widget("tbl:force");
    step(4, [this, s, row_of] {
        at_check(row_of("sword") < 0 && undo_depth() == s->undo + 1, "Do it anyway removes the row as one undo step");
        undo();
    });
    step(3, [this, row_of] { at_check(row_of("sword") >= 0, "Undo brings the forced removal back"); });
    // ---- rename: the other table's cells follow
    step(2, [this, s, loot, project_file, row_of] {
        s->undo = undo_depth();
        std::string err;
        const bool ok = table_edit("at:rename", "data.rename_row", table_.model.rename_args("potion", "elixir"), &err);
        at_check(ok && row_of("elixir") >= 0, "data.rename_row renames the row: " + err);
        const std::string text = read_file(project_file(loot));
        at_check(text.find("elixir") != std::string::npos && text.find("potion") == std::string::npos,
                 "...and the cell of the other table that referred to it");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, loot, project_file, row_of] {
        const std::string text = read_file(project_file(loot));
        at_check(row_of("potion") >= 0 && text.find("potion") != std::string::npos &&
                     text.find("elixir") == std::string::npos,
                 "Undo gives back the name in both files");
    });
    // ---- the row picker of another table's `row` column: a combo of the referenced table's ids
    step(2, [this, loot, s] {
        s->undo = undo_depth();
        at_check(open_table_document(loot), "the loot table opens (" + table_.loadError + ")");
        at_check(table_row_ids("items").size() == 4, "the picker's list is the ids of the table the column names");
    });
    wait_until([this] { return at_visible("tbl:cell:chest1:item") && table_.valuesVersion == table_.version; });
    click_widget("tbl:cell:chest1:item");
    wait_until([this] { return at_visible("tbl:rowpick:crown"); });
    click_widget("tbl:rowpick:crown");
    step(4, [this, s, cell] {
        at_check(cell("chest1", "item") == Json("crown"),
                 "picking an id writes it to the cell (" + cell("chest1", "item").dump() + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, cell] { at_check(cell("chest1", "item") == Json("sword"), "Undo puts the old row back"); });
    // ---- the column menu: a right click on a header, then the item
    auto colmenu = [this, click_widget, wait_until](const std::string& head, const std::string& request) {
        click_widget("tbl:head:" + head, 1);
        wait_until([this, request] { return at_visible("tbl:colmenu:" + request); });
        click_widget("tbl:colmenu:" + request);
    };
    step(2, [this, items, s] {
        at_check(open_table_document(items), "the items table opens again");
        s->undo = undo_depth();
    });
    wait_until([this] { return at_visible("tbl:head:price") && table_.valuesVersion == table_.version; });
    colmenu("price", "addcol");
    wait_until([this] { return at_visible("tbl:column:json"); });
    step(2, [this] { table_.columnText = R"({"name": "weight", "type": "number", "min": 0, "default": 1})"; });
    click_widget("tbl:column:apply");
    step(4, [this, s] {
        at_check(table_.model.column_index("weight") == 3 && table_.model.columns() == 9,
                 "Add column puts a column after the one the menu was opened on (" + table_.error + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model.column_index("weight") < 0 && table_.model.columns() == 8,
                 "Undo takes the column out again");
    });
    colmenu("price", "renamecol");
    wait_until([this] { return at_visible("tbl:renamecol:apply"); });
    step(3, [this] {  // the box has the keyboard focus with its text selected: typing replaces the name
        for (const char ch : std::string("cost")) inject_char(unsigned(ch));
    });
    step(3, [this] { at_check(table_.renameTo == "cost", "the new name was typed into the box: " + table_.renameTo); });
    click_widget("tbl:renamecol:apply");
    step(4, [this, s] {
        const int c = table_.model.column_index("cost");
        at_check(c == 2 && table_.model.column_index("price") < 0,
                 "Rename column renames it in the schema (" + table_.error + ")");
        const int sell = table_.model.column_index("sellPrice");
        at_check(sell >= 0 && table_.model.doc().columns[std::size_t(sell)].expr.find("cost") != std::string::npos,
                 "...and in the expression of the computed column that reads it");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model.column_index("price") == 2 && table_.model.column_index("cost") < 0,
                 "Undo gives the name back");
    });
    colmenu("name", "right");
    step(4, [this, s] {
        at_check(table_.model.column_index("name") == 2 && table_.model.column_index("price") == 1,
                 "Move right swaps the column with the next one (" + table_.error + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model.column_index("name") == 1 && table_.model.column_index("price") == 2,
                 "Undo puts the order back");
    });
    // A new type keeps only a few settings in the engine, so the panel sends every setting of the edited column.
    colmenu("price", "editcol");
    wait_until([this] { return at_visible("tbl:column:json"); });
    step(2, [this] {
        Json col = table_.model.column_json(table_.model.column_index("price"));
        col["type"] = "number";
        table_.columnText = col.dump(2);
    });
    click_widget("tbl:column:apply");
    step(4, [this, s] {
        const int c = table_.model.column_index("price");
        const TableColumn& col = table_.model.doc().columns[std::size_t(c)];
        at_check(col.spec.type == TableColumnType::Number,
                 "Edit column turned an int column into a number column (" + table_.error + ")");
        at_check(col.spec.min && *col.spec.min == 0 && col.spec.max && *col.spec.max == 9999,
                 "...and the range the user still saw in the JSON is still there");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        const TableColumn& col = table_.model.doc().columns[std::size_t(table_.model.column_index("price"))];
        at_check(col.spec.type == TableColumnType::Int, "Undo gives the type back");
    });
    // A computed column of the same table reads `price`: the removal is refused, and "Do it anyway" is not offered.
    colmenu("price", "removecol");
    wait_until([this] { return at_visible("tbl:removecol:confirm"); });
    click_widget("tbl:removecol:confirm");
    step(4, [this, s] {
        at_check(table_.model.column_index("price") == 2 && undo_depth() == s->undo,
                 "Remove column is refused while a computed column reads it");
        at_check(table_.error.find("data.remove_column") != std::string::npos && table_.forceCommand.empty() &&
                     !at_visible("tbl:force"),
                 "...the panel shows the refusal and does not offer to force what force cannot do: " + table_.error);
        table_.error.clear();
        table_.errorData = Json();
    });
    // The `gear` table's computed column reads `rarity`: another table only, so the refusal offers "Do it anyway".
    colmenu("rarity", "removecol");
    wait_until([this] { return at_visible("tbl:removecol:confirm"); });
    click_widget("tbl:removecol:confirm");
    wait_until([this] { return at_visible("tbl:force"); });
    step(2, [this, s] {
        at_check(table_.model.column_index("rarity") >= 0 && table_.forceCommand == "data.remove_column" &&
                     undo_depth() == s->undo,
                 "a column that another table reads is refused, with Do it anyway offered: " + table_.error);
    });
    click_widget("tbl:force");
    step(4, [this, s] {
        at_check(table_.model.column_index("rarity") < 0 && undo_depth() == s->undo + 1,
                 "Do it anyway removes the column as one undo step");
        undo();
    });
    step(3,
         [this] { at_check(table_.model.column_index("rarity") >= 0, "Undo brings the column and its cells back"); });
    // ---- Used by: the loot table refers to this one
    step(2, [this] { table_start_used_by(); });
    wait_until([this] { return table_.usedByAsked && !table_.usedBy.running() && !table_.usedBy.ready(); });
    step(2, [this] {
        bool found = false;
        for (const std::string& line : table_.usedByLines)
            found = found || line.find("loot.table.json") != std::string::npos;
        at_check(table_.usedByOk && found, "Used by lists the table that has a row column pointing here (" +
                                               std::to_string(table_.usedByLines.size()) + " lines)");
    });
    // ---- 4000 rows: only the rows on screen are drawn
    step(2,
         [this, big] { at_check(open_table_document(big), "a table of 4000 rows opens (" + table_.loadError + ")"); });
    wait_until([this] { return at_visible("tbl:add") && table_.model.rows() == 4000 && table_.drawnRows > 0; });
    step(3, [this] {
        at_check(table_.model.rows() == 4000 && table_.drawnRows > 0 && table_.drawnRows < 150,
                 "the grid draws only the rows on screen (" + std::to_string(table_.drawnRows) + " of 4000)");
        table_.scrollToRow = 3500;
    });
    step(6, [this] {
        at_check(table_.drawnRows < 150, "scrolling to a row far down still draws only the rows on screen (" +
                                             std::to_string(table_.drawnRows) + ")");
    });
    step(2, [this, items] {
        at_check(open_table_document(items), "the first table opens again");
        dirty_ = false;
    });
}

}  // namespace fa::editor
