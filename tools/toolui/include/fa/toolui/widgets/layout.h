// Widgets that place others (docs/design/TOOLUI_WIDGETS.md, "Layout widgets"): the row of a form, the collapsible
// section, the scroll area and the splitter. What they hold is declared by a function given to them.
#pragma once

#include <optional>
#include <string_view>
#include <utility>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

struct FormRowProps {
    Text name;
    bool changed = false;     // the value is not the one it had: a mark
    bool resettable = false;  // it has a value to go back to: the button that asks for it
    // The name takes the keyboard, a right click and the menu key: for a context_menu whose target is "<id>/name".
    bool menu = false;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct FormRowResult : WidgetResult {
    bool reset = false;  // the button was pressed: put the value back
};

// The two halves of form_row(), for a caller that cannot give a function: the control is declared between them.
void form_row_begin(Ui& ui, std::string_view key, const FormRowProps& props);
FormRowResult form_row_end(Ui& ui, std::string_view key, const FormRowProps& props);

// A name in a column shared by the rows of a section (dragged at its edge) and the control that `control` declares.
template <class Control>
FormRowResult form_row(Ui& ui, std::string_view key, const FormRowProps& props, Control&& control) {
    form_row_begin(ui, key, props);
    std::forward<Control>(control)();
    return form_row_end(ui, key, props);
}

struct SectionProps {
    Text name;
    bool defaultOpen = true;   // until the user says otherwise; the state is kept by id
    std::optional<bool> open;  // or said by the caller at every build, which then follows `changed`
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct SectionResult : WidgetResult {
    bool open = true;
};

SectionResult section_begin(Ui& ui, std::string_view key, const SectionProps& props);
void section_end(Ui& ui, const SectionResult& result);

// `body` is called only while the section is open.
template <class Body>
SectionResult section(Ui& ui, std::string_view key, const SectionProps& props, Body&& body) {
    const SectionResult result = section_begin(ui, key, props);
    if (result.open) std::forward<Body>(body)();
    section_end(ui, result);
    return result;
}

struct ScrollAreaProps {
    Text name;
    bool focusable = false;  // the keyboard can be on it and scroll it (a text that has nothing to focus)
    ScrollAxis axis = ScrollAxis::Y;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

WidgetResult scroll_area_begin(Ui& ui, std::string_view key, const ScrollAreaProps& props);
void scroll_area_end(Ui& ui);

template <class Content>
WidgetResult scroll_area(Ui& ui, std::string_view key, const ScrollAreaProps& props, Content&& content) {
    const WidgetResult result = scroll_area_begin(ui, key, props);
    std::forward<Content>(content)();
    scroll_area_end(ui);
    return result;
}

struct SplitterProps {
    Text name;
    Direction direction = Direction::Row;  // Row: the two panes side by side; Column: one over the other
    float size = 240.0f;                   // of the first pane, logical units, until the user drags it
    float min = 80.0f;                     // of the first pane
    float minOther = 80.0f;                // of the second
    float max = kAuto;                     // of the first; kAuto: as far as the second allows
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct SplitterResult : WidgetResult {
    float size = 0.0f;  // of the first pane now: what a host saves and gives back as `size`
};

// The halves of splitter(): first pane, then the handle, then the second.
struct SplitterFrame {
    SplitterResult result;
    Direction direction = Direction::Row;
};
SplitterFrame splitter_begin(Ui& ui, std::string_view key, const SplitterProps& props);
void splitter_middle(Ui& ui, std::string_view key, const SplitterProps& props, const SplitterFrame& frame);
void splitter_end(Ui& ui);

template <class First, class Second>
SplitterResult splitter(Ui& ui, std::string_view key, const SplitterProps& props, First&& first, Second&& second) {
    const SplitterFrame frame = splitter_begin(ui, key, props);
    std::forward<First>(first)();
    splitter_middle(ui, key, props, frame);
    std::forward<Second>(second)();
    splitter_end(ui);
    return frame.result;
}

}  // namespace fa::toolui
