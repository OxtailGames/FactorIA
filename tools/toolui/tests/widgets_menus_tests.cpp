#include <string>
#include <vector>

#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// A File menu with what a menu can hold, under a button at the top left, and a button behind it.
struct MenuStage {
    std::string log;
    int exports = 0;
    bool present = true, enabled = true, checked = true;
    bool closed = false;
    std::string chosen;
    Stage stage{[this](Ui& ui) { declare(ui); }};

    std::vector<menus::Item> items() {
        const auto say = [this](const char* what) { return [this, what] { log += std::string(what) + ";"; }; };
        menus::Item openItem = menus::action("Open...", say("open"));
        openItem.key = "open";
        openItem.shortcut = "Ctrl+O";
        menus::Item save = menus::action("Save", say("save"), false);
        save.key = "save";
        save.reason = "Nothing has changed.";
        menus::Item grid = menus::action("Show Grid", say("grid"));
        grid.key = "grid";
        grid.checked = checked;
        menus::Item recent =
            menus::submenu("Recent", {menus::action("alpha", say("alpha")), menus::action("beta", say("beta"))});
        recent.key = "recent";
        menus::Item tools = menus::action("Tools", say("tools"));
        tools.key = "tools";
        return {openItem, save, menus::separator(), grid, recent, tools};
    }

    void declare(Ui& ui) {
        Layout bar;
        bar.align = Align::Start;
        ui.column("bar", bar);
        if (present) {
            MenuButtonProps file;
            file.name = literal_text("File");
            file.items = items();
            file.enabled = enabled;
            const MenuResult r = menu_button(ui, "file", file);
            closed = r.closed;
            if (!r.chosen.empty()) chosen = r.chosen;
        }
        NodeDesc other = button(100, 24);
        ui.leaf("other", other);
        ui.close();
    }

    bool open() { return stage.has("bar/file.menu"); }
    std::string item(const std::string& key) { return "bar/file.menu/list/" + key; }
    std::string sub(const std::string& key) { return "bar/file.menu/sub:recent/list/" + key; }
    std::string focus() {
        const std::string f = stage.ui.focus();
        return f.rfind("test/", 0) == 0 ? f.substr(5) : f;
    }
    // Opens with the keyboard, so that the first item has it.
    void open_by_keys() {
        stage.focus("bar/file");
        stage.press(UiKey::Enter);
        stage.frame();
    }
    void hover(const std::string& id) {
        const Vec2 at = middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y, stage.ui.now()));
        stage.frame();
    }
};

}  // namespace

TEST_CASE("menus: a button opens its menu, an item runs and the keyboard goes back") {
    MenuStage m;
    m.stage.click_on("bar/file");
    m.stage.frame();
    REQUIRE(m.open());
    CHECK(m.focus() == "bar/file.menu");  // opened with the pointer: no item is lit
    CHECK(m.stage.at("bar/file.menu").role == Role::Menu);
    CHECK(m.stage.at(m.item("open")).role == Role::MenuItem);
    CHECK(m.stage.at(m.item("open") + "/keys").text == (m.stage.ui.input_settings().mac ? "Cmd+O" : "Ctrl+O"));
    CHECK(m.stage.at(m.item("grid")).value == Json(true));
    CHECK_FALSE(m.stage.at(m.item("save")).enabled);
    CHECK(told(m.stage, m.item("save")) == "test/" + m.item("save") + ": Nothing has changed.");

    // Under the button, and above everything.
    const Rect button = m.stage.at("bar/file").rect;
    const Rect panel = m.stage.at("bar/file.menu").rect;
    CHECK(panel.y >= button.y + button.h);
    CHECK(panel.x == button.x);

    m.stage.click_on(m.item("open"));
    m.stage.frame();
    CHECK(m.log == "open;");
    CHECK(m.chosen == "open");
    CHECK_FALSE(m.open());
    CHECK(m.focus() == "bar/file");
}

TEST_CASE("menus: the keyboard alone, with submenus, letters and Escape") {
    MenuStage m;
    m.open_by_keys();
    REQUIRE(m.open());
    CHECK(m.focus() == m.item("open"));
    m.stage.press(UiKey::Down);  // past the one that is off and the line
    CHECK(m.focus() == m.item("grid"));
    m.stage.press(UiKey::Down);
    CHECK(m.focus() == m.item("recent"));
    m.stage.press(UiKey::Right);
    m.stage.frame();
    CHECK(m.focus() == m.sub("alpha"));
    m.stage.press(UiKey::Down);
    CHECK(m.focus() == m.sub("beta"));
    m.stage.press(UiKey::Left);
    m.stage.frame();
    CHECK(m.focus() == m.item("recent"));
    CHECK_FALSE(m.stage.has("bar/file.menu/sub:recent"));

    // Enter opens a submenu too; Escape closes it, then the menu.
    m.stage.press(UiKey::Enter);
    m.stage.frame();
    CHECK(m.focus() == m.sub("alpha"));
    m.stage.press(UiKey::Escape);
    m.stage.frame();
    CHECK(m.open());
    CHECK(m.focus() == m.item("recent"));
    m.stage.press(UiKey::Escape);
    CHECK(m.closed);
    CHECK_FALSE(m.open());
    CHECK(m.focus() == "bar/file");
    CHECK(m.log.empty());

    // Typing finds an item; Up and Down go round.
    m.open_by_keys();
    m.stage.type("t");
    CHECK(m.focus() == m.item("tools"));
    m.stage.press(UiKey::Down);
    CHECK(m.focus() == m.item("open"));
    m.stage.press(UiKey::Up);
    CHECK(m.focus() == m.item("tools"));
    m.stage.press(UiKey::Home);
    CHECK(m.focus() == m.item("open"));
    m.stage.press(UiKey::Enter);
    CHECK(m.log == "open;");
    CHECK_FALSE(m.open());
}

TEST_CASE("menus: the pointer opens a submenu by resting, and a press outside is used up") {
    MenuStage m;
    m.stage.click_on("bar/file");
    m.stage.frame();
    m.hover(m.item("recent"));
    CHECK_FALSE(m.stage.has("bar/file.menu/sub:recent"));
    m.stage.ui.next_frame(m.stage.ui.now() + 1.0, {800, 600, 1.0f});
    m.stage.frame();
    m.stage.frame();
    REQUIRE(m.stage.has("bar/file.menu/sub:recent"));
    CHECK(m.focus() == m.item("recent"));
    // To the side of its item, on the right.
    const Rect panel = m.stage.at("bar/file.menu").rect;
    const Rect side = m.stage.at("bar/file.menu/sub:recent").rect;
    CHECK(side.x >= panel.x + panel.w - 8.0f);

    // A press on the button behind closes the menu and does not press it.
    const Vec2 behind{300.0f, 400.0f};
    m.stage.ui.feed(InputEvent::move(behind.x, behind.y, m.stage.ui.now()));
    const InputResult down = m.stage.ui.feed(InputEvent::down(behind.x, behind.y, m.stage.ui.now()));
    CHECK(down.used);
    m.stage.ui.feed(InputEvent::up(behind.x, behind.y, m.stage.ui.now()));
    m.stage.frame();
    CHECK_FALSE(m.open());
}

// The items of a lazy submenu live while it is open: what closes it must not read them afterwards (AddressSanitizer
// sees it).
TEST_CASE("menus: a lazy submenu closes when the pointer goes to another item of its parent") {
    int built = 0;
    const std::vector<menus::Item> items{menus::lazy_submenu("Recent",
                                                             [&] {
                                                                 ++built;
                                                                 return std::vector<menus::Item>{
                                                                     menus::action("alpha", [] {}),
                                                                     menus::action("beta", [] {})};
                                                             }),
                                         menus::action("Plain", [] {}), menus::action("Off", [] {}, false)};
    Stage stage([&](Ui& ui) {
        PopupMenuProps props;
        props.items = items;
        props.where.rect = Rect{10.0f, 10.0f, 0.0f, 0.0f};
        popup_menu(ui, "m", props);
    });
    const auto point = [&](const std::string& id) {
        const Vec2 at = middle(stage, id);
        stage.ui.feed(InputEvent::move(at.x, at.y, stage.ui.now()));
        stage.frame();
        stage.ui.next_frame(stage.ui.now() + 1.0, {800, 600, 1.0f});
        stage.frame();
        stage.frame();
    };
    stage.frame();
    int opened = 0;
    for (const char* other : {"m/list/Plain", "m/list/Off"}) {
        CAPTURE(other);
        point("m/list/Recent");
        REQUIRE(stage.has("m/sub:Recent/list/alpha"));
        CHECK(built == ++opened);
        point(other);
        CHECK_FALSE(stage.has("m/sub:Recent"));
        CHECK(stage.has("m/list/Plain"));
    }
    CHECK(stage.ui.errors().empty());
}

TEST_CASE("menus: on the way to a submenu the items crossed do not close it") {
    const Rect submenu{200.0f, 100.0f, 160.0f, 200.0f};
    CHECK(menu_heading_to({100.0f, 120.0f}, {130.0f, 140.0f}, submenu));
    CHECK(menu_heading_to({100.0f, 120.0f}, {190.0f, 280.0f}, submenu));
    CHECK_FALSE(menu_heading_to({100.0f, 120.0f}, {100.0f, 160.0f}, submenu));  // straight down
    CHECK_FALSE(menu_heading_to({100.0f, 120.0f}, {80.0f, 130.0f}, submenu));   // away
    CHECK_FALSE(menu_heading_to({100.0f, 200.0f}, {110.0f, 320.0f}, submenu));  // below the triangle
    // The submenu on the left.
    CHECK(menu_heading_to({400.0f, 120.0f}, {380.0f, 130.0f}, submenu));
    CHECK_FALSE(menu_heading_to({400.0f, 120.0f}, {420.0f, 130.0f}, submenu));

    MenuStage m;
    m.stage.click_on("bar/file");
    m.stage.frame();
    m.hover(m.item("recent"));
    m.stage.ui.next_frame(m.stage.ui.now() + 1.0, {800, 600, 1.0f});
    m.stage.frame();
    m.stage.frame();
    REQUIRE(m.stage.has("bar/file.menu/sub:recent"));
    // From the left part of "Recent" towards the far corner of the submenu, over "Tools".
    const Rect from = m.stage.at(m.item("recent")).rect;
    const Rect tools = m.stage.at(m.item("tools")).rect;
    m.stage.ui.feed(InputEvent::move(from.x + 20.0f, from.y + from.h * 0.5f, m.stage.ui.now()));
    m.stage.frame();
    m.stage.ui.feed(InputEvent::move(from.x + from.w - 12.0f, tools.y + 4.0f, m.stage.ui.now()));
    m.stage.frame();
    CHECK(m.stage.has("bar/file.menu/sub:recent"));
    // It stopped there: after a moment the item under it takes over.
    m.stage.ui.next_frame(m.stage.ui.now() + 1.0, {800, 600, 1.0f});
    m.stage.frame();
    m.stage.frame();
    CHECK_FALSE(m.stage.has("bar/file.menu/sub:recent"));
}

TEST_CASE("menus: a mouse that rests takes nothing from the keyboard") {
    MenuStage m;
    const auto later = [&] {
        m.stage.ui.next_frame(m.stage.ui.now() + 1.0, {800, 600, 1.0f});
        m.stage.frame();
        m.stage.frame();
    };
    m.open_by_keys();
    m.hover(m.item("recent"));
    later();
    REQUIRE(m.stage.has("bar/file.menu/sub:recent"));
    // Left closes the submenu with the pointer on the item that opens it: it stays closed.
    m.stage.press(UiKey::Right);
    m.stage.frame();
    CHECK(m.focus() == m.sub("alpha"));
    m.stage.press(UiKey::Left);
    later();
    CHECK_FALSE(m.stage.has("bar/file.menu/sub:recent"));
    CHECK(m.focus() == m.item("recent"));

    // With the pointer on another item, Right opens the submenu and it stays.
    m.hover(m.item("tools"));
    CHECK(m.focus() == m.item("tools"));
    m.stage.press(UiKey::Up);
    REQUIRE(m.focus() == m.item("recent"));
    m.stage.press(UiKey::Right);
    later();
    CHECK(m.stage.has("bar/file.menu/sub:recent"));
    CHECK(m.focus() == m.sub("alpha"));

    // Opened by the keys over a resting mouse, the first item has the keyboard.
    m.stage.press(UiKey::Escape);
    m.stage.press(UiKey::Escape);
    m.stage.frame();
    REQUIRE_FALSE(m.open());
    m.open_by_keys();
    later();
    CHECK(m.focus() == m.item("open"));
    CHECK_FALSE(m.stage.has("bar/file.menu/sub:recent"));
}

TEST_CASE("menus: a typed letter brings an item of a long submenu into view, and moves no other list") {
    std::vector<menus::Item> many, root;
    for (int i = 0; i < 60; ++i) many.push_back(menus::action("Item " + std::to_string(i), [] {}));
    many.push_back(menus::action("Zulu", [] {}));
    root.push_back(menus::submenu("Many", many));
    for (int i = 0; i < 60; ++i) root.push_back(menus::action("Other " + std::to_string(i), [] {}));
    Stage stage([&](Ui& ui) {
        PopupMenuProps props;
        props.items = root;
        props.where.rect = Rect{10.0f, 10.0f, 0.0f, 0.0f};
        props.keyboard = true;
        popup_menu(ui, "m", props);
    });
    stage.width = 500;
    stage.height = 200;
    stage.frame();
    stage.frame();
    stage.press(UiKey::Right);
    stage.frame();
    stage.type("z");
    stage.frame();
    const Node& list = stage.at("m/sub:Many/list");
    const Node& last = stage.at("m/sub:Many/list/Zulu");
    CHECK(stage.ui.focus() == "test/m/sub:Many/list/Zulu");
    CHECK(last.rect.y >= list.rect.y - 0.5f);
    CHECK(last.rect.y + last.rect.h <= list.rect.y + list.rect.h + 0.5f);
    CHECK(stage.ui.scroll_offset("test/m/list").y == 0.0f);
}

TEST_CASE("menus: it closes when what owns it goes or is off") {
    MenuStage m;
    m.open_by_keys();
    REQUIRE(m.open());
    m.present = false;
    m.stage.frame();
    CHECK_FALSE(m.open());
    CHECK(m.stage.ui.errors().empty());
    m.present = true;
    m.stage.frame();
    CHECK_FALSE(m.open());  // and it does not come back with it

    m.open_by_keys();
    m.enabled = false;
    m.stage.frame();
    CHECK_FALSE(m.open());
}

TEST_CASE("menus: a small window flips the menu, keeps it inside and scrolls it") {
    std::vector<menus::Item> many;
    for (int i = 0; i < 60; ++i) many.push_back(menus::action("Item " + std::to_string(i), [] {}));
    Overlay where;
    Stage stage([&](Ui& ui) {
        PopupMenuProps props;
        props.name = literal_text("Many");
        props.items = many;
        props.where = where;
        props.keyboard = true;
        popup_menu(ui, "many", props);
    });
    stage.width = 320;
    stage.height = 200;
    // At every edge and corner the panel is whole inside the window.
    for (const float x : {0.0f, 160.0f, 319.0f})
        for (const float y : {0.0f, 100.0f, 199.0f}) {
            where.rect = Rect{x, y, 0.0f, 0.0f};
            stage.frame();
            stage.frame();
            const Rect panel = stage.at("many").rect;
            INFO("at " << x << "," << y << ": " << describe(panel));
            CHECK(panel.x >= 0.0f);
            CHECK(panel.y >= 0.0f);
            CHECK(panel.x + panel.w <= 320.0f);
            CHECK(panel.y + panel.h <= 200.0f);
            CHECK(panel.h > 90.0f);
        }
    // The keyboard reaches the last one, which scrolls into view.
    stage.press(UiKey::End);
    stage.frame();
    const Node& list = stage.at("many/list");
    const Node& last = stage.at("many/list/Item 59");
    CHECK(stage.ui.focus() == "test/many/list/Item 59");
    CHECK(last.rect.y >= list.rect.y - 0.5f);
    CHECK(last.rect.y + last.rect.h <= list.rect.y + list.rect.h + 0.5f);
}

TEST_CASE("menus: a context menu opens at the pointer or by the keyboard, and goes with its owner") {
    bool present = true;
    std::string log;
    Stage stage([&](Ui& ui) {
        if (present) {
            NodeDesc row = box(200, 24);
            row.kind = "row";
            row.role = Role::ListItem;
            row.name = literal_text("Hero");
            row.input.click = row.input.focus = row.input.context = true;
            ui.leaf("hero", row);
        }
        ContextMenuProps menu;
        menu.target = ui.child_id("hero");
        menu.name = literal_text("Hero");
        menu.items = {menus::action("Delete", [&] { log += "delete;"; })};
        context_menu(ui, "heroMenu", menu);
    });
    stage.ui.feed(InputEvent::move(50.0f, 10.0f));
    stage.ui.feed(InputEvent::down(50.0f, 10.0f, 0.0, PointerButton::Secondary));
    stage.ui.feed(InputEvent::up(50.0f, 10.0f, 0.0, PointerButton::Secondary));
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("heroMenu"));
    CHECK(stage.at("heroMenu").rect.x == 50.0f);
    CHECK(stage.at("heroMenu").rect.y == 10.0f);
    stage.press(UiKey::Escape);
    CHECK_FALSE(stage.has("heroMenu"));
    CHECK(stage.ui.focus() == "test/hero");

    stage.press(UiKey::Menu);
    stage.frame();
    REQUIRE(stage.has("heroMenu"));
    CHECK(stage.at("heroMenu").rect.y >= 24.0f);  // under the row
    CHECK(stage.ui.focus() == "test/heroMenu/list/Delete");
    present = false;
    stage.frame();
    CHECK_FALSE(stage.has("heroMenu"));
    CHECK(stage.ui.errors().empty());
    CHECK(log.empty());
}

TEST_CASE("menus: over another owner's rectangle the menu has the pointer and the keyboard") {
    Stage stage([&](Ui& ui) {
        NodeDesc view = box(800, 600);
        view.kind = "view";
        view.input.foreign = true;
        view.overlay = std::nullopt;
        ui.leaf("view", view);
        PopupMenuProps props;
        props.name = literal_text("Over");
        props.items = {menus::action("One", [] {}), menus::action("Two", [] {})};
        props.where.rect = Rect{100.0f, 100.0f, 0.0f, 0.0f};
        props.keyboard = true;
        popup_menu(ui, "over", props);
    });
    stage.frame();
    const Vec2 inside = middle(stage, "over/list/Two");
    CHECK_FALSE(stage.ui.feed(InputEvent::move(inside.x, inside.y)).host);
    CHECK_FALSE(stage.ui.feed(InputEvent::key_down(UiKey::W)).host);
    CHECK(stage.ui.keyboard_owner().empty());
    const InputResult away = stage.ui.feed(InputEvent::move(700.0f, 500.0f));
    CHECK_FALSE(away.host);
    const InputResult press = stage.ui.feed(InputEvent::down(700.0f, 500.0f));
    CHECK(press.used);
    CHECK_FALSE(press.host);
}

TEST_CASE("menus: two items of one name, and more than a menu shows") {
    std::vector<menus::Item> items{menus::action("Same", [] {}), menus::action("Same", [] {}),
                                   menus::action("a/b", [] {})};
    Stage stage([&](Ui& ui) {
        PopupMenuProps props;
        props.items = items;
        props.where.rect = Rect{0.0f, 0.0f, 0.0f, 0.0f};
        popup_menu(ui, "m", props);
    });
    CHECK(stage.ui.errors().empty());
    CHECK(stage.has("m/list/Same"));
    CHECK(stage.has("m/list/Same#2"));
    CHECK(stage.has("m/list/a%2Fb"));
    items.assign(2001, menus::action("x", [] {}));
    stage.frame();
    REQUIRE(stage.ui.errors().size() == 1);
    CHECK(stage.first_error().find("2000 items at most") != std::string::npos);
}

TEST_CASE("menus: the shared model lists its actions and reads Ctrl as the main modifier") {
    menus::Item file = menus::submenu("File", {menus::action("Save", [] {}), menus::separator(),
                                               menus::submenu("Export", {menus::action("Game...", [] {})})});
    file.key = "file";
    const std::vector<menus::Item> bar{file, menus::action("Help", [] {})};
    const std::vector<menus::ActionRef> all = menus::actions(bar);
    REQUIRE(all.size() == 3);
    CHECK(all[0].key == "file/Save");
    CHECK(all[0].path == "File");
    CHECK(all[1].key == "file/Export/Game...");
    CHECK(all[1].path == "File > Export");
    CHECK(all[2].path.empty());

    const Shortcut undo = menus::menu_shortcut("Ctrl+Shift+Z");
    CHECK(undo.primary);
    CHECK(undo.key == UiKey::Z);
    CHECK(shortcut_label(undo, true) == "Shift+Cmd+Z");
    CHECK(shortcut_label(undo, false) == "Ctrl+Shift+Z");
    CHECK(menus::menu_shortcut("nonsense+").empty());
    CHECK(fold_for_search("\xC3\x81RBOL Ni\xC3\xB1o") == "arbol nino");
}

TEST_CASE("menus: a menu button from data is the one from code, and tells what was chosen") {
    const char* data = R"json({"kind": "menuButton", "id": "file", "name": "File", "props": {"items": [
        {"id": "open", "label": "Open", "shortcut": "Mod+O", "icon": "search"}, "-",
        {"id": "export", "label": {"en": "Export", "es": "Exportar"}, "items": [{"id": "game", "label": "Game"}]}]}})json";
    check_same_as_data(
        [](Ui& ui) {
            MenuButtonProps props;
            props.name = literal_text("File");
            menu_button(ui, "file", props);
        },
        data);

    Stage stage([&](Ui& ui) { build_from_data(ui, Json::parse(data)); });
    stage.focus("file");
    stage.press(UiKey::Enter);
    stage.frame();
    REQUIRE(stage.has("file.menu"));
    stage.press(UiKey::End);
    stage.press(UiKey::Right);
    stage.frame();
    stage.ui.take_events();
    stage.press(UiKey::Enter);
    stage.frame();
    CHECK_FALSE(stage.has("file.menu"));
    const std::vector<UiEvent> events = stage.ui.take_events();
    bool told_choice = false;
    for (const UiEvent& event : events)
        if (event.event == "choose") {
            told_choice = true;
            CHECK(event.id == "test/file");
            CHECK(event.value == Json("export/game"));
        }
    CHECK(told_choice);

    Window bad;
    bad.build([](Ui& ui) {
        build_from_data(ui, Json::parse(R"json({"kind": "menuButton", "id": "m", "name": "M", "props":
            {"items": [{"id": "a", "labl": "A"}]}})json"));
    });
    CHECK(bad.first_error().find("label") != std::string::npos);
}

TEST_CASE("menus: from data with a revision the items are checked and read only when it changes") {
    Json items = Json::array();
    for (int i = 0; i < 1000; ++i) items.push_back({{"id", "i" + std::to_string(i)}, {"label", "Item"}});
    Json data = {{"kind", "menuButton"}, {"id", "m"}, {"name", "M"}, {"props", {{"items", items}}}};
    std::uint64_t revision = 1;
    Stage stage([&](Ui& ui) { build_from_data(ui, data, KindTable::standard(), revision); });
    stage.frame();
    CHECK(stage.ui.errors().empty());
    std::uint64_t before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before <= 2);
    data["props"]["items"][0]["label"] = "Changed";
    ++revision;
    before = stage.ui.work();
    stage.frame();
    CHECK(stage.ui.work() - before >= 2000);
    stage.focus("m");
    stage.press(UiKey::Enter);
    stage.frame();
    REQUIRE(stage.has("m.menu/list/i0"));
    CHECK(stage.at("m.menu/list/i0").name == "Changed");
}

TEST_CASE("menus: a menu opened again starts at its top") {
    std::vector<menus::Item> items;
    for (int i = 0; i < 80; ++i) items.push_back(menus::action("Item " + std::to_string(i), [] {}));
    Stage stage([&](Ui& ui) {
        MenuButtonProps props;
        props.name = literal_text("Many");
        props.items = items;
        menu_button(ui, "many", props);
    });
    const std::string list = "test/many.menu/list";
    stage.focus("many");
    stage.press(UiKey::Enter);
    stage.frame();
    stage.press(UiKey::End);
    stage.frame();
    REQUIRE(stage.ui.scroll_offset(list).y > 0.0f);
    stage.press(UiKey::Escape);
    stage.frame();
    REQUIRE_FALSE(stage.has("many.menu"));
    stage.press(UiKey::Enter);
    stage.frame();
    REQUIRE(stage.has("many.menu"));
    CHECK(stage.ui.scroll_offset(list).y == 0.0f);
    const Node* first = stage.ui.find(stage.ui.focus());
    REQUIRE(first);
    CHECK(first->rect.y >= stage.at("many.menu/list").rect.y - 0.5f);
}
