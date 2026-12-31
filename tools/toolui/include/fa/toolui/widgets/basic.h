// Labels, headings, separators, buttons, checkboxes, switches, radio groups and segmented controls
// (docs/design/TOOLUI_WIDGETS.md, "Basic").
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

struct LabelProps {
    Text text;
    bool selectable = false;  // a part of it can be selected and copied
    bool link = false;        // underlined; a press or Enter is `clicked`
    bool wrap = false;        // several lines; else one, cut with an ellipsis and whole in the tooltip
    bool dim = false;         // secondary text
    FontStep font = FontStep::Body;
    bool bold = false;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
WidgetResult label(Ui& ui, std::string_view key, const LabelProps& props);

struct HeadingProps {
    Text text;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
WidgetResult heading(Ui& ui, std::string_view key, const HeadingProps& props);

struct SeparatorProps {
    bool vertical = false;  // between the items of a row
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
WidgetResult separator(Ui& ui, std::string_view key, const SeparatorProps& props = {});

enum class ButtonStyle : std::uint8_t {
    Plain,
    Primary,  // the one that stands out: Play, or the button that Enter presses in a dialog
    Toggle,   // stays on until pressed again
    Danger,   // destroys something: it asks first or keeps a backup
};

struct ButtonProps {
    Text name;
    std::optional<Icon> icon;
    ButtonStyle style = ButtonStyle::Plain;
    bool on = false;           // of a Toggle
    bool compactable = false;  // only its icon when the user hides the names of buttons (Ui::set_button_names)
    bool bare = false;         // only its icon whatever the setting: where its name has no room
    Shortcut shortcut;         // presses it from the keyboard
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct ToggleResult : WidgetResult {
    bool on = false;
};
ToggleResult button(Ui& ui, std::string_view key, const ButtonProps& props);

enum class CheckState : std::uint8_t {
    Off,
    On,
    Mixed,  // some of what it stands for are on: a press turns them all on
};

struct CheckboxProps {
    Text name;
    CheckState value = CheckState::Off;
    bool hideName = false;  // not drawn (a form row already shows it); the registry still has it
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
struct CheckResult : WidgetResult {
    bool checked = false;
};
CheckResult checkbox(Ui& ui, std::string_view key, const CheckboxProps& props);

struct SwitchProps {
    Text name;
    bool value = false;
    bool hideName = false;  // as CheckboxProps::hideName
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
ToggleResult toggle_switch(Ui& ui, std::string_view key, const SwitchProps& props);

// One option of a radio group or a segmented control. `key` is its value: stable, and not shown.
struct Choice {
    std::string key;
    Text name;
    std::optional<Icon> icon;
    bool enabled = true;
    Text reason;
    Text tooltip{};  // of this option; empty: the group's
};

struct ChoiceProps {
    Text name;  // of the whole group
    std::vector<Choice> choices;
    std::string value;  // the key of the chosen one; "" or an unknown key: none
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    bool reportsEdits =
        true;  // false: a choice is no edit of the document (the view of a picker): take_edits() is silent
};
struct ChoiceResult : WidgetResult {
    std::string value;
};
// One option under the other.
ChoiceResult radio_group(Ui& ui, std::string_view key, const ChoiceProps& props);
// Side by side in one well.
ChoiceResult segmented(Ui& ui, std::string_view key, const ChoiceProps& props);

}  // namespace fa::toolui
