#include "frame_router.h"

namespace fa::editor {

using toolui::EventType;
using toolui::InputEvent;
using toolui::InputResult;

Routed FrameRouter::route(toolui::Ui& ui, const InputEvent& event, const SceneKeys& keys) {
    Routed out;
    switch (event.type) {
        case EventType::PointerMove:
        case EventType::PointerDown:
        case EventType::PointerUp:
        case EventType::Wheel:
        case EventType::Pinch: {
            const InputResult r = ui.feed(event);
            out.toScene = r.host || !r.used;
            out.leaveScene = event.type == EventType::PointerMove && !out.toScene;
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
                    out.toScene = true;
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
                              ((keys.toolDelete && event.key == toolui::UiKey::Delete) ||
                               (keys.toolBackspace && event.key == toolui::UiKey::Backspace));
            if (playPause || tool) {
                out.toScene = true;
            } else {
                const InputResult r = ui.feed(event);
                out.toScene = r.host || !r.used;
            }
            if (event.type == EventType::KeyDown) taken_[key] = !out.toScene;
            return out;
        }
        case EventType::KeyUp: {
            // The release goes where the press went: never half a key to either side.
            const std::size_t key = std::size_t(event.key);
            (void)ui.feed(event);
            out.toScene = !taken_[key];
            taken_[key] = false;
            return out;
        }
        case EventType::WindowFocus:
        case EventType::PointerCancel:
        case EventType::PointerLeave:
        case EventType::SetValue:
            if (event.type == EventType::WindowFocus && !event.focused) taken_.reset();  // the releases will not arrive
            (void)ui.feed(event);
            out.toScene = true;
            return out;
    }
    return out;
}

}  // namespace fa::editor
