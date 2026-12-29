#include "frame_router.h"

#include "fa/toolui/drag.h"

namespace fa::editor {

using toolui::EventType;
using toolui::InputEvent;
using toolui::InputResult;

namespace {

// What of the toolkit's lies under the pointer: nothing (the window itself), a panel's rectangle, its own content, or
// something it draws above everything (a menu, a popup, a dialog).
enum class Under { Nothing, Panel, Content, Overlay };

Under under(const toolui::Ui& ui, float x, float y) {
    const toolui::NodeIndex hit = ui.target_at(x, y);
    if (hit == toolui::kNoNode || hit == 0) return Under::Nothing;
    const toolui::Node& node = ui.node(hit);
    if (node.layer > 0) return Under::Overlay;
    return node.input.foreign ? Under::Panel : Under::Content;
}

}  // namespace

Routed FrameRouter::route(toolui::Ui& ui, const InputEvent& event, const PanelSide& panels) {
    Routed out = to_side(ui, event, panels);
    const toolui::DragData* drag = ui.drag_data();
    const bool known = drag && toolui::panel_payload(*drag).has_value();
    if (!carrying_) {
        carrying_ = out.pressPanels = known && event.type == EventType::PointerMove;
    } else if (event.type == EventType::PointerUp && event.button == toolui::PointerButton::Primary) {
        carrying_ = false;  // ImGui gets the release, and its target under the pointer the file
        out.toPanels = true;
        out.leavePanels = false;
        return out;
    } else if (!known) {
        carrying_ = false;  // given up: Escape, the window lost the keyboard
        out.releasePanels = true;
    }
    if (carrying_ && event.type == EventType::PointerMove) {
        out.toPanels = true;
        out.leavePanels = false;
    }
    return out;
}

Routed FrameRouter::to_side(toolui::Ui& ui, const InputEvent& event, const PanelSide& panels) {
    Routed out;
    const unsigned bit = 1u << unsigned(event.button);
    switch (event.type) {
        case EventType::PointerMove: {
            if (held_) {
                out.toPanels = true;
                return out;
            }
            const Under at = under(ui, event.x, event.y);
            if (!ui.pointer_down() && (panels.popupOpen || panels.over) && at != Under::Overlay) {
                (void)ui.feed(InputEvent::leave(event.time));
                out.toPanels = true;
                return out;
            }
            const InputResult r = ui.feed(event);
            out.toPanels = r.host || !r.used;
            out.leavePanels = !out.toPanels;
            return out;
        }
        case EventType::PointerDown: {
            if (held_) {
                held_ |= bit;
                out.toPanels = true;
                return out;
            }
            const Under at = under(ui, event.x, event.y);
            if ((panels.popupOpen || panels.over) && at != Under::Overlay && !ui.pointer_down()) {
                // ImGui's popup closes and nothing under it is pressed; a menu of the toolkit's closes too.
                if (!ui.closed_by_press(toolui::kNoNode).empty()) (void)ui.feed(event);
                // The keyboard goes with the press: a list of the toolkit's must not keep taking Delete from there.
                ui.set_focus({});
                held_ |= bit;
                out.toPanels = true;
                return out;
            }
            const InputResult r = ui.feed(event);
            out.toPanels = r.host || !r.used;
            if (out.toPanels && !r.host) held_ |= bit;
            out.dropPanelFocus = !out.toPanels && panels.textActive;
            return out;
        }
        case EventType::PointerUp: {
            const bool mine = (held_ & bit) != 0;
            held_ &= ~bit;
            if (mine) {
                out.toPanels = true;
                return out;
            }
            const InputResult r = ui.feed(event);
            out.toPanels = r.host || !r.used;
            return out;
        }
        case EventType::Wheel:
        case EventType::Pinch: {
            if (panels.popupOpen || (panels.over && under(ui, event.x, event.y) != Under::Overlay)) {
                out.toPanels = true;
                return out;
            }
            const InputResult r = ui.feed(event);
            out.toPanels = r.host || !r.used;
            return out;
        }
        case EventType::KeyDown:
        case EventType::Text:
        case EventType::Composition:
        case EventType::CompositionCommit: {
            const std::size_t key = std::size_t(event.key);
            if (event.type == EventType::KeyDown && event.repeat) {
                // A held key stays on the side its press went to, whatever has the keyboard now.
                if (taken_[key])
                    (void)ui.feed(event);
                else
                    out.toPanels = true;
                return out;
            }
            // The character of a Space the toolkit took is the toolkit's too.
            if (event.type == EventType::Text && taken_[std::size_t(toolui::UiKey::Space)] && event.text == " ")
                return out;
            // F6 is the editor's Play and Pause wherever the keyboard is. The dock would take it to go to the next
            // group; Shift+F6 still goes round them all. Behind a dialog nothing takes it: the game stays as it is.
            const bool playPause = event.type == EventType::KeyDown && event.key == toolui::UiKey::F6 &&
                                   event.modifiers == 0 && ui.blocking_modal(0) == toolui::kNoNode;
            // What a tool of the viewport takes is not the toolkit's as well, unless a text is being typed there.
            const bool tool = event.type == EventType::KeyDown && !ui.text_input().wanted &&
                              ((panels.toolDelete && event.key == toolui::UiKey::Delete) ||
                               (panels.toolBackspace && event.key == toolui::UiKey::Backspace));
            if (panels.popupOpen || panels.textActive || playPause || tool) {
                out.toPanels = true;
            } else {
                const InputResult r = ui.feed(event);
                out.toPanels = r.host || !r.used;
            }
            if (event.type == EventType::KeyDown) taken_[key] = !out.toPanels;
            return out;
        }
        case EventType::KeyUp: {
            // The release goes where the press went: never half a key to either side.
            const std::size_t key = std::size_t(event.key);
            (void)ui.feed(event);
            out.toPanels = !taken_[key];
            taken_[key] = false;
            return out;
        }
        case EventType::PointerCancel:
        case EventType::PointerLeave:
            // A release that never comes must not leave the router holding.
            if (event.type == EventType::PointerCancel) held_ = 0;
            [[fallthrough]];
        case EventType::WindowFocus:
        case EventType::SetValue:
            if (event.type == EventType::WindowFocus && !event.focused) {
                held_ = 0;
                taken_.reset();  // the releases will not arrive
            }
            (void)ui.feed(event);
            out.toPanels = true;
            return out;
    }
    return out;
}

}  // namespace fa::editor
