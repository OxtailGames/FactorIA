#include <optional>
#include <string>
#include <vector>

#include "fa/toolui/registry.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"
#include "widgets_test_support.h"

using namespace fa;
using namespace fa::toolui;
using namespace toolui_test;

namespace {

// A window with a button that opens things, and the dialogs over it.
struct DialogStage {
    Dialogs dialogs;
    std::vector<std::string> said;
    int behind = 0;  // presses of the button under the dialogs
    Stage stage{[this](Ui& ui) {
        ButtonProps open;
        open.name = literal_text("Open");
        if (button(ui, "open", open).clicked) ++behind;
        dialogs.declare(ui);
    }};

    void show() {
        stage.ui.invalidate();
        stage.frame();
        stage.frame();
    }
    std::string log() const {
        std::string out;
        for (const std::string& s : said) out += s + "\n";
        return out;
    }
    float left(const std::string& id) { return stage.at(id).rect.x; }
};

}  // namespace

TEST_CASE("dialog: a question by keyboard, with the focus kept in and given back") {
    DialogStage t;
    t.stage.frame();
    t.stage.focus("open");
    t.dialogs.confirm("leave", literal_text("Leave?"), literal_text("The changes are lost."), literal_text("Leave"),
                      [&](bool yes) { t.said.push_back(yes ? "yes" : "no"); });
    t.show();
    REQUIRE(t.stage.has("dialogs/leave"));
    CHECK(t.stage.at("dialogs/leave").role == Role::Dialog);
    CHECK(t.stage.at("dialogs/leave").name == "Leave?");
    CHECK(t.stage.ui.focus() == "test/dialogs/leave/buttons/ok");
    for (int i = 0; i < 4; ++i) {
        t.stage.press(UiKey::Tab);
        CHECK(t.stage.ui.focus().starts_with("test/dialogs/leave/"));
    }
    CHECK_FALSE(registry_press(t.stage.ui, "test/open"));  // behind the dialog
    const Result<InputResult> blocked = registry_press(t.stage.ui, "test/open");
    CHECK(blocked.error().message.find("the dialog 'test/dialogs/leave' is open") != std::string::npos);
    const Json waiting = registry_dialog(t.stage.ui);
    CHECK(waiting["id"] == "test/dialogs/leave");
    CHECK(waiting["name"] == "Leave?");
    REQUIRE(waiting["buttons"].size() == 2);

    t.stage.press(UiKey::Escape);
    t.show();
    CHECK(t.log() == "no\n");
    CHECK_FALSE(t.stage.has("dialogs/leave"));
    CHECK(t.stage.ui.focus() == "test/open");
    CHECK(registry_dialog(t.stage.ui).is_null());

    t.dialogs.confirm("leave", literal_text("Leave?"), {}, literal_text("Leave"),
                      [&](bool yes) { t.said.push_back(yes ? "yes" : "no"); });
    t.show();
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.log() == "no\nyes\n");
    CHECK(t.behind == 0);
}

TEST_CASE("dialog: the order of the buttons is the platform's") {
    for (const bool mac : {true, false}) {
        DialogStage t;
        InputSettings settings = t.stage.ui.input_settings();
        settings.mac = mac;
        t.stage.ui.set_input_settings(settings);
        Dialogs::Request r;
        r.id = "save";
        r.props.title = literal_text("Save?");
        r.props.buttons = {{"ok", literal_text("Save"), true},
                           {"cancel", literal_text("Cancel"), false, true},
                           {"discard", literal_text("Do not save"), false, false, true}};
        t.dialogs.push(std::move(r));
        t.show();
        const float ok = t.left("dialogs/save/buttons/ok");
        const float cancel = t.left("dialogs/save/buttons/cancel");
        const float discard = t.left("dialogs/save/buttons/discard");
        INFO("mac " << mac << ": " << ok << " " << cancel << " " << discard);
        if (mac) {
            CHECK(discard < cancel);
            CHECK(cancel < ok);
        } else {
            CHECK(ok < discard);
            CHECK(discard < cancel);
        }
    }
}

TEST_CASE("dialog: Enter does not destroy, and the keyboard starts on the way out") {
    DialogStage t;
    t.dialogs.confirm(
        "delete", literal_text("Delete the level?"), {}, literal_text("Delete"),
        [&](bool yes) { t.said.push_back(yes ? "yes" : "no"); }, true);
    t.show();
    CHECK(t.stage.ui.focus() == "test/dialogs/delete/buttons/cancel");
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.log() == "no\n");
}

TEST_CASE("dialog: a prompt takes the text with Enter, and nothing with Escape") {
    DialogStage t;
    const auto ask = [&] {
        t.dialogs.prompt("name", literal_text("Rename"), literal_text("Name"), "hero",
                         [&](std::optional<std::string> name) { t.said.push_back(name ? *name : "(none)"); });
        t.show();
    };
    ask();
    CHECK(t.stage.ui.focus() == "test/dialogs/name/body/content/value");
    t.stage.press(UiKey::End);
    t.stage.type("es");
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.log() == "heroes\n");
    ask();
    t.stage.type("x");
    t.stage.press(UiKey::Escape);  // gives up what was typed
    t.stage.press(UiKey::Escape);  // and then the dialog
    t.show();
    CHECK(t.log() == "heroes\n(none)\n");
}

TEST_CASE("dialog: one at a time, the next after the answer, over it only when it opened it") {
    DialogStage t;
    t.dialogs.message("one", literal_text("One"), {}, [&] {
        t.said.push_back("one");
        t.dialogs.message("then", literal_text("Then"), {}, [&] { t.said.push_back("then"); });
    });
    t.dialogs.message("two", literal_text("Two"), {}, [&] { t.said.push_back("two"); });
    CHECK_FALSE(t.dialogs.push({"two", {}, {}, {}, {}, {}}));  // it is already waiting
    t.show();
    CHECK(t.stage.has("dialogs/one"));
    CHECK_FALSE(t.stage.has("dialogs/two"));
    CHECK(t.dialogs.waiting() == 1);
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.stage.has("dialogs/then"));  // what an answer opens comes before what was waiting
    CHECK_FALSE(t.stage.has("dialogs/two"));
    t.stage.press(UiKey::Enter);
    t.show();
    CHECK(t.stage.has("dialogs/two"));
    t.stage.press(UiKey::Escape);
    t.show();
    CHECK(t.log() == "one\nthen\ntwo\n");
    CHECK_FALSE(t.dialogs.open());

    Dialogs::Request parent;
    parent.id = "parent";
    parent.props.title = literal_text("Settings");
    parent.props.buttons = {{"ok", literal_text("Done"), true, true}};
    parent.body = [&](Ui& ui, DialogResult&) {
        ButtonProps more;
        more.name = literal_text("Reset...");
        if (button(ui, "reset", more).clicked)
            t.dialogs.confirm("reset", literal_text("Reset?"), {}, literal_text("Reset"), [&](bool) {});
    };
    t.dialogs.push(std::move(parent));
    t.show();
    t.stage.click_on("dialogs/parent/body/content/reset");
    t.show();
    REQUIRE(t.stage.has("dialogs/parent"));
    REQUIRE(t.stage.has("dialogs/reset"));
    CHECK(t.stage.ui.focus().starts_with("test/dialogs/reset/"));
    t.stage.press(UiKey::Escape);
    t.show();
    CHECK_FALSE(t.stage.has("dialogs/reset"));
    CHECK(t.stage.ui.focus() == "test/dialogs/parent/body/content/reset");
    t.dialogs.close("parent");  // what it was about is gone
    t.show();
    CHECK_FALSE(t.stage.has("dialogs/parent"));
}

TEST_CASE("dialog: in a small window it stays inside, scrolls, and keeps its buttons") {
    for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
        DialogStage t;
        t.stage.scale = scale;
        t.stage.width = int(260 * scale);
        t.stage.height = int(160 * scale);
        std::string text;
        for (int i = 0; i < 40; ++i) text += "A long explanation that goes on. ";
        t.dialogs.message("long", literal_text("Long"), literal_text(text));
        t.show();
        const Rect panel = t.stage.at("dialogs/long").rect;
        INFO("scale " << scale << ": panel " << describe(panel));
        CHECK(panel.x >= 0.0f);
        CHECK(panel.y >= 0.0f);
        CHECK(panel.x + panel.w <= float(t.stage.width));
        CHECK(panel.y + panel.h <= float(t.stage.height));
        const Rect ok = t.stage.at("dialogs/long/buttons/ok").rect;
        CHECK(ok.y + ok.h <= panel.y + panel.h);
        const Node& body = t.stage.at("dialogs/long/body");
        CHECK(body.contentSize.y > body.rect.h);
        t.show();
        t.stage.focus("dialogs/long/body");
        t.stage.press(UiKey::PageDown);
        t.stage.frame();
        CHECK(t.stage.ui.scroll_offset("test/dialogs/long/body").y > 0.0f);
    }
}

TEST_CASE("dialog: opened from a menu item") {
    Dialogs dialogs;
    bool open = false;
    const std::vector<menus::Item> items{
        menus::action("About", [&] { dialogs.message("about", literal_text("About"), literal_text("A game.")); })};
    Stage stage([&](Ui& ui) {
        ButtonProps file;
        file.name = literal_text("File");
        if (button(ui, "file", file).clicked) open = true;
        if (open) {
            PopupMenuProps menu;
            menu.items = items;
            menu.where.anchor = ui.child_id("file");
            menu.keyboard = true;
            if (popup_menu(ui, "menu", menu).closed) open = false;
        }
        dialogs.declare(ui);
    });
    stage.frame();
    stage.focus("file");
    stage.press(UiKey::Enter);
    stage.frame();
    stage.press(UiKey::Enter);
    stage.frame();
    stage.frame();
    REQUIRE(stage.has("dialogs/about"));
    CHECK_FALSE(stage.has("menu"));
    stage.press(UiKey::Escape);
    stage.frame();
    stage.frame();
    CHECK_FALSE(stage.has("dialogs/about"));
    CHECK(stage.ui.focus() == "test/file");
}
