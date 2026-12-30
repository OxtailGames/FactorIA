#include "scene_input.h"

#include <cmath>
#include <utility>

namespace fa::editor {

using toolui::EventType;

namespace {

// The window's edge is not there to the panels: a pointer sent far away is outside.
bool inside(Vec2 p) { return p.x >= -256000.0f && p.y >= -256000.0f; }

}  // namespace

void SceneInput::push(const toolui::InputEvent& event, float scale) {
    switch (event.type) {
        case EventType::PointerMove:
        case EventType::PointerDown:
        case EventType::PointerUp:
        case EventType::Wheel:
        case EventType::KeyDown:
        case EventType::KeyUp: break;
        case EventType::PointerCancel: abandon(); return;
        case EventType::WindowFocus:
            if (!event.focused) abandon();
            return;
        default: return;
    }
    const float s = scale > 0.0f ? scale : 1.0f;
    Event queued{event, Vec2{event.x / s, event.y / s}, false};
    // macOS: a click with Control held is the secondary one, until that press ends.
    if (mac && event.button == toolui::PointerButton::Primary) {
        if (event.type == EventType::PointerDown) controlClick_ = (event.modifiers & toolui::mods::kCtrl) != 0;
        if (controlClick_ && (event.type == EventType::PointerDown || event.type == EventType::PointerUp))
            queued.in.button = toolui::PointerButton::Secondary;
        if (event.type == EventType::PointerUp) controlClick_ = false;
    }
    queue_.push_back(std::move(queued));
}

void SceneInput::abandon() {
    controlClick_ = false;
    queue_.push_back({toolui::InputEvent{}, Vec2{}, true});
}

void SceneInput::modifiers(std::uint8_t mods) {
    ctrl = (mods & (mac ? toolui::mods::kSuper : toolui::mods::kCtrl)) != 0;
    super = (mods & (mac ? toolui::mods::kCtrl : toolui::mods::kSuper)) != 0;
    shift = (mods & toolui::mods::kShift) != 0;
    alt = (mods & toolui::mods::kAlt) != 0;
}

void SceneInput::next(float seconds) {
    const Vec2 from = mouse;
    dt = seconds;
    wheel = wheelH = 0.0f;
    clicked = {};
    released = {};
    went_.reset();
    again_.reset();
    abandoned = false;
    unsigned buttons = 0;  // those that changed in this frame
    std::bitset<std::size_t(toolui::UiKey::Count)> changed;
    bool moved = false, wheeled = false;
    while (!queue_.empty()) {
        const Event& e = queue_.front();
        if (e.giveUp) {
            // After what was done before it, and alone: a press of this frame is seen, then given up.
            if (buttons || changed.any()) break;
            down = {};
            keys_.reset();
            ctrl = shift = alt = super = false;
            abandoned = true;
            queue_.pop_front();
            break;
        }
        const toolui::InputEvent& in = e.in;
        const bool elsewhere = e.at.x != mouse.x || e.at.y != mouse.y;
        const bool rest = buttons || wheeled || changed.any();  // what a move of the pointer must not overtake
        if (in.type == EventType::PointerMove) {
            if (elsewhere && rest) break;
            mouse = e.at;
            modifiers(in.modifiers);
            moved = moved || elsewhere;
        } else if (in.type == EventType::PointerDown || in.type == EventType::PointerUp) {
            const auto b = std::size_t(in.button);
            if ((elsewhere && rest) || (buttons & (1u << b)) || wheeled) break;
            mouse = e.at;
            const bool press = in.type == EventType::PointerDown;
            modifiers(in.modifiers);
            if (down[b] != press) {
                (press ? clicked : released)[b] = true;
                if (press) pressedAt[b] = mouse;
                down[b] = press;
                buttons |= 1u << b;
            }
        } else if (in.type == EventType::Wheel) {
            if (moved || buttons) break;
            // The event says how far the view moves (down, right); the tools count the wheel's own way.
            wheel -= in.dy;
            wheelH -= in.dx;
            wheeled = true;
            modifiers(in.modifiers);
        } else if (in.key == toolui::UiKey::None) {
            // A modifier alone, which is no key of the toolkit's. The keys before it are read with those of their press.
            if (buttons || changed.any()) break;
            modifiers(in.modifiers);
        } else {
            const auto k = std::size_t(in.key);
            const bool press = in.type == EventType::KeyDown;
            if (press && in.repeat && keys_[k]) {
                modifiers(in.modifiers);
                again_[k] = true;
            } else {
                if (keys_[k] != press && (changed[k] || buttons)) break;
                modifiers(in.modifiers);
                if (keys_[k] != press) {
                    keys_[k] = press;
                    changed[k] = true;
                    if (press) went_[k] = true;
                }
            }
        }
        queue_.pop_front();
    }
    delta = inside(from) && inside(mouse) ? Vec2{mouse.x - from.x, mouse.y - from.y} : Vec2{};
}

}  // namespace fa::editor
