// Every widget at rest, under the pointer, held, with the keyboard, off, refused and with more text than fits.
#include "gallery_widgets.h"

#include <functional>
#include <string>
#include <utility>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"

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

}  // namespace toolui_gallery
