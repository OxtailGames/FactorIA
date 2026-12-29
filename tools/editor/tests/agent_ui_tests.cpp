// editor.ui.* without a window (fa/editor/agent_ui.h): a host made of a toolkit tree and of panels' widgets written
// by hand stands in for the editor.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <memory>
#include <random>
#include <regex>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/editor/agent_ui.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::editor;

namespace {

struct Legacy {
    std::string name;
    Rect rect;
    std::uint32_t item = 0;
    bool enabled = true, shown = true, field = false, secret = false;
    std::string text = {};
    std::string panel = "inspector";
    bool number = false;  // takes a typed number without being a text field
    bool replaces = false;
};

struct FakeHost final : AgentHost {
    toolui::Strings strings;
    toolui::Ui ui{"editor", strings};
    toolui::Theme theme = toolui::Theme::graphite();
    std::function<void(toolui::Ui&)> declare = [](toolui::Ui&) {};
    std::vector<Legacy> panels;
    std::map<std::string, PanelWidget> widgets;
    std::map<std::string, std::string> aliases;
    std::uint64_t frames = 1;
    std::string dialogName, coveredBy, windowAt, scrollTo;
    bool dialogHoldsWidgets = false, scrollingWorks = true, readable = true;
    std::uint32_t keyboard = 0;  // the item that has it, 0: none
    bool selected = false;
    std::vector<std::string> pressed;  // the panels' widgets, in order
    int secondaryPresses = 0, prepared = 0, downs = 0, ups = 0, cancels = 0;
    bool modifier = false;  // held for a click that types into a slider
    int modifiedDowns = 0;
    Vec2 at{};
    std::string lockHolder, lockedFolder, run = "chat-a", otherUnder;
    std::function<void(AgentPointer)> onPointer;  // what a press sets going in the window
    std::function<void()> onKey;
    std::set<std::string, std::less<>> replacingNodes;  // nodes that, as they stand, write over a file

    void next_frame() {
        ++frames;
        ui.begin({800, 600, 1.0f}, theme);
        declare(ui);
        ui.end();
        widgets.clear();
        for (const Legacy& l : panels) {
            const bool shown = l.shown || (scrollingWorks && scrollTo == l.name);
            widgets[l.name] = PanelWidget{l.panel, l.rect, l.item, 1, l.enabled, shown, frames, l.field || l.number};
            widgets[l.name].replaces = l.replaces;
        }
    }

    toolui::Ui* window_ui() override { return &ui; }
    std::uint64_t frame() const override { return frames; }
    const std::map<std::string, PanelWidget>& panel_widgets() const override { return widgets; }
    const std::map<std::string, std::string>& node_aliases() const override { return aliases; }
    bool node_replaces(std::string_view id) const override { return replacingNodes.contains(id); }
    bool secret_widget(const PanelWidget& w) const override {
        for (const Legacy& l : panels)
            if (l.item == w.item && l.secret) return true;
        return false;
    }
    std::vector<Rect> secret_rects() const override {
        std::vector<Rect> out;
        for (const Legacy& l : panels)
            if (l.secret) out.push_back(l.rect);
        return out;
    }
    std::string modal() const override { return dialogName; }
    bool in_modal(const PanelWidget&) const override { return dialogHoldsWidgets; }
    std::string panel_window_at(Vec2) const override { return windowAt; }
    std::string covering(const PanelWidget&, Vec2) const override { return coveredBy; }
    void scroll_to(const std::string& name) override { scrollTo = name; }
    std::string other_under(const PanelWidget&) const override { return otherUnder; }
    std::string calling_run() const override { return run; }
    std::string locked_for(const std::string& caller, const std::string& file) const override {
        if (lockHolder.empty() || caller == lockHolder) return {};
        if (!file.empty() && file.find("/" + lockedFolder + "/") == std::string::npos) return {};
        return "Chat \"" + lockHolder + "\" is writing in " + lockedFolder + "/ and holds its lock";
    }
    bool has_keyboard(const PanelWidget& w) const override { return keyboard != 0 && keyboard == w.item; }

    std::optional<std::string> keyboard_text(const PanelWidget& w) const override {
        for (const Legacy& l : panels)
            if (l.item == w.item && has_keyboard(w)) return l.text;
        return std::nullopt;
    }

    void type_modifier(bool on) override { modifier = on; }
    void pointer(AgentPointer type, Vec2 to, bool secondary) override {
        at = to;
        if (onPointer) onPointer(type);
        if (type == AgentPointer::Cancel) {
            ++cancels;
            ui.feed(toolui::InputEvent::cancel());
            return;
        }
        const auto button = secondary ? toolui::PointerButton::Secondary : toolui::PointerButton::Primary;
        if (type == AgentPointer::Move) {
            ui.feed(toolui::InputEvent::move(to.x, to.y));
        } else if (type == AgentPointer::Down) {
            ++downs;
            if (modifier) ++modifiedDowns;
            ui.feed(toolui::InputEvent::down(to.x, to.y, 0.0, button));
        } else {
            ++ups;
            ui.feed(toolui::InputEvent::up(to.x, to.y, 0.0, button));
            keyboard = 0;
            for (const Legacy& l : panels)
                if (l.rect.contains(to)) {
                    pressed.push_back(l.name);
                    if (secondary) ++secondaryPresses;
                    if (l.field) keyboard = l.item;
                }
        }
    }
    Legacy* typing() {
        for (Legacy& l : panels)
            if (keyboard != 0 && l.item == keyboard) return &l;
        return nullptr;
    }
    void key(AgentKey which) override {
        if (onKey) onKey();
        if (Legacy* l = typing()) {
            if (which == AgentKey::SelectAll) selected = true;
            if (which == AgentKey::Backspace && selected) l->text.clear();
            if (which == AgentKey::Enter) l->text += "<enter>";
            return;
        }
        const toolui::UiKey code = which == AgentKey::Enter       ? toolui::UiKey::Enter
                                   : which == AgentKey::Backspace ? toolui::UiKey::Backspace
                                                                  : toolui::UiKey::A;
        std::uint8_t held = 0;
#if defined(__APPLE__)
        if (which == AgentKey::SelectAll) held = toolui::mods::kSuper;
#else
        if (which == AgentKey::SelectAll) held = toolui::mods::kCtrl;
#endif
        ui.feed(toolui::InputEvent::key_down(code, held));
        ui.feed(toolui::InputEvent::key_up(code, held));
    }
    void character(char32_t c) override {
        std::string text;
        append_utf8(text, c);
        if (Legacy* l = typing())
            l->text += text;
        else
            ui.feed(toolui::InputEvent::typed(text));
    }
    static void append_utf8(std::string& out, char32_t c) {
        if (c < 0x80) {
            out += char(c);
        } else if (c < 0x800) {
            out += char(0xC0 | (c >> 6));
            out += char(0x80 | (c & 0x3F));
        } else {
            out += char(0xE0 | (c >> 12));
            out += char(0x80 | ((c >> 6) & 0x3F));
            out += char(0x80 | (c & 0x3F));
        }
    }
    bool input_drained() const override { return true; }
    std::optional<Rect> panel_rect(const std::string& panel) const override {
        if (panel == "inspector") return Rect{400, 0, 400, 600};
        return std::nullopt;
    }
    std::vector<std::string> panel_ids() const override { return {"inspector"}; }
    float scale() const override { return 2.0f; }
    void prepare_capture() override { ++prepared; }
    bool capture(Image& img) override {
        if (!readable) return false;
        img.width = 800;
        img.height = 600;
        img.rgba.assign(std::size_t(800) * 600 * 4, 200);
        return true;
    }
};

struct Editor_ {
    FakeHost host;
    AgentUi agent{host};
    CommandRegistry commands;
    double now = 0.0;
    int framesTaken = 0;

    Editor_() {
        register_agent_ui_commands(commands, &agent);
        host.next_frame();
    }

    // The call as the editor runs it from its queue: frames go by until it answers.
    CommandResult call(const std::string& name, const Json& args, int frameLimit = 200) {
        agent.accept(true);
        CommandResult r = commands.call(name, args);
        agent.accept(false);
        if (!r.ok || !agent.pending()) return r;
        std::optional<CommandResult> answer;
        agent.launch([&](CommandResult result) { answer = std::move(result); }, now);
        for (framesTaken = 1; framesTaken <= frameLimit && !answer; ++framesTaken) {
            host.next_frame();
            now += 0.1;
            agent.step(now);
        }
        REQUIRE_MESSAGE(answer.has_value(), name << " did not answer: " << args.dump());
        return *answer;
    }
    Json ok(const std::string& name, const Json& args) {
        const CommandResult r = call(name, args);
        REQUIRE_MESSAGE(r.ok, name << " " << args.dump() << ": " << r.error.dump());
        return r.result;
    }
    // The error's "code: message | hint".
    std::string refused(const std::string& name, const Json& args) {
        const CommandResult r = call(name, args);
        REQUIRE_MESSAGE(!r.ok, name << " " << args.dump() << " was not refused: " << r.result.dump());
        return r.error.value("code", "") + ": " + r.error.value("message", "") + " | " + r.error.value("hint", "");
    }
};

bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }

Json item_of(const Json& list, const std::string& id) {
    for (const Json& item : list["items"])
        if (item.value("id", "") == id) return item;
    return nullptr;
}

}  // namespace

TEST_CASE("editor.ui.list: the toolkit's nodes and the panels' widgets in one list") {
    Editor_ e;
    bool boxed = false;
    e.host.declare = [&](toolui::Ui& ui) {
        toolui::button(ui, "save", {.name = toolui::literal_text("Save all")});
        toolui::checkbox(
            ui, "box",
            {.name = toolui::literal_text("Grid"), .value = boxed ? toolui::CheckState::On : toolui::CheckState::Off});
        toolui::text_field(ui, "secret", {.name = toolui::literal_text("Token"), .value = "hunter2", .password = true});
    };
    e.host.aliases["toolbar:save"] = "editor/save";
    e.host.panels = {{.name = "insp:b", .rect = {500, 40, 50, 20}},
                     {.name = "insp:a", .rect = {400, 40, 50, 20}},
                     {.name = "insp:off", .rect = {400, 70, 50, 20}, .enabled = false},
                     {.name = "platform:pw", .rect = {400, 100, 50, 20}, .item = 7, .secret = true},
                     {.name = "project:delete-confirm", .rect = {400, 130, 50, 20}}};
    e.host.next_frame();

    const Json all = e.ok("editor.ui.list", Json::object());
    CHECK(all["total"].get<int>() == 8);
    const Json save = item_of(all, "editor/save");
    CHECK(save.value("alias", "") == "toolbar:save");
    CHECK(save.value("role", "") == "button");
    CHECK(save.value("name", "") == "Save all");
    const Json secret = item_of(all, "editor/secret");
    CHECK(secret.value("secret", false));
    CHECK_FALSE(secret.contains("value"));
    CHECK(all.dump().find("hunter2") == std::string::npos);
    CHECK(item_of(all, "platform:pw").value("secret", false));
    CHECK(item_of(all, "insp:a").value("role", "") == "legacy");
    CHECK(item_of(all, "insp:a").value("panel", "") == "inspector");
    CHECK_FALSE(item_of(all, "insp:off").value("enabled", true));
    CHECK(item_of(all, "project:delete-confirm").contains("needsPerson"));

    // By panel: the widgets read top to bottom and left to right, a page at a time.
    const Json first = e.ok("editor.ui.list", {{"panel", "inspector"}, {"limit", 2}});
    CHECK(first["total"].get<int>() == 5);
    CHECK(first["items"][0].value("id", "") == "insp:a");
    CHECK(first["items"][1].value("id", "") == "insp:b");
    const Json rest = e.ok("editor.ui.list", {{"panel", "inspector"}, {"cursor", first.value("nextCursor", "")}});
    CHECK(rest["items"].size() == 3);
    CHECK_FALSE(rest.contains("nextCursor"));
    CHECK(e.ok("editor.ui.list", {{"role", "button"}})["total"].get<int>() == 1);
    CHECK(e.ok("editor.ui.list", {{"name", "toolbar:"}})["total"].get<int>() == 1);
    CHECK(e.ok("editor.ui.list", {{"name", "save ALL"}})["total"].get<int>() == 1);
    CHECK(e.ok("editor.ui.list", {{"id", "insp:b"}})["total"].get<int>() == 1);
    CHECK(has(e.refused("editor.ui.list", {{"cursor", "x"}}), "invalid_argument"));

    // A mistyped recorded name of a toolkit widget is answered with that name.
    CHECK(has(e.refused("editor.ui.press", {{"id", "toolbar:sav"}}), "Did you mean 'toolbar:save'"));
}

TEST_CASE("editor.ui.press: the toolkit's and the panels' widgets, through the pointer") {
    Editor_ e;
    int clicks = 0;
    bool enabled = true;
    e.host.declare = [&](toolui::Ui& ui) {
        if (toolui::button(ui, "save",
                           {.name = toolui::literal_text("Save"),
                            .enabled = enabled,
                            .reason = toolui::literal_text("nothing is unsaved")})
                .clicked)
            ++clicks;
    };
    e.host.aliases["toolbar:save"] = "editor/save";
    e.host.panels = {{.name = "insp:add", .rect = {400, 40, 50, 20}},
                     {.name = "insp:off", .rect = {400, 70, 50, 20}, .enabled = false},
                     {.name = "insp:far", .rect = {400, 100, 50, 20}, .shown = false}};
    e.host.next_frame();

    CHECK(e.ok("editor.ui.press", {{"id", "toolbar:save"}}).value("ok", false));
    e.host.next_frame();
    CHECK(clicks == 1);
    e.ok("editor.ui.press", {{"id", "editor/save"}});
    e.host.next_frame();
    CHECK(clicks == 2);
    e.ok("editor.ui.press", {{"id", "insp:add"}});
    CHECK(e.host.pressed == std::vector<std::string>{"insp:add"});
    e.ok("editor.ui.press", {{"id", "insp:add"}, {"times", 2}, {"button", "menu"}});
    CHECK(e.host.pressed.size() == 3);
    CHECK(e.host.secondaryPresses == 2);

    // Out of sight: the panel scrolls to it first.
    e.ok("editor.ui.press", {{"id", "insp:far"}});
    CHECK(e.host.pressed.back() == "insp:far");
    CHECK(e.host.scrollTo.empty());
    e.host.scrollingWorks = false;
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:far"}}), "out of sight"));

    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:off"}}), "it is off"));
    enabled = false;
    e.host.next_frame();
    CHECK(has(e.refused("editor.ui.press", {{"id", "toolbar:save"}}), "nothing is unsaved"));
    enabled = true;
    e.host.next_frame();

    e.host.coveredBy = "Import image";
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "covered by 'Import image'"));
    e.host.coveredBy.clear();
    e.host.windowAt = "Loose window";
    CHECK(has(e.refused("editor.ui.press", {{"id", "toolbar:save"}}), "panel window 'Loose window'"));
    e.host.windowAt.clear();
    e.host.dialogName = "Delete the project?";
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "dialog 'Delete the project?' is open"));
    CHECK(has(e.refused("editor.ui.press", {{"id", "toolbar:save"}}), "dialog 'Delete the project?' is open"));
    e.host.dialogHoldsWidgets = true;
    CHECK(e.ok("editor.ui.press", {{"id", "insp:add"}})["dialog"].value("name", "") == "Delete the project?");
    e.host.dialogName.clear();

    const std::string missing = e.refused("editor.ui.press", {{"id", "insp:ad"}});
    CHECK(has(missing, "not_found"));
    CHECK(has(missing, "Did you mean"));
    CHECK(has(missing, "insp:add"));
    CHECK(has(e.refused("editor.ui.press", Json::object()), "\"id\""));
    CHECK(clicks == 2);
}

TEST_CASE("editor.ui: what only a person does is refused") {
    Editor_ e;
    std::string chosen;
    bool open = false;
    e.host.declare = [&](toolui::Ui& ui) {
        if (toolui::button(ui, "open", {.name = toolui::literal_text("Open")}).clicked) open = true;
        if (!open) return;
        const toolui::DialogResult r =
            toolui::dialog(ui, "ask",
                           {.title = toolui::literal_text("Delete it?"),
                            .buttons = {{.key = "delete", .name = toolui::literal_text("Delete"), .danger = true},
                                        {.key = "cancel", .name = toolui::literal_text("Cancel"), .cancel = true}}});
        if (!r.chosen.empty()) chosen = r.chosen, open = false;
    };
    e.host.aliases["toolbar:open"] = "editor/open";
    e.host.panels = {{.name = "trust:record", .rect = {400, 40, 50, 20}},
                     {.name = "aiset:project:replace-ok", .rect = {400, 70, 50, 20}},
                     {.name = "aiset:project:replace-cancel", .rect = {400, 100, 50, 20}}};
    e.host.next_frame();
    for (const char* id : {"trust:record", "aiset:project:replace-ok"}) {
        const std::string why = e.refused("editor.ui.press", {{"id", id}});
        CHECK(has(why, "needs_person"));
        CHECK(has(why, "only the person"));
    }
    CHECK(e.host.pressed.empty());
    e.ok("editor.ui.press", {{"id", "aiset:project:replace-cancel"}});

    // A button the toolkit paints as dangerous, in a dialog: listed, and refused; the way out is anybody's.
    e.ok("editor.ui.press", {{"id", "editor/open"}});
    e.host.next_frame();
    const Json list = e.ok("editor.ui.list", {{"role", "button"}});
    REQUIRE(list.contains("dialog"));
    std::string danger, cancel;
    for (const Json& item : list["items"]) {
        if (item.value("name", "") == "Delete") danger = item.value("id", "");
        if (item.value("name", "") == "Cancel") cancel = item.value("id", "");
    }
    REQUIRE_FALSE(danger.empty());
    REQUIRE_FALSE(cancel.empty());
    CHECK(item_of(list, danger).contains("needsPerson"));
    CHECK(has(e.refused("editor.ui.press", {{"id", danger}}), "needs_person"));
    e.ok("editor.ui.press", {{"id", cancel}});
    e.host.next_frame();
    CHECK(chosen == "cancel");
}

TEST_CASE("editor.ui: a node that as it stands writes over a file is the person's") {
    // A button of the toolkit that is anybody's, until the window knows what it would do now (a Run over a file
    // that exists).
    Editor_ e;
    int presses = 0;
    e.host.declare = [&](toolui::Ui& ui) {
        if (toolui::button(ui, "save", {.name = toolui::literal_text("Save")}).clicked) ++presses;
    };
    e.host.aliases["toolbar:save"] = "editor/save";
    e.host.next_frame();
    e.ok("editor.ui.press", {{"id", "editor/save"}});
    e.host.next_frame();
    CHECK(presses == 1);

    e.host.replacingNodes.insert("editor/save");
    for (const char* id : {"editor/save", "toolbar:save"}) {
        const std::string why = e.refused("editor.ui.press", {{"id", id}});
        CHECK(has(why, "needs_person"));
        CHECK(has(why, "writes over a file"));
    }
    CHECK(presses == 1);
    const Json list = e.ok("editor.ui.list", {{"role", "button"}});
    bool marked = false;
    for (const Json& item : list["items"])
        if (item.value("name", "") == "Save") marked = item.contains("needsPerson");
    CHECK(marked);
}

TEST_CASE("editor.ui: a row that is light off the screen comes into view and its control does the work") {
    // As the Inspector declares its rows: only a name while off the screen, whole once in sight.
    Editor_ e;
    std::string value = "sword";
    bool on = false, whole = false;
    e.host.declare = [&](toolui::Ui& ui) {
        ui.scroll("area", {.height = 200.0f});
        toolui::NodeDesc space;
        space.layout.height = 2000.0f;
        space.layout.shrink = 0.0f;
        ui.leaf("space", space);
        whole = ui.scroll_offset("editor/area").y > 1700.0f;
        for (const char* key : {"name", "flag"}) {
            toolui::NodeDesc row;
            row.kind = whole ? "formRow" : "lightRow";
            row.input.focus = !whole;
            row.layout.height = 24.0f;
            row.layout.shrink = 0.0f;
            ui.open(key, row);
            if (whole) {
                ui.column("control", {});
                if (std::string_view(key) == "name") {
                    const auto r = toolui::text_field(ui, "v", {.name = toolui::literal_text("Name"), .value = value});
                    if (r.changed) value = r.value;
                } else if (toolui::checkbox(ui, "v",
                                            {.name = toolui::literal_text("Flag"),
                                             .value = on ? toolui::CheckState::On : toolui::CheckState::Off})
                               .changed) {
                    on = !on;
                }
                ui.close();
            }
            ui.close();
        }
        ui.close();
    };
    e.host.next_frame();
    SUBCASE("type") {
        e.ok("editor.ui.type", {{"id", "editor/area/name"}, {"text", "shield"}, {"clear", true}});
        e.host.next_frame();
        CHECK(value == "shield");
    }
    SUBCASE("set") {
        e.ok("editor.ui.set", {{"id", "editor/area/name"}, {"value", "shield"}});
        e.host.next_frame();
        CHECK(value == "shield");
    }
    SUBCASE("press") {
        e.ok("editor.ui.press", {{"id", "editor/area/flag"}});
        e.host.next_frame();
        CHECK(on);
    }
    CHECK(whole);
}

TEST_CASE("editor.ui.type: the field takes the keyboard and then the characters") {
    Editor_ e;
    std::string value = "old";
    int submitted = 0;
    e.host.declare = [&](toolui::Ui& ui) {
        const toolui::TextFieldResult r =
            toolui::text_field(ui, "name", {.name = toolui::literal_text("Name"), .value = value});
        value = r.value;
        if (r.submitted) ++submitted;
        toolui::text_field(ui, "pw", {.name = toolui::literal_text("Password"), .password = true});
        toolui::button(ui, "go", {.name = toolui::literal_text("Go")});
    };
    e.host.aliases["toolbar:go"] = "editor/go";
    e.host.panels = {{.name = "insp:name", .rect = {400, 40, 100, 20}, .item = 3, .field = true, .text = "was"},
                     {.name = "aiset:key:x", .rect = {400, 70, 100, 20}, .item = 4, .field = true, .secret = true},
                     {.name = "ai:input", .rect = {400, 100, 100, 20}, .item = 5, .field = true},
                     {.name = "insp:button", .rect = {400, 130, 100, 20}, .item = 6}};
    e.host.next_frame();

    e.ok("editor.ui.type", {{"id", "editor/name"}, {"text", "h\u00e9ro"}, {"clear", true}});
    e.host.next_frame();
    CHECK(value == "h\u00e9ro");
    e.ok("editor.ui.type", {{"id", "editor/name"}, {"text", "s\n"}});
    e.host.next_frame();
    CHECK(value == "h\u00e9ros");
    CHECK(submitted == 1);
    CHECK(e.ok("editor.ui.list", {{"id", "editor/name"}})["items"][0].value("value", "") == "h\u00e9ros");

    CHECK_EQ(e.host.modifiedDowns, 0);  // a toolkit field is clicked as a person clicks it
    e.ok("editor.ui.type", {{"id", "insp:name"}, {"text", " more"}});
    CHECK_GT(e.host.modifiedDowns, 0);  // a panel's is clicked with the key that opens a slider for typing
    CHECK_FALSE(e.host.modifier);       // and let go of
    CHECK(e.host.panels[0].text == "was more");
    e.ok("editor.ui.type", {{"id", "insp:name"}, {"text", "new\n"}, {"clear", true}});
    CHECK(e.host.panels[0].text == "new<enter>");
    // A panel's field tells what it holds while it has the keyboard.
    CHECK(e.ok("editor.ui.list", {{"id", "insp:name"}})["items"][0].value("value", "") == "new<enter>");
    e.ok("editor.ui.wait", {{"id", "insp:name"}, {"state", "value"}, {"value", "new<enter>"}});
    CHECK_FALSE(e.ok("editor.ui.list", {{"id", "insp:button"}})["items"][0].contains("value"));

    CHECK(has(e.refused("editor.ui.type", {{"id", "aiset:key:x"}, {"text", "k"}}), "needs_person"));
    CHECK(has(e.refused("editor.ui.type", {{"id", "editor/pw"}, {"text", "k"}}), "needs_person"));
    CHECK(e.host.panels[1].text.empty());
    CHECK(has(e.refused("editor.ui.type", {{"id", "ai:input"}, {"text", "hi\n"}}), "the person sends it"));
    e.ok("editor.ui.type", {{"id", "ai:input"}, {"text", "hi"}});
    CHECK(e.host.panels[2].text == "hi");
    e.host.dialogName = "Sure?";
    e.host.dialogHoldsWidgets = true;
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", "\n"}}), "answer the open dialog"));
    e.host.dialogName.clear();
    CHECK(has(e.refused("editor.ui.type", {{"id", "editor/go"}, {"text", "a"}}), "takes no text"));
    // What takes no text is not touched: no click at all.
    const std::size_t before = e.host.pressed.size();
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:button"}, {"text", "a"}}), "takes no text"));
    CHECK(e.host.pressed.size() == before);
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", "a\tb"}}), "control character"));
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", std::string(5000, 'a')}}), "4096"));
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", ""}}), "nothing to type"));
}

TEST_CASE("editor.ui.set and editor.ui.wait") {
    Editor_ e;
    bool on = false, extra = false;
    e.host.declare = [&](toolui::Ui& ui) {
        on = toolui::checkbox(
                 ui, "grid",
                 {.name = toolui::literal_text("Grid"), .value = on ? toolui::CheckState::On : toolui::CheckState::Off})
                 .checked;
        if (extra) toolui::button(ui, "late", {.name = toolui::literal_text("Late")});
    };
    e.host.panels = {{.name = "insp:add", .rect = {400, 40, 50, 20}}};
    e.host.next_frame();

    CHECK(e.ok("editor.ui.set", {{"id", "editor/grid"}, {"value", true}}).value("value", false));
    e.host.next_frame();
    CHECK(on);
    CHECK(has(e.refused("editor.ui.type", {{"id", "editor/grid"}, {"text", "a"}}), "editor.ui.set {"));
    CHECK(has(e.refused("editor.ui.set", {{"id", "insp:add"}, {"value", 1}}), "takes no value"));
    CHECK(has(e.refused("editor.ui.set", {{"id", "editor/grid"}}), "value"));

    e.ok("editor.ui.wait", {{"id", "editor/grid"}, {"state", "value"}, {"value", true}});
    e.ok("editor.ui.wait", {{"id", "insp:add"}, {"state", "enabled"}});
    e.ok("editor.ui.wait", {{"id", "editor/late"}, {"state", "absent"}});
    e.ok("editor.ui.wait", {{"dialog", false}});
    const std::string late = e.refused("editor.ui.wait", {{"id", "editor/late"}, {"timeoutMs", 300}});
    CHECK(has(late, "timeout"));
    CHECK(has(late, "not on screen"));
    CHECK(e.framesTaken < 10);
    CHECK(has(e.refused("editor.ui.wait", {{"id", "editor/grid"}, {"state", "disabled"}, {"timeoutMs", 0}}), "on"));
    CHECK(has(e.refused("editor.ui.wait", Json::object()), "either"));
    CHECK(has(e.refused("editor.ui.wait", {{"id", "insp:add"}, {"state", "value"}, {"value", 1}}), "no value"));

    // While it waits no frame is asked for: it wakes for what happens, or once at its limit.
    e.agent.accept(true);
    e.commands.call("editor.ui.wait", {{"id", "editor/late"}});
    e.agent.accept(false);
    std::optional<CommandResult> answer;
    e.agent.launch([&](CommandResult r) { answer = std::move(r); }, 10.0);
    CHECK(e.agent.listening());
    e.host.next_frame();
    e.agent.step(10.0);
    CHECK_FALSE(e.agent.wants_frame());
    REQUIRE(e.agent.next_deadline());
    CHECK(*e.agent.next_deadline() == doctest::Approx(15.0));
    extra = true;
    e.host.next_frame();
    e.agent.step(10.5);
    REQUIRE(answer);
    CHECK(answer->ok);
    CHECK_FALSE(e.agent.listening());
}

TEST_CASE("editor.ui.screenshot: a panel, cut out, secrets painted over") {
    Editor_ e;
    e.host.panels = {{.name = "platform:pw", .rect = {600, 100, 100, 40}, .item = 7, .secret = true}};
    e.host.next_frame();

    const Json shot = e.ok("editor.ui.screenshot", {{"panel", "inspector"}});
    CHECK(shot.value("width", 0) == 200);  // 400 pixels of a window with a scale of 2
    CHECK(shot.value("height", 0) == 300);
    CHECK(shot["$image"].value("mimeType", "") == "image/png");
    CHECK(e.host.prepared == 1);
    const std::vector<unsigned char> png = base64_decode(shot["$image"].value("base64", ""));
    REQUIRE_FALSE(png.empty());
    const Result<Image> picture = decode_image(png.data(), png.size());
    REQUIRE(picture);
    const Image& img = picture.value();
    auto red = [&](int x, int y) { return int(img.rgba[std::size_t(y * img.width + x) * 4]); };
    CHECK(red(10, 10) == 200);
    CHECK(red(110, 55) == 64);  // the password field

    CHECK(e.ok("editor.ui.screenshot", Json::object()).value("width", 0) == 400);
    CHECK(e.ok("editor.ui.screenshot", {{"id", "platform:pw"}}).value("width", 0) == 50);
    CHECK(has(e.refused("editor.ui.screenshot", {{"panel", "inspecto"}}), "Did you mean"));
    CHECK(has(e.refused("editor.ui.screenshot", {{"id", "nothing"}}), "not_found"));
    CHECK(has(e.refused("editor.ui.screenshot", {{"panel", "inspector"}, {"id", "x"}}), "not both"));
    e.host.readable = false;
    CHECK(has(e.refused("editor.ui.screenshot", Json::object()), "unavailable"));
}

TEST_CASE("editor.ui: refused outside the editor's queue, and answered when the project goes") {
    Editor_ e;
    const CommandResult direct = e.commands.call("editor.ui.list", Json::object());
    CHECK_FALSE(direct.ok);
    CHECK(direct.error.value("code", "") == "unavailable");
    CommandRegistry bare;
    register_agent_ui_commands(bare, nullptr);
    CHECK_FALSE(bare.call("editor.ui.press", {{"id", "x"}}).ok);
    for (const char* name : {"editor.ui.list", "editor.ui.press", "editor.ui.type", "editor.ui.set", "editor.ui.wait",
                             "editor.ui.screenshot"}) {
        const CommandInfo* info = bare.info(name);
        REQUIRE_MESSAGE(info != nullptr, name);
        CHECK_FALSE(info->capabilities.empty());
    }

    e.agent.accept(true);
    e.commands.call("editor.ui.wait", {{"dialog", true}});
    e.agent.accept(false);
    std::optional<CommandResult> answer;
    e.agent.launch([&](CommandResult r) { answer = std::move(r); }, 0.0);
    e.agent.abort("the editor closed the project");
    REQUIRE(answer);
    CHECK_FALSE(answer->ok);
    CHECK(has(answer->error.value("message", ""), "closed the project"));
    CHECK_FALSE(e.agent.listening());
}

TEST_CASE("editor.ui.list: a list of 100,000 rows answers from what is on screen") {
    Editor_ e;
    toolui::VectorModel model;
    for (int i = 0; i < 100000; ++i) model.items.push_back({"k" + std::to_string(i), "Row " + std::to_string(i), {}});
    e.host.declare = [&](toolui::Ui& ui) {
        toolui::ListProps props;
        props.name = toolui::literal_text("Rows");
        props.model = &model;
        props.layout.width = 300;
        props.layout.height = 500;
        toolui::list(ui, "rows", props);
    };
    e.host.next_frame();
    e.host.next_frame();
    Json answer;
    double best = 1e9;
    for (int i = 0; i < 5; ++i) {  // the answer alone: the frame before it is the window's, asked or not
        e.agent.accept(true);
        e.commands.call("editor.ui.list", Json::object());
        e.agent.accept(false);
        e.agent.launch([&](CommandResult r) { answer = r.result; }, 0.0);
        e.host.next_frame();
        const auto began = std::chrono::steady_clock::now();
        e.agent.step(0.0);
        best =
            std::min(best, std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - began).count());
    }
    CHECK(answer["total"].get<int>() < 100);
    CHECK(answer["total"].get<int>() > 5);
    MESSAGE("editor.ui.list over 100,000 rows: " << best << " ms");
    CHECK(best < 50.0);  // the budget is 2 ms (a Release build); this is a safety net for a loaded Debug one
}

TEST_CASE("editor.ui.type: Enter never sends to an AI, by whatever id its box is addressed") {
    Editor_ e;
    std::string value;
    int submitted = 0;
    e.host.declare = [&](toolui::Ui& ui) {
        const toolui::TextFieldResult r =
            toolui::text_field(ui, "name", {.name = toolui::literal_text("Message"), .value = value});
        value = r.value;
        if (r.submitted) ++submitted;
    };
    e.host.aliases["ai:input"] = "editor/name";  // the AI Assistant's box is a node with that name too
    e.host.next_frame();
    CHECK(has(e.refused("editor.ui.type", {{"id", "editor/name"}, {"text", "hi\n"}}), "the person sends it"));
    CHECK(has(e.refused("editor.ui.set", {{"id", "editor/name"}, {"value", "hi"}}), "typed into, not set"));
    CHECK(submitted == 0);
    e.ok("editor.ui.type", {{"id", "editor/name"}, {"text", "hi"}});
    CHECK(value == "hi");
}

TEST_CASE("editor.ui: a control is an agent's only when it is classified so") {
    for (const char* name :
         {"insp:add", "insp:delete-component", "tree:delete me", "toolbar:panels", "a3:delete", "mod:paint:remove",
          "aiset:project:replace-cancel", "send:cancel", "ai:input", "ai:jump", "menu:save", "img:layer:remove"}) {
        CAPTURE(name);
        CHECK_FALSE(agent_access(name).person);
    }
    // Nobody classified them, or a safe stem with a word that says what it does.
    for (const char* name : {"brandnew:thing", "menu:brandnew", "toolbar:delete", "anim:upload", "gr:overwrite-all"}) {
        CAPTURE(name);
        CHECK(agent_access(name).person);
        CHECK_FALSE(agent_access(name).classified);
    }
    for (const char* name : {"share:settings:mode",
                             "ai:lock:release:scenes",
                             "ai:approve:yes",
                             "ai:approve:all",
                             "ai:approve:cancel",
                             "ai:revert",
                             "ai:undo-revert",
                             "ai:run",
                             "ai:stop",
                             "ai:stuck:stop",
                             "ai:review:start",
                             "rep:review:send",
                             "rep:run",
                             "rep:delete",
                             "rep:ask:delete",
                             "ai:message",
                             "ai:roles:save",
                             "trust:record",
                             "setup:install",
                             "update:now",
                             "platform:keystore-choose",
                             "platform:choose:icon",
                             "exp:android",
                             "project:open",
                             "proj:delete-confirm",
                             "gr:conflict:overwrite",
                             "snd:family",
                             "textmenu:Paste",
                             "menu:check-updates",
                             "img:provider:key",
                             "recipe:regenerate",
                             "insp:ctx:apply",
                             "insp:hdrctx:apply",
                             "fb:retrospective",
                             "fb:send",
                             "fb:share:FB-0001",
                             "fb:delete:ok",
                             "help:web:open",
                             "examples:create",
                             "tbl:force",
                             "anim:gen:overwrite",
                             "dress:overwrite",
                             "dress:bake-replace",
                             "a3:genreplace"}) {
        CAPTURE(name);
        CHECK(agent_access(name).person);
        CHECK(agent_access(name).classified);
    }
    // What the editor keeps in the user's folder, whichever control writes it.
    for (const char* name : {"menu:draw-on-demand", "menu:play-keep-past", "timebar:keep-past", "menu:play-full",
                             "menu:viewport-view:top", "viewport:camera-trackpad"}) {
        CAPTURE(name);
        CHECK(agent_access(name).need == Capability::WriteAnywhere);
    }
    CHECK(agent_node_access("editor/status/ask.results/ask", {}, false, false).person);
    // The way out of a question is anybody's; saying no to a paid call, or closing a chat, is the person's.
    CHECK_FALSE(agent_node_access("editor/ask/buttons/cancel", {}, true, false).person);
    CHECK_FALSE(agent_node_access("editor/ask/close", {}, true, false).person);
    // What the Table panel writes over, or deletes for good, is the person's; the rest of it and Particles is anybody's.
    for (const char* id : {"error-actions/force", "removecol/buttons/remove", "csv-pop/csv-actions/import-replace",
                           "csv-pop/csv-actions/export"}) {
        CAPTURE(std::string(id));
        CHECK(agent_node_access("editor/dock/panel/table/area/table/" + std::string(id), {}, true, false).person);
    }
    for (const char* id : {"editor/dock/panel/table/area/table/toolbar/add",
                           "editor/dock/panel/table/area/table/csv-pop/csv-actions/import",
                           "editor/dock/panel/particle/area/particles/toolbar/play"}) {
        CAPTURE(std::string(id));
        CHECK_FALSE(agent_node_access(id, {}, true, false).person);
    }
    // What a window of the project shows is an agent's, whatever it calls it; a destructive button stays the person's.
    for (const char* id : {"add", "delete", "trust/publish"}) {
        CAPTURE(std::string(id));
        const std::string node = "editor/dock/panel/window.coins/area/win/" + std::string(id);
        CHECK_FALSE(agent_node_access(node, {}, true, false).person);
        CHECK(agent_node_access(node, {}, true, true).person);
    }
    // Allowing what a changed window asks for is the person's.
    CHECK(agent_node_access("editor/dock/panel/window.coins/area/allow/yes", {}, true, false).person);
    // What the Animation panel writes over is the person's to decide.
    for (const char* id : {"generate/body/overwrite", "generate/body/generate-replace", "autorig/body/overwrite",
                           "autorig/body/create-replace"}) {
        CAPTURE(std::string(id));
        CHECK(agent_node_access("editor/dock/panel/animation/area/clips/" + std::string(id), {}, false, false).person);
    }
    // The tool sections of the Inspector answer by their names, as their windows did: the brushes
    // are anybody's (the one that erases too: it is a mode), and Clear asks by a second press.
    const std::string section = "editor/dock/panel/inspector/body/section-foliage/tool-keys/foliage/";
    for (const char* name : {"ter:mode:sculpt",  "ter:holes:cut",   "fol:mode:add",
                             "fol:mode:remove",  "fol:scatter",     "fol:clear",
                             "tm:mode:eraser",   "tm:palette",      "tm:layer:0",
                             "spl:editing",      "spl:closed",      "spl:row:0",
                             "spl:delete",       "bone:tool:chain", "bone:bind",
                             "bone:autoweights", "veh:head:tune",   "veh:tune:Vehicle.finalDrive",
                             "veh:apply",        "veh:check"}) {
        CAPTURE(name);
        const AgentAccess access = agent_node_access(section + "x", name, true, false);
        CHECK(access.classified);
        CHECK_FALSE(access.person);
    }
    // Forgetting the values changed while the game ran is the person's.
    for (const char* name : {"veh:discard", "veh:discard:yes", "veh:discard:scenes/other.scene.json"}) {
        CAPTURE(name);
        CHECK(agent_node_access(section + "x", name, true, false).person);
    }
    // The level and World Map sections: what writes over a file or drops unsaved work is the person's.
    const std::string level = "editor/dock/panel/inspector/body/section-worldmap/";
    for (const char* name : {"wm:create:replace", "wm:confirm:yes", "cells:ask_discard", "levelgen:replace",
                             "mod:paint:stamp-over", "mod:paint:remove_yes"}) {
        CAPTURE(name);
        CHECK(agent_node_access(level + "x", name, true, false).person);
    }
    for (const char* name : {"wm:open", "wm:build", "wm:build:cancel", "wm:save", "levelgen:replace-cancel",
                             "scenepaint:x", "postfx:x", "sset:x", "tod:x", "lm:x"}) {
        CAPTURE(name);
        const AgentAccess access = agent_node_access(level + "x", name, true, false);
        CHECK(access.classified);
        CHECK_FALSE(access.person);
    }
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/cards/card/cancel", "ai:approve:cancel", true, false).person);
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/chats/tabs/strip/tab-one/close", {}, true, false).person);
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/chats/tabs/strip/tab-one", {}, true, false).person);
    // Keep, undo and put back of what a run changed, by their names and by the ids of rows no name is given to.
    for (const char* name : {"ai:change:keep", "ai:change:undo", "ai:change:redo", "ai:change:keepAll",
                             "ai:change:overwrite", "ai:change:skip"}) {
        CAPTURE(name);
        CHECK(
            agent_node_access("editor/dock/panel/ai/area/ai/talk/conversation/body/b1.2/x", name, true, false).person);
    }
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/talk/conversation/body/b1.2/undo", {}, true, false).person);
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/talk/conversation/body/b1.2", {}, true, false).person);
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/aireview/body/content/count", {}, false, false).person);
    CHECK(agent_node_access("editor/dock/panel/ai/area/ai/aireview/body/content/focus", {}, false, false).person);
    CHECK_FALSE(
        agent_node_access("editor/dock/panel/ai/area/ai/aireview/buttons/cancel", "ai:review:cancel", true, false)
            .person);
    CHECK(agent_node_access("editor/status/ask.results/a:editor.quit", {}, false, false).person);
    CHECK_FALSE(agent_node_access("editor/status/ask.results/o:scenes/main", {}, false, false).person);
    CHECK_FALSE(agent_node_access("editor/panelsList/find.results/rows/o:ai/mark", {}, true, false).person);
    CHECK_FALSE(agent_node_access("editor/dock/panel/viewport/viewHeader/view", {}, true, false).person);
    CHECK(agent_node_access("editor/panelsList/reset", {}, true, false).person);
    CHECK(agent_node_access("editor/popup/thing", {}, true, false).person);  // a button nobody classified
    CHECK_FALSE(agent_node_access("editor/popup/field", {}, false, false).person);
    CHECK(agent_node_access("editor/toolbar/x", {}, true, true).person);  // painted as dangerous
    // Saving or dropping the tool servers is the person's; going back to edit them is not.
    CHECK(agent_node_access("editor/tools-unsaved/buttons/save", "tools:close-save", true, false).person);
    CHECK(agent_node_access("editor/tools-unsaved/buttons/discard", "tools:close-discard", true, false).person);
    CHECK_FALSE(agent_node_access("editor/tools-unsaved/buttons/keep", "tools:close-keep", true, false).person);
}

TEST_CASE("editor.ui: every rule of the person's names a widget of the editor") {
    std::string sources;
    for (const auto& entry :
         std::filesystem::directory_iterator(std::filesystem::path(FA_REPO_ROOT) / "tools/editor/src")) {
        if (entry.path().extension() != ".cpp" || entry.path().filename() == "agent_ui_person.cpp") continue;
        const std::u8string path = entry.path().generic_u8string();
        const Result<std::string> text = fs::read_text(std::string(path.begin(), path.end()));
        REQUIRE(text);
        sources += text.value();
    }
    const std::vector<std::string_view> patterns = agent_person_patterns();
    CHECK(patterns.size() > 60);
    for (const std::string_view pattern : patterns) {
        if (pattern.starts_with("editor/")) {  // a node of the frame: each part of its path is a name of its own
            std::string_view rest = pattern.substr(7);
            while (!rest.empty()) {
                const std::string part(rest.substr(0, rest.find('/')));
                CHECK_MESSAGE(sources.find('"' + part + '"') != std::string::npos, "no node is named " << pattern);
                rest.remove_prefix(std::min(rest.size(), part.size() + 1));
            }
            continue;
        }
        // A name the code builds from parts ("aiset:" + what) is there as its stem.
        const std::string stem(pattern.substr(0, pattern.find('*')));
        const bool wild = stem.size() != pattern.size();
        CHECK_MESSAGE(sources.find('"' + stem + (wild ? "" : "\"")) != std::string::npos,
                      "no widget is named " << pattern);
    }
}

TEST_CASE("editor.ui: every name a panel records is classified") {
    // The names written in the sources; one built from parts is there by its stem. A new one goes into
    // tools/editor/src/agent_ui_person.cpp, as an agent's or as the person's.
    // at_track* names an ImGui widget, mark() and track() a node of a panel the toolkit draws: porting a panel moves its
    // names over.
    const std::regex call(
        R"re(\b(at_track(_at|_number|_menu)?|at_track_node|mark|track)\(\s*(?:std::string\()?"([^"]*)"\)?\s*(\+)?)re");
    const std::regex menu(R"re("((menu|viewport):[^"]*)")re");
    // What the pages of Settings give their own helpers: form.button("key", "name", ...) and the like.
    const std::regex helper(
        R"re(\b(?:form\.button|form\.secret|press|typed_secret|labelled)\(\s*(?:form,\s*)?(?:"[^"]*"|[A-Za-z_]+),\s*(?:std::string\()?"([^"]*)"\)?\s*(\+)?)re");
    int seen = 0;
    for (const auto& entry :
         std::filesystem::directory_iterator(std::filesystem::path(FA_REPO_ROOT) / "tools/editor/src")) {
        const std::string file = entry.path().filename().string();
        if (entry.path().extension() != ".cpp" || file.starts_with("autotest") || file == "agent_ui_person.cpp")
            continue;
        const std::u8string path = entry.path().generic_u8string();
        const Result<std::string> text = fs::read_text(std::string(path.begin(), path.end()));
        REQUIRE(text);
        const std::string& source = text.value();
        std::vector<std::string> names;
        for (std::sregex_iterator it(source.begin(), source.end(), call), end; it != end; ++it)
            names.push_back((*it)[3].str() + ((*it)[4].matched ? "x" : ""));
        for (std::sregex_iterator it(source.begin(), source.end(), helper), end; it != end; ++it)
            names.push_back((*it)[1].str() + ((*it)[2].matched ? "x" : ""));
        for (std::sregex_iterator it(source.begin(), source.end(), menu), end; it != end; ++it) {
            std::string name = (*it)[1].str();
            if (name.ends_with(':')) name += "x";
            names.push_back(name);
        }
        for (const std::string& name : names) {
            if (name.find(':') == std::string::npos) continue;  // "" and the like: not a whole name
            ++seen;
            CHECK_MESSAGE(agent_access(name).classified,
                          file << ": \"" << name << "\" is not classified for agents: add it to the table of "
                               << "tools/editor/src/agent_ui_person.cpp (an agent's, or why it is the person's)");
        }
    }
    // The expression still finds the names. They go down as ImGui panels, which named a widget at each call, are ported.
    CHECK(seen > 500);
}

TEST_CASE("editor.ui.press: refused by the classification, the capabilities and what is under the pointer") {
    Editor_ e;
    bool fired = false;
    e.host.declare = [&](toolui::Ui& ui) {
        if (toolui::button(ui, "fresh", {.name = toolui::literal_text("Fresh")}).clicked) fired = true;
    };
    e.host.panels = {{.name = "brandnew:thing", .rect = {400, 40, 50, 20}},
                     {.name = "menu:draw-on-demand", .rect = {400, 70, 50, 20}},
                     {.name = "insp:row", .rect = {400, 100, 200, 30}},
                     {.name = "trust:inside", .rect = {490, 105, 20, 20}},
                     {.name = "insp:add", .rect = {400, 140, 50, 20}}};
    e.host.next_frame();

    CHECK(has(e.refused("editor.ui.press", {{"id", "brandnew:thing"}}), "nobody has classified"));
    CHECK(has(e.refused("editor.ui.press", {{"id", "editor/fresh"}}), "needs_person"));
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:row"}}), "at its middle is 'trust:inside'"));
    e.host.otherUnder = "a widget that records no name";
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "would take the press"));
    e.host.otherUnder.clear();
    CHECK(e.host.downs == 0);
    CHECK_FALSE(fired);
    {
        CommandCapabilityScope role(CapabilitySet::all().without(Capability::WriteAnywhere));
        CHECK(has(e.refused("editor.ui.press", {{"id", "menu:draw-on-demand"}}), "writeAnywhere"));
    }
    CHECK(e.host.downs == 0);
    e.ok("editor.ui.press", {{"id", "menu:draw-on-demand"}});

    // What the press sets going runs under the caller's set, at once and in the panels' next build.
    std::optional<CapabilitySet> at, building;
    e.host.onPointer = [&](AgentPointer type) {
        if (type != AgentPointer::Down) return;
        at = caller_capabilities();
        building = e.agent.acting_capabilities();
    };
    {
        CommandCapabilityScope role(CapabilitySet::all().without(Capability::Publish));
        e.ok("editor.ui.press", {{"id", "insp:add"}});
    }
    REQUIRE(at);
    REQUIRE(building);
    CHECK_FALSE(at->has(Capability::Publish));
    CHECK_FALSE(building->has(Capability::Publish));
    CHECK_FALSE(e.agent.acting_capabilities());
    CHECK(caller_capabilities().has(Capability::Publish));
}

TEST_CASE("editor.ui: another chat's folder lock holds the clicks back") {
    Editor_ e;
    bool on = false;
    e.host.declare = [&](toolui::Ui& ui) {
        on = toolui::checkbox(
                 ui, "grid",
                 {.name = toolui::literal_text("Grid"), .value = on ? toolui::CheckState::On : toolui::CheckState::Off})
                 .checked;
    };
    e.host.panels = {{.name = "insp:add", .rect = {400, 40, 50, 20}},
                     {.name = "insp:name", .rect = {400, 70, 100, 20}, .item = 3, .field = true}};
    e.host.next_frame();
    e.host.lockHolder = e.host.run;  // the caller's own do not count
    e.ok("editor.ui.press", {{"id", "insp:add"}});

    e.host.lockHolder = "chat-b";
    e.host.lockedFolder = "scenes";
    const int downs = e.host.downs;
    for (const std::string& why : {e.refused("editor.ui.press", {{"id", "insp:add"}}),
                                   e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", "a"}}),
                                   e.refused("editor.ui.set", {{"id", "editor/grid"}, {"value", true}})}) {
        CHECK(has(why, "folder_locked"));
        CHECK(has(why, "chat-b"));
        CHECK(has(why, "scenes/"));
        CHECK(has(why, "command"));
    }
    CHECK(e.host.downs == downs);
    CHECK_FALSE(on);

    // Taken while the pointer was on its way: the press is not made.
    e.host.lockHolder.clear();
    e.host.onPointer = [&](AgentPointer type) {
        if (type == AgentPointer::Move) e.host.lockHolder = "chat-b";
    };
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "folder_locked"));
    CHECK(e.host.downs == downs);
}

TEST_CASE("editor.ui: a call given up feeds nothing more") {
    Editor_ e;
    e.host.panels = {{.name = "insp:name", .rect = {400, 70, 100, 20}, .item = 3, .field = true, .text = "was"}};
    e.host.next_frame();
    bool gone = false;
    std::optional<CommandResult> first, second, waiting;
    auto send = [&](std::optional<CommandResult>& answer, const char* name, const Json& args) {
        e.agent.accept(true);
        e.commands.call(name, args);
        e.agent.accept(false);
        e.agent.launch([&answer](CommandResult r) { answer = std::move(r); }, 0.0, [&gone] { return gone; });
    };
    send(first, "editor.ui.type", {{"id", "insp:name"}, {"text", " more"}});
    send(second, "editor.ui.press", {{"id", "insp:name"}});
    send(waiting, "editor.ui.wait", {{"dialog", true}});
    e.host.onPointer = [&](AgentPointer type) {
        if (type == AgentPointer::Down) gone = true;
    };
    for (int i = 0; i < 10; ++i) {
        e.host.next_frame();
        e.agent.step(0.1 * i);
    }
    e.agent.reap();
    REQUIRE(first);
    REQUIRE(second);
    REQUIRE(waiting);
    CHECK(first->error.value("code", "") == "cancelled");
    CHECK(second->error.value("code", "") == "cancelled");
    CHECK(waiting->error.value("code", "") == "cancelled");
    CHECK(e.host.downs == 1);
    CHECK(e.host.ups == 0);  // the press is cancelled: letting the button go over the widget would have clicked it
    CHECK(e.host.cancels == 1);
    CHECK(e.host.pressed.empty());
    CHECK(e.host.panels[0].text == "was");
    CHECK_FALSE(e.agent.listening());
}

TEST_CASE("editor.ui.press: stopped between Down and Up, nothing is pressed") {
    Editor_ e;
    int clicks = 0;
    e.host.declare = [&](toolui::Ui& ui) {
        if (toolui::button(ui, "save", {.name = toolui::literal_text("Save")}).clicked) ++clicks;
    };
    e.host.aliases["toolbar:save"] = "editor/save";
    e.host.panels = {{.name = "insp:add", .rect = {400, 40, 50, 20}}};
    for (const char* id : {"toolbar:save", "insp:add"}) {
        CAPTURE(id);
        e.host.next_frame();
        bool gone = false;
        std::optional<CommandResult> answer;
        std::vector<bool> held;  // the caller's set, at each thing the window is fed
        e.host.onPointer = [&](AgentPointer type) {
            if (type == AgentPointer::Down) gone = true;
            if (type != AgentPointer::Move) held.push_back(e.agent.acting_capabilities().has_value());
        };
        const int downs = e.host.downs, cancels = e.host.cancels;
        e.agent.accept(true);
        e.commands.call("editor.ui.press", {{"id", id}});
        e.agent.accept(false);
        e.agent.launch([&](CommandResult r) { answer = std::move(r); }, 0.0, [&] { return gone; });
        for (int i = 0; i < 10 && !gone; ++i) {
            e.host.next_frame();
            e.agent.step(0.1 * i);
        }
        REQUIRE(gone);
        e.agent.reap();
        REQUIRE(answer);
        CHECK(answer->error.value("code", "") == "cancelled");
        CHECK(e.host.cancels == cancels + 1);
        CHECK(e.host.downs == downs + 1);
        CHECK(e.agent.acting_capabilities());  // until the window has taken the cancel in
        for (int i = 0; i < 3; ++i) {
            e.host.next_frame();
            e.agent.step(1.0 + 0.1 * i);
        }
        CHECK_FALSE(e.agent.acting_capabilities());
        CHECK_FALSE(e.agent.listening());
        CHECK(e.host.ups == 0);
        CHECK(clicks == 0);
        CHECK(e.host.pressed.empty());
        CHECK(held == std::vector<bool>{true, true});
        e.host.onPointer = {};
    }
}

TEST_CASE("editor.ui.press: the folder, the class and what is under the pointer are judged again before the release") {
    Editor_ e;
    e.host.panels = {{.name = "insp:add", .rect = {400, 40, 50, 20}}};
    auto on_down = [&](std::function<void()> what) {
        e.host.next_frame();
        e.host.onPointer = [&, what](AgentPointer type) {
            if (type == AgentPointer::Down) what();
        };
    };
    on_down([&] {
        e.host.lockHolder = "chat-b";
        e.host.lockedFolder = "scenes";
    });
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "folder_locked"));
    e.host.lockHolder.clear();
    on_down([&] { e.host.panels[0].replaces = true; });  // somebody ticked "replace" meanwhile
    const std::string why = e.refused("editor.ui.press", {{"id", "insp:add"}});
    CHECK(has(why, "needs_person"));
    CHECK(has(why, "writes over a file"));
    e.host.panels[0].replaces = false;
    on_down([&] { e.host.otherUnder = "a widget that records no name"; });
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "records no name"));
    CHECK(e.host.ups == 0);
    CHECK(e.host.cancels == 3);
    CHECK(e.host.pressed.empty());

    // And from the first look: a widget that would write over a file is the person's, and the list says so.
    e.host.otherUnder.clear();
    e.host.onPointer = {};
    e.host.panels[0].replaces = true;
    e.host.next_frame();
    CHECK(has(e.refused("editor.ui.press", {{"id", "insp:add"}}), "writes over a file"));
    CHECK(item_of(e.ok("editor.ui.list", Json::object()), "insp:add").contains("needsPerson"));
    CHECK(e.host.downs == 3);
}

TEST_CASE("editor.ui.type: stops when the field is left behind") {
    Editor_ e;
    e.host.panels = {{.name = "insp:name", .rect = {400, 70, 100, 20}, .item = 3, .field = true, .text = "was"}};
    e.host.next_frame();
    e.host.onKey = [&] { e.host.keyboard = 0; };  // the field lets go at the first key
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", "abc"}, {"clear", true}}),
              "lost the keyboard after 0 of 3"));
    CHECK(e.host.panels[0].text == "was");
    int keys = 0;
    e.host.onKey = [&] {
        if (++keys == 2) e.host.dialogName = "Sure?";
    };
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:name"}, {"text", "abc"}, {"clear", true}}),
              "a dialog opened or closed after it was emptied and 0 of 3"));
}

TEST_CASE("editor.ui.screenshot: the file it writes") {
    Editor_ e;
    const std::filesystem::path dir =
        std::filesystem::temp_directory_path() / ("fa_agent_ui_" + std::to_string(std::random_device{}()));
    std::filesystem::create_directories(dir / "locked");
    const std::filesystem::path before = fs::project_root();
    fs::set_project_root(dir);
    REQUIRE(fs::write_text("notes.png", "not a picture"));
    CHECK_FALSE(e.commands.info("editor.ui.screenshot")->readOnly);
    CHECK(has(e.refused("editor.ui.screenshot", {{"path", "shot.jpg"}}), "end in .png"));
    CHECK(has(e.refused("editor.ui.screenshot", {{"path", "../shot.png"}}), "path_outside_root"));
    CHECK(has(e.refused("editor.ui.screenshot", {{"path", "notes.png"}}), "not a PNG"));
    e.host.lockHolder = "chat-b";
    e.host.lockedFolder = "locked";
    CHECK(has(e.refused("editor.ui.screenshot", {{"path", "locked/shot.png"}}), "folder_locked"));
    CHECK_FALSE(std::filesystem::exists(dir / "locked/shot.png"));
    e.ok("editor.ui.screenshot", {{"path", "shot.png"}});
    e.ok("editor.ui.screenshot", {{"path", "shot.png"}});  // a picture is written over
    CHECK(std::filesystem::exists(dir / "shot.png"));
    {
        CommandCapabilityScope reader(CapabilitySet{Capability::Read});
        CHECK_FALSE(e.call("editor.ui.screenshot", {{"path", "other.png"}}).ok);
        CHECK(e.call("editor.ui.screenshot", Json::object()).ok);
    }
    fs::set_project_root(before);
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}
