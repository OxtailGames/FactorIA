// Autotest section T5: the Table panel (docs/EDITOR.md, "Table panel"). Editor::at_section_T5(AtScript&) adds its steps to the script,
// called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/table.h"
#include "shell.h"
#include "sokol_app.h"
#include "table_panel.h"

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
    // `mods`: the modifiers held while the button goes down and up.
    auto click_widget = [this, &step](const std::string& name, int button = 0, unsigned mods = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button, mods] {
            atMods_ = mods;
            inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button);
        });
        step(4, [this, name, button] {
            inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button);
            atMods_ = 0;
        });
    };
    auto key = [this, &step](int code, unsigned mods = 0) {
        step(2, [this, code, mods] {
            atMods_ = mods;
            inject_key(SAPP_EVENTTYPE_KEY_DOWN, code);
            inject_key(SAPP_EVENTTYPE_KEY_UP, code);
            atMods_ = 0;
        });
    };
    // Typed text replaces what the focused box holds.
    auto type_over = [this, &step, key](const std::string& text) {
#ifdef __APPLE__
        key(SAPP_KEYCODE_A, SAPP_MODIFIER_SUPER);
#else
        key(SAPP_KEYCODE_A, SAPP_MODIFIER_CTRL);
#endif
        step(3, [this, text] {
            for (const char ch : text) inject_char(unsigned(ch));
        });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto loaded = [this] { return table_.model && table_.model->loaded(); };
    // Nothing is being read or ordered aside: what the panel shows is the file as it is.
    auto idle = [this, loaded] {
        return loaded() && !table_.reload && !table_.loading.running() && !table_.loading.ready() &&
               !table_.viewing.running() && !table_.viewing.ready() && !table_.model->view_stale();
    };
    auto row_of = [this, loaded](const std::string& id) { return loaded() ? table_.model->doc().row_index(id) : -1; };
    auto cell = [this, row_of](const std::string& id, const std::string& column) -> Json {
        const int r = row_of(id);
        const int c = r >= 0 ? table_.model->column_index(column) : -1;
        return r >= 0 && c >= 0 ? table_.model->cell_value(r, c) : Json();
    };
    auto view_ids = [this, loaded]() {
        std::string out;
        if (!loaded()) return out;
        for (int r : table_.model->view())
            out += (out.empty() ? "" : ",") + table_.model->doc().rows[std::size_t(r)].id;
        return out;
    };
    // The rows picked in the grid, as the panel holds them (the model hears of them when an action needs them).
    auto picked_rows = [this, loaded] {
        std::vector<int> rows;
        if (loaded())
            for (const std::string& id : table_.panel->selection().keys)
                rows.push_back(table_.model->doc().row_index(id));
        return rows;
    };
    auto refused = [this] { return english(table_.panel->error()); };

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
        open_panel("table");
        at_check(open_table_document(items), "the Table panel opens " + items + " (" + table_.loadError + ")");
        s->undo = undo_depth();
    });
    wait_until([this, idle] { return at_visible("tbl:add") && idle(); });
    // On a small display (the macOS CI window is 1024x642) the docked panel is too low for the grid: maximize it.
    step(2, [this] { shell_->layout().maximize("table"); });
    wait_until([this, idle] { return at_visible("tbl:head:price") && shell_->layout().maximized() && idle(); });
    step(3, [this, cell, row_of] {
        const TableModel& m = *table_.model;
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
        at_check(view_ids() == "sword,shield,potion,crown" && table_.model->sort().empty(),
                 "a third click puts the file's order back (" + view_ids() + ")");
    });
    // ---- an id click selects the row
    click_widget("tbl:id:potion");
    step(3, [this, row_of, picked_rows] {
        const auto sel = picked_rows();
        at_check(sel.size() == 1 && sel[0] == row_of("potion"), "a click on an id selects its row");
    });
    // ---- one cell: typed in the grid, a step on the undo stack, undone and redone
    click_widget("tbl:cell:potion:price");
    step(2, [this, s] {
        s->undo = undo_depth();
        for (const char ch : std::string("20")) inject_char(unsigned(ch));
    });
    key(SAPP_KEYCODE_ENTER);
    wait_until(idle);
    step(3, [this, s, cell, refused] {
        at_check(cell("potion", "price") == Json(20),
                 "typing in a cell and Enter writes it (" + cell("potion", "price").dump() + " " + refused() + ")");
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
    wait_until(idle);
    click_widget("tbl:cell:potion:price");
    step(2, [this, s, project_file, items] {
        s->undo = undo_depth();
        s->before = read_file(project_file(items));
        for (const char ch : std::string("99999")) inject_char(unsigned(ch));
    });
    key(SAPP_KEYCODE_ENTER);
    wait_until([this] { return at_visible("tbl:error:dismiss"); });  // the write runs aside
    wait_until(idle);
    step(4, [this, s, project_file, items, refused] {
        at_check(refused().find("price") != std::string::npos && refused().size() > 30,
                 "a price of 99999 (the column's max is 9999) is refused, with the command's message: " + refused());
        at_check(read_file(project_file(items)) == s->before, "...and the file is as it was");
        at_check(undo_depth() == s->undo, "...with no undo step");
    });
    click_widget("tbl:error:dismiss");
    // ---- bulk set with real clicks: two rows, one column, one step
    click_widget("tbl:id:sword");
    click_widget("tbl:id:shield", 0, SAPP_MODIFIER_SHIFT);
    step(3, [this, picked_rows] {
        at_check(picked_rows().size() == 2, "Shift+click selects the rows from one to the other");
    });
    click_widget("tbl:bulk");
    wait_until([this] { return at_visible("tbl:bulk:column"); });
    click_widget("tbl:bulk:column");
    wait_until([this] { return at_visible("tbl:bulk:column:price"); });
    click_widget("tbl:bulk:column:price");
    wait_until([this] { return at_visible("tbl:bulk:value"); });
    click_widget("tbl:bulk:value");
    type_over("50");
    step(3, [this, s] { s->undo = undo_depth(); });
    click_widget("tbl:bulk:apply");
    step(4, [this, s, cell, refused] {
        at_check(cell("sword", "price") == Json(50) && cell("shield", "price") == Json(50) &&
                     cell("potion", "price") == Json(15),
                 "Bulk set gave the two selected rows the price 50 and left the others " + refused());
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this, cell] {
        at_check(cell("sword", "price") == Json(120) && cell("shield", "price") == Json(60),
                 "one Undo puts both prices back");
    });
    // ---- filters: the box, the value of one column (the header's menu), Problems only, Reset view
    wait_until(idle);
    click_widget("tbl:filter");
    type_over("SWOR");
    step(4, [this, view_ids] { at_check(view_ids() == "sword", "the text filter ignores case (" + view_ids() + ")"); });
    click_widget("tbl:resetview");
    step(3, [this, view_ids] {
        at_check(view_ids() == "sword,shield,potion,crown", "Reset view shows every row (" + view_ids() + ")");
    });
    click_widget("tbl:head:rarity", 1);
    wait_until([this] { return at_visible("tbl:colmenu:filter"); });
    click_widget("tbl:colmenu:filter");
    type_over("epic");
    step(4, [this, view_ids] {
        at_check(view_ids() == "crown", "the filter of one column's value shows its rows (" + view_ids() + ")");
    });
    key(SAPP_KEYCODE_ENTER);   // keeps what was typed
    key(SAPP_KEYCODE_ESCAPE);  // closes the menu
    wait_until([this] { return at_visible("tbl:resetview"); });
    click_widget("tbl:resetview");
    click_widget("tbl:problems");
    step(4, [this, view_ids] {
        at_check(view_ids() == "sword", "Problems only keeps the row with the marked cell (" + view_ids() + ")");
    });
    click_widget("tbl:problems");
    step(3, [this] { at_check(table_.model->view().size() == 4, "unticked, every row is shown again"); });
    // ---- Add row and Remove with real clicks
    step(2, [this, s] {
        s->undo = undo_depth();
        s->rows = table_.model->rows();
    });
    click_widget("tbl:add");
    step(4, [this, s, row_of, picked_rows, refused] {
        at_check(table_.model->rows() == s->rows + 1 && row_of("new_row") >= 0,
                 "Add row makes a row with a new id: " + refused());
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        const auto sel = picked_rows();
        at_check(sel.size() == 1 && sel[0] == row_of("new_row"), "...and selects it");
    });
    wait_until(idle);
    click_widget("tbl:remove");
    step(4, [this, s, row_of, refused] {
        at_check(table_.model->rows() == s->rows && row_of("new_row") < 0,
                 "Remove takes the selected row out again: " + refused());
        at_check(undo_depth() == s->undo + 2, "...as a second undo step");
        undo();
    });
    step(3, [this, row_of] {
        at_check(row_of("new_row") >= 0, "Undo brings the removed row back");
        undo();
    });
    step(3, [this, s] {
        at_check(table_.model->rows() == s->rows && undo_depth() == s->undo, "Undo of Add row removes it");
    });
    // ---- a row another table refers to is not removed; Do it anyway removes it
    wait_until(idle);
    click_widget("tbl:id:sword");
    step(2, [this, s] { s->undo = undo_depth(); });
    click_widget("tbl:remove");
    wait_until([this] { return at_visible("tbl:force"); });
    step(3, [this, s, row_of, refused] {
        at_check(row_of("sword") >= 0 && undo_depth() == s->undo,
                 "Remove of a referenced row is refused and changes nothing");
        at_check(refused().find("data.remove") != std::string::npos,
                 "...the panel shows the refusal and offers to force it: " + refused());
        const Json& data = table_.panel->error_data();
        at_check(data.is_object() && data.contains("references"), "...with the list of references");
    });
    click_widget("tbl:force");
    step(4, [this, s, row_of] {
        at_check(row_of("sword") < 0 && undo_depth() == s->undo + 1, "Do it anyway removes the row as one undo step");
        undo();
    });
    step(3, [this, row_of] { at_check(row_of("sword") >= 0, "Undo brings the forced removal back"); });
    // ---- rename: the other table's cells follow
    wait_until(idle);
    step(2, [this, s, loot, project_file, row_of] {
        s->undo = undo_depth();
        const TableEditResult r =
            table_edit("at:rename", "data.rename_row", table_.model->rename_args("potion", "elixir"));
        at_check(r.ok && row_of("elixir") >= 0, "data.rename_row renames the row: " + r.error);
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
    // ---- the row picker of another table's `row` column: a list of the referenced table's ids
    step(2, [this, loot, s] {
        s->undo = undo_depth();
        at_check(open_table_document(loot), "the loot table opens (" + table_.loadError + ")");
        at_check(table_row_ids("items").size() == 4, "the picker's list is the ids of the table the column names");
    });
    wait_until([this, idle] { return at_visible("tbl:cell:chest1:item") && idle(); });
    click_widget("tbl:cell:chest1:item");
    key(SAPP_KEYCODE_ENTER);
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
    auto colmenu = [this, click_widget, wait_until, idle](const std::string& head, const std::string& request) {
        wait_until([this, head, idle] { return at_visible("tbl:head:" + head) && idle(); });
        click_widget("tbl:head:" + head, 1);
        wait_until([this, request] { return at_visible("tbl:colmenu:" + request); });
        click_widget("tbl:colmenu:" + request);
    };
    step(2, [this, items, s] {
        at_check(open_table_document(items), "the items table opens again");
        s->undo = undo_depth();
    });
    colmenu("price", "addcol");
    wait_until([this] { return at_visible("tbl:column:json"); });
    step(2, [this] {
        table_.panel->column_editor().set_text(R"({"name": "weight", "type": "number", "min": 0, "default": 1})");
        shell_->ui().invalidate();
    });
    click_widget("tbl:column:apply");
    step(4, [this, s, refused] {
        at_check(table_.model->column_index("weight") == 3 && table_.model->columns() == 9,
                 "Add column puts a column after the one the menu was opened on (" + refused() + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model->column_index("weight") < 0 && table_.model->columns() == 8,
                 "Undo takes the column out again");
    });
    colmenu("price", "renamecol");
    wait_until([this] { return at_visible("tbl:renamecol:apply"); });
    step(3, [this] {  // the box has the keyboard focus with its text selected: typing replaces the name
        for (const char ch : std::string("cost")) inject_char(unsigned(ch));
    });
    click_widget("tbl:renamecol:apply");
    step(4, [this, s, refused] {
        const int c = table_.model->column_index("cost");
        at_check(c == 2 && table_.model->column_index("price") < 0,
                 "Rename column renames it in the schema to what was typed (" + refused() + ")");
        const int sell = table_.model->column_index("sellPrice");
        at_check(sell >= 0 && table_.model->doc().columns[std::size_t(sell)].expr.find("cost") != std::string::npos,
                 "...and in the expression of the computed column that reads it");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model->column_index("price") == 2 && table_.model->column_index("cost") < 0,
                 "Undo gives the name back");
    });
    colmenu("name", "right");
    step(4, [this, s, refused] {
        at_check(table_.model->column_index("name") == 2 && table_.model->column_index("price") == 1,
                 "Move right swaps the column with the next one (" + refused() + ")");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        at_check(table_.model->column_index("name") == 1 && table_.model->column_index("price") == 2,
                 "Undo puts the order back");
    });
    // A new type keeps only a few settings in the engine, so the panel sends every setting of the edited column.
    colmenu("price", "editcol");
    wait_until([this] { return at_visible("tbl:column:json"); });
    step(2, [this] {
        Json col = table_.model->column_json(table_.model->column_index("price"));
        col["type"] = "number";
        table_.panel->column_editor().set_text(col.dump(2));
        shell_->ui().invalidate();
    });
    click_widget("tbl:column:apply");
    step(4, [this, s, refused] {
        const int c = table_.model->column_index("price");
        const TableColumn& col = table_.model->doc().columns[std::size_t(c)];
        at_check(col.spec.type == TableColumnType::Number,
                 "Edit column turned an int column into a number column (" + refused() + ")");
        at_check(col.spec.min && *col.spec.min == 0 && col.spec.max && *col.spec.max == 9999,
                 "...and the range the user still saw in the JSON is still there");
        at_check(undo_depth() == s->undo + 1, "...as one undo step");
        undo();
    });
    step(3, [this] {
        const TableColumn& col = table_.model->doc().columns[std::size_t(table_.model->column_index("price"))];
        at_check(col.spec.type == TableColumnType::Int, "Undo gives the type back");
    });
    // A computed column of the same table reads `price`: the removal is refused, and "Do it anyway" is not offered.
    colmenu("price", "removecol");
    wait_until([this] { return at_visible("tbl:removecol:confirm"); });
    click_widget("tbl:removecol:confirm");
    step(4, [this, s, refused] {
        at_check(table_.model->column_index("price") == 2 && undo_depth() == s->undo,
                 "Remove column is refused while a computed column reads it");
        at_check(refused().find("data.remove_column") != std::string::npos && !at_visible("tbl:force"),
                 "...the panel shows the refusal and does not offer to force what force cannot do: " + refused());
    });
    wait_until([this] { return at_visible("tbl:error:dismiss"); });
    click_widget("tbl:error:dismiss");
    // The `gear` table's computed column reads `rarity`: another table only, so the refusal offers "Do it anyway".
    colmenu("rarity", "removecol");
    wait_until([this] { return at_visible("tbl:removecol:confirm"); });
    click_widget("tbl:removecol:confirm");
    wait_until([this] { return at_visible("tbl:force"); });
    step(2, [this, s, refused] {
        at_check(table_.model->column_index("rarity") >= 0 && undo_depth() == s->undo,
                 "a column that another table reads is refused, with Do it anyway offered: " + refused());
    });
    click_widget("tbl:force");
    step(4, [this, s] {
        at_check(table_.model->column_index("rarity") < 0 && undo_depth() == s->undo + 1,
                 "Do it anyway removes the column as one undo step");
        undo();
    });
    step(3,
         [this] { at_check(table_.model->column_index("rarity") >= 0, "Undo brings the column and its cells back"); });
    // ---- Used by: the loot table refers to this one
    step(2, [this] { table_scan_used_by(true); });
    wait_until([this] { return table_.usedByAsked && !table_.usedBy.running() && !table_.usedBy.ready(); });
    step(2, [this] {
        bool found = false;
        for (const std::string& line : table_.usedByLines)
            found = found || line.find("loot.table.json") != std::string::npos;
        at_check(table_.usedByOk && found, "Used by lists the table that has a row column pointing here (" +
                                               std::to_string(table_.usedByLines.size()) + " lines)");
    });
    // ---- 4000 rows: only the rows on screen are declared
    step(2,
         [this, big] { at_check(open_table_document(big), "a table of 4000 rows opens (" + table_.loadError + ")"); });
    wait_until([this, idle] { return at_visible("tbl:id:r0") && idle() && table_.model->rows() == 4000; });
    step(3, [this] {
        const std::size_t nodes = shell_->ui().nodes().size();
        at_check(nodes < 2000 && !at_visible("tbl:id:r3500"),
                 "the grid declares only the rows on screen (" + std::to_string(nodes) + " nodes for 4000 rows)");
        table_.panel->select_cell(shell_->ui(), "r3500", "n");
        shell_->ui().invalidate();
    });
    wait_until([this] { return at_visible("tbl:id:r3500"); });
    step(2,
         [this] { at_check(shell_->ui().nodes().size() < 2000, "scrolled far down, still only the rows on screen"); });
    step(2, [this, items] {
        at_check(open_table_document(items), "the first table opens again");
        dirty_ = false;
    });
}

}  // namespace fa::editor
