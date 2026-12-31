// Every widget at rest, under the pointer, held, with the keyboard, off, refused and with more text than fits.
#include "gallery_widgets.h"

#include <functional>
#include <string>
#include <utility>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"

namespace toolui_gallery {

using namespace fa::toolui;

namespace {

enum Column { kRest, kHover, kPressed, kFocused, kOff, kError, kLong, kColumns };
constexpr const char* kColumnKeys[kColumns] = {"rest", "hover", "pressed", "focused", "off", "error", "long"};
constexpr const char* kColumnNames[kColumns] = {"Rest", "Hover", "Pressed", "Focused", "Off", "Error", "Long text"};
constexpr float kRowName = 88.0f, kCell = 144.0f;
const char* const kTooLong = "A name far longer than the room it has";

struct Cell {
    Column column;
    bool enabled() const { return column != kOff; }
    Text reason() const { return column == kOff ? literal_text("Not while the game runs") : Text(); }
    Text name(const char* usual) const { return literal_text(column == kLong ? kTooLong : usual); }
    std::uint8_t preview() const {
        if (column == kHover) return preview::kHot;
        if (column == kPressed) return preview::kHot | preview::kPressed;
        if (column == kFocused) return preview::kFocused;
        return 0;
    }
};

NodeDesc column_of(float width = kAuto, Space gap = Space::X4) {
    NodeDesc desc;
    desc.layout.width = width;
    desc.layout.gap = gap;
    desc.layout.shrink = 0.0f;
    return desc;
}

NodeDesc row_of(Space gap = Space::X8) {
    NodeDesc desc = column_of(kAuto, gap);
    desc.layout.direction = Direction::Row;
    return desc;
}

void caption(Ui& ui, std::string_view key, const char* text, float width = kAuto, float height = kAuto) {
    label(ui, key,
          {.text = literal_text(text),
           .dim = true,
           .font = FontStep::Small,
           .layout = {.width = width, .height = height}});
}

// A row of the grid: `declare` puts one widget, keyed "w", in each cell. `part` is what of it shows the state.
void states(Ui& ui, const char* key, const char* name, const std::function<void(const Cell&)>& declare,
            const char* part = "", bool error = false) {
    NodeDesc row = row_of();
    // A field with a message is taller: the fields of its row stay in line, and their name beside them.
    row.layout.align = error ? Align::Start : Align::Center;
    ui.open(key, row);
    caption(ui, "name", name, kRowName, error ? ui.theme().size(Size::Control) : kAuto);
    for (int i = 0; i < kColumns; ++i) {
        const Cell cell{Column(i)};
        ui.open(kColumnKeys[i], column_of(kCell));
        if (i != kError || error) {
            ui.set_preview(ui.child_id("w") + part, cell.preview());
            declare(cell);
        }
        ui.close();
    }
    ui.close();
}

std::vector<Choice> two(const Cell& cell, const char* a, const char* b) {
    return {{"a", cell.name(a), {}, true, {}}, {"b", literal_text(b), {}, true, {}}};
}

void grid(Ui& ui) {
    ui.open("grid", column_of());
    ui.open("head", row_of());
    caption(ui, "name", "", kRowName);
    for (int i = 0; i < kColumns; ++i) caption(ui, kColumnKeys[i], kColumnNames[i], kCell);
    ui.close();

    states(ui, "label", "Label", [&](const Cell& c) {
        label(ui, "w", {.text = c.name("Position"), .enabled = c.enabled(), .reason = c.reason()});
    });
    states(ui, "link", "Link", [&](const Cell& c) {
        label(ui, "w", {.text = c.name("Open the folder"), .link = true, .enabled = c.enabled(), .reason = c.reason()});
    });
    const auto pressable = [&](const char* key, const char* caption, const char* text, Icon icon, ButtonStyle style,
                               bool on) {
        states(ui, key, caption, [&, text, icon, style, on](const Cell& c) {
            button(ui, "w",
                   {.name = c.name(text),
                    .icon = icon,
                    .style = style,
                    .on = on,
                    .enabled = c.enabled(),
                    .reason = c.reason()});
        });
    };
    pressable("button", "Button", "Save", Icon::Save, ButtonStyle::Plain, false);
    pressable("primary", "Play", "Play", Icon::Play, ButtonStyle::Primary, false);
    pressable("toggle", "Toggle", "Snap", Icon::Pause, ButtonStyle::Toggle, false);
    pressable("toggled", "Toggle on", "Snap", Icon::Pause, ButtonStyle::Toggle, true);
    pressable("danger", "Danger", "Delete", Icon::Delete, ButtonStyle::Danger, false);
    const std::pair<const char*, CheckState> boxes[] = {
        {"check", CheckState::Off}, {"checked", CheckState::On}, {"mixed", CheckState::Mixed}};
    for (const auto& [key, value] : boxes) {
        const CheckState state = value;
        states(ui, key, "Checkbox", [&, state](const Cell& c) {
            checkbox(ui, "w",
                     {.name = c.name("Visible"), .value = state, .enabled = c.enabled(), .reason = c.reason()});
        });
    }
    for (const bool on : {false, true}) {
        states(ui, on ? "switched" : "switch", "Switch", [&, on](const Cell& c) {
            toggle_switch(ui, "w",
                          {.name = c.name("Shadows"), .value = on, .enabled = c.enabled(), .reason = c.reason()});
        });
    }
    states(
        ui, "radio", "Radio",
        [&](const Cell& c) {
            radio_group(ui, "w",
                        {.name = literal_text("Space"),
                         .choices = two(c, "World", "Local"),
                         .value = "a",
                         .enabled = c.enabled(),
                         .reason = c.reason()});
        },
        "/b");
    states(
        ui, "segmented", "Segmented",
        [&](const Cell& c) {
            segmented(ui, "w",
                      {.name = literal_text("Tool"),
                       .choices = two(c, "Move", "Turn"),
                       .value = "a",
                       .enabled = c.enabled(),
                       .reason = c.reason()});
        },
        "/b");
    const auto field = [&](const char* key, const char* caption, const char* value, bool search, bool password) {
        states(
            ui, key, caption,
            [&, value, search, password](const Cell& c) {
                text_field(ui, "w",
                           {.name = literal_text("Name"),
                            .value = c.column == kLong ? kTooLong : value,
                            .placeholder = literal_text(search ? "Search" : "Name"),
                            .error = c.column == kError ? literal_text("Already taken") : Text(),
                            .search = search,
                            .password = password,
                            .enabled = c.enabled(),
                            .reason = c.reason(),
                            .layout = {.width = kCell}});
            },
            "", true);
    };
    field("field", "Text field", "Player", false, false);
    field("empty", "Search", "", true, false);
    field("search", "Search", "tree", true, false);
    field("password", "Password", "secret", false, true);
    const std::vector<DropOption> kinds{{.key = "rock", .name = literal_text("Rock")},
                                        {.key = "long", .name = literal_text(kTooLong)}};
    states(
        ui, "drop", "Drop-down",
        [&](const Cell& c) {
            DropDownProps props;
            props.name = literal_text("Kind");
            props.options = kinds;
            props.value = c.column == kLong ? "long" : c.column == kError ? "gone" : "rock";
            props.enabled = c.enabled();
            props.reason = c.reason();
            props.layout.width = kCell;
            drop_down(ui, "w", props);
        },
        "", true);
    states(ui, "menuButton", "Menu button", [&](const Cell& c) {
        MenuButtonProps props;
        props.name = c.name("Add");
        props.enabled = c.enabled();
        props.reason = c.reason();
        menu_button(ui, "w", props);
    });
    ui.close();
}

void rows(Ui& ui) {
    ui.open("rows", column_of(440));
    caption(ui, "title", "Form rows: rest, changed, hover, keyboard on the edge, off, refused, long, boxes");
    const char* keys[] = {"rest", "changed", "hover", "edge", "off", "error", "long"};
    for (int i = 0; i < 7; ++i) {
        const std::string key = keys[i];
        if (key == "hover") ui.set_preview(ui.child_id(key) + "/reset", preview::kHot);
        if (key == "edge") ui.set_preview(ui.child_id(key) + "/handle", preview::kFocused);
        const bool off = key == "off";
        form_row(ui, key,
                 {.name = literal_text(key == "long" ? kTooLong : "Speed"),
                  .changed = key != "rest",
                  .resettable = true,
                  .enabled = !off,
                  .reason = off ? literal_text("Locked") : Text()},
                 [&] {
                     text_field(ui, "v",
                                {.name = literal_text("Speed"),
                                 .value = "12.5",
                                 .error = key == "error" ? literal_text("Above the limit of 10") : Text()});
                 });
    }
    // A form names them, so their own names are not drawn twice.
    form_row(ui, "check", {.name = literal_text("Visible")},
             [&] { checkbox(ui, "v", {.name = literal_text("Visible"), .value = CheckState::On, .hideName = true}); });
    form_row(ui, "switch", {.name = literal_text("Cast shadows")},
             [&] { toggle_switch(ui, "v", {.name = literal_text("Cast shadows"), .value = true, .hideName = true}); });
    ui.close();
}

void sections(Ui& ui) {
    ui.open("sections", column_of(280));
    caption(ui, "title", "Sections: open, hover, keyboard, closed, off");
    const char* keys[] = {"open", "hover", "focused", "closed", "off"};
    for (const char* name : keys) {
        const std::string key = name;
        if (key == "hover") ui.set_preview(ui.child_id(key) + "/header", preview::kHot);
        if (key == "focused") ui.set_preview(ui.child_id(key) + "/header", preview::kFocused);
        const bool off = key == "off";
        section(ui, key,
                {.name = literal_text(off ? kTooLong : "Physics"),
                 .defaultOpen = key == "open",
                 .enabled = !off,
                 .reason = off ? literal_text("No body") : Text()},
                [&] {
                    checkbox(ui, "a", {.name = literal_text("Gravity"), .value = CheckState::On});
                    checkbox(ui, "b", {.name = literal_text("Sensor")});
                });
        separator(ui, key + "-line");
    }
    ui.close();
}

void areas(Ui& ui) {
    ui.open("areas", column_of(400));
    caption(ui, "title", "Splitters: rest, under the pointer, keyboard");
    const char* keys[] = {"rest", "hover", "focused"};
    for (const char* name : keys) {
        const std::string key = name;
        if (key == "hover") ui.set_preview(ui.child_id(key) + "/handle", preview::kHot);
        if (key == "focused") ui.set_preview(ui.child_id(key) + "/handle", preview::kFocused);
        splitter(
            ui, key, {.size = 160, .layout = {.height = 40}},
            [&] { label(ui, "l", {.text = literal_text("First pane")}); },
            [&] { label(ui, "r", {.text = literal_text("Second pane")}); });
        separator(ui, key + "-line");
    }
    caption(ui, "scrolls", "Scroll area with the keyboard on it");
    ui.set_preview(ui.child_id("scroll"), preview::kFocused);
    scroll_area(ui, "scroll", {.name = literal_text("Log"), .focusable = true, .layout = {.height = 96}}, [&] {
        for (int i = 1; i <= 12; ++i)
            label(ui, std::to_string(i), {.text = literal_text("Line " + std::to_string(i) + " of the log")});
    });
    ui.close();
}

}  // namespace

void widgets_page(Ui& ui) {
    NodeDesc page = column_of(kAuto, Space::X12);
    page.layout.paddingX = page.layout.paddingY = Space::X12;
    ui.open("page", page);
    grid(ui);
    separator(ui, "line");
    NodeDesc below = row_of(Space::X16);
    ui.open("below", below);
    rows(ui);
    sections(ui);
    areas(ui);
    ui.close();
    ui.close();
}

// ---- Numbers, tabs and feedback ----------------------------------------------------------------------------------------

namespace {

void numbers_grid(Ui& ui) {
    ui.open("grid", column_of());
    ui.open("head", row_of());
    caption(ui, "name", "", kRowName);
    for (int i = 0; i < kColumns; ++i) caption(ui, kColumnKeys[i], i == kError ? "" : kColumnNames[i], kCell);
    ui.close();
    for (const bool mixed : {false, true}) {
        states(ui, mixed ? "numberMixed" : "number", mixed ? "Mixed" : "Number", [&, mixed](const Cell& c) {
            number_field(ui, "w",
                         {.name = literal_text("Height"),
                          .value = c.column == kLong ? 1234567.875 : 12.5,
                          .mixed = mixed,
                          .unit = "m",
                          .enabled = c.enabled(),
                          .reason = c.reason(),
                          .layout = {.width = kCell}});
        });
        states(
            ui, mixed ? "sliderMixed" : "slider", mixed ? "Mixed" : "Slider",
            [&, mixed](const Cell& c) {
                slider(ui, "w",
                       {.name = literal_text("Volume"),
                        .value = c.column == kLong ? 100000.0 : 35.0,
                        .mixed = mixed,
                        .max = c.column == kLong ? 100000.0 : 100.0,
                        .unit = "%",
                        .enabled = c.enabled(),
                        .reason = c.reason(),
                        .layout = {.width = kCell}});
            },
            "/track");
    }
    states(ui, "progress", "Progress", [&](const Cell& c) {
        progress(ui, "w",
                 {.name = literal_text("Importing"),
                  .value = c.column == kLong ? 1.0f : 0.45f,
                  .enabled = c.enabled(),
                  .reason = c.reason(),
                  .layout = {.width = kCell}});
    });
    states(ui, "busy", "Busy", [&](const Cell& c) {
        busy(ui, "w",
             {.name = c.name("Compiling"),
              .showName = true,
              .enabled = c.enabled(),
              .reason = c.reason(),
              .layout = {.width = kCell}});
    });
    ui.close();
}

void vectors(Ui& ui) {
    ui.open("vectors", column_of(340, Space::X8));
    caption(ui, "title", "Vectors: rest, hover, keyboard, linked, mixed, off, two, four");
    for (const std::string key : {"rest", "hover", "focused", "linked", "mixed", "off", "two", "four"}) {
        if (key == "hover") ui.set_preview(ui.child_id(key) + "/x", preview::kHot);
        if (key == "focused") ui.set_preview(ui.child_id(key) + "/y", preview::kFocused);
        vector_field(ui, key,
                     {.name = literal_text("Position"),
                      .values = {1.5, -20.0, 1000.25, 1.0},
                      .count = key == "two"    ? 2
                               : key == "four" ? 4
                                               : 3,
                      .mixed = std::uint8_t(key == "mixed" ? 0b101 : 0),
                      .linkable = key == "linked" || key == "rest",
                      .linked = key == "linked",
                      .enabled = key != "off",
                      .reason = key == "off" ? literal_text("Locked") : Text(),
                      .layout = {.width = 340.0f}});
    }
    ui.close();
}

std::vector<TabItem> three_tabs() {
    return {{.key = "a", .name = literal_text("Scene"), .icon = Icon::Scene},
            {.key = "b", .name = literal_text("player.js"), .closable = true, .unsaved = true},
            {.key = "c", .name = literal_text("Game"), .closable = true}};
}

void tab_rows(Ui& ui) {
    ui.open("tabs", column_of(420, Space::X8));
    caption(ui, "title", "Tabs: chosen and unsaved, hover and keyboard, off, too many, long, one dragged");
    const std::vector<TabItem> three = three_tabs();
    tabs(ui, "rest", {.name = literal_text("Open"), .tabs = three, .value = "a"});
    ui.set_preview(ui.child_id("hover") + "/strip/tab:b", preview::kHot);
    ui.set_preview(ui.child_id("hover") + "/strip/tab:c", preview::kFocused);
    tabs(ui, "hover", {.name = literal_text("Open"), .tabs = three, .value = "a"});
    tabs(ui, "off",
         {.name = literal_text("Open"),
          .tabs = three,
          .value = "a",
          .enabled = false,
          .reason = literal_text("Not while the game runs")});
    std::vector<TabItem> many;
    for (int i = 1; i <= 12; ++i)
        many.push_back({.key = std::to_string(i), .name = literal_text("Level " + std::to_string(i))});
    tabs(ui, "many", {.name = literal_text("Levels"), .tabs = many, .value = "7"});
    const std::vector<TabItem> lengthy{{.key = "a", .name = literal_text(kTooLong), .closable = true, .unsaved = true},
                                       {.key = "b", .name = literal_text(kTooLong), .icon = Icon::Script}};
    tabs(ui, "long", {.name = literal_text("Files"), .tabs = lengthy, .value = "a"});
    tabs(ui, "drag", {.name = literal_text("Order"), .tabs = three, .value = "a", .reorderable = true});

    caption(ui, "badges", "Badges");
    ui.open("tones", row_of());
    badge(ui, "count", {.text = literal_text("3")});
    badge(ui, "new", {.text = literal_text("New")});
    badge(ui, "ok", {.text = literal_text("Built"), .tone = Tone::Success});
    badge(ui, "warn", {.text = literal_text("2 warnings"), .tone = Tone::Warning});
    badge(ui, "error", {.text = literal_text("1 error"), .tone = Tone::Error});
    ui.close();
    badge(ui, "offBadge", {.text = literal_text("Off"), .enabled = false, .reason = literal_text("Not built")});
    badge(ui, "longBadge", {.text = literal_text(kTooLong), .layout = {.maxWidth = 160.0f}});
    ui.close();
}

void others(Ui& ui, std::uint32_t view) {
    ui.open("others", column_of(360, Space::X8));
    caption(ui, "title", "Progress: nothing done, a part, all");
    progress(ui, "none", {.name = literal_text("None")});
    progress(ui, "part", {.name = literal_text("Part"), .value = 0.62f});
    progress(ui, "all", {.name = literal_text("All"), .value = 1.0f, .showPercent = false});
    busy(ui, "alone", {.name = literal_text("Working")});
    caption(ui, "pictures", "Pictures: pixel art, none yet");
    ui.open("shown", row_of());
    picture(ui, "art",
            {.name = literal_text("Grass"),
             .view = view,
             .size = {16.0f, 16.0f},
             .nearest = true,
             .layout = {.width = 64.0f, .height = 64.0f}});
    picture(ui, "missing", {.name = literal_text("Missing"), .size = {64.0f, 64.0f}});
    ui.close();
    caption(ui, "empty", "Empty state");
    empty_state(ui, "nothing",
                {.name = literal_text("No sounds yet"),
                 .hint = literal_text("Drop a .wav or .ogg file here, or make a sound from a recipe."),
                 .icon = Icon::Sound,
                 .action = literal_text("New sound"),
                 .actionIcon = Icon::Add});
    ui.close();
}

}  // namespace

void controls_page(Ui& ui, std::uint32_t picture) {
    NodeDesc page = column_of(kAuto, Space::X12);
    page.layout.paddingX = page.layout.paddingY = Space::X12;
    ui.open("page", page);
    numbers_grid(ui);
    separator(ui, "line");
    ui.open("below", row_of(Space::X16));
    vectors(ui);
    tab_rows(ui);
    others(ui, picture);
    ui.close();
    ui.close();
    toasts(ui, "toasts", [&] {
        toast(ui, "deleted",
              {.text = literal_text("Deleted 3 entities"), .action = literal_text("Undo"), .seconds = 0.0});
        toast(ui, "built", {.text = literal_text("The game was exported"), .tone = Tone::Success, .seconds = 0.0});
        toast(ui, "failed",
              {.text = literal_text("The export failed: the Android SDK was not found. Set its folder and try again."),
               .tone = Tone::Error,
               .seconds = 0.0});
    });
}

void controls_act(Ui& ui) {
    const Node* from = ui.find("controls/page/below/tabs/drag/strip/tab:a");
    const Node* to = ui.find("controls/page/below/tabs/drag/strip/tab:c");
    if (!from || !to) return;
    const float y = from->rect.y + from->rect.h * 0.5f;
    const float x = from->rect.x + from->rect.w * 0.5f;
    ui.feed(InputEvent::move(x, y));
    ui.feed(InputEvent::down(x, y));
    ui.feed(InputEvent::move(to->rect.x + 4.0f, y));
}

// ---- What opens over the window ----------------------------------------------------------------------------------------

namespace {

std::vector<menus::Item> scene_menu() {
    std::vector<menus::Item> items{
        menus::action("New Scene", [] {}),
        menus::action("Open...", [] {}),
        menus::action(
            "Save", [] {}, false),
        menus::separator(),
        menus::action("Show Grid", [] {}),
        menus::submenu("Recent", {menus::action("level_one", [] {}), menus::action("level_two", [] {})})};
    items[0].shortcut = "Mod+N";
    items[0].icon = Icon::Add;
    items[1].shortcut = "Mod+O";
    items[2].shortcut = "Mod+S";
    items[2].reason = "Nothing has changed";
    items[4].checked = true;
    return items;
}

void press_on(Ui& ui, const char* id) {
    const Node* n = ui.find(id);
    if (!n) return;
    const float x = n->rect.x + n->rect.w * 0.5f, y = n->rect.y + n->rect.h * 0.5f;
    ui.feed(InputEvent::move(x, y));
    ui.feed(InputEvent::down(x, y));
    ui.feed(InputEvent::up(x, y));
}

}  // namespace

void OverlayScene::declare(Ui& ui) {
    NodeDesc page = column_of(kAuto, Space::X12);
    page.layout.paddingX = page.layout.paddingY = Space::X12;
    ui.open("page", page);
    const std::vector<DropOption> options{
        {.key = "rock", .name = literal_text("Rock"), .group = literal_text("Nature"), .icon = Icon::Add},
        {.key = "tree", .name = literal_text("Tree"), .group = literal_text("Nature")},
        {.key = "lamp", .name = literal_text("Lamp"), .group = literal_text("Town")},
        {.key = "bench",
         .name = literal_text("Bench"),
         .group = literal_text("Town"),
         .enabled = false,
         .reason = literal_text("No picture yet")},
    };
    const Text actions = literal_text("Actions"), files = literal_text("Files");
    const std::vector<SearchEntry> entries{
        {.key = "save", .name = literal_text("Save"), .section = actions, .shortcut = "Cmd+S", .icon = Icon::Save},
        {.key = "save_as", .name = literal_text("Save As..."), .section = actions},
        {.key = "sand", .name = literal_text("sand.png"), .section = files, .detail = literal_text("assets/textures")},
    };
    ui.open("tools", row_of());
    button(ui, "camera",
           {.name = literal_text("Camera"), .tooltip = literal_text("How the scene is looked at."), .layout = {}});
    DropDownProps drop;
    drop.name = literal_text("Object");
    drop.options = options;
    drop.value = "tree";
    drop.allowNone = true;
    drop.layout.width = 200.0f;
    drop_down(ui, "object", drop);
    SearchBoxProps search;
    search.name = literal_text("Search");
    search.entries = entries;
    search.layout.width = 220.0f;
    search_box(ui, "search", search);
    ui.close();
    if (scene == Scene::TabMenu) {
        const std::vector<TabItem> open = three_tabs();
        const TabsResult strip =
            tabs(ui, "open", {.name = literal_text("Open"), .tabs = open, .value = "b", .menu = true});
        if (!strip.menuTarget.empty()) menuTab = strip.menuTarget;
        if (!menuTab.empty()) {
            ContextMenuProps menu;
            menu.target = menuTab;
            menu.name = literal_text("Tab");
            menu.items = {menus::action("Close", [] {}), menus::action("Close others", [] {}), menus::separator(),
                          menus::action("Show in Project", [] {})};
            context_menu(ui, "tabMenu", menu);
        }
    }
    NodeDesc view = column_of(kAuto);
    view.layout.height = kOverlaysHeight - 90;
    view.layout.alignSelf = Align::Stretch;
    view.input.foreign = true;
    view.decor.skin = Skin::Field;
    ui.leaf("view", view);
    ui.close();

    if (scene == Scene::Menu) {
        PopupMenuProps menu;
        menu.name = literal_text("File");
        menu.items = scene_menu();
        menu.where.rect = fa::Rect{40 * ui.scale(), 60 * ui.scale(), 0, 0};
        menu.keyboard = true;
        popup_menu(ui, "menu", menu);
    }
    if (scene == Scene::Panels) {
        popover(ui, "options", {.name = literal_text("Camera"), .anchor = "overlays/page/tools/camera", .layout = {}},
                [&] {
                    checkbox(ui, "grid", {.name = literal_text("Grid"), .value = CheckState::On});
                    checkbox(ui, "fog", {.name = literal_text("Fog")});
                });
        sheet(ui, "settings", {.name = literal_text("Scene settings"), .over = "overlays/page/view"}, [&] {
            checkbox(ui, "shadows", {.name = literal_text("Shadows"), .value = CheckState::On});
            button(ui, "bake",
                   {.name = literal_text("Bake lights"),
                    .shortcut = Shortcut{UiKey::F5},
                    .tooltip = literal_text("Computes the light of the level once, ahead of the game.")});
        });
    }
    dialogs.declare(ui);
    tooltip_layer(ui);
}

void OverlayScene::drive(Ui& ui, int pass) {
    if (pass == 0) {
        if (scene == Scene::DropDown) press_on(ui, "overlays/page/tools/object");
        if (scene == Scene::Search) {
            press_on(ui, "overlays/page/tools/search");
            ui.feed(InputEvent::typed("sa"));
        }
        if (scene == Scene::TabMenu) {
            if (const Node* n = ui.find("overlays/page/open/strip/tab:b")) {
                const float x = n->rect.x + n->rect.w * 0.5f, y = n->rect.y + n->rect.h * 0.5f;
                ui.feed(InputEvent::move(x, y));
                ui.feed(InputEvent::down(x, y, 0.0, PointerButton::Secondary));
                ui.feed(InputEvent::up(x, y, 0.0, PointerButton::Secondary));
            }
        }
        if (scene == Scene::StackedDialog)
            dialogs.confirm(
                "unused", literal_text("Eliminar el nivel y sus archivos?"),
                literal_text("Los archivos que solo usa este nivel van a la papelera junto con su escena."),
                literal_text("Eliminar el nivel y todos los archivos que usa"), [](bool) {}, true);
        if (scene == Scene::Dialog)
            dialogs.confirm(
                "delete", literal_text("Delete level_one?"),
                literal_text("Its file is moved to the trash. Scenes that open it will not find it."),
                literal_text("Delete"), [](bool) {}, true);
    }
    if (scene == Scene::Menu && pass >= 1 && pass <= 4)  // down to the submenu, and into it
        ui.feed(InputEvent::key_down(pass == 4 ? UiKey::Right : UiKey::Down));
    if (scene == Scene::Panels && pass == 2) {
        const Node* n = ui.find("overlays/settings/body/bake");
        if (n) ui.feed(InputEvent::move(n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f));
    }
}

}  // namespace toolui_gallery
