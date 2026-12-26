// editor.ui.* without a window (fa/editor/agent_ui.h): a host made of a toolkit tree and of panels' widgets written
// by hand stands in for the editor.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <memory>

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
    int secondaryPresses = 0, prepared = 0;
    Vec2 at{};

    void next_frame() {
        ++frames;
        ui.begin({800, 600, 1.0f}, theme);
        declare(ui);
        ui.end();
        widgets.clear();
        for (const Legacy& l : panels) {
            const bool shown = l.shown || (scrollingWorks && scrollTo == l.name);
            widgets[l.name] = PanelWidget{l.panel, l.rect, l.item, 1, l.enabled, shown, frames};
        }
    }

    toolui::Ui* window_ui() override { return &ui; }
    std::uint64_t frame() const override { return frames; }
    const std::map<std::string, PanelWidget>& panel_widgets() const override { return widgets; }
    const std::map<std::string, std::string>& node_aliases() const override { return aliases; }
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
    bool has_keyboard(const PanelWidget& w) const override { return keyboard != 0 && keyboard == w.item; }

    std::optional<std::string> keyboard_text(const PanelWidget& w) const override {
        for (const Legacy& l : panels)
            if (l.item == w.item && has_keyboard(w)) return l.text;
        return std::nullopt;
    }

    void pointer(AgentPointer type, Vec2 to, bool secondary) override {
        at = to;
        const auto button = secondary ? toolui::PointerButton::Secondary : toolui::PointerButton::Primary;
        if (type == AgentPointer::Move) {
            ui.feed(toolui::InputEvent::move(to.x, to.y));
        } else if (type == AgentPointer::Down) {
            ui.feed(toolui::InputEvent::down(to.x, to.y, 0.0, button));
        } else {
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

TEST_CASE("editor.ui: every name that needs a person is a widget of the editor") {
    std::string sources;
    for (const auto& entry :
         std::filesystem::directory_iterator(std::filesystem::path(FA_REPO_ROOT) / "tools/editor/src")) {
        if (entry.path().extension() != ".cpp" || entry.path().filename() == "agent_ui_person.cpp") continue;
        const std::u8string path = entry.path().generic_u8string();
        const Result<std::string> text = fs::read_text(std::string(path.begin(), path.end()));
        REQUIRE(text);
        sources += text.value();
    }
    for (const std::string& pattern : agent_needs_person_patterns()) {
        // A name the code builds from parts ("aiset:" + what) is there as its stem.
        std::string stem = pattern.ends_with('*') ? pattern.substr(0, pattern.size() - 1) : pattern;
        const bool whole = sources.find('"' + stem + '"') != std::string::npos;
        const bool part = sources.find('"' + stem) != std::string::npos;
        CHECK_MESSAGE((pattern.ends_with('*') ? part : whole), "no widget is named " << pattern);
    }
    CHECK(agent_needs_person("trust:record"));
    CHECK(agent_needs_person("ai:roles:save"));
    CHECK_FALSE(agent_needs_person("ai:roles:close"));
    CHECK_FALSE(agent_needs_person("aiset:project:replace-cancel"));
    CHECK_FALSE(agent_needs_person("insp:add"));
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

    e.ok("editor.ui.type", {{"id", "insp:name"}, {"text", " more"}});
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
    CHECK(has(e.refused("editor.ui.type", {{"id", "insp:button"}, {"text", "a"}}), "did not take the keyboard"));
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
