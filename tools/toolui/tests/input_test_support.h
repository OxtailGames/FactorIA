// Buttons, fields and the events a test feeds to a window.
#pragma once

#include <string>

#include "toolui_test_support.h"

namespace toolui_test {

inline fa::toolui::NodeDesc button(float width = 100, float height = 20) {
    fa::toolui::NodeDesc desc = box(width, height);
    desc.kind = "button";
    desc.role = fa::toolui::Role::Button;
    desc.name = fa::toolui::literal_text("Button");
    desc.input.click = desc.input.focus = true;
    return desc;
}

inline fa::toolui::NodeDesc field(float width = 100, float height = 20) {
    fa::toolui::NodeDesc desc = box(width, height);
    desc.kind = "field";
    desc.role = fa::toolui::Role::TextField;
    desc.name = fa::toolui::literal_text("Field");
    desc.value = "";
    desc.input.focus = desc.input.text = desc.input.drag = desc.input.set = true;
    return desc;
}

inline fa::Vec2 middle(Window& w, const std::string& id) {
    const fa::Rect r = w.at(id).rect;
    return {r.x + r.w * 0.5f, r.y + r.h * 0.5f};
}

// A press and a release in the middle of a node, through the same path as the host's events.
inline fa::toolui::InputResult click(Window& w, const std::string& id, double time = 0.0) {
    const fa::Vec2 at = middle(w, id);
    w.ui.feed(fa::toolui::InputEvent::move(at.x, at.y, time));
    w.ui.feed(fa::toolui::InputEvent::down(at.x, at.y, time));
    return w.ui.feed(fa::toolui::InputEvent::up(at.x, at.y, time));
}

inline fa::toolui::InputResult key(Window& w, fa::toolui::UiKey k, std::uint8_t modifiers = 0) {
    return w.ui.feed(fa::toolui::InputEvent::key_down(k, modifiers));
}

}  // namespace toolui_test
