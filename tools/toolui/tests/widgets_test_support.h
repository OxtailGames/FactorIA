// What the tests of the widgets share: a window that declares the same thing at every build, and the ways to act on it.
#pragma once

#include <functional>
#include <string>
#include <utility>

#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "input_test_support.h"

namespace toolui_test {

struct Stage : Window {
    fa::MemoryClipboard clipboard;
    std::function<void(fa::toolui::Ui&)> declare;

    explicit Stage(std::function<void(fa::toolui::Ui&)> what) : declare(std::move(what)) {
        ui.set_clipboard(&clipboard);
        frame();
    }

    // A build: the widgets read what was fed since the last one.
    void frame() { build(declare); }

    void click_on(const std::string& id) {
        click(*this, id);
        frame();
    }
    void press(fa::toolui::UiKey k, std::uint8_t modifiers = 0) {
        key(*this, k, modifiers);
        frame();
    }
    void type(const std::string& text) {
        ui.feed(fa::toolui::InputEvent::typed(text));
        frame();
    }
    // The keyboard goes to "test/<id>".
    void focus(const std::string& id) {
        ui.set_focus("test/" + id);
        frame();
    }
    // A press at `from`, a move and a release at `to`, in pixels, with a build between them as a host does.
    void drag(fa::Vec2 from, fa::Vec2 to) {
        ui.feed(fa::toolui::InputEvent::move(from.x, from.y));
        ui.feed(fa::toolui::InputEvent::down(from.x, from.y));
        frame();
        ui.feed(fa::toolui::InputEvent::move(to.x, to.y));
        frame();
        ui.feed(fa::toolui::InputEvent::up(to.x, to.y));
        frame();
    }
    std::uint8_t mod() const { return ui.input_settings().mac ? fa::toolui::mods::kSuper : fa::toolui::mods::kCtrl; }
    bool has(const std::string& id) { return ui.find("test/" + id) != nullptr; }
};

// "phase value" of each step of the edits made since the last call, one per line.
inline std::string edits(fa::toolui::Ui& ui) {
    std::string out;
    for (const fa::toolui::Edit& edit : ui.take_edits())
        out += std::string(fa::toolui::edit_phase_name(edit.phase)) + " " + edit.value.dump() + "\n";
    return out;
}

// What a person is told on pointing at the middle of "test/<id>": the node the pointer finds and its tooltip.
inline std::string told(Stage& s, const std::string& id) {
    const fa::Vec2 at = middle(s, id);
    s.ui.feed(fa::toolui::InputEvent::move(at.x, at.y));
    s.frame();
    const fa::toolui::Node* hot = s.ui.find(s.ui.hot());
    if (!hot) return "";
    return s.ui.hot() + ": " + s.ui.tooltip_of(fa::toolui::NodeIndex(hot - &s.ui.node(0)));
}

// A widget declared in code and the same one from data make the same nodes.
inline void check_same_as_data(const std::function<void(fa::toolui::Ui&)>& code, const char* data) {
    Window a;
    a.build(code);
    Window b;
    b.build([&](fa::toolui::Ui& ui) { fa::toolui::build_from_data(ui, fa::Json::parse(data)); });
    CHECK_MESSAGE(a.ui.errors().empty(), a.first_error());
    CHECK_MESSAGE(b.ui.errors().empty(), b.first_error());
    CHECK(fa::toolui::registry_json(a.ui) == fa::toolui::registry_json(b.ui));
}

}  // namespace toolui_test
