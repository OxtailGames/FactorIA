// Fields where a value is typed (docs/design/TOOLUI_WIDGETS.md, "Fields"): the one-line text field. Number and vector
// fields are added here.
#pragma once

#include <cstddef>
#include <string>
#include <string_view>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// The most code points a field takes when maxLength is 0.
inline constexpr std::size_t kMaxFieldText = 4096;

struct TextFieldProps {
    Text name;                  // what it is, for the registry and for tools: a form shows it next to the field
    std::string value;          // what it holds; while it is being typed in, the field keeps its own text
    Text placeholder;           // shown while it is empty
    Text error;                 // why the value is refused: shown under the field, which is marked
    bool search = false;        // a magnifier, and a button that clears it
    bool password = false;      // dots instead of the characters; neither copied nor listed by the registry
    std::size_t maxLength = 0;  // in characters; 0: kMaxFieldText
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool reportsEdits = true;  // false: what is typed in it is no edit (a search): take_edits() hears nothing
};
struct TextFieldResult : WidgetResult {
    std::string value;       // what it holds after this build's input
    bool submitted = false;  // Enter was pressed in it, whether or not the text is another one
};
// `changed`: at every change of the text. `committed`: Enter, or the keyboard left it, with another text than the one it
// had. `cancelled`: Escape brought the old text back (`changed` too: put `value` back). Undo and redo (Mod+Z,
// Shift+Mod+Z, Ctrl+Y outside macOS) are the field's while it has steps of its own, and the host's when it has none.
TextFieldResult text_field(Ui& ui, std::string_view key, const TextFieldProps& props);

}  // namespace fa::toolui
