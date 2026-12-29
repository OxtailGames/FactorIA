#pragma once

// What the tools of the scene read of the pointer and the keyboard: the toolkit's events that reach the panels' side of
// the window, a frame's worth at a time (docs/design/TOOLUI.md, "What is drawn over the scene"). No ImGui and no window
// here: a test feeds it events of its own.

#include <array>
#include <bitset>
#include <deque>

#include "fa/toolui/input.h"

namespace fa::editor {

class SceneInput {
public:
    // ---- In: what happened since the last frame ----
    // `scale`: framebuffer pixels per logical point. An event of a kind the tools do not read is left out.
    void push(const toolui::InputEvent& event, float scale);
    // The presses held are over and no release says so: what is being dragged is given up (the window lost the keyboard,
    // a dialog opened, Play started, the system took the pointer). It takes its turn after what is queued.
    void abandon();

    // ---- One frame ----
    // Takes the events of the next frame, in order: it stops before a second change of one button or key, and before the
    // pointer moves away from where a button changed, so that a press and release within one frame are both seen.
    void next(float seconds);
    bool pending() const { return !queue_.empty(); }  // another frame is needed for the rest

    // ---- Out: the frame ----
    Vec2 mouse{-1.0e7f, -1.0e7f};  // logical points of the window
    Vec2 delta;                    // how far it went this frame; 0 while it was outside the window
    float wheel = 0.0f;            // notches this frame, positive away from the user
    float wheelH = 0.0f;           // positive toward the left
    float dt = 0.0f;
    // By toolui::PointerButton: left, right, middle.
    std::array<bool, 3> down{}, clicked{}, released{};
    std::array<Vec2, 3> pressedAt{};  // where each button last went down
    bool ctrl = false;                // the platform's own modifier: Cmd on macOS, Ctrl elsewhere
    bool shift = false;
    bool alt = false;
    bool super = false;  // the other one
    bool abandoned = false;

    bool left_down() const { return down[0]; }
    bool left_clicked() const { return clicked[0]; }
    // The key went down this frame; with `repeat`, also when held long enough to repeat.
    bool pressed(toolui::UiKey key, bool repeat = false) const {
        const auto i = std::size_t(key);
        return went_[i] || (repeat && again_[i]);
    }
    bool key_down(toolui::UiKey key) const { return keys_[std::size_t(key)]; }
    // A button, a key or a modifier is down.
    bool any_held() const { return down[0] || down[1] || down[2] || keys_.any() || ctrl || shift || alt || super; }
    // A drag under way is to be given up: Escape, or abandon().
    bool cancelled() const { return abandoned || pressed(toolui::UiKey::Escape); }

    // macOS: Cmd is `ctrl` (the default on macOS; a test says the other way).
#if defined(__APPLE__)
    bool mac = true;
#else
    bool mac = false;
#endif

private:
    struct Event {
        toolui::InputEvent in;
        Vec2 at;
        bool giveUp = false;
    };
    void modifiers(std::uint8_t mods);

    std::deque<Event> queue_;
    bool controlClick_ = false;  // macOS: the press under way of the primary button counts as the secondary one
    std::bitset<std::size_t(toolui::UiKey::Count)> keys_, went_, again_;
};

}  // namespace fa::editor
