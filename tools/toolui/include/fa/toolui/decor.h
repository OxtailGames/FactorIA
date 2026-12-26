// How a node of the tools' own interface is painted (fa/toolui/paint.h): a shape, an icon and the colour role of its ink,
// set by the widget that declared it. Only roles and shapes: the theme gives the colours and the sizes.
#pragma once

#include <cstdint>
#include <optional>

#include "fa/core/math.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/theme.h"

namespace fa::toolui {

enum class Skin : std::uint8_t {
    Plain,      // only its text and its icon
    Panel,      // a filled panel
    Button,     // a button
    Primary,    // the Play button, and a dialog's default one
    Danger,     // a destructive button
    Toggle,     // a button that stays on: amber while selected
    Field,      // the box of a text field
    Check,      // the box of a checkbox (its value: true, false or "mixed")
    Radio,      // the circle of a radio (selected)
    Switch,     // the track and knob of a switch (its value)
    Segments,   // the well a segmented control's segments are in
    Segment,    // one of them: amber while selected
    Separator,  // a thin line
    Link,       // an underlined text
    Splitter,   // a line in the middle of what drags two panes
    Mark,       // the dot of a value that was changed
    Header,     // the header of a section
    Grip,       // a line that shows only while it is under the pointer, held or focused
    Quiet,      // a button with no box until it is under the pointer
    Ghost,      // takes its room and is not drawn (nor what it holds)
    Row,        // a row or a tile of a list: amber while selected, lit under the pointer, outlined as the cursor
    Guides,     // the thin lines down the levels of a tree
    Thumb,      // the thumb of a list's scroll bar
    DropMark,   // the line between two rows where what is dragged would go
    DropFrame,  // the outline of what it would go into
    Picture,    // the box of what is dragged, beside the pointer
    Popup,      // the panel of what opens over the window (a menu, a list, a tooltip): its shadow and a line
    Choice,     // a row of a menu or of a list that opened: filled while the pointer or the keyboard is on it
    Dialog,     // a Popup with the window dimmed behind it
    Slider,     // the track of a slider, filled up to `fraction`, with its knob
    Tabs,       // the line under a row of tabs
    Tab,        // one of them: underlined while selected; `lit` and `fraction` 1 mark where a dragged one would go
    Progress,   // a bar filled up to `fraction`
    Busy,       // an arc that turns
    Badge,      // a pill
    Emblem,     // an icon twice the size
    Checked,    // squares behind a picture with transparency
};

// The states a preview shows (Ui::set_preview).
namespace preview {
inline constexpr std::uint8_t kHot = 1, kPressed = 2, kFocused = 4;
}

struct Decor {
    Skin skin = Skin::Plain;
    std::optional<Icon> icon;  // drawn in the middle of the node, iconSize wide
    ColorRole ink = ColorRole::Text;
    bool ring = false;       // draws the focus ring of the widget it belongs to
    bool located = false;    // the next build can ask where the text was (Ui::last_text)
    bool error = false;      // a field whose value is refused
    float fraction = -1.0f;  // of a Slider or a progress bar, 0 to 1; negative: none to show (a mixed value)
    bool measured = false;   // another build follows when its size is not the one the last build saw
    bool lit = false;        // a Choice the keyboard is on while the focus is elsewhere, or whose submenu is open
    bool tip = false;        // the pointer can rest on it, for its tooltip, when its text was cut
    bool cursor = false;     // of a Row: where the keyboard is inside its list
    // A picture drawn over the node's rect, kept in its shape: the view of a texture (0: none) and its part.
    std::uint32_t picture = 0;
    Vec2 pictureSize;  // of the picture in its own pixels, for its shape; zero: the node's
    Vec2 uv0{0.0f, 0.0f}, uv1{1.0f, 1.0f};
    bool nearest = false;  // pixel art: no smoothing
    // Of a text, in bytes of it: the caret (-1: none), the selection and what an input method is composing.
    std::int32_t caret = -1, selectFrom = 0, selectTo = 0, composeFrom = 0, composeTo = 0;
};

}  // namespace fa::toolui
