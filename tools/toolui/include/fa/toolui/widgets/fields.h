// Fields where a value is typed or dragged (docs/design/TOOLUI_WIDGETS.md, "Fields"): the one-line text field, the
// number field, the slider and the vector field.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <optional>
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
    bool holdsEscape = false;  // Escape is always the field's, not what closes the popup or dialog around it
    // When the keyboard comes to it, only the first this many bytes are selected (a file's name without its
    // extension); 0: all of it.
    std::size_t selectBytes = 0;
    // Another number: the field takes `value` again, with the caret at its end, even while it is being typed in (a
    // command line that brings back what was typed before).
    std::uint64_t reset = 0;
    // Tab comes to the field, which does nothing with it: the host reads it from Ui::response (a completion). Shift+Tab
    // still moves the keyboard back.
    bool takesTab = false;
    bool takesBackTab = false;  // with takesTab: Shift+Tab comes to the field too
    bool caretAtEnd = false;    // when the keyboard comes to it nothing is selected and the caret is at the end
    bool errorFloats = false;   // `error` floats under the field instead of taking room (a field in a row)
};
struct TextFieldResult : WidgetResult {
    std::string value;       // what it holds after this build's input
    bool submitted = false;  // Enter was pressed in it, whether or not the text is another one
};
// `changed`: at every change of the text. `committed`: Enter, or the keyboard left it, with another text than the one it
// had. `cancelled`: Escape brought the old text back (`changed` too: put `value` back). Undo and redo (Mod+Z,
// Shift+Mod+Z, Ctrl+Y outside macOS) are the field's while it has steps of its own, and the host's when it has none.
TextFieldResult text_field(Ui& ui, std::string_view key, const TextFieldProps& props);

// ---- Numbers --------------------------------------------------------------------------------------------------------
// Dragging one is one edit (begin, change, commit; Escape cancels it) and so is each value typed, set or stepped with a
// key: take_edits() hears it under the widget's id. `changed`: `value` is another one. `committed`: an edit of it
// ended. `cancelled`: Escape gave up the drag (`changed` too: put `value` back).

struct NumberFieldProps {
    Text name;
    double value = 0.0;
    bool mixed = false;  // several objects with different values: a dash; what is typed is for all of them
    double min = -std::numeric_limits<double>::infinity();
    double max = std::numeric_limits<double>::infinity();
    double step = 0.0;  // a drag keeps to this grid and an arrow moves by it; 0: none
    int decimals = -1;  // shown and kept by a drag or a key, 0 to 9; negative: 3, or more if the step or range ask
    std::string unit;   // "px", "s": written after the number as it is, and may be typed with it
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;             // as wide as a text field unless a width is given
    bool reportsEdits = true;  // false: a part of a bigger widget, which reports the edit: take_edits() is silent
    // False: a typed or set number beyond min..max is given as it is, for a host that refuses it and says why. A drag
    // and the keys still keep to the limits.
    bool limitsTyped = true;
};
struct NumberFieldResult : WidgetResult {
    double value = 0.0;
    bool typing = false;  // it is a text field for now
};
// Drag it sideways to change it (Shift: ten times finer). A click or Enter types in it, with arithmetic ("12*3"); Enter
// or leaving keeps what was typed, Escape drops it. Arrows step (Shift: a tenth), Page ten steps, Home and End go to the
// limits.
NumberFieldResult number_field(Ui& ui, std::string_view key, const NumberFieldProps& props);

struct SliderProps {
    Text name;
    double value = 0.0;
    bool mixed = false;  // no knob and a dash; a press on the track or what is typed gives all of them one value
    double min = 0.0, max = 1.0;
    double step = 0.0;  // 0: any value between them
    int decimals = -1;  // as of a number field
    std::string unit;
    std::optional<double> reset;  // what a double click on the track brings back
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool limitsTyped = true;  // as of a number field: false lets a typed or set number go past the track's ends
};
// A track with its number beside it, which is a number field (drag it, or click to type). A press on the track goes
// there and a drag follows (Shift: ten times finer); arrows, Page, Home and End as in a number field; Enter types.
NumberFieldResult slider(Ui& ui, std::string_view key, const SliderProps& props);

struct VectorFieldProps {
    Text name;
    std::array<double, 4> values{};  // x, y, z, w
    int count = 3;                   // 2 to 4
    std::uint8_t mixed = 0;          // bit i: component i differs between the selected objects
    double min = -std::numeric_limits<double>::infinity();
    double max = std::numeric_limits<double>::infinity();
    double step = 0.0;
    int decimals = -1;
    std::string unit;
    bool linkable = false;  // a button that keeps the proportion between the components
    bool linked = false;    // it is on: the host keeps what the result says
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool limitsTyped = true;  // as NumberFieldProps::limitsTyped
};
struct VectorFieldResult : WidgetResult {
    std::array<double, 4> values{};
    std::uint8_t edited = 0;  // bit i: component i was given a value (also of a mixed one)
    bool linked = false;
    bool linkChanged = false;
};
// Two to four number fields in a row, one edit for all of them: its value is the list of them (null: mixed). While
// `linked`, a change of one scales the others by the same factor; one that is 0 takes the others that are 0 with it.
VectorFieldResult vector_field(Ui& ui, std::string_view key, const VectorFieldProps& props);

}  // namespace fa::toolui
