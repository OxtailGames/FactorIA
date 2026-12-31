#pragma once

// The input method of the editor's text fields. The platform's tool client (fa/platform/ime.h) composes and types into an
// Input of the editor's own; this hands that to the toolkit as events and tells the method where the caret is. No window
// here: a test types into sink().

#include <cstdint>
#include <memory>
#include <string>

#include "fa/toolui/tree.h"

namespace fa {
class Input;
}

namespace fa::editor {

class TextInputBridge {
public:
    TextInputBridge();   // takes the input method: ime_tool_attach()
    ~TextInputBridge();  // gives it back

    TextInputBridge(const TextInputBridge&) = delete;
    TextInputBridge& operator=(const TextInputBridge&) = delete;

    // Call before and after an event is handed to `ui`, and before and after a build. In order: drops what the method
    // held if the toolkit ended a composition, hands `ui` what was committed, typed or composed since the last call, and
    // turns the method on or off with the field that has the keyboard, next to its caret. It stays off in a password
    // field.
    void pump(toolui::Ui& ui, double now);

    Input& sink() { return *sink_; }  // tests

private:
    void follow(const toolui::TextInputState& state);

    std::unique_ptr<Input> sink_;
    std::uint64_t cancels_ = 0;  // toolui::TextInputState::cancels as last seen
    std::string preedit_;        // what the toolkit was last told is being composed
    int caret_ = 0, selection_ = 0;
};

}  // namespace fa::editor
