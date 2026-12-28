// The Table panel built headless: what a still one costs, that a huge table builds what a small one does, and that the
// grid's keyboard, a paste and a picker end in the data.* calls they should.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/lists.h"
#include "shell.h"
#include "table_model.h"
#include "table_panel.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::editor::TableEditResult;
using fa::editor::TableHost;
using fa::editor::TableModel;
using fa::editor::TablePanel;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

constexpr const char* kPath = "assets/data/a.table.json";

// `rows` rows of an id, `columns` number columns "n0".. and an enum "kind".
std::string table_text(int rows, int columns) {
    std::string out = R"({"format":1,"name":"a","columns":[{"name":"id","type":"id"})";
    out += R"(,{"name":"kind","type":"enum","values":["ox","ant"],"default":"ox"})";
    for (int c = 0; c < columns; ++c) out += R"(,{"name":"n)" + std::to_string(c) + R"(","type":"int"})";
    out += R"(],"rows":[)";
    for (int r = 0; r < rows; ++r) {
        if (r) out += ',';
        out += R"({"id":"r)" + std::to_string(r) + R"(")";
        for (int c = 0; c < columns; ++c) out += R"(,"n)" + std::to_string(c) + R"(":)" + std::to_string((r + c) % 97);
        out += '}';
    }
    return out + "]}";
}

struct Edit {
    std::string key, command;
    Json args;
};

struct Window {
    stdfs::path dir;
    double time = 10.0;
    std::shared_ptr<TableModel> model = std::make_shared<TableModel>();
    std::unique_ptr<fa::editor::Shell> shell;
    TablePanel panel;
    TableHost host;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::vector<std::string> files{kPath};
    std::vector<std::string> ids;
    std::vector<Edit> edits;
    static constexpr float kWidth = 1024.0f, kHeight = 642.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_table_window").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        host.hasProject = true;
        host.files = &files;
        host.filesRevision = 1;
        host.path = kPath;
        host.open = [](const std::string&) {};
        host.edit = [this](const std::string& key, const std::string& command, const Json& args) {
            edits.push_back({key, command, args});
            TableEditResult r;
            r.ok = true;
            return r;
        };
        host.hasCommand = [](const std::string&) { return true; };
        host.assets = [](const std::string&, bool, std::uint64_t& revision) {
            revision = 1;
            return std::span<const toolui::DropOption>();
        };
        host.rowIds = [this](const std::string&) -> const std::vector<std::string>& { return ids; };
        host.scanUsedBy = [](bool) {};
        host.pickCsv = [] { return std::string(); };
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void open(int rows, int columns) {
        REQUIRE(model->load_text(table_text(rows, columns), kPath).ok());
        host.model = model;
        host.generation = 1;
        panel.opened();
        settle();
    }
    void frame() {
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc area;
        area.layout.height = 520.0f;
        area.layout.shrink = 0.0f;
        ui.open("table-area", area);
        panel.declare(ui, host);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    std::uint8_t primary() { return shell->ui().input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl; }
    const toolui::Node* node(const std::string& name) {
        for (const auto& [at, id] : panel.nodes())
            if (at == name) return shell->ui().find(id);
        return nullptr;
    }
    void click_at(const toolui::Node* n, std::uint8_t modifiers = 0) {
        REQUIRE(n);
        const float x = n->rect.x + n->rect.w * 0.5f, y = n->rect.y + n->rect.h * 0.5f;
        time += 2.0;
        send(InputEvent::move(x, y, time, modifiers));
        send(InputEvent::down(x, y, time, toolui::PointerButton::Primary, modifiers));
        send(InputEvent::up(x, y, time + 0.05, toolui::PointerButton::Primary, modifiers));
        settle();
    }
    void click(const std::string& name) {
        INFO(name);
        click_at(node(name));
    }
    const toolui::Node* cell(const std::string& row, const std::string& column) {
        return shell->ui().find(toolui::table_cell_id(panel.grid_id(), row, column, column == "id"));
    }
    void click_cell(const std::string& row, const std::string& column, std::uint8_t modifiers = 0) {
        INFO(row, " ", column);
        click_at(cell(row, column), modifiers);
    }
    void press(UiKey key, std::uint8_t modifiers = 0) {
        time += 0.5;
        send(InputEvent::key_down(key, modifiers, time));
        send(InputEvent::key_up(key, modifiers, time + 0.05));
        settle();
    }
    void type(const std::string& text) {
        time += 0.5;
        send(InputEvent::typed(text, time));
        settle();
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
};

}  // namespace

TEST_CASE("the Table panel: still, it asks for no frame, with nothing open and with a table") {
    Window w;
    w.settle();
    CHECK(w.still());
    w.open(4, 3);
    REQUIRE(w.node("tbl:add"));
    REQUIRE(w.cell("r0", "n0"));
    CHECK(w.still());
}

TEST_CASE("the Table panel: 20,000 rows by 63 columns make the nodes that 100 rows by 63 columns make") {
    std::array<std::size_t, 2> nodes{};
    const std::array<int, 2> rows{100, 20000};
    for (std::size_t n = 0; n < rows.size(); ++n) {
        Window w;
        w.open(rows[n], 62);
        nodes[n] = w.shell->ui().nodes().size();
        CHECK(w.cell("r0", "n0"));
        CHECK_FALSE(w.cell("r0", "n61"));
        CHECK(w.still());
    }
    CHECK(nodes[1] < nodes[0] + 8);
    CHECK(nodes[1] < 1200);
}

TEST_CASE("the Table panel: typing in a cell and Enter is one data.set, Escape writes nothing") {
    Window w;
    w.open(4, 3);
    w.click_cell("r1", "n0");
    w.type("42");
    w.press(UiKey::Enter);
    REQUIRE(w.edits.size() == 1);
    CHECK(w.edits[0].command == "data.set");
    CHECK(w.edits[0].args["row"] == "r1");
    CHECK(w.edits[0].args["column"] == "n0");
    CHECK(w.edits[0].args["value"] == 42);

    w.click_cell("r2", "n1");
    w.type("7");
    w.press(UiKey::Escape);
    CHECK(w.edits.size() == 1);

    // Not a number: refused here with the reason, no command runs.
    w.click_cell("r2", "n1");
    w.type("seven");
    w.press(UiKey::Enter);
    CHECK(w.edits.size() == 1);
    CHECK_FALSE(w.panel.error().empty());
}

TEST_CASE("the Table panel: Delete after a click on a cell, and after a press on a button, clears the cells") {
    Window w;
    w.open(4, 3);
    w.click_cell("r1", "n0");  // no focus() call: the click alone gives the grid the keyboard
    w.press(UiKey::Delete);
    REQUIRE(w.edits.size() == 1);
    CHECK(w.edits[0].command == "data.set");

    w.click("tbl:details");  // a button of the panel does not take the keyboard from the grid
    w.press(UiKey::Delete);
    CHECK(w.edits.size() == 2);
}

TEST_CASE("the Table panel: a pasted block of 10,000 cells is one data.set") {
    Window w;
    w.open(200, 50);
    w.click_cell("r0", "n0");
    std::string block;
    for (int r = 0; r < 200; ++r) {
        for (int c = 0; c < 50; ++c) block += (c ? "\t" : "") + std::to_string(c);
        block += '\n';
    }
    w.shell->ui().clipboard().set(block);
    w.press(UiKey::V, w.primary());
    REQUIRE(w.edits.size() == 1);
    CHECK(w.edits[0].command == "data.set");
    CHECK(w.edits[0].args["cells"].size() == 10000);
    CHECK(w.still());
}

TEST_CASE("the Table panel: Enter on an enum cell opens its values and picking one writes it") {
    Window w;
    w.open(4, 3);
    w.click_cell("r0", "kind");
    w.press(UiKey::Enter);
    REQUIRE(w.panel.pop() == TablePanel::Pop::Choice);
    const auto& menu = w.panel.menu();
    REQUIRE(menu.size() == 2);
    const std::vector<const toolui::Node*> items = w.shell->ui().find(toolui::Role::MenuItem, menu[1].label);
    REQUIRE(items.size() == 1);
    w.click_at(items[0]);
    REQUIRE(w.edits.size() == 1);
    CHECK(w.edits[0].args["value"] == "ant");
    CHECK(w.panel.pop() == TablePanel::Pop::None);
}

TEST_CASE("the Table panel: while the game runs nothing is edited") {
    Window w;
    w.open(4, 3);
    w.click_cell("r1", "n0");
    w.host.canEdit = false;
    w.settle();
    CHECK_FALSE(w.cell("r1", "n0"));  // the panel says to stop the game: no grid
    w.type("5");
    w.press(UiKey::Enter);
    w.press(UiKey::Delete);
    CHECK(w.edits.empty());
    CHECK(w.still());
}

TEST_CASE("the Table panel: a cell selected from outside is scrolled into view") {
    Window w;
    w.open(4000, 8);
    REQUIRE_FALSE(w.cell("r3500", "id"));
    w.panel.select_cell(w.shell->ui(), "r3500", "n3");
    w.settle();
    CHECK(w.cell("r3500", "id"));
    CHECK(w.cell("r3500", "n3"));
    CHECK(w.still());
}

TEST_CASE("the Table panel: the field of a popup opened from the column menu takes the keys") {
    Window w;
    w.open(4, 3);
    const toolui::Node* head = w.shell->ui().find(w.panel.grid_id() + "/header/~scroll/n0");
    REQUIRE(head);
    const float x = head->rect.x + head->rect.w * 0.5f, y = head->rect.y + head->rect.h * 0.5f;
    w.time += 2.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time, toolui::PointerButton::Secondary));
    w.send(InputEvent::up(x, y, w.time + 0.05, toolui::PointerButton::Secondary));
    w.settle();
    REQUIRE(w.panel.pop() == TablePanel::Pop::Column);
    w.click("tbl:colmenu:renamecol");
    REQUIRE(w.panel.pop() == TablePanel::Pop::RenameColumn);
    w.type("cost");
    w.press(UiKey::Enter);
    REQUIRE(w.edits.size() == 1);
    CHECK(w.edits[0].command == "data.rename_column");
    CHECK(w.edits[0].args["to"] == "cost");
}

// Presses the cell and moves the pointer `by` across it, still down.
static void hold_drag(Window& w, const std::string& row, const std::string& column, float by) {
    const toolui::Node* n = w.cell(row, column);
    REQUIRE(n);
    const float x = n->rect.x + 20.0f, y = n->rect.y + n->rect.h * 0.5f;
    w.time += 2.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time));
    for (int i = 1; i <= 4; ++i) w.send(InputEvent::move(x + by * float(i) / 4.0f, y, w.time + 0.05 * i));
}

TEST_CASE("the Table panel: a cell being typed in is dropped when another file is shown") {
    Window w;
    w.open(4, 3);
    w.click_cell("r1", "n0");
    w.type("42");
    CHECK(w.edits.empty());
    const auto second = std::make_shared<TableModel>();
    REQUIRE(second->load_text(table_text(4, 3), "assets/data/b.table.json").ok());
    w.model = second;
    w.host.model = second;
    w.host.path = "assets/data/b.table.json";
    ++w.host.generation;
    w.settle();
    w.press(UiKey::Enter);
    w.click_cell("r2", "n1");
    CHECK(w.edits.empty());
}

TEST_CASE("the Table panel: a number drag that ends early leaves the cell as it was") {
    Window w;
    w.open(200, 3);
    TableModel& m = *w.model;
    const int column = 2;  // n0, after id and kind
    REQUIRE(m.cell_value(1, column) == 1);

    hold_drag(w, "r1", "n0", 100.0f);
    REQUIRE(m.cell_value(1, column) != 1);

    SUBCASE("released: one edit with the value shown") {
        const Json shown = m.cell_value(1, column);
        const toolui::Node* n = w.cell("r1", "n0");
        w.send(InputEvent::up(n->rect.x + 120.0f, n->rect.y + n->rect.h * 0.5f, w.time + 1.0));
        w.settle();
        REQUIRE(w.edits.size() == 1);
        CHECK(w.edits[0].args["value"] == shown);
    }
    SUBCASE("the game starts") {
        w.host.canEdit = false;
        w.settle();
        CHECK(m.cell_value(1, column) == 1);
        CHECK(w.edits.empty());
    }
    SUBCASE("its row leaves the screen") {
        w.host.canEdit = true;
        m.set_filter([] {
            fa::editor::TableFilter f;
            f.columns["id"] = "r150";
            return f;
        }());
        w.settle();
        CHECK(m.cell_value(1, column) == 1);
        CHECK(w.edits.empty());
    }
    SUBCASE("the file is read again: the drag goes on from what the file holds now") {
        std::string text = table_text(200, 3);
        const std::size_t at = text.find(R"({"id":"r1","n0":1,)");
        REQUIRE(at != std::string::npos);
        text.replace(at, 18, R"({"id":"r1","n0":50,)");
        REQUIRE(m.load_text(text, kPath).ok());
        ++w.host.generation;
        w.settle();
        w.press(UiKey::Escape);
        CHECK(m.cell_value(1, column) == 50);
        CHECK(w.edits.empty());
    }
}

TEST_CASE("the Table panel: a cancelled drag over an empty cell leaves it empty") {
    Window w;
    std::string text = table_text(4, 3);
    const std::size_t at = text.find(R"({"id":"r1","n0":1,)");
    REQUIRE(at != std::string::npos);
    text.replace(at, 18, R"({"id":"r1",)");
    REQUIRE(w.model->load_text(text, kPath).ok());
    w.host.model = w.model;
    w.host.generation = 1;
    w.panel.opened();
    w.settle();
    const Json before = w.model->cell_value(1, 2);
    hold_drag(w, "r1", "n0", 100.0f);
    REQUIRE(w.model->cell_value(1, 2) != before);
    w.press(UiKey::Escape);
    CHECK(w.model->cell_value(1, 2) == before);
    CHECK(w.edits.empty());
}

TEST_CASE("the Table panel: the text of a column's definition closes when the file holds another one") {
    Window w;
    w.open(4, 3);
    const toolui::Node* head = w.shell->ui().find(w.panel.grid_id() + "/header/~scroll/n0");
    REQUIRE(head);
    const float x = head->rect.x + head->rect.w * 0.5f, y = head->rect.y + head->rect.h * 0.5f;
    w.time += 2.0;
    w.send(InputEvent::move(x, y, w.time));
    w.send(InputEvent::down(x, y, w.time, toolui::PointerButton::Secondary));
    w.send(InputEvent::up(x, y, w.time + 0.05, toolui::PointerButton::Secondary));
    w.settle();
    w.click("tbl:colmenu:editcol");
    REQUIRE(w.panel.pop() == TablePanel::Pop::EditColumn);

    // Read again with the same column: what was typed stays.
    REQUIRE(w.model->load_text(table_text(6, 3), kPath).ok());
    ++w.host.generation;
    w.settle();
    CHECK(w.panel.pop() == TablePanel::Pop::EditColumn);

    std::string text = table_text(6, 3);
    const std::string was = R"({"name":"n0","type":"int"})";
    const std::size_t at = text.find(was);
    REQUIRE(at != std::string::npos);
    text.replace(at, was.size(), R"({"name":"n0","type":"int","max":500})");
    REQUIRE(w.model->load_text(text, kPath).ok());
    ++w.host.generation;
    w.settle();
    CHECK(w.panel.pop() == TablePanel::Pop::None);
    CHECK(w.edits.empty());
}

TEST_CASE("the Table panel: typing in a cell and pressing a button do both, in that order") {
    Window w;
    w.open(4, 3);
    w.click_cell("r1", "n0");
    w.type("42");
    w.click("tbl:add");
    REQUIRE(w.edits.size() == 2);
    CHECK(w.edits[0].command == "data.set");
    CHECK(w.edits[0].args["value"] == 42);
    CHECK(w.edits[1].command == "data.add");
}
